-- Replay native brightness reports observed after the wall paddle requested On.
local Project = require("group_project_rig")
local T = require("testlib")

local GROUP, FIXTURE, OTHER = 7101, 802, 801

local function replay(name, options)
  T.section(name)
  local project = Project.new()
  local ok, err = xpcall(function()
    project:member(OTHER, true)
    project:member(FIXTURE, true)
    local scope = project:load(GROUP, { OTHER, FIXTURE })
    local directorLog = {}
    function scope.env.C4:ErrorLog(message)
      directorLog[#directorLog + 1] = message
    end
    T.eq("driver logging is disabled", scope.env.Properties["Log Mode"], "Off")
    project.clock.run(3000)
    local group = scope.env.require("group.group")
    group.configure({ feedbackDelay = options.feedbackDelay or 250, keepSync = options.keepSync ~= false })
    scope.proxy:send("SET_CLICK_RATE_UP", { RATE = 150 })
    if options.otherOn then
      project.members[OTHER].level = 100
      project:setOnline(OTHER, true)
      project.clock.run(1000)
      T.eq("the group is already on with one fixture off", group.status().on, 1)
    end
    local start = project.clock.now()
    local function tick(elapsed)
      project.clock.run(start + elapsed - project.clock.now())
    end
    local function report(level)
      project.members[FIXTURE].level = level
      project:setOnline(FIXTURE, true)
    end
    local send = project.send
    local firstOn, sendsToOther, retries = nil, 0, {}
    function project:send(from, destination, command, params)
      if command == "LIGHT_GROUP_COMMAND" and params.KIND == "level" then
        if destination == OTHER + 1000 then
          sendsToOther = sendsToOther + 1
        elseif destination == FIXTURE + 1000 then
          if not firstOn then
            firstOn = params
            return
          end
          retries[#retries + 1] = {
            level = tonumber(params.LEVEL),
            rate = tonumber(params.RATE),
            color = params.X,
            at = project.clock.now() - start,
          }
          if options.dropRetry then
            return
          end
        end
      end
      return send(self, from, destination, command, params)
    end

    scope.proxy:link(300, "DO_CLICK")
    T.eq("wall paddle requests the original 150 ms fade", tonumber(firstOn.RATE), 150)
    local target = tonumber(firstOn.LEVEL)
    T.eq("the requested On target is 100 percent", target, 100)
    tick(19)
    report(options.firstReport or target)
    tick(1059)
    if not options.normalOn then
      report(options.lateReport or 54)
    end
    if options.recoveryReport then
      tick(1150)
      report(target)
    elseif options.newOff then
      tick(1150)
      scope.proxy:link(302, "DO_CLICK")
    elseif options.memberOff then
      tick(1150)
      report(0)
    end
    if options.dropRetry then
      tick(1600)
      report(54)
      tick(1950)
      report(55)
    end
    tick(2600)

    T.eq("only the lagging fixture can receive one immediate retry", retries, options.expectedRetries or {})
    T.eq("the other fixture receives the expected level commands", sendsToOther, options.otherSends or 1)
    T.eq("the light ends at the expected level", project.members[FIXTURE].level, options.finalLevel or target)
    T.eq("group reports its resulting sync state", group.status().inSync, not options.outOfSync)
    if options.otherLevel then
      T.eq("the other fixture reflects the expected sync policy", project.members[OTHER].level, options.otherLevel)
    end
    local log = table.concat(directorLog, "\n")
    if #retries > 0 then
      T.contains("Director records the correction while debug mode is Off", log, "[Light Group On Recovery]")
      T.contains(
        "the anomaly records observed and requested levels",
        log,
        "event=contradiction level=54 initial_rate_ms=150 target=100"
      )
      T.contains("Director distinguishes the retry handoff", log, "event=retry_handed_off")
    else
      T.eq("resolved and superseded reports leave Director quiet", log, "")
    end
  end, debug.traceback)
  project:done()
  T.check("fault replay completed", ok, err)
end

replay("Ordinary On requires no retry", { normalOn = true })
replay("Late partial On persists", { expectedRetries = { { level = 100, rate = 0, at = 1309 } } })
replay("An off member can recover when the rest of the group is already on", {
  otherOn = true,
  keepSync = false,
  expectedRetries = { { level = 100, rate = 0, at = 1309 } },
})
replay("Late full brightness arrives before the retry", { recoveryReport = true })
replay("A newer wall Off cancels pending On recovery", { newOff = true, finalLevel = 0 })
replay("A fixture limited to 70 percent reports no contradiction", {
  firstReport = 70,
  normalOn = true,
  finalLevel = 70,
  outOfSync = true,
})
replay("An individual level change without a target echo still follows the sync policy", {
  firstReport = 70,
  finalLevel = 54,
  otherLevel = 54,
  otherSends = 2,
})
replay("A fixture's own Off is preserved after the On target echo", {
  lateReport = 0,
  keepSync = false,
  finalLevel = 0,
  otherLevel = 100,
  outOfSync = true,
})
replay("A fixture's own Off cancels a pending retry and propagates with Keep Lights In Sync", {
  memberOff = true,
  finalLevel = 0,
  otherLevel = 0,
})
replay("Early contradiction waits for the configured settling delay", {
  feedbackDelay = 1500,
  expectedRetries = { { level = 100, rate = 0, at = 1650 } },
})
replay("A dropped retry does not send a loop or claim sync", {
  dropRetry = true,
  outOfSync = true,
  finalLevel = 55,
  expectedRetries = { { level = 100, rate = 0, at = 1309 } },
})

T.finish()
