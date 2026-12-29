-- Pure-Lua UTF-8 utilities compatible with LuaJIT 2.1 (CLI and LOVE 11.5).
local utf8_util = {}

local byte = string.byte
local sub = string.sub

--- Return the byte length of the UTF-8 character starting at index `i`.
function utf8_util.char_bytes(s, i)
  local b = byte(s, i)
  if not b then
    return 0
  elseif b < 0x80 then
    return 1
  elseif b < 0xE0 then
    return 2
  elseif b < 0xF0 then
    return 3
  else
    return 4
  end
end

--- Split a UTF-8 string into an array of single-character strings.
function utf8_util.chars(s)
  local out = {}
  local i = 1
  local n = #s
  while i <= n do
    local step = utf8_util.char_bytes(s, i)
    if step <= 0 then
      break
    end
    local j = i + step - 1
    if j > n then
      j = n
    end
    out[#out + 1] = sub(s, i, j)
    i = j + 1
  end
  return out
end

--- Count UTF-8 characters in `s`.
function utf8_util.len(s)
  local count = 0
  local i = 1
  local n = #s
  while i <= n do
    local step = utf8_util.char_bytes(s, i)
    if step <= 0 then
      break
    end
    count = count + 1
    i = i + step
  end
  return count
end

--- Return UTF-8 substring from character index `start_char` to `end_char` (1-based, inclusive).
function utf8_util.sub(s, start_char, end_char)
  if s == "" then
    return ""
  end
  local list = utf8_util.chars(s)
  local total = #list
  local a = start_char or 1
  local b = end_char or total
  if a < 1 then
    a = 1
  end
  if b > total then
    b = total
  end
  if a > b then
    return ""
  end
  return table.concat(list, "", a, b)
end

return utf8_util
