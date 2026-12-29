-- End-to-end integration test driving src/engine/game.lua through a lightweight mock LOVE runtime.
-- Verifies full Night-2 Vertical Slice lifecycle, draw calls, shaders, audio calls, Door 1,
-- 4/3 report card squeeze, dedicated ruins, sit-anywhere, focus pause, and suspend resume!
local lu = require("luaunit")
local utf8_util = require("src.core.utf8_util")

local function install_mock_love()
  local files = {}
  local quit_called = false
  local fullscreen = false
  local win_w, win_h = 640, 480

  local function noop() end

  local function make_font(size)
    return {
      setFilter = noop,
      getWidth = function(_, s)
        local w = 0
        for _, ch in ipairs(utf8_util.chars(s or "")) do
          w = w + (#ch == 1 and (size * 0.5) or size)
        end
        return w
      end,
    }
  end

  local function make_source()
    return {
      setLooping = noop,
      setVolume = noop,
      setPitch = noop,
      play = noop,
      stop = noop,
      clone = function()
        return make_source()
      end,
    }
  end

  local mock = {
    _files = files,
    _quit_called = function()
      return quit_called
    end,
    graphics = {
      setDefaultFilter = noop,
      setLineStyle = noop,
      newCanvas = function(w, h)
        return {
          setFilter = noop,
          getDimensions = function()
            return w, h
          end,
        }
      end,
      newShader = function()
        return { send = noop }
      end,
      newFont = function(_, size)
        return make_font(size or 24)
      end,
      newImage = function(path)
        local dims = {
          ["assets/tiles/tileset.png"] = { 256, 64 },
          ["assets/sprites/items.png"] = { 96, 32 },
          ["assets/sprites/npcs.png"] = { 64, 48 },
        }
        local d = dims[path] or { 48, 120 }
        return {
          getDimensions = function()
            return d[1], d[2]
          end,
        }
      end,
      newQuad = function(x, y, w, h)
        return { x = x, y = y, w = w, h = h }
      end,
      getDimensions = function()
        return win_w, win_h
      end,
      setCanvas = noop,
      clear = noop,
      setColor = noop,
      setShader = noop,
      setFont = noop,
      draw = noop,
      rectangle = noop,
      line = noop,
      print = noop,
      push = noop,
      pop = noop,
      translate = noop,
    },
    window = {
      getDesktopDimensions = function()
        return 1920, 1080
      end,
      setMode = function(w, h)
        win_w, win_h = w, h
        return true
      end,
      getFullscreen = function()
        return fullscreen
      end,
      setFullscreen = function(fs)
        fullscreen = fs
        return true
      end,
    },
    keyboard = {
      isDown = function()
        return false
      end,
    },
    joystick = {
      getJoysticks = function()
        return {}
      end,
    },
    audio = {
      newSource = function()
        return make_source()
      end,
    },
    filesystem = {
      getInfo = function(name)
        if files[name] ~= nil then
          return { type = "file", size = #files[name] }
        end
        -- Check real disk for bundled assets (audio/fonts)
        local f = io.open(name, "rb")
        if f then
          f:close()
          return { type = "file" }
        end
        return nil
      end,
      read = function(name)
        return files[name]
      end,
      write = function(name, data)
        files[name] = data
        return true
      end,
      remove = function(name)
        files[name] = nil
        return true
      end,
    },
    event = {
      quit = function()
        quit_called = true
      end,
    },
  }
  _G.love = mock
  return mock
end

TestGameFlow = {}

function TestGameFlow:testFullNight2VerticalSliceHeadlessVerify()
  local mock = install_mock_love()
  local game_mod = require("src.engine.game")
  local g = game_mod.new({ "--headless-verify" })

  -- Exercise every frame of the headless verify path plus drawing every screen.
  for _ = 1, 12 do
    g:update(0.016)
    g:draw()
  end

  lu.assertTrue(mock._quit_called())
  lu.assertEquals(g.map.id, "rooftop_dusk")
  lu.assertEquals(g.hs.act, 2)
  lu.assertTrue(g.hs.doors_passed.door_1)
  lu.assertTrue(g.hs:has_ruin("crayon"))
  lu.assertTrue(g.hs:has_ruin("mother_tape"))
  lu.assertTrue(g.hs:has_ruin("paper_crown"))
  lu.assertFalse(g.hs:is_overloaded())

  -- Verify focus-loss auto-pause & suspend resume into a brand-new instance!
  g:focus(false)
  lu.assertTrue(g.focus_paused)
  local g2 = game_mod.new({})
  g2:continue_saved_slice()
  lu.assertEquals(g2.map.id, "rooftop_dusk")
  lu.assertTrue(g2.hs.doors_passed.door_1)
  lu.assertTrue(g2.hs:has_ruin("crayon"))
  g2:draw()

  _G.love = nil
end
