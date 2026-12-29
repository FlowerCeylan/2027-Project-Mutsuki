-- Complete item & perception-lens catalog for Night-2 Vertical Slice (Act 1 -> Act 2).
-- Every item alters Mutsuki's perception of the environment without hard-locking any path.
local items = {}

items.CHILDHOOD_IDS = {
  "umbrella",
  "crayon",
  "firefly_jar",
  "paper_crown",
  "mother_tape",
}

items.CATALOG = {
  umbrella = {
    id = "umbrella",
    act_origin = 1,
    ruin_map = "ruin_umbrella",
    ruin_label = "潮湿的空廊",
    forms = {
      [1] = {
        name = "母亲的旧伞",
        desc = "伞柄被握得有些发亮，撑开时雨声会变轻。",
        icon_col = 0,
        icon_row = 0,
        lens = {
          tint = { 1.05, 1.00, 0.94 },
          saturation = 1.04,
          warmth = 0.22,
          vignette = 0.14,
          crowd_distance = 18,
          rain_softness = 0.85,
          reveal_tag = "rain_reflection",
        },
      },
      [2] = {
        name = "断骨旧伞",
        desc = "有一根伞骨弯了，合起来时总多出一道缝。",
        icon_col = 0,
        icon_row = 1,
        lens = {
          tint = { 0.94, 0.97, 1.04 },
          saturation = 0.88,
          warmth = 0.04,
          vignette = 0.20,
          crowd_distance = 20,
          rain_softness = 0.45,
          reveal_tag = "rain_reflection",
        },
      },
    },
  },

  crayon = {
    id = "crayon",
    act_origin = 1,
    ruin_map = "ruin_crayon",
    ruin_label = "褪色的街角",
    forms = {
      [1] = {
        name = "蜡笔",
        desc = "几截用短了的蜡笔，纸壳边角有点卷起。",
        icon_col = 1,
        icon_row = 0,
        lens = {
          tint = { 1.05, 1.02, 0.97 },
          saturation = 1.18,
          warmth = 0.15,
          vignette = 0.12,
          crowd_distance = 16,
          reveal_tag = "doodle",
        },
      },
      [2] = {
        name = "空白画册",
        desc = "前面的页脚卷着，最后一页什么也没画。",
        icon_col = 1,
        icon_row = 1,
        lens = {
          tint = { 0.97, 0.97, 1.01 },
          saturation = 0.88,
          warmth = -0.02,
          vignette = 0.20,
          crowd_distance = 22,
          reveal_tag = "pencil_margin",
        },
      },
    },
  },

  firefly_jar = {
    id = "firefly_jar",
    act_origin = 1,
    ruin_map = "ruin_firefly_jar",
    ruin_label = "空瓶的田埂",
    forms = {
      [1] = {
        name = "萤火虫瓶",
        desc = "果酱玻璃瓶，盖子上扎了几个小孔，里面有两三点微光。",
        icon_col = 2,
        icon_row = 0,
        lens = {
          tint = { 1.08, 1.04, 0.90 },
          saturation = 1.08,
          warmth = 0.25,
          vignette = 0.05,
          crowd_distance = 16,
          reveal_tag = "firefly",
        },
      },
      [2] = {
        name = "深夜台灯",
        desc = "灯光只够照亮摊开的一页练习册。",
        icon_col = 2,
        icon_row = 1,
        lens = {
          tint = { 1.05, 1.01, 0.92 },
          saturation = 0.92,
          warmth = 0.14,
          vignette = 0.14,
          crowd_distance = 22,
          reveal_tag = "erased_notes",
        },
      },
    },
  },

  paper_crown = {
    id = "paper_crown",
    act_origin = 1,
    ruin_map = "ruin_paper_crown",
    ruin_label = "落灰的旧桌",
    forms = {
      [1] = {
        name = "纸王冠",
        desc = "生日那天用金纸折的，戴上去走路时会沙沙响。",
        icon_col = 3,
        icon_row = 0,
        lens = {
          tint = { 1.04, 1.01, 0.94 },
          saturation = 1.05,
          warmth = 0.10,
          vignette = 0.14,
          crowd_distance = 28,
        },
      },
      [2] = {
        name = "第一名的期待",
        desc = "红白布带很挺括。迎面走来的人都会自动往旁边让一步。",
        icon_col = 3,
        icon_row = 1,
        lens = {
          tint = { 0.94, 0.95, 1.04 },
          saturation = 0.78,
          warmth = -0.08,
          vignette = 0.26,
          crowd_distance = 56,
        },
      },
    },
  },

  mother_tape = {
    id = "mother_tape",
    act_origin = 1,
    ruin_map = "ruin_mother_tape",
    ruin_label = "散落的磁带",
    forms = {
      [1] = {
        name = "母亲的旧磁带",
        desc = "标签上的字有点淡了。安静的时候能听见一点哼唱。",
        icon_col = 4,
        icon_row = 0,
        lens = {
          tint = { 1.03, 0.99, 0.95 },
          saturation = 0.98,
          warmth = 0.12,
          vignette = 0.16,
          crowd_distance = 18,
          audio_layer = "amb_tape_hum",
          audio_pitch = 1.0,
          reveal_tag = "whisper_echo",
        },
      },
      [2] = {
        name = "卡带的磁带机",
        desc = "按下播放键，磁带走得很慢，声音偶尔会拉长。",
        icon_col = 4,
        icon_row = 1,
        lens = {
          tint = { 0.96, 0.95, 1.00 },
          saturation = 0.84,
          warmth = 0.02,
          vignette = 0.22,
          crowd_distance = 20,
          audio_layer = "amb_tape_hum",
          audio_pitch = 0.86,
          reveal_tag = "whisper_echo",
        },
      },
    },
  },

  report_card = {
    id = "report_card",
    act_origin = 2,
    forced = true,
    forms = {
      [2] = {
        name = "成绩单",
        desc = "对折过两次的纸。最后一题的草稿写满了一整张，答题卡上空着。",
        icon_col = 5,
        icon_row = 0,
        lens = {
          tint = { 0.92, 0.94, 1.02 },
          saturation = 0.72,
          warmth = -0.10,
          vignette = 0.28,
          crowd_distance = 30,
        },
      },
    },
  },

  half_earphone = {
    id = "half_earphone",
    act_origin = 2,
    forms = {
      [2] = {
        name = "半副耳机",
        desc = "白色的旧耳机线，放学路上总分着听的那一副。",
        icon_col = 5,
        icon_row = 1,
        lens = {
          tint = { 1.03, 1.01, 0.98 },
          saturation = 1.04,
          warmth = 0.12,
          vignette = 0.12,
          crowd_distance = 12,
          rain_softness = 0.70,
        },
      },
    },
  },
}

return items
