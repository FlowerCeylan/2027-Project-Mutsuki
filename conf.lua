-- LOVE 11.5 configuration for Project Mutsuki (《睦月》).
-- Standard titled native desktop window, lightweight module footprint, zero web wrapper.
function love.conf(t)
  t.identity = "project_mutsuki"
  t.version = "11.5"
  t.console = false

  t.window.title = "睦月"
  t.window.width = 640
  t.window.height = 480
  t.window.minwidth = 320
  t.window.minheight = 240
  t.window.resizable = true
  t.window.borderless = false
  t.window.fullscreen = false
  t.window.fullscreentype = "desktop"
  t.window.vsync = 1
  t.window.highdpi = true

  -- Keep runtime featherlight: disable unused heavy subsystems.
  t.modules.physics = false
  t.modules.video = false
  t.modules.touch = false
end
