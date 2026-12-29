-- Main game runtime orchestrating the Night-2 Vertical Slice of Project Mutsuki (《睦月》).
local display_mod = require("src.engine.display")
local input_mod = require("src.engine.input")
local audio_mod = require("src.engine.audio")
local retro_ui_mod = require("src.ui.retro_ui")
local save_store_mod = require("src.core.save_store")
local hand_state_mod = require("src.core.hand_state")
local display_math = require("src.core.display_math")
local items_data = require("src.content.slice_night2.items")
local maps_data = require("src.content.slice_night2.maps")

local game = {}

local TILE = 16
local BASE_SPEED = 56 -- pixels/sec on 320x240 logical world (gentle RM walking pace)

local function make_love_fs_adapter()
  -- Strictly love.filesystem ONLY: immune to Windows CJK username paths.
  return {
    getInfo = function(name)
      return love.filesystem.getInfo(name)
    end,
    read = function(name)
      local content = love.filesystem.read(name)
      return content
    end,
    write = function(name, data)
      return love.filesystem.write(name, data)
    end,
    remove = function(name)
      return love.filesystem.remove(name)
    end,
  }
end

local function slice_quads(img, cw, ch)
  local iw, ih = img:getDimensions()
  local cols = math.floor(iw / cw)
  local rows = math.floor(ih / ch)
  local quads = {}
  for r = 0, rows - 1 do
    quads[r] = {}
    for c = 0, cols - 1 do
      quads[r][c] = love.graphics.newQuad(c * cw, r * ch, cw, ch, iw, ih)
    end
  end
  return quads
end

local function make_tile_quads(img)
  local iw, ih = img:getDimensions()
  local cols = math.floor(iw / TILE)
  local rows = math.floor(ih / TILE)
  local quads = {}
  local id = 1
  for r = 0, rows - 1 do
    for c = 0, cols - 1 do
      quads[id] = love.graphics.newQuad(c * TILE, r * TILE, TILE, TILE, iw, ih)
      id = id + 1
    end
  end
  return quads
end

