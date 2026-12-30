-- Complete 7-night game runtime for Project Mutsuki (《睦月》).
-- Covers Acts 1-3 (Nights 1..6), Final Night (Dec 31 Omisoka), 8 dedicated independent ruins,
-- both one-off break-the-frame scenes, Sit/Pause Anywhere, foot-AABB collision with corner nudge,
-- cached ruin doors, subtle light pools, and all 3 equal endings (长眠/照常/睦月).
local display_mod = require("src.engine.display")
local input_mod = require("src.engine.input")
local audio_mod = require("src.engine.audio")
local retro_ui_mod = require("src.ui.retro_ui")
local save_store_mod = require("src.core.save_store")
local hand_state_mod = require("src.core.hand_state")
local display_math = require("src.core.display_math")
local logger_mod = require("src.core.logger")
local items_data = require("src.content.mutsuki.items")
local reality_data = require("src.content.mutsuki.reality")
local maps_data = require("src.content.mutsuki.maps")
local endings_data = require("src.content.mutsuki.endings")

local bump = require("lib.bump")
local anim8 = require("lib.anim8")
local flux = require("lib.flux")

local game = {}

local TILE = 16
local BASE_SPEED = 66
local RUN_MULT = 1.55
local FOOT_HALF_W = 4.5
local FOOT_HALF_H = 3.0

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

