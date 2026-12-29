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
    check_lines({ def.forms[1].desc, def.forms[2].desc, def.forms[3].desc, def.sleep_pause }, "item:" .. id)
  end

  for _, id in ipairs(items.ACT2_NONFORCED_IDS) do
    local def = items.CATALOG[id]
    lu.assertNotNil(def)
    lu.assertNotNil(def.forms[2], "Missing Act 2 form: " .. id)
    lu.assertNotNil(def.forms[3], "Missing Act 3 form: " .. id)
    lu.assertNotNil(maps.get(def.ruin_map), "Missing independent ruin map: " .. tostring(def.ruin_map))
    check_lines({ def.forms[2].desc, def.forms[3].desc, def.sleep_pause }, "item:" .. id)
  end
end

function TestSliceContent:testAll26MapsDoorsSpawnsAudioAndTextGuardrails()
  local count = 0
  for map_id, m in pairs(maps.ALL) do
    count = count + 1
    lu.assertTrue(m.spawn.x >= 1 and m.spawn.x <= m.w, "Spawn X OOB in " .. map_id)
    lu.assertTrue(m.spawn.y >= 1 and m.spawn.y <= m.h, "Spawn Y OOB in " .. map_id)
    lu.assertFalse(m.solid[m.spawn.y][m.spawn.x], "Spawn is solid in " .. map_id)

    for _, d in ipairs(m.doors or {}) do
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
    check_lines({ nr.calendar, nr.pothos, nr.window, nr.desk, nr.diary_saved }, "reality:night" .. n)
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
