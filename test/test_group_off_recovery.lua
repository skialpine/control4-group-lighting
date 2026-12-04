-- Fault injection for the shipping driver's native Off recovery path.
local Project = require("group_project_rig")
local T = require("testlib")

local GROUP = 7101
local FIXTURE = 802
local FIXTURE_PROTOCOL = FIXTURE + 1000

local function replay(case)
  T.section(case.name)
  local p = Project.new()
  local ok, err = xpcall(function()
    for id = 801, 805 do
      p:member(id, true)
    end
    local scope = p:load(GROUP, { 801, 802, 803, 804, 805 })
    local directorLog = {}
    function scope.env.C4:ErrorLog(message)
      directorLog[#directorLog + 1] = message
    end
    T.eq("driver logging is disabled", scope.env.Properties["Log Mode"], "Off")
    p.clock.run(3000)
    local group = scope.env.require("group.group")
    group.configure({ feedbackDelay = 250, keepSync = case.keepSync == true })
    scope.proxy:send("SET_LEVEL", { LEVEL = 28 })
    scope.proxy:send("SET_CLICK_RATE_DOWN", { RATE = 150 })
    p.clock.run(3000)
    if case.spacing then
      group.configure({ commandDelay = case.spacing })
    end

    local start = p.clock.now()
    local originalSend = p.send
    local originalOff, recovery
    local recoveryCount, collateralRetries = 0, 0
    local function fixtureReport(level)
      local member = p.members[FIXTURE]
      scope.env.ExecuteCommand("LIGHT_GROUP_STATE", {
        MEMBER_ID = FIXTURE,
        ONLINE = true,
        ON = level > 0,
        LEVEL = level,
        X = member.x,
        Y = member.y,
        MODE = "cct",
      })
    end
    function p:send(from, id, command, params)
      if
        id ~= FIXTURE_PROTOCOL
        and command == "LIGHT_GROUP_COMMAND"
        and params.KIND == "off"
        and tonumber(params.RATE) == 0
      then
        collateralRetries = collateralRetries + 1
      end
      if id == FIXTURE_PROTOCOL and command == "LIGHT_GROUP_COMMAND" and params.KIND == "off" then
        if not originalOff then
          originalOff = function()
            originalSend(self, from, id, command, params)
          end
          T.eq("original Off still uses the requested fade", tonumber(params.RATE), 150)
          return
        end
        recoveryCount = recoveryCount + 1
        recovery = { target = id, rate = tonumber(params.RATE) }
        if case.handoffFails then
          error("simulated corrective handoff failure\ntoken=example-secret " .. string.rep("x", 200), 0)
        end
        if case.retryLost then
          return
        end
      end
      return originalSend(self, from, id, command, params)
    end

    local function tick(ms)
      local elapsed = p.clock.now() - start
      p.clock.run(ms - elapsed)
    end
    scope.proxy:link(302, "DO_CLICK")
    if case.spacing then
      tick(case.spacing)
    end
    assert(originalOff)
    tick((case.spacing or 0) + 8)
    fixtureReport(0)
    if not case.contradiction then
      originalOff()
    end
    tick(case.lateAt or 2183)
    if case.contradiction then
      fixtureReport(28)
    end
    tick((case.lateAt or 2183) + 194)
    if case.delayed then
      originalOff()
    end
    fixtureReport(0)
    if case.newOn then
      scope.proxy:send("SET_LEVEL", { LEVEL = 60 })
    elseif case.offline then
      p:setOnline(FIXTURE, false)
    elseif case.removed then
      group.setMembers({ { id = 801, name = "Remaining fixture" } })
    end
    tick((case.lateAt or 2183) + 297)
    if case.repeatedContradiction then
      fixtureReport(28)
    end
    tick(case.finishAt or (case.lateAt or 2183) + 617)
    T.eq("corrective sends are bounded to one", recoveryCount, case.retries and 1 or 0)
    T.eq(
      "recovery sent an immediate Off to the suspect fixture, if eligible",
      recovery or false,
      case.retries and { target = FIXTURE_PROTOCOL, rate = 0 } or false
    )
    T.eq("fixture brightness after recovery", p.members[FIXTURE].level, case.level)
    T.eq("no other fixture receives a corrective Off", collateralRetries, 0)
    if case.keepSync then
      T.eq("a late nonzero report does not bring other fixtures back on", p.members[801].level, 0)
    end
    if case.directorEvents then
      local lines = table.concat(directorLog, "\n")
      for _, event in ipairs(case.directorEvents) do
        T.contains("Director records " .. event, lines, event)
      end
      T.contains("Director records the group, member and original command", lines, "group=7101 member=802 original=")
      if case.handoffFails then
        T.excludes("the Director log omits credentials from the error", lines, "example-secret")
        T.excludes("the Director log limits the length of the error", lines, string.rep("x", 160))
      end
      if case.retries and not case.retryLost and not case.handoffFails then
        T.truthy(
          "Director records the Off report after the retry",
          lines:match("event=member_report level=0 retry=%d+")
        )
      end
    elseif not case.contradiction then
      T.eq("ordinary Off leaves the Director log alone", directorLog, {})
    end
  end, debug.traceback)
  p:done()
  T.check("fault replay completed", ok, err)
end

replay({ name = "Ordinary Off with no contrary feedback", level = 0 })
replay({
  name = "Logged sequence with a dropped first Off",
  contradiction = true,
  retries = true,
  level = 0,
  directorEvents = {
    "elapsed_ms=2183 event=contradiction level=28 initial_rate_ms=150 first_off_report_ms=8",
    "event=member_report level=0 retry=-",
    "event=retry_handed_off retry=",
  },
})
replay({
  name = "Repeated contrary reports cannot send a second retry or bring the group back on",
  contradiction = true,
  retryLost = true,
  repeatedContradiction = true,
  retries = true,
  keepSync = true,
  level = 28,
  directorEvents = { "event=retry_handed_off", "event=member_report level=28 retry=" },
})
replay({
  name = "Slow successful Off with target-only feedback",
  contradiction = true,
  delayed = true,
  retries = true,
  level = 0,
})
replay({
  name = "A newer group On cancels the corrective Off",
  contradiction = true,
  newOn = true,
  level = 60,
  directorEvents = { "event=retry_skipped reason=new_level_command" },
})
replay({
  name = "A failed corrective handoff is visible in Director",
  contradiction = true,
  retries = true,
  handoffFails = true,
  level = 28,
  directorEvents = { "event=retry_handoff_failed retry=", 'error="simulated corrective handoff failure token=' },
})
replay({ name = "An offline member does not get a corrective Off", contradiction = true, offline = true, level = 28 })
replay({ name = "A removed member does not get a corrective Off", contradiction = true, removed = true, level = 28 })
replay({
  name = "A report after the recovery window does not send a retry",
  contradiction = true,
  lateAt = 4000,
  level = 28,
})
replay({
  name = "A corrective Off that expires in the command queue is discarded",
  contradiction = true,
  spacing = 1000,
  finishAt = 5500,
  level = 28,
  directorEvents = { "event=retry_skipped reason=expired" },
})
replay({
  name = "A corrective Off that expires during the feedback delay is discarded",
  contradiction = true,
  lateAt = 3250,
  level = 28,
})
T.finish()
