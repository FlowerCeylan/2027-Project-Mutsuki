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
        text = { "旧参考书和几本翻软了书脊的平装小说挤在一起，顶上压着一只还没拆封的搬家纸箱。" } },
      { id = "bookshelf_r", tile = 35, x = 13, y = 3, solid = true, label = "书架",
        text = { "旧参考书和几本翻软了书脊的平装小说挤在一起，顶上压着一只还没拆封的搬家纸箱。" } },
      { id = "fridge_top", tile = 35, x = 13, y = 5, solid = true, label = "小冰箱",
        text = { "单门小冰箱发出持续的低鸣，顶上搁着不锈钢烧水壶。" } },
      { id = "fridge_bot", tile = 35, x = 13, y = 6, solid = true, label = "小冰箱",
        text = { "冰箱门上吸了两枚超市赠品磁铁，压着去年的水电缴费单。" } },
      { id = "genkan_l", tile = 38, x = 2, y = 9, solid = true, label = "玄关",
        text = { "玄关垫上并排摆着一双擦净灰尘的黑皮鞋，伞桶里斜靠着一把旧长伞。" } },
      { id = "genkan_r", tile = 38, x = 3, y = 9, solid = true, label = "玄关",
        text = { "玄关垫上并排摆着一双擦净灰尘的黑皮鞋，伞桶里斜靠着一把旧长伞。" } },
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
    title = "旧居和室",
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
        text = { "矮桌上摊开着图画本，旁边滚着一截削到握不住的短铅笔。" } },
      { id = "child_desk_r", tile = 35, x = 10, y = 4, solid = true, label = "矮桌",
        text = { "矮桌上摊开着图画本，旁边滚着一截削到握不住的短铅笔。" } },
      { id = "child_shelf_tl", tile = 35, x = 2, y = 8, solid = true, label = "旧书架",
        text = { "矮书柜里插着几本硬壳绘本，封皮边角磨出了白边，颜色还很鲜亮。" } },
      { id = "child_shelf_tr", tile = 35, x = 3, y = 8, solid = true, label = "旧书架",
        text = { "矮书柜里插着几本硬壳绘本，封皮边角磨出了白边，颜色还很鲜亮。" } },
      { id = "child_shelf_bl", tile = 35, x = 2, y = 9, solid = true },
      { id = "child_shelf_br", tile = 35, x = 3, y = 9, solid = true, label = "旧书架",
        text = { "矮书柜里插着几本硬壳绘本，封皮边角磨出了白边，颜色还很鲜亮。" } },
      { id = "child_basket_tl", tile = 35, x = 10, y = 8, solid = true, label = "藤编玩具筐",
        text = { "藤编筐里塞满洗得起球的毛绒玩具和木头积木，筐外滚着一颗暗红皮球。" } },
      { id = "child_basket_tr", tile = 35, x = 11, y = 8, solid = true, label = "藤编玩具筐",
        text = { "藤编筐里塞满洗得起球的毛绒玩具和木头积木，筐外滚着一颗暗红皮球。" } },
      { id = "child_basket_bl", tile = 35, x = 10, y = 9, solid = true, label = "藤编玩具筐",
        text = { "藤编筐里塞满洗得起球的毛绒玩具和木头积木，筐外滚着一颗暗红皮球。" } },
      { id = "child_basket_br", tile = 35, x = 11, y = 9, solid = true },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 2, target_map = "childhood_nexus", target_x = 8, target_y = 9, label = "旧宅门厅" },
    },
  },

  childhood_nexus = {
    id = "childhood_nexus",
    title = "旧宅门厅",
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
      { x = 8, y = 11, target_map = "childhood_bedroom", target_x = 6, target_y = 3, label = "旧居和室" },
      { x = 2, y = 6, target_map = "summer_ridge", target_x = 8, target_y = 9, label = "夏夜田埂" },
      { x = 14, y = 6, target_map = "rain_veranda", target_x = 2, target_y = 5, label = "雨檐廊下" },
      { x = 2, y = 3, target_map = "crayon_lane", target_x = 8, target_y = 9, label = "傍晚街巷" },
      { x = 14, y = 3, target_map = "farewell_veranda", target_x = 6, target_y = 8, label = "走廊深处" },
      { x = 8, y = 1, action = "first_door", label = "透光的白门" },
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
      { id = "ridge_bench", tile = 40, x = 5, y = 3, solid = true, label = "木长椅",
        text = { "田埂边的木长椅，手掌按上去还留着白日晒过的余温。" } },
      { id = "hidden_firefly_note", tile = 50, x = 11, y = 4, solid = false, reveal_tag = "firefly", label = "石阶字迹",
        text = { "借着瓶里的微光往下看，石阶边用白粉笔歪歪扭扭写着你的名字：「睦月」。" } },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 8, y = 11, target_map = "childhood_nexus", target_x = 2, target_y = 7, label = "旧宅门厅" },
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
      { id = "scarf_chair", npc_tile = "chair", x = 11, y = 3, solid = true, label = "藤椅",
        text = { "藤椅靠背上搭着一条深红褐色的羊毛围巾，流苏顺着扶手理得很整齐。" } },
      { id = "rain_puddle", tile = 7, x = 8, y = 6, solid = false, reveal_tag = "rain_reflection", label = "积水倒影",
        text = { "你撑着伞低头看去，台阶下的积水里映着厨房暖黄的灯光。" } },
    },
    interact_tiles = {},
    npcs = {
      {
        id = "mother_veranda",
        kind = "mother",
        x = 9,
        y = 3,
        label = "廊下的背影",
        text = {
          "母亲背对着你坐在廊下，正低头把围巾起球的地方一点点抚平。",
          "檐角滴落的水珠砸在石阶上，一声接一声，不紧不慢。",
        },
      },
    },
    doors = {
      { x = 1, y = 5, target_map = "childhood_nexus", target_x = 14, target_y = 7, label = "旧宅门厅" },
    },
  },

  crayon_lane = {
    id = "crayon_lane",
    title = "傍晚街巷",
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
      { id = "birthday_table", tile = 42, x = 11, y = 3, solid = true, label = "小方桌",
        text = { "铺着浅格子桌布的小方桌，桌角还粘着几星没扫掉的彩色纸屑。" } },
      { id = "pickup_crown", item_id = "paper_crown", x = 11, y = 4, solid = false },
      { id = "hidden_crayon_house", tile = 50, x = 7, y = 2, solid = false, reveal_tag = "doodle", label = "墙角涂鸦",
        text = { "水泥墙根显出一座蜡笔画的小房子，屋顶上方涂着一轮橙红色的太阳。" } },
    },
    interact_tiles = {},
    npcs = {
      {
        id = "lane_ped_1",
        kind = "pedestrian",
        x = 6,
        y = 6,
        patrol = { x1 = 5, x2 = 10 },
        text = { "看不清面孔的大人从你身旁走过，带起一点晚饭前的油烟与肥皂味。" },
      },
      {
        id = "lane_ped_2",
        kind = "pedestrian",
        x = 10,
        y = 7,
        patrol = { x1 = 4, x2 = 11 },
        text = { "行人的脚步很轻，像踩在厚画纸上。" },
      },
    },
    doors = {
      { x = 8, y = 11, target_map = "childhood_nexus", target_x = 2, target_y = 4, label = "旧宅门厅" },
    },
  },

  farewell_veranda = {
    id = "farewell_veranda",
    title = "走廊深处",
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
      { id = "shoes_left", tile = 38, x = 4, y = 2, solid = true, label = "黑皮鞋",
        text = { "门槛外整整齐齐排着十几双陌生的黑皮鞋，鞋尖都朝向外面。" } },
      { id = "shoes_right", tile = 38, x = 8, y = 2, solid = true, label = "白童鞋",
        text = { "最靠边是一双擦得雪白的搭扣童鞋，尺码比大人的短了一半。" } },
      { id = "flower_left", tile = 39, x = 3, y = 2, solid = true, label = "白菊",
        text = { "成束的白菊花靠墙放着，花瓣边沿还挂着冷水珠。" } },
      { id = "flower_right", tile = 39, x = 9, y = 2, solid = true, label = "白菊",
        text = { "走廊里没人走动，只听见拉门后面大人们压低嗓音的说话声。" } },
      { id = "veranda_bench", tile = 40, x = 3, y = 5, solid = true, label = "长椅",
        text = { "长条木椅坐上去冰凉。刚才有亲戚摸了摸你的头，让你在外面乖乖等一会儿。" } },
      { id = "pickup_tape", item_id = "mother_tape", x = 3, y = 6, solid = false },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 1, action = "locked_farewell_door", label = "拉门" },
      { x = 6, y = 9, target_map = "childhood_nexus", target_x = 14, target_y = 4, label = "旧宅门厅" },
    },
  },

  -- ==========================================================================
  -- ACT 2: ADOLESCENCE (Nights 3 & 4)
  -- ==========================================================================
  adolescent_bedroom = {
    id = "adolescent_bedroom",
    title = "旧卧室的书桌",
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
      { id = "erased_margin", tile = 46, x = 6, y = 3, solid = false, reveal_tag = "erased_notes", label = "桌角字迹",
        text = { "台灯光圈照过去，桌垫边留着橡皮反复擦出的毛边：第一志愿那一栏空着。" } },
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
    title = "布告长廊",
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
      { x = 5, y = 1, label = "成绩榜",
        text = { "白纸黑字的成绩榜贴满了整面玻璃橱窗。你从头找到尾，没有看见自己的考号。" } },
      { x = 11, y = 1, label = "成绩榜",
        text = { "红笔划掉了几行名字，榜纸右下角被穿堂风吹得一掀一掀。" } },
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
        text = { "穿同款校服的背影抱着一摞卷子快步走过，没有往榜单这边看。" },
      },
      {
        id = "corridor_ped_2",
        kind = "pedestrian",
        x = 11,
        y = 9,
        patrol = { x1 = 4, x2 = 12 },
        text = { "长廊里只听见室内鞋胶底擦过水磨石地面的声响。" },
      },
    },
    doors = {
      { x = 8, y = 11, target_map = "adolescent_bedroom", target_x = 6, target_y = 2, label = "旧卧室" },
      { x = 2, y = 8, target_map = "exam_classroom", target_x = 6, target_y = 8, label = "考场教室",
        requires_not_overloaded = true },
      { x = 14, y = 8, target_map = "redpen_alley", target_x = 6, target_y = 8, label = "雨夜窄巷",
        requires_not_overloaded = true },
      { x = 2, y = 3, target_map = "rooftop_dusk", target_x = 6, target_y = 7, label = "傍晚天台",
        requires_not_overloaded = true },
      { x = 14, y = 3, action = "advance_night_hint", label = "走廊窗边" },
      { x = 8, y = 1, action = "second_door", label = "长廊尽头的门", requires_not_overloaded = true },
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
      { x = 6, y = 9, target_map = "adolescent_nexus", target_x = 2, target_y = 9, label = "布告长廊" },
    },
  },

  redpen_alley = {
    id = "redpen_alley",
    title = "雨夜窄巷",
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
      { id = "redpen_bench", tile = 40, x = 3, y = 4, solid = true, label = "长椅",
        text = { "暗红色的雨丝斜打下来，在青石路面上划出一道道批改般的短杠。" } },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 9, target_map = "adolescent_nexus", target_x = 14, target_y = 9, label = "布告长廊",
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
      {
        id = "rooftop_earphone", tile = 48, x = 8, y = 3, solid = true,
        action = "pickup_half_earphone", label = "护栏边",
      },
    },
    interact_tiles = {
      { x = 5, y = 1, text = { "铁丝网外面，傍晚的通勤电车准点驶过远处的高架桥。" } },
      { x = 6, y = 1, text = { "远处居民楼的窗户一扇接一扇亮起了晚饭时的灯。" } },
    },
    npcs = {
      {
        id = "rooftop_friend",
        kind = "friend",
        x = 7,
        y = 2,
        text = {
          "同桌扶着铁丝网站在风里，目光追着远处高架桥上的电车。",
          "「睦月，下个月我就要去外地上大学了。这半副耳机先留在你这儿吧。」",
          "你们并肩在晚风里站了一会儿，直到晚自习的预备铃从脚下的教学楼传上来。",
        },
      },
    },
    doors = {
      { x = 6, y = 8, target_map = "adolescent_nexus", target_x = 2, target_y = 4, label = "布告长廊",
        requires_not_overloaded = true },
    },
  },

  -- ==========================================================================
  -- ACT 3: ADULTHOOD (Nights 5 & 6)
  -- ==========================================================================
  adult_bedroom = {
    id = "adult_bedroom",
    title = "昏暗的出租屋",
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
        text = { "窗台上的绿萝垂着枯黄的叶尖，一动不动。" } },
      { id = "ad_desk", tile = 35, x = 8, y = 2, solid = true, label = "书桌",
        text = { "桌角的梦日记敞开着，扉页只剩下工整的姓氏「藤原」。" } },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 1, target_map = "adult_nexus", target_x = 8, target_y = 9, label = "地下换乘通道" },
    },
  },

  adult_nexus = {
    id = "adult_nexus",
    title = "地下换乘通道",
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
      { x = 14, y = 7, target_map = "cubicle_sea", target_x = 6, target_y = 8, label = "办公隔间",
        requires_not_overloaded = true },
      { x = 2, y = 3, target_map = "convenience_store", target_x = 6, target_y = 7, label = "深夜便利店",
        requires_not_overloaded = true },
      { x = 14, y = 3, target_map = "gray_snow_street", target_x = 6, target_y = 8, label = "落雪的街道",
        requires_not_overloaded = true },
      { x = 8, y = 1, action = "enter_final_night_door", label = "结霜的木门", requires_not_overloaded = true },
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
        text = { "「藤原小姐，今天也辛苦了。」客套的道别混进报站广播里，转眼就散了。" },
      },
    },
    doors = {
      { x = 7, y = 1, target_map = "adult_nexus", target_x = 2, target_y = 8, label = "地下换乘通道" },
      { x = 7, y = 6, target_map = "adult_nexus", target_x = 2, target_y = 8, label = "地下换乘通道" },
    },
  },

  cubicle_sea = {
    id = "cubicle_sea",
    title = "办公隔间",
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
      { id = "cub_1", tile = 61, x = 3, y = 3, solid = true, label = "工位",
        text = { "显示器还亮着没关的报表，光标停在最末一列。边框贴着便签：「请藤原小姐核对」。" } },
      { id = "cub_2", tile = 61, x = 6, y = 3, solid = true, label = "工位",
        text = { "敲击键盘的声响在隔板间此起彼伏，每个人都低着头处理手头的活计。" } },
      { id = "cub_3", tile = 61, x = 9, y = 3, solid = true, label = "工位",
        text = { "浅灰隔板一尘不染，桌角搁着半杯早就凉透的乌龙茶。" } },
      { id = "cub_4", tile = 61, x = 4, y = 6, solid = true, label = "工位",
        text = { "桌垫下的月历上，年末连休那几天用铅笔淡淡圈了出来。" } },
      { id = "cub_5", tile = 61, x = 8, y = 6, solid = true, label = "工位",
        text = { "桌底下的主机风扇持续转着，吹出温热的干风。" } },
    },
    interact_tiles = {},
    npcs = {
      {
        id = "office_ped",
        kind = "pedestrian",
        x = 6,
        y = 5,
        patrol = { x1 = 3, x2 = 9 },
        text = { "「藤原小姐，明早开会要用的资料麻烦下班前发我一份，多谢。」" },
      },
    },
    doors = {
      { x = 6, y = 9, target_map = "adult_nexus", target_x = 14, target_y = 8, label = "地下换乘通道" },
    },
  },

  convenience_store = {
    id = "convenience_store",
    title = "深夜便利店",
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
      { id = "drink_warmer", tile = 63, x = 3, y = 2, solid = true, action = "pickup_hot_drink", label = "保温柜" },
      { id = "store_shelf", tile = 63, x = 4, y = 2, solid = true, label = "货架",
        text = { "保温柜里的热红茶与罐装咖啡码得整整齐齐，玻璃门内侧凝着一层细水珠。" } },
      { id = "store_counter_1", tile = 64, x = 8, y = 3, solid = true, action = "store_phone_counter", label = "收银台" },
      { id = "store_counter_2", tile = 64, x = 9, y = 3, solid = true, action = "store_phone_counter", label = "收银台" },
    },
    interact_tiles = {},
    npcs = {
      {
        id = "night_clerk",
        kind = "clerk",
        x = 8,
        y = 2,
        label = "夜班店员",
        text = {
          "值夜班的店员扫完条码，双手递过袋子：「这么晚下班，辛苦了。」",
          "门头的电子迎宾铃随着冷风响了两声，又停了下来。",
        },
      },
    },
    doors = {
      { x = 6, y = 8, target_map = "adult_nexus", target_x = 2, target_y = 4, label = "地下换乘通道" },
    },
  },

  gray_snow_street = {
    id = "gray_snow_street",
    title = "落雪的街道",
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
        text = { "公交站台的塑料长椅积了一层混着灰尘的薄雪，按上去已经结了硬壳。" } },
      { id = "hidden_warm_win", tile = 50, x = 8, y = 2, solid = false, reveal_tag = "warm_window", label = "三楼的亮窗",
        text = { "你顺着微暖的视线抬头望去，街对面三楼有一扇窗亮着黄灯，窗帘后升起一团水壶烧开的白汽。" } },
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
      { x = 6, y = 9, target_map = "adult_nexus", target_x = 14, target_y = 4, label = "地下换乘通道" },
    },
  },

  -- ==========================================================================
  -- FINAL NIGHT: DECEMBER 31 & FAREWELL ROOM
  -- ==========================================================================
  final_courtyard = {
    id = "final_courtyard",
    title = "落雪的旧院",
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
        text = { "细雪落在白色菊花瓣上，新雪和花瓣几乎分不出边界。" } },
      { id = "final_flowers_r", tile = 39, x = 8, y = 2, solid = true,
        text = { "远处寺庙跨年的钟声隔着雪夜传过来，一下接一下，间隔很长。" } },
      { id = "final_shoes", tile = 38, x = 5, y = 2, solid = true,
        text = { "当年上锁的那扇拉门，今晚留着一道能推开的缝。" } },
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
        text = { "门边并排摆着一大一小两双旧鞋，鞋尖都朝向门外。" } },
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
  -- EIGHT DEDICATED INDEPENDENT LEFT-BEHIND ROOMS
  -- ==========================================================================
  ruin_umbrella = {
    id = "ruin_umbrella",
    title = "潮湿的空廊",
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
          "一把合不拢的旧伞骨架横在潮湿的木地板上。",
          "你弯腰碰了碰伞柄，它已经同木板浸在了一起，再也拿不起来了。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin", label = "离开" } },
  },

  ruin_crayon = {
    id = "ruin_crayon",
    title = "褪色的街角",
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
          "水泥地上还留着几道发白的蜡笔格子印。",
          "颜色早就被雨水冲淡了，蹲下来也辨不出原本画的是什么。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin", label = "离开" } },
  },

  ruin_firefly_jar = {
    id = "ruin_firefly_jar",
    title = "空瓶的田埂",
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
          "枯草丛里倒着两只没拧盖子的空玻璃瓶，瓶口扎过换气小孔的铁皮已经锈了。",
          "瓶底只剩干草屑，里面一点亮光也没有。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin", label = "离开" } },
  },

  ruin_paper_crown = {
    id = "ruin_paper_crown",
    title = "落灰的旧桌",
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
          "一顶压扁的旧纸王冠落在角落里，胶水早就干透，金锡纸卷起了边。",
          "纸面受潮又干脆，指尖一碰就掉下细碎的纸屑。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin", label = "离开" } },
  },

  ruin_mother_tape = {
    id = "ruin_mother_tape",
    title = "散落的磁带",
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
          "深褐色的磁带条从塑料壳里散出来，一圈圈乱缠在旧地板上。",
          "你站着听了一会儿，四周只有穿堂风刮过木缝的声响。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin", label = "离开" } },
  },

  ruin_half_earphone = {
    id = "ruin_half_earphone",
    title = "缠结的旧线",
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
          "半副发黄的白色耳机缠在水泥地上，金属插头落了一层薄灰。",
          "当年在天台上分着听过的那首歌，现在连前奏也想不起来了。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin", label = "离开" } },
  },

  ruin_rooftop_key = {
    id = "ruin_rooftop_key",
    title = "生锈的铁门",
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
          "一把长了铜绿的钥匙卡在墙角砖缝里，风从铁丝网的破口灌进来。",
          "锁孔和那扇通往天台的门都已经不在原处了。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin", label = "离开" } },
  },

  ruin_father_note = {
    id = "ruin_father_note",
    title = "褪色的便签",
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
          "一张晒褪了色的浅黄便签压在木板缝下，圆珠笔字迹只剩淡蓝的半截笔画。",
          "字已经认不全了，只记得当年常压在餐桌的盘子底下。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = { { x = 6, y = 8, action = "exit_ruin", label = "离开" } },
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
