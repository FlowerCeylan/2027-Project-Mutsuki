-- Classic early RPG Maker double-bordered pixel UI on the 640x480 logical UI canvas.
-- Uses bundled Fusion Pixel 12px (OFL-1.1) with mono hinting + P0 CJK Kinsoku wrapping.
local cjk_wrap = require("src.core.cjk_wrap")
local utf8_util = require("src.core.utf8_util")
local endings_data = require("src.content.mutsuki.endings")
local flux = require("lib.flux")

local retro_ui = {}

local FONT_PATH = "assets/fonts/fusion-pixel/fusion-pixel-12px-proportional-zh_hans.otf"

local function draw_frame(x, y, w, h, border_col, alpha)
  local a = alpha or 1.0
  local bc = border_col or { 0.80, 0.82, 0.87, 1.0 }
  love.graphics.setColor(0.055, 0.063, 0.098, 0.94 * a)
  love.graphics.rectangle("fill", x, y, w, h)
  love.graphics.setColor(0.28, 0.31, 0.40, 1.0 * a)
  love.graphics.rectangle("line", x + 1, y + 1, w - 2, h - 2)
  love.graphics.setColor(bc[1], bc[2], bc[3], (bc[4] or 1.0) * a)
  love.graphics.rectangle("line", x + 4, y + 4, w - 8, h - 8)
  love.graphics.setColor(1, 1, 1, 1)
end

local function load_optional_portrait(path)
  if love.filesystem and love.filesystem.getInfo and love.filesystem.getInfo(path) then
    local ok, img = pcall(love.graphics.newImage, path)
    if ok and img then
      if img.setFilter then
        img:setFilter("nearest", "nearest")
      end
      return img
    end
  end
  return nil
end