function game.new(args, shared_log)
  local log = shared_log or logger_mod.new(love.filesystem)
  if love.keyboard and love.keyboard.setTextInput then
    pcall(love.keyboard.setTextInput, false)
  end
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

  local ui = retro_ui_mod.new(items_img, log)
  local hs = hand_state_mod.new(items_data.CATALOG)

  local headless_verify = false
  for _, a in ipairs(args or {}) do
    if a == "--headless-verify" then
      headless_verify = true
    end
  end

  local love_ver = "mock"
  if love.getVersion then
    local ok_v, maj, min, rev = pcall(love.getVersion)
    if ok_v and maj then
      love_ver = string.format("%s.%s.%s", tostring(maj), tostring(min), tostring(rev))
    end
  end
  local os_name = (love.system and love.system.getOS and love.system.getOS()) or "unknown"
  local ww, wh = love.graphics.getDimensions()
  local dpi = (love.window and love.window.getDPIScale and love.window.getDPIScale()) or 1
  log:info("boot", {
    love = love_ver,
    os = os_name,
    win = tostring(ww) .. "x" .. tostring(wh),
    dpi = dpi,
    lens_shader = disp.lens_shader ~= nil,
    sharp_shader = disp.sharp_shader ~= nil,
    headless = headless_verify,
  })

  local mc_w, mc_h = mutsuki_imgs.adult:getDimensions()
  local sprite_cw = math.floor(mc_w / 3)
  local sprite_ch = math.floor(mc_h / 5)

  local mutsuki_grid = anim8.newGrid(sprite_cw, sprite_ch, mc_w, mc_h)
  local mutsuki_anims = {
    down = anim8.newAnimation(mutsuki_grid(2, 1, 1, 1, 3, 1, 1, 1), 0.16),
    up = anim8.newAnimation(mutsuki_grid(2, 2, 1, 2, 3, 2, 1, 2), 0.16),
    left = anim8.newAnimation(mutsuki_grid(2, 3, 1, 3, 3, 3, 1, 3), 0.16),
    right = anim8.newAnimation(mutsuki_grid(2, 4, 1, 4, 3, 4, 1, 4), 0.16),
  }

  local shadow_img = nil
  if love.filesystem and love.filesystem.getInfo and love.filesystem.getInfo("assets/sprites/shadow_mutsuki.png") then
    local ok_sh, s_img = pcall(love.graphics.newImage, "assets/sprites/shadow_mutsuki.png")
    if ok_sh and s_img then
      shadow_img = s_img
    end
  end

  local g = {
    log = log,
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
    mutsuki_cw = sprite_cw,
    mutsuki_ch = sprite_ch,
    mutsuki_quads = slice_quads(mutsuki_imgs.child, sprite_cw, sprite_ch),
    mutsuki_anims = mutsuki_anims,
    shadow_img = shadow_img,
    bump_world = nil,
    bump_player = { kind = "player" },

    screen = "advisory", -- "advisory" | "title" | "play" | "ending_card"
    title_cursor = 1,
    focus_paused = false,
    active_ending_id = nil,
    ending_in_progress = false,

    map = nil,
    return_nexus = "adolescent_nexus",
    ruin_doors = {},
    px = 96,
    py = 96,
    dir = "down",
    walk_timer = 0,
    step_sfx_timer = 0,
    moving = false,
    npcs = {},
    particles = {},
    draw_list = {},
    transition = nil,
    clock = 0,
    cat_x = 96,
    cat_y = 96,
    sleep_pause_idx = 0,

    headless_verify = headless_verify,
    verify_step = 0,
  }

  local function rebuild_particles(self, weather)
    self.particles = {}
    if weather == "rain" or weather == "red_rain" then
      for i = 1, 52 do
        self.particles[i] = {
          x = math.random(0, display_math.WORLD_W),
          y = math.random(0, display_math.WORLD_H),
          vx = -18,
          vy = 135 + math.random(0, 40),
          len = 5 + math.random(0, 3),
        }
      end
    elseif weather == "snow" then
      for i = 1, 38 do
        self.particles[i] = {
          x = math.random(0, display_math.WORLD_W),
          y = math.random(0, display_math.WORLD_H),
          vx = -6 + math.random() * 12,
          vy = 16 + math.random() * 14,
          phase = math.random() * math.pi * 2,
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

  function g:refresh_ruin_doors()
    local out = {}
    local m = self.map
    if not m or not m.ruin_door_slots then
      self.ruin_doors = out
      return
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
          label = "旧门 · " .. def.ruin_label,
        }
      end
    end
    self.ruin_doors = out
  end

  function g:save_suspend_now()
    if self.screen ~= "play" or self.ending_in_progress or not self.map or self.map.realm == "morning" then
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
    if m.id == "adolescent_nexus" or m.id == "adult_nexus" then
      self.return_nexus = m.id
    end
    local sx = tile_x or m.spawn.x
    local sy = tile_y or m.spawn.y
    self.px = (sx - 1) * TILE + 8
    self.py = (sy - 1) * TILE + 8
    self.cat_x = self.px - 14
    self.cat_y = self.py + 2
    self.sleep_pause_idx = 0
    self.hs:set_sitting(false)
    self.hs:set_burying_face(false)
    if self.ui and self.ui.set_active_portrait then
      if m.realm == "dream_childhood" then
        self.ui:set_active_portrait("child")
      elseif m.realm == "dream_adolescence" then
        self.ui:set_active_portrait("teen")
      else
        self.ui:set_active_portrait("adult")
      end
    end
    self:refresh_ruin_doors()

    self.npcs = {}
    for _, nd in ipairs(m.npcs or {}) do
      local skip = false
      if m.id == "subway_loop" and self.hs.flags.subway_lights_dimmed and nd.kind == "pedestrian" then
        skip = true
      end
      if nd.kind == "cat" and self.hs:has_item("stray_cat") then
        skip = true
      end
      if not skip then
        self.npcs[#self.npcs + 1] = {
          id = nd.id,
          kind = nd.kind,
          x = (nd.x - 1) * TILE + 8,
          y = (nd.y - 1) * TILE + 8,
          dir = 1,
          patrol = nd.patrol,
          text = nd.text,
          action = nd.action,
          label = nd.label,
        }
      end
    end

    rebuild_particles(self, m.weather or "none")
    -- Build bump.lua sliding collision world for this map.
    local bw = bump.newWorld(TILE)
    for ty = 1, m.h do
      for tx = 1, m.w do
        if m.solid[ty] and m.solid[ty][tx] then
          bw:add({ kind = "wall", tx = tx, ty = ty }, (tx - 1) * TILE, (ty - 1) * TILE, TILE, TILE)
        end
      end
    end
    for _, p in ipairs(m.props or {}) do
      if p.solid and not (m.solid[p.y] and m.solid[p.y][p.x]) then
        bw:add({ kind = "prop", id = p.id or p.label }, (p.x - 1) * TILE, (p.y - 1) * TILE, TILE, TILE)
      end
    end
    for _, npc in ipairs(self.npcs) do
      bw:add(npc, npc.x - 5, npc.y - 4, 10, 8)
    end
    -- World border guard rails
    bw:add({ kind = "border" }, -TILE, -TILE, (m.w + 2) * TILE, TILE)
    bw:add({ kind = "border" }, -TILE, m.h * TILE, (m.w + 2) * TILE, TILE)
    bw:add({ kind = "border" }, -TILE, 0, TILE, m.h * TILE)
    bw:add({ kind = "border" }, m.w * TILE, 0, TILE, m.h * TILE)
    bw:add(self.bump_player, self.px - FOOT_HALF_W, self.py - FOOT_HALF_H, FOOT_HALF_W * 2, FOOT_HALF_H * 2)
    self.bump_world = bw

    -- On Dec 31 (Night 7 Omisoka), the 1K apartment carries distant Joya no Kane chimes.
    local bgm_id = m.bgm
    if m.id == "apartment" and self.hs.night == 7 then
      bgm_id = "bgm_final_night"
    end
    self.aud:play_bgm(bgm_id)
    self.aud:set_room_ambient(m.ambient)

    if not quiet then
      local banner = m.title
      if m.id == "apartment" then
        banner = reality_data.get(self.hs.night).date_label
      end
      if banner then
        self.ui:show_banner(banner)
      end
    end
    self:save_suspend_now()
    if self.log then
      self.log:info("load_map", {
        map = m.id,
        realm = m.realm,
        night = self.hs.night,
        act = self.hs.act,
        spawn = tostring(sx) .. "," .. tostring(sy),
      })
    end
  end

  function g:fade_to(on_mid)
    if self.transition then
      return
    end
    self.transition = { phase = "out", alpha = 0, on_mid = on_mid }
  end

  function g:start_new_game(start_night)
    self.hs = hand_state_mod.new(items_data.CATALOG)
    self.hs.night = start_night or 1
    self.store:clear_suspend()
    self.store:clear_diary()
    self.store:reset_run_ledger()
    self.active_ending_id = nil
    self.ending_in_progress = false
    self.screen = "play"
    self:load_map("apartment")
  end

  function g:continue_saved_game()
    local snap = self.store:load_suspend() or self.store:load_diary()
    if not snap or not snap.map_id or not maps_data.get(snap.map_id) then
      self:start_new_game(1)
      return
    end
    local ledger = self.store:load_ledger()
    self.hs = hand_state_mod.new(items_data.CATALOG)
    self.hs:load_snapshot(snap.hand, ledger)
    self.ending_in_progress = false
    self.screen = "play"
    local target_map = snap.map_id
    local m = maps_data.get(target_map)
    if (m.realm == "dream_childhood" and self.hs.act >= 2)
        or (m.realm == "dream_adolescence" and self.hs.act >= 3) then
      target_map = "apartment"
    end
    self:load_map(target_map, nil, nil, false)
    if target_map == snap.map_id and snap.px and snap.py then
      self.px = snap.px
      self.py = snap.py
      self.dir = snap.dir or "down"
      if self.bump_world and self.bump_world:hasItem(self.bump_player) then
        self.bump_world:update(self.bump_player, self.px - FOOT_HALF_W, self.py - FOOT_HALF_H)
      end
    end
  end

  function g:get_title_options()
    local opts = {}
    local has_save = (self.store:load_suspend() ~= nil) or (self.store:load_diary() ~= nil)
    if has_save then
      opts[#opts + 1] = { id = "continue", label = "继续" }
    end
    opts[#opts + 1] = { id = "new_full", label = "从 12月25日 开始" }
    opts[#opts + 1] = { id = "new_night2", label = "从 12月26日 开始（测试跳关）" }
    opts[#opts + 1] = { id = "quit", label = "离开" }
    return opts
  end

  --- Check single tile/prop solidness at world point (wx, wy).
  function g:is_point_solid(wx, wy)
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
    return false
  end

  --- Foot-box AABB collision (prevents sprite shoulders from clipping into walls/furniture).
  function g:is_solid_at(wx, wy)
    if self:is_point_solid(wx - FOOT_HALF_W, wy - FOOT_HALF_H)
        or self:is_point_solid(wx + FOOT_HALF_W, wy - FOOT_HALF_H)
        or self:is_point_solid(wx - FOOT_HALF_W, wy + FOOT_HALF_H)
        or self:is_point_solid(wx + FOOT_HALF_W, wy + FOOT_HALF_H) then
      return true
    end
    for _, npc in ipairs(self.npcs) do
      local dx = wx - npc.x
      local dy = wy - npc.y
      if dx * dx + dy * dy < 100 then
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

  --- Shared NPC facing lookup: exact facing tile for static NPCs, gentle tolerance for patrolling NPCs.
  function g:find_facing_npc(fx, fy)
    local fcx = (fx - 1) * TILE + 8
    local fcy = (fy - 1) * TILE + 8
    for _, npc in ipairs(self.npcs) do
      if npc.patrol then
        if math.abs(npc.y - fcy) <= 10 and math.abs(npc.x - fcx) <= 14 then
          return npc
        end
      else
        local nx = math.floor(npc.x / TILE) + 1
        local ny = math.floor(npc.y / TILE) + 1
        if nx == fx and ny == fy then
          return npc
        end
      end
    end
    return nil
  end

  --- Compute quiet bottom-right facing cue so doors, independent ruins, and objects never feel blind.
  function g:get_facing_hint()
    local m = self.map
    if not m or m.realm == "morning" then
      return nil
    end
    local cx = math.floor(self.px / TILE) + 1
    local cy = math.floor(self.py / TILE) + 1
    local fx, fy = self:facing_tile()
    local active_lens = self.hs:get_active_lens()

    for _, p in ipairs(m.props or {}) do
      local match = (p.x == fx and p.y == fy) or (not p.solid and p.x == cx and p.y == cy)
      if match and p.reveal_tag and active_lens.reveal_tag ~= p.reveal_tag then
        match = false
      end
      if match then
        if p.item_id then
          local def = items_data.CATALOG[p.item_id]
          local collected = self.hs:has_item(p.item_id) or self.hs:has_ruin(p.item_id)
            or (def and def.act_origin == 2 and self.hs.flags["found_" .. p.item_id])
          if not collected then
            local form = self.hs:get_item_form(p.item_id, def and def.act_origin or 1)
            return "拾起 · " .. (form and form.name or p.item_id)
          end
        elseif p.label then
          return p.label
        elseif p.text or p.action then
          return "查看"
        end
      end
    end

    for _, rd in ipairs(self.ruin_doors) do
      if rd.x == fx and rd.y == fy then
        return rd.label
      end
    end

    for _, d in ipairs(m.doors or {}) do
      if (d.x == fx and d.y == fy) or (d.x == cx and d.y == cy) then
        return d.label or "门"
      end
    end

    for _, it in ipairs(m.interact_tiles or {}) do
      if it.x == fx and it.y == fy then
        return it.label or "查看"
      end
    end

    local npc = self:find_facing_npc(fx, fy)
    if npc then
      return npc.label or "靠近"
    end
    return nil
  end

  function g:trigger_ending(ending_id)
    if self.ending_in_progress or self.transition then
      return
    end
    local meta = assert(endings_data.META[ending_id], "Unknown ending: " .. tostring(ending_id))
    self.ending_in_progress = true
    self.active_ending_id = ending_id
    local seq = endings_data.build_sequence(ending_id, self.hs)
    self:fade_to(function()
      self:load_map("apartment_morning", 6, 5, true)
      self.aud:play_bgm(meta.bgm)
      self.aud:set_room_ambient(nil)
      self.ui:open_dialogue(seq, function()
        self.store:record_ending_mark(ending_id)
        self.store:clear_suspend()
        self.store:clear_diary()
        self.ending_in_progress = false
        self.screen = "ending_card"
      end)
    end)
  end

  function g:open_hand_manage_prompt(title, subtitle)
    self.ui:open_hand_modal(self.hs, title, subtitle, function(drop_id)
      local form = self.hs:get_item_form(drop_id)
      local def = items_data.CATALOG[drop_id]
      local ok = self.hs:set_down_item(drop_id)
      if ok then
        if def and def.ruin_map then
          self.store:record_door_passed("drop_" .. drop_id, { drop_id })
        end
        self:refresh_ruin_doors()
        self:save_suspend_now()
        if def and def.forced then
          self.ui:open_dialogue({
            "你把「" .. (form and form.name or drop_id) .. "」松手放下了。手心腾出了一格空位。",
          })
        else
          self.ui:open_dialogue({
            "你把「" .. (form and form.name or drop_id) .. "」放在了地板上。",
            "走廊墙边多出了一扇落灰的旧门，门后留着放下的旧处。",
          })
        end
      end
    end)
  end

  function g:handle_action(action_id)
    local nr = reality_data.get(self.hs.night)

    -- === REALITY 1K APARTMENT ACTIONS (Nights 1..7) ===
    if action_id == "reality_bed" then
      local opts = {
        { id = "sleep", label = "躺下入睡" },
        { id = "pillow", label = "把脸埋进枕头里待一会儿" },
        { id = "diary", label = "写梦日记（存档）" },
        { id = "leave", label = "再看看房间" },
      }
      self.ui:open_choice(nr.date_label, opts, function(opt)
        if opt.id == "sleep" then
          self.aud:play_sfx("sfx_door_open", 0.6)
          if self.hs.night == 7 then
            self.aud:play_sfx("sfx_bell", 0.75)
            self.hs.act = 4
          end
          self:fade_to(function()
            self:load_map(nr.dream_map)
          end)
        elseif opt.id == "pillow" then
          self.hs:set_burying_face(true)
          self.aud:play_sfx("sfx_sit", 0.65)
          self.ui:open_dialogue({
            "你把脸埋进枕头里，屋里一点声音也没有。",
            "只有冰箱压缩机隔一会儿响一阵低嗡。眼睛依然是干的，一滴眼泪也没有。",
          })
        elseif opt.id == "diary" then
          self.store:save_diary({
            map_id = self.map.id,
            px = math.floor(self.px),
            py = math.floor(self.py),
            dir = self.dir,
            hand = self.hs:to_snapshot(),
          })
          self:save_suspend_now()
          self.ui:show_toast("已写进梦日记。")
          self.ui:open_dialogue({ nr.diary_saved })
        end
      end)
    elseif action_id == "dream_bed" then
      self.ui:open_choice("梦里的床", {
        { id = "wake", label = "醒来" },
        { id = "stay", label = "再待一会儿" },
      }, function(opt)
        if opt.id == "wake" then
          self:pinch_to_wake()
        end
      end)
    elseif action_id == "reality_phone" then
      self.ui:open_dialogue(nr.phone(self.hs))
    elseif action_id == "reality_pothos" then
      self.ui:open_dialogue({ nr.pothos })
    elseif action_id == "reality_desk" then
      self.ui:open_dialogue({ nr.desk })
    elseif action_id == "reality_window" then
      self.ui:open_dialogue({ nr.window })
    elseif action_id == "reality_calendar" then
      self.ui:open_dialogue({ nr.calendar })

    -- === ACT 1: CHILDHOOD ===
    elseif action_id == "locked_farewell_door" then
      self.hs.flags.touched_farewell = true
      self.aud:play_sfx("sfx_door_locked", 0.75)
      self.ui:open_dialogue({
        "拉门从里面合着，推不开。",
        "大人们都在里头说话。走廊边有人低声哄你，让睦月在门外再等一会儿。",
      })
    elseif action_id == "first_door" then
      local bag = self.hs:get_held_ids()
      if self.hs.night == 1 then
        self.aud:play_sfx("sfx_door_locked", 0.55)
        if #bag < 2 then
          self.ui:open_dialogue({
            "门缝里透着白光，今夜还推不动。",
            "门厅两边的屋子里，似乎还落着几样没收好的旧物。",
          })
        else
          self.ui:open_dialogue({
            "门缝里透着白光，今夜还推不动。",
            "夜风穿过走廊。先回卧房的旧被褥边躺下醒来吧。",
          })
        end
      elseif not self.hs.flags.touched_farewell or #bag < 4 then
        self.aud:play_sfx("sfx_door_locked", 0.65)
        self.ui:open_dialogue({
          "门板发凉。院子尽头和周围几个房间里，还有没去看过的地方。",
        })
      else
        self.ui:open_door_modal(
          "推门之前 · 两只手只能带走三样",
          "（没带走的旧物会留在门后）",
          3,
          bag,
          self.hs,
          function(chosen)
            if self.transition then
              return
            end
            self:fade_to(function()
              local ok, left_behind = self.hs:pass_door_1(chosen, items_data.CHILDHOOD_IDS)
              if ok then
                self.store:record_door_passed("door_1", left_behind)
                self.store:clear_diary()
                self:load_map("apartment")
                self.ui:open_dialogue({
                  "你睁开眼时天已经黑透了。墙上的日历停在十二月二十七日。",
                })
              end
            end)
          end
        )
      end

    -- === ACT 2: ADOLESCENCE ===
    elseif action_id == "pickup_father_note" then
      if not self.hs.flags.found_father_note then
        self.hs.flags.found_father_note = true
        self.hs:discover_act2_item("father_note")
        local form = self.hs:get_item_form("father_note")
        self.aud:play_sfx("sfx_pickup", 0.7)
        self:save_suspend_now()
        self.ui:open_dialogue({
          "你从练习册底下抽出一张「父亲的便签」，上面写着工整的一行字：「热一下再吃，早点睡。」",
          form and form.effect or nil,
        }, function()
          if self.hs:is_overloaded() then
            self:open_hand_manage_prompt(
              string.format("手里拿不下了 (%d / 3)", #self.hs:get_held_ids()),
              "两只手最多拿住三样，选一件松手放下来腾出空位。"
            )
          end
        end)
      else
        self.ui:open_dialogue({ "练习册压过便签的地方留着一道浅印。" })
      end
    elseif action_id == "pickup_half_earphone" then
      if not self.hs.flags.found_half_earphone then
        self.hs.flags.found_half_earphone = true
        self.hs:discover_act2_item("half_earphone")
        local form = self.hs:get_item_form("half_earphone")
        self.aud:play_sfx("sfx_pickup", 0.7)
        self:save_suspend_now()
        self.ui:open_dialogue({
          "你捡起护栏边同桌留下的「半副耳机」，泛黄的白线绕成了一小圈。",
          form and form.effect or nil,
        }, function()
          if self.hs:is_overloaded() then
            self:open_hand_manage_prompt(
              string.format("手里拿不下了 (%d / 3)", #self.hs:get_held_ids()),
              "两只手最多拿住三样，选一件松手放下来腾出空位。"
            )
          end
        end)
      else
        self.ui:open_dialogue({ "铁丝网边吹来带着铁锈味的傍晚风。" })
      end
    elseif action_id == "trigger_report_card_squeeze" then
      if self.hs.flags.squeezed_report_card then
        return
      end
      self.hs.flags.squeezed_report_card = true
      self.hs:inject_forced_item("report_card")
      self.aud:play_sfx("sfx_squeeze", 0.85)
      self.ui:open_dialogue({
        "一张对折的白纸塞进了你手里。",
        "「成绩单」——最后一题的草稿演算了满满一页，答题卡上那栏却空着。",
        "双手超出了三格上限（4/3），脚步变得沉滞，也没法推门离开。",
      }, function()
        self:open_hand_manage_prompt(
          "手里拿不下了 (4 / 3)",
          "「成绩单」眼下松不开手。先放下一件旧物，才能推门往前走。"
        )
      end)
    elseif action_id == "exam_clock_break" or action_id == "exam_desk_inspect" then
      if self.hs.night < 4 then
        self.ui:open_dialogue({
          "课桌上压着空白答题卡，2B铅笔削得很尖。",
          "墙上的挂钟咔哒走着，离收卷铃响还有一阵子。",
        })
      elseif not self.hs.flags.exam_papers_flipped then
        self.hs.flags.exam_papers_flipped = true
        self.aud:play_sfx("sfx_paper_flip", 0.85)
        self.ui:open_dialogue({
          "墙上的挂钟秒针忽然顿住了。",
          "整间教室里的试卷在同一瞬间齐刷刷翻了面——每一张都雪白一片，一个字也没有。",
          "没有人抬头说话。走廊外面依然照常响起了下课铃。",
        })
      else
        self.ui:open_dialogue({ "课桌上的试卷两面都白得刺眼，一个字也没有。" })
      end
    elseif action_id == "advance_night_hint" then
      self.ui:open_dialogue({ "走廊尽头的高窗蒙着灰，外头天色已经暗下来了。" })
    elseif action_id == "second_door" then
      if self.hs.night < 4 then
        self.aud:play_sfx("sfx_door_locked", 0.6)
        self.ui:open_dialogue({
          "门锁还沉着。先回卧室的床边醒来，等明晚再来看看吧。",
        })
      elseif not self.hs.flags.exam_papers_flipped then
        self.aud:play_sfx("sfx_door_locked", 0.65)
        self.ui:open_dialogue({
          "走廊那头传来挂钟走动的滴答声。考场教室的门还敞着。",
        })
      else
        local cands = self.hs:get_door2_candidates()
        local req = math.min(2, #cands)
        self.ui:open_door_modal(
          "推门之前 · 除开成绩单，只能再带两样",
          "（其余带不走的旧物会留在门后）",
          req,
          cands,
          self.hs,
          function(chosen)
            if self.transition then
              return
            end
            self:fade_to(function()
              local ok, left_behind = self.hs:pass_door_2(chosen, items_data.ACT2_NONFORCED_IDS)
              if ok then
                self.store:record_door_passed("door_2", left_behind)
                self.store:clear_diary()
                self:load_map("apartment")
                self.ui:open_dialogue({
                  "你醒来时已是十二月二十九日。窗外天色灰白。",
                })
              end
            end)
          end
        )
      end

    -- === ACT 3: ADULTHOOD ===
    elseif action_id == "trigger_adult_squeeze" then
      if self.hs.flags.squeezed_adult then
        return
      end
      self.hs.flags.squeezed_adult = true
      self.hs:inject_forced_item("work_badge")
      self.hs:inject_forced_item("phone")
      self.aud:play_sfx("sfx_squeeze", 0.85)
      self.ui:open_dialogue({
        "印着「藤原」的塑料工牌和亮着屏幕的手机一并塞进了你手里。",
        "双手被占满了（4/3），不先腾出一格空位就没法推开通道里的门。",
      }, function()
        if self.hs:is_overloaded() then
          self:open_hand_manage_prompt(
            "手里拿不下了 (4 / 3)",
            "工牌和手机眼下松不开手。先放下一件带过来的旧物。"
          )
        end
      end)
    elseif action_id == "subway_break_trigger" then
      if self.hs.night < 6 then
        self.ui:open_dialogue({ "末班电车顺着轨道往前开，车厢里的人各自低头盯着手机屏幕。" })
      elseif not self.hs.flags.subway_lights_dimmed then
        self.hs.flags.subway_lights_dimmed = true
        self.npcs = {}
        self.aud:play_sfx("sfx_door_open", 0.7)
        self.ui:open_dialogue({
          "到站门开，车厢里的乘客照常起身下车，没有人回头。",
          "车顶灯管一节接一节熄了下去，报站广播仍按时刻表念着下一站站名。",
          "空下来的车厢里，靠门一侧的绒布长椅腾出了位置。",
        })
      else
        self.ui:open_dialogue({ "空车厢顺着铁轨晃动。报站广播准点响起，又停了下去。" })
      end
    elseif action_id == "subway_badge_seat" then
      if self.hs:has_item("work_badge") then
        self.aud:play_sfx("sfx_sit", 0.65)
        self.ui:open_choice("空出来的电车长椅。", {
          { id = "drop", label = "摘下「工牌（藤原）」留在座位上" },
          { id = "keep", label = "继续戴着" },
        }, function(opt)
          if opt.id == "drop" then
            self.hs:unlock_forced_item("work_badge")
            self.hs:set_down_item("work_badge")
            self:save_suspend_now()
            self.ui:open_dialogue({
              "你取下颈上的挂绳，把印着「藤原」的工牌放在蓝绿色绒布座位上。手心空出了一格。",
            })
          end
        end)
      else
        self.ui:open_dialogue({ "空荡的绒布座位摸上去还留着一点余温。" })
      end
    elseif action_id == "store_phone_counter" then
      if self.hs:has_item("phone") then
        self.ui:open_choice("便利店收银台边，手里的手机屏幕还亮着。", {
          { id = "mute", label = "关机并留在收银台一角" },
          { id = "keep", label = "继续拿在手里" },
        }, function(opt)
          if opt.id == "mute" then
            self.hs:unlock_forced_item("phone")
            self.hs.flags.phone_muted_in_dream = true
            self.hs:set_down_item("phone")
            self:save_suspend_now()
            self.aud:play_sfx("sfx_phone_vibe", 0.6)
            self.ui:open_dialogue({
              "你长按电源键关了机，工作群和未读提醒一并黑了下去。",
              "手心空出了一格。门口的自动感应门合拢时咔哒响了一声。",
            })
          end
        end)
      else
        self.ui:open_dialogue({ "收银台玻璃擦得很干净。夜班店员朝你点了一下头：「辛苦了。」" })
      end
    elseif action_id == "pickup_hot_drink" then
      if self.hs:has_item("hot_drink") then
        self.ui:open_dialogue({ "暖柜玻璃门内侧凝着一层薄薄的水汽。" })
      else
        local ok = self.hs:pick_up_hand_item("hot_drink")
        if ok then
          local form = self.hs:get_item_form("hot_drink")
          self.aud:play_sfx("sfx_pickup", 0.75)
          self:save_suspend_now()
          self.ui:open_dialogue({
            "你从暖柜里取出一罐热饮，烫手的铁罐贴着冻僵的指节。",
            form and form.effect or nil,
          })
        else
          self.ui:open_dialogue({
            "两只手都占满了（3/3），腾不出手指去拉开暖柜门。需先在菜单里放下一件随身物品，或去腾空双手。",
          })
        end
      end
    elseif action_id == "pickup_stray_cat" then
      if self.hs:has_item("stray_cat") then
        return
      end
      local ok = self.hs:pick_up_hand_item("stray_cat")
      if ok then
        local form = self.hs:get_item_form("stray_cat")
        self.aud:play_sfx("sfx_cat", 0.75)
        self.npcs = {}
        self:save_suspend_now()
        self.ui:open_dialogue({
          "你蹲下来摊开手掌，灰猫凑过来嗅了嗅指尖，迈步跟在了你脚边。",
          form and form.effect or nil,
        })
      else
        self.aud:play_sfx("sfx_cat", 0.65)
        self.ui:open_dialogue({
          "灰猫抬头看了一眼你攥满东西的双手（3/3），又缩回爪子蹲回墙根。腾出一格空手才能带它走。",
        })
      end
    elseif action_id == "enter_final_night_door" then
      if self.hs.night < 6 then
        self.aud:play_sfx("sfx_door_locked", 0.6)
        self.ui:open_dialogue({ "门外风声很紧，离年末最后一天还差一夜。先回出租屋的床边醒来吧。" })
      elseif not self.hs.flags.subway_lights_dimmed then
        self.aud:play_sfx("sfx_door_locked", 0.65)
        self.ui:open_dialogue({ "换乘通道那头传来末班电车进站的动静。" })
      else
        if self.transition then
          return
        end
        self.aud:play_sfx("sfx_bell", 0.7)
        self:fade_to(function()
          self.hs.night = 7
          self:load_map("apartment")
          self.ui:open_dialogue({
            "十二月三十一日，跨年夜。",
            "窗外隔着街区传来寺庙跨年的钟声，一下接一下，敲得很慢。",
          })
        end)
      end

    -- === FINAL NIGHT (DEC 31) & THREE EQUAL ENDINGS ===
    elseif action_id == "final_chair" then
      self.hs:set_sitting(true)
      self.aud:play_sfx("sfx_sit", 0.6)
      local lines = {
        "屋里很静。你在旧椅子上坐了下来。",
        "眼睛依然是干的，一滴眼泪也没有。",
      }
      if self.hs:has_item("mother_tape") and not self.hs.flags.final_tape_played then
        self.hs.flags.final_tape_played = true
        self.aud:play_bgm("amb_tape_hum")
        lines[#lines + 1] = "手里的旧磁带转了起来，屋里响起母亲晒被子时常哼的那半段调子。"
      end
      self.ui:open_dialogue(lines)
    elseif action_id == "final_morning_window" then
      self.ui:open_choice("朝向一月一日清晨的窗。", {
        { id = "open", label = "推开这扇窗" },
        { id = "stay", label = "再待一会儿" },
      }, function(opt)
        if opt.id == "open" then
          self.aud:play_sfx("sfx_door_open", 0.75)
          self:trigger_ending("mutsuki")
        end
      end)
    elseif action_id == "final_deep_bed" then
      local held = self.hs:get_held_ids()
      if self.sleep_pause_idx < #held then
        self.sleep_pause_idx = self.sleep_pause_idx + 1
        local item_id = held[self.sleep_pause_idx]
        local def = items_data.CATALOG[item_id]
        if def and def.sleep_sfx then
          self.aud:play_sfx(def.sleep_sfx, 0.7)
        else
          self.aud:play_sfx("sfx_sit", 0.55)
        end
        local pause_line = (def and def.sleep_pause) or "你手里的旧物碰了一下掌心。"
        self.ui:open_dialogue({ pause_line })
      elseif self.sleep_pause_idx == #held then
        self.sleep_pause_idx = self.sleep_pause_idx + 1
        self.aud:play_sfx("sfx_sit", 0.5)
        self.ui:open_dialogue({
          "停在童年时的那张旧床就在眼前，被角折得和很多年前一样齐整。再往前一步，就会躺下去。",
        })
      else
        self:trigger_ending("sleep")
      end

    elseif action_id == "exit_ruin" then
      local ret = self.return_nexus or ((self.hs.act >= 3) and "adult_nexus" or "adolescent_nexus")
      self.aud:play_sfx("sfx_door_open", 0.65)
      self:fade_to(function()
        self:load_map(ret, 8, 5)
      end)
    end
  end

  function g:interact()
    local m = self.map
    local cx = math.floor(self.px / TILE) + 1
    local cy = math.floor(self.py / TILE) + 1
    local fx, fy = self:facing_tile()
    local active_lens = self.hs:get_active_lens()

    local function log_hit(kind, target_id)
      if self.log then
        self.log:info("interact", {
          map = m and m.id or "none",
          pos = tostring(cx) .. "," .. tostring(cy),
          dir = self.dir,
          face = tostring(fx) .. "," .. tostring(fy),
          hit = kind .. ":" .. tostring(target_id),
          ui = self.ui:get_blocking_kind(),
          transition = self.transition ~= nil,
        })
      end
    end

    for _, p in ipairs(m.props or {}) do
      local match = (p.x == fx and p.y == fy) or (not p.solid and p.x == cx and p.y == cy)
      if match and p.reveal_tag and active_lens.reveal_tag ~= p.reveal_tag then
        match = false
      end
      if match then
        if p.item_id then
          local def = items_data.CATALOG[p.item_id]
          if def and def.act_origin == 1 then
            if not self.hs:has_item(p.item_id) and not self.hs:has_ruin(p.item_id) then
              local ok = self.hs:collect_childhood_item(p.item_id)
              if ok then
                local form = self.hs:get_item_form(p.item_id)
                self.aud:play_sfx("sfx_pickup", 0.75)
                self:save_suspend_now()
                self.ui:open_dialogue({
                  "你捡起了「" .. form.name .. "」。",
                  form.desc,
                  form.effect,
                })
                log_hit("pickup_act1", p.item_id)
                return
              end
            end
          elseif def and def.act_origin == 2 then
            if not self.hs.flags["found_" .. p.item_id] then
              self.hs.flags["found_" .. p.item_id] = true
              self.hs:discover_act2_item(p.item_id)
              local form = self.hs:get_item_form(p.item_id)
              self.aud:play_sfx("sfx_pickup", 0.75)
              self:save_suspend_now()
              self.ui:open_dialogue({
                "你捡起了「" .. form.name .. "」。",
                form.desc,
                form.effect,
              }, function()
                if self.hs:is_overloaded() then
                  self:open_hand_manage_prompt(
                    string.format("手里拿不下了 (%d / 3)", #self.hs:get_held_ids()),
                    "两只手最多拿住三样，选一件松手放下来腾出空位。"
                  )
                end
              end)
              log_hit("pickup_act2", p.item_id)
              return
            end
          end
        elseif p.action then
          self:handle_action(p.action)
          log_hit("prop_action", p.id .. "/" .. p.action)
          return
        elseif p.text then
          self.ui:open_dialogue(p.text)
          log_hit("prop_text", p.id)
          return
        end
      end
    end

    for _, rd in ipairs(self.ruin_doors) do
      if rd.x == fx and rd.y == fy then
        self.aud:play_sfx("sfx_door_open", 0.65)
        self:fade_to(function()
          self:load_map(rd.target_map)
        end)
        log_hit("ruin_door", rd.target_map)
        return
      end
    end

    for _, d in ipairs(m.doors or {}) do
      if (d.x == fx and d.y == fy) or (d.x == cx and d.y == cy) then
        if d.target_map == "farewell_veranda" and self.hs.night == 1 then
          self.aud:play_sfx("sfx_door_locked", 0.55)
          self.ui:open_dialogue({
            "门后一点动静也没有，今夜还拉不开。",
          })
          log_hit("door_locked", d.target_map)
          return
        end
        if d.requires_not_overloaded and not self.hs:can_pass_doors() then
          self.aud:play_sfx("sfx_door_locked", 0.7)
          self.ui:open_dialogue({ "两只手抓得太满了（4/3），腾不出手去推门。" }, function()
            self:open_hand_manage_prompt("手里拿不下了 (4 / 3)", "先松手放下一件旧物，才能推门离开。")
          end)
          log_hit("door_overloaded", d.target_map or d.action)
          return
        elseif d.action then
          self:handle_action(d.action)
          log_hit("door_action", d.action)
          return
        elseif d.target_map then
          self.aud:play_sfx("sfx_door_open", 0.65)
          self:fade_to(function()
            self:load_map(d.target_map, d.target_x, d.target_y)
          end)
          log_hit("door", d.target_map)
          return
        end
      end
    end

    for _, it in ipairs(m.interact_tiles or {}) do
      if it.x == fx and it.y == fy then
        if it.action then
          self:handle_action(it.action)
        elseif it.text then
          self.ui:open_dialogue(it.text)
        end
        log_hit("interact_tile", it.action or it.label or "tile")
        return
      end
    end

    local npc = self:find_facing_npc(fx, fy)
    if npc then
      if npc.action then
        self:handle_action(npc.action)
        log_hit("npc_action", npc.id)
        return
      elseif npc.text then
        self.ui:open_dialogue(npc.text)
        log_hit("npc_text", npc.id)
        return
      end
    end
    log_hit("miss", "none")
  end

  function g:pinch_to_wake()
    if self.map and self.map.realm == "final_night" then
      self:trigger_ending("routine")
      return
    end
    -- Unbroken 7-night advancement when waking up after each odd night's beat.
    if self.hs.night == 1 and #self.hs:get_held_ids() >= 2 then
      self.hs.night = 2
    elseif self.hs.night == 3 and self.hs.flags.squeezed_report_card then
      self.hs.night = 4
    elseif self.hs.night == 5 and self.hs.flags.squeezed_adult then
      self.hs.night = 6
    elseif self.hs.night == 6 and self.hs.flags.subway_lights_dimmed then
      self.hs.night = 7
    end
    self.aud:play_sfx("sfx_sit", 0.7)
    self:fade_to(function()
      self:load_map("apartment")
    end)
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
    if self.hs.act >= 2 and #self.hs:get_held_ids() > 0 then
      local lbl = self.hs:is_overloaded()
        and string.format("整理双手 (%d/3)", #self.hs:get_held_ids())
        or "查看 / 放下手里的东西"
      entries[#entries + 1] = {
        label = lbl,
        on_confirm = function()
          self.ui:close_modal()
          self:open_hand_manage_prompt(lbl, "两只手最多拿住三样。选一件眼下松得开手的东西放下。")
        end,
      }
    end
    if self.map and self.map.realm ~= "reality" and self.map.realm ~= "morning" then
      entries[#entries + 1] = {
        label = "掐自己醒来",
        on_confirm = function()
          self.ui:close_modal()
          self:pinch_to_wake()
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

  --- Smooth movement with bump.lua sliding collision and gentle corner-nudge past 1-tile doorways.
  function g:try_move(dx, dy, step)
    if self.bump_world and self.bump_world:hasItem(self.bump_player) then
      local cur_x = self.px - FOOT_HALF_W
      local cur_y = self.py - FOOT_HALF_H
      local goal_x = cur_x + dx * step
      local goal_y = cur_y + dy * step
      local actual_x, actual_y, _, len = self.bump_world:move(self.bump_player, goal_x, goal_y, function()
        return "slide"
      end)
      self.px = actual_x + FOOT_HALF_W
      self.py = actual_y + FOOT_HALF_H
      -- If pure axis movement is completely blocked by a doorway edge, apply subtle corner nudge.
      if len > 0 and math.abs(actual_x - cur_x) < 0.05 and math.abs(actual_y - cur_y) < 0.05 then
        local nudge = step * 0.65
        if dx ~= 0 and dy == 0 then
          if not self:is_solid_at(self.px + dx * step, self.py - 4)
              and not self:is_solid_at(self.px, self.py - nudge) then
            self.py = self.py - nudge
            self.bump_world:update(self.bump_player, self.px - FOOT_HALF_W, self.py - FOOT_HALF_H)
          elseif not self:is_solid_at(self.px + dx * step, self.py + 4)
              and not self:is_solid_at(self.px, self.py + nudge) then
            self.py = self.py + nudge
            self.bump_world:update(self.bump_player, self.px - FOOT_HALF_W, self.py - FOOT_HALF_H)
          end
        elseif dy ~= 0 and dx == 0 then
          if not self:is_solid_at(self.px - 4, self.py + dy * step)
              and not self:is_solid_at(self.px - nudge, self.py) then
            self.px = self.px - nudge
            self.bump_world:update(self.bump_player, self.px - FOOT_HALF_W, self.py - FOOT_HALF_H)
          elseif not self:is_solid_at(self.px + 4, self.py + dy * step)
              and not self:is_solid_at(self.px + nudge, self.py) then
            self.px = self.px + nudge
            self.bump_world:update(self.bump_player, self.px - FOOT_HALF_W, self.py - FOOT_HALF_H)
          end
        end
      end
      return
    end

    local nx = self.px + dx * step
    local ny = self.py + dy * step

    if dx ~= 0 and not self:is_solid_at(nx, self.py) then
      self.px = nx
    end
    if dy ~= 0 and not self:is_solid_at(self.px, ny) then
      self.py = ny
    end
  end

  function g:update_world(dt)
    local lens = self.hs:get_active_lens()
    self.disp:update_lens(lens, dt)
    self.aud:update(dt, lens)

    for _, pt in ipairs(self.particles) do
      if self.map.weather == "rain" or self.map.weather == "red_rain" then
        local speed_scale = 1.0 - (lens.rain_softness or 0.0) * 0.35
        pt.x = (pt.x + pt.vx * dt * speed_scale) % display_math.WORLD_W
        pt.y = (pt.y + pt.vy * dt * speed_scale) % display_math.WORLD_H
      elseif self.map.weather == "snow" then
        pt.phase = (pt.phase or 0) + dt * 1.2
        pt.x = (pt.x + (pt.vx + math.sin(pt.phase) * 5) * dt) % display_math.WORLD_W
        pt.y = (pt.y + pt.vy * dt) % display_math.WORLD_H
      else
        pt.phase = (pt.phase or 0) + dt * 1.4
        pt.x = (pt.x + (pt.vx or 0) * dt) % display_math.WORLD_W
        pt.y = (pt.y + (pt.vy or 0) * dt) % display_math.WORLD_H
      end
    end

    if self.hs:has_item("stray_cat") and self.map.realm ~= "reality" and self.map.realm ~= "morning" then
      local target_x = self.hs.is_sitting and (self.px + 13) or (self.px - 14)
      local target_y = self.py + 2
      local dx = target_x - self.cat_x
      local dy = target_y - self.cat_y
      local dist = math.sqrt(dx * dx + dy * dy)
      if dist > 2 then
        local follow = math.min(dist, 42 * dt)
        self.cat_x = self.cat_x + (dx / dist) * follow
        self.cat_y = self.cat_y + (dy / dist) * follow
      end
    end

    local desired_gap = lens.crowd_distance or 18
    for _, npc in ipairs(self.npcs) do
      if npc.patrol then
        local dx = npc.x - self.px
        local dy = npc.y - self.py
        local dist = math.sqrt(dx * dx + dy * dy)
        if dist < desired_gap and dist > 0.1 then
          local push = 26 * dt
          local nx = npc.x + (dx / dist) * push
          local min_x = (npc.patrol.x1 - 1) * TILE + 8
          local max_x = (npc.patrol.x2 - 1) * TILE + 8
          npc.x = math.max(min_x, math.min(max_x, nx))
        elseif desired_gap <= 14 and dist < 34 then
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
        if self.bump_world and self.bump_world:hasItem(npc) then
          self.bump_world:update(npc, npc.x - 5, npc.y - 4)
        end
      end
    end

    if self.ui:is_blocking() or self.map.realm == "morning" then
      self.moving = false
      return
    end

    if self.map.realm ~= "reality" then
      if self.inp:was_pressed("lens_prev") then
        self.hs:cycle_active_item(-1)
        self.aud:play_sfx("sfx_ui_move", 0.45)
      elseif self.inp:was_pressed("lens_next") then
        self.hs:cycle_active_item(1)
        self.aud:play_sfx("sfx_ui_move", 0.45)
      end
    end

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
      if self.hs.is_burying_face then
        self.hs:set_burying_face(false)
      else
        self:open_pause_menu()
      end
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
      self.hs:set_sitting(false)
      self.hs:set_burying_face(false)
    end

    local mult = self.hs:move_speed_multiplier()
    local is_running = self.inp:is_down("run") and not self.hs:is_overloaded()
    local run_scale = is_running and RUN_MULT or 1.0
    if (dx ~= 0 or dy ~= 0) and mult > 0 then
      if math.abs(dx) > math.abs(dy) then
        self.dir = dx < 0 and "left" or "right"
      else
        self.dir = dy < 0 and "up" or "down"
      end
      self:try_move(dx, dy, BASE_SPEED * mult * run_scale * dt)
      self.moving = true
      local anim = self.mutsuki_anims[self.dir]
      if anim then
        anim:update(dt * mult * run_scale)
      end
      self.walk_timer = self.walk_timer + dt * (6.2 * mult * run_scale)
      self.step_sfx_timer = self.step_sfx_timer + dt
      if self.step_sfx_timer >= (0.31 / math.max(0.5, mult * run_scale)) then
        self.step_sfx_timer = 0
        self.aud:play_sfx("sfx_step", is_running and 0.44 or 0.36, 0.94 + math.random() * 0.12)
      end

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
      local anim = self.mutsuki_anims[self.dir]
      if anim then
        anim:gotoFrame(2)
      end
    end
  end

  --- Complete 7-night headless E2E verification run in GitHub Actions CI (`love . --headless-verify`).
  function g:step_headless_verify()
    self.verify_step = self.verify_step + 1
    if self.verify_step == 2 then
      -- Night 1 -> collect 2 -> wake advances cleanly to Night 2 -> collect all 5 -> Door 1 -> Night 3
      self:start_new_game(1)
      self:load_map("childhood_bedroom", nil, nil, true)
      self.hs:collect_childhood_item("umbrella")
      self.hs:collect_childhood_item("crayon")
      self:pinch_to_wake()
      assert(self.hs.night == 2, "Verify: Night 1 -> Night 2 progression failed")
      self.transition = nil
      self:load_map("childhood_nexus", nil, nil, true)
      for _, id in ipairs(items_data.CHILDHOOD_IDS) do
        self.hs:collect_childhood_item(id)
      end
      self.hs.flags.touched_farewell = true
      local ok1, left1 = self.hs:pass_door_1(
        { "umbrella", "firefly_jar", "paper_crown" },
        items_data.CHILDHOOD_IDS
      )
      assert(ok1 and #left1 == 2 and self.hs.night == 3, "Verify: Door 1 -> Night 3 failed")
    elseif self.verify_step == 4 then
      -- Night 3 squeeze -> wake advances cleanly to Night 4 -> Exam Break-the-Frame -> Door 2 -> Night 5
      self:load_map("adolescent_nexus", nil, nil, true)
      self.hs.flags.squeezed_report_card = true
      self.hs:inject_forced_item("report_card")
      assert(self.hs:is_overloaded(), "Verify: Act 2 4/3 overload expected")
      assert(self.hs:set_down_item("paper_crown"), "Verify: Act 2 drop failed")
      self:pinch_to_wake()
      assert(self.hs.night == 4, "Verify: Night 3 -> Night 4 progression failed")
      self.transition = nil
      self:load_map("exam_classroom", nil, nil, true)
      self.hs.flags.exam_papers_flipped = true
      self.hs:discover_act2_item("half_earphone")
      self.hs:discover_act2_item("father_note")
      local ok2, left2 = self.hs:pass_door_2({ "umbrella", "half_earphone" }, items_data.ACT2_NONFORCED_IDS)
      assert(ok2 and #left2 >= 2 and self.hs.night == 5, "Verify: Door 2 -> Night 5 failed")
    elseif self.verify_step == 6 then
      -- Night 5 Adult double squeeze -> wake advances cleanly to Night 6 -> Last Train -> Night 7
      self:load_map("adult_nexus", nil, nil, true)
      self.hs.flags.squeezed_adult = true
      self.hs:inject_forced_item("work_badge")
      self.hs:inject_forced_item("phone")
      assert(self.hs:is_overloaded(), "Verify: Act 3 4/3 overload expected")
      assert(self.hs:set_down_item("half_earphone"), "Verify: Act 3 drop failed")
      self:pinch_to_wake()
      assert(self.hs.night == 6, "Verify: Night 5 -> Night 6 progression failed")
      self.transition = nil
      self:load_map("subway_loop", nil, nil, true)
      self.hs.flags.subway_lights_dimmed = true
      self.hs:unlock_forced_item("work_badge")
      assert(self.hs:set_down_item("work_badge"), "Verify: badge drop failed")
      assert(self.hs:pick_up_hand_item("stray_cat"), "Verify: stray_cat pickup failed")
      self:load_map("ruin_half_earphone", nil, nil, true)
      self:pinch_to_wake()
      assert(self.hs.night == 7, "Verify: Night 6 -> Night 7 progression failed")
      self.transition = nil
    elseif self.verify_step == 8 then
      -- Night 7 Omisoka -> apartment BGM check -> courtyard -> farewell room -> sit -> verify all 3 endings
      self:load_map("apartment", nil, nil, true)
      assert(self.aud.cur_bgm_id == "bgm_final_night", "Verify: Night 7 apartment should play Joya no Kane")
      self.hs.act = 4
      self:load_map("final_courtyard", nil, nil, true)
      self:load_map("farewell_room", nil, nil, true)
      self.hs:toggle_sit()
      assert(self.hs.is_sitting, "Verify: Sit-anywhere failed")
      for _, eid in ipairs({ "sleep", "routine", "mutsuki" }) do
        local seq = endings_data.build_sequence(eid, self.hs)
        assert(#seq >= 7, "Verify: Ending sequence too short for " .. eid)
      end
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
    flux.update(clamped_dt)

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
            self:continue_saved_game()
          end)
        elseif picked.id == "new_full" then
          self:fade_to(function()
            self:start_new_game(1)
          end)
        elseif picked.id == "new_night2" then
          self:fade_to(function()
            self:start_new_game(2)
          end)
        elseif picked.id == "quit" then
          love.event.quit(0)
        end
      end
    elseif self.screen == "play" then
      local ui_was_blocking = self.ui:is_blocking()
      self.ui:update(clamped_dt, self.inp, function(sfx_id, vol, pitch, reuse_base)
        self.aud:play_sfx(sfx_id, vol, pitch, reuse_base)
      end)
      if ui_was_blocking then
        self.inp:begin_frame()
      end
      self:update_world(clamped_dt)
    elseif self.screen == "ending_card" then
      self.aud:update(clamped_dt, nil)
      if self.inp:was_pressed("confirm") or self.inp:was_pressed("cancel") then
        self.aud:play_sfx("sfx_ui_confirm", 0.55)
        self.screen = "title"
        self.title_cursor = 1
      end
    end

    self.inp:begin_frame()
  end

  local function sort_draw_items(a, b)
    return a.y < b.y
  end

  local room_img_cache = {}
  local function get_room_image(path)
    if not path then
      return nil
    end
    if room_img_cache[path] ~= nil then
      return room_img_cache[path] or nil
    end
    if love.filesystem.getInfo(path) then
      local ok, img = pcall(love.graphics.newImage, path)
      if ok and img then
        room_img_cache[path] = img
        return img
      end
    end
    room_img_cache[path] = false
    return nil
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

    -- 1. Base room art (handcrafted room backdrop if present, otherwise tile map)
    local bg_img = get_room_image(m.bg_image)
    if bg_img then
      love.graphics.setColor(1, 1, 1, 1)
      love.graphics.draw(bg_img, 0, 0)
    else
      for ty = 1, m.h do
        for tx = 1, m.w do
          local tid = m.tiles[ty][tx]
          if m.id == "subway_loop" and self.hs.flags.subway_lights_dimmed and tid == 57 then
            tid = 58
          end
          local q = self.tile_quads[tid]
          if q then
            love.graphics.draw(self.tileset_img, q, (tx - 1) * TILE, (ty - 1) * TILE)
          end
        end
      end
    end

    -- 2. Cached independent ruin doors
    for i = 1, #self.ruin_doors do
      local rd = self.ruin_doors[i]
      love.graphics.draw(self.tileset_img, self.tile_quads[25], (rd.x - 1) * TILE, (rd.y - 1) * TILE)
    end

    -- 3. Props, pickups, Act 2 flipped blank papers & lens-revealed details
    local active_lens = self.hs:get_active_lens()
    for _, p in ipairs(m.props or {}) do
      local visible = true
      if p.reveal_tag and active_lens.reveal_tag ~= p.reveal_tag then
        visible = false
      end
      if bg_img and not p.item_id and not p.reveal_tag and not p.blank_tile and not p.always_draw then
        visible = false
      end
      if visible then
        local px = (p.x - 1) * TILE
        local py = (p.y - 1) * TILE
        if p.item_id then
          local def = items_data.CATALOG[p.item_id]
          local collected = self.hs:has_item(p.item_id) or self.hs:has_ruin(p.item_id)
            or (def and def.act_origin == 2 and self.hs.flags["found_" .. p.item_id])
          if not collected then
            local form = self.hs:get_item_form(p.item_id, def and def.act_origin or 1)
            local bob = math.floor(math.sin(self.clock * 2.8 + p.x) * 1.4)
            love.graphics.draw(self.items_img, self.item_quads[form.icon_row][form.icon_col], px, py + bob)
          end
        elseif p.npc_tile == "chair" then
          love.graphics.draw(self.npcs_img, self.npc_quads[1][3], px, py - 8)
        elseif p.npc_tile == "clock" then
          love.graphics.draw(self.npcs_img, self.npc_quads[1][4], px, py)
        else
          local tid = p.tile
          if p.blank_tile and self.hs.flags.exam_papers_flipped then
            tid = p.blank_tile
          end
          if tid and self.tile_quads[tid] then
            love.graphics.draw(self.tileset_img, self.tile_quads[tid], px, py)
          end
        end
      end
    end

    -- 4. Y-sorted entities without per-frame closure allocations
    local dlist = self.draw_list
    local n = 0
    local frame = (math.floor(self.clock * 2) % 2)
    for i = 1, #self.npcs do
      local npc = self.npcs[i]
      local r, c = 0, 2
      if npc.kind == "mother" then
        r, c = 0, frame
      elseif npc.kind == "pedestrian" then
        r, c = 0, 2 + (npc.paused and 0 or frame)
      elseif npc.kind == "clerk" then
        r, c = 0, 4
      elseif npc.kind == "cat" then
        r, c = 1, frame
      elseif npc.kind == "friend" then
        r, c = 1, 2
      end
      n = n + 1
      dlist[n] = {
        y = npc.y,
        img = self.npcs_img,
        quad = self.npc_quads[r][c],
        x = math.floor(npc.x - 8),
        dy = math.floor(npc.y - 20),
      }
    end

    if self.hs:has_item("stray_cat") and m.realm ~= "reality" and m.realm ~= "morning" then
      n = n + 1
      dlist[n] = {
        y = self.cat_y,
        img = self.npcs_img,
        quad = self.npc_quads[1][frame],
        x = math.floor(self.cat_x - 8),
        dy = math.floor(self.cat_y - 20),
      }
    end

    local hide_mutsuki = (m.realm == "morning" and self.active_ending_id == "sleep")
    if not hide_mutsuki then
      local sprite_img
      if m.realm == "dream_childhood" then
        sprite_img = self.mutsuki_imgs.child
      elseif m.realm == "dream_adolescence" then
        sprite_img = self.mutsuki_imgs.teen
      else
        sprite_img = self.mutsuki_imgs.adult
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
      local cw = self.mutsuki_cw or 16
      local ch = self.mutsuki_ch or 24
      local half_w = math.floor(cw / 2)
      local foot_off = ch - 4
      local pillow_x = m.pillow_pos and m.pillow_pos.x or (1 * TILE + 8 - half_w)
      local pillow_y = m.pillow_pos and m.pillow_pos.y or (2 * TILE + 6 - ch)
      local draw_x = self.hs.is_burying_face and pillow_x or math.floor(self.px - half_w)
      local draw_y = self.hs.is_burying_face and pillow_y or math.floor(self.py - foot_off)

      local quad_to_draw = self.mutsuki_quads[row][col]
      if not self.hs.is_burying_face and not self.hs.is_sitting then
        local anim = self.mutsuki_anims and self.mutsuki_anims[self.dir]
        if anim and anim.frames then
          quad_to_draw = anim.frames[anim.position] or quad_to_draw
        end
      end

      -- Draw grounded drop shadow generated by pixelwright beneath Mutsuki (except pillow pose)
      if self.shadow_img and not self.hs.is_burying_face then
        local sw, sh = self.shadow_img:getDimensions()
        n = n + 1
        dlist[n] = {
          y = self.py - 0.5,
          img = self.shadow_img,
          quad = nil,
          x = math.floor(self.px - sw / 2),
          dy = math.floor(self.py - sh / 2 + 2),
        }
      end

      n = n + 1
      dlist[n] = {
        y = self.py,
        img = sprite_img,
        quad = quad_to_draw,
        x = draw_x,
        dy = draw_y,
      }
    end

    for k = n + 1, #dlist do
      dlist[k] = nil
    end
    table.sort(dlist, sort_draw_items)
    for i = 1, n do
      local item = dlist[i]
      if item.quad then
        love.graphics.draw(item.img, item.quad, item.x, item.dy)
      else
        love.graphics.draw(item.img, item.x, item.dy)
      end
    end

    -- 5. Optional foreground lighting overlay or subtle ambient light pools (with gentle lamp breathing)
    local fg_img = get_room_image(m.fg_image)
    local breath = 0.85 + 0.15 * math.sin(self.clock * 1.4)
    if fg_img then
      love.graphics.setColor(1, 1, 1, 0.92 + 0.08 * breath)
      love.graphics.draw(fg_img, 0, 0)
    elseif m.id == "apartment" or m.id == "adolescent_bedroom" then
      love.graphics.setColor(0.95, 0.84, 0.56, 0.09 * breath)
      love.graphics.rectangle("fill", 7 * TILE - 4, 1 * TILE + 4, 24, 24)
    elseif m.id == "apartment_morning" then
      love.graphics.setColor(0.98, 0.94, 0.80, 0.14 * breath)
      love.graphics.rectangle("fill", 2 * TILE, 1 * TILE, 64, 56)
    elseif m.id == "farewell_room" then
      love.graphics.setColor(0.92, 0.94, 0.98, 0.11 * breath)
      love.graphics.rectangle("fill", 5 * TILE - 4, 1 * TILE, 24, 34)
    end
    love.graphics.setColor(1, 1, 1, 1)

    love.graphics.pop()

    -- 6. Weather particles
    if m.weather == "rain" then
      local softness = active_lens.rain_softness or 0.0
      love.graphics.setColor(0.65 + softness * 0.18, 0.76 + softness * 0.08, 0.88 - softness * 0.08, 0.42)
      for _, pt in ipairs(self.particles) do
        love.graphics.line(pt.x, pt.y, pt.x - 1, pt.y + pt.len)
      end
    elseif m.weather == "red_rain" then
      love.graphics.setColor(0.76, 0.34, 0.38, 0.44)
      for _, pt in ipairs(self.particles) do
        love.graphics.line(pt.x, pt.y, pt.x - 1, pt.y + pt.len)
      end
    elseif m.weather == "snow" then
      love.graphics.setColor(0.84, 0.87, 0.92, 0.62)
      for _, pt in ipairs(self.particles) do
        love.graphics.rectangle("fill", math.floor(pt.x), math.floor(pt.y), 2, 2)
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
      local nr = reality_data.get(self.hs.night)
      self.ui:draw_hud(self.hs, self.map and self.map.realm, nr.date_label, self:get_facing_hint())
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
    elseif self.screen == "ending_card" then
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
      self.ui:draw_ending_card(endings_data.META[self.active_ending_id], held_names, ruin_names)
    end
    self.disp:present()
  end

  function g:keypressed(key, scancode, isrepeat)
    self.inp:keypressed(key, scancode, isrepeat)
  end

  function g:gamepadpressed(button)
    self.inp:gamepadpressed(button)
  end

  function g:resize(w, h)
    self.disp:resize()
    if self.log then
      self.log:info("resize", { size = tostring(w or "?") .. "x" .. tostring(h or "?") })
    end
  end

  function g:focus(has_focus)
    self.focus_paused = not has_focus
    self.aud:set_focus_paused(not has_focus)
    if has_focus then
      if love.keyboard and love.keyboard.setTextInput then
        pcall(love.keyboard.setTextInput, false)
      end
    else
      self.inp:begin_frame()
      self:save_suspend_now()
    end
    if self.log then
      self.log:info("focus", { has_focus = has_focus == true, ui = self.ui:get_blocking_kind() })
    end
  end

  function g:quit()
    self:save_suspend_now()
    if self.log then
      self.log:info("quit", { map = self.map and self.map.id or "none", screen = self.screen })
    end
    return false
  end

  return g
end

return game
