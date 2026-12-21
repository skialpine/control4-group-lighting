# Contributing to control4-group-lighting

## Project Structure

This project uses [Copier](https://copier.readthedocs.io/) to manage shared
infrastructure across multiple Control4 driver repositories. Shared code lives
in a template repo, the one `_src_path` in `.copier-answers.yml` names, and is
synced into each driver project.

### What's Managed by the Template

These files are owned by the template and **should not be edited directly** in
this repo. Change them in the template repo instead, then pull the change in
with `copier update`.

**Build tooling:**

- `Makefile`: build, format, docs, package, and clean targets
- `.github/workflows/build.yml`: CI build and packaging
- `.github/workflows/release.yml`: tagged GitHub releases. A release tag is
  `vYYYYMMDDRR`, the date and a two-digit revision (copier's
  `numbered_releases`), and the updater offers a release only when that number
  is higher than the installed driver's version, so number each release above
  the last; `make next-tag` prints the next one, and `make next-tag PRE=1` the
  next pre-release. An ordinary build stamps `YYYYMMDD99`, after every release
  on its date. A suffixed tag such as `v2026091801-rc1` publishes as a
  pre-release, which only drivers on the Prerelease update channel pick up.
  Title the pull request that dates the changelog `release: vYYYYMMDDRR` (case
  and the colon don't matter): `.github/workflows/label-release-pr.yml` then
  labels it `skip-release-notes`, which `.github/release.yml` leaves out of the
  generated release notes. It labels a template update the same way: a title
  like `chore: copier update to template vX.Y.Z`, or any pull request opened
  with a change to `_commit` in `.copier-answers.yml`. So keep a template update
  in a pull request of its own, or the changes riding along with it drop out of
  the notes too; if one does ride along, remove the label and it stays off.
  Adding that label by hand leaves any other pull request out of the notes too

**Common libraries (`src/lib/`):**

- `bindings.lua`: binding management
- `companions.lua`: gives each of a hub driver's bindings a companion driver,
  one at a time: the one it had, a spare, or a new one, named, shown in its own
  room and given this driver's update settings; records the devices set up, so
  each is set up once (see
  [Adding Companion Drivers](#adding-companion-drivers))
- `conditionals.lua`: conditional/programming UI management; gives each one a
  `sort_order`
- `driver-filenames.lua`: every `.c4z` the repo builds, written in by the build
- `drivercentral.lua`: the DriverCentral edition's license gate, which this
  repo's OSS-only build leaves out
- `embedded.lua`: installs the drivers a host embeds in its package, from a list
  the build writes from the `embedded_drivers` answer
- `events.lua`: event firing and management
- `http.lua`: HTTP client wrapper
- `logging.lua`: structured logging with configurable levels, the Log Level
  property's list and the drivers-common-public dumps (see
  [Log Level](#log-level))
- `lru.lua`: LRU cache utility
- `persist.lua`: persistent storage abstraction
- `proxy-capabilities.lua`: reads what `driver.xml` declares for the driver's
  proxy
- `redact.lua`: masks credentials in log lines below Ultra and in diagnostics
  reports
- `support-code.lua`: the DriverCentral edition's Support Code, which this
  repo's OSS-only build leaves out
- `update-settings.lua`: keeps Automatic Updates and Update Channel the same on
  every item of the drivers the repo builds. A driver's Reset Driver leaves both
  as they are
- `utils.lua`: general utilities (XML, device queries, table helpers, type
  coercion)
- `values.lua`: value parsing, coercion, and formatting
- `ui/`: the kit for a custom Composer tab (see
  [Custom Composer Tabs](#custom-composer-tabs))
- `light.lua` and `light/`: the Light V2 library, which a light driver is an
  adapter over (see [Writing a Light Driver](#writing-a-light-driver))
- `github-updater.lua`: GitHub Releases self-updater (OSS builds)

**Vendor libraries (`vendor/`):**

- `JSON.lua`: JSON encoder/decoder
- `deferred.lua`: promises/deferred implementation
- `drivers-common-public/`: Control4's official shared libraries
- `xml/`: XML parser (xml2lua)
- `version.lua`: semver comparison (used by github-updater)

**Tools (`tools/`):**

- `preprocess.py`: C-style `#ifdef`/`#ifndef` preprocessor for Lua, XML, and
  Markdown
- `docs.py`: documentation generation (Markdown -> HTML -> PDF, plus README) and
  the Markdown formatting `make fmt` runs
- `globals.py`: the `make check` step that fails when a build reads a global an
  `#ifdef`/`#ifndef` branch took away, such as a `local function` inside an
  `#ifdef` that shared code calls. The tests load the source with every branch
  in, so they can't see it.
- `globals.lua`: reads the globals out of each Lua file for `globals.py`
- `package.py`: packaging helpers (driver.xml stamping, zip bundling)
- `deps.py`: build preflight, checks the `.venv` against `requirements.txt`
- `gen-squishy.lua`: auto-generates squishy files from driver.c4zproj
- `check-loads.lua`: `make package` fails a driver whose squished Lua requires a
  module it doesn't bundle, which would fail on the controller at load or at
  start-up
- `github-markdown.css`: vendored stylesheet for the rendered docs
- `github-setup`: checks the GitHub repo against the standard settings and
  prints the drift; `--apply` fixes it
- `icons.py`: `make icons`, which exports the icons from the repo's Sketch file
- `support_code.py`: the DriverCentral edition's, which this repo doesn't use
- `test_globals.py`, `test_package.py`, `test_preprocess.py` and
  `test_support_code.py`: these tools' tests, which `make test` runs

**Other:**

- `.gitignore`, `LICENSE`, `CONTRIBUTING.md`
- `requirements.txt`, the build-time Python dependency list
- `test/testlib.lua`, `test/c4_fixtures.lua`, `test/c4_shim.lua`,
  `test/run_test.sh`, `test/driver_restores_probe.lua`,
  `test/values_harness.lua`, and the `test/test_*.lua` suites covering shared
  code
- `test/light_proxy_fake.lua`, `test/light_rig.lua`, `test/light_group_rig.lua`,
  `test/light_drivers.lua`, `test/light_conformance.lua`,
  `test/test_light_conformance.lua`, `test/light_contract_cases.lua` and
  `test/light_setup/`, the Light V2 conformance kit
- `.copier-answers.yml`, which Copier maintains; never edit it by hand

### What's Driver-Specific (Yours to Edit)

- `src/constants.lua`: driver-specific constants
- `drivers/*/driver.lua`: main driver logic
- `drivers/*/driver.xml`: driver XML configuration
- `drivers/*/driver.c4zproj`: driver packaging manifest
- `drivers/*/www/`: documentation and icons
- `CHANGELOG.md`, seeded by the template on first render and left alone after
  that
- Any additional `src/` modules specific to this driver
- Any additional `vendor/` libraries specific to this driver
- `test/` suites written for this driver, and the local support files they
  require (`test/c4_local.lua`, `test/<prefix>_fixtures.lua`)

`README.md` is in neither list: it is **generated**. `make build` rewrites it
from the driver's `www/documentation/index.md`, so edit the source doc, not the
README.

Start every `CHANGELOG.md` bullet with its section's word, as in "Added ...",
"Changed X to do Y", "Fixed ..." and "Removed ...". Write it as one plain
past-tense sentence about what an installer sets up, uses or sees change.

Driver docs can use GitHub's alerts: a quote whose first line is `[!NOTE]`,
`[!TIP]`, `[!IMPORTANT]`, `[!WARNING]` or `[!CAUTION]`. The README, the HTML doc
and the PDF all show them as GitHub does. The marker goes alone on its line, and
the quote must not sit inside a list or another quote; otherwise it stays a
plain quote that shows the marker.

## Updating Shared Code

Copier is only needed for this occasional sync. It is **not** a build dependency
and is intentionally not installed by `make init`, so run it without installing
anything:

```bash
uvx copier update --trust        # using uv (https://docs.astral.sh/uv/)
# or:
pipx run copier update --trust   # using pipx
```

Copier shows diffs for any files that changed and lets you resolve conflicts. It
tracks which template version you're on via the `.copier-answers.yml` file
(committed to the repo). To update every driver repo, run the same command in
each one.

## Build System

This project uses `make` for build orchestration. All tooling is Python (in a
local `.venv`) plus a few standalone binaries, with no Node/npm. A repo that
adds Node tooling of its own pins the version in `.node-version`, which nodenv
reads locally and the Build workflow sets up in CI.

### Prerequisites

- Python 3.9+ (docs, formatters, preprocess, and driverpackager)
- Git, since `make init` clones the driverpackager into `dist/`
- [LuaJIT](https://luajit.org/) (`brew install luajit`) to run
  `tools/gen-squishy.lua` and the tests
- [stylua](https://github.com/JohnnyMorganz/StyLua) (`brew install stylua`), the
  Lua formatter
- [Pango](https://gtk.org/) (`brew install pango`), WeasyPrint's PDF rendering
  engine
- `swig` and OpenSSL headers (`brew install swig openssl`), which M2Crypto
  compiles against

`make init` creates the `.venv`, installs everything in `requirements.txt`
(WeasyPrint, markdown-it-py, mdit-py-plugins, Pygments, mdformat, black, and the
driverpackager's M2Crypto + lxml), and clones the driverpackager into
`dist/driverpackager`. It is safe (and cheap) to re-run: the install is keyed on
`requirements.txt`, so a template update that adds a dependency reinstalls on
the next `make init` or `make build` rather than leaving the existing `.venv`
stale.

### Common Commands

```bash
make help          # List every pipeline step, plus init/build/fmt/clean
make init          # Install all dependencies (safe to re-run)
make check-deps    # Install if needed, then verify .venv matches requirements.txt
make build         # Full build, from clean through zip (see Build Pipeline)
make build-nodocs  # Build without generating docs
make verify        # After a build, check what CI checks after one
make test          # Run test/test_*.lua, tools/test_*.py and test/*.test.mjs
make fmt           # Format all code (Lua, Python, Markdown)
make check         # Assert formatting, docs list spacing, per-build globals, build secrets and conditional sort_order, as CI does
make clean         # Remove build artifacts and dist/ (including driverpackager)
make clean-all     # Remove everything (build artifacts, dist, deps, venv)
```

Every step in the pipeline below is also a target of its own, and `make help`
lists them all. The sub-targets those steps delegate to (`fmt-lua`, `fmt-py`,
`fmt-md`, `docs-html`, `docs-pdf`, `docs-readme`, `update-xml-version`,
`update-xml-modified`) are real targets too, but carry no `##` annotation, so
`make help` does not print them. Note that the later steps read `build/`:
`make docs` pulls in `preprocess` itself, but `make package` and `make zip` fail
on a clean tree until something has populated `build/`.

### Build Pipeline

`make build` runs these in order, starting from a cleaned `build/`:

1. **Format**: stylua (Lua), black (Python), mdformat (Markdown)
1. **Preprocess**: resolve `#ifdef`/`#ifndef` directives per distribution. In
   Markdown, where a removed directive sat between two list items, the list
   keeps its own spacing; `make check` fails on a built list spaced unevenly
1. **Generate squishy**: create squish manifests from .c4zproj files
1. **Update driver.xml**: stamp version date and modified timestamp
1. **Generate docs**: Markdown -> HTML -> PDF, plus README
1. **Package**: run driverpackager to create .c4z files
1. **Zip**: bundle the c4z and docs folders per distribution

The driver.xml step stamps today's date followed by `99` as the version unless
`DRIVER_VERSION` is set. On a tag build CI sets it to the tag's number, so the
tag must be `vYYYYMMDDRR` or `vYYYYMMDDRR-suffix` or the build fails.

A repo with no driver yet (no `drivers/*/driver.xml`) builds and verifies
nothing, and CI uploads nothing, so a new repo's first pull request goes green.

Each distribution's outputs are grouped by type under `dist/<distribution>/`:
`c4z/` (packaged drivers), `docs/` (generated PDFs) and `source/` (the squished
per-driver Lua). `<repo>.zip` sits alongside them and contains `c4z/` and
`docs/` only: `source/` is the driver's unencrypted Lua, which an encrypted
driver must not ship.

A document beside the drivers' own, such as a homeowner guide, goes in
`documentation/<name>.md` and is listed in `Makefile.local`, with its title:

```make
EXTRA_DOCS := homeowner-guide
EXTRA_DOC_TITLE_homeowner-guide := Example Homeowner Guide
```

`make docs` builds it after the preprocessor, so `#ifdef DRIVERCENTRAL` works in
it, into `docs/Example Homeowner Guide.pdf` in each distribution. The zip and
the release carry it with the drivers' PDFs. It ships in no `.c4z`.

Step 1 rewrites tracked files in place. Formatting covers `tools/*.py`, all Lua
under `drivers/`, `src/`, `test/`, `tools/` and `vendor/`, and every Markdown
file at the repo root, under `documentation/`, and under
`drivers/*/www/documentation/`, so it reformats this file, the driver docs you
author, and the generated `README.md` too. CI fails the build if it finishes
with a dirty tree, so build on a clean checkout and commit whatever the
formatter changes.

After the build CI runs `make verify`, which runs the same locally: every
distribution made a PDF (`verify-pdfs`), every `.c4z` is at `DRIVER_VERSION`
when one is given (`verify-version`; CI gives the tag's version on a tag build),
and the tree is clean (`verify-clean`).

### Distributions

The repo builds one distribution, `oss`, the open-source edition the Build
workflow builds and `release.yml` releases on GitHub. Its code paths are
selected by `#ifdef` directives on `OSS`, which it defines. An `oss` build is
packaged encrypted only when it substitutes a build secret.

The repo is under the GNU AGPL-3.0, and its copyright notices say so: each
`driver.xml`'s `<copyright>` and the first line of each driver's documentation
read `Copyright <year> <holder>. Licensed under the GNU AGPL-3.0.` The build
ships `LICENSE` at the root of every `.c4z`, and `make package` fails a package
without it or with a `<copyright>` that does not name it.

To add a DriverCentral edition beside it, an encrypted, licensed build sold on
DriverCentral, add `drivercentral` to the copier answer `distributions`
(`uvx copier update --trust --data 'distributions=[drivercentral, oss]'`).

## Writing Tests

A test is a plain Lua script in `test/`, named `test_*.lua`, run by `make test`
or `./test/run_test.sh test_something.lua`. There is one convention, and every
suite in this repo follows it.

```lua
local T = require("testlib")

T.section("What is under test")
T.eq("the name of the case", got, want)

T.finish()
```

Three shared modules, split by what they depend on:

- **`testlib.lua`** is the harness: assertions, grouping, and the pass/fail
  pipeline. Plain Lua, no Control4 in it. Always required.
- **`c4_shim.lua`** mocks the Control4 `C4:*` environment. `make test` and
  `run_test.sh` preload it, so a suite that drives driver code gets it for free.
- **`c4_fixtures.lua`** holds the reusable C4 seams built on the shim. Require
  it only when you need one.

### Assertions

Assertions accumulate rather than throw, so one run reports every failure
instead of stopping at the first. Each takes the case name first.

| Call                                     | Passes when                                           |
| ---------------------------------------- | ----------------------------------------------------- |
| `T.check(name, ok, detail)`              | `ok` is truthy; the base the others build on          |
| `T.eq(name, got, want)`                  | `got` equals `want`, comparing tables by value        |
| `T.neq(name, got, unwanted)`             | `got` differs from `unwanted`                         |
| `T.truthy(name, v)` / `T.falsy(name, v)` | `v` is / is not truthy                                |
| `T.contains(name, haystack, needle)`     | `needle` occurs in `haystack`                         |
| `T.excludes(name, haystack, needle)`     | `needle` does not occur                               |
| `T.raises(name, fn, expected)`           | `fn` throws, and the message holds `expected`         |
| `T.raisesAt(name, fn)`                   | `fn` throws with the error blamed on the calling file |

`T.excludes` is the one to reach for when the point is that a secret never
reaches the output, because it reports the offending text on failure.

Supporting calls: `T.section(name)` starts a numbered group, `T.capture(fn)`
runs `fn` with `print` collected and returns `ok, err, output`, and
`T.unload(pattern, ...)` drops matching `package.loaded` entries so the next
`require` rebuilds whatever the module caches.

### Ending a test

`T.finish()` prints the summary and sets the exit code. Do not keep your own
`pass`/`fail` counters, print your own summary, or call `os.exit` yourself.

### C4 fixtures

`c4_fixtures.lua` carries the seams that need the shim:

- `F.withShim(opts, body)` reloads the shim with luasocket forced present or
  absent and restores every global afterwards. With `{ luasocket = true }`,
  `body` gets a clock whose `advance(seconds)` moves time forward and fires
  whatever came due. Returns `ok, err`.
- `F.captureTcpClient()` swaps in a `C4:CreateTCPClient` that records every
  write and completes the connect synchronously. Read `.writes`, then
  `.restore()`.
- `F.dofileBuild(path, build)` runs a Lua file as the `"oss"` build compiles it,
  with its `#ifdef` blocks applied. A driver loaded raw runs every arm.
- `F.virtualClock(opts)` runs `C4:SetTimer` and `C4:GetTime` on a virtual clock,
  so a test plays minutes of timers at once and in a fixed order. Drive it with
  `run(ms)` and `at(ms, fn)`, read `now()` and `errors` (what a timer or promise
  callback threw), then `restore()`.
- `F.repoRoot()` is the repo's root. `F.seedProperties(xml)` sets `Properties`
  to each default a `driver.xml` declares, and `F.answerConfig(xml)` answers the
  version reads from it, so a driver loads as it does on a controller.

### Persisted values

As on a controller, a `C4:PersistSetValue` reads back only once it lands, about
50 ms after the call, and until then `C4:PersistGetValue` answers what the store
held. A delete reads back at once, and a write still waiting lands after it. A
value written encrypted reads back only with the encrypted flag, so a suite that
seeds or reads such a key passes the flag the driver does.

The shim lands a write when it moves time on: `ShimFireTimers` lands every write
made before it, `C4:ProcessTimers` each one 50 ms old by its clock, and
`ShimUpdateDriver` and `ShimRestartDirector` all of them. A suite that calls
into the driver itself calls `ShimPersistLand()` where one call ends and the
next begins, such as before a reload, and before it reads what was stored. A
suite that needs a write read back at once calls `ShimPersistLater(false)`.

### Timers and HTTP

`ShimFireTimers()` fires every pending timer at once, whatever its delay. Given
`SetTimer` names, as in `ShimFireTimers("UpdateCheck")`, it fires only those, so
any other timer stays armed and the checks after it still see trace output.

`C4:url()` starts a transfer that never answers, as to a host that is not there,
and the driver's model and version read as `Example Driver` and `1`, so a
request's User-Agent builds. A suite that needs an answer replaces `C4.url`.

### Driver-local test support

Support code specific to this driver stays in this repo. Two files mirror the
shared pair above, split by what the code is *about*:

- **`test/c4_local.lua`** for environment seams: a `C4:*` method, or a bare
  global the driver code calls, that the shim does not provide. Reach for this
  instead of adding to `c4_shim.lua`, which the template owns, so anything local
  in there becomes merge surface on every `copier update`.
- **`test/<prefix>_fixtures.lua`** for domain fixtures: mocks shaped like this
  driver's own protocol or API, parallel to `c4_fixtures.lua`. Use a short
  prefix taken from the driver name.

Both `require("c4_shim")` and build on the C4 environment rather than replacing
it. Neither runner needs telling about them: `make test` collects only
`test_*.lua`, and both put `test/` on `LUA_PATH`, so `require("c4_local")`
resolves on its own.

Promote either one into the template only once a second driver needs it.

### Library restores

A library a driver owes a call at start names, in its `RESTORE` field, that call
and the init it belongs in. `lib.values` and `lib.bindings` want
`restoreValues()` and `restoreBindings()` in `OnDriverInit`, `lib.events` wants
`restoreEvents()` in `OnDriverLateInit`, and `lib.companions` and `lib.embedded`
want `begin(known)` and `install()` there too.

`test/test_driver_restores.lua` holds every driver to them. For each
`drivers/*/driver.lua`, `test/driver_restores_probe.lua` loads the OSS build in
a fresh process and runs `OnDriverInit`, then `OnDriverLateInit`. A driver fails
when its code loads one of these libraries and doesn't call its restore in that
init. A driver that loads none owes none. A new library that keeps saved state
declares its own `RESTORE`, and the test covers it with no list to update.

## Adding Companion Drivers

A hub driver gives each device it finds a companion driver with
`lib.companions`. Each need names the binding, the companion's driver file and
consumer binding, its class and name, and a `key`: a string naming the device or
part it is for, the same at every start and different for each need.

- `companions:setupNew(needs)` is what the driver runs by itself, once a device
  list is complete. It sets up only the needs whose key isn't recorded yet, so a
  device gets a companion once. A companion the integrator deletes is not added
  again by itself.
- `companions:setup(needs)` is the driver's action: every need gets a companion,
  and a binding that has one is left alone.
- Each need whose binding a run keeps or binds is recorded, by either. One that
  failed, whose file is missing, or that `wanted` turned down, is not, so the
  next `setupNew` tries it again. A companion whose add answered after setup
  gave up on it is recorded by the next run, which finds it kept.
- Neither runs while another setup does: the second is rejected.

Every driver that loads `lib.companions` calls `companions:begin(known)` at
every start, from `OnDriverLateInit`, before any other call to it. The library
restores test fails a driver that never calls it, and `setupNew` is rejected
until it has run. Only the first call does anything, and only it starts the
record: until then nothing is recorded. It records `known`, the keys of the
devices the item already has, read from what persists, such as its bindings or a
record the driver kept itself, never from the network. An item updated from a
version with no record has its devices set up already, by hand or not at all,
and so an update adds nothing. A new item has no devices yet and records none. A
reboot, a restored project or a file replaced in Composer finds the record kept,
so none of them adds anything either.

```lua
function OnDriverLateInit()
  companions:begin(knownDeviceKeys())
end
```

- `companions:markDone(keys)` records devices with no need, such as one whose
  companion another driver has.
- `companions:forget(keys)` lets `setupNew` set devices up again, as when a
  device's connection goes and comes back. A device forgotten while a setup runs
  stays forgotten when it ends, as with `forgetAll` and `reset`.
- `companions:forgetAll()`, for another device in the same item, forgets every
  device but not the companions, so one left bound to nothing is bound again.
- `companions.roomNamed(name)` gives the room a device's name names, as "Master
  Bathroom" for "Master Bathroom Floor", by whole words, for a need's `room`. It
  answers nil when no room's name is in it, and the need goes in the driver's
  own room.
- `companions:markGone(gone, suffix)` renames the companion on each binding
  whose device is gone, with `suffix` added, so the integrator can find it and
  delete it, and takes the suffix off one whose device is back.
- `companions:reset()`, for Reset Driver, which deletes the bindings, forgets
  both and ends a setup under way, which resolves with `stopped`. A setup can
  start straight after, and runs again for every device. A companion whose add
  was under way at the reset stays in the project bound to nothing, for a later
  setup's spares or the integrator to delete.

## Writing a Light Driver

`src/lib/light.lua` owns the Light V2 proxy and the Button Links: their commands
and notifications, presets, on modes, Dim-To-Warm, scenes, fades, and what the
proxy is told. `src/lib/light/types.lua` is the contract: what a driver gives
the library and what it gets back. A light driver gives it four things:

- A profile, once: what `driver.xml` can't hold. That is the API, the proxy
  binding, the Button Link bindings, whether the light is known, and, for a
  light that is not known, its color and color temperature. `driver.xml`
  declares every other light capability itself, as it ships.
- An adapter with `send`, `refresh` and `show`: it puts each command on its
  transport, asks the device for its whole state, and mirrors what the proxy
  shows on a device page.
- `light:declare(device)` on each connection, before its first report: what this
  device can do, how it fades, and how its reports behave.
- `light:report(report)` for every device state, and `light:lost()` when the
  connection goes.

`Light.new(adapter, profile)` runs once, at the driver chunk's top level.
`light:start()` runs in `OnDriverLateInit`, and `light:reset()` from Reset
Driver.

The library reads `driver.xml`'s capabilities from its proxy the first time it
needs them, and holds them to its checks: each capability the light needs must
be there with its value, and a wrong one is logged. The conformance run below
loads every light `driver.xml` through the same checks, so a bad edit fails
`make test`.

`test/test_light_conformance.lua` proves each light driver over the repo's own
`test/light_rigs.lua`, written to the rig interface in `test/light_rig.lua`.
Each rig loads its driver as it ships and fakes only its transport, and the
cases in `test/light_conformance.lua` judge what a fake proxy
(`test/light_proxy_fake.lua`) is told and where the device ends. A light group
driver's rig is `test/light_group_rig.lua`'s `rig(name, property)`: two fake
member lights behind the group as it ships. A repo with no light driver and no
rigs passes with a note.

`test/light_contract_cases.lua` holds named scenarios with the exact commands
the library sends an adapter for each. An adapter's own wire test feeds those
commands to its `send` and checks what goes on the wire.

The library, its kit and its cases are the template's: a change to them goes to
the template, where its own tests and fuzzer run, and reaches each repo at its
next `copier update`.

### Tools tests

`make test` also runs each `tools/test_*.py` with `python3`. These test the
Python tools in `tools/` with the standard library's `unittest` and need no
`.venv`.

### Page tests

A repo whose pages have JavaScript of their own can test it with Node's
`node:test`, in `test/*.test.mjs` files. `make test` runs them all with
`node --test` after the Lua and tools tests, and a repo with any of them pins
its Node version in `.node-version`. The Build workflow sets up that version
before `make test`.

## Preprocessor Directives

The `tools/preprocess.py` script supports C-style conditional compilation. It
walks every file in the build tree and matches four comment styles: Lua (`--#`),
XML and Markdown (`<!-- # -->`), C and JavaScript (`// #`), and bare `#`
directives with no comment prefix.

```lua
--#ifdef OSS
DRIVER_GITHUB_REPO = "skialpine/control4-group-lighting"
--#endif
```

```xml
<!-- #ifdef OSS -->
<description>Updates from GitHub Releases.</description>
<!-- #endif -->
```

It also resolves `<!-- #embed-changelog -->`, which splices `CHANGELOG.md` into
the generated documentation, and `<!-- #embed <path> -->`, which splices the
file at `<path>`, relative to the file holding the directive. Both run as a
pre-pass, so directives inside the spliced text are still honored. A missing
`<path>`, or an `#embed` inside an embedded file, fails the build.

### Variant Expansion

Drivers can define variants via a `variants.json` file. The preprocessor expands
these into multiple driver directories with substituted values, generating one
.c4z per variant combination. Variants can be listed flat or given as
`dimensions`, in which case the cross-product is expanded.

Substitute a variant value with `__NAME__`, or with `%%NAME%%` in Markdown,
where `__NAME__` would render as bold instead.

In any Lua file, `-- #driver-filenames` emits one `"<name>.c4z",` line per
driver the build packages, variants included, `<name>` being the `<Driver name>`
its `driver.c4zproj` gives in that build, so a list of the repo's drivers never
goes stale. `lib/driver-filenames.lua` holds the repo's list that way, for the
GitHub updater and `lib/update-settings.lua`. `-- #embedded-drivers` emits one
`["<host>.c4z"] = { "<driver>.c4z", ... },` line per host in the
`embedded_drivers` answer, under the same names, for `lib/embedded.lua`.

`readme_driver_slug` may name a generated variant, e.g. `<driver>_<suffix>`.
`make build` takes the README and its images from the build output, where only
the generated variants exist.

### Build Secrets

Values that must not live in the repository, such as a cloud API's OAuth client
secret, are substituted into the build tree at preprocess time. Each one is a
`__NAME__` placeholder in source (`%%NAME%%` in Markdown), the same syntax as a
variant value:

```lua
API_CLIENT_SECRET = "__EXAMPLE_CLIENT_SECRET__"
```

`.env.default`, committed at the repository root, declares every name, one
`NAME=` line each, with a comment saying what it is and where to get it. A repo
without it has no build secrets. `tools/preprocess.py` reads only the declared
names, and takes each value from, in order:

1. the process environment
1. `.env`, gitignored: for a local build, `cp .env.default .env` and fill it in
1. on macOS, the login Keychain: a generic password with the service
   `control4-driver-build` and the name as its account, so no file holds it

To put one in the Keychain (`-w` last, with no value, prompts for it and keeps
it out of shell history):

```bash
security add-generic-password -s control4-driver-build -a NAME -w
```

In CI, the Build workflow passes `make build` each build secret by name from the
repository's GitHub Actions secrets (add each name under Settings > Secrets and
variables > Actions), so `make build` and the tools it runs never see any other
secret. They are the names in the copier answer `extra_build_secrets`
(`uvx copier update --trust --data extra_build_secrets="NAME OTHER"`), and
`make check` fails when `.env.default` and the workflow disagree. Each value is
a single line.

A name with no value builds as an empty string with a warning, so a pull request
from a fork, which gets no secrets, still builds. A Dependabot pull request gets
none either, whoever pushes to it. A tag build sets `REQUIRE_SECRETS`, and a
missing value fails it when the distribution it builds holds that name's
placeholder, so a release never ships without the secrets its code reads. The
build log says only whether each name was set.

When a build substitutes any placeholder, every driver in it is packaged
encrypted (`encryption="2"` on its `<script>`, set in the build copy of
`driver.xml`), and `make package` deletes the plain-text squished Lua in
`dist/<build>/source`, so neither the `.c4z` nor a CI artifact carries the value
in the clear. Only `build/` keeps it, and that is gitignored and never uploaded.
Keep placeholders out of documentation, since a PDF is not encrypted.

### Log Level

Every driver has the same Log Level property, offering `0 - Fatal` to
`6 - Ultra`. The property is a `DYNAMIC_LIST` with no items, and the logger
fills its list:

```xml
<property>
  <name>Log Level</name>
  <type>DYNAMIC_LIST</type>
  <default>3 - Info</default>
</property>
```

It can't be a `LIST`: Composer takes no `LIST` value that `driver.xml` doesn't
list, so a level added at runtime would show and not stick. Its handler hands
the value to the logger:

```lua
function OPC.Log_Level(propertyValue)
  log:trace("OPC.Log_Level('%s')", propertyValue)
  log:setLogLevel(propertyValue)
end
```

`log:setLogLevel` sets the level and sends the property its list. At Ultra with
Print on it also turns on drivers-common-public's own dumps (`DEBUGPRINT`,
`DEBUG_TIMER`, `DEBUG_RFN`, `DEBUG_URL`, `DEBUG_WEBSOCKET`), which print whole
HTTP requests and websocket frames, logins included, and turns them off
otherwise. Nothing else sets them. A page that sets Log Level offers
`log:getLogLevelNames()`.

Below Ultra, a log line of ours masks credentials through `redact.forLog`, as
`lib.http`'s request line does. At Ultra it prints them as they are, as the
dumps do. Anything that leaves the controller masks through `redact.value` at
every level. What `SendSecretToDevice` and `SendSecretToProxy` send stays out of
the log at every level.

### Custom Composer Tabs

`src/lib/ui/` holds everything a driver's custom Composer tab shares with the
others, so a page keeps only its own views and its driver only its own commands:

- `style.css`: the house look, from the tab bar and cards to form fields,
  tables, chips, the segmented switch and a list beside its editor, and a set of
  `.kit-*` widgets and layout helpers to use as needed, as with a CSS framework:
  states, tags, counts, a form grid, a switch, popovers and more
- `page.js`: the page's link to its driver, the live-link and demo banners, the
  tabs, the properties card and demo mode
- `variables.js` and `variables.css`: the variable browser, with
  `lib.ui.devices` on the driver's side
- `collapse.js`, `menu.js`, `combobox.js`, `color.js` and `pickgrid.js`, each
  with its stylesheet: groups that fold with Expand all, a button with a menu, a
  searchable dropdown, a color picker, and a picture grid with a drop zone
- `lib.ui.page`, `lib.ui.page-params` and `lib.ui.tab-properties`: the driver's
  side of the link and the properties card

Each file's header comment lists what it offers. A page embeds the stylesheets
in its `<style>` and the scripts in its `<script>`, the kit's first, then adds
its own:

```html
<style>
<!-- #embed ../../../../src/lib/ui/style.css -->
</style>
<div class="nav">
  <div class="nav-tab active" data-panel="status">Status</div>
</div>
<div class="panel active" id="panel-status">
  <div class="card"><h3>Status</h3><div id="status"></div></div>
  <div class="card" hidden><h3>Properties</h3><div id="props"></div></div>
</div>
<script>
<!-- #embed ../../../../src/lib/ui/page.js -->
function showStatus(status) {
  document.getElementById("status").textContent = status.text;
}
Kit.initTabs(null, { hash: true });
Kit.initPropertiesCard(document.getElementById("props"));
// Outside Composer, this stands in for the driver.
Kit.demoMode(function (command) {
  if (command === "_GET_STATUS") Kit.deliver("STATUS", { text: "Connected" });
});
Kit.connectDriver({
  handlers: { STATUS: showStatus },
  onConnect: function () { Kit.sendCommand("_GET_STATUS"); },
});
</script>
```

and its driver answers:

```lua
local page = require("lib.ui.page")
local pageParams = require("lib.ui.page-params")
require("lib.ui.tab-properties"):serve()

function UIR._GET_STATUS()
  page.send("STATUS", { text = Properties["Driver Status"] })
end

function UIR._SET_MODE(tParams)
  local params = pageParams(tParams)
  -- params.mode is what the page sent
end
```

A page restyles nothing the kit styles: `test/test_ui.lua` fails one that does,
so a better look goes into the kit for every tab.

The build splices the files in, so each `.c4z` ships one self-contained page;
open the built page in `build/<distribution>/drivers/<name>/www/html/` to see
it. Opened outside Composer, the page shows the demo banner and the data its
`Kit.demoMode` answer gives, which is what the documentation's screenshots are
taken from. Opened with a controller address but no token, an OSS build logs in
through the dev proxy's saved login (`tools/dev/c4proxy.py` where a repo has
one), so a live check needs nothing typed; the DriverCentral build has no such
login.
