-- P0 CJK character-by-character text wrapper with strict Kinsoku (避头尾) rules.
-- Pure Lua: decoupled from LOVE so it runs identically in unit tests and runtime.
local utf8_util = require("src.core.utf8_util")

local cjk_wrap = {}

-- Characters forbidden at the START of a line (避头).
local NO_START = {}
for _, ch in ipairs(utf8_util.chars("，。！？、；：）》」』】〉”’…—·～,.;:!?)]}%")) do
  NO_START[ch] = true
end

-- Characters forbidden at the END of a line (避尾).
local NO_END = {}
for _, ch in ipairs(utf8_util.chars("（《「『【〈“‘([")) do
  NO_END[ch] = true
end

-- Paired punctuation that should stay indivisible across line breaks.
local PAIRED_KEEP = {
  ["—"] = true,
  ["…"] = true,
}

local function is_ascii_word_char(ch)
  if #ch ~= 1 then
    return false
  end
  local b = string.byte(ch, 1)
  return (b >= 48 and b <= 57)   -- 0-9
      or (b >= 65 and b <= 90)   -- A-Z
      or (b >= 97 and b <= 122)  -- a-z
      or ch == "+" or ch == "-" or ch == "_" or ch == "/"
end

--- Tokenize a single paragraph (no newlines) into atomic wrapping units.
local function tokenize(paragraph)
  local chars = utf8_util.chars(paragraph)
  local tokens = {}
  local i = 1
  local n = #chars

  while i <= n do
    local ch = chars[i]

    -- Keep paired punctuation like "——" or "……" together as one token.
    if PAIRED_KEEP[ch] and i + 1 <= n and chars[i + 1] == ch then
      tokens[#tokens + 1] = {
        text = ch .. ch,
        no_start = true,
        no_end = false,
        is_space = false,
      }
      i = i + 2
    elseif is_ascii_word_char(ch) then
      local buf = { ch }
      local j = i + 1
      while j <= n and is_ascii_word_char(chars[j]) do
        buf[#buf + 1] = chars[j]
        j = j + 1
      end
      tokens[#tokens + 1] = {
        text = table.concat(buf),
        no_start = false,
        no_end = false,
        is_space = false,
        is_latin_word = true,
      }
      i = j
    else
      tokens[#tokens + 1] = {
        text = ch,
        no_start = NO_START[ch] or false,
        no_end = NO_END[ch] or false,
        is_space = (ch == " " or ch == "\t"),
      }
      i = i + 1
    end
  end

  return tokens
end

--- Trim trailing spaces from a list of tokens on a finalized line.
local function trim_line_end_spaces(line_tokens)
  while #line_tokens > 0 and line_tokens[#line_tokens].is_space do
    line_tokens[#line_tokens] = nil
  end
end

local function tokens_to_string(line_tokens)
  local parts = {}
  for i = 1, #line_tokens do
    parts[i] = line_tokens[i].text
  end
  return table.concat(parts)
end

local function split_oversized_token(tok, max_width, measure_fn)
  local chars = utf8_util.chars(tok.text)
  local pieces = {}
  local cur = ""
  for i = 1, #chars do
    local candidate = cur .. chars[i]
    if cur ~= "" and measure_fn(candidate) > max_width then
      pieces[#pieces + 1] = {
        text = cur,
        no_start = false,
        no_end = false,
        is_space = false,
      }
      cur = chars[i]
    else
      cur = candidate
    end
  end
  if cur ~= "" then
    pieces[#pieces + 1] = {
      text = cur,
      no_start = false,
      no_end = false,
      is_space = false,
    }
  end
  return pieces
end

local function wrap_paragraph(paragraph, max_width, measure_fn)
  if paragraph == "" then
    return { "" }
  end

  local raw_tokens = tokenize(paragraph)
  local tokens = {}
  for i = 1, #raw_tokens do
    local tok = raw_tokens[i]
    if tok.is_latin_word and measure_fn(tok.text) > max_width then
      local pieces = split_oversized_token(tok, max_width, measure_fn)
      for p = 1, #pieces do
        tokens[#tokens + 1] = pieces[p]
      end
    else
      tokens[#tokens + 1] = tok
    end
  end

  local lines = {}
  local cur = {}

  local function flush_line(line_tokens)
    trim_line_end_spaces(line_tokens)
    lines[#lines + 1] = tokens_to_string(line_tokens)
  end

  local i = 1
  while i <= #tokens do
    local tok = tokens[i]

    -- Skip leading ASCII space at the start of a wrapped line.
    if #cur == 0 and tok.is_space then
      i = i + 1
    else
      local cur_str = tokens_to_string(cur)
      local candidate = cur_str .. tok.text

      if #cur == 0 or measure_fn(candidate) <= max_width then
        cur[#cur + 1] = tok
        i = i + 1
      else
        -- Wrapping needed before `tok`.
        local next_line = {}

        if tok.no_start then
          -- Kinsoku 避头: do not let `tok` begin the next line.
          -- Pull back trailing breakable token(s) from `cur` to precede `tok`.
          local pull_idx = #cur
          while pull_idx > 1 and (cur[pull_idx].no_start or cur[pull_idx].no_end) do
            pull_idx = pull_idx - 1
          end
          -- Also pull any opening bracket immediately preceding pull_idx (避尾).
          while pull_idx > 1 and cur[pull_idx - 1].no_end do
            pull_idx = pull_idx - 1
          end

          if pull_idx > 1 then
            local pulled = {}
            for k = pull_idx, #cur do
              pulled[#pulled + 1] = cur[k]
            end
            pulled[#pulled + 1] = tok
            if measure_fn(tokens_to_string(pulled)) <= max_width then
              for k = #cur, pull_idx, -1 do
                cur[k] = nil
              end
              next_line = pulled
              i = i + 1
            else
              -- Fallback: hang punctuation at end of current line rather than starting next line.
              cur[#cur + 1] = tok
              i = i + 1
            end
          else
            -- Line has only 1 break unit; hang punctuation cleanly.
            cur[#cur + 1] = tok
            i = i + 1
          end
        else
          -- Check Kinsoku 避尾: do not leave opening bracket/quote at end of `cur`.
          local move_start = #cur + 1
          while move_start > 2 and cur[move_start - 1].no_end do
            move_start = move_start - 1
          end
          if move_start <= #cur then
            for k = move_start, #cur do
              next_line[#next_line + 1] = cur[k]
            end
            for k = #cur, move_start, -1 do
              cur[k] = nil
            end
          end
          if not tok.is_space then
            next_line[#next_line + 1] = tok
          end
          i = i + 1
        end

        flush_line(cur)
        cur = next_line
      end
    end
  end

  if #cur > 0 then
    flush_line(cur)
  elseif #lines == 0 then
    lines[1] = ""
  end

  return lines
end

--- Wrap UTF-8 text into lines fitting `max_width` using `measure_fn(str) -> number`.
function cjk_wrap.wrap(text, max_width, measure_fn)
  assert(type(text) == "string", "text must be a string")
  assert(type(max_width) == "number" and max_width > 0, "max_width must be positive")
  assert(type(measure_fn) == "function", "measure_fn must be a function")

  local normalized = text:gsub("\r\n", "\n"):gsub("\r", "\n")
  local result = {}
  local pos = 1
  while true do
    local nl = normalized:find("\n", pos, true)
    local para
    if nl then
      para = normalized:sub(pos, nl - 1)
    else
      para = normalized:sub(pos)
    end
    local wrapped = wrap_paragraph(para, max_width, measure_fn)
    for k = 1, #wrapped do
      result[#result + 1] = wrapped[k]
    end
    if not nl then
      break
    end
    pos = nl + 1
  end
  return result
end

--- Expose rule tables for verification/inspection.
cjk_wrap.NO_START = NO_START
cjk_wrap.NO_END = NO_END

return cjk_wrap
