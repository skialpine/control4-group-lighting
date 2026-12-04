local Project = require("group_project_rig")
local T = require("testlib")

T.section("Manual update reports its outcome with Log Mode Off")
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

  T.contains("a handoff says where to verify the new version", run({ "light_group.c4z" }), "Check Driver Version")
  T.eq("the manual action uses the shared updater and the selected channel", request, {
    "skialpine/control4-group-lighting",
    true,
    true,
  })
  T.contains("an empty result is explained", run({}), "No driver update available on the selected channel.")
  local failure = run(nil, "could not download asset token=example-secret")
  T.contains("a failure is visible", failure, "Driver update failed: could not download asset")
  T.excludes("credentials are removed from the failure", failure, "example-secret")
end, debug.traceback)
project:done()
T.check("manual update replay completed", ok, err)
T.finish()
