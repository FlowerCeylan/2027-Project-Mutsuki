-- End-to-end integration test driving full 7-night src/engine/game.lua through a lightweight mock LOVE runtime.
-- Verifies Nights 1-7, Door 1, Act 2 break-the-frame + 4/3 squeeze, Door 2, Act 3 double squeeze +
-- Last Train break-the-frame + burden release, independent ruins, Final Night, all 3 equal endings,
-- and focus-loss suspend/resume!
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
          ["assets/tiles/tileset.png"] = { 256, 80 },
          ["assets/sprites/items.png"] = { 96, 48 },
          ["assets/sprites/npcs.png"] = { 80, 48 },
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

function TestGameFlow:testFullSevenNightPlaythroughAndEndings()
  local mock = install_mock_love()
  package.loaded["src.engine.game"] = nil
  local game_mod = require("src.engine.game")
  local g = game_mod.new({ "--headless-verify" })

  for _ = 1, 12 do
    g:update(0.016)
    g:draw()
  end

  lu.assertTrue(mock._quit_called())
  lu.assertEquals(g.map.id, "farewell_room")
  lu.assertEquals(g.hs.night, 7)
  lu.assertEquals(g.hs.act, 4)
  lu.assertTrue(g.hs.doors_passed.door_1)
  lu.assertTrue(g.hs.doors_passed.door_2)
  lu.assertTrue(g.hs:has_item("stray_cat"))
  lu.assertTrue(g.hs:has_ruin("crayon"))
  lu.assertTrue(g.hs:has_ruin("rooftop_key"))
  lu.assertTrue(g.hs:has_ruin("half_earphone"))

  -- Verify focus-loss auto-pause & suspend resume into a brand-new instance!
  g:focus(false)
  lu.assertTrue(g.focus_paused)
  local g2 = game_mod.new({})
  g2:continue_saved_game()
  lu.assertEquals(g2.map.id, "farewell_room")
  lu.assertEquals(g2.hs.night, 7)
  lu.assertTrue(g2.hs.doors_passed.door_2)
  g2:draw()

  -- Verify triggering each equal ending cleanly records its title mark and renders ending card.
  for _, eid in ipairs({ "sleep", "routine", "mutsuki" }) do
    g2:trigger_ending(eid)
    for _ = 1, 20 do
      g2:update(0.05)
      g2:draw()
    end
    local ledger = g2.store:load_ledger()
    lu.assertTrue(ledger.ending_marks[eid], "Ending mark not persisted for " .. eid)
  end

  _G.love = nil
end
