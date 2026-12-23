# <span style="color:#109EFF">Changelog</span>

<!--
Template for a new release entry (copy below the heading, fill in, uncomment):

## v[Version] - YYYY-MM-DD

### Added
- Added

### Fixed
- Fixed

### Changed
- Changed

### Removed
- Removed
-->

## v2026122301 - 2026-12-23

### Changed

- Changed the fixes in v2026122001-rc1 and v2026122202-rc3, listed below, from
  pre-release to stable. The driver code is the same as in v2026122202-rc3.

## v2026122202-rc3 - 2026-12-22

### Fixed

- Fixed the LED of a keypad button linked to **Scene Cycle Button Link**, which
  Control4 keypads never lit while the cycle was on a scene.
- Fixed the LEDs of keypad buttons linked to On, Toggle and Off, which did not
  follow the group on and off.
- Fixed the cycle button's LED and the current scene variables, which kept
  showing a scene after a setting or an edit of the group's lights took it out
  of the cycle.
- Fixed Dim-To-Warm staying at one white after a driver update or restart when
  **Color Temperature Mapping** was Scaled and a light's white range was
  narrower than the group's.

### Changed

- Changed the scene-changed event to also fire when a setting or an edit of the
  group's lights changes the current scene.
- Changed the shared driver template to v0.10.28.

## v2026122001-rc1 - 2026-12-20

### Fixed

- Fixed dimming under Dim-To-Warm, which replaced a color set outside Control4.
  The color now stays until the group turns on again.
- Fixed holding a button during a fade, so the group dims on from where it is
  and stops where the button is released.

### Changed

- Changed the shared driver template to v0.10.26.

## v2026121502 - 2026-12-15

### Fixed

- Fixed log messages that contain a percent sign.

### Changed

- Changed the shared driver template to v0.10.17.

## v2026121304 - 2026-12-13

### Fixed

- Fixed the white temperature shown when a light rounds the one it was sent, so
  the group keeps showing the one requested.

### Changed

- Changed the shared driver template to v0.10.14.

## v2026121302 - 2026-12-13

### Fixed

- Fixed small white temperature changes from the group's lights, which the group
  did not show.

### Changed

- Changed the Composer Settings tab to show read-only values as text.
- Changed the shared driver template to v0.10.13.

## v2026120703 - 2026-12-07

### Fixed

- Fixed a failed driver update so it leaves the installed driver file in place.
- Fixed linked keypad buttons not taking new LED colors when the group's
  configured colors changed.

### Changed

- Changed the shared driver template to v0.10.9.

### Removed

- Removed the light engine's diagnostic state from **Display Control Log**.

## v2026120701 - 2026-12-07

### Changed

- Use the stock installer and updater from shared driver template v0.10.8.
- Follow the ESPHome update pattern. The lowest-numbered Light Group checks the
  selected channel every 30 minutes when automatic updates are enabled.
- Use normal driver logging for automatic and manual update results. To see the
  result of **Update Drivers** in Composer's Lua tab, set **Log Mode** to Print
  and **Log Level** to Info.

## v2026120501 - 2026-12-05

### Fixed

- Keep late Off feedback from turning the other fixtures back on when **Keep
  Lights In Sync** is enabled. The group continues to show the reported
  mismatch.
- Let real brightness changes reach Control4 even when another fixture repeats
  an unchanged report.
- Show the result of a manual driver update in Composer even when logging is
  off.

### Changed

- Record late native Off feedback in the Director log with the fixture ID, fade
  duration, and timing of the first Off and subsequent brightness reports.
- Update to shared driver template v0.10.7.

### Removed

- Remove the automatic Off retry introduced in the prereleases.

## v2026120402 - 2026-12-04

### Changed

- Update to template v0.10.0. Declare the group's static Light V2 capabilities
  in `driver.xml` and continue to detect brightness and color support from
  members.
- Adopt the shared updater's support for larger driver files and verify that the
  open-source package stays within the update size budget.
- Build the open-source distribution by default.
- Use the template's properties card in the Composer Settings view and its
  message helper for group snapshots.

### Fixed

- Verify updater writes before replacing an installed driver package. Restore
  the most recently installed package on failure, or retain its verified backup
  if restoration also fails.

## v2026112101-beta.1 - 2026-11-21

### Changed

- List Light Group under SkiAlpine Labs in Composer.

### Fixed

- Let compatible member drivers using this shared library skip deleted groups
  when a leave message is missed. Clear the stale membership after a second
  project lookup confirms the group's absence.
