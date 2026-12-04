local T = require("testlib")
require("c4_shim")
local D = require("light_drivers")
local run = require("group_test").run

local xml = assert(D.xml(D.root(), "light_group"))
local config = assert(xml:match("<config>(.-)</config>"))
local originalConfig = C4.GetDriverConfigInfo
function C4:GetDriverConfigInfo(section)
  if section == "config" then
    return config
  end
  return originalConfig(self, section)
end

run(false, function()
  local messages = {}
  function C4:SendDataToUI(command, params)
    messages[command] = JSON:decode(params.json)
  end

  T.section("The Composer tab uses the shared property and snapshot messages")
  UIRequest("_GET_GROUP", {})
  T.eq("the snapshot contains the member count", messages.GROUP_DATA.total, 2)
  T.eq("the snapshot carries nested lights and cycle data", {
    #messages.GROUP_DATA.lights,
    messages.GROUP_DATA.cycle.known,
  }, { 2, 0 })

  UIRequest("_GET_PROPERTIES", {})
  local visible = {}
  for _, property in ipairs(messages.PROPERTIES.properties) do
    visible[property.name] = property
  end
  T.eq("the card lists both limits in Automatic mode", {
    visible["Color Temperature Range"].value,
    visible["Minimum Color Temperature (K)"].value,
    visible["Maximum Color Temperature (K)"].value,
  }, { "Automatic", "2000", "6500" })

  local function set(name, value)
    UIRequest("_SET_PROPERTY", { DATA = C4:Base64Encode(JSON:encode({ property = name, value = value })) })
  end
  set("Color Temperature Range", "Manual")
  T.eq("a valid card edit updates the driver", Properties["Color Temperature Range"], "Manual")
  T.eq("the driver pushes the updated group range", messages.GROUP_DATA.maxKelvin, 6500)
  set("Minimum Color Temperature (K)", "500")
  T.eq("an invalid card edit names its field", messages.PROPERTY_ERROR.property, "Minimum Color Temperature (K)")
  T.eq("an invalid card edit preserves the property", Properties["Minimum Color Temperature (K)"], "2000")
end)

T.finish()
