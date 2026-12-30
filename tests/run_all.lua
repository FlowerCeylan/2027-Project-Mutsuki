-- Master pure-Lua test runner executed via LuaJIT 2.1.
package.path = "./?.lua;./?/init.lua;" .. package.path

local lu = require("luaunit")

require("tests.test_cjk_wrap")
require("tests.test_save_store")
require("tests.test_display_math")
require("tests.test_hand_state")
require("tests.test_slice_content")
require("tests.test_game_flow")

os.exit(lu.LuaUnit.run())
