-- All 26 handcrafted spaces for complete 7-night 《睦月》:
--   - Reality: apartment (7-night evolving 1K room), apartment_morning (Jan 1 dawn epilogue)
--   - Act 1 (Childhood): childhood_bedroom, childhood_nexus, summer_ridge, rain_veranda, crayon_lane, farewell_veranda
--   - Act 2 (Adolescence): adolescent_bedroom, adolescent_nexus, exam_classroom, redpen_alley, rooftop_dusk
--   - Act 3 (Adulthood): adult_bedroom, adult_nexus, subway_loop, cubicle_sea, convenience_store, gray_snow_street
--   - Final Night (Omisoka): final_courtyard, farewell_room
--   - 8 Dedicated Independent Ruins: ruin_umbrella, ruin_crayon, ruin_firefly_jar, ruin_paper_crown,
--     ruin_mother_tape, ruin_half_earphone, ruin_rooftop_key, ruin_father_note
local maps = {}

local CHAR_TILE = {
  [" "] = { id = 1, solid = true },
  ["a"] = { id = 2, solid = false },
  ["A"] = { id = 17, solid = true },
  ["t"] = { id = 3, solid = false },
  ["S"] = { id = 18, solid = true },
  ["n"] = { id = 4, solid = false },
  ["N"] = { id = 19, solid = true },
  ["g"] = { id = 5, solid = false },
  ["H"] = { id = 26, solid = true },
  ["p"] = { id = 6, solid = false },
  ["W"] = { id = 29, solid = true },
  ["r"] = { id = 7, solid = false },
  ["R"] = { id = 31, solid = true },
  ["c"] = { id = 8, solid = false },
  ["C"] = { id = 28, solid = true },
  ["f"] = { id = 9, solid = false },
  ["F"] = { id = 21, solid = true },
  ["d"] = { id = 10, solid = false },
  ["D"] = { id = 23, solid = true },
  ["e"] = { id = 11, solid = false },
  ["B"] = { id = 24, solid = true },
  ["o"] = { id = 12, solid = false },
  ["O"] = { id = 27, solid = true },
  ["u"] = { id = 13, solid = false },
  ["X"] = { id = 32, solid = true },
  ["v"] = { id = 14, solid = false },
  ["K"] = { id = 49, solid = true },
  ["w"] = { id = 15, solid = false },
  ["L"] = { id = 51, solid = true },
  ["q"] = { id = 16, solid = false },
  ["G"] = { id = 22, solid = true },
  ["m"] = { id = 20, solid = true },
  ["z"] = { id = 25, solid = true },
  ["h"] = { id = 30, solid = true },
  -- Expanded Act 2/3/Final Night tiles
  ["i"] = { id = 55, solid = false }, -- red-pen alley pavement
  ["s"] = { id = 56, solid = false }, -- subway floor
  ["T"] = { id = 57, solid = true },  -- subway lit window wall
  ["k"] = { id = 60, solid = false }, -- cubicle sea floor
  ["b"] = { id = 62, solid = false }, -- convenience store floor
  ["y"] = { id = 65, solid = false }, -- gray snow street
  ["Y"] = { id = 66, solid = false }, -- final snowy courtyard ground
  ["U"] = { id = 67, solid = true },  -- final unlocked farewell door
  ["M"] = { id = 68, solid = true },  -- final morning window (睦月)
  ["J"] = { id = 71, solid = false }, -- Jan 1 sunlit apartment floor
  ["Q"] = { id = 75, solid = true },  -- Second Door luminous frame
  ["V"] = { id = 76, solid = true },  -- subway sliding door
}

