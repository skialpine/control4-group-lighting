-- Simulation of a one-shot recovery after contradictory Off feedback. The policy runs only in this test.
local Project = require("group_project_rig")
local T = require("testlib")

local GROUP = 7101
local FIXTURE = 802
local FIXTURE_PROTOCOL = FIXTURE + 1000
local OBSERVATION_MS = 3000 -- Covers the observed report received 2183 ms after dispatch.
local SETTLE_MS = 250

local function replay(case)
  T.section(case.name)
  local p = Project.new()
  local ok, err = xpcall(function()
    for id = 801, 805 do
      p:member(id, true)
    end
    local scope = p:load(GROUP, { 801, 802, 803, 804, 805 })
    p.clock.run(3000)
    scope.proxy:send("SET_LEVEL", { LEVEL = 28 })
    scope.proxy:send("SET_CLICK_RATE_DOWN", { RATE = 150 })
    p.clock.run(3000)

    local start = p.clock.now()
    local originalSend = p.send
    local originalOff, recovery
    local recoveryCount = 0
    local commandGeneration = 0
    local recoveredGeneration
    local evidence
    local recoveryStatus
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
      local elapsed = p.clock.now() - start
      if
        elapsed >= 150 + SETTLE_MS
        and elapsed <= OBSERVATION_MS
        and level > 0
        and not evidence
        and recoveredGeneration ~= commandGeneration
      then
        evidence = { generation = commandGeneration, checkAt = elapsed + SETTLE_MS }
        recoveryStatus = "unverified"
      end
    end
    function p:send(from, id, command, params)
      if id == FIXTURE_PROTOCOL and command == "LIGHT_GROUP_COMMAND" and params.KIND == "off" then
        if not originalOff then
          originalOff = function()
            originalSend(self, from, id, command, params)
          end
          T.eq("original Off still uses the requested fade", tonumber(params.RATE), 150)
          return
        end
        recoveryCount = recoveryCount + 1
        recovery = { target = id, rate = params.RATE }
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
    local function checkForRecovery()
      if not evidence or p.clock.now() - start < evidence.checkAt then
        return
      end
      local candidate = evidence
      evidence = nil
      if candidate.generation ~= commandGeneration then
        recoveryStatus = "superseded"
        return
      end
      if case.physicalRead and p.members[FIXTURE].level == 0 then
        recoveryStatus = "verified"
        return
      end
      -- Deliberately keep the positive report as evidence after an unqualified Off echo.
      -- This is a one-shot reassertion, not a confirmation of the relay state.
      recoveredGeneration = candidate.generation
      p:send(GROUP, FIXTURE_PROTOCOL, "LIGHT_GROUP_COMMAND", { GROUP_ID = GROUP, KIND = "off", LEVEL = 0, RATE = 0 })
      recoveryStatus = "retried; unverified"
    end

    commandGeneration = commandGeneration + 1
    scope.proxy:link(302, "DO_CLICK")
    assert(originalOff)
    tick(8)
    fixtureReport(0)
    if not case.contradiction then
      originalOff()
    end
    tick(2183)
    if case.contradiction then
      fixtureReport(28)
    end
    tick(2377)
    if case.delayed then
      originalOff()
    end
    fixtureReport(0)
    if case.newOn then
      commandGeneration = commandGeneration + 1
      scope.proxy:send("SET_LEVEL", { LEVEL = 60 })
    elseif case.memberOn then
      -- A standalone switch on the fixture may not reach the group as a new group intent.
      p.members[FIXTURE].level = 60
    end
    tick(2433)
    checkForRecovery()
    tick(2480)
    if case.repeatedContradiction then
      fixtureReport(28)
    end
    tick(2800)
    checkForRecovery()
    T.eq("corrective sends are bounded to one", recoveryCount, case.retries and 1 or 0)
    T.eq(
      "recovery sent an immediate Off to the suspect fixture, if eligible",
      recovery or false,
      case.retries and { target = FIXTURE_PROTOCOL, rate = 0 } or false
    )
    T.eq("fixture brightness after recovery", p.members[FIXTURE].level, case.level)
    T.eq("verification status", recoveryStatus or "no contradiction", case.status)
  end, debug.traceback)
  p:done()
  T.check("fault replay completed", ok, err)
end

replay({ name = "Ordinary Off with no contrary feedback", level = 0, status = "no contradiction" })
replay({
  name = "Logged sequence with a dropped first Off",
  contradiction = true,
  retries = true,
  level = 0,
  status = "retried; unverified",
})
replay({
  name = "Repeated contrary reports cannot send a second retry",
  contradiction = true,
  retryLost = true,
  repeatedContradiction = true,
  retries = true,
  level = 28,
  status = "retried; unverified",
})
replay({
  name = "Same sequence with slow successful Off and independent confirmation",
  contradiction = true,
  delayed = true,
  physicalRead = true,
  level = 0,
  status = "verified",
})
replay({
  name = "Same sequence with slow successful Off and target-only feedback",
  contradiction = true,
  delayed = true,
  retries = true,
  level = 0,
  status = "retried; unverified",
})
replay({
  name = "A newer group On cancels the corrective Off",
  contradiction = true,
  newOn = true,
  level = 60,
  status = "superseded",
})
replay({
  name = "An invisible manual member On can be overridden by a blind retry",
  contradiction = true,
  memberOn = true,
  retries = true,
  level = 0,
  status = "retried; unverified",
})
T.finish()
