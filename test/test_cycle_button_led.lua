-- The Scene Cycle Button Link's LED: lit while the cycle is on a scene. Control4's keypads light a linked button
-- from a MATCH_LED_STATE sent as a COMMAND and ignore the same message as a NOTIFY.
--
--   ./test/run_test.sh test_cycle_button_led.lua
local T = require("testlib")
local run = require("group_test").run

local CYCLE_BINDING = 303
local CYCLE_CHANGED, CYCLE_END = 5, 6

local cycleEvents = 0
local fire = C4.FireEventByID
function C4:FireEventByID(id, ...)
  if id == CYCLE_CHANGED or id == CYCLE_END then
    cycleEvents = cycleEvents + 1
  end
  return fire(self, id, ...)
end

run(false, function(h)
  T.eq("a new item's first load fires no cycle event", cycleEvents, 0)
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

  T.section("A setting or an edit of the lights that takes the current scene away unlights it")
  cycle.setScenes({
    { id = 6, name = "Shared", members = { 802, 999 }, targets = {} },
  }, 421)
  cycle.next()
  T.eq("on the scene: lit", last(), { true, "COMMAND" })
  local function set(name, value)
    Properties[name] = value
    OnPropertyChanged(name)
  end
  set("Scenes In Cycle", "Only These Lights")
  T.eq("the setting leaves it out: unlit", last(), { false, "COMMAND" })
  T.eq("and the variable names no scene", Variables.CURRENT_CYCLE_SCENE, "")
  set("Scenes In Cycle", "Any Of These Lights")
  T.eq("back in: lit", last(), { true, "COMMAND" })
  T.eq("and the variable names it", Variables.CURRENT_CYCLE_SCENE, "Shared")
  set("Lights", "801")
  T.eq("its light leaves the group: unlit", last(), { false, "COMMAND" })
  set("Lights", "801,802")
  T.eq("and returns: lit", last(), { true, "COMMAND" })

  T.section("The LED is told again after a driver reload, which is no change of scene")
  cycleEvents = 0
  h.reload()
  T.eq("lit", last(), { true, "COMMAND" })
  T.eq("no cycle event fires", cycleEvents, 0)
  require("group.cycle").restart()
  T.eq("a real change fires one", cycleEvents, 1)

  C4.SendToProxy = prior
end)
T.finish()