function game.new(args)
  local disp = display_mod.new()
  local inp = input_mod.new()
  local aud = audio_mod.new()
  local store = save_store_mod.new(make_love_fs_adapter())

  local tileset_img = love.graphics.newImage("assets/tiles/tileset.png")
  local items_img = love.graphics.newImage("assets/sprites/items.png")
  local npcs_img = love.graphics.newImage("assets/sprites/npcs.png")
  local mutsuki_imgs = {
    child = love.graphics.newImage("assets/sprites/mutsuki_child.png"),
    teen = love.graphics.newImage("assets/sprites/mutsuki_teen.png"),
    adult = love.graphics.newImage("assets/sprites/mutsuki_adult.png"),
  }

  local ui = retro_ui_mod.new(items_img)
  local hs = hand_state_mod.new(items_data.CATALOG)

  local headless_verify = false
  for _, a in ipairs(args or {}) do
    if a == "--headless-verify" then
      headless_verify = true
    end
  end

  local g = {
    disp = disp,
    inp = inp,
    aud = aud,
    store = store,
    ui = ui,
    hs = hs,
    tileset_img = tileset_img,
    tile_quads = make_tile_quads(tileset_img),
    items_img = items_img,
    item_quads = slice_quads(items_img, 16, 16),
    npcs_img = npcs_img,
    npc_quads = slice_quads(npcs_img, 16, 24),
    mutsuki_imgs = mutsuki_imgs,
    mutsuki_quads = slice_quads(mutsuki_imgs.child, 16, 24),

    screen = "advisory", -- "advisory" | "title" | "play" | "curtain"
    title_cursor = 1,
    focus_paused = false,

    -- World runtime state
    map = nil,
    px = 96,
    py = 96,
    dir = "down",
    walk_timer = 0,
    step_sfx_timer = 0,
    moving = false,
    npcs = {},
    particles = {},
    transition = nil, -- { phase="out"|"in", alpha=0, on_mid=fn }
    clock = 0,
    headless_verify = headless_verify,
    verify_step = 0,
  }

  local function rebuild_particles(self, weather)
    self.particles = {}
    if weather == "rain" then
      for i = 1, 52 do
        self.particles[i] = {
          x = math.random(0, display_math.WORLD_W),
          y = math.random(0, display_math.WORLD_H),
          vx = -18,
          vy = 135 + math.random(0, 40),
          len = 5 + math.random(0, 3),
        }
      end
    elseif weather == "fireflies" then
      for i = 1, 20 do
        self.particles[i] = {
          x = math.random(24, display_math.WORLD_W - 24),
          y = math.random(24, display_math.WORLD_H - 24),
          phase = math.random() * math.pi * 2,
          vx = (math.random() - 0.5) * 8,
          vy = (math.random() - 0.5) * 6,
        }
      end
    elseif weather == "dust" then
      for i = 1, 18 do
        self.particles[i] = {
          x = math.random(0, display_math.WORLD_W),
          y = math.random(0, display_math.WORLD_H),
          phase = math.random() * math.pi * 2,
          vx = 3 + math.random() * 4,
          vy = 4 + math.random() * 5,
        }
      end
    end
  end

  local function build_ruin_doors(self, m)
    local out = {}
    if m.id ~= "adolescent_nexus" or not m.ruin_door_slots then
      return out
    end
    local ruin_ids = self.hs:get_ruin_ids()
    for i, item_id in ipairs(ruin_ids) do
      local slot = m.ruin_door_slots[i]
      local def = items_data.CATALOG[item_id]
      if slot and def and def.ruin_map then
        out[#out + 1] = {
          x = slot.x,
          y = slot.y,
          item_id = item_id,
          target_map = def.ruin_map,
          label = def.ruin_label,
        }
      end
    end
    return out
  end

  function g:save_suspend_now()
    if self.screen ~= "play" or not self.map then
      return
    end
    self.store:save_suspend({
      map_id = self.map.id,
      px = math.floor(self.px),
      py = math.floor(self.py),
      dir = self.dir,
      hand = self.hs:to_snapshot(),
    })
  end

  function g:load_map(map_id, tile_x, tile_y, quiet)
    local m = assert(maps_data.get(map_id), "Unknown map: " .. tostring(map_id))
    self.map = m
    local sx = tile_x or m.spawn.x
    local sy = tile_y or m.spawn.y
    self.px = (sx - 1) * TILE + 8
    self.py = (sy - 1) * TILE + 8
    self.hs:set_sitting(false)
    self.hs:set_burying_face(false)

    -- Instantiate live NPCs for this room.
    self.npcs = {}
    for _, nd in ipairs(m.npcs or {}) do
      self.npcs[#self.npcs + 1] = {
        id = nd.id,
        kind = nd.kind,
        x = (nd.x - 1) * TILE + 8,
        y = (nd.y - 1) * TILE + 8,
        base_x = (nd.x - 1) * TILE + 8,
        base_y = (nd.y - 1) * TILE + 8,
        dir = 1,
        patrol = nd.patrol,
        text = nd.text,
      }
    end

    rebuild_particles(self, m.weather or "none")
    self.aud:play_bgm(m.bgm)
    self.aud:set_room_ambient(m.ambient)

    if not quiet and m.title then
      self.ui:show_banner(m.title)
    end
    self:save_suspend_now()
  end

  function g:fade_to(on_mid)
    if self.transition then
      return
    end
    self.transition = { phase = "out", alpha = 0, on_mid = on_mid }
  end

  function g:start_new_slice()
    self.hs = hand_state_mod.new(items_data.CATALOG)
    self.store:clear_suspend()
    self.store:clear_diary()
    self.store:reset_run_ledger()
    self.screen = "play"
    self:load_map("apartment_night2")
  end

  function g:continue_saved_slice()
    local snap = self.store:load_suspend() or self.store:load_diary()
    if not snap or not snap.map_id or not maps_data.get(snap.map_id) then
      self:start_new_slice()
      return
    end
    local ledger = self.store:load_ledger()
    self.hs = hand_state_mod.new(items_data.CATALOG)
    self.hs:load_snapshot(snap.hand, ledger)
    self.screen = "play"
    self:load_map(snap.map_id, nil, nil, false)
    if snap.px and snap.py then
      self.px = snap.px
      self.py = snap.py
    end
    self.dir = snap.dir or "down"
  end

  function g:get_title_options()
    local opts = {}
    local has_save = (self.store:load_suspend() ~= nil) or (self.store:load_diary() ~= nil)
    if has_save then
      opts[#opts + 1] = { id = "continue", label = "继续" }
    end
    opts[#opts + 1] = { id = "new", label = "从夜二开始" }
    opts[#opts + 1] = { id = "quit", label = "离开" }
    return opts
  end

  function g:is_solid_at(wx, wy)
    local m = self.map
    local tx = math.floor(wx / TILE) + 1
    local ty = math.floor(wy / TILE) + 1
    if tx < 1 or tx > m.w or ty < 1 or ty > m.h then
      return true
    end
    if m.solid[ty][tx] then
      return true
    end
    for _, p in ipairs(m.props or {}) do
      if p.solid and p.x == tx and p.y == ty then
        return true
      end
    end
    for _, npc in ipairs(self.npcs) do
      local dx = wx - npc.x
      local dy = wy - npc.y
      if dx * dx + dy * dy < 85 then
        return true
      end
    end
    return false
  end

  function g:facing_tile()
    local tx = math.floor(self.px / TILE) + 1
    local ty = math.floor(self.py / TILE) + 1
    if self.dir == "up" then
      return tx, ty - 1
    elseif self.dir == "down" then
      return tx, ty + 1
    elseif self.dir == "left" then
      return tx - 1, ty
    else
      return tx + 1, ty
    end
  end

  function g:handle_action(action_id)
    if action_id == "reality_bed" then
      self.ui:open_choice("床边", {
        { id = "sleep", label = "躺下入睡" },
        { id = "pillow", label = "把脸埋进枕头里待一会儿" },
        { id = "diary", label = "写梦日记（存档）" },
        { id = "leave", label = "再看看房间" },
      }, function(opt)
        if opt.id == "sleep" then
          self.aud:play_sfx("sfx_door_open", 0.6)
          local target = self.hs.doors_passed.door_1 and "adolescent_bedroom" or "childhood_bedroom"
          self:fade_to(function()
            self:load_map(target)
          end)
        elseif opt.id == "pillow" then
          -- SPIRITUAL_CORE.md: burying face in pillow, zero tears, zero judgment, zero timer.
          self.hs:set_burying_face(true)
          self.aud:play_sfx("sfx_sit", 0.65)
          self.ui:open_dialogue({
            "把脸埋进枕头里，房间很安静。",
            "冰箱偶尔发出很轻的嗡嗡声。眼睛干干的，一滴眼泪也没有。",
          })
        elseif opt.id == "diary" then
          self.store:save_diary({
            map_id = self.map.id,
            px = math.floor(self.px),
            py = math.floor(self.py),
            dir = self.dir,
            hand = self.hs:to_snapshot(),
          })
          self.ui:show_toast("已写进梦日记。")
          self.ui:open_dialogue({ "在床边的本子上写下了今天的日期。扉页上的名字还是「藤原睦月」。" })
        end
      end)
    elseif action_id == "reality_phone" then
      self.ui:open_dialogue({
        "扣在床头柜上的手机开着静音，屏幕按亮时有两条未读。",
        "同事：「藤原さん，明天仕事納め辛苦了，提前祝新年好。」",
        "父亲：「天冷了，今年不回来也没关系。记得按时吃饭。」",
      })
    elseif action_id == "reality_desk" then
      self.ui:open_dialogue({
        "桌上放着还没拆封的年越しそば，还有一本浅灰封皮的梦日记。",
      })
    elseif action_id == "locked_farewell_door" then
      self.hs.flags.touched_farewell = true
      self.aud:play_sfx("sfx_door_locked", 0.75)
      self.ui:open_dialogue({
        "门推不开。",
        "大人们在里面。门外有人轻声说，睦月在走廊等一会儿就好。",
      })
    elseif action_id == "first_door" then
      local bag = self.hs:get_held_ids()
      if not self.hs.flags.touched_farewell or #bag < 4 then
        self.aud:play_sfx("sfx_door_locked", 0.65)
        self.ui:open_dialogue({
          "门缝里透出很淡的白光，好像还没有到推开的时候。",
          "（再在童年的梦里走一走，看看告别室门廊，多捡几样东西吧。）",
        })
      else
        self.ui:open_door1_modal(bag, self.hs, function(chosen)
          local ok, left_behind = self.hs:pass_door_1(chosen, items_data.CHILDHOOD_IDS)
          if ok then
            self.store:record_door_passed("door_1", left_behind)
            self:fade_to(function()
              self:load_map("adolescent_bedroom")
              self.ui:open_dialogue({
                "门在身后合上了。",
                "手心里攥着的三样东西，好像和刚才不太一样了。",
              })
            end)
          end
        end)
      end
    elseif action_id == "trigger_report_card_squeeze" then
      if self.hs.flags.squeezed_report_card then
        return
      end
      self.hs.flags.squeezed_report_card = true
      self.hs:inject_forced_item("report_card")
      self.aud:play_sfx("sfx_squeeze", 0.85)
      self.ui:open_dialogue({
        "一张对折过的白纸塞进了手心。",
        "「成绩单」——最后一题的草稿写满了一整张，答题卡上空着。",
        "手心已经满了（4 / 3）。脚步沉了下来，前面的门也推不动。",
      }, function()
        self:open_squeeze_prompt()
      end)
    elseif action_id == "slice_rooftop_earphone" then
      if not self.hs.flags.inspected_earphone then
        self.hs.flags.inspected_earphone = true
        self.aud:play_sfx("sfx_pickup", 0.65)
      end
      self.ui:open_dialogue({
        "护栏边放着半副白色耳机。风吹过来，电车从远处缓缓开过去。",
        "你可以按 C 在天台上坐一会儿，或者走到栏杆前眺望傍晚的街道。",
      })
    elseif action_id == "slice_rooftop_view" then
      self.ui:open_choice("傍晚的街道照常亮起灯火。", {
        { id = "finish", label = "安静地看完这段傍晚（结束垂直切片）" },
        { id = "stay", label = "再待一会儿" },
      }, function(opt)
        if opt.id == "finish" then
          self.store:record_ending_mark("slice_dusk")
          self:fade_to(function()
            self.screen = "curtain"
            self.aud:play_bgm("bgm_apartment")
            self.aud:set_room_ambient(nil)
          end)
        end
      end)
    end
  end

  function g:open_squeeze_prompt()
    self.ui:open_squeeze_modal(self.hs, function(drop_id)
      local form = self.hs:get_item_form(drop_id)
      local ok = self.hs:set_down_item(drop_id)
      if ok then
        self.store:record_door_passed("squeeze_act2", { drop_id })
        self:save_suspend_now()
        self.ui:open_dialogue({
          "把「" .. (form and form.name or drop_id) .. "」轻轻放在了走廊地板上。",
          "手心空回来了。走廊旁多出了一扇旧门。",
        })
      end
    end)
  end

  function g:interact()
    local m = self.map
    local cx = math.floor(self.px / TILE) + 1
    local cy = math.floor(self.py / TILE) + 1
    local fx, fy = self:facing_tile()
    local active_lens = self.hs:get_active_lens()

    -- 1. Check pickups & props at current or facing tile
    for _, p in ipairs(m.props or {}) do
      local match = (p.x == fx and p.y == fy) or (not p.solid and p.x == cx and p.y == cy)
      if match then
        if p.reveal_tag and active_lens.reveal_tag ~= p.reveal_tag then
          match = false
        end
      end
      if match then
        if p.item_id then
          if not self.hs:has_item(p.item_id) and not self.hs:has_ruin(p.item_id) then
            local ok = self.hs:collect_childhood_item(p.item_id)
            if ok then
              local form = self.hs:get_item_form(p.item_id)
              self.aud:play_sfx("sfx_pickup", 0.75)
              self:save_suspend_now()
              self.ui:open_dialogue({
                "捡起了「" .. form.name .. "」。",
                form.desc,
              })
              return
            end
          end
        elseif p.action then
          self:handle_action(p.action)
          return
        elseif p.text then
          self.ui:open_dialogue(p.text)
          return
        end
      end
    end

    -- 2. Check dynamic ruin doors in adolescent_nexus
    for _, rd in ipairs(build_ruin_doors(self, m)) do
      if rd.x == fx and rd.y == fy then
        self.aud:play_sfx("sfx_door_open", 0.65)
        self:fade_to(function()
          self:load_map(rd.target_map)
        end)
        return
      end
    end

    -- 3. Check standard & story doors
    for _, d in ipairs(m.doors or {}) do
      if (d.x == fx and d.y == fy) or (d.x == cx and d.y == cy) then
        if d.action then
          self:handle_action(d.action)
          return
        elseif d.requires_not_overloaded and not self.hs:can_pass_doors() then
          self.aud:play_sfx("sfx_door_locked", 0.7)
          self.ui:open_dialogue({
            "手里抓得太满了，腾不出手推开门。",
          }, function()
            self:open_squeeze_prompt()
          end)
          return
        elseif d.target_map then
          self.aud:play_sfx("sfx_door_open", 0.65)
          self:fade_to(function()
            self:load_map(d.target_map, d.target_x, d.target_y)
          end)
          return
        end
      end
    end

    -- 4. Check NPCs nearby in facing direction
    for _, npc in ipairs(self.npcs) do
      local nx = math.floor(npc.x / TILE) + 1
      local ny = math.floor(npc.y / TILE) + 1
      if math.abs(nx - fx) <= 1 and math.abs(ny - fy) <= 1 then
        if npc.text then
          self.ui:open_dialogue(npc.text)
          return
        end
      end
    end

    -- 5. Check static wall/tile inspections
    for _, it in ipairs(m.interact_tiles or {}) do
      if it.x == fx and it.y == fy then
        if it.action then
          self:handle_action(it.action)
        elseif it.text then
          self.ui:open_dialogue(it.text)
        end
        return
      end
    end
  end

  function g:open_pause_menu()
    local entries = {
      {
        label = "继续",
        on_confirm = function()
          self.ui:close_modal()
        end,
      },
    }
    if self.hs:is_overloaded() then
      entries[#entries + 1] = {
        label = "整理手心 (4/3)",
        on_confirm = function()
          self.ui:close_modal()
          self:open_squeeze_prompt()
        end,
      }
    end
    if self.map and self.map.realm ~= "reality" then
      entries[#entries + 1] = {
        label = "掐自己醒来",
        on_confirm = function()
          self.ui:close_modal()
          self.aud:play_sfx("sfx_sit", 0.7)
          self:fade_to(function()
            self:load_map("apartment_night2")
          end)
        end,
      }
    end
    entries[#entries + 1] = {
      label = function()
        return string.format("音量：%d%%  （←/→）", math.floor(self.aud.master_volume * 100 + 0.5))
      end,
      on_left = function()
        self.aud:adjust_volume(-0.1)
        self.aud:play_sfx("sfx_ui_move", 0.5)
      end,
      on_right = function()
        self.aud:adjust_volume(0.1)
        self.aud:play_sfx("sfx_ui_move", 0.5)
      end,
    }
    entries[#entries + 1] = {
      label = function()
        return "严格整数倍缩放：" .. (self.disp.integer_only and "开" or "关")
      end,
      on_confirm = function()
        self.disp:toggle_integer_only()
      end,
    }
    entries[#entries + 1] = {
      label = "切换全屏 (F4 / Alt+Enter)",
      on_confirm = function()
        self.disp:toggle_fullscreen()
      end,
    }
    entries[#entries + 1] = {
      label = "回到标题",
      on_confirm = function()
        self:save_suspend_now()
        self.ui:close_modal()
        self.screen = "title"
        self.title_cursor = 1
      end,
    }
    self.ui:open_pause_modal(entries)
  end

  function g:update_world(dt)
    local lens = self.hs:get_active_lens()
    self.disp:update_lens(lens, dt)
    self.aud:update(dt, lens)

    -- Update particles
    for _, pt in ipairs(self.particles) do
      if self.map.weather == "rain" then
        local speed_scale = 1.0 - (lens.rain_softness or 0.0) * 0.35
        pt.x = (pt.x + pt.vx * dt * speed_scale) % display_math.WORLD_W
        pt.y = (pt.y + pt.vy * dt * speed_scale) % display_math.WORLD_H
      else
        pt.phase = (pt.phase or 0) + dt * 1.4
        pt.x = (pt.x + (pt.vx or 0) * dt) % display_math.WORLD_W
        pt.y = (pt.y + (pt.vy or 0) * dt) % display_math.WORLD_H
      end
    end

    -- Update patrolling faceless pedestrians reacting to crowd_distance lens!
    local desired_gap = lens.crowd_distance or 18
    for _, npc in ipairs(self.npcs) do
      if npc.patrol then
        local dx = npc.x - self.px
        local dy = npc.y - self.py
        local dist = math.sqrt(dx * dx + dy * dy)
        if dist < desired_gap and dist > 0.1 then
          -- Smoothly drift aside so Honor Ribbon keeps everyone physically distant!
          local push = 26 * dt
          local nx = npc.x + (dx / dist) * push
          local min_x = (npc.patrol.x1 - 1) * TILE + 8
          local max_x = (npc.patrol.x2 - 1) * TILE + 8
          npc.x = math.max(min_x, math.min(max_x, nx))
        elseif desired_gap <= 14 and dist < 34 then
          -- Half-earphone lens: pedestrian pauses quietly nearby instead of rushing past.
          npc.paused = true
        else
          npc.paused = false
          local speed = 14
          npc.x = npc.x + npc.dir * speed * dt
          local min_x = (npc.patrol.x1 - 1) * TILE + 8
          local max_x = (npc.patrol.x2 - 1) * TILE + 8
          if npc.x <= min_x then
            npc.x = min_x
            npc.dir = 1
          elseif npc.x >= max_x then
            npc.x = max_x
            npc.dir = -1
          end
        end
      end
    end

    if self.ui:is_blocking() then
      self.moving = false
      return
    end

    -- Quick lens cycling (Q / E / Tab)
    if self.map.realm ~= "reality" then
      if self.inp:was_pressed("lens_prev") then
        self.hs:cycle_active_item(-1)
        self.aud:play_sfx("sfx_ui_move", 0.45)
      elseif self.inp:was_pressed("lens_next") then
        self.hs:cycle_active_item(1)
        self.aud:play_sfx("sfx_ui_move", 0.45)
      end
    end

    -- Sit / Pause Anywhere (C): strictly zero penalty, zero timer, zero commentary!
    if self.inp:was_pressed("sit") then
      if self.hs.is_burying_face then
        self.hs:set_burying_face(false)
      else
        self.hs:toggle_sit()
        self.aud:play_sfx("sfx_sit", 0.55)
      end
      return
    end

    if self.inp:was_pressed("cancel") then
      self:open_pause_menu()
      return
    end

    if self.inp:was_pressed("confirm") then
      if self.hs.is_burying_face then
        self.hs:set_burying_face(false)
      elseif self.hs.is_sitting then
        self.hs:set_sitting(false)
      else
        self:interact()
      end
      return
    end

    local dx, dy = self.inp:get_move_vector()
    if (dx ~= 0 or dy ~= 0) and (self.hs.is_sitting or self.hs.is_burying_face) then
      -- Gently stand back up as soon as the player chooses to move again.
      self.hs:set_sitting(false)
      self.hs:set_burying_face(false)
    end

    local mult = self.hs:move_speed_multiplier()
    if (dx ~= 0 or dy ~= 0) and mult > 0 then
      if math.abs(dx) > math.abs(dy) then
        self.dir = dx < 0 and "left" or "right"
      else
        self.dir = dy < 0 and "up" or "down"
      end
      local step = BASE_SPEED * mult * dt
      local nx = self.px + dx * step
      local ny = self.py + dy * step
      if not self:is_solid_at(nx, self.py) then
        self.px = nx
      end
      if not self:is_solid_at(self.px, ny) then
        self.py = ny
      end
      self.moving = true
      self.walk_timer = self.walk_timer + dt * (6.2 * mult)
      self.step_sfx_timer = self.step_sfx_timer + dt
      if self.step_sfx_timer >= (0.34 / math.max(0.5, mult)) then
        self.step_sfx_timer = 0
        self.aud:play_sfx("sfx_step", 0.38, 0.94 + math.random() * 0.12)
      end

      -- Walk-line story triggers (e.g. exam corridor 4/3 report card squeeze)
      local ty = math.floor(self.py / TILE) + 1
      for _, trig in ipairs(self.map.triggers or {}) do
        if trig.y == ty then
          self:handle_action(trig.action)
          break
        end
      end
    else
      self.moving = false
      self.walk_timer = 0
      self.step_sfx_timer = 0.25
    end
  end

  --- Deterministic headless E2E smoke test used in GitHub Actions CI (`love . --headless-verify`).
  function g:step_headless_verify()
    self.verify_step = self.verify_step + 1
    if self.verify_step == 2 then
      -- Pass advisory -> start Night 2 Apartment
      self:start_new_slice()
    elseif self.verify_step == 4 then
      -- Enter Childhood Bedroom -> collect all 5 items -> visit farewell -> cross Door 1
      self:load_map("childhood_bedroom", nil, nil, true)
      for _, id in ipairs(items_data.CHILDHOOD_IDS) do
        self.hs:collect_childhood_item(id)
      end
      self.hs.flags.touched_farewell = true
      local ok, left = self.hs:pass_door_1(
        { "umbrella", "firefly_jar", "paper_crown" },
        items_data.CHILDHOOD_IDS
      )
      assert(ok and #left == 2, "Headless verify: Door 1 failed")
      self.store:record_door_passed("door_1", left)
    elseif self.verify_step == 6 then
      -- Enter Adolescent Bedroom & Corridor -> verify 4/3 squeeze -> drop 1 -> enter dedicated Ruin -> Rooftop
      self:load_map("adolescent_nexus", nil, nil, true)
      self.hs:inject_forced_item("report_card")
      assert(self.hs:is_overloaded(), "Headless verify: 4/3 overload expected")
      assert(self.hs:set_down_item("paper_crown"), "Headless verify: manual set-down failed")
      assert(self.hs:has_ruin("paper_crown"), "Headless verify: dropped item ruin missing")
      self:load_map("ruin_crayon", nil, nil, true)
    elseif self.verify_step == 8 then
      self:load_map("rooftop_dusk", nil, nil, true)
      self.hs:toggle_sit()
      assert(self.hs.is_sitting, "Headless verify: sit-anywhere failed")
    elseif self.verify_step == 10 then
      print("MUTSUKI_HEADLESS_VERIFY_OK")
      love.event.quit(0)
    end
  end

  function g:update(dt)
    if self.focus_paused and not self.headless_verify then
      self.inp:begin_frame()
      return
    end
    local clamped_dt = math.min(dt, 0.05)
    self.clock = self.clock + clamped_dt

    -- Global shortcuts (fullscreen & quick volume)
    if self.inp:was_pressed("fullscreen") then
      self.disp:toggle_fullscreen()
    end
    if self.inp:was_pressed("vol_down") then
      local v = self.aud:adjust_volume(-0.1)
      self.ui:show_toast(string.format("音量 %d%%", math.floor(v * 100 + 0.5)))
    elseif self.inp:was_pressed("vol_up") then
      local v = self.aud:adjust_volume(0.1)
      self.ui:show_toast(string.format("音量 %d%%", math.floor(v * 100 + 0.5)))
    end

    if self.headless_verify then
      self:step_headless_verify()
    end

    -- Handle room fade transitions
    if self.transition then
      local tr = self.transition
      if tr.phase == "out" then
        tr.alpha = math.min(1.0, tr.alpha + clamped_dt * 3.8)
        self.disp.fade = tr.alpha
        if tr.alpha >= 1.0 then
          if tr.on_mid then
            tr.on_mid()
          end
          tr.phase = "in"
        end
      else
        tr.alpha = math.max(0.0, tr.alpha - clamped_dt * 3.2)
        self.disp.fade = tr.alpha
        if tr.alpha <= 0.0 then
          self.transition = nil
        end
      end
      self.inp:begin_frame()
      return
    end

    if self.screen == "advisory" then
      if self.inp:was_pressed("confirm") or self.inp:was_pressed("cancel") then
        self.aud:play_sfx("sfx_ui_confirm", 0.55)
        self.screen = "title"
        self.aud:play_bgm("bgm_apartment")
      end
    elseif self.screen == "title" then
      self.aud:update(clamped_dt, nil)
      local opts = self:get_title_options()
      if self.title_cursor > #opts then
        self.title_cursor = 1
      end
      if self.inp:was_pressed("up") then
        self.title_cursor = ((self.title_cursor - 2) % #opts) + 1
        self.aud:play_sfx("sfx_ui_move", 0.5)
      elseif self.inp:was_pressed("down") then
        self.title_cursor = (self.title_cursor % #opts) + 1
        self.aud:play_sfx("sfx_ui_move", 0.5)
      elseif self.inp:was_pressed("confirm") then
        self.aud:play_sfx("sfx_ui_confirm", 0.6)
        local picked = opts[self.title_cursor]
        if picked.id == "continue" then
          self:fade_to(function()
            self:continue_saved_slice()
          end)
        elseif picked.id == "new" then
          self:fade_to(function()
            self:start_new_slice()
          end)
        elseif picked.id == "quit" then
          love.event.quit(0)
        end
      end
    elseif self.screen == "play" then
      self.ui:update(clamped_dt, self.inp, function(sfx_id, vol)
        self.aud:play_sfx(sfx_id, vol)
      end)
      self:update_world(clamped_dt)
    elseif self.screen == "curtain" then
      self.aud:update(clamped_dt, nil)
      if self.inp:was_pressed("confirm") or self.inp:was_pressed("cancel") then
        self.aud:play_sfx("sfx_ui_confirm", 0.55)
        self.screen = "title"
        self.title_cursor = 1
      end
    end

    self.inp:begin_frame()
  end

  function g:draw_world()
    local m = self.map
    if not m then
      return
    end
    local map_px_w = m.w * TILE
    local map_px_h = m.h * TILE
    local cam_x, cam_y
    if map_px_w <= display_math.WORLD_W then
      cam_x = math.floor((map_px_w - display_math.WORLD_W) / 2)
    else
      cam_x = math.floor(math.max(0, math.min(map_px_w - display_math.WORLD_W, self.px - display_math.WORLD_W / 2)))
    end
    if map_px_h <= display_math.WORLD_H then
      cam_y = math.floor((map_px_h - display_math.WORLD_H) / 2)
    else
      cam_y = math.floor(math.max(0, math.min(map_px_h - display_math.WORLD_H, self.py - display_math.WORLD_H / 2)))
    end

    love.graphics.push()
    love.graphics.translate(-cam_x, -cam_y)

    -- 1. Base tile map
    for ty = 1, m.h do
      for tx = 1, m.w do
        local tid = m.tiles[ty][tx]
        local q = self.tile_quads[tid]
        if q then
          love.graphics.draw(self.tileset_img, q, (tx - 1) * TILE, (ty - 1) * TILE)
        end
      end
    end

    -- 2. Dynamic independent ruin doors along corridor walls
    for _, rd in ipairs(build_ruin_doors(self, m)) do
      love.graphics.draw(self.tileset_img, self.tile_quads[25], (rd.x - 1) * TILE, (rd.y - 1) * TILE)
    end

    -- 3. Props, pickups & lens-revealed details
    local active_lens = self.hs:get_active_lens()
    for _, p in ipairs(m.props or {}) do
      local visible = true
      if p.reveal_tag and active_lens.reveal_tag ~= p.reveal_tag then
        visible = false
      end
      if visible then
        local px = (p.x - 1) * TILE
        local py = (p.y - 1) * TILE
        if p.item_id then
          if not self.hs:has_item(p.item_id) and not self.hs:has_ruin(p.item_id) then
            local form = self.hs:get_item_form(p.item_id, 1)
            local bob = math.floor(math.sin(self.clock * 2.8 + p.x) * 1.4)
            love.graphics.draw(self.items_img, self.item_quads[form.icon_row][form.icon_col], px, py + bob)
          end
        elseif p.npc_tile == "chair" then
          love.graphics.draw(self.npcs_img, self.npc_quads[1][3], px, py - 8)
        elseif p.tile and self.tile_quads[p.tile] then
          love.graphics.draw(self.tileset_img, self.tile_quads[p.tile], px, py)
        end
      end
    end

    -- 4. Y-sorted entities (NPCs + Mutsuki)
    local entities = {}
    for _, npc in ipairs(self.npcs) do
      entities[#entities + 1] = {
        y = npc.y,
        draw = function()
          local r, c = 0, 2
          local frame = (math.floor(self.clock * 2) % 2)
          if npc.kind == "mother" then
            r, c = 0, frame
          elseif npc.kind == "pedestrian" then
            r, c = 0, 2 + (npc.paused and 0 or frame)
          elseif npc.kind == "cat" then
            r, c = 1, frame
          elseif npc.kind == "friend" then
            r, c = 1, 2
          end
          love.graphics.draw(self.npcs_img, self.npc_quads[r][c], math.floor(npc.x - 8), math.floor(npc.y - 20))
        end,
      }
    end

    entities[#entities + 1] = {
      y = self.py,
      draw = function()
        local sprite_img
        if m.realm == "reality" then
          sprite_img = self.mutsuki_imgs.adult
        elseif m.realm == "dream_childhood" then
          sprite_img = self.mutsuki_imgs.child
        else
          sprite_img = self.mutsuki_imgs.teen
        end

        local row, col
        if self.hs.is_burying_face then
          row, col = 4, 2
        elseif self.hs.is_sitting then
          row, col = 4, 0
        else
          local dir_row = { down = 0, up = 1, left = 2, right = 3 }
          row = dir_row[self.dir] or 0
          if self.moving then
            local cycle = { 1, 0, 2, 0 }
            col = cycle[(math.floor(self.walk_timer) % 4) + 1]
          else
            col = 0
          end
        end
        local draw_x = self.hs.is_burying_face and (1 * TILE) or math.floor(self.px - 8)
        local draw_y = self.hs.is_burying_face and (1 * TILE + 2) or math.floor(self.py - 20)
        love.graphics.draw(sprite_img, self.mutsuki_quads[row][col], draw_x, draw_y)
      end,
    }

    table.sort(entities, function(a, b)
      return a.y < b.y
    end)
    for i = 1, #entities do
      entities[i].draw()
    end

    love.graphics.pop()

    -- 5. Weather particles on 320x240 world space
    if m.weather == "rain" then
      local softness = active_lens.rain_softness or 0.0
      love.graphics.setColor(0.65 + softness * 0.18, 0.76 + softness * 0.08, 0.88 - softness * 0.08, 0.42)
      for _, pt in ipairs(self.particles) do
        love.graphics.line(pt.x, pt.y, pt.x - 1, pt.y + pt.len)
      end
    elseif m.weather == "fireflies" then
      local boost = (active_lens.reveal_tag == "firefly") and 1.35 or 1.0
      for _, pt in ipairs(self.particles) do
        local a = (0.35 + 0.55 * (0.5 + 0.5 * math.sin(pt.phase))) * boost
        love.graphics.setColor(0.96, 0.91, 0.56, math.min(1.0, a))
        love.graphics.rectangle("fill", math.floor(pt.x), math.floor(pt.y), 2, 2)
      end
    elseif m.weather == "dust" then
      for _, pt in ipairs(self.particles) do
        local a = 0.22 + 0.20 * math.sin(pt.phase)
        love.graphics.setColor(0.86, 0.84, 0.78, a)
        love.graphics.rectangle("fill", math.floor(pt.x), math.floor(pt.y), 1, 1)
      end
    end
    love.graphics.setColor(1, 1, 1, 1)
  end

  function g:draw()
    self.disp:begin_world()
    if self.screen == "play" then
      self:draw_world()
    end

    self.disp:begin_ui()
    if self.screen == "advisory" then
      self.ui:draw_advisory()
    elseif self.screen == "title" then
      local ledger = self.store:load_ledger()
      self.ui:draw_title(self.title_cursor, self:get_title_options(), ledger.ending_marks)
    elseif self.screen == "play" then
      self.ui:draw_hud(self.hs, self.map and self.map.realm)
      self.ui:draw_overlays()
      if self.focus_paused then
        love.graphics.setColor(0.04, 0.05, 0.08, 0.55)
        love.graphics.rectangle("fill", 0, 0, display_math.UI_W, display_math.UI_H)
        love.graphics.setColor(0.86, 0.85, 0.80, 0.92)
        love.graphics.setFont(self.ui.font_main)
        local msg = "已暂停"
        local mw = self.ui.font_main:getWidth(msg)
        love.graphics.print(msg, math.floor(320 - mw / 2), 224)
      end
    elseif self.screen == "curtain" then
      local held_names = {}
      for _, id in ipairs(self.hs:get_held_ids()) do
        local f = self.hs:get_item_form(id)
        held_names[#held_names + 1] = f and f.name or id
      end
      local ruin_names = {}
      for _, id in ipairs(self.hs:get_ruin_ids()) do
        local def = items_data.CATALOG[id]
        ruin_names[#ruin_names + 1] = def and def.ruin_label or id
      end
      self.ui:draw_curtain(held_names, ruin_names)
    end
    self.disp:present()
  end

  function g:keypressed(key)
    self.inp:keypressed(key)
  end

  function g:gamepadpressed(button)
    self.inp:gamepadpressed(button)
  end

  function g:resize()
    self.disp:resize()
  end

  function g:focus(has_focus)
    self.focus_paused = not has_focus
    self.aud:set_focus_paused(not has_focus)
    if not has_focus then
      self:save_suspend_now()
    end
  end

  function g:quit()
    self:save_suspend_now()
    return false
  end

  return g
end

return game
