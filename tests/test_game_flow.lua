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

function TestGameFlow:testFootAABBCollisionFacingHintsAndReversibleDrops()
  install_mock_love()
  package.loaded["src.engine.game"] = nil
  local game_mod = require("src.engine.game")
  local g = game_mod.new({})
  g:start_new_game(1)

  -- Apartment tile x=1 is solid wall [0..16). Foot AABB (half_w=4.5) must block before center hits wall.
  lu.assertTrue(g:is_solid_at(19, 64))
  lu.assertFalse(g:is_solid_at(24, 64))

  -- Walking directly into a wall must never clip into a solid position.
  g.px, g.py = 24, 64
  for _ = 1, 30 do
    g:try_move(-1, 0, 2.0)
    lu.assertFalse(g:is_solid_at(g.px, g.py))
  end
  lu.assertTrue(g.px >= 20.5)

  -- Cached independent ruin doors produce clear bottom-right facing cues.
  g.hs:collect_childhood_item("umbrella")
  g.hs:collect_childhood_item("crayon")
  g.hs:collect_childhood_item("firefly_jar")
  g.hs:collect_childhood_item("paper_crown")
  g.hs:collect_childhood_item("mother_tape")
  local ok1 = g.hs:pass_door_1(
    { "umbrella", "firefly_jar", "paper_crown" },
    require("src.content.mutsuki.items").CHILDHOOD_IDS
  )
  lu.assertTrue(ok1)
  g:load_map("adolescent_nexus", nil, nil, true)
  lu.assertTrue(#g.ruin_doors >= 2)
  local rd = g.ruin_doors[1]
  g.px = (rd.x - 1) * 16 + 8
  g.py = rd.y * 16 + 8
  g.dir = "up"
  lu.assertStrContains(g:get_facing_hint() or "", "遗址 · ")

  -- Reversible Act 3 forced-item choices: choosing "keep" once must still allow muting later.
  g.hs:inject_forced_item("work_badge")
  g.hs:inject_forced_item("phone")
  g:handle_action("store_phone_counter")
  lu.assertNotNil(g.ui.choice)
  g.ui.choice.on_select(g.ui.choice.options[2]) -- "keep"
  g.ui.choice = nil
  lu.assertTrue(g.hs:has_item("phone"))
  lu.assertTrue(g.hs.forced_locked.phone)

  g:handle_action("store_phone_counter")
  lu.assertNotNil(g.ui.choice)
  g.ui.choice.on_select(g.ui.choice.options[1]) -- "mute"
  g.ui.choice = nil
  lu.assertFalse(g.hs:has_item("phone"))
  lu.assertTrue(g.hs.flags.phone_muted_in_dream)

  _G.love = nil
end

function TestGameFlow:testAudioCacheIsolationAndNoDuplicateTapeHum()
  install_mock_love()
  package.loaded["src.engine.audio"] = nil
  local audio_mod = require("src.engine.audio")
  local aud = audio_mod.new()

  -- Separate caches prevent BGM and room ambient tracks from colliding on stop().
  aud:play_bgm("amb_tape_hum")
  aud:set_room_ambient("amb_tape_hum")
  lu.assertNotNil(aud.cur_bgm)
  lu.assertNotNil(aud.amb_source)
  lu.assertNotEquals(aud.cur_bgm, aud.amb_source)

  -- Lens audio layer must not double-play when identical to active BGM (e.g. farewell_room tape).
  local tape_lens = { audio_layer = "amb_tape_hum", audio_pitch = 1.0 }
  aud:update(0.05, tape_lens)
  lu.assertNil(aud.lens_amb_id)
  lu.assertNil(aud.lens_amb_source)

  -- Once main BGM changes, lens layer activates cleanly in its own isolated cache.
  aud:play_bgm("bgm_final_night")
  aud:update(0.05, tape_lens)
  lu.assertEquals(aud.lens_amb_id, "amb_tape_hum")
  lu.assertNotNil(aud.lens_amb_source)
  lu.assertNotEquals(aud.lens_amb_source, aud.amb_source)

  _G.love = nil
end
