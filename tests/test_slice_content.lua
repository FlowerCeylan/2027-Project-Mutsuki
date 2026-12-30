-- Automated integrity & SPIRITUAL_CORE.md writing guardrail tests for full 7-night 《睦月》.
local lu = require("luaunit")
local items = require("src.content.mutsuki.items")
local reality = require("src.content.mutsuki.reality")
local maps = require("src.content.mutsuki.maps")
local endings = require("src.content.mutsuki.endings")
local hand_state = require("src.core.hand_state")

-- Forbidden abstract emotion words & forced crying phrases (SPIRITUAL_CORE.md).
local FORBIDDEN_WORDS = {
  "孤独",
  "抑郁",
  "压力",
  "难过",
  "痛苦",
  "绝望",
  "悲伤",
  "焦虑",
  "流泪",
  "哭了出来",
  "泪水",
  "哭泣",
  "跳下去",
  "坠落",
}

-- Meta-tutorial spoilers that should never leak into atmospheric world prose.
local FORBIDDEN_META_LEAKS = {
  "按 C",
  "按 Esc",
  "按 Z",
  "已记住",
}

-- Design-doc / programmer / mixed-language terms stripped from player-facing copy.
local FORBIDDEN_DESIGN_JARGON = {
  "遗址",
  "心象",
  "未锁定",
  "第一扇门",
  "第二扇门",
  "夜一",
  "夜二",
  "夜三",
  "夜四",
  "夜五",
  "夜六",
  "大晦日",
  "藤原さん",
  "仕事納め",
  "お疲れ様",
  "お世話になりました",
  "あけまして",
}

