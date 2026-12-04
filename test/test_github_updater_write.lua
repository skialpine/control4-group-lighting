-- Tests that updateAll writes nothing until every .c4z has downloaded, and reads
-- back each one it writes. The vendored FileWrite returns nothing, so a write that
-- failed was still sent to Director to install. Also that each download takes
-- the http library's streaming path, since the controller's plain transfer fails
-- on a body past 4 MiB.
--
-- Run from the driver root:
--   make test
-- or:
--   ./test/run_test.sh test_github_updater_write.lua

local T = require("testlib")
local F = require("c4_fixtures")

local updater = require("lib.github-updater")
require("drivers-common-public.global.lib")
JSON = require("JSON")
local deferred = require("deferred")
local semver = require("version")
local http = require("lib.http")

local RUNNING = C4:GetDriverFileName()
local INSTALLED = "installed payload"
local RELEASE = "release payload"
local NEXT_RELEASE = "next release payload"

C4.GetDevicesByC4iName = function()
  return { 1 }
end
GetDriverVersion = function()
  return "1.0.0"
end
updater.getLatestRelease = function()
  return deferred.new():resolve({
    version = semver("2.0.0"),
    assets = { { name = RUNNING, browser_download_url = "https://example.invalid/self" } },
  })
end
local downloadOptions
local downloaded = RELEASE
http.get = function(_, _, _, options)
  downloadOptions = options
  return deferred.new():resolve({ body = downloaded })
end

local root = ShimFiles("C4Z_ROOT")
root[RUNNING] = INSTALLED
local realFileWrite = C4.FileWrite

--- Run updateAll over the installed drivers and report what it did.
local function update(filenames)
  local tcp = F.captureTcpClient()
  local result = {}
  updater:updateAll("example-org/example", filenames, false, false):next(function(updated)
    result.updated = updated
  end, function(err)
    result.err = err
  end)
  tcp.restore()
  result.sent = #tcp.writes
  return result
end

T.section("a write that reads back is sent to Director")
local result = update({ RUNNING })
T.eq("updateAll resolves with the driver", result.updated, { RUNNING })
T.eq("it is sent to Director", result.sent, 1)
T.eq("the release is on disk", root[RUNNING], RELEASE)

T.section("a download takes the streaming path")
T.truthy(
  "it sets maxBytes, well past the plain transfer's 4 MiB",
  tonumber(Select(downloadOptions, "maxBytes") or 0) >= 16 * 1024 * 1024
)

T.section("persistent write failure leaves the installed archive intact")
root[RUNNING] = INSTALLED
C4.FileWrite = function()
  return -1
end
result = update({ RUNNING })
T.truthy("updateAll rejects", result.err)
T.eq("nothing is sent to Director", result.sent, 0)
T.eq("the installed file is intact", root[RUNNING], INSTALLED)
T.eq("the failed staging file is removed", root[RUNNING .. ".pending"], nil)

T.section("a failed backup stops the update before replacing the installed archive")
C4.FileWrite = function(self, fh, count, data)
  if data == INSTALLED then
    return -1
  end
  return realFileWrite(self, fh, count, data)
end
result = update({ RUNNING })
T.truthy("updateAll rejects", result.err)
T.eq("nothing is sent to Director", result.sent, 0)
T.eq("the installed file is intact", root[RUNNING], INSTALLED)
T.eq("the failed backup is removed", root[RUNNING .. ".previous"], nil)

T.section("a short write to the installed archive is rolled back")
local releaseWrites = 0
C4.FileWrite = function(self, fh, count, data)
  if data == RELEASE then
    releaseWrites = releaseWrites + 1
    if releaseWrites == 2 then
      return realFileWrite(self, fh, 3, data)
    end
  end
  return realFileWrite(self, fh, count, data)
end
result = update({ RUNNING })
T.truthy("updateAll rejects", result.err)
T.eq("nothing is sent to Director", result.sent, 0)
T.eq("the installed file is put back", root[RUNNING], INSTALLED)
T.eq("the backup is removed after verified rollback", root[RUNNING .. ".previous"], nil)

