-- Complete declarative maps and story objects for Night-2 Vertical Slice.
-- Strictly obeys SPIRITUAL_CORE.md and NARRATIVE_ARCHITECTURE.md writing rules:
--   - Zero abstract emotion words; concrete sensory details only.
--   - Every left-behind childhood item has its own dedicated walkable ruin map.
--   - Zero lock-and-key path blocks; perception lenses alter atmosphere & hidden details.
local maps = {}

-- Legend for ASCII tile grid compilation:
--   ' ' = void (1, solid)
--   'a' = apartment wood floor (2)       'A' = apartment wall (17, solid)
--   't' = tatami floor (3)               'S' = shoji wall (18, solid)
--   'n' = nexus checkered floor (4)      'N' = nexus dark wall (19, solid)
--   'g' = summer dusk grass (5)          'H' = dark hedge (26, solid)
--   'p' = dirt ridge path (6)            'W' = apartment window wall (29, solid)
--   'r' = wet rain veranda (7)           'R' = rain roof edge (31, solid)
--   'c' = crayon lane pavement (8)       'C' = crayon brick wall (28, solid)
--   'f' = farewell stone tiles (9)       'F' = locked farewell door (21, solid-interact)
--   'd' = adolescent wood floor (10)     'D' = adolescent wall (23, solid)
--   'e' = exam corridor linoleum (11)    'B' = ranking bulletin wall (24, solid)
--   'o' = rooftop concrete (12)          'O' = rooftop wire fence (27, solid)
--   'u' = ruin ash grass (13)            'X' = ruin cracked wall (32, solid)
--   'v' = ruin faded crayon (14)         'K' = calendar wall (49, solid)
--   'w' = ruin damp veranda (15)         'L' = wooden veranda rail (51, solid)
--   'q' = First Door pale stone (16)     'G' = First Door luminous frame (22, solid-interact)
--   'm' = standard doorway (20, solid-interact)
--   'z' = ruin doorway (25, solid-interact)
--   'h' = glowing hallway crack door (30, solid-interact)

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
  -- 1. Reality 1K Apartment — Dec 26, Night 2
  apartment_night2 = {
    id = "apartment_night2",
    title = "12月26日 · 出租屋",
    realm = "reality",
    bgm = "bgm_apartment",
    weather = "none",
    spawn = { x = 6, y = 6 },
    grid = {
      "AAWAAKAAAA",
      "AaaaaaaaaA",
      "AaaaaaaaaA",
      "AaaaaaaaaA",
      "AaaaaaaaaA",
      "AaaaaaaaaA",
      "AaaaaaaaaA",
      "AAAAAAAAAA",
    },
    props = {
      { id = "bed_top", tile = 33, x = 2, y = 2, solid = true, action = "reality_bed" },
      { id = "bed_bot", tile = 34, x = 2, y = 3, solid = true, action = "reality_bed" },
      { id = "nightstand", tile = 36, x = 3, y = 2, solid = true, action = "reality_phone" },
      { id = "desk", tile = 35, x = 8, y = 2, solid = true, action = "reality_desk" },
      { id = "pothos", tile = 37, x = 4, y = 2, solid = true,
        text = { "窗台上的绿萝，靠墙那几片叶子比上周黄了一点。" } },
    },
    interact_tiles = {
      { x = 3, y = 1, text = { "楼下便利店的招牌还亮着。那只灰猫蹲在自动贩卖机旁边。" } },
      { x = 6, y = 1, text = { "日历翻在十二月二十六日。明天就是今年最后一天上班。" } },
    },
    npcs = {},
    doors = {},
  },

  -- 2. Childhood Dream Tatami Bedroom (Act 1)
  childhood_bedroom = {
    id = "childhood_bedroom",
    title = "梦中的和室",
    realm = "dream_childhood",
    bgm = "bgm_childhood",
    weather = "dust",
    spawn = { x = 6, y = 5 },
    grid = {
      "SSSSSmSSSS",
      "SttttttttS",
      "SttttttttS",
      "SttttttttS",
      "SttttttttS",
      "SttttttttS",
      "SttttttttS",
      "SSSSSSSSSS",
    },
    props = {
      { id = "child_bed_top", tile = 33, x = 2, y = 2, solid = true,
        text = { "晒过太阳的棉被，枕头套边角洗得有点起毛。" } },
      { id = "child_bed_bot", tile = 34, x = 2, y = 3, solid = true,
        text = { "被角叠得很整齐。" } },
      { id = "child_desk", tile = 35, x = 8, y = 2, solid = true,
        text = { "矮桌上摊着一本画画本，旁边放着一只削得很短的铅笔。" } },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 1, target_map = "childhood_nexus", target_x = 8, target_y = 9, label = "门厅" },
    },
  },

  -- 3. Childhood Dream Nexus (门厅)
  childhood_nexus = {
    id = "childhood_nexus",
    title = "门厅",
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
      { x = 8, y = 11, target_map = "childhood_bedroom", target_x = 6, target_y = 2, label = "和室" },
      { x = 2, y = 6, target_map = "summer_ridge", target_x = 8, target_y = 9, label = "夏夜田埂" },
      { x = 14, y = 6, target_map = "rain_veranda", target_x = 2, target_y = 5, label = "雨檐廊下" },
      { x = 2, y = 3, target_map = "crayon_lane", target_x = 8, target_y = 9, label = "蜡笔街巷" },
      { x = 14, y = 3, target_map = "farewell_veranda", target_x = 6, target_y = 8, label = "告别室门廊" },
      { x = 8, y = 1, action = "first_door", label = "第一扇门" },
    },
  },

  -- 4. Childhood Area A: Summer Dusk Firefly Ridge (夏夜田埂)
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
      -- Hidden detail only visible when holding Firefly Jar!
      { id = "hidden_firefly_note", tile = 50, x = 11, y = 4, solid = false, reveal_tag = "firefly",
        text = { "微光底下，石阶上用粉笔写着歪歪扭扭的两个字：「睦月」。" } },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 8, y = 11, target_map = "childhood_nexus", target_x = 2, target_y = 7 },
    },
  },

  -- 5. Childhood Area B: Rainy Veranda (雨檐廊下)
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

  -- 6. Childhood Area C: Crayon Chalk Lane (蜡笔街巷)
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
      -- Hidden wall drawing revealed when holding Crayon!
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

  -- 7. Childhood Area D: Locked Farewell Room Veranda (告别室门廊)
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

  -- 8. Adolescent Dream Bedroom (Act 2 Opening — 17 years old)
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
      { id = "teen_bed_top", tile = 33, x = 2, y = 2, solid = true,
        text = { "床边堆着几摞历年真题。" } },
      { id = "teen_bed_bot", tile = 34, x = 2, y = 3, solid = true,
        text = { "闹钟定在早上六点半。" } },
      { id = "teen_desk", tile = 41, x = 8, y = 2, solid = true,
        text = {
          "书桌上压着一张父亲留下的浅黄色便签。",
          "上面写着一行工整的字：「热一下再吃，早点睡。」",
        } },
      -- Hidden pencil notes visible with Desk Lamp (transformed Firefly Jar) or Sketchbook!
      { id = "erased_margin", tile = 46, x = 6, y = 3, solid = false, reveal_tag = "erased_notes",
        text = { "灯光照过去，桌角有橡皮擦了又擦的淡痕：志愿栏第一行空着。" } },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 1, target_map = "adolescent_nexus", target_x = 8, target_y = 9, label = "走廊" },
    },
  },

  -- 9. Adolescent Corridor & Independent Ruin Hub (少年走廊与独立遗址入口)
  adolescent_nexus = {
    id = "adolescent_nexus",
    title = "布告长廊",
    realm = "dream_adolescence",
    bgm = "bgm_adolescence",
    weather = "none",
    spawn = { x = 8, y = 9 },
    grid = {
      "DDDBBBBmBBBBDDD",
      "DeeeeeeeeeeeeeD",
      "DeeeeeeeeeeeeeD",
      "DeeeeeeeeeeeeeD",
      "DeeeeeeeeeeeeeD",
      "DeeeeeeeeeeeeeD",
      "DeeeeeeeeeeeeeD",
      "DeeeeeeeeeeeeeD",
      "DeeeeeeeeeeeeeD",
      "DeeeeeeeeeeeeeD",
      "DDDDDDDhDDDDDDD",
    },
    props = {},
    interact_tiles = {
      { x = 5, y = 1, text = { "白纸黑字的排名表贴满了整面墙。找了一圈，没看见自己的准考证号。" } },
      { x = 11, y = 1, text = { "红笔划掉了几行编号，纸角被走廊的风吹得微微卷起。" } },
    },
    -- Walk trigger at y == 6 injects forced "report_card" (4/3 visible hand squeeze!)
    triggers = {
      { id = "exam_squeeze", y = 6, action = "trigger_report_card_squeeze" },
    },
    -- Dynamic ruin doors populated at runtime from hand_state:get_ruin_ids() along left/right walls!
    ruin_door_slots = {
      { x = 1, y = 3 },
      { x = 1, y = 6 },
      { x = 1, y = 8 },
      { x = 15, y = 3 },
      { x = 15, y = 6 },
    },
    npcs = {
      {
        id = "corridor_ped_1",
        kind = "pedestrian",
        x = 6,
        y = 4,
        patrol = { x1 = 4, x2 = 12 },
        text = { "穿校服的无脸背影匆匆走过去，手里抱着试卷。" },
      },
      {
        id = "corridor_ped_2",
        kind = "pedestrian",
        x = 11,
        y = 7,
        patrol = { x1 = 4, x2 = 12 },
        text = { "走廊里只有鞋底擦过地板的声音。" },
      },
    },
    doors = {
      { x = 8, y = 11, target_map = "adolescent_bedroom", target_x = 6, target_y = 2, label = "书桌前" },
      { x = 8, y = 1, target_map = "rooftop_dusk", target_x = 6, target_y = 7, label = "傍晚天台",
        requires_not_overloaded = true },
    },
  },

  -- 10..14. FIVE DEDICATED INDEPENDENT RUIN SPACES (one for every childhood item!)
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
    doors = {
      { x = 6, y = 8, target_map = "adolescent_nexus", target_x = 8, target_y = 5 },
    },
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
    doors = {
      { x = 6, y = 8, target_map = "adolescent_nexus", target_x = 8, target_y = 5 },
    },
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
    doors = {
      { x = 6, y = 8, target_map = "adolescent_nexus", target_x = 8, target_y = 5 },
    },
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
          "留在这里的东西，门关上之后就带不走了。",
        } },
    },
    interact_tiles = {},
    npcs = {},
    doors = {
      { x = 6, y = 8, target_map = "adolescent_nexus", target_x = 8, target_y = 5 },
    },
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
    doors = {
      { x = 6, y = 8, target_map = "adolescent_nexus", target_x = 8, target_y = 5 },
    },
  },

  -- 15. Evening Rooftop (Vertical Slice Finale)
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
      { id = "rooftop_earphone", tile = 48, x = 8, y = 3, solid = true, action = "slice_rooftop_earphone" },
    },
    interact_tiles = {
      { x = 5, y = 1, action = "slice_rooftop_view" },
      { x = 6, y = 1, action = "slice_rooftop_view" },
      { x = 7, y = 1, action = "slice_rooftop_view" },
    },
    npcs = {
      {
        id = "rooftop_friend",
        kind = "friend",
        x = 7,
        y = 2,
        text = {
          "同桌站在铁丝网边看着远处的电车轨道。",
          "「睦月，下个月我就要搬去别的城市了。这半副耳机先放你这儿。」",
        },
      },
    },
    doors = {
      { x = 6, y = 8, target_map = "adolescent_nexus", target_x = 8, target_y = 2 },
    },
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
