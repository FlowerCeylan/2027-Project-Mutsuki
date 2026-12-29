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
          ["assets/rooms/apartment.png"] = { 224, 160 },
          ["assets/rooms/apartment_fg.png"] = { 224, 160 },
          ["assets/rooms/apartment_morning.png"] = { 224, 160 },
          ["assets/rooms/apartment_morning_fg.png"] = { 224, 160 },
          ["assets/rooms/childhood_bedroom.png"] = { 192, 160 },
          ["assets/rooms/childhood_bedroom_fg.png"] = { 192, 160 },
        }
        local d = dims[path] or { 72, 160 }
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
      getDPIScale = function()
        return 1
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
      _text_input_calls = {},
      isDown = function()
        return false
      end,
      isScancodeDown = function()
        return false
      end,
      setTextInput = function(enabled)
        _G.love.keyboard._text_input_calls[#_G.love.keyboard._text_input_calls + 1] = enabled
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
      createDirectory = function()
        return true
      end,
      getSaveDirectory = function()
        return "/mock/save/project_mutsuki"
      end,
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
      append = function(name, data)
        files[name] = (files[name] or "") .. data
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

  -- Verify triggering each equal ending defers save cleanup until epilogue finishes, then renders ending card.
  for _, eid in ipairs({ "sleep", "routine", "mutsuki" }) do
    g2.screen = "play"
    g2:load_map("farewell_room", nil, nil, true)
    g2.store:save_diary({
      map_id = "apartment",
      px = 88,
      py = 88,
      dir = "down",
      hand = g2.hs:to_snapshot(),
    })
    g2:trigger_ending(eid)
    lu.assertTrue(g2.ending_in_progress)
    -- Focus loss during fade-out must not overwrite suspend, and pre-ending saves stay intact until epilogue ends.
    g2:focus(false)
    g2:focus(true)
    lu.assertNotNil(g2.store:load_suspend())
    lu.assertNotNil(g2.store:load_diary())
    lu.assertNil(g2.store:load_ledger().ending_marks[eid])

    -- Drive fade transition and advance all epilogue dialogue pages until reaching ending_card.
    local safety = 0
    while g2.screen ~= "ending_card" and safety < 160 do
      safety = safety + 1
      if not g2.transition and g2.ui.dialogue then
        g2:keypressed("z")
      end
      g2:update(0.05)
      g2:draw()
    end

    lu.assertEquals(g2.screen, "ending_card", "Did not reach ending_card for " .. eid)
    lu.assertFalse(g2.ending_in_progress)
    lu.assertNil(g2.store:load_suspend())
    lu.assertNil(g2.store:load_diary())
    local ledger = g2.store:load_ledger()
    lu.assertTrue(ledger.ending_marks[eid], "Ending mark not persisted for " .. eid)
    g2:draw()
  end

  _G.love = nil
end

function TestGameFlow:testCrossDoorLedgerRecoveryAndAct2AndInteractionPriority()
  install_mock_love()
  package.loaded["src.engine.game"] = nil
  local game_mod = require("src.engine.game")
  local g = game_mod.new({})
  g:start_new_game(1)

  -- 1. Simulate stale pre-Door-1 diary fallback merged with irreversible post-Door-1 ledger.
  for _, id in ipairs({ "umbrella", "crayon", "firefly_jar", "paper_crown", "mother_tape" }) do
    g.hs:collect_childhood_item(id)
  end
  g.hs.night = 2
  g.store:save_diary({
    map_id = "childhood_nexus",
    px = 120,
    py = 136,
    dir = "up",
    hand = g.hs:to_snapshot(),
  })
  g.store:clear_suspend()
  g.store:record_door_passed("door_1", { "crayon", "mother_tape" })

  local g_rec = game_mod.new({})
  g_rec:continue_saved_game()
  lu.assertEquals(g_rec.hs.act, 2)
  lu.assertEquals(g_rec.hs.night, 3)
  lu.assertEquals(g_rec.map.id, "apartment")
  lu.assertEquals(#g_rec.hs:get_held_ids(), 3)
  lu.assertFalse(g_rec.hs:has_item("crayon"))
  lu.assertFalse(g_rec.hs:has_item("mother_tape"))
  lu.assertTrue(g_rec.hs:has_ruin("crayon"))
  lu.assertTrue(g_rec.hs:has_ruin("mother_tape"))

  -- 2. Act 2 keepsake picked up at 3/3 enters hand (4/3), triggers hand_manage prompt, and is blocked at doors.
  g_rec:load_map("adolescent_bedroom", nil, nil, true)
  g_rec:handle_action("pickup_father_note")
  lu.assertTrue(g_rec.hs:has_item("father_note"))
  lu.assertTrue(g_rec.hs:is_overloaded())
  for _ = 1, 12 do
    if g_rec.ui.dialogue then
      g_rec:keypressed("z")
    end
    g_rec:update(0.05)
  end
  lu.assertNotNil(g_rec.ui.modal)
  lu.assertEquals(g_rec.ui.modal.kind, "hand_manage")

  -- Closing modal with Esc keeps 4/3 overload; nexus doors block until player sets down 1 item.
  g_rec:keypressed("escape")
  g_rec:update(0.05)
  lu.assertNil(g_rec.ui.modal)
  g_rec:load_map("adult_nexus", 2, 8, true)
  g_rec.dir = "up" -- facing subway_loop door at (2, 7)
  g_rec:interact()
  lu.assertNil(g_rec.transition)
  lu.assertNotNil(g_rec.ui.dialogue)
  g_rec.ui.dialogue = nil

  -- Dropping father_note creates its ruin and keeps Door 2 from resurrecting it.
  lu.assertTrue(g_rec.hs:set_down_item("father_note"))
  lu.assertTrue(g_rec.hs:has_ruin("father_note"))
  for _, cid in ipairs(g_rec.hs:get_door2_candidates()) do
    lu.assertNotEquals(cid, "father_note")
  end

  -- 3. Interaction priority on rooftop_dusk: facing fence (6,1) from (6,2) must NOT be shadowed by friend at (7,2).
  g_rec:load_map("rooftop_dusk", 6, 2, true)
  g_rec.dir = "up"
  lu.assertEquals(g_rec:get_facing_hint(), "查看")
  g_rec:interact()
  lu.assertNotNil(g_rec.ui.dialogue)
  lu.assertStrContains(g_rec.ui.dialogue.pages[1].lines[1], "远处居民楼")
  g_rec.ui.dialogue = nil

  -- Facing away from static NPC at (7,2) must produce nil hint; facing directly right must match friend.
  g_rec.dir = "left"
  lu.assertNil(g_rec:get_facing_hint())
  g_rec.dir = "right"
  lu.assertEquals(g_rec:get_facing_hint(), "靠近")
  g_rec:interact()
  lu.assertNotNil(g_rec.ui.dialogue)
  lu.assertStrContains(g_rec.ui.dialogue.pages[1].lines[1], "同桌")

  -- 4. Stale Act 2 snapshot + post-Door-2 ledger strips report_card and advances cleanly to Act 3 Night 5.
  g_rec.hs:inject_forced_item("report_card")
  g_rec.store:save_diary({
    map_id = "adolescent_nexus",
    px = 120,
    py = 136,
    dir = "up",
    hand = g_rec.hs:to_snapshot(),
  })
  g_rec.store:clear_suspend()
  g_rec.store:record_door_passed("door_2", { "firefly_jar" })
  local g_rec2 = game_mod.new({})
  g_rec2:continue_saved_game()
  lu.assertEquals(g_rec2.hs.act, 3)
  lu.assertEquals(g_rec2.hs.night, 5)
  lu.assertEquals(g_rec2.map.id, "apartment")
  lu.assertFalse(g_rec2.hs:has_item("report_card"))
  lu.assertNil(g_rec2.hs.forced_locked.report_card)
  lu.assertFalse(g_rec2.hs:has_item("firefly_jar"))
  lu.assertTrue(g_rec2.hs:has_ruin("firefly_jar"))

  _G.love = nil
end

function TestGameFlow:testFootAABBCollisionFacingHintsAndReversibleDrops()
  install_mock_love()
  package.loaded["src.engine.game"] = nil
  local game_mod = require("src.engine.game")
  local g = game_mod.new({})
  g:start_new_game(1)

  -- Apartment tile x=1 is solid wall [0..16). Foot AABB (half_w=4.5) must block before center hits wall.
  lu.assertTrue(g:is_solid_at(19, 88))
  lu.assertFalse(g:is_solid_at(24, 88))

  -- Walking directly into a wall must never clip into a solid position.
  g.px, g.py = 24, 88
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

function TestGameFlow:testRuntimeLoggerScancodeIMEAndApartmentInteractions()
  local mock = install_mock_love()
  package.loaded["src.engine.game"] = nil
  local game_mod = require("src.engine.game")
  local g = game_mod.new({})
  g:start_new_game(1)

  -- Startup and focus regain explicitly disable OS textinput so Chinese IME cannot hijack Z/WASD.
  lu.assertTrue(#mock.keyboard._text_input_calls >= 1)
  lu.assertEquals(mock.keyboard._text_input_calls[1], false)
  g:focus(false)
  g:focus(true)
  lu.assertEquals(mock.keyboard._text_input_calls[#mock.keyboard._text_input_calls], false)

  -- Physical scancode "z" works even when IME/layout alters key to "unknown"; key repeats are ignored.
  g.px = (5 - 1) * 16 + 8
  g.py = (3 - 1) * 16 + 8
  g.dir = "up" -- facing reachable window at (5,2)
  lu.assertEquals(g:get_facing_hint(), "窗")
  g:keypressed("unknown", "z", true) -- repeat ignored
  g:update(0.05)
  lu.assertFalse(g.ui:is_blocking())

  g:keypressed("unknown", "z", false) -- real press triggers interaction!
  g:update(0.05)
  lu.assertTrue(g.ui:is_blocking())
  lu.assertEquals(g.ui:get_blocking_kind(), "dialogue")

  -- Dismissing dialogue with confirm must NOT re-trigger interaction on the same frame!
  for _ = 1, 8 do
    if g.ui:is_blocking() then
      g:keypressed("unknown", "z", false)
      g:update(0.05)
    end
  end
  lu.assertFalse(g.ui:is_blocking())

  -- Interacting with bed opens choice, and pressing Esc cleanly closes it without opening pause menu.
  g.px = (4 - 1) * 16 + 8
  g.py = (4 - 1) * 16 + 8
  g.dir = "left" -- facing bed_br at (3,4)
  g:keypressed("z", "z", false)
  g:update(0.05)
  lu.assertEquals(g.ui:get_blocking_kind(), "choice")
  g:keypressed("escape", "escape", false)
  g:update(0.05)
  lu.assertFalse(g.ui:is_blocking())

  -- Runtime log captured boot, map load, interact hits, UI open/close, and writes crash reports cleanly.
  local log_text = mock._files["logs/mutsuki_latest.log"] or ""
  lu.assertStrContains(log_text, "boot")
  lu.assertStrContains(log_text, "load_map")
  lu.assertStrContains(log_text, "interact")
  lu.assertStrContains(log_text, "ui_open")
  lu.assertStrContains(log_text, "ui_close")

  local crash_path = g.log:record_crash("synthetic_test_err", "stack traceback:\n\ttest:1")
  lu.assertEquals(crash_path, "logs/mutsuki_crash.log")
  lu.assertStrContains(mock._files["logs/mutsuki_crash.log"] or "", "synthetic_test_err")

  -- Starting a second logger rotates latest -> prev cleanly.
  local logger_mod = require("src.core.logger")
  local _ = logger_mod.new(mock.filesystem)
  lu.assertStrContains(mock._files["logs/mutsuki_prev.log"] or "", "interact")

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
