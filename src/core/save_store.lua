-- P0 Crash-safe A/B alternating-slot save engine using love.filesystem-compatible I/O ONLY.
-- Never touches Lua io.* or os.* (prevents Windows CJK username ANSI path failures).
-- Never uses loadstring/load (safe deterministic serializer & recursive-descent parser).
local bit = require("bit")

local save_store = {}

local HEADER_MAGIC = "MUTSUKI_SAVE_V1"

-- Precompute IEEE 802.3 CRC32 table.
local CRC32_TABLE = {}
for i = 0, 255 do
  local c = i
  for _ = 1, 8 do
    if bit.band(c, 1) ~= 0 then
      c = bit.bxor(bit.rshift(c, 1), 0xEDB88320)
    else
      c = bit.rshift(c, 1)
    end
  end
  CRC32_TABLE[i] = c
end

function save_store.crc32(str)
  local crc = 0xFFFFFFFF
  for i = 1, #str do
    local b = string.byte(str, i)
    local idx = bit.band(bit.bxor(crc, b), 0xFF)
    crc = bit.bxor(bit.rshift(crc, 8), CRC32_TABLE[idx])
  end
  crc = bit.bxor(crc, 0xFFFFFFFF)
  -- Convert signed 32-bit int from LuaJIT bit ops to unsigned hex string.
  if crc < 0 then
    crc = crc + 4294967296
  end
  return string.format("%08x", crc)
end

-- Escape string into JSON-like double-quoted literal.
local function escape_string(s)
  local map = {
    ["\\"] = "\\\\",
    ['"'] = '\\"',
    ["\n"] = "\\n",
    ["\r"] = "\\r",
    ["\t"] = "\\t",
  }
  return '"' .. s:gsub('[\\"\n\r\t]', map) .. '"'
end

local function is_pure_array(t)
  local max_i = 0
  local count = 0
  for k, _ in pairs(t) do
    if type(k) ~= "number" or k < 1 or math.floor(k) ~= k then
      return false
    end
    if k > max_i then
      max_i = k
    end
    count = count + 1
  end
  return count == max_i and max_i > 0
end

