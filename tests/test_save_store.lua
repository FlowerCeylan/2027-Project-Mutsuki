local lu = require("luaunit")
local save_store = require("src.core.save_store")

local function make_mock_fs()
  local files = {}
  return {
    files = files,
    getInfo = function(name)
      if files[name] ~= nil then
        return { type = "file", size = #files[name] }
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
  }
end

TestSaveStore = {}

function TestSaveStore:testSerializeDeserializeRoundTrip()
  local payload = {
    name = "藤原睦月",
    night = 2,
    note = "「热一下再吃，\n早点睡。」",
    hand = { "umbrella", "crayon", "firefly_jar" },
    flags = { visited_farewell = true, ratio = 0.75, empty = {} },
  }
  local encoded = save_store.serialize(payload)
  local decoded, err = save_store.deserialize(encoded)
  lu.assertNil(err)
  lu.assertEquals(decoded.name, "藤原睦月")
  lu.assertEquals(decoded.night, 2)
  lu.assertEquals(decoded.note, payload.note)
  lu.assertEquals(decoded.hand, payload.hand)
  lu.assertEquals(decoded.flags.visited_farewell, true)
  lu.assertAlmostEquals(decoded.flags.ratio, 0.75, 1e-9)
end

function TestSaveStore:testSafeParserRejectsArbitraryLuaCode()
  local malicious = "os.execute('echo pwned')"
  local val, err = save_store.deserialize(malicious)
  lu.assertNil(val)
  lu.assertNotNil(err)
end

function TestSaveStore:testAlternatingABSlotsAndCrashRecovery()
  local fs = make_mock_fs()
  local store = save_store.new(fs)

  local ok1, m1 = store:save_diary({ night = 2, room = "apartment", step = 1 })
  lu.assertTrue(ok1)
  lu.assertEquals(m1.slot, "a")
  lu.assertEquals(m1.rev, 1)

  local ok2, m2 = store:save_diary({ night = 2, room = "nexus", step = 2 })
  lu.assertTrue(ok2)
  lu.assertEquals(m2.slot, "b")
  lu.assertEquals(m2.rev, 2)

  local ok3, m3 = store:save_diary({ night = 3, room = "adolescent_room", step = 3 })
  lu.assertTrue(ok3)
  lu.assertEquals(m3.slot, "a")
  lu.assertEquals(m3.rev, 3)

  -- Latest intact load should return rev 3 from slot a.
  local loaded, meta = store:load_diary()
  lu.assertEquals(loaded.step, 3)
  lu.assertEquals(meta.rev, 3)
  lu.assertFalse(meta.recovered_corrupt)

  -- Simulate power loss truncating the newest slot (diary_a.dat, rev 3).
  fs.files["diary_a.dat"] = fs.files["diary_a.dat"]:sub(1, 42)
  local recovered, rmeta = store:load_diary()
  lu.assertEquals(recovered.step, 2)
  lu.assertEquals(recovered.room, "nexus")
  lu.assertEquals(rmeta.rev, 2)
  lu.assertEquals(rmeta.slot, "b")
  lu.assertTrue(rmeta.recovered_corrupt)

  -- Simulate checksum tamper on slot b as well -> returns nil cleanly without crashing.
  fs.files["diary_b.dat"] = fs.files["diary_b.dat"]:gsub("nexus", "corrt")
  local none, nmeta = store:load_diary()
  lu.assertNil(none)
  lu.assertTrue(nmeta.recovered_corrupt)
end

function TestSaveStore:testSuspendAndIrreversibleLedgerDecoupling()
  local fs = make_mock_fs()
  local store = save_store.new(fs)

  store:save_suspend({ room = "rain_veranda", x = 120, y = 88 })
  store:record_door_passed("door_1", { "crayon", "paper_crown" })
  store:record_ending_mark("mutsuki_window")

  local sus = store:load_suspend()
  lu.assertEquals(sus.room, "rain_veranda")

  local ledger = store:load_ledger()
  lu.assertTrue(ledger.passed_doors.door_1)
  lu.assertTrue(ledger.left_behind.crayon)
  lu.assertTrue(ledger.left_behind.paper_crown)
  lu.assertTrue(ledger.ending_marks.mutsuki_window)

  -- Starting a fresh life clears run doors/ruins but keeps title-screen ending marks.
  store:reset_run_ledger()
  local fresh = store:load_ledger()
  lu.assertNil(fresh.passed_doors.door_1)
  lu.assertNil(fresh.left_behind.crayon)
  lu.assertTrue(fresh.ending_marks.mutsuki_window)
end
