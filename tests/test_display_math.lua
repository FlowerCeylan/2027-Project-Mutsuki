local lu = require("luaunit")
local display_math = require("src.core.display_math")

TestDisplayMath = {}

function TestDisplayMath:testStartupWindowNeverOverflowsDesktop()
  local w1, h1 = display_math.choose_startup_window(1366, 768)
  lu.assertEquals(w1, 640)
  lu.assertEquals(h1, 480)

  local w2, h2 = display_math.choose_startup_window(1920, 1080)
  lu.assertEquals(w2, 640)
  lu.assertEquals(h2, 480)

  local w3, h3 = display_math.choose_startup_window(2560, 1440)
  lu.assertEquals(w3, 1280)
  lu.assertEquals(h3, 960)
end

function TestDisplayMath:testIntegerAndSharpShaderScaling()
  -- 1080p strict integer mode -> 2x (1280x960), 60px top/bottom bars, no sharp shader needed.
  local vp_int = display_math.compute_viewport(1920, 1080, true)
  lu.assertEquals(vp_int.draw_w, 1280)
  lu.assertEquals(vp_int.draw_h, 960)
  lu.assertEquals(vp_int.y, 60)
  lu.assertTrue(vp_int.is_integer)
  lu.assertFalse(vp_int.use_sharp_shader)

  -- 1080p aspect-fill mode -> 1440x1080, non-integer -> sharp-bilinear shader enabled.
  local vp_fill = display_math.compute_viewport(1920, 1080, false)
  lu.assertEquals(vp_fill.draw_w, 1440)
  lu.assertEquals(vp_fill.draw_h, 1080)
  lu.assertFalse(vp_fill.is_integer)
  lu.assertTrue(vp_fill.use_sharp_shader)

  -- 1440p aspect-fill mode -> exact 3x (1920x1440), integer -> shader disabled automatically.
  local vp_1440 = display_math.compute_viewport(2560, 1440, false)
  lu.assertEquals(vp_1440.draw_w, 1920)
  lu.assertEquals(vp_1440.draw_h, 1440)
  lu.assertTrue(vp_1440.is_integer)
  lu.assertFalse(vp_1440.use_sharp_shader)
end

function TestDisplayMath:testScreenCoordinateMapping()
  local vp = display_math.compute_viewport(1920, 1080, true) -- x=320, y=60, scale=2
  local ux, uy = display_math.screen_to_ui(320 + 200, 60 + 100, vp)
  lu.assertAlmostEquals(ux, 100, 1e-6)
  lu.assertAlmostEquals(uy, 50, 1e-6)
  local wx, wy = display_math.screen_to_world(320 + 200, 60 + 100, vp)
  lu.assertAlmostEquals(wx, 50, 1e-6)
  lu.assertAlmostEquals(wy, 25, 1e-6)
end