local function serialize_value(v, seen)
  local tv = type(v)
  if tv == "nil" then
    return "null"
  elseif tv == "boolean" then
    return v and "true" or "false"
  elseif tv == "number" then
    if v ~= v or v == math.huge or v == -math.huge then
      error("Cannot serialize NaN or Infinity")
    end
    return string.format("%.17g", v)
  elseif tv == "string" then
    return escape_string(v)
  elseif tv == "table" then
    if seen[v] then
      error("Cyclic table detected in save payload")
    end
    seen[v] = true
    local out
    if is_pure_array(v) then
      local items = {}
      for i = 1, #v do
        items[i] = serialize_value(v[i], seen)
      end
      out = "[" .. table.concat(items, ",") .. "]"
    else
      local keys = {}
      for k, _ in pairs(v) do
        if type(k) ~= "string" then
          error("Object table keys must be strings; got " .. type(k))
        end
        keys[#keys + 1] = k
      end
      table.sort(keys)
      local pairs_buf = {}
      for i = 1, #keys do
        local k = keys[i]
        pairs_buf[i] = escape_string(k) .. ":" .. serialize_value(v[k], seen)
      end
      out = "{" .. table.concat(pairs_buf, ",") .. "}"
    end
    seen[v] = nil
    return out
  else
    error("Unsupported type in save payload: " .. tv)
  end
end

function save_store.serialize(value)
  return serialize_value(value, {})
end

-- Strict recursive-descent JSON-subset parser (zero loadstring).
local function parse_json(src)
  local pos = 1
  local len = #src

  local function skip_ws()
    while pos <= len do
      local c = src:sub(pos, pos)
      if c == " " or c == "\t" or c == "\n" or c == "\r" then
        pos = pos + 1
      else
        break
      end
    end
  end

  local parse_value

  local function parse_string()
    if src:sub(pos, pos) ~= '"' then
      return nil, "expected string"
    end
    pos = pos + 1
    local buf = {}
    while pos <= len do
      local c = src:sub(pos, pos)
      if c == '"' then
        pos = pos + 1
        return table.concat(buf)
      elseif c == "\\" then
        pos = pos + 1
        if pos > len then
          return nil, "unterminated escape"
        end
        local esc = src:sub(pos, pos)
        if esc == '"' then
          buf[#buf + 1] = '"'
        elseif esc == "\\" then
          buf[#buf + 1] = "\\"
        elseif esc == "n" then
          buf[#buf + 1] = "\n"
        elseif esc == "r" then
          buf[#buf + 1] = "\r"
        elseif esc == "t" then
          buf[#buf + 1] = "\t"
        else
          return nil, "invalid escape: " .. esc
        end
        pos = pos + 1
      else
        buf[#buf + 1] = c
        pos = pos + 1
      end
    end
    return nil, "unterminated string"
  end

  local function parse_number()
    local s, e = src:find("^-?%d+%.?%d*[eE]?[+-]?%d*", pos)
    if not s then
      return nil, "invalid number"
    end
    local num = tonumber(src:sub(s, e))
    if not num then
      return nil, "malformed number"
    end
    pos = e + 1
    return num
  end

  local function parse_array()
    pos = pos + 1 -- skip '['
    skip_ws()
    local arr = {}
    if src:sub(pos, pos) == "]" then
      pos = pos + 1
      return arr
    end
    while true do
      skip_ws()
      local val, err = parse_value()
      if err then
        return nil, err
      end
      arr[#arr + 1] = val
      skip_ws()
      local c = src:sub(pos, pos)
      if c == "]" then
        pos = pos + 1
        return arr
      elseif c == "," then
        pos = pos + 1
      else
        return nil, "expected ',' or ']' in array"
      end
    end
  end

  local function parse_object()
    pos = pos + 1 -- skip '{'
    skip_ws()
    local obj = {}
    if src:sub(pos, pos) == "}" then
      pos = pos + 1
      return obj
    end
    while true do
      skip_ws()
      local k, kerr = parse_string()
      if kerr then
        return nil, kerr
      end
      skip_ws()
      if src:sub(pos, pos) ~= ":" then
        return nil, "expected ':' in object"
      end
      pos = pos + 1
      skip_ws()
      local v, verr = parse_value()
      if verr then
        return nil, verr
      end
      obj[k] = v
      skip_ws()
      local c = src:sub(pos, pos)
      if c == "}" then
        pos = pos + 1
        return obj
      elseif c == "," then
        pos = pos + 1
      else
        return nil, "expected ',' or '}' in object"
      end
    end
  end

  parse_value = function()
    skip_ws()
    if pos > len then
      return nil, "unexpected end of input"
    end
    local c = src:sub(pos, pos)
    if c == '"' then
      return parse_string()
    elseif c == "{" then
      return parse_object()
    elseif c == "[" then
      return parse_array()
    elseif c == "t" and src:sub(pos, pos + 3) == "true" then
      pos = pos + 4
      return true
    elseif c == "f" and src:sub(pos, pos + 4) == "false" then
      pos = pos + 5
      return false
    elseif c == "n" and src:sub(pos, pos + 3) == "null" then
      pos = pos + 4
      return nil
    elseif c == "-" or (c >= "0" and c <= "9") then
      return parse_number()
    else
      return nil, "unexpected character: " .. c
    end
  end

  local val, err = parse_value()
  if err then
    return nil, err
  end
  skip_ws()
  if pos <= len then
    return nil, "trailing characters after payload"
  end
  return val, nil
end

function save_store.deserialize(str)
  if type(str) ~= "string" then
    return nil, "input must be a string"
  end
  return parse_json(str)
end

local function encode_envelope(rev, payload_table)
  local body = save_store.serialize(payload_table)
  local crc = save_store.crc32(rev .. "\n" .. body)
  return table.concat({
    HEADER_MAGIC,
    "REV:" .. tostring(rev),
    "CRC32:" .. crc,
    "---",
    body,
  }, "\n")
end

local function decode_envelope(raw)
  if type(raw) ~= "string" then
    return nil, "empty"
  end
  local magic, rev_str, crc_str, body = raw:match("^([^\n]+)\nREV:(%d+)\nCRC32:([0-9a-f]+)\n%-%-%-\n(.*)$")
  if magic ~= HEADER_MAGIC then
    return nil, "invalid header"
  end
  local rev = tonumber(rev_str)
  if not rev then
    return nil, "invalid revision"
  end
  local expected_crc = save_store.crc32(rev .. "\n" .. body)
  if crc_str ~= expected_crc then
    return nil, "checksum mismatch"
  end
  local data, err = save_store.deserialize(body)
  if err then
    return nil, "payload parse error: " .. err
  end
  return { rev = rev, data = data }, nil
end

local function slot_filename(channel, slot)
  return channel .. "_" .. slot .. ".dat"
end

--- Create a SaveStore instance backed by a love.filesystem-compatible adapter `fs`.
function save_store.new(fs)
  assert(type(fs) == "table" and type(fs.read) == "function" and type(fs.write) == "function",
    "fs adapter must implement love.filesystem read/write")

  local store = {
    fs = fs,
  }

  function store:inspect_channel(channel)
    local results = {}
    for _, slot in ipairs({ "a", "b" }) do
      local fname = slot_filename(channel, slot)
      local info = self.fs.getInfo and self.fs.getInfo(fname) or true
      if info then
        local content = self.fs.read(fname)
        if content then
          local decoded, err = decode_envelope(content)
          if decoded then
            results[slot] = { ok = true, rev = decoded.rev, data = decoded.data }
          else
            results[slot] = { ok = false, err = err }
          end
        end
      end
    end
    return results
  end

  function store:load_channel(channel)
    local res = self:inspect_channel(channel)
    local best = nil
    local best_slot = nil
    local recovered_corrupt = false

    for _, slot in ipairs({ "a", "b" }) do
      local r = res[slot]
      if r then
        if r.ok then
          if not best or r.rev > best.rev then
            best = r
            best_slot = slot
          end
        else
          recovered_corrupt = true
        end
      end
    end

    if not best then
      return nil, { recovered_corrupt = recovered_corrupt }
    end
    return best.data, {
      rev = best.rev,
      slot = best_slot,
      recovered_corrupt = recovered_corrupt,
    }
  end

  function store:save_channel(channel, payload)
    local res = self:inspect_channel(channel)
    local active_slot = nil
    local max_rev = 0
    for _, slot in ipairs({ "a", "b" }) do
      local r = res[slot]
      if r and r.ok and r.rev > max_rev then
        max_rev = r.rev
        active_slot = slot
      end
    end

    local next_slot = (active_slot == "a") and "b" or "a"
    local next_rev = max_rev + 1
    local encoded = encode_envelope(next_rev, payload)
    local ok, err = self.fs.write(slot_filename(channel, next_slot), encoded)
    if not ok then
      return false, err or "write failed"
    end
    return true, { rev = next_rev, slot = next_slot }
  end

  function store:clear_channel(channel)
    if not self.fs.remove then
      return
    end
    for _, slot in ipairs({ "a", "b" }) do
      local fname = slot_filename(channel, slot)
      if not self.fs.getInfo or self.fs.getInfo(fname) then
        self.fs.remove(fname)
      end
    end
  end

  -- High-level semantic channels separating Interrupt Resume, Bedside Diary, and Irreversible Gates.
  function store:save_suspend(state)
    return self:save_channel("resume", state)
  end

  function store:load_suspend()
    return self:load_channel("resume")
  end

  function store:clear_suspend()
    return self:clear_channel("resume")
  end

  function store:save_diary(state)
    return self:save_channel("diary", state)
  end

  function store:load_diary()
    return self:load_channel("diary")
  end

  function store:clear_diary()
    return self:clear_channel("diary")
  end

  -- Irreversible ledger: passed Doors, left-behind relics, and ending marks on the title screen.
  function store:load_ledger()
    local data = self:load_channel("ledger")
    if not data then
      return {
        passed_doors = {},
        left_behind = {},
        ending_marks = {},
      }
    end
    data.passed_doors = data.passed_doors or {}
    data.left_behind = data.left_behind or {}
    data.ending_marks = data.ending_marks or {}
    return data
  end

  function store:record_door_passed(door_id, left_behind_ids)
    local ledger = self:load_ledger()
    ledger.passed_doors[door_id] = true
    for _, item_id in ipairs(left_behind_ids or {}) do
      ledger.left_behind[item_id] = true
    end
    return self:save_channel("ledger", ledger)
  end

  function store:record_ending_mark(mark_id)
    local ledger = self:load_ledger()
    ledger.ending_marks[mark_id] = true
    return self:save_channel("ledger", ledger)
  end

  function store:reset_run_ledger()
    -- Keeps title-screen ending_marks while clearing current-run irreversible door locks for a new life.
    local ledger = self:load_ledger()
    ledger.passed_doors = {}
    ledger.left_behind = {}
    return self:save_channel("ledger", ledger)
  end

  return store
end

return save_store
