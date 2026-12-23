-- The Scene Cycle Button Link's LED: lit while the cycle is on a scene. Control4's keypads light a linked button
-- from a MATCH_LED_STATE sent as a COMMAND and ignore the same message as a NOTIFY.
--
--   ./test/run_test.sh test_cycle_button_led.lua
local T = require("testlib")
local run = require("group_test").run

local CYCLE_BINDING = 303

run(false, function()
  local cycle = require("group.cycle")
  local told = {}
  local prior = C4.SendToProxy
  function C4:SendToProxy(id, command, params, kind, ...)
    if id == CYCLE_BINDING and command == "MATCH_LED_STATE" then
      told[#told + 1] = { params.STATE, kind }
    end
    return prior(self, id, command, params, kind, ...)
  end
  --- What the link was last told since the last call.
  local function last()
    local led = told[#told]
    told = {}
    return led
  end
  local function ask()
    ReceivedFromProxy(CYCLE_BINDING, "REQUEST_BUTTON_COLORS", {})
    return last()
  end

  cycle.setScenes({
    { id = 5, name = "Bright", members = { 801 }, targets = { ["801"] = { level = 80 } } },
  }, 421)
  cycle.configure({ offStep = true })
  cycle.restart()
  last()

  T.section("A keypad that asks is told whether the cycle is on a scene")
  T.eq("not on one: unlit", ask(), { false, "COMMAND" })

  T.section("The LED follows the cycle")
  cycle.next()
  T.eq("on a scene: lit", last(), { true, "COMMAND" })
  T.eq("and lit when asked", ask(), { true, "COMMAND" })
  cycle.next()
  T.eq("on the Off step: unlit", last(), { false, "COMMAND" })
  T.eq("and unlit when asked", ask(), { false, "COMMAND" })

  C4.SendToProxy = prior
end)
T.finish()
