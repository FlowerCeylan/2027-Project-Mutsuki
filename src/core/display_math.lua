-- P0 Display & viewport scaling math for layered 320x240 world + 640x480 crisp UI.
local display_math = {
  WORLD_W = 320,
  WORLD_H = 240,
  UI_W = 640,
  UI_H = 480,
}

--- Pick a gentle titled default window size that never overflows the desktop.
function display_math.choose_startup_window(desktop_w, desktop_h)
  local avail_w = math.max(320, (desktop_w or 1280) - 96)
  local avail_h = math.max(240, (desktop_h or 720) - 160)

  -- Prefer exact integer multiples of the 640x480 UI canvas (which are 2x/4x of 320x240 world).
  local max_scale = math.min(math.floor(avail_w / display_math.UI_W), math.floor(avail_h / display_math.UI_H))
  if max_scale >= 2 then
    return display_math.UI_W * 2, display_math.UI_H * 2
  elseif max_scale >= 1 then
    return display_math.UI_W, display_math.UI_H
  else
    -- Tiny displays: fall back to 1x world resolution.
    return display_math.WORLD_W, display_math.WORLD_H
  end
end

--- Compute centered viewport rectangle for `win_w x win_h`.
--- When `integer_only` is true, snaps scale to an integer multiple of 640x480 (or 320x240 if small).
--- When `integer_only` is false, fills preserving 4:3 aspect and flags `use_sharp_shader` when non-integer.
function display_math.compute_viewport(win_w, win_h, integer_only)
  local w = math.max(1, win_w or display_math.UI_W)
  local h = math.max(1, win_h or display_math.UI_H)

  local raw_scale = math.min(w / display_math.UI_W, h / display_math.UI_H)
  local scale
  if integer_only then
    if raw_scale >= 1 then
      scale = math.floor(raw_scale)
    else
      -- Allow 0.5 (320x240) cleanly on very small windows.
      scale = (raw_scale >= 0.5) and 0.5 or raw_scale
    end
  else
    scale = raw_scale
  end

  local draw_w = math.floor(display_math.UI_W * scale + 0.5)
  local draw_h = math.floor(display_math.UI_H * scale + 0.5)
  local x = math.floor((w - draw_w) / 2)
  local y = math.floor((h - draw_h) / 2)

  local nearest_int = math.floor(scale + 0.5)
  local is_integer = (scale >= 1 and math.abs(scale - nearest_int) < 1e-4)
      or (math.abs(scale - 0.5) < 1e-4)

  return {
    x = x,
    y = y,
    draw_w = draw_w,
    draw_h = draw_h,
    scale = scale,
    is_integer = is_integer,
    use_sharp_shader = not is_integer,
  }
end

function display_math.screen_to_ui(sx, sy, vp)
  local ux = (sx - vp.x) / vp.scale
  local uy = (sy - vp.y) / vp.scale
  return ux, uy
end

function display_math.screen_to_world(sx, sy, vp)
  local ux, uy = display_math.screen_to_ui(sx, sy, vp)
  return ux * 0.5, uy * 0.5
end

return display_math
