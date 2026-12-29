-- Complete 13-item catalog across Acts 1, 2, 3 and Final Night for 《睦月》.
-- Every memory alters Mutsuki's perception of her surroundings; none hard-locks a path or ending.
local items = {}

items.CHILDHOOD_IDS = {
  "umbrella",
  "crayon",
  "firefly_jar",
  "paper_crown",
  "mother_tape",
}

items.ACT2_NONFORCED_IDS = {
  "half_earphone",
  "rooftop_key",
  "father_note",
}

items.CATALOG = {
  -- === ACT 1: CHILDHOOD KEEPSAKES (All 5 have Act 1 -> Act 2 -> Act 3 transforms + dedicated ruins) ===
  umbrella = {
    id = "umbrella",
    act_origin = 1,
    ruin_map = "ruin_umbrella",
    ruin_label = "潮湿的空廊",
    sleep_pause = "旧伞在脚边自己轻轻撑开了一点，带着淡淡的樟脑味。",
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
      [3] = {
        name = "柜底的旧伞",
        desc = "从出租屋玄关柜底翻出来的，撑开时有一点樟脑味。",
        icon_col = 0,
        icon_row = 1,
        lens = {
          tint = { 0.98, 0.99, 1.03 },
          saturation = 0.94,
          warmth = 0.12,
          vignette = 0.16,
          crowd_distance = 18,
          rain_softness = 0.72,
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
    sleep_pause = "相册屏幕暗了一下，那张没发出的旧草图停在画面中央。",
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
      [3] = {
        name = "没发出的草图",
        desc = "手机相册最底下存着的一张旧画，水泥墙角会显出淡粉笔痕。",
        icon_col = 1,
        icon_row = 1,
        lens = {
          tint = { 1.01, 1.00, 0.99 },
          saturation = 0.96,
          warmth = 0.06,
          vignette = 0.18,
          crowd_distance = 18,
          reveal_tag = "doodle",
        },
      },
    },
  },

  firefly_jar = {
    id = "firefly_jar",
    act_origin = 1,
    ruin_map = "ruin_firefly_jar",
    ruin_label = "空瓶的田埂",
    sleep_pause = "手心那一点微弱的暖光晃了一下，照亮了床角一寸地板。",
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
      [3] = {
        name = "晚归的暖窗",
        desc = "夜深回家时，整栋楼里还亮着的那一点黄光。",
        icon_col = 2,
        icon_row = 1,
        lens = {
          tint = { 1.06, 1.02, 0.93 },
          saturation = 0.98,
          warmth = 0.18,
          vignette = 0.10,
          crowd_distance = 18,
          reveal_tag = "warm_window",
        },
      },
    },
  },

  paper_crown = {
    id = "paper_crown",
    act_origin = 1,
    ruin_map = "ruin_paper_crown",
    ruin_label = "落灰的旧桌",
    sleep_pause = "褪色的旧折纸从指缝滑落，轻轻停在脚边。",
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
      [3] = {
        name = "褪色的旧折纸",
        desc = "金箔已经磨掉了，只是一张轻飘飘的旧纸。",
        icon_col = 3,
        icon_row = 1,
        lens = {
          tint = { 0.98, 0.98, 0.99 },
          saturation = 0.92,
          warmth = 0.0,
          vignette = 0.18,
          crowd_distance = 18,
        },
      },
    },
  },

  mother_tape = {
    id = "mother_tape",
    act_origin = 1,
    ruin_map = "ruin_mother_tape",
    ruin_label = "散落的磁带",
    sleep_pause = "旧磁带里沙沙响了两秒，飘出一小节断掉的哼唱。",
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
      [3] = {
        name = "旧磁带",
        desc = "放了十九年的旧卡带，边缘有一道细小的划痕。",
        icon_col = 4,
        icon_row = 0,
        lens = {
          tint = { 1.01, 0.99, 0.97 },
          saturation = 0.94,
          warmth = 0.08,
          vignette = 0.18,
          crowd_distance = 18,
          audio_layer = "amb_tape_hum",
          audio_pitch = 0.96,
          reveal_tag = "whisper_echo",
        },
      },
    },
  },

  -- === ACT 2: ADOLESCENT FORCED BURDEN & KEEPSAKES ===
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
    ruin_map = "ruin_half_earphone",
    ruin_label = "缠结的旧线",
    sleep_pause = "半副耳机里传来极轻的电流声，像是有人还在另一头听着歌。",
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
          rain_softness = 0.75,
        },
      },
      [3] = {
        name = "缠结的旧耳机",
        desc = "接口有点松了，戴上时电车的响声会隔远一点。",
        icon_col = 5,
        icon_row = 1,
        lens = {
          tint = { 1.00, 1.01, 1.00 },
          saturation = 0.98,
          warmth = 0.08,
          vignette = 0.14,
          crowd_distance = 12,
          rain_softness = 0.80,
        },
      },
    },
  },

  rooftop_key = {
    id = "rooftop_key",
    act_origin = 2,
    ruin_map = "ruin_rooftop_key",
    ruin_label = "生锈的铁门",
    sleep_pause = "生锈的旧钥匙在衣袋里轻轻碰响了一声。",
    forms = {
      [2] = {
        name = "天台钥匙",
        desc = "拴着旧棉绳的黄铜钥匙，握在手里凉凉的。",
        icon_col = 0,
        icon_row = 2,
        lens = {
          tint = { 1.04, 1.02, 1.06 },
          saturation = 1.06,
          warmth = 0.06,
          vignette = 0.08,
          crowd_distance = 16,
        },
      },
      [3] = {
        name = "生锈的旧钥匙",
        desc = "早就打不开任何门了，拿着时走廊里会有一点傍晚的风感。",
        icon_col = 0,
        icon_row = 2,
        lens = {
          tint = { 1.00, 1.01, 1.04 },
          saturation = 0.96,
          warmth = 0.04,
          vignette = 0.10,
          crowd_distance = 16,
        },
      },
    },
  },

  father_note = {
    id = "father_note",
    act_origin = 2,
    ruin_map = "ruin_father_note",
    ruin_label = "褪色的便签",
    sleep_pause = "折旧的便签纸角蹭过指腹，上面还留着圆珠笔的压痕。",
    forms = {
      [2] = {
        name = "父亲的纸条",
        desc = "浅黄色便签，写着工整的一行字：「热一下再吃，早点睡。」",
        icon_col = 1,
        icon_row = 2,
        lens = {
          tint = { 1.06, 1.02, 0.93 },
          saturation = 1.00,
          warmth = 0.18,
          vignette = 0.12,
          crowd_distance = 18,
        },
      },
      [3] = {
        name = "折旧的便签",
        desc = "折痕已经发白，放进外套口袋里刚好贴着掌心。",
        icon_col = 1,
        icon_row = 2,
        lens = {
          tint = { 1.04, 1.01, 0.94 },
          saturation = 0.98,
          warmth = 0.15,
          vignette = 0.13,
          crowd_distance = 18,
        },
      },
    },
  },

  -- === ACT 3: ADULTHOOD FORCED BURDENS & NEW KEEPSAKES ===
  work_badge = {
    id = "work_badge",
    act_origin = 3,
    forced = true,
    sleep_pause = "塑料工牌垂下来，轻轻敲在床沿上。",
    forms = {
      [3] = {
        name = "工牌（藤原）",
        desc = "挂绳勒得颈后发凉。刷过闸机时从不会卡住。",
        icon_col = 2,
        icon_row = 2,
        lens = {
          tint = { 0.92, 0.95, 1.02 },
          saturation = 0.68,
          warmth = -0.10,
          vignette = 0.25,
          crowd_distance = 32,
        },
      },
    },
  },

  phone = {
    id = "phone",
    act_origin = 3,
    forced = true,
    sleep_pause = "脚边的手机安静地震动了一声，屏幕亮起又暗下去。",
    sleep_sfx = "sfx_phone_vibe",
    forms = {
      [3] = {
        name = "手机",
        desc = "工作群的消息和父亲的简短问候都停在同一个屏幕上。",
        icon_col = 3,
        icon_row = 2,
        lens = {
          tint = { 0.94, 0.96, 1.03 },
          saturation = 0.80,
          warmth = -0.05,
          vignette = 0.22,
          crowd_distance = 22,
        },
      },
    },
  },

  hot_drink = {
    id = "hot_drink",
    act_origin = 3,
    sleep_pause = "罐装热饮还剩最后一点余温，贴在手心里暖暖的。",
    forms = {
      [3] = {
        name = "便利店的热饮",
        desc = "刚从保温柜里拿出来的铁罐，隔着手套也能感到热气。",
        icon_col = 4,
        icon_row = 2,
        lens = {
          tint = { 1.07, 1.01, 0.93 },
          saturation = 1.05,
          warmth = 0.26,
          vignette = 0.10,
          crowd_distance = 16,
        },
      },
    },
  },

  stray_cat = {
    id = "stray_cat",
    act_origin = 3,
    sleep_pause = "灰猫低低叫了一声，用头轻轻顶了顶她的脚踝。",
    sleep_sfx = "sfx_cat",
    forms = {
      [3] = {
        name = "楼下的猫",
        desc = "总蹲在便利店自动贩卖机旁的灰猫，走慢一点就会跟过来。",
        icon_col = 5,
        icon_row = 2,
        lens = {
          tint = { 1.03, 1.01, 0.96 },
          saturation = 1.04,
          warmth = 0.16,
          vignette = 0.12,
          crowd_distance = 14,
        },
      },
    },
  },
}

return items
