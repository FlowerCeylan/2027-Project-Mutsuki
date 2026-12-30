local lu = require("luaunit")
local hand_state = require("src.core.hand_state")

local SAMPLE_CATALOG = {
  umbrella = {
    id = "umbrella",
    act_origin = 1,
    ruin_map = "ruin_umbrella",
    forms = {
      [1] = { name = "母亲的旧伞", lens = { warmth = 0.25, rain_softness = 0.8 } },
      [2] = { name = "断骨旧伞", lens = { warmth = 0.05, rain_softness = 0.4 } },
      [3] = { name = "柜底的旧伞", lens = { warmth = 0.14, rain_softness = 0.7 } },
    },
  },
  crayon = {
    id = "crayon",
    act_origin = 1,
    ruin_map = "ruin_crayon",
    forms = {
      [1] = { name = "蜡笔", lens = { reveal_tag = "doodle", saturation = 1.15 } },
      [2] = { name = "空白画册", lens = { reveal_tag = "pencil_margin", saturation = 0.9 } },
      [3] = { name = "没发出的草图", lens = { reveal_tag = "pencil_margin", saturation = 0.94 } },
    },
  },
  firefly_jar = {
    id = "firefly_jar",
    act_origin = 1,
    ruin_map = "ruin_firefly_jar",
    forms = {
      [1] = { name = "萤火虫瓶", lens = { reveal_tag = "firefly", vignette = 0.06 } },
      [2] = { name = "深夜台灯", lens = { reveal_tag = "erased_notes", vignette = 0.12 } },
      [3] = { name = "晚归的暖窗", lens = { reveal_tag = "warm_window", vignette = 0.10 } },
    },
  },
  paper_crown = {
    id = "paper_crown",
    act_origin = 1,
    ruin_map = "ruin_paper_crown",
    forms = {
      [1] = { name = "纸王冠", lens = { crowd_distance = 24 } },
      [2] = { name = "第一名的期待", lens = { crowd_distance = 46, saturation = 0.82 } },
      [3] = { name = "褪色的旧折纸", lens = { crowd_distance = 18, saturation = 0.95 } },
    },
  },
  mother_tape = {
    id = "mother_tape",
    act_origin = 1,
    ruin_map = "ruin_mother_tape",
    forms = {
      [1] = { name = "母亲的旧磁带", lens = { audio_layer = "lullaby_soft" } },
      [2] = { name = "卡带的磁带机", lens = { audio_layer = "lullaby_warped" } },
      [3] = { name = "旧磁带", lens = { audio_layer = "lullaby_soft" } },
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
  half_earphone = {
    id = "half_earphone",
    act_origin = 2,
    ruin_map = "ruin_half_earphone",
    forms = {
      [2] = { name = "半副耳机", lens = { crowd_distance = 12 } },
      [3] = { name = "缠结的旧耳机", lens = { crowd_distance = 12 } },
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
  phone = {
    id = "phone",
    act_origin = 3,
    forced = true,
    forms = {
      [3] = { name = "手机", lens = { saturation = 0.78 } },
    },
  },
  hot_drink = {
    id = "hot_drink",
    act_origin = 3,
    forms = {
      [3] = { name = "便利店的热饮", lens = { warmth = 0.24 } },
    },
  },
}

TestHandState = {}

function TestHandState:testDoorOneCreatesIndependentRuinsAndTransformsCarriedItems()
  local st = hand_state.new(SAMPLE_CATALOG)
  for _, id in ipairs({ "umbrella", "crayon", "firefly_jar", "paper_crown", "mother_tape" }) do
    lu.assertTrue(st:collect_childhood_item(id))
  end

  local ok_bad, err = st:pass_door_1({ "umbrella", "crayon" })
  lu.assertFalse(ok_bad)
  lu.assertEquals(err, "must_choose_exact_three")

  local ok, left = st:pass_door_1(
    { "umbrella", "firefly_jar", "paper_crown" },
    { "umbrella", "crayon", "firefly_jar", "paper_crown", "mother_tape" }
  )
  lu.assertTrue(ok)
  lu.assertEquals(#left, 2)
  lu.assertTrue(st:has_ruin("crayon"))
  lu.assertTrue(st:has_ruin("mother_tape"))
  lu.assertFalse(st:has_ruin("umbrella"))

  lu.assertEquals(st.act, 2)
  lu.assertEquals(#st:get_held_ids(), 3)
  lu.assertEquals(st:get_item_form("paper_crown").name, "第一名的期待")
  lu.assertEquals(st:get_item_form("firefly_jar").name, "深夜台灯")
  st:select_active_item("paper_crown")
  lu.assertEquals(st:get_active_lens().crowd_distance, 46)
end

function TestHandState:testVisibleOverloadSqueezeAndDoorTwoIntoAct3()
  local st = hand_state.new(SAMPLE_CATALOG)
  for _, id in ipairs({ "umbrella", "crayon", "firefly_jar", "paper_crown" }) do
    st:collect_childhood_item(id)
  end
  st:pass_door_1({ "umbrella", "firefly_jar", "paper_crown" })

  -- Act 2 exam squeeze (4/3)
  lu.assertTrue(st:inject_forced_item("report_card"))
  lu.assertEquals(#st:get_held_ids(), 4)
  lu.assertTrue(st:is_overloaded())
  lu.assertFalse(st:can_pass_doors())
  lu.assertTrue(st:move_speed_multiplier() < 0.7)

  local ok_drop_forced, ferr = st:set_down_item("report_card")
  lu.assertFalse(ok_drop_forced)
  lu.assertEquals(ferr, "forced_item_locked")

  lu.assertTrue(st:set_down_item("paper_crown"))
  lu.assertFalse(st:is_overloaded())
  lu.assertTrue(st:has_ruin("paper_crown"))

  -- Discover Act 2 keepsake and cross Door 2 choosing 2 free memories.
  lu.assertTrue(st:discover_act2_item("half_earphone"))
  local ok2, left2 = st:pass_door_2({ "umbrella", "half_earphone" }, { "half_earphone" })
  lu.assertTrue(ok2)
  lu.assertEquals(#left2, 1)
  lu.assertTrue(st:has_ruin("firefly_jar"))
  lu.assertEquals(st.act, 3)
  lu.assertEquals(st.night, 5)
  lu.assertEquals(st:get_item_form("umbrella").name, "柜底的旧伞")
  lu.assertEquals(st:get_item_form("half_earphone").name, "缠结的旧耳机")

  -- Act 3 onboarding: work_badge + phone squeeze 2 memories -> 4/3 overload!
  lu.assertTrue(st:inject_forced_item("work_badge"))
  lu.assertTrue(st:inject_forced_item("phone"))
  lu.assertTrue(st:is_overloaded())
  lu.assertEquals(#st:get_held_ids(), 4)
  lu.assertTrue(st:set_down_item("half_earphone"))
  lu.assertTrue(st:has_ruin("half_earphone"))
  lu.assertFalse(st:is_overloaded())

  -- Finding oneself: unlock work_badge -> set it down -> pick up hot_drink!
  lu.assertFalse(st:set_down_item("work_badge"))
  lu.assertTrue(st:unlock_forced_item("work_badge"))
  lu.assertTrue(st:set_down_item("work_badge"))
  lu.assertFalse(st:has_ruin("work_badge"))
  lu.assertTrue(st:pick_up_hand_item("hot_drink"))
  lu.assertEquals(#st:get_held_ids(), 3)
end

function TestHandState:testSitAnywhereStrictlyDecoupledFromAllState()
  local st = hand_state.new(SAMPLE_CATALOG)
  st:collect_childhood_item("umbrella")
  local before = st:to_snapshot()

  for _ = 1, 50 do
    st:toggle_sit()
  end
  st:set_burying_face(true)
  lu.assertEquals(st:move_speed_multiplier(), 0.0)
  st:set_burying_face(false)

  local after = st:to_snapshot()
  lu.assertEquals(after, before)
end
