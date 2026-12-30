-- Complete 13-item catalog across Acts 1, 2, 3 and Final Night for 《睦月》.
-- Every item separates concrete memory prose (`desc`) from accurate gameplay perception (`effect`).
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
  -- === ACT 1: CHILDHOOD KEEPSAKES (All 5 have Act 1 -> Act 2 -> Act 3 transforms + dedicated spaces) ===
  umbrella = {
    id = "umbrella",
    act_origin = 1,
    ruin_map = "ruin_umbrella",
    ruin_label = "潮湿的空廊",
    sleep_pause = "脚边的旧伞自己松开了一扣，散出一点收纳柜里的樟脑味。",
    forms = {
      [1] = {
        name = "母亲的旧伞",
        desc = "木伞柄被手掌摩挲得发亮，伞面宽得能把你整个人罩在下面。",
        effect = "握在手心：雨势与雨声变缓，能看清积水里的倒影。",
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
        desc = "有一根铁骨弯了，收拢搭扣时总留着一道合不严的缝。",
        effect = "握在手心：雨声隔远一些，低头能看见积水里的光影。",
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
        desc = "搬来出租屋后一直塞在玄关鞋柜最里层，布面带着陈年樟脑味。",
        effect = "握在手心：风雪与雨声变缓，视野添一点暖色。",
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
    sleep_pause = "口袋里的手机屏幕暗了一下，那张没发出去的旧草图停在相册最底下。",
    forms = {
      [1] = {
        name = "蜡笔",
        desc = "几截画秃了的油画棒，裹在外面的纸卷破了边，指尖一碰就沾上颜色。",
        effect = "握在手心：四周色彩更鲜亮，能看见墙角留下的涂鸦。",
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
        desc = "前半本画满了速写，升入高三后翻开的那一页一直空着。",
        effect = "握在手心：周围颜色淡下去，擦肩走过的人会隔开半步。",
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
        desc = "相册最底下存着的一张旧照片，拍的是多年前画在纸角的小房子。",
        effect = "握在手心：冷灰色的街面柔和一点，能辨认墙角旧涂鸦。",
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
    sleep_pause = "掌心里那一点黄光闪了一下，照亮了床角一寸木地板。",
    forms = {
      [1] = {
        name = "萤火虫瓶",
        desc = "洗净的果酱玻璃瓶，铁皮盖上拿钉子扎了几个透气孔，瓶底亮着两三点黄绿的光。",
        effect = "握在手心：暗处变亮，能照见草丛石阶上的字迹。",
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
        desc = "铝制灯罩烤得温热，光圈刚好罩住摊开的一页习题册。",
        effect = "握在手心：暖光照亮近处，能看清书桌边擦淡的铅笔痕。",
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
        desc = "加完班走回公寓楼下时，抬头看见某户窗帘后还亮着的一盏黄灯。",
        effect = "握在手心：夜色没那么暗冷，能望见远处楼上亮着的窗。",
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
    sleep_pause = "磨掉金箔的旧折纸从你指缝滑下来，落在鞋尖旁边。",
    forms = {
      [1] = {
        name = "纸王冠",
        desc = "生日那天用包装金纸折成的王冠，尺寸偏大，走快一点就会滑到眉骨上。",
        effect = "握在手心：迎面走来的行人会主动替你让开路。",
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
        desc = "熨得笔挺的红白布带，别在袖口上端端正正，没有一道褶皱。",
        effect = "握在手心：视野收紧发冷，周围的人远远避开你。",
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
        desc = "夹在旧书页里带过来的折纸，表面的金粉早磨没了，只剩普通白纸的纹理。",
        effect = "握在手心：不再让人退避，四周回到平静的灰白。",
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
    sleep_pause = "旧磁带在掌心里沙沙响了两秒，飘出半句断掉的哼唱。",
    forms = {
      [1] = {
        name = "母亲的旧磁带",
        desc = "白色贴纸上的圆珠笔字迹褪了一半，A面录着做晚饭时随口哼的调子。",
        effect = "握在手心：走动时耳边会浮起一段熟悉的旧哼唱。",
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
        desc = "电池仓盖用透明胶带粘着，按下播放键后齿轮转得很吃力。",
        effect = "握在手心：耳边伴着转速变慢、略微走调的磁带哼唱。",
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
        desc = "身边早没有能放磁带的机器了，透明外壳上留着一道细长的划痕。",
        effect = "握在手心：安静下来时，能听见磁带里断续的旧哼唱。",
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
        desc = "对折过两次的打印纸。最后一题在草稿纸上算满了整页，答题卡上空着。",
        effect = "攥在手心：四周褪成冷色，视野变窄，旁人会自动拉开距离。",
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
    sleep_pause = "半副耳机里传出一声很轻的底噪，像有人在另一头按下了暂停。",
    forms = {
      [2] = {
        name = "半副耳机",
        desc = "泛黄的白色有线耳机，放学路上总是一人分一只塞在耳朵里。",
        effect = "握在手心：雨声与杂音退后，经过身旁的人会放慢脚步。",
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
        desc = "插头胶皮有些松动，绕成一团收在通勤包侧袋里。",
        effect = "握在手心：隔开电车与通道的嘈杂，身旁行人不再显得拥挤。",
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
    sleep_pause = "衣袋里的旧黄铜钥匙磕在纽扣上，发出一声脆响。",
    forms = {
      [2] = {
        name = "天台钥匙",
        desc = "拴着脱线棉绳的黄铜钥匙，金属齿边带一点铁锈味。",
        effect = "握在手心：压抑的暗角退开，视野变得开阔通透。",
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
        desc = "毕业时忘了还回去的一把旧钥匙，现在已经对不上任何锁孔。",
        effect = "握在手心：四周的局促感散开一些，视野更敞亮。",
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
    sleep_pause = "外套口袋里的便签纸角蹭过你指腹，圆珠笔印出的凹痕还在。",
    forms = {
      [2] = {
        name = "父亲的纸条",
        desc = "压在饭盒底下的浅黄便签，字写得一笔一画：「热一下再吃，早点睡。」",
        effect = "握在手心：冷暗的房间里透出一层稳定的暖黄光色。",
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
        desc = "顺手夹进卡包隔层带了多年，十字折痕已经磨得起毛发白。",
        effect = "握在手心：灰冷的夜色缓和下来，视线带一点暖意。",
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
    sleep_pause = "挂在胸前的塑料工牌垂下来，磕在床沿木板上。",
    forms = {
      [3] = {
        name = "工牌（藤原）",
        desc = "蓝色织物挂绳贴着后颈发凉，透明卡套里印着证件照和「藤原」二字。",
        effect = "攥在手心：画面褪成灰冷，视野收紧，所有人都与你保持距离。",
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
    sleep_pause = "手机在你手边震了一下，锁屏亮起几秒，又自己熄灭了。",
    sleep_sfx = "sfx_phone_vibe",
    forms = {
      [3] = {
        name = "手机",
        desc = "常年开着震动模式。工作群的回复和父亲的问候上下叠在同一块通知栏里。",
        effect = "攥在手心：屏幕冷光压低四周色彩，走近的人会略微避让。",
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
    sleep_pause = "铁罐里还剩最后一点余温，贴着你发凉的指节。",
    forms = {
      [3] = {
        name = "便利店的热饮",
        desc = "刚从收银台旁保温柜取出的铁罐红茶，烫得需要两只手换着拿。",
        effect = "握在手心：驱散画面的灰冷与暗角，四周恢复暖色。",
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
    sleep_pause = "脚边的灰猫短促地叫了一声，用鼻尖顶了顶你的脚踝。",
    sleep_sfx = "sfx_cat",
    forms = {
      [3] = {
        name = "楼下的猫",
        desc = "总守在自动贩卖机散热口边的短毛灰猫，左耳尖缺了一小块。",
        effect = "跟在脚边：灰猫会一路跟着你走，夜色柔和，行人经过时不再匆忙。",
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