- Add regression coverage for editing mixed groups, including late reports from
  removed members and transport selection when a native member rejoins.

## v2026112002-beta.1 - 2026-11-20

### Fixed

- Clear a deleted Light Group's registration from its native members and cancel
  its queued light commands. Driver reloads preserve memberships, and members
  stay registered with their other groups.

### Changed

- Update the shared driver template to v0.9.117.

## v2026112001-beta.1 - 2026-11-20

### Fixed

- Return to Default On when the selected brightness preset is deleted, even when
  another preset later reuses its ID.
- Keep Color Agent presets separate from device presets that share an ID.

### Changed

- Update the template to v0.9.116 and add its startup restore check.

## v2026111901-beta.1 - 2026-11-19

### Changed

- Update the template to v0.9.114, which now supplies the brightness fade fix
  introduced in the previous beta. Rebase the remaining local template patch.

## v2026111803-beta.1 - 2026-11-18

### Fixed

- Report the numeric brightness target throughout every fade, including fades to
  custom presets. Report the preset ID when the fade settles.
- Make the simulator's target helper read Director's displayed brightness target
  so conformance tests catch stale targets during a fade.

## v2026111802-beta.1 - 2026-11-18

### Fixed

- Report the numeric brightness target during fades to Default On, Previous On,
  and Off. This avoids the transient `65535` target reported on Control4 OS
  3.4.3. Settled notifications still identify the preset.

## v2026111801-beta.1 - 2026-11-18

### Added

- Show native member outages in Driver Status and the Settings tab.

### Fixed

- Keep the last brightness and keypad LED state when all native members go
  offline. During a partial outage, reconcile commands with reachable members.
- Preserve the last confirmed sync state and pause automatic scene matching
  during a known outage.
- Prevent failed or incomplete member reads from replacing the group’s
  brightness with stale feedback.
- Send configured keypad colors when the proxy first makes them available.
- Keep valid brightness feedback when a native member sends an out-of-range
  color temperature.

### Changed

- Update the shared Light V2 template to v0.9.113, use Composer’s supported fade
  limit of 999,999 ms, and check preprocessed Lua globals per driver package.

## v2026111504-beta.1 - 2026-11-16

### Added

- Correlated control and feedback diagnostics with millisecond timing,
  per-member send failures and a read-only light engine snapshot.
- Fresh Lua reload checks for saved settings and three independent groups using
  standard, native and mixed member transports.
- Light Group driver: groups any Light V2 lights into one light with brightness,
  color and color temperature, on modes, presets, rates, Advanced Lighting
  Scenes and On, Toggle and Off button links.
- Brightness and color tracking by average, brightest, dimmest or a selected
  light.
- Color temperature emulation for color-only lights, and mapping onto each
  light's own range.
- Light Type, Off Command and Command Delay settings.
- Display Lights, Display Control Log and Sync Lights actions.
- Settings tab with the group's lights and their states, a checkbox picker for
  the lights by room, and the driver's properties.
- Keep Lights In Sync setting, and a Test Light Commands action.
- Scene cycle: steps through the Advanced Lighting Scenes that use the group's
  lights from a Scene Cycle Button Link, programming or the Settings tab, with a
  chosen order, an optional Off step, back-and-forth and restart-after.
- Track Current Scene: the scene cycle follows the lights, so a scene activated
  any way is the current one and none is once the lights are changed.

### Fixed

- Keep missing startup levels unknown until real member feedback arrives.
- Continue sending to other members if one member's command raises an error.
- Cancel queued transport and engine work when the driver unloads.
- Skip an unchanged color command before a brightness ramp, avoiding a separate
  turn-on that can interrupt the fade. Compare each light's reported color on
  its own range, including mapped and emulated whites.
- Turning an already-on group on again restores the group's color to an off
  member as it rejoins.
- The Settings tab compares each member's color as well as its brightness, and
  shows a new color selected while the group is off.
- Preserve scene discovery with the updated Composer tab kit.

### Changed

- Extend the shared light engine's display callback to include brightness and
  full color, and use the UI kit's authenticated request helper for scene reads.
  These additions are maintained as a patch against template v0.9.109.
- Update the shared template to v0.9.109 and replace the private light model
  with the shared Light V2 engine, retaining universal Light V2 membership,
  tracking modes, color temperature mapping and emulation, and scene cycling.
- Members that confirm the template's group protocol receive brightness and
  color together. Other lights continue to use standard Light V2 commands.
- Add timed transport checks and the shared conformance suite for both member
  transports, including delayed color echoes, keypad release and member ranges.
