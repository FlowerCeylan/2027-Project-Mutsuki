-- Local runtime diagnostic logger using love.filesystem ONLY.
-- Records startup environment, scene transitions, interactions, UI modal lifecycles,
-- save/load outcomes, and uncaught errors to `logs/mutsuki_latest.log` without touching io.*/os.*.
local logger = {}

local LOG_DIR = "logs"
local LATEST_PATH = LOG_DIR .. "/mutsuki_latest.log"
local PREV_PATH = LOG_DIR .. "/mutsuki_prev.log"
local CRASH_PATH = LOG_DIR .. "/mutsuki_crash.log"
local MAX_BYTES = 256 * 1024

local function safe_call(fn, ...)
  if not fn then
    return false, nil
  end
  return pcall(fn, ...)
end

local function sanitize(v)
  local s = tostring(v)
  s = s:gsub("[\r\n]+", " | ")
  return s
end

local function format_fields(fields)
  if type(fields) ~= "table" then
    return ""
  end
  local keys = {}
  for k, _ in pairs(fields) do
    keys[#keys + 1] = tostring(k)
  end
  table.sort(keys)
  local parts = {}
  for i = 1, #keys do
    local k = keys[i]
    local val = fields[k]
    if val ~= nil then
      parts[#parts + 1] = k .. "=" .. sanitize(val)
    end
  end
  if #parts == 0 then
    return ""
  end
  return " " .. table.concat(parts, " ")
end

--- Create a runtime logger backed by a love.filesystem-compatible adapter `fs` (defaults to love.filesystem).
function logger.new(fs, clock_fn)
  local adapter = fs or (_G.love and _G.love.filesystem) or nil
  local now_fn = clock_fn or function()
    if _G.love and _G.love.timer and _G.love.timer.getTime then
      local ok, t = pcall(_G.love.timer.getTime)
      if ok and type(t) == "number" then
        return t
      end
    end
    return os.clock()
  end

  local st = {
    fs = adapter,
    start_time = now_fn(),
    now_fn = now_fn,
    bytes_written = 0,
    truncated = false,
    ring = {},
    ring_max = 120,
    path = LATEST_PATH,
    crash_path = CRASH_PATH,
  }

  local function init_files()
    if not st.fs then
      return
    end
    if st.fs.createDirectory then
      safe_call(st.fs.createDirectory, LOG_DIR)
    end
    if st.fs.getInfo and st.fs.read and st.fs.write then
      local ok_info, info = safe_call(st.fs.getInfo, LATEST_PATH)
      if ok_info and info then
        local ok_read, prev_data = safe_call(st.fs.read, LATEST_PATH)
        if ok_read and type(prev_data) == "string" and #prev_data > 0 then
          safe_call(st.fs.write, PREV_PATH, prev_data)
        end
      end
      local header = string.format("=== Project Mutsuki Runtime Log (%s) ===\n", os.date("%Y-%m-%d %H:%M:%S"))
      safe_call(st.fs.write, LATEST_PATH, header)
      st.bytes_written = #header
    end
  end

  local function append_line(line)
    st.ring[#st.ring + 1] = line
    if #st.ring > st.ring_max then
      table.remove(st.ring, 1)
    end

    if not st.fs or st.truncated then
      return
    end
    local entry = line .. "\n"
    if st.bytes_written + #entry > MAX_BYTES then
      st.truncated = true
      local note = "[WARN] log_truncated max_bytes=" .. tostring(MAX_BYTES) .. "\n"
      if st.fs.append then
        safe_call(st.fs.append, LATEST_PATH, note)
      elseif st.fs.read and st.fs.write then
        local _, cur = safe_call(st.fs.read, LATEST_PATH)
        safe_call(st.fs.write, LATEST_PATH, (cur or "") .. note)
      end
      return
    end

    if st.fs.append then
      local ok = safe_call(st.fs.append, LATEST_PATH, entry)
      if ok then
        st.bytes_written = st.bytes_written + #entry
        return
      end
    end
    if st.fs.read and st.fs.write then
      local _, cur = safe_call(st.fs.read, LATEST_PATH)
      local ok = safe_call(st.fs.write, LATEST_PATH, (cur or "") .. entry)
      if ok then
        st.bytes_written = st.bytes_written + #entry
      end
    end
  end

  function st:log(level, tag, fields)
    local elapsed = math.max(0, self.now_fn() - self.start_time)
    local line = string.format("[%7.3fs] [%-5s] %s%s", elapsed, tostring(level), sanitize(tag), format_fields(fields))
    append_line(line)
    return line
  end

  function st:info(tag, fields)
    return self:log("INFO", tag, fields)
  end

  function st:warn(tag, fields)
    return self:log("WARN", tag, fields)
  end

  function st:error(tag, fields)
    return self:log("ERROR", tag, fields)
  end

  function st:record_crash(err_msg, traceback_str)
    self:error("uncaught_error", { message = err_msg })
    if not self.fs or not self.fs.write then
      return nil
    end
    if self.fs.createDirectory then
      safe_call(self.fs.createDirectory, LOG_DIR)
    end
    local body = table.concat({
      "=== Project Mutsuki Crash Report ===",
      "Time: " .. tostring(os.date("%Y-%m-%d %H:%M:%S")),
      "Error: " .. tostring(err_msg),
      "",
      "Traceback:",
      tostring(traceback_str or ""),
      "",
      "Recent Events:",
      table.concat(self.ring, "\n"),
      "",
    }, "\n")
    safe_call(self.fs.write, CRASH_PATH, body)
    return CRASH_PATH
  end

  function st:get_save_dir()
    if self.fs and self.fs.getSaveDirectory then
      local ok, dir = safe_call(self.fs.getSaveDirectory)
      if ok and type(dir) == "string" and #dir > 0 then
        return dir
      end
    end
    return "(love save directory)"
  end

  function st:get_recent_lines()
    local copy = {}
    for i = 1, #self.ring do
      copy[i] = self.ring[i]
    end
    return copy
  end

  init_files()
  return st
end

return logger