function retro_ui.new(items_image, log)
  local font_main = love.graphics.newFont(FONT_PATH, 24, "mono")
  local font_small = love.graphics.newFont(FONT_PATH, 12, "mono")
  font_main:setFilter("nearest", "nearest")
  font_small:setFilter("nearest", "nearest")

  local item_quads = {}
  if items_image then
    local iw, ih = items_image:getDimensions()
    for row = 0, 2 do
      item_quads[row] = {}
      for col = 0, 5 do
        item_quads[row][col] = love.graphics.newQuad(col * 16, row * 16, 16, 16, iw, ih)
      end
    end
  end

  local portraits = {
    child = load_optional_portrait("assets/portraits/mutsuki_child.png"),
    teen = load_optional_portrait("assets/portraits/mutsuki_teen.png"),
    adult = load_optional_portrait("assets/portraits/mutsuki_adult.png"),
  }

  local ui = {
    font_main = font_main,
    font_small = font_small,
    items_image = items_image,
    item_quads = item_quads,
    portraits = portraits,
    active_portrait_key = "adult",
    dlg_anim = { alpha = 1, offset_y = 0 },
    choice_anim = { alpha = 1, offset_y = 0 },
    log = log,
    dialogue = nil,
    choice = nil,
    modal = nil,
    banner_text = nil,
    banner_timer = 0,
    toast_text = nil,
    toast_timer = 0,
  }

  function ui:set_active_portrait(key)
    if key == "child" or key == "teen" or key == "adult" then
      self.active_portrait_key = key
    end
  end

  local function log_ui(tag, fields)
    if ui.log then
      ui.log:info(tag, fields)
    end
  end

  local function measure_main(s)
    return ui.font_main:getWidth(s)
  end

  local function measure_small(s)
    return ui.font_small:getWidth(s)
  end

  function ui:is_blocking()
    return self.dialogue ~= nil or self.choice ~= nil or self.modal ~= nil
  end

  function ui:get_blocking_kind()
    if self.dialogue then
      return "dialogue"
    elseif self.choice then
      return "choice"
    elseif self.modal then
      return "modal:" .. tostring(self.modal.kind)
    end
    return "none"
  end

  function ui:show_banner(text)
    self.banner_text = text
    self.banner_timer = 2.6
  end

  function ui:show_toast(text)
    self.toast_text = text
    self.toast_timer = 1.9
  end

  function ui:open_dialogue(lines, on_done)
    if type(lines) == "string" then
      lines = { lines }
    end
    local has_portrait = (self.portraits and self.portraits[self.active_portrait_key] ~= nil)
    local wrap_w = has_portrait and 444 or 540
    local pages = {}
    if type(lines) == "table" then
      for i = 1, #lines do
        local raw = lines[i]
        if type(raw) == "string" and #raw > 0 then
          local wrapped = cjk_wrap.wrap(raw, wrap_w, measure_main)
          for start_i = 1, #wrapped, 3 do
            local chunk = {}
            for k = start_i, math.min(#wrapped, start_i + 2) do
              chunk[#chunk + 1] = wrapped[k]
            end
            local total = utf8_util.len(table.concat(chunk))
            if total > 0 then
              pages[#pages + 1] = {
                lines = chunk,
                total_chars = total,
              }
            end
          end
        end
      end
    end
    if #pages == 0 then
      log_ui("ui_dialogue_empty_skipped", {})
      if on_done then
        on_done()
      end
      return
    end
    self.choice = nil
    self.modal = nil
    self.dialogue = {
      pages = pages,
      page_idx = 1,
      shown_chars = 0,
      char_acc = 0,
      on_done = on_done,
      portrait_key = self.active_portrait_key,
    }
    self.dlg_anim.alpha = 0.0
    self.dlg_anim.offset_y = 10
    flux.to(self.dlg_anim, 0.18, { alpha = 1.0, offset_y = 0 }):ease("quadout")
    log_ui("ui_open", { kind = "dialogue", pages = #pages, portrait = self.active_portrait_key })
  end

  function ui:open_choice(prompt, options, on_select, allow_cancel)
    if type(options) ~= "table" or #options == 0 then
      log_ui("ui_choice_empty_skipped", { prompt = prompt })
      return
    end
    self.dialogue = nil
    self.modal = nil
    self.choice = {
      prompt = prompt,
      options = options,
      idx = 1,
      on_select = on_select,
      allow_cancel = allow_cancel ~= false,
    }
    self.choice_anim.alpha = 0.0
    self.choice_anim.offset_y = 8
    flux.to(self.choice_anim, 0.16, { alpha = 1.0, offset_y = 0 }):ease("quadout")
    log_ui("ui_open", { kind = "choice", options = #options, prompt = prompt })
  end

  --- Generalized Door selection modal (Door 1: pick 3, Door 2: pick 2 alongside report_card).
  function ui:open_door_modal(title, subtitle, required_count, candidate_ids, hand_st, on_confirm)
    self.dialogue = nil
    self.choice = nil
    self.modal = {
      kind = "door_select",
      title = title,
      subtitle = subtitle,
      required = required_count,
      candidate_ids = candidate_ids,
      hand_st = hand_st,
      selected = {},
      cursor = 1,
      on_confirm = on_confirm,
    }
    log_ui("ui_open", { kind = "modal:door_select", candidates = #(candidate_ids or {}), required = required_count })
  end

  --- Generalized Hand Squeeze / Manage modal (4/3 overload OR voluntarily laying down unlocked burdens).
  function ui:open_hand_modal(hand_st, title, subtitle, on_drop)
    self.dialogue = nil
    self.choice = nil
    self.modal = {
      kind = "hand_manage",
      title = title or "整理双手",
      subtitle = subtitle or "两只手最多拿住三样。选一件眼下松得开手的东西放下。",
      hand_st = hand_st,
      cursor = 1,
      on_drop = on_drop,
    }
    log_ui("ui_open", { kind = "modal:hand_manage", title = title })
  end

  function ui:open_pause_modal(entries, on_close)
    self.dialogue = nil
    self.choice = nil
    self.modal = {
      kind = "pause",
      entries = entries,
      cursor = 1,
      on_close = on_close,
    }
    log_ui("ui_open", { kind = "modal:pause", entries = #(entries or {}) })
  end

  function ui:close_modal()
    if self.modal then
      log_ui("ui_close", { kind = "modal:" .. tostring(self.modal.kind), reason = "api" })
    end
    self.modal = nil
  end

  function ui:update(dt, inp, sfx_fn)
    if self.banner_timer > 0 then
      self.banner_timer = math.max(0, self.banner_timer - dt)
    end
    if self.toast_timer > 0 then
      self.toast_timer = math.max(0, self.toast_timer - dt)
    end

    if self.dialogue then
      local dlg = self.dialogue
      local page = dlg.pages[dlg.page_idx]
      if not page then
        self.dialogue = nil
        return
      end
      if dlg.shown_chars < page.total_chars then
        dlg.char_acc = dlg.char_acc + dt * 34
        local step = math.floor(dlg.char_acc)
        if step > 0 then
          local prev_chars = dlg.shown_chars
          dlg.char_acc = dlg.char_acc - step
          dlg.shown_chars = math.min(page.total_chars, dlg.shown_chars + step)
          if sfx_fn and math.floor(dlg.shown_chars / 3) > math.floor(prev_chars / 3) then
            sfx_fn("sfx_ui_move", 0.14, 0.84 + (dlg.shown_chars % 4) * 0.03, true)
          end
        end
      end
      if inp:was_pressed("confirm") or inp:was_pressed("cancel") then
        local reason = inp:was_pressed("confirm") and "confirm" or "cancel"
        if dlg.shown_chars < page.total_chars then
          dlg.shown_chars = page.total_chars
        else
          if sfx_fn then
            sfx_fn("sfx_ui_move", 0.45)
          end
          if dlg.page_idx < #dlg.pages then
            dlg.page_idx = dlg.page_idx + 1
            dlg.shown_chars = 0
            dlg.char_acc = 0
          else
            local cb = dlg.on_done
            self.dialogue = nil
            log_ui("ui_close", { kind = "dialogue", reason = reason })
            if cb then
              cb()
            end
          end
        end
      end
      return
    end

    if self.choice then
      local ch = self.choice
      if inp:was_pressed("up") then
        ch.idx = ((ch.idx - 2) % #ch.options) + 1
        if sfx_fn then
          sfx_fn("sfx_ui_move", 0.5)
        end
      elseif inp:was_pressed("down") then
        ch.idx = (ch.idx % #ch.options) + 1
        if sfx_fn then
          sfx_fn("sfx_ui_move", 0.5)
        end
      elseif inp:was_pressed("confirm") then
        local picked = ch.options[ch.idx]
        local cb = ch.on_select
        self.choice = nil
        log_ui("ui_close", { kind = "choice", reason = "confirm", picked = picked and picked.id })
        if sfx_fn then
          sfx_fn("sfx_ui_confirm", 0.6)
        end
        if cb then
          cb(picked)
        end
      elseif inp:was_pressed("cancel") and ch.allow_cancel then
        self.choice = nil
        log_ui("ui_close", { kind = "choice", reason = "cancel" })
        if sfx_fn then
          sfx_fn("sfx_ui_move", 0.4)
        end
      end
      return
    end

    if self.modal then
      local m = self.modal
      if m.kind == "door_select" then
        local count = #m.candidate_ids
        local selected_count = 0
        for _, v in pairs(m.selected) do
          if v then
            selected_count = selected_count + 1
          end
        end
        local rows = count + 1
        if inp:was_pressed("up") then
          m.cursor = ((m.cursor - 2) % rows) + 1
          if sfx_fn then
            sfx_fn("sfx_ui_move", 0.5)
          end
        elseif inp:was_pressed("down") then
          m.cursor = (m.cursor % rows) + 1
          if sfx_fn then
            sfx_fn("sfx_ui_move", 0.5)
          end
        elseif inp:was_pressed("cancel") then
          self.modal = nil
          log_ui("ui_close", { kind = "modal:door_select", reason = "cancel" })
          if sfx_fn then
            sfx_fn("sfx_ui_move", 0.45)
          end
        elseif inp:was_pressed("confirm") then
          if m.cursor <= count then
            local id = m.candidate_ids[m.cursor]
            if m.selected[id] then
              m.selected[id] = nil
              if sfx_fn then
                sfx_fn("sfx_ui_move", 0.5)
              end
            elseif selected_count < m.required then
              m.selected[id] = true
              if sfx_fn then
                sfx_fn("sfx_ui_confirm", 0.55)
              end
            end
          elseif selected_count == m.required then
            local chosen = {}
            for _, id in ipairs(m.candidate_ids) do
              if m.selected[id] then
                chosen[#chosen + 1] = id
              end
            end
            local cb = m.on_confirm
            self.modal = nil
            log_ui("ui_close", { kind = "modal:door_select", reason = "confirm", count = #chosen })
            if sfx_fn then
              sfx_fn("sfx_door_open", 0.75)
            end
            if cb then
              cb(chosen)
            end
          end
        end
      elseif m.kind == "hand_manage" then
        local list = m.hand_st:get_held_ids()
        if #list == 0 then
          self.modal = nil
          return
        end
        if m.cursor > #list then
          m.cursor = #list
        end
        if inp:was_pressed("up") then
          m.cursor = ((m.cursor - 2) % #list) + 1
          if sfx_fn then
            sfx_fn("sfx_ui_move", 0.5)
          end
        elseif inp:was_pressed("down") then
          m.cursor = (m.cursor % #list) + 1
          if sfx_fn then
            sfx_fn("sfx_ui_move", 0.5)
          end
        elseif inp:was_pressed("cancel") then
          self.modal = nil
          log_ui("ui_close", { kind = "modal:hand_manage", reason = "cancel" })
          if sfx_fn then
            sfx_fn("sfx_ui_move", 0.4)
          end
        elseif inp:was_pressed("confirm") then
          local id = list[m.cursor]
          if m.hand_st.forced_locked[id] then
            local form = m.hand_st:get_item_form(id)
            if sfx_fn then
              sfx_fn("sfx_door_locked", 0.65)
            end
            self:show_toast("「" .. (form and form.name or id) .. "」眼下还松不开手。")
          else
            local cb = m.on_drop
            self.modal = nil
            log_ui("ui_close", { kind = "modal:hand_manage", reason = "confirm", drop_id = id })
            if sfx_fn then
              sfx_fn("sfx_sit", 0.75)
            end
            if cb then
              cb(id)
            end
          end
        end
      elseif m.kind == "pause" then
        local entries = m.entries
        if inp:was_pressed("up") then
          m.cursor = ((m.cursor - 2) % #entries) + 1
          if sfx_fn then
            sfx_fn("sfx_ui_move", 0.5)
          end
        elseif inp:was_pressed("down") then
          m.cursor = (m.cursor % #entries) + 1
          if sfx_fn then
            sfx_fn("sfx_ui_move", 0.5)
          end
        elseif inp:was_pressed("left") and entries[m.cursor].on_left then
          entries[m.cursor].on_left()
        elseif inp:was_pressed("right") and entries[m.cursor].on_right then
          entries[m.cursor].on_right()
        elseif inp:was_pressed("confirm") and entries[m.cursor].on_confirm then
          if sfx_fn then
            sfx_fn("sfx_ui_confirm", 0.55)
          end
          entries[m.cursor].on_confirm()
        elseif inp:was_pressed("cancel") then
          local cb = m.on_close
          self.modal = nil
          log_ui("ui_close", { kind = "modal:pause", reason = "cancel" })
          if sfx_fn then
            sfx_fn("sfx_ui_move", 0.45)
          end
          if cb then
            cb()
          end
        end
      end
    end
  end

  function ui:draw_icon(icon_col, icon_row, x, y, scale)
    if not self.items_image or not self.item_quads[icon_row] then
      return
    end
    local q = self.item_quads[icon_row][icon_col]
    if q then
      love.graphics.setColor(1, 1, 1, 1)
      love.graphics.draw(self.items_image, q, x, y, 0, scale or 2, scale or 2)
    end
  end

  function ui:draw_hud(hand_st, realm, date_label, facing_hint)
    if realm == "morning" then
      return
    end
    local function draw_facing_cue()
      if facing_hint and not self:is_blocking() and self.toast_timer <= 0 then
        love.graphics.setFont(self.font_small)
        local txt = "Z · " .. facing_hint
        local tw = self.font_small:getWidth(txt)
        love.graphics.setColor(0.055, 0.063, 0.098, 0.82)
        love.graphics.rectangle("fill", 622 - tw - 14, 450, tw + 14, 20)
        love.graphics.setColor(0.92, 0.88, 0.76, 0.92)
        love.graphics.print(txt, 622 - tw - 7, 454)
      end
    end

    if realm == "reality" then
      love.graphics.setFont(self.font_small)
      local dtxt = date_label or "12月25日 · 夜"
      local dtw = self.font_small:getWidth(dtxt)
      love.graphics.setColor(0.055, 0.063, 0.098, 0.78)
      love.graphics.rectangle("fill", 12, 12, dtw + 14, 22)
      love.graphics.setColor(0.84, 0.85, 0.89, 0.92)
      love.graphics.print(dtxt, 19, 17)

      local cue = hand_st.is_burying_face and "把脸埋在枕头里  （按任意键起身）"
        or (hand_st.is_sitting and "坐着歇一会儿  （按 C 或方向键起身）"
        or "Z 调查   Shift 轻跑   C 坐下   Esc 菜单")
      love.graphics.setColor(0.72, 0.75, 0.82, 0.78)
      love.graphics.print(cue, 18, 456)
      draw_facing_cue()
      love.graphics.setColor(1, 1, 1, 1)
      return
    end

    local held = hand_st:get_held_ids()
    local active_id = hand_st:get_active_item_id()
    local overloaded = hand_st:is_overloaded()
    local slot_count = math.max(3, #held)

    local sx, sy = 16, 14
    for i = 1, slot_count do
      local bx = sx + (i - 1) * 42
      local id = held[i]
      local is_active = (id ~= nil and id == active_id)
      love.graphics.setColor(0.06, 0.07, 0.11, 0.84)
      love.graphics.rectangle("fill", bx, sy, 36, 36)
      if overloaded and i > 3 then
        love.graphics.setColor(0.86, 0.40, 0.44, 0.96)
      elseif is_active then
        love.graphics.setColor(0.92, 0.86, 0.72, 1.0)
      else
        love.graphics.setColor(0.36, 0.40, 0.50, 0.85)
      end
      love.graphics.rectangle("line", bx, sy, 36, 36)
      if id then
        local form = hand_st:get_item_form(id)
        if form then
          self:draw_icon(form.icon_col, form.icon_row, bx + 2, sy + 2, 2)
        end
      end
    end

    love.graphics.setFont(self.font_small)
    local status_text
    local status_col
    local effect_text = nil
    if overloaded then
      status_text = string.format("手里拿不下了 (%d/3) · 按 Esc 松手放下一件", #held)
      status_col = { 0.94, 0.56, 0.58, 0.96 }
    elseif active_id then
      local form = hand_st:get_item_form(active_id)
      local fname = form and form.name or ""
      if hand_st.act >= 2 then
        status_text = string.format("手心：%s (%d/3)", fname, #held)
      else
        status_text = "手心：" .. fname
      end
      status_col = { 0.90, 0.87, 0.79, 0.94 }
      effect_text = form and form.effect or nil
    else
      if #held > 0 then
        status_text = "手心：空着  （按 Q/E 换手拿起随身物件）"
      else
        status_text = "手心：空着"
      end
      status_col = { 0.68, 0.72, 0.80, 0.85 }
    end
    local stw = self.font_small:getWidth(status_text)
    love.graphics.setColor(0.055, 0.063, 0.098, 0.80)
    love.graphics.rectangle("fill", sx - 4, sy + 39, stw + 8, 18)
    love.graphics.setColor(status_col[1], status_col[2], status_col[3], status_col[4])
    love.graphics.print(status_text, sx, sy + 42)

    if effect_text and #effect_text > 0 then
      local etw = self.font_small:getWidth(effect_text)
      love.graphics.setColor(0.055, 0.063, 0.098, 0.76)
      love.graphics.rectangle("fill", sx - 4, sy + 58, etw + 8, 18)
      love.graphics.setColor(0.86, 0.79, 0.62, 0.92)
      love.graphics.print(effect_text, sx, sy + 61)
    end

    love.graphics.setColor(0.68, 0.71, 0.78, 0.72)
    local hint = hand_st.is_sitting
      and "席地坐着  （按 C 或方向键起身）"
      or "Z 调查   Shift 轻跑   Q/E 换手   C 坐下   Esc 菜单"
    love.graphics.print(hint, 18, 456)
    draw_facing_cue()
    love.graphics.setColor(1, 1, 1, 1)
  end

  function ui:draw_overlays()
    if self.banner_timer > 0 and self.banner_text then
      local alpha = math.min(1.0, self.banner_timer * 1.4)
      love.graphics.setFont(self.font_small)
      local tw = self.font_small:getWidth(self.banner_text)
      love.graphics.setColor(0.055, 0.063, 0.098, 0.80 * alpha)
      love.graphics.rectangle("fill", 622 - tw - 16, 14, tw + 16, 22)
      love.graphics.setColor(0.86, 0.85, 0.80, alpha)
      love.graphics.print(self.banner_text, 622 - tw - 8, 19)
    end

    if self.toast_timer > 0 and self.toast_text then
      local alpha = math.min(1.0, self.toast_timer * 1.5)
      love.graphics.setFont(self.font_small)
      local tw = self.font_small:getWidth(self.toast_text)
      love.graphics.setColor(0.055, 0.063, 0.098, 0.88 * alpha)
      love.graphics.rectangle("fill", 622 - tw - 16, 448, tw + 16, 22)
      love.graphics.setColor(0.92, 0.88, 0.76, alpha)
      love.graphics.print(self.toast_text, 622 - tw - 8, 453)
    end

    if self.dialogue then
      local dlg = self.dialogue
      local page = dlg.pages[dlg.page_idx]
      local da = self.dlg_anim.alpha or 1.0
      local dy = math.floor(self.dlg_anim.offset_y or 0)
      local box_y = 336 + dy
      draw_frame(24, box_y, 592, 124, nil, da)

      local pkey = dlg.portrait_key or self.active_portrait_key
      local pimg = self.portraits and self.portraits[pkey]
      local text_x = 44
      if pimg then
        love.graphics.setColor(0.28, 0.31, 0.40, 0.9 * da)
        love.graphics.rectangle("line", 38, box_y + 13, 98, 98)
        love.graphics.setColor(1, 1, 1, da)
        love.graphics.draw(pimg, 39, box_y + 14)
        text_x = 150
      end

      love.graphics.setFont(self.font_main)
      love.graphics.setColor(0.93, 0.91, 0.87, da)
      local rem = dlg.shown_chars
      for i = 1, #page.lines do
        local line = page.lines[i]
        local llen = utf8_util.len(line)
        if rem <= 0 then
          break
        end
        local slice = (rem >= llen) and line or utf8_util.sub(line, 1, rem)
        love.graphics.print(slice, text_x, box_y + 18 + (i - 1) * 32)
        rem = rem - llen
      end
      if dlg.shown_chars >= page.total_chars then
        love.graphics.setFont(self.font_small)
        love.graphics.setColor(0.84, 0.80, 0.68, 0.85 * da)
        love.graphics.print("▼", 594, box_y + 102)
      end
    end

    if self.choice then
      local ch = self.choice
      local ca = self.choice_anim.alpha or 1.0
      local cy_off = math.floor(self.choice_anim.offset_y or 0)
      local prompt_lines = cjk_wrap.wrap(ch.prompt or "", 392, measure_small)
      local max_opt_w = 0
      for _, opt in ipairs(ch.options) do
        local ow = measure_main("▸ " .. (opt.label or ""))
        if ow > max_opt_w then
          max_opt_w = ow
        end
      end
      local box_w = math.min(580, math.max(416, max_opt_w + 56))
      local box_x = math.floor((640 - box_w) / 2)
      local box_h = 34 + #prompt_lines * 18 + #ch.options * 34
      local box_y = math.floor((480 - box_h) / 2) + cy_off
      draw_frame(box_x, box_y, box_w, box_h, nil, ca)
      love.graphics.setFont(self.font_small)
      love.graphics.setColor(0.75, 0.77, 0.83, ca)
      for pi, pline in ipairs(prompt_lines) do
        love.graphics.print(pline, box_x + 22, box_y + 14 + (pi - 1) * 18)
      end
      love.graphics.setFont(self.font_main)
      local opts_start_y = box_y + 22 + #prompt_lines * 18
      for i, opt in ipairs(ch.options) do
        local oy = opts_start_y + (i - 1) * 34
        if i == ch.idx then
          love.graphics.setColor(0.96, 0.91, 0.76, ca)
          love.graphics.print("▸ " .. opt.label, box_x + 20, oy)
        else
          love.graphics.setColor(0.76, 0.78, 0.84, ca)
          love.graphics.print("  " .. opt.label, box_x + 20, oy)
        end
      end
    end

    if self.modal then
      local m = self.modal
      if m.kind == "door_select" then
        local rows_h = math.max(3, #m.candidate_ids) * 36
        local h = math.min(444, 178 + rows_h)
        local y = math.floor((480 - h) / 2)
        draw_frame(56, y, 528, h)
        local sel_n = 0
        for _, v in pairs(m.selected) do
          if v then
            sel_n = sel_n + 1
          end
        end
        love.graphics.setFont(self.font_main)
        love.graphics.setColor(0.95, 0.92, 0.85, 1.0)
        love.graphics.print(m.title, 80, y + 16)
        love.graphics.setFont(self.font_small)
        love.graphics.setColor(0.74, 0.77, 0.84, 1.0)
        love.graphics.print(
          string.format("已选 %d / %d   %s", sel_n, m.required, m.subtitle or ""),
          80, y + 48
        )

        for i, id in ipairs(m.candidate_ids) do
          local form = m.hand_st:get_item_form(id)
          local ry = y + 74 + (i - 1) * 36
          local is_cur = (m.cursor == i)
          local is_sel = (m.selected[id] == true)
          if is_cur then
            love.graphics.setColor(0.18, 0.21, 0.30, 0.9)
            love.graphics.rectangle("fill", 76, ry - 3, 488, 33)
          end
          self:draw_icon(form.icon_col, form.icon_row, 84, ry - 2, 2)
          love.graphics.setFont(self.font_main)
          love.graphics.setColor(is_sel and 0.96 or 0.78, is_sel and 0.90 or 0.80, is_sel and 0.72 or 0.86, 1.0)
          local mark = is_sel and "[带走] " or "[留下] "
          love.graphics.print(mark .. form.name, 124, ry + 1)
        end

        local cy = y + 74 + #m.candidate_ids * 36 + 6
        local can_go = (sel_n == m.required)
        if m.cursor == #m.candidate_ids + 1 then
          love.graphics.setColor(0.20, 0.23, 0.33, 0.95)
          love.graphics.rectangle("fill", 76, cy - 3, 488, 33)
        end
        love.graphics.setFont(self.font_main)
        if can_go then
          love.graphics.setColor(0.96, 0.91, 0.74, 1.0)
          love.graphics.print("▸ 推开门（门后无法折返）", 84, cy + 1)
        else
          love.graphics.setColor(0.48, 0.51, 0.58, 1.0)
          love.graphics.print(string.format("  请先选满 %d 样随身旧物", m.required), 84, cy + 1)
        end

        local div_y = cy + 38
        love.graphics.setColor(0.28, 0.31, 0.40, 0.85)
        love.graphics.line(76, div_y, 564, div_y)
        love.graphics.setFont(self.font_small)
        if m.cursor >= 1 and m.cursor <= #m.candidate_ids then
          local cur_form = m.hand_st:get_item_form(m.candidate_ids[m.cursor])
          if cur_form then
            local desc_line = cjk_wrap.wrap(cur_form.desc or "", 480, measure_small)[1] or ""
            local eff_line = cjk_wrap.wrap(cur_form.effect or "", 480, measure_small)[1] or ""
            love.graphics.setColor(0.76, 0.79, 0.86, 1.0)
            love.graphics.print(desc_line, 80, div_y + 8)
            love.graphics.setColor(0.86, 0.79, 0.62, 0.95)
            love.graphics.print(eff_line, 80, div_y + 26)
          end
        else
          love.graphics.setColor(0.70, 0.73, 0.80, 0.92)
          love.graphics.print("没带走的旧物会留在门后，醒来后再入梦时会化作走廊墙边的旧门。", 80, div_y + 16)
        end
      elseif m.kind == "hand_manage" then
        local list = m.hand_st:get_held_ids()
        local is_over = m.hand_st:is_overloaded()
        local h = math.min(440, 92 + #list * 68)
        local y = math.floor((480 - h) / 2)
        draw_frame(56, y, 528, h, is_over and { 0.86, 0.48, 0.50, 1.0 } or nil)
        love.graphics.setFont(self.font_main)
        love.graphics.setColor(0.95, 0.90, 0.86, 1.0)
        love.graphics.print(m.title, 80, y + 16)
        love.graphics.setFont(self.font_small)
        love.graphics.setColor(0.78, 0.79, 0.84, 1.0)
        love.graphics.print(m.subtitle, 80, y + 48)

        for i, id in ipairs(list) do
          local form = m.hand_st:get_item_form(id)
          local locked = m.hand_st.forced_locked[id] == true
          local ry = y + 76 + (i - 1) * 68
          if m.cursor == i then
            love.graphics.setColor(0.18, 0.20, 0.29, 0.92)
            love.graphics.rectangle("fill", 76, ry - 4, 488, 62)
          end
          self:draw_icon(form.icon_col, form.icon_row, 84, ry + 10, 2)
          love.graphics.setFont(self.font_main)
          if locked then
            love.graphics.setColor(0.62, 0.64, 0.70, 1.0)
            love.graphics.print(form.name .. "  （眼下松不开手）", 124, ry + 1)
          else
            love.graphics.setColor(0.94, 0.90, 0.80, 1.0)
            love.graphics.print(form.name .. "  （松手放下）", 124, ry + 1)
          end
          love.graphics.setFont(self.font_small)
          local desc_line = cjk_wrap.wrap(form.desc or "", 436, measure_small)[1] or ""
          local eff_line = cjk_wrap.wrap(form.effect or "", 436, measure_small)[1] or ""
          love.graphics.setColor(0.74, 0.77, 0.84, 1.0)
          love.graphics.print(desc_line, 124, ry + 27)
          love.graphics.setColor(0.86, 0.79, 0.62, 0.95)
          love.graphics.print(eff_line, 124, ry + 43)
        end
      elseif m.kind == "pause" then
        local h = 76 + #m.entries * 34
        local y = math.floor((480 - h) / 2)
        draw_frame(132, y, 376, h)
        love.graphics.setFont(self.font_main)
        love.graphics.setColor(0.92, 0.90, 0.85, 1.0)
        love.graphics.print("暂歇", 156, y + 18)
        for i, ent in ipairs(m.entries) do
          local ey = y + 54 + (i - 1) * 34
          local label = type(ent.label) == "function" and ent.label() or ent.label
          if i == m.cursor then
            love.graphics.setColor(0.96, 0.91, 0.76, 1.0)
            love.graphics.print("▸ " .. label, 154, ey)
          else
            love.graphics.setColor(0.76, 0.78, 0.84, 1.0)
            love.graphics.print("  " .. label, 154, ey)
          end
        end
      end
    end

    love.graphics.setColor(1, 1, 1, 1)
  end

  function ui:draw_advisory()
    draw_frame(52, 68, 536, 344)
    love.graphics.setFont(self.font_main)
    love.graphics.setColor(0.94, 0.91, 0.84, 1.0)
    love.graphics.print("开始之前", 80, 96)

    local paragraphs = {
      "《睦月》讲述一段关于失去至亲、独自长大，以及在年末最后七天里如何面对生与死的往事。",
      "流程中不会出现具象的自伤画面或突然惊吓。走累了可以随时按 C 坐下歇一会儿；关闭窗口时，当前位置会自动保存。",
    }
    local y = 144
    for _, p in ipairs(paragraphs) do
      local lines = cjk_wrap.wrap(p, 480, measure_main)
      love.graphics.setColor(0.84, 0.85, 0.89, 1.0)
      for _, line in ipairs(lines) do
        love.graphics.print(line, 80, y)
        y = y + 32
      end
      y = y + 14
    end

    love.graphics.setFont(self.font_small)
    love.graphics.setColor(0.72, 0.75, 0.82, 0.9)
    love.graphics.print("按 Z / Enter 继续   ·   F4 或 Alt+Enter 切换全屏", 80, 372)
  end

  function ui:draw_title(cursor, options, ending_marks)
    love.graphics.setColor(0.055, 0.063, 0.098, 1.0)
    love.graphics.rectangle("fill", 0, 0, 640, 480)

    draw_frame(140, 46, 360, 214)
    love.graphics.setFont(self.font_small)
    love.graphics.setColor(0.66, 0.70, 0.78, 0.85)
    love.graphics.print("藤原睦月 · 梦日记", 268, 80)

    love.graphics.setFont(self.font_main)
    love.graphics.setColor(0.95, 0.92, 0.86, 1.0)
    local title = "睦  月"
    local tw = self.font_main:getWidth(title)
    love.graphics.print(title, math.floor(320 - tw / 2), 126)

    love.graphics.setFont(self.font_small)
    love.graphics.setColor(0.60, 0.64, 0.72, 0.85)
    local sub = "十二月二十五日 — 一月一日"
    local sw = self.font_small:getWidth(sub)
    love.graphics.print(sub, math.floor(320 - sw / 2), 178)

    -- Quiet equal marks for any completed endings (never labeled good/bad/true).
    if ending_marks then
      local marks = {}
      for _, eid in ipairs({ "sleep", "routine", "mutsuki" }) do
        if ending_marks[eid] and endings_data.META[eid] then
          marks[#marks + 1] = endings_data.META[eid].mark_label
        end
      end
      if #marks > 0 then
        love.graphics.setColor(0.88, 0.78, 0.56, 0.88)
        local line = table.concat(marks, "  ")
        local mw = self.font_small:getWidth(line)
        love.graphics.print(line, math.floor(320 - mw / 2), 216)
      end
    end

    love.graphics.setFont(self.font_main)
    for i, opt in ipairs(options) do
      local oy = 286 + (i - 1) * 36
      local text = (i == cursor and "▸ " or "  ") .. opt.label
      local ow = self.font_main:getWidth(text)
      if i == cursor then
        love.graphics.setColor(0.96, 0.91, 0.76, 1.0)
      else
        love.graphics.setColor(0.74, 0.77, 0.84, 1.0)
      end
      love.graphics.print(text, math.floor(320 - ow / 2), oy)
    end

    love.graphics.setFont(self.font_small)
    love.graphics.setColor(0.55, 0.58, 0.66, 0.85)
    love.graphics.print("方向键/WASD 移动 · Z/Enter 确认 · X/Esc 菜单 · C 坐下 · F4/Alt+Enter 全屏", 92, 452)
  end

  --- Equal ending card + verified localized psychological support info (shown after ALL 3 endings).
  function ui:draw_ending_card(ending_meta, held_names, ruin_names)
    draw_frame(44, 34, 552, 412)
    love.graphics.setFont(self.font_main)
    love.graphics.setColor(0.95, 0.92, 0.85, 1.0)
    local head = "终章 · " .. (ending_meta and ending_meta.title or "睦月")
    love.graphics.print(head, 72, 56)

    love.graphics.setFont(self.font_small)
    love.graphics.setColor(0.84, 0.85, 0.89, 1.0)
    local summary = "带在身边的：" .. (#held_names > 0 and table.concat(held_names, "、") or "（两手空空）")
      .. "\n留在门后的：" .. (#ruin_names > 0 and table.concat(ruin_names, "、") or "（无）")
    local sy = 98
    for _, line in ipairs(cjk_wrap.wrap(summary, 496, measure_small)) do
      love.graphics.print(line, 72, sy)
      sy = sy + 20
    end

    love.graphics.setColor(0.32, 0.36, 0.46, 0.9)
    love.graphics.line(72, 182, 568, 182)

    love.graphics.setColor(0.86, 0.83, 0.76, 1.0)
    love.graphics.print("如果你正在经历很难独自撑过去的时刻，有人愿意听你说：", 72, 198)

    local help_lines = {
      "· 中国大陆：全国心理援助热线 12356 / 希望24热线 400-161-9995",
      "· 日本：よりそいホットライン 0120-279-338 / いのちの電話 0570-783-556",
      "· 台湾地区：安心专线 1925  |  香港地区：情绪通 18111",
      "· 北美地区：拨打或短信 988（提供多语种口译支持）",
      "· 其他地区：findahelpline.com",
    }
    local hy = 228
    love.graphics.setColor(0.76, 0.79, 0.86, 0.95)
    for _, hl in ipairs(help_lines) do
      for _, wline in ipairs(cjk_wrap.wrap(hl, 496, measure_small)) do
        love.graphics.print(wline, 72, hy)
        hy = hy + 20
      end
    end

    love.graphics.setColor(0.88, 0.84, 0.72, 0.95)
    love.graphics.print("这本日记已经合上。按 Z / Enter 回到标题画面。", 72, 412)
  end

  return ui
end

return retro_ui
