-- Layered display pipeline: 320x240 retro pixel world + 640x480 crisp CJK UI.
-- Supports desktop fullscreen (Alt+Enter / F4), sharp-bilinear scaling on non-integer displays,
-- and smooth perception-lens post-processing shader with safe fallback on older GPUs.
local display_math = require("src.core.display_math")
local ok_ms, moonshine = pcall(require, "lib.moonshine")

local display = {}

local SHARP_BILINEAR_GLSL = [[
extern vec2 u_tex_size;
extern float u_scale;

vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen_coords) {
  vec2 texel = uv * u_tex_size;
  vec2 floored = floor(texel);
  vec2 frac = texel - floored;
  float region = max(1.0, u_scale);
  vec2 sharp_frac = clamp((frac - 0.5) * region + 0.5, 0.0, 1.0);
  vec2 final_uv = (floored + sharp_frac) / u_tex_size;
  return Texel(tex, final_uv) * color;
}
]]

local LENS_POST_GLSL = [[
extern vec3 u_tint;
extern float u_saturation;
extern float u_warmth;
extern float u_vignette;
extern float u_fade;

vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen_coords) {
  vec4 px = Texel(tex, uv) * color;
  float luma = dot(px.rgb, vec3(0.299, 0.587, 0.114));
  vec3 rgb = mix(vec3(luma), px.rgb, u_saturation);
  rgb *= u_tint;
  rgb.r += u_warmth * 0.07;
  rgb.g += u_warmth * 0.03;
  rgb.b -= u_warmth * 0.06;

  vec2 d = (uv - vec2(0.5)) * vec2(1.15, 1.0);
  float vig = smoothstep(0.32, 0.92, length(d));
  rgb *= (1.0 - vig * u_vignette);
  rgb *= (1.0 - u_fade);
  return vec4(clamp(rgb, 0.0, 1.0), px.a);
}
]]

local function lerp(a, b, t)
  return a + (b - a) * t
end