local utf8_util = require("src.core.utf8_util")
local function measure_small_12(s)
  local w = 0
  for _, ch in ipairs(utf8_util.chars(s or "")) do
    w = w + (#ch == 1 and 6 or 12)
  end
  return w
end

local function check_lines(lines, context)
  if not lines then
    return
  end
  for _, line in ipairs(lines) do
    for _, word in ipairs(FORBIDDEN_WORDS) do
      lu.assertNil(
        line:find(word, 1, true),
        "Forbidden word '" .. word .. "' in " .. context .. ": " .. line
      )
    end
    for _, leak in ipairs(FORBIDDEN_META_LEAKS) do
      lu.assertNil(
        line:find(leak, 1, true),
        "Meta-tutorial leak '" .. leak .. "' in " .. context .. ": " .. line
      )
    end
    for _, jargon in ipairs(FORBIDDEN_DESIGN_JARGON) do
      lu.assertNil(
        line:find(jargon, 1, true),
        "Design-doc jargon '" .. jargon .. "' in " .. context .. ": " .. line
      )
    end
  end
end

TestSliceContent = {}

function TestSliceContent:testAllEightMemoriesHaveIndependentRuinsAndTransforms()
  lu.assertEquals(#items.CHILDHOOD_IDS, 5)
  lu.assertEquals(#items.ACT2_NONFORCED_IDS, 3)

  for _, id in ipairs(items.CHILDHOOD_IDS) do
    local def = items.CATALOG[id]
    lu.assertNotNil(def)
    lu.assertNotNil(def.forms[1], "Missing Act 1 form: " .. id)
    lu.assertNotNil(def.forms[2], "Missing Act 2 form: " .. id)
    lu.assertNotNil(def.forms[3], "Missing Act 3 form: " .. id)
    lu.assertNotNil(maps.get(def.ruin_map), "Missing independent ruin map: " .. tostring(def.ruin_map))
    check_lines({
      def.forms[1].desc, def.forms[1].effect,
      def.forms[2].desc, def.forms[2].effect,
      def.forms[3].desc, def.forms[3].effect,
      def.sleep_pause,
    }, "item:" .. id)
  end

  for _, id in ipairs(items.ACT2_NONFORCED_IDS) do
    local def = items.CATALOG[id]
    lu.assertNotNil(def)
    lu.assertNotNil(def.forms[2], "Missing Act 2 form: " .. id)
    lu.assertNotNil(def.forms[3], "Missing Act 3 form: " .. id)
    lu.assertNotNil(maps.get(def.ruin_map), "Missing independent ruin map: " .. tostring(def.ruin_map))
    check_lines({
      def.forms[2].desc, def.forms[2].effect,
      def.forms[3].desc, def.forms[3].effect,
      def.sleep_pause,
    }, "item:" .. id)
  end

  -- Every item form across all 13 items must carry split desc + effect that fit inside modal width (436px).
  for id, def in pairs(items.CATALOG) do
    check_lines({ def.sleep_pause, def.ruin_label }, "catalog:" .. id)
    for act, form in pairs(def.forms) do
      lu.assertTrue(type(form.desc) == "string" and #form.desc > 0, "Missing desc on " .. id .. "@" .. act)
      lu.assertTrue(type(form.effect) == "string" and #form.effect > 0, "Missing effect on " .. id .. "@" .. act)
      check_lines({ form.name, form.desc, form.effect }, "form:" .. id .. "@" .. act)
      lu.assertTrue(
        measure_small_12(form.desc) <= 436,
        "form.desc exceeds 436px modal row width (" .. measure_small_12(form.desc) .. "px): " .. form.desc
      )
      lu.assertTrue(
        measure_small_12(form.effect) <= 436,
        "form.effect exceeds 436px modal row width (" .. measure_small_12(form.effect) .. "px): " .. form.effect
      )
    end
  end
end

function TestSliceContent:testAll26MapsDoorsSpawnsAudioAndTextGuardrails()
  local count = 0
  for map_id, m in pairs(maps.ALL) do
    count = count + 1
    check_lines({ m.title }, map_id .. ":title")
    lu.assertTrue(m.spawn.x >= 1 and m.spawn.x <= m.w, "Spawn X OOB in " .. map_id)
    lu.assertTrue(m.spawn.y >= 1 and m.spawn.y <= m.h, "Spawn Y OOB in " .. map_id)
    lu.assertFalse(m.solid[m.spawn.y][m.spawn.x], "Spawn is solid in " .. map_id)

    for _, d in ipairs(m.doors or {}) do
      if d.label then
        check_lines({ d.label }, map_id .. ":door_label")
      end
      if d.target_map then
        local target = maps.get(d.target_map)
        lu.assertNotNil(target, "Missing target_map: " .. tostring(d.target_map) .. " from " .. map_id)
        lu.assertFalse(
          target.solid[d.target_y][d.target_x],
          "Door from " .. map_id .. " lands on solid tile in " .. d.target_map
        )
      end
    end

    for _, p in ipairs(m.props or {}) do
      if p.item_id then
        lu.assertNotNil(items.CATALOG[p.item_id], "Unknown pickup item_id: " .. p.item_id)
      end
      check_lines(p.text, map_id .. ":" .. p.id)
    end
    for _, it in ipairs(m.interact_tiles or {}) do
      check_lines(it.text, map_id .. ":tile")
    end
    for _, npc in ipairs(m.npcs or {}) do
      check_lines(npc.text, map_id .. ":" .. npc.id)
    end

    for _, key in ipairs({ "bg_image", "fg_image" }) do
      if m[key] then
        local f = io.open(m[key], "rb")
        lu.assertNotNil(f, "Missing room image: " .. m[key])
        f:close()
      end
    end

    local function has_walkable_neighbor(tx, ty)
      local dirs = { { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }
      for _, d in ipairs(dirs) do
        local nx, ny = tx + d[1], ty + d[2]
        if nx >= 1 and nx <= m.w and ny >= 1 and ny <= m.h and not m.solid[ny][nx] then
          local blocked = false
          for _, p2 in ipairs(m.props or {}) do
            if p2.solid and p2.x == nx and p2.y == ny then
              blocked = true
              break
            end
          end
          if not blocked then
            return true
          end
        end
      end
      return false
    end

    for _, it in ipairs(m.interact_tiles or {}) do
      lu.assertTrue(
        has_walkable_neighbor(it.x, it.y),
        "Unreachable interact_tile in " .. map_id .. " at " .. it.x .. "," .. it.y
      )
    end
    for _, p in ipairs(m.props or {}) do
      if p.solid and (p.action or p.text or p.item_id) then
        lu.assertTrue(
          has_walkable_neighbor(p.x, p.y),
          "Unreachable interactive prop in " .. map_id .. ":" .. p.id
        )
      end
    end

    for _, key in ipairs({ "bgm", "ambient" }) do
      if m[key] then
        local path = "assets/audio/" .. m[key] .. ".wav"
        local f = io.open(path, "rb")
        lu.assertNotNil(f, "Missing audio file: " .. path)
        f:close()
      end
    end
  end
  lu.assertEquals(count, 29)

  -- All three dream bedrooms must wire the wake-up bed action so players can sleep back to reality.
  for _, bed_map in ipairs({ "childhood_bedroom", "adolescent_bedroom", "adult_bedroom" }) do
    local m = maps.get(bed_map)
    local has_dream_bed = false
    for _, p in ipairs(m.props or {}) do
      if p.action == "dream_bed" then
        has_dream_bed = true
      end
    end
    lu.assertTrue(has_dream_bed, "Missing dream_bed action in " .. bed_map)
  end
end

function TestSliceContent:testAllSevenNightsAndThreeEqualEndingsObeySpiritualCore()
  for n = 1, 7 do
    local nr = reality.get(n)
    lu.assertNotNil(nr)
    lu.assertNotNil(maps.get(nr.dream_map))
    check_lines({ nr.date_label, nr.calendar, nr.pothos, nr.window, nr.desk, nr.diary_saved }, "reality:night" .. n)
    check_lines(nr.phone(nil), "reality:phone" .. n)
  end

  local hs = hand_state.new(items.CATALOG)
  hs.act = 3
  hs.hand = { "umbrella", "hot_drink", "stray_cat", "phone", "father_note", "half_earphone", "firefly_jar" }
  for _, eid in ipairs({ "sleep", "routine", "mutsuki" }) do
    local lines = endings.build_sequence(eid, hs)
    lu.assertTrue(#lines >= 8)
    check_lines(lines, "ending:" .. eid)
  end
end
