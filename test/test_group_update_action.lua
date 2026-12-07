local Project = require("group_project_rig")
local T = require("testlib")

T.section("Manual update uses the shared updater and normal logging")
local project = Project.new()
project:member(801, true)
local scope = project:load(7101, { 801 })
local env = scope.env
local updater = env.require("lib.github-updater")
local deferred = env.require("deferred")
local ok, err = xpcall(function()
  local messages, request = {}, {}
  env.print = function(message)
    messages[#messages + 1] = message
  end
  T.eq("driver logging is disabled", env.Properties["Log Mode"], "Off")
  env.Properties["Update Channel"] = "Prerelease"

  local function run(updated, failure)
    messages = {}
    function updater:updateAll(repo, _, includePrereleases, forceUpdate)
      request = { repo, includePrereleases, forceUpdate }
      local reply = deferred.new()
      if failure then
        return reply:reject(failure)
      end
      return reply:resolve(updated)
    end
    env.ExecuteCommand("Update_Drivers", {})
    return table.concat(messages, "\n")
  end

  local quiet = run({ "light_group.c4z" })
  T.contains("the manual action announces the check", quiet, "Updating drivers")
  T.excludes("the result follows Log Mode", quiet, "Updated driver(s)")
  T.eq("the manual action uses the shared updater and the selected channel", request, {
    "skialpine/control4-group-lighting",
    true,
    true,
  })
  env.require("lib.logging"):setLogMode("Print")
  T.contains(
    "the successful result uses normal logging",
    run({ "light_group.c4z" }),
    "Updated driver(s): light_group.c4z"
  )
  T.contains("an empty result uses normal logging", run({}), "No driver updates available")
  T.contains(
    "a failure uses normal logging",
    run(nil, "download failed"),
    "An error occurred updating drivers: download failed"
  )
end, debug.traceback)
project:done()
T.check("manual update replay completed", ok, err)

T.section("Automatic updates follow the lowest-numbered installed instance")
local autoProject = Project.new()
local follower = autoProject:load(7102, {})
local leader = autoProject:load(7101, {})
local installed = { ["7101"] = "Leader", ["7102"] = "Follower" }
local calls, messages = {}, {}

for _, instance in ipairs({ follower, leader }) do
  local auto = instance.env
  local autoUpdater = auto.require("lib.github-updater")
  local autoDeferred = auto.require("deferred")
  local log = auto.require("lib.logging")
  local getDevices = auto.C4.GetDevicesByC4iName
  function auto.C4:GetDevicesByC4iName(filename)
    return filename == self:GetDriverFileName() and installed or getDevices(self, filename)
  end
  function autoUpdater:updateAll(_repo, _filenames, includePrereleases, forceUpdate)
    calls[#calls + 1] = { auto.C4:GetDeviceID(), includePrereleases, forceUpdate }
    local reply = autoDeferred.new()
    if instance == leader then
      return reply:resolve({})
    end
    return reply:reject("download failed")
  end
  function log:info(message)
    messages[#messages + 1] = message
  end
  function log:error(message, detail)
    messages[#messages + 1] = string.format(message, detail)
  end
end

local interval = 30 * 60 * 1000
leader.env.Properties["Automatic Updates"] = "Off"
autoProject.clock.run(interval)
T.eq("automatic checks honor the leader's disabled setting", calls, {})

leader.env.Properties["Automatic Updates"] = "On"
leader.env.Properties["Update Channel"] = "Prerelease"
autoProject.clock.run(interval)
T.eq("only the leader checks the selected channel without forcing a reinstall", calls, {
  { 7101, true },
})
T.eq("the automatic no-update result is logged", messages[#messages], "No driver updates available")

leader.env.OnDriverDestroyed()
autoProject.scopes[7101] = nil
installed["7101"] = nil
autoProject.clock.run(interval)
T.eq("the remaining instance takes over on the next tick", calls[2], { 7102, false })
T.eq("an automatic failure is logged", messages[#messages], "An error occurred updating drivers: download failed")
T.eq("timer callbacks completed without errors", autoProject.clock.errors, {})
autoProject:done()
T.finish()