local function compile_grid(rows)
  local h = #rows
  local w = #rows[1]
  local tiles = {}
  local solid = {}
  for y = 1, h do
    tiles[y] = {}
    solid[y] = {}
    local row = rows[y]
    assert(#row == w, "Inconsistent map row width at row " .. y)
    for x = 1, w do
      local ch = row:sub(x, x)
      local def = assert(CHAR_TILE[ch], "Unknown map legend char: " .. ch)
      tiles[y][x] = def.id
      solid[y][x] = def.solid
    end
  end
  return { w = w, h = h, tiles = tiles, solid = solid }
end

local RAW_MAPS = {
  -- ==========================================================================
  -- REALITY: 1K RENTED APARTMENT (Nights 1..7) & JAN 1 MORNING EPILOGUE
  -- ==========================================================================
  apartment = {
    id = "apartment",
    title = "出租屋",
    realm = "reality",
    bgm = "bgm_apartment",
    weather = "none",
    bg_image = "assets/rooms/apartment.png",
    fg_image = "assets/rooms/apartment_fg.png",
    pillow_pos = { x = 19, y = 26 },
    spawn = { x = 7, y = 6 },
    grid = {
      "AAAAAAAAAAAAAA",
      "AAAAAAAAAAAAAA",
      "AaaaaaaaaaaaaA",
      "AaaaaaaaaaaaaA",
      "AaaaaaaaaaaaaA",
      "AaaaaaaaaaaaaA",
      "AaaaaaaaaaaaaA",
      "AaaaaaaaaaaaaA",
      "AaaaaaaaaaaaaA",
      "AAAAAAAAAAAAAA",
    },
    props = {
      { id = "bed_tl", tile = 33, x = 2, y = 3, solid = true },
      { id = "bed_tr", tile = 33, x = 3, y = 3, solid = true },
      { id = "bed_bl", tile = 34, x = 2, y = 4, solid = true, action = "reality_bed", label = "床" },
      { id = "bed_br", tile = 34, x = 3, y = 4, solid = true, action = "reality_bed", label = "床" },
      { id = "nightstand", tile = 36, x = 4, y = 3, solid = true, action = "reality_phone", label = "手机" },
      { id = "pothos", tile = 37, x = 6, y = 3, solid = true, action = "reality_pothos", label = "绿萝" },
      { id = "desk_l", tile = 35, x = 10, y = 3, solid = true, action = "reality_desk", label = "书桌" },
      { id = "desk_r", tile = 35, x = 11, y = 3, solid = true, action = "reality_desk", label = "书桌" },
      { id = "bookshelf_l", tile = 35, x = 12, y = 3, solid = true, label = "书架",
        text = { "旧参考书和几本翻皱了的平装书挤在一起，顶上放着没拆完的纸箱。" } },
      { id = "bookshelf_r", tile = 35, x = 13, y = 3, solid = true, label = "书架",
        text = { "旧参考书和几本翻皱了的平装书挤在一起，顶上放着没拆完的纸箱。" } },
      { id = "fridge_top", tile = 35, x = 13, y = 5, solid = true, label = "小冰箱",
        text = { "小冰箱发出很轻的嗡嗡声，上面摆着烧水壶。" } },
      { id = "fridge_bot", tile = 35, x = 13, y = 6, solid = true, label = "小冰箱",
        text = { "冰箱门上贴着两枚旧磁铁。" } },
      { id = "genkan_l", tile = 38, x = 2, y = 9, solid = true, label = "玄关",
        text = { "玄关摆着一双擦干净的黑色皮鞋，伞桶里靠着一把旧伞。" } },
      { id = "genkan_r", tile = 38, x = 3, y = 9, solid = true, label = "玄关",
        text = { "玄关摆着一双擦干净的黑色皮鞋，伞桶里靠着一把旧伞。" } },
    },
    interact_tiles = {
      { x = 5, y = 2, action = "reality_window", label = "窗" },
      { x = 8, y = 2, action = "reality_calendar", label = "日历" },
    },
    npcs = {},
    doors = {},
  },

  apartment_morning = {
    id = "apartment_morning",
    title = "1月1日 · 清晨",
    realm = "morning",
    bgm = "bgm_morning",
    weather = "dust",
    bg_image = "assets/rooms/apartment_morning.png",
    fg_image = "assets/rooms/apartment_morning_fg.png",
    spawn = { x = 7, y = 6 },
    grid = {
      "AAAAAAAAAAAAAA",
      "AAAAAAAAAAAAAA",
      "AaaaaaaaaaaaaA",
      "AaaaaaaaaaaaaA",
      "AaaaaaaaaaaaaA",
      "AaaaaaaaaaaaaA",
      "AaaaaaaaaaaaaA",
      "AaaaaaaaaaaaaA",
      "AaaaaaaaaaaaaA",
      "AAAAAAAAAAAAAA",
    },
    props = {
      { id = "m_bed_tl", tile = 33, x = 2, y = 3, solid = true },
      { id = "m_bed_tr", tile = 33, x = 3, y = 3, solid = true },
      { id = "m_bed_bl", tile = 34, x = 2, y = 4, solid = true },
      { id = "m_bed_br", tile = 34, x = 3, y = 4, solid = true },
      { id = "m_phone", tile = 36, x = 4, y = 3, solid = true },
      { id = "m_pothos", tile = 37, x = 6, y = 3, solid = true },
      { id = "m_desk_l", tile = 35, x = 10, y = 3, solid = true },
      { id = "m_desk_r", tile = 35, x = 11, y = 3, solid = true },
    },
    interact_tiles = {},
    npcs = {},
    doors = {},
  },

  -- ==========================================================================
  -- ACT 1: CHILDHOOD (Nights 1 & 2)
  -- ==========================================================================
  childhood_bedroom = {
    id = "childhood_bedroom",
    title = "梦中的和室 · 童年",
    realm = "dream_childhood",
    bgm = "bgm_childhood",
    weather = "dust",
    bg_image = "assets/rooms/childhood_bedroom.png",
    fg_image = "assets/rooms/childhood_bedroom_fg.png",
    spawn = { x = 6, y = 6 },
    grid = {
      "SSSSSSSSSSSS",
      "SSSSSmSSSSSS",
      "SttttttttttS",
      "SttttttttttS",
      "SttttttttttS",
      "SttttttttttS",
      "SttttttttttS",
      "SttttttttttS",
      "SttttttttttS",
      "SSSSSSSSSSSS",
    },
    props = {
      { id = "child_bed_tl", tile = 33, x = 2, y = 4, solid = true, action = "dream_bed", label = "被褥" },
      { id = "child_bed_tr", tile = 33, x = 3, y = 4, solid = true, action = "dream_bed", label = "被褥" },
      { id = "child_bed_bl", tile = 34, x = 2, y = 5, solid = true, action = "dream_bed", label = "被褥" },
      { id = "child_bed_br", tile = 34, x = 3, y = 5, solid = true, action = "dream_bed", label = "被褥" },
      { id = "child_desk_l", tile = 35, x = 9, y = 4, solid = true, label = "矮桌",
        text = { "矮桌上摊着一本画画本，旁边放着一只削得很短的铅笔。" } },
      { id = "child_desk_r", tile = 35, x = 10, y = 4, solid = true, label = "矮桌",
        text = { "矮桌上摊着一本画画本，旁边放着一只削得很短的铅笔。" } },
      { id = "child_shelf_tl", tile = 35, x = 2, y = 8, solid = true, label = "旧书架",
        text = { "矮书架里插着几本翻旧了的绘本，书脊颜色还很鲜亮。" } },
      { id = "child_shelf_tr", tile = 35, x = 3, y = 8, solid = true, label = "旧书架",
        text = { "矮书架里插着几本翻旧了的绘本，书脊颜色还很鲜亮。" } },
      { id = "child_shelf_bl", tile = 35, x = 2, y = 9, solid = true },
      { id = "child_shelf_br", tile = 35, x = 3, y = 9, solid = true, label = "旧书架",
        text = { "矮书架里插着几本翻旧了的绘本，书脊颜色还很鲜亮。" } },
      { id = "child_basket_tl", tile = 35, x = 10, y = 8, solid = true, label = "藤编玩具筐",
        text = { "藤编筐里塞着旧毛绒玩具和几块积木，旁边滚着一颗暗红色的皮球。" } },
      { id = "child_basket_tr", tile = 35, x = 11, y = 8, solid = true, label = "藤编玩具筐",
        text = { "藤编筐里塞着旧毛绒玩具和几块积木，旁边滚着一颗暗红色的皮球。" } },
      { id = "child_basket_bl", tile = 35, x = 10, y = 9, solid = true, label = "藤编玩具筐",
        text = { "藤编筐里塞着旧毛绒玩具和几块积木，旁边滚着一颗暗红色的皮球。" } },
      { id = "child_basket_br", tile = 35, x = 11, y = 9, solid = true },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 2, target_map = "childhood_nexus", target_x = 8, target_y = 9, label = "门厅" },
    },
  },

  childhood_nexus = {
    id = "childhood_nexus",
    title = "门厅 · 童年",
    realm = "dream_childhood",
    bgm = "bgm_childhood",
    weather = "dust",
    spawn = { x = 8, y = 9 },
    grid = {
      "NNNNNNNGNNNNNNN",
      "NnnnnnnqnnnnnnN",
      "NmNNNNnqnNNNNmN",
      "NnnnnnnqnnnnnnN",
      "NnnnnnnnnnnnnnN",
      "NmNNNNnnnNNNNmN",
      "NnnnnnnnnnnnnnN",
      "NnnnnnnnnnnnnnN",
      "NnnnnnnnnnnnnnN",
      "NnnnnnnnnnnnnnN",
      "NNNNNNNmNNNNNNN",
    },
    props = {},
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 8, y = 11, target_map = "childhood_bedroom", target_x = 6, target_y = 3, label = "和室" },
      { x = 2, y = 6, target_map = "summer_ridge", target_x = 8, target_y = 9, label = "夏夜田埂" },
      { x = 14, y = 6, target_map = "rain_veranda", target_x = 2, target_y = 5, label = "雨檐廊下" },
      { x = 2, y = 3, target_map = "crayon_lane", target_x = 8, target_y = 9, label = "蜡笔街巷" },
      { x = 14, y = 3, target_map = "farewell_veranda", target_x = 6, target_y = 8, label = "告别室门廊" },
      { x = 8, y = 1, action = "first_door", label = "第一扇门" },
    },
  },

  summer_ridge = {
    id = "summer_ridge",
    title = "夏夜田埂",
    realm = "dream_childhood",
    bgm = "bgm_childhood",
    weather = "fireflies",
    spawn = { x = 8, y = 9 },
    grid = {
      "HHHHHHHHHHHHHHH",
      "HgggggpppgggggH",
      "HgggggpppgggggH",
      "HgggpppppppgggH",
      "HgggppgggppgggH",
      "HgggggpppgggggH",
      "HgggggpppgggggH",
      "HgggggpppgggggH",
      "HgggggpppgggggH",
      "HgggggpppgggggH",
      "HHHHHHHmHHHHHHH",
    },
    props = {
      { id = "pickup_firefly", item_id = "firefly_jar", x = 8, y = 3, solid = false },
      { id = "ridge_bench", tile = 40, x = 5, y = 3, solid = true,
        text = { "田埂边的木长椅，傍晚还有一点晒热的余温。" } },
      { id = "hidden_firefly_note", tile = 50, x = 11, y = 4, solid = false, reveal_tag = "firefly",
        text = { "微光底下，石阶上用粉笔写着歪歪扭扭的两个字：「睦月」。" } },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 8, y = 11, target_map = "childhood_nexus", target_x = 2, target_y = 7 },
    },
  },

  rain_veranda = {
    id = "rain_veranda",
    title = "雨檐廊下",
    realm = "dream_childhood",
    bgm = "bgm_childhood",
    ambient = "amb_rain",
    weather = "rain",
    spawn = { x = 2, y = 5 },
    grid = {
      "RRRRRRRRRRRRRR",
      "RrrrrrrrrrrrrR",
      "RrrrrrrrrrrrrR",
      "RrrrrrrrrrrrrR",
      "mrrrrrrrrrrrrR",
      "RrrrrrrrrrrrrR",
      "RrrrrrrrrrrrrR",
      "RLLLLLLLLLLLLR",
    },
    props = {
      { id = "pickup_umbrella", item_id = "umbrella", x = 5, y = 3, solid = false },
      { id = "scarf_chair", npc_tile = "chair", x = 11, y = 3, solid = true,
        text = { "藤椅背上搭着一条深红褐色的旧围巾，叠得很仔细。" } },
      { id = "rain_puddle", tile = 7, x = 8, y = 6, solid = false, reveal_tag = "rain_reflection",
        text = { "打着伞低头看，水洼里映着厨房暖黄的灯光。" } },
    },
    interact_tiles = {},
    npcs = {
      {
        id = "mother_veranda",
        kind = "mother",
        x = 9,
        y = 3,
        text = {
          "她没有回头，正在把围巾的边角理平整。",
          "屋檐滴下来的雨声不紧不慢。",
        },
      },
    },
    doors = {
      { x = 1, y = 5, target_map = "childhood_nexus", target_x = 14, target_y = 7 },
    },
  },

  crayon_lane = {
    id = "crayon_lane",
    title = "蜡笔街巷",
    realm = "dream_childhood",
    bgm = "bgm_childhood",
    weather = "dust",
    spawn = { x = 8, y = 9 },
    grid = {
      "CCCCCCCCCCCCCCC",
      "CcccccccccccccC",
      "CcccccccccccccC",
      "CcccccccccccccC",
      "CcccccccccccccC",
      "CcccccccccccccC",
      "CcccccccccccccC",
      "CcccccccccccccC",
      "CcccccccccccccC",
      "CcccccccccccccC",
      "CCCCCCCmCCCCCCC",
    },
    props = {
      { id = "pickup_crayon", item_id = "crayon", x = 4, y = 5, solid = false },
      { id = "birthday_table", tile = 42, x = 11, y = 3, solid = true,
        text = { "铺着浅色桌布的小方桌，桌角还沾着一点点彩纸屑。" } },
      { id = "pickup_crown", item_id = "paper_crown", x = 11, y = 4, solid = false },
      { id = "hidden_crayon_house", tile = 50, x = 7, y = 2, solid = false, reveal_tag = "doodle",
        text = { "墙角浮出一幢用蜡笔画的小房子，屋顶上面画着一个很大的太阳。" } },
    },
    interact_tiles = {},
    npcs = {
      {
        id = "lane_ped_1",
        kind = "pedestrian",
        x = 6,
        y = 6,
        patrol = { x1 = 5, x2 = 10 },
        text = { "没有脸的行人从身旁慢慢走过。" },
      },
      {
        id = "lane_ped_2",
        kind = "pedestrian",
        x = 10,
        y = 7,
        patrol = { x1 = 4, x2 = 11 },
        text = { "脚步声轻得像踩在纸上。" },
      },
    },
    doors = {
      { x = 8, y = 11, target_map = "childhood_nexus", target_x = 2, target_y = 4 },
    },
  },

  farewell_veranda = {
    id = "farewell_veranda",
    title = "告别室门廊",
    realm = "dream_childhood",
    bgm = "bgm_door",
    weather = "none",
    spawn = { x = 6, y = 8 },
    grid = {
      "NNNNNFNNNNN",
      "NfffffffffN",
      "NfffffffffN",
      "NfffffffffN",
      "NfffffffffN",
      "NfffffffffN",
      "NfffffffffN",
      "NfffffffffN",
      "NNNNNmNNNNN",
    },
    props = {
      { id = "shoes_left", tile = 38, x = 4, y = 2, solid = true,
        text = { "玄关整整齐齐摆着很多双陌生的黑色皮鞋。" } },
      { id = "shoes_right", tile = 38, x = 8, y = 2, solid = true,
        text = { "最小的是一双擦得很干净的白色童鞋。" } },
      { id = "flower_left", tile = 39, x = 3, y = 2, solid = true,
        text = { "白色的菊花，花瓣边沿还带着水珠。" } },
      { id = "flower_right", tile = 39, x = 9, y = 2, solid = true,
        text = { "走廊里很安静，只有远处有人压低声音说话。" } },
      { id = "veranda_bench", tile = 40, x = 3, y = 5, solid = true,
        text = { "木长椅冰凉。大人说，小孩子就在外面等一会儿。" } },
      { id = "pickup_tape", item_id = "mother_tape", x = 3, y = 6, solid = false },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 1, action = "locked_farewell_door" },
      { x = 6, y = 9, target_map = "childhood_nexus", target_x = 14, target_y = 4 },
    },
  },

  -- ==========================================================================
  -- ACT 2: ADOLESCENCE (Nights 3 & 4)
  -- ==========================================================================
  adolescent_bedroom = {
    id = "adolescent_bedroom",
    title = "梦中的书桌前 · 少年",
    realm = "dream_adolescence",
    bgm = "bgm_adolescence",
    weather = "none",
    spawn = { x = 5, y = 5 },
    grid = {
      "DDDDDhDDDD",
      "DddddddddD",
      "DddddddddD",
      "DddddddddD",
      "DddddddddD",
      "DddddddddD",
      "DddddddddD",
      "DDDDDDDDDD",
    },
    props = {
      { id = "teen_bed_top", tile = 33, x = 2, y = 2, solid = true, action = "dream_bed", label = "床" },
      { id = "teen_bed_bot", tile = 34, x = 2, y = 3, solid = true, action = "dream_bed", label = "床" },
      { id = "teen_desk", tile = 41, x = 8, y = 2, solid = true, action = "pickup_father_note", label = "书桌" },
      { id = "erased_margin", tile = 46, x = 6, y = 3, solid = false, reveal_tag = "erased_notes",
        text = { "灯光照过去，桌角有橡皮擦了又擦的淡痕：志愿栏第一行空着。" } },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 1, target_map = "adolescent_nexus", target_x = 8, target_y = 9, label = "布告长廊",
        requires_not_overloaded = true },
    },
  },

  adolescent_nexus = {
    id = "adolescent_nexus",
    title = "布告长廊 · 少年",
    realm = "dream_adolescence",
    bgm = "bgm_adolescence",
    weather = "none",
    spawn = { x = 8, y = 9 },
    grid = {
      "DDDBBBBQBBBBDDD",
      "DeeeeeeeeeeeeeD",
      "DmDDDDeeeDDDDmD",
      "DeeeeeeeeeeeeeD",
      "DeeeeeeeeeeeeeD",
      "DeeeeeeeeeeeeeD",
      "DeeeeeeeeeeeeeD",
      "DmDDDDeeeDDDDmD",
      "DeeeeeeeeeeeeeD",
      "DeeeeeeeeeeeeeD",
      "DDDDDDDhDDDDDDD",
    },
    props = {},
    interact_tiles = {
      { x = 5, y = 1, text = { "白纸黑字的排名表贴满了整面墙。找了一圈，没看见自己的准考证号。" } },
      { x = 11, y = 1, text = { "红笔划掉了几行编号，纸角被走廊的风吹得微微卷起。" } },
    },
    triggers = {
      { id = "exam_squeeze", y = 6, action = "trigger_report_card_squeeze" },
    },
    -- Independent ruin doors along left/right walls (supports up to 6 Act 1 + Act 2 ruins cleanly)
    ruin_door_slots = {
      { x = 1, y = 4 },
      { x = 1, y = 6 },
      { x = 1, y = 9 },
      { x = 15, y = 4 },
      { x = 15, y = 6 },
      { x = 15, y = 9 },
    },
    npcs = {
      {
        id = "corridor_ped_1",
        kind = "pedestrian",
        x = 6,
        y = 5,
        patrol = { x1 = 4, x2 = 12 },
        text = { "穿校服的无脸背影匆匆走过去，手里抱着试卷。" },
      },
      {
        id = "corridor_ped_2",
        kind = "pedestrian",
        x = 11,
        y = 9,
        patrol = { x1 = 4, x2 = 12 },
        text = { "走廊里只有鞋底擦过地板的声音。" },
      },
    },
    doors = {
      { x = 8, y = 11, target_map = "adolescent_bedroom", target_x = 6, target_y = 2, label = "书桌前" },
      { x = 2, y = 8, target_map = "exam_classroom", target_x = 6, target_y = 8, label = "考场教室",
        requires_not_overloaded = true },
      { x = 14, y = 8, target_map = "redpen_alley", target_x = 6, target_y = 8, label = "红笔雨巷",
        requires_not_overloaded = true },
      { x = 2, y = 3, target_map = "rooftop_dusk", target_x = 6, target_y = 7, label = "傍晚天台",
        requires_not_overloaded = true },
      { x = 14, y = 3, action = "advance_night_hint", label = "走廊尽头" },
      { x = 8, y = 1, action = "second_door", label = "第二扇门", requires_not_overloaded = true },
    },
  },

  -- One-Off Break-the-Frame #1: Exam Classroom (clock stops, all papers flip blank!)
  exam_classroom = {
    id = "exam_classroom",
    title = "考场教室",
    realm = "dream_adolescence",
    bgm = "bgm_adolescence",
    weather = "none",
    spawn = { x = 6, y = 8 },
    grid = {
      "DDDDDDDDDDD",
      "DeeeeeeeeeD",
      "DeeeeeeeeeD",
      "DeeeeeeeeeD",
      "DeeeeeeeeeD",
      "DeeeeeeeeeD",
      "DeeeeeeeeeD",
      "DeeeeeeeeeD",
      "DDDDDmDDDDD",
    },
    props = {
      { id = "exam_desk_1", tile = 53, blank_tile = 54, x = 3, y = 3, solid = true,
        action = "exam_desk_inspect", label = "考桌" },
      { id = "exam_desk_2", tile = 53, blank_tile = 54, x = 6, y = 3, solid = true,
        action = "exam_desk_inspect", label = "考桌" },
      { id = "exam_desk_3", tile = 53, blank_tile = 54, x = 9, y = 3, solid = true,
        action = "exam_desk_inspect", label = "考桌" },
      { id = "exam_desk_4", tile = 53, blank_tile = 54, x = 3, y = 6, solid = true,
        action = "exam_desk_inspect", label = "考桌" },
      { id = "exam_desk_5", tile = 53, blank_tile = 54, x = 6, y = 6, solid = true,
        action = "exam_desk_inspect", label = "考桌" },
      { id = "exam_desk_6", tile = 53, blank_tile = 54, x = 9, y = 6, solid = true,
        action = "exam_desk_inspect", label = "考桌" },
      { id = "exam_clock", npc_tile = "clock", x = 6, y = 1, solid = false,
        action = "exam_clock_break", label = "挂钟" },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 9, target_map = "adolescent_nexus", target_x = 2, target_y = 9 },
    },
  },

  redpen_alley = {
    id = "redpen_alley",
    title = "红笔雨巷",
    realm = "dream_adolescence",
    bgm = "bgm_adolescence",
    ambient = "amb_rain",
    weather = "red_rain",
    spawn = { x = 6, y = 8 },
    grid = {
      "DDDDDDDDDDD",
      "DiiiiiiiiiD",
      "DiiiiiiiiiD",
      "DiiiiiiiiiD",
      "DiiiiiiiiiD",
      "DiiiiiiiiiD",
      "DiiiiiiiiiD",
      "DiiiiiiiiiD",
      "DDDDDmDDDDD",
    },
    props = {
      { id = "pickup_rooftop_key", item_id = "rooftop_key", x = 6, y = 3, solid = false },
      { id = "redpen_bench", tile = 40, x = 3, y = 4, solid = true,
        text = { "暗红色的雨点落下来，在石板地上划出细短的杠。" } },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 9, target_map = "adolescent_nexus", target_x = 14, target_y = 9,
        requires_not_overloaded = true },
    },
  },

  rooftop_dusk = {
    id = "rooftop_dusk",
    title = "傍晚天台",
    realm = "dream_adolescence",
    bgm = "bgm_adolescence",
    weather = "dust",
    spawn = { x = 6, y = 7 },
    grid = {
      "OOOOOOOOOOO",
      "OoooooooooO",
      "OoooooooooO",
      "OoooooooooO",
      "OoooooooooO",
      "OoooooooooO",
      "OoooooooooO",
      "OOOOOmOOOOO",
    },
    props = {
      { id = "rooftop_earphone", tile = 48, x = 8, y = 3, solid = true, action = "pickup_half_earphone" },
    },
    interact_tiles = {
      { x = 5, y = 1, text = { "铁丝网外面，傍晚的电车准点穿过高架桥。" } },
      { x = 6, y = 1, text = { "远处居民楼的窗户一盏一盏亮了起来。" } },
    },
    npcs = {
      {
        id = "rooftop_friend",
        kind = "friend",
        x = 7,
        y = 2,
        text = {
          "同桌站在铁丝网边看着远处的电车轨道。",
          "「睦月，下个月我就要去别的城市读大学了。这半副耳机先放你这儿。」",
          "两人并肩站了一会儿，谁也没有再说话。",
        },
      },
    },
    doors = {
      { x = 6, y = 8, target_map = "adolescent_nexus", target_x = 2, target_y = 4,
        requires_not_overloaded = true },
    },
  },

  -- ==========================================================================
  -- ACT 3: ADULTHOOD (Nights 5 & 6)
  -- ==========================================================================
  adult_bedroom = {
    id = "adult_bedroom",
    title = "梦中的出租屋 · 成年",
    realm = "dream_adulthood",
    bgm = "bgm_adulthood",
    weather = "none",
    spawn = { x = 5, y = 5 },
    grid = {
      "AAWAAhAAAA",
      "AaaaaaaaaA",
      "AaaaaaaaaA",
      "AaaaaaaaaA",
      "AaaaaaaaaA",
      "AaaaaaaaaA",
      "AaaaaaaaaA",
      "AAAAAAAAAA",
    },
    props = {
      { id = "ad_bed_top", tile = 33, x = 2, y = 2, solid = true, action = "dream_bed", label = "床" },
      { id = "ad_bed_bot", tile = 34, x = 2, y = 3, solid = true, action = "dream_bed", label = "床" },
      { id = "ad_pothos", tile = 37, x = 4, y = 2, solid = true, label = "绿萝",
        text = { "窗台上的绿萝一动不动。" } },
      { id = "ad_desk", tile = 35, x = 8, y = 2, solid = true, label = "书桌",
        text = { "桌角的梦日记翻开着，扉页只剩工整的「藤原」。" } },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 1, target_map = "adult_nexus", target_x = 8, target_y = 9, label = "换乘通道" },
    },
  },

  adult_nexus = {
    id = "adult_nexus",
    title = "换乘通道 · 成年",
    realm = "dream_adulthood",
    bgm = "bgm_adulthood",
    weather = "none",
    spawn = { x = 8, y = 9 },
    grid = {
      "NNNNNNNGNNNNNNN",
      "NnnnnnnqnnnnnnN",
      "NmNNNNnqnNNNNmN",
      "NnnnnnnqnnnnnnN",
      "NnnnnnnnnnnnnnN",
      "NnnnnnnnnnnnnnN",
      "NmNNNNnnnNNNNmN",
      "NnnnnnnnnnnnnnN",
      "NnnnnnnnnnnnnnN",
      "NnnnnnnnnnnnnnN",
      "NNNNNNNhNNNNNNN",
    },
    props = {},
    interact_tiles = {},
    triggers = {
      { id = "adult_onboarding_squeeze", y = 7, action = "trigger_adult_squeeze" },
    },
    -- Supports up to 8 independent ruin doors cleanly along left & right walls!
    ruin_door_slots = {
      { x = 1, y = 2 },
      { x = 1, y = 5 },
      { x = 1, y = 8 },
      { x = 1, y = 10 },
      { x = 15, y = 2 },
      { x = 15, y = 5 },
      { x = 15, y = 8 },
      { x = 15, y = 10 },
    },
    npcs = {},
    doors = {
      { x = 8, y = 11, target_map = "adult_bedroom", target_x = 6, target_y = 2, label = "出租屋" },
      { x = 2, y = 7, target_map = "subway_loop", target_x = 7, target_y = 4, label = "末班电车",
        requires_not_overloaded = true },
      { x = 14, y = 7, target_map = "cubicle_sea", target_x = 6, target_y = 8, label = "格子间",
        requires_not_overloaded = true },
      { x = 2, y = 3, target_map = "convenience_store", target_x = 6, target_y = 7, label = "凌晨便利店",
        requires_not_overloaded = true },
      { x = 14, y = 3, target_map = "gray_snow_street", target_x = 6, target_y = 8, label = "灰雪街道",
        requires_not_overloaded = true },
      { x = 8, y = 1, action = "enter_final_night_door", label = "除夕的门", requires_not_overloaded = true },
    },
  },

  -- One-Off Break-the-Frame #2: Last Train (lights dim car-by-car, announcements keep running on schedule;
  -- empty seat allows laying down forced work_badge!)
  subway_loop = {
    id = "subway_loop",
    title = "末班电车",
    realm = "dream_adulthood",
    bgm = "bgm_adulthood",
    ambient = "amb_subway",
    weather = "none",
    spawn = { x = 7, y = 4 },
    grid = {
      "TTTTTTVTTTTTT",
      "TsssssssssssT",
      "TsssssssssssT",
      "TsssssssssssT",
      "TsssssssssssT",
      "TTTTTTVTTTTTT",
    },
    props = {
      { id = "sub_seat_1", tile = 59, x = 3, y = 2, solid = true, action = "subway_badge_seat", label = "空座位" },
      { id = "sub_seat_2", tile = 59, x = 4, y = 2, solid = true, action = "subway_badge_seat", label = "空座位" },
      { id = "sub_seat_3", tile = 59, x = 9, y = 2, solid = true, action = "subway_break_trigger", label = "靠窗座位" },
      { id = "sub_seat_4", tile = 59, x = 10, y = 2, solid = true, action = "subway_break_trigger", label = "靠窗座位" },
    },
    interact_tiles = {},
    npcs = {
      {
        id = "subway_ped",
        kind = "pedestrian",
        x = 5,
        y = 4,
        patrol = { x1 = 3, x2 = 11 },
        text = { "「藤原さん，今天也辛苦了。」声音混在车厢报站里很快散开了。" },
      },
    },
    doors = {
      { x = 7, y = 1, target_map = "adult_nexus", target_x = 2, target_y = 8, label = "换乘通道" },
      { x = 7, y = 6, target_map = "adult_nexus", target_x = 2, target_y = 8, label = "换乘通道" },
    },
  },

  cubicle_sea = {
    id = "cubicle_sea",
    title = "格子间之海",
    realm = "dream_adulthood",
    bgm = "bgm_adulthood",
    weather = "none",
    spawn = { x = 6, y = 8 },
    grid = {
      "DDDDDDDDDDD",
      "DkkkkkkkkkD",
      "DkkkkkkkkkD",
      "DkkkkkkkkkD",
      "DkkkkkkkkkD",
      "DkkkkkkkkkD",
      "DkkkkkkkkkD",
      "DkkkkkkkkkD",
      "DDDDDmDDDDD",
    },
    props = {
      { id = "cub_1", tile = 61, x = 3, y = 3, solid = true,
        text = { "显示器亮着表格，光标停在最后一列。旁边贴着便签：「藤原さん确认」。" } },
      { id = "cub_2", tile = 61, x = 6, y = 3, solid = true,
        text = { "键盘声音齐刷刷地响着，没人做错什么，大家都在照常上班。" } },
      { id = "cub_3", tile = 61, x = 9, y = 3, solid = true,
        text = { "隔板很干净，桌角放着一杯凉掉的乌龙茶。" } },
      { id = "cub_4", tile = 61, x = 4, y = 6, solid = true,
        text = { "日历上的假期用灰笔圈了出来。" } },
      { id = "cub_5", tile = 61, x = 8, y = 6, solid = true,
        text = { "主机风扇低低转着。" } },
    },
    interact_tiles = {},
    npcs = {
      {
        id = "office_ped",
        kind = "pedestrian",
        x = 6,
        y = 5,
        patrol = { x1 = 3, x2 = 9 },
        text = { "「藤原さん，明天的资料麻烦发我一下，谢谢。」" },
      },
    },
    doors = {
      { x = 6, y = 9, target_map = "adult_nexus", target_x = 14, target_y = 8 },
    },
  },

  convenience_store = {
    id = "convenience_store",
    title = "凌晨便利店",
    realm = "dream_adulthood",
    bgm = "bgm_adulthood",
    weather = "none",
    spawn = { x = 6, y = 7 },
    grid = {
      "DDDDDDDDDDD",
      "DbbbbbbbbbD",
      "DbbbbbbbbbD",
      "DbbbbbbbbbD",
      "DbbbbbbbbbD",
      "DbbbbbbbbbD",
      "DbbbbbbbbbD",
      "DDDDDmDDDDD",
    },
    props = {
      { id = "drink_warmer", tile = 63, x = 3, y = 2, solid = true, action = "pickup_hot_drink" },
      { id = "store_shelf", tile = 63, x = 4, y = 2, solid = true,
        text = { "暖柜里的热茶和罐装咖啡排得整整齐齐，玻璃门上有一层水汽。" } },
      { id = "store_counter_1", tile = 64, x = 8, y = 3, solid = true, action = "store_phone_counter" },
      { id = "store_counter_2", tile = 64, x = 9, y = 3, solid = true, action = "store_phone_counter" },
    },
    interact_tiles = {},
    npcs = {
      {
        id = "night_clerk",
        kind = "clerk",
        x = 8,
        y = 2,
        text = {
          "夜班店员递过热饮，轻声说了一句：「辛苦了（お疲れ様です）。」",
          "自动门开关的铃声轻快而平淡。",
        },
      },
    },
    doors = {
      { x = 6, y = 8, target_map = "adult_nexus", target_x = 2, target_y = 4 },
    },
  },

  gray_snow_street = {
    id = "gray_snow_street",
    title = "灰雪街道",
    realm = "dream_adulthood",
    bgm = "bgm_adulthood",
    weather = "snow",
    spawn = { x = 6, y = 8 },
    grid = {
      "CCCCCCCCCCC",
      "CyyyyyyyyyC",
      "CyyyyyyyyyC",
      "CyyyyyyyyyC",
      "CyyyyyyyyyC",
      "CyyyyyyyyyC",
      "CyyyyyyyyyC",
      "CyyyyyyyyyC",
      "CCCCCmCCCCC",
    },
    props = {
      { id = "street_bench", tile = 40, x = 3, y = 4, solid = true, label = "站台长椅",
        text = { "公交站的长椅积了一层薄灰雪，摸起来发硬。" } },
      { id = "hidden_warm_win", tile = 50, x = 8, y = 2, solid = false, reveal_tag = "warm_window",
        text = { "远处三楼有一扇窗户亮着淡黄的光，像是有人刚烧开一壶水。" } },
    },
    interact_tiles = {},
    npcs = {
      {
        id = "street_cat",
        kind = "cat",
        x = 8,
        y = 5,
        action = "pickup_stray_cat",
        label = "灰猫",
      },
    },
    doors = {
      { x = 6, y = 9, target_map = "adult_nexus", target_x = 14, target_y = 4, label = "换乘通道" },
    },
  },

  -- ==========================================================================
  -- FINAL NIGHT: DECEMBER 31 (大晦日) & FAREWELL ROOM
  -- ==========================================================================
  final_courtyard = {
    id = "final_courtyard",
    title = "大晦日 · 雪中的旧院",
    realm = "final_night",
    bgm = "bgm_final_night",
    weather = "snow",
    spawn = { x = 6, y = 8 },
    grid = {
      "NNNNNUNNNNN",
      "NYYYYYYYYYN",
      "NYYYYYYYYYN",
      "NYYYYYYYYYN",
      "NYYYYYYYYYN",
      "NYYYYYYYYYN",
      "NYYYYYYYYYN",
      "NYYYYYYYYYN",
      "NNNNNNNNNNN",
    },
    props = {
      { id = "final_flowers_l", tile = 39, x = 4, y = 2, solid = true,
        text = { "雪落在白色花瓣上，几乎分不出边界。" } },
      { id = "final_flowers_r", tile = 39, x = 8, y = 2, solid = true,
        text = { "远处寺庙的除夜钟声一下一下传过来，很慢。" } },
      { id = "final_shoes", tile = 38, x = 5, y = 2, solid = true,
        text = { "门今天虚掩着一道缝。" } },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 1, target_map = "farewell_room", target_x = 6, target_y = 8, label = "告别室" },
    },
  },

  farewell_room = {
    id = "farewell_room",
    title = "告别室",
    realm = "final_night",
    bgm = "bgm_final_night",
    weather = "none",
    spawn = { x = 6, y = 8 },
    grid = {
      "NNNNNMNNNNN",
      "NfffffffffN",
      "NfffffffffN",
      "NfffffffffN",
      "NfffffffffN",
      "NfffffffffN",
      "NfffffffffN",
      "NfffffffffN",
      "NNNNNUNNNNN",
    },
    props = {
      { id = "farewell_chair", npc_tile = "chair", x = 6, y = 4, solid = true, action = "final_chair", label = "旧椅子" },
      { id = "farewell_shoes_in", tile = 38, x = 8, y = 7, solid = true,
        text = { "玄关摆着两双鞋，一大一小，鞋尖朝向同一个方向。" } },
      { id = "deep_bed_top", tile = 69, x = 2, y = 4, solid = true, action = "final_deep_bed", label = "旧床" },
      { id = "deep_bed_bot", tile = 70, x = 2, y = 5, solid = true, action = "final_deep_bed", label = "旧床" },
    },
    interact_tiles = {
      { x = 6, y = 1, action = "final_morning_window", label = "窗" },
    },
    npcs = {},
    doors = {
      { x = 6, y = 9, target_map = "final_courtyard", target_x = 6, target_y = 2, label = "旧院" },
    },
  },

  -- ==========================================================================
  -- EIGHT DEDICATED INDEPENDENT RUINS (One for EVERY non-forced memory!)
  -- ==========================================================================
  ruin_umbrella = {
    id = "ruin_umbrella",
    title = "遗址 · 潮湿的空廊",
    realm = "ruin",
    bgm = "bgm_ruin",
    ambient = "amb_rain",
    weather = "rain",
    spawn = { x = 6, y = 7 },
    grid = {
      "XXXXXXXXXXX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XXXXXzXXXXX",
    },
    props = {
      { id = "ruin_umb_relic", tile = 52, x = 6, y = 3, solid = true,
        text = {
          "一把合不拢的旧伞骨架静静躺在湿木板上。",
          "伸手碰了一下，已经拿不起来了。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin" } },
  },

  ruin_crayon = {
    id = "ruin_crayon",
    title = "遗址 · 褪色的街角",
    realm = "ruin",
    bgm = "bgm_ruin",
    weather = "dust",
    spawn = { x = 6, y = 7 },
    grid = {
      "XXXXXXXXXXX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XXXXXzXXXXX",
    },
    props = {
      { id = "ruin_cray_relic", tile = 46, x = 6, y = 3, solid = true,
        text = {
          "水泥地上还留着几道快要看不清的蜡笔印子。",
          "颜色被洗淡了，再也补不回原来的样子。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin" } },
  },

  ruin_firefly_jar = {
    id = "ruin_firefly_jar",
    title = "遗址 · 空瓶的田埂",
    realm = "ruin",
    bgm = "bgm_ruin",
    weather = "dust",
    spawn = { x = 6, y = 7 },
    grid = {
      "XXXXXXXXXXX",
      "XuuuuuuuuuX",
      "XuuuuuuuuuX",
      "XuuuuuuuuuX",
      "XuuuuuuuuuX",
      "XuuuuuuuuuX",
      "XuuuuuuuuuX",
      "XXXXXzXXXXX",
    },
    props = {
      { id = "ruin_jar_relic", tile = 44, x = 6, y = 3, solid = true,
        text = {
          "草丛里躺着两只敞开盖子的空玻璃瓶。",
          "里面已经没有光了。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin" } },
  },

  ruin_paper_crown = {
    id = "ruin_paper_crown",
    title = "遗址 · 落灰的旧桌",
    realm = "ruin",
    bgm = "bgm_ruin",
    weather = "dust",
    spawn = { x = 6, y = 7 },
    grid = {
      "XXXXXXXXXXX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XXXXXzXXXXX",
    },
    props = {
      { id = "ruin_crown_relic", tile = 47, x = 6, y = 3, solid = true,
        text = {
          "一顶压扁了的旧纸王冠落在角落里，金纸翘起了边。",
          "纸面发脆，一碰就发出很轻的响声。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin" } },
  },

  ruin_mother_tape = {
    id = "ruin_mother_tape",
    title = "遗址 · 散落的磁带",
    realm = "ruin",
    bgm = "bgm_ruin",
    weather = "none",
    spawn = { x = 6, y = 7 },
    grid = {
      "XXXXXXXXXXX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XXXXXzXXXXX",
    },
    props = {
      { id = "ruin_tape_relic", tile = 45, x = 6, y = 3, solid = true,
        text = {
          "深褐色的磁带条从塑料壳里拖出来，松松地缠在地上。",
          "四周只有风声。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin" } },
  },

  ruin_half_earphone = {
    id = "ruin_half_earphone",
    title = "遗址 · 缠结的旧线",
    realm = "ruin",
    bgm = "bgm_ruin",
    weather = "dust",
    spawn = { x = 6, y = 7 },
    grid = {
      "XXXXXXXXXXX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XvvvvvvvvvX",
      "XXXXXzXXXXX",
    },
    props = {
      { id = "ruin_earphone_relic", tile = 72, x = 6, y = 3, solid = true,
        text = {
          "半副白色耳机静静缠在水泥地上，插头落了一层薄灰。",
          "那首一起听过的歌已经想不起名字了。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin" } },
  },

  ruin_rooftop_key = {
    id = "ruin_rooftop_key",
    title = "遗址 · 生锈的铁门",
    realm = "ruin",
    bgm = "bgm_ruin",
    weather = "dust",
    spawn = { x = 6, y = 7 },
    grid = {
      "XXXXXXXXXXX",
      "XuuuuuuuuuX",
      "XuuuuuuuuuX",
      "XuuuuuuuuuX",
      "XuuuuuuuuuX",
      "XuuuuuuuuuX",
      "XuuuuuuuuuX",
      "XXXXXzXXXXX",
    },
    props = {
      { id = "ruin_key_relic", tile = 73, x = 6, y = 3, solid = true,
        text = {
          "一把生了锈的黄铜钥匙落在墙角，风从铁丝网的缝隙吹过。",
          "拾起来之前就散在了阴影里。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin" } },
  },

  ruin_father_note = {
    id = "ruin_father_note",
    title = "遗址 · 褪色的便签",
    realm = "ruin",
    bgm = "bgm_ruin",
    weather = "none",
    spawn = { x = 6, y = 7 },
    grid = {
      "XXXXXXXXXXX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XwwwwwwwwwX",
      "XXXXXzXXXXX",
    },
    props = {
      { id = "ruin_note_relic", tile = 74, x = 6, y = 3, solid = true,
        text = {
          "一张晒淡了的浅黄纸条压在旧木板下，墨迹只剩半截笔画。",
          "字已经认不清了，只记得是放在餐桌边的。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin" } },
  },
}

maps.ALL = {}
for id, raw in pairs(RAW_MAPS) do
  local compiled = compile_grid(raw.grid)
  local entry = {}
  for k, v in pairs(raw) do
    entry[k] = v
  end
  entry.w = compiled.w
  entry.h = compiled.h
  entry.tiles = compiled.tiles
  entry.solid = compiled.solid
  maps.ALL[id] = entry
end

function maps.get(id)
  return maps.ALL[id]
end

return maps
