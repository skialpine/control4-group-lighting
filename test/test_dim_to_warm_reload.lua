-- Dim-To-Warm goes on after a driver reload where the lights are sent the group's whites scaled onto a narrower
-- range of their own: the white a light then shows is still the group's, not a change made outside it.
--
--   ./test/run_test.sh test_dim_to_warm_reload.lua
local T = require("testlib")
local run = require("group_test").run

local TOP, DIM = 4500, 2200

for _, native in ipairs({ false, true }) do
  local name = native and "native" or "generic"
  run(native, function(h)
    local p = h.proxy
    local function configure()
      for property, value in pairs({
        ["Color Temperature Range"] = "Manual",
        ["Minimum Color Temperature (K)"] = "2000",
        ["Maximum Color Temperature (K)"] = "6500",
        ["Color Temperature Mapping"] = "Scaled",
      }) do
        Properties[property] = value
        OnPropertyChanged(property)
      end
      local x, y = C4:ColorCCTtoXY(TOP)
      local dimX, dimY = C4:ColorCCTtoXY(DIM)
      p:send("UPDATE_COLOR_ON_MODE", {
        COLOR_PRESET_ID = 1,
        COLOR_PRESET_ORIGIN = 1,
        COLOR_PRESET_COLOR_X = x,
        COLOR_PRESET_COLOR_Y = y,
        COLOR_PRESET_COLOR_MODE = 1,
        COLOR_FADE_PRESET_ID = 2,
        COLOR_FADE_PRESET_ORIGIN = 1,
        COLOR_FADE_PRESET_COLOR_X = dimX,
        COLOR_FADE_PRESET_COLOR_Y = dimY,
        COLOR_FADE_PRESET_COLOR_MODE = 1,
      })
      h.clock.run(3000)
    end
    --- The white the lights show at a level, in K.
    local function at(level)
      p:send("SET_LEVEL", { LEVEL = level })
      h.clock.run(5000)
      local color = h.device.state().color
      return C4:ColorXYtoCCT(color.x, color.y)
    end

    T.section("Dim-To-Warm on " .. name .. " lights with a narrower white range, scaled")
    configure()
    p:send("OFF")
    h.clock.run(4000)
    at(100)
    local bright, dim = at(80), at(20)
    T.check("the lights warm as they dim", bright - dim > 300, bright .. " and " .. dim)
    at(30)
    h.reload()
    configure()
    T.check("after a reload, brighter is the same white as before it", math.abs(at(80) - bright) <= 20)
    T.check("and so is dimmer", math.abs(at(20) - dim) <= 20)

    T.section("A light that leaves the group leaves nothing kept")
    local persist = require("lib.persist")
    local kept = persist:get("sent_whites", {})
    T.check("both are kept", kept["801"] ~= nil and kept["802"] ~= nil)
    Properties["Lights"] = "801"
    OnPropertyChanged("Lights")
    T.eq("the one that left is not", persist:get("sent_whites", {})["802"], nil)
    persist:delete("sent_whites")
  end, { minK = 2700, maxK = 5000 })
end
T.finish()
