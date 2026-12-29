local lu = require("luaunit")
local hand_state = require("src.core.hand_state")

local SAMPLE_CATALOG = {
  umbrella = {
    id = "umbrella",
    act_origin = 1,
    forms = {
      [1] = { name = "母亲的旧伞", lens = { warmth = 0.25, rain_softness = 0.8 } },
      [2] = { name = "断骨旧伞", lens = { warmth = 0.05, rain_softness = 0.4 } },
    },
  },
  crayon = {
    id = "crayon",
    act_origin = 1,
    forms = {
      [1] = { name = "蜡笔", lens = { reveal_tag = "doodle", saturation = 1.15 } },
      [2] = { name = "空白画册", lens = { reveal_tag = "pencil_margin", saturation = 0.9 } },
    },
  },
  firefly_jar = {
    id = "firefly_jar",
    act_origin = 1,
    forms = {
      [1] = { name = "萤火虫瓶", lens = { reveal_tag = "firefly", vignette = 0.06 } },
      [2] = { name = "深夜台灯", lens = { reveal_tag = "erased_notes", vignette = 0.12 } },
    },
  },
  paper_crown = {
    id = "paper_crown",
    act_origin = 1,
    forms = {
      [1] = { name = "纸王冠", lens = { crowd_distance = 24 } },
      [2] = { name = "第一名的期待", lens = { crowd_distance = 46, saturation = 0.82 } },
    },
  },
  mother_tape = {
    id = "mother_tape",
    act_origin = 1,
    forms = {
      [1] = { name = "母亲的旧磁带", lens = { audio_layer = "lullaby_soft" } },
      [2] = { name = "卡带的磁带机", lens = { audio_layer = "lullaby_warped" } },
    },
  },
  report_card = {
    id = "report_card",
    act_origin = 2,
    forced = true,
    forms = {
      [2] = { name = "成绩单", lens = { saturation = 0.72 } },
    },
  },
  work_badge = {
    id = "work_badge",
    act_origin = 3,
    forced = true,
    forms = {
      [3] = { name = "工牌（藤原）", lens = { saturation = 0.65, crowd_distance = 32 } },
    },
  },
}

TestHandState = {}

function TestHandState:testDoorOneCreatesIndependentRuinsAndTransformsCarriedItems()
  local st = hand_state.new(SAMPLE_CATALOG)
  for _, id in ipairs({ "umbrella", "crayon", "firefly_jar", "paper_crown", "mother_tape" }) do
    lu.assertTrue(st:collect_childhood_item(id))
  end

  -- Cannot pass Door 1 with wrong count.
  local ok_bad, err = st:pass_door_1({ "umbrella", "crayon" })
  lu.assertFalse(ok_bad)
  lu.assertEquals(err, "must_choose_exact_three")

  -- Choose 3 items; the other 2 MUST become independent ruins.
  local ok, left = st:pass_door_1(
    { "umbrella", "firefly_jar", "paper_crown" },
    { "umbrella", "crayon", "firefly_jar", "paper_crown", "mother_tape" }
  )
  lu.assertTrue(ok)
  lu.assertEquals(#left, 2)
  lu.assertTrue(st:has_ruin("crayon"))
  lu.assertTrue(st:has_ruin("mother_tape"))
  lu.assertFalse(st:has_ruin("umbrella"))

  -- All 3 carried items enter Act 2 intact AND automatically transform to Act 2 forms.
  lu.assertEquals(st.act, 2)
  lu.assertEquals(#st:get_held_ids(), 3)
  lu.assertEquals(st:get_item_form("paper_crown").name, "第一名的期待")
  lu.assertEquals(st:get_item_form("firefly_jar").name, "深夜台灯")
  st:select_active_item("paper_crown")
  lu.assertEquals(st:get_active_lens().crowd_distance, 46)
end

function TestHandState:testVisibleOverloadSqueezeForcesManualSetDown()
  local st = hand_state.new(SAMPLE_CATALOG)
  for _, id in ipairs({ "umbrella", "crayon", "firefly_jar", "paper_crown" }) do
    st:collect_childhood_item(id)
  end
  st:pass_door_1({ "umbrella", "firefly_jar", "paper_crown" })

  -- Report card is thrust into her hands (4/3 overload!).
  lu.assertTrue(st:inject_forced_item("report_card"))
  lu.assertEquals(#st:get_held_ids(), 4)
  lu.assertTrue(st:is_overloaded())
  lu.assertFalse(st:can_pass_doors())
  lu.assertTrue(st:move_speed_multiplier() < 0.7)

  -- Forced item cannot be dropped while locked.
  local ok_drop_forced, ferr = st:set_down_item("report_card")
  lu.assertFalse(ok_drop_forced)
  lu.assertEquals(ferr, "forced_item_locked")

  -- Player manually sets down one carried item -> overload clears & new independent ruin opens.
  lu.assertTrue(st:set_down_item("paper_crown"))
  lu.assertFalse(st:is_overloaded())
  lu.assertTrue(st:can_pass_doors())
  lu.assertTrue(st:has_ruin("paper_crown"))
  lu.assertEquals(#st:get_held_ids(), 3)
end

function TestHandState:testUnlockingForcedBurdenInAdulthood()
  local st = hand_state.new(SAMPLE_CATALOG)
  for _, id in ipairs({ "umbrella", "crayon", "firefly_jar" }) do
    st:collect_childhood_item(id)
  end
  st:pass_door_1({ "umbrella", "crayon", "firefly_jar" })
  st.act = 3
  st:inject_forced_item("work_badge")
  lu.assertFalse(st:set_down_item("work_badge"))
  lu.assertTrue(st:unlock_forced_item("work_badge"))
  lu.assertTrue(st:set_down_item("work_badge"))
  -- Forced burdens don't spawn childhood memory ruins.
  lu.assertFalse(st:has_ruin("work_badge"))
end

function TestHandState:testSitAnywhereStrictlyDecoupledFromAllState()
  local st = hand_state.new(SAMPLE_CATALOG)
  st:collect_childhood_item("umbrella")
  local before = st:to_snapshot()

  -- Sitting / burying face repeatedly leaves ZERO trace in saved/ending/door/flag state.
  for _ = 1, 50 do
    st:toggle_sit()
  end
  st:set_burying_face(true)
  lu.assertEquals(st:move_speed_multiplier(), 0.0)
  st:set_burying_face(false)

  local after = st:to_snapshot()
  lu.assertEquals(after, before)
end