function display.new()
  love.graphics.setDefaultFilter("nearest", "nearest")
  love.graphics.setLineStyle("rough")

  -- Size initial titled window gently based on desktop dimensions.
  local desk_w, desk_h = love.window.getDesktopDimensions()
  local init_w, init_h = display_math.choose_startup_window(desk_w, desk_h)
  if init_w ~= 640 or init_h ~= 480 then
    pcall(love.window.setMode, init_w, init_h, {
      resizable = true,
      minwidth = 320,
      minheight = 240,
      highdpi = true,
      vsync = 1,
      fullscreen = false,
      fullscreentype = "desktop",
    })
  end

  local function new_pixel_canvas(w, h)
    local ok, c = pcall(love.graphics.newCanvas, w, h, { dpiscale = 1 })
    if ok and c then
      return c
    end
    return love.graphics.newCanvas(w, h)
  end

  local world_canvas = new_pixel_canvas(display_math.WORLD_W, display_math.WORLD_H)
  world_canvas:setFilter("nearest", "nearest")

  local ui_canvas = new_pixel_canvas(display_math.UI_W, display_math.UI_H)
  ui_canvas:setFilter("nearest", "nearest")

  local ok_sharp, sharp_shader = pcall(love.graphics.newShader, SHARP_BILINEAR_GLSL)
  local ok_lens, lens_shader = pcall(love.graphics.newShader, LENS_POST_GLSL)

  -- Optional moonshine atmospheric post-processing chain wrapping the world->UI composite (640x480).
  local ms_chain = nil
  if ok_ms and moonshine and ok_lens and lens_shader and love.graphics.getCanvas then
    local ok_chain, chain = pcall(function()
      local c = moonshine(display_math.UI_W, display_math.UI_H, moonshine.effects.glow)
        .chain(moonshine.effects.filmgrain)
        .chain(moonshine.effects.vignette)
      c.glow.min_luma = 0.72
      c.glow.strength = 1.4
      c.filmgrain.size = 2
      c.filmgrain.opacity = 0.04
      c.vignette.radius = 0.92
      c.vignette.softness = 0.55
      c.vignette.opacity = 0.22
      c.vignette.color = { 10, 11, 18 }
      return c
    end)
    if ok_chain and chain then
      ms_chain = chain
    end
  end

  local disp = {
    world_canvas = world_canvas,
    ui_canvas = ui_canvas,
    sharp_shader = ok_sharp and sharp_shader or nil,
    lens_shader = ok_lens and lens_shader or nil,
    moonshine_chain = ms_chain,
    integer_only = false,
    fade = 0.0,
    cur_lens = {
      tint = { 1.0, 1.0, 1.0 },
      saturation = 1.0,
      warmth = 0.0,
      vignette = 0.14,
    },
    viewport = nil,
  }

  local function refresh_viewport(d)
    local ww, wh = love.graphics.getDimensions()
    d.viewport = display_math.compute_viewport(ww, wh, d.integer_only)
    if d.viewport.use_sharp_shader and d.sharp_shader then
      d.ui_canvas:setFilter("linear", "linear")
    else
      d.ui_canvas:setFilter("nearest", "nearest")
    end
  end

  function disp:resize()
    refresh_viewport(self)
  end

  function disp:toggle_fullscreen()
    local is_fs = love.window.getFullscreen()
    love.window.setFullscreen(not is_fs, "desktop")
    refresh_viewport(self)
  end

  function disp:toggle_integer_only()
    self.integer_only = not self.integer_only
    refresh_viewport(self)
    return self.integer_only
  end

  function disp:update_lens(target_lens, dt)
    local rate = math.min(1.0, (dt or 0.016) * 4.5)
    local tt = target_lens.tint or { 1.0, 1.0, 1.0 }
    self.cur_lens.tint[1] = lerp(self.cur_lens.tint[1], tt[1], rate)
    self.cur_lens.tint[2] = lerp(self.cur_lens.tint[2], tt[2], rate)
    self.cur_lens.tint[3] = lerp(self.cur_lens.tint[3], tt[3], rate)
    self.cur_lens.saturation = lerp(self.cur_lens.saturation, target_lens.saturation or 1.0, rate)
    self.cur_lens.warmth = lerp(self.cur_lens.warmth, target_lens.warmth or 0.0, rate)
    self.cur_lens.vignette = lerp(self.cur_lens.vignette, target_lens.vignette or 0.14, rate)
    if self.moonshine_chain then
      self.moonshine_chain.vignette.opacity = math.min(0.45, 0.14 + self.cur_lens.vignette * 0.7)
    end
  end

  function disp:begin_world()
    love.graphics.setCanvas(self.world_canvas)
    love.graphics.clear(0.055, 0.063, 0.094, 1.0)
    love.graphics.setColor(1, 1, 1, 1)
  end

  function disp:begin_ui()
    love.graphics.setCanvas(self.ui_canvas)
    love.graphics.clear(0.055, 0.063, 0.094, 1.0)
    love.graphics.setColor(1, 1, 1, 1)

    -- Composite the 320x240 world canvas onto the 640x480 UI canvas at exact 2x with lens + moonshine.
    local function draw_world_with_lens()
      if self.lens_shader then
        love.graphics.setShader(self.lens_shader)
        self.lens_shader:send("u_tint", self.cur_lens.tint)
        self.lens_shader:send("u_saturation", self.cur_lens.saturation)
        self.lens_shader:send("u_warmth", self.cur_lens.warmth)
        self.lens_shader:send("u_vignette", self.cur_lens.vignette)
        self.lens_shader:send("u_fade", self.fade)
      end
      love.graphics.draw(self.world_canvas, 0, 0, 0, 2, 2)
      love.graphics.setShader()
    end

    if self.moonshine_chain then
      self.moonshine_chain(draw_world_with_lens)
    else
      draw_world_with_lens()
    end

    if not self.lens_shader and self.fade > 0.001 then
      love.graphics.setColor(0.055, 0.063, 0.094, self.fade)
      love.graphics.rectangle("fill", 0, 0, display_math.UI_W, display_math.UI_H)
      love.graphics.setColor(1, 1, 1, 1)
    end
  end

  function disp:present()
    love.graphics.setCanvas()
    love.graphics.clear(0.03, 0.035, 0.05, 1.0)
    local vp = self.viewport
    if vp.use_sharp_shader and self.sharp_shader then
      love.graphics.setShader(self.sharp_shader)
      self.sharp_shader:send("u_tex_size", { display_math.UI_W, display_math.UI_H })
      self.sharp_shader:send("u_scale", vp.scale)
    end
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(self.ui_canvas, vp.x, vp.y, 0, vp.scale, vp.scale)
    love.graphics.setShader()
  end

  refresh_viewport(disp)
  return disp
end

return display