T.section("a failed rollback keeps the backup available for retry")
local writes = 0
C4.FileWrite = function(self, fh, count, data)
  writes = writes + 1
  if writes >= 3 then
    error("controller cannot write to the installed path")
  end
  return realFileWrite(self, fh, count, data)
end
result = update({ RUNNING })
local retained = "could not restore " .. RUNNING .. "; the previous package is saved as " .. RUNNING .. ".previous"
T.eq("the refusal identifies the retained file", result.err, retained)
T.eq("nothing is sent to Director", result.sent, 0)
T.eq("the previous archive is still recoverable", root[RUNNING .. ".previous"], INSTALLED)

C4.FileWrite = function()
  return -1
end
result = update({ RUNNING })
T.eq("a further failure still names the verified backup", result.err, retained)
T.eq("the retry keeps the original backup", root[RUNNING .. ".previous"], INSTALLED)
C4.FileWrite = realFileWrite
result = update({ RUNNING })
T.eq("a healthy retry installs the release", root[RUNNING], RELEASE)
T.eq("the backup is removed after verified replacement", root[RUNNING .. ".previous"], nil)
T.eq("it is sent to Director", result.sent, 1)

local function leaveCompletedBackup()
  root[RUNNING] = INSTALLED
  local delete = C4.FileDelete
  C4.FileDelete = function(self, name)
    if name == RUNNING .. ".previous" then
      return false
    end
    return delete(self, name)
  end
  local applied = update({ RUNNING })
  C4.FileDelete = delete
  T.eq("the replacement is sent to Director", applied.sent, 1)
  T.eq("the live archive was replaced", root[RUNNING], RELEASE)
  T.eq("cleanup left the original backup", root[RUNNING .. ".previous"], INSTALLED)
  T.eq("the staged bytes still identify the completed replacement", root[RUNNING .. ".pending"], RELEASE)
end

T.section("a same-release retry clears a backup left by a completed replacement")
leaveCompletedBackup()
result = update({ RUNNING })
T.eq("the installed archive stays in place", root[RUNNING], RELEASE)
T.eq("the stale backup is removed", root[RUNNING .. ".previous"], nil)
T.eq("the completed replacement's stage is also removed", root[RUNNING .. ".pending"], nil)
T.eq("Director is still asked to use the archive", result.sent, 1)

T.section("a later failed replacement restores the immediately previous release")
leaveCompletedBackup()
downloaded = NEXT_RELEASE
releaseWrites = 0
C4.FileWrite = function(self, fh, count, data)
  if data == NEXT_RELEASE then
    releaseWrites = releaseWrites + 1
    if releaseWrites == 2 then
      return -1
    end
  end
  return realFileWrite(self, fh, count, data)
end
result = update({ RUNNING })
C4.FileWrite = realFileWrite
T.truthy("the subsequent update is refused", result.err)
T.eq("the subsequent update is not sent to Director", result.sent, 0)
T.eq("rollback restores the most recently installed release", root[RUNNING], RELEASE)
T.eq("verified rollback removes the backup", root[RUNNING .. ".previous"], nil)

T.section("a failed download writes nothing")
root[RUNNING] = INSTALLED
local COMPANION = "example_companion.c4z"
updater.getLatestRelease = function()
  return deferred.new():resolve({
    version = semver("2.0.0"),
    assets = {
      { name = RUNNING, browser_download_url = "https://example.invalid/self" },
      { name = COMPANION, browser_download_url = "https://example.invalid/companion" },
    },
  })
end
http.get = function(_, url)
  if url:find("companion", 1, true) then
    return deferred.new():reject({ error = "timeout" })
  end
  return deferred.new():resolve({ body = RELEASE })
end
result = update({ RUNNING, COMPANION })
T.truthy("updateAll rejects", result.err)
T.eq("nothing is sent to Director", result.sent, 0)
T.eq("the driver that did download is not written", root[RUNNING], INSTALLED)

T.finish()
