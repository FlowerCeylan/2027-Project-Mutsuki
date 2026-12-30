local lu = require("luaunit")
local utf8_util = require("src.core.utf8_util")
local cjk_wrap = require("src.core.cjk_wrap")

-- Deterministic pixel width model matching Fusion Pixel 12px at 2x (24px CJK, 12px ASCII).
local function measure_24(s)
  local w = 0
  for _, ch in ipairs(utf8_util.chars(s)) do
    if #ch == 1 then
      w = w + 12
    else
      w = w + 24
    end
  end
  return w
end

TestCJKWrap = {}

function TestCJKWrap:testUtf8SubNeverSplitsMultibyte()
  local s = "藤原睦月·12月26日"
  lu.assertEquals(utf8_util.len(s), 11)
  lu.assertEquals(utf8_util.sub(s, 1, 4), "藤原睦月")
  lu.assertEquals(utf8_util.sub(s, 6, 11), "12月26日")
end

function TestCJKWrap:testWrapsChineseWithoutSpaces()
  local text = "窗台上的绿萝叶子发黄了一点，楼下的猫还坐在原来的地方。"
  local lines = cjk_wrap.wrap(text, 240, measure_24) -- 10 full-width chars per line
  lu.assertTrue(#lines >= 3)
  lu.assertEquals(table.concat(lines), text)
  for _, line in ipairs(lines) do
    local first = utf8_util.chars(line)[1]
    lu.assertNil(cjk_wrap.NO_START[first], "Forbidden line-start punctuation: " .. tostring(first))
  end
end

function TestCJKWrap:testKinsokuAvoidsLineStartPunctuation()
  -- Exactly 5 chars before "。" at max_width = 120 (5 CJK chars).
  -- Without kinsoku, "。" would start line 2. With kinsoku, "走" pulls down with "。".
  local text = "一切照旧走。大家上班。"
  local lines = cjk_wrap.wrap(text, 120, measure_24)
  lu.assertEquals(table.concat(lines), text)
  for idx, line in ipairs(lines) do
    local chars = utf8_util.chars(line)
    lu.assertTrue(#chars > 0, "empty line at " .. idx)
    lu.assertNil(cjk_wrap.NO_START[chars[1]], "Line " .. idx .. " starts with forbidden char: " .. chars[1])
  end
end

function TestCJKWrap:testKinsokuAvoidsLineEndOpeningBracket()
  -- Put opening bracket "「" right at the 5th character slot (width 120).
  local text = "纸条写着「早点睡」"
  local lines = cjk_wrap.wrap(text, 120, measure_24)
  lu.assertEquals(table.concat(lines), text)
  local first_line_chars = utf8_util.chars(lines[1])
  local last_char = first_line_chars[#first_line_chars]
  lu.assertNil(cjk_wrap.NO_END[last_char], "Line 1 ends with opening bracket: " .. last_char)
end

function TestCJKWrap:testKeepsDoubleDashAndEllipsisTogether()
  local text = "热一下再吃——早点睡……明天见。"
  local lines = cjk_wrap.wrap(text, 144, measure_24) -- 6 CJK chars
  lu.assertEquals(table.concat(lines), text)
  for _, line in ipairs(lines) do
    -- Should never start with a lone "—" or "…" or break the pair.
    local chars = utf8_util.chars(line)
    lu.assertNotEquals(chars[1], "—")
    lu.assertNotEquals(chars[1], "…")
    lu.assertNotEquals(line:sub(-3), "—") -- check lone trailing dash if not paired
  end
end

function TestCJKWrap:testPreservesLatinWordsAndExplicitNewlines()
  local text = "按 Alt+Enter 切全屏\n\n按 C 坐下。"
  local lines = cjk_wrap.wrap(text, 192, measure_24)
  -- Must preserve the empty line from \n\n and keep Alt+Enter intact.
  local found_empty = false
  local found_alt_enter = false
  for _, line in ipairs(lines) do
    if line == "" then
      found_empty = true
    end
    if line:find("Alt+Enter", 1, true) then
      found_alt_enter = true
    end
  end
  lu.assertTrue(found_empty)
  lu.assertTrue(found_alt_enter)
end
