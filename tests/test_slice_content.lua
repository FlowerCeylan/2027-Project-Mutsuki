-- Automated content integrity & SPIRITUAL_CORE writing guardrail tests.
local lu = require("luaunit")
local items = require("src.content.slice_night2.items")
local maps = require("src.content.slice_night2.maps")

-- Writing guardrails from SPIRITUAL_CORE.md & NARRATIVE_ARCHITECTURE.md:
-- Zero abstract emotion words; never force Mutsuki to cry.
local FORBIDDEN_WORDS = {
  "孤独",
  "抑郁",
  "压力",
  "难过",
  "痛苦",
  "绝望",
  "流泪",
  "哭了出来",
  "泪水",
}

local function check_text_lines(lines, context)
  if not lines then
    return
  end
  for _, line in ipairs(lines) do
    for _, word in ipairs(FORBIDDEN_WORDS) do
      lu.assertNil(
        line:find(word, 1, true),
        "Forbidden word '" .. word .. "' found in " .. context .. ": " .. line
      )
    end
  end
end

TestSliceContent = {}

function TestSliceContent:testEveryChildhoodItemHasTransformAndDedicatedRuinMap()
  lu.assertEquals(#items.CHILDHOOD_IDS, 5)
  for _, id in ipairs(items.CHILDHOOD_IDS) do
    local def = items.CATALOG[id]
    lu.assertNotNil(def, "Missing catalog item: " .. id)
    lu.assertNotNil(def.forms[1], "Missing Act 1 form for: " .. id)
    lu.assertNotNil(def.forms[2], "Missing Act 2 transformed form for: " .. id)
    lu.assertNotEquals(def.forms[1].name, def.forms[2].name, "Item did not transform in Act 2: " .. id)
    lu.assertNotNil(def.ruin_map, "Missing ruin_map for: " .. id)
    lu.assertNotNil(maps.get(def.ruin_map), "Dedicated ruin map does not exist: " .. tostring(def.ruin_map))
    check_text_lines({ def.forms[1].desc, def.forms[2].desc }, "item:" .. id)
  end
end

function TestSliceContent:testAllDoorsAndSpawnsLandOnWalkableTiles()
  for map_id, m in pairs(maps.ALL) do
    -- Spawn must be inside map bounds and walkable.
    lu.assertTrue(m.spawn.x >= 1 and m.spawn.x <= m.w, "Spawn X out of bounds in " .. map_id)
    lu.assertTrue(m.spawn.y >= 1 and m.spawn.y <= m.h, "Spawn Y out of bounds in " .. map_id)
    lu.assertFalse(m.solid[m.spawn.y][m.spawn.x], "Spawn is solid in " .. map_id)

    for _, d in ipairs(m.doors or {}) do
      if d.target_map then
        local target = maps.get(d.target_map)
        lu.assertNotNil(target, "Door target_map missing: " .. tostring(d.target_map) .. " from " .. map_id)
        lu.assertTrue(d.target_x >= 1 and d.target_x <= target.w, "Door target_x OOB in " .. map_id)
        lu.assertTrue(d.target_y >= 1 and d.target_y <= target.h, "Door target_y OOB in " .. map_id)
        lu.assertFalse(
          target.solid[d.target_y][d.target_x],
          "Door from " .. map_id .. " lands on solid tile in " .. d.target_map
        )
      end
    end

    -- Every pickup references a valid item ID and sits on a walkable tile.
    for _, p in ipairs(m.props or {}) do
      if p.item_id then
        lu.assertNotNil(items.CATALOG[p.item_id], "Unknown pickup item_id: " .. p.item_id)
        lu.assertFalse(m.solid[p.y][p.x], "Pickup on solid tile in " .. map_id)
      end
      check_text_lines(p.text, map_id .. ":" .. p.id)
    end
    for _, it in ipairs(m.interact_tiles or {}) do
      check_text_lines(it.text, map_id .. ":tile")
    end
    for _, npc in ipairs(m.npcs or {}) do
      check_text_lines(npc.text, map_id .. ":" .. npc.id)
    end
  end
end

function TestSliceContent:testAllReferencedAudioFilesExistOnDisk()
  for map_id, m in pairs(maps.ALL) do
    for _, key in ipairs({ "bgm", "ambient" }) do
      local audio_name = m[key]
      if audio_name then
        local path = "assets/audio/" .. audio_name .. ".wav"
        local f = io.open(path, "rb")
        lu.assertNotNil(f, "Missing audio asset referenced by " .. map_id .. ": " .. path)
        f:close()
      end
    end
  end
end
