<!-- Copyright 2026 the control4-group-lighting contributors. Licensed under the GNU AGPL-3.0. -->

# <span style="color:#109EFF">Light Group</span>

______________________________________________________________________

# <span style="color:#109EFF">Overview</span>

Light Group makes several lights behave as one. Pick any lights in the project,
from any manufacturer, and the group shows in Navigator as a single light with
brightness, color and color temperature, as far as its lights allow. A command
to the group goes to every light in it, and what the lights show comes back as
the group's level and color.

Use it where several lights always move together, such as a run of LED strips
that must share a color, or downlights on separate dimmers that light one room,
without building Advanced Lighting Scenes for every level.

The driver is open source under the GNU AGPL v3. It is not affiliated with or
endorsed by Control4, Snap One, or the maker of any other light group driver.

Light Group is free and open source. If it saves you time, a coffee is much
appreciated and helps support the work. Thank you!

[![Buy me a coffee](https://img.buymeacoffee.com/button-api/?text=Buy%20me%20a%20coffee&emoji=&slug=Jeff.Heller&button_colour=FFDD00&font_colour=000000&font_family=Cookie&outline_colour=000000&coffee_colour=ffffff)](https://buymeacoffee.com/jeff.heller)

# <span style="color:#109EFF">Index</span>

<div style="font-size: small">

- [System Requirements](#system-requirements)
- [Features](#features)
- [Installer Setup](#installer-setup)
  - [Driver Installation](#driver-installation)
  - [Driver Setup](#driver-setup)
  - [Settings Tab](#settings-tab)
  - [Driver Properties](#driver-properties)
  - [Driver Actions](#driver-actions)
  - [Connections](#connections)
- [Scene Cycle](#scene-cycle)
- [Programming](#programming)
- [How The Group Reads Its Lights](#how-the-group-reads-its-lights)
- [Known Limitations](#known-limitations)
- [Support](#support)
- [Changelog](#changelog)

</div>

# <span style="color:#109EFF">System Requirements</span>

- Control4 OS 3.3.2 or later
- Lights that use the Light V2 proxy. The original Light (v1) proxy is not
  supported.

Group brightness and color temperature were tested on a Control4 CORE 5 running
Control4 OS 4.3.

# <span style="color:#109EFF">Features</span>

- Groups any Light V2 lights into one light: dimmers, switches, tunable white
  and full color, mixed freely
- Offers color and color temperature when any light in the group has them, and
  sends each light only what it can do
- Sends a color temperature to color-only lights as the matching color
- Maps a color temperature onto each light's own range, by the closest value or
  by scaling
- Can keep its lights in sync, so changing one changes them all
- Reads the lights back by their average, the brightest, the dimmest or one
  chosen light, or not at all
- The Light V2 proxy's own settings: Brightness On Mode and presets, click and
  hold rates, Color On Mode including Dim-To-Warm, and status LED colors
- With Dim-To-Warm enabled, dimming preserves a color set outside Control4 until
  the group turns on again.
- Advanced Lighting Scenes, including ramping and flashing scenes
- A scene cycle: step through the scenes that use the group's lights from one
  keypad button
- On, Toggle and Off button links for keypads, with LED feedback
- Works with the Daylight Agent through the group's color temperature
- Can limit a group to less than its lights can do, such as on/off only
- Optional delay between commands for lighting systems that drop commands sent
  together
- A log of the last 50 control and feedback entries for troubleshooting

# <span style="color:#109EFF">Installer Setup</span>

## Driver Installation

1. Download the latest `light_group.c4z` from the project's
   [releases](https://github.com/skialpine/control4-group-lighting/releases).
1. In Composer Pro, choose **Driver > Add or Update Driver or Agent** and select
   the file.
1. For a new group, find **Light Group** by **SkiAlpine Labs** in the **Items**
   pane under **System Design** and add it to a room. Add one driver for each
   group. Updating the driver file updates the Light Groups already in the
   project.

## Driver Setup

1. Select the Light Group in **System Design**.
1. In **Advanced Properties**, open the **Settings** tab, then **Lights**, check
   the lights the group controls and click **Save**.
1. The group's **Driver Status** reads `Online` and **Group Summary** counts its
   lights. Run the **Display Lights** action to see what each light can do.
1. Set the group's on modes, presets, rates and LED colors in the
   **Brightness**, **Rates** and **Color** tabs above, as for any light.
1. Refresh Navigators.

> [!NOTE]
> The **Color** tab and the color controls in Navigator appear once the group
> holds a light with color or color temperature.

> [!TIP]
> Hide the grouped lights from Navigator if the room should show only the group.

## Settings Tab

The **Settings** tab in the driver's Advanced Properties is the quickest way to
set a group up. It has four views:

- **Group**: what the group shows, and each light's level, color and whether it
  is in step with the group. Its actions send the lights the group's state
  again, try the light commands, and show the control log.
- **Lights**: every light in the project by room, with a checkbox for each.
  Check the lights, then **Save**. Also where the tracked light is chosen.
- **Scenes**: the scene cycle. Lists the Advanced Lighting Scenes that use the
  group's lights, with a checkbox to keep each in the cycle, buttons to order
  them, and Next, Previous and Restart.
- **Settings** shows the driver’s editable settings and read-only status in a
  shared properties card. Changes here also appear in Composer’s **Properties**
  tab. Choose group members and the tracked light in the **Lights** view.

## Driver Properties

### Cloud Settings

#### Automatic Updates \[ Off | **_On_** \]

Turns automatic driver updates on or off for every Light Group in the project.

#### Update Channel \[ **_Production_** | Prerelease \]

**Production** checks for stable releases. **Prerelease** also includes builds
still in testing. Changing the channel applies to all Light Groups in the
project.

### Driver Settings

#### Driver Status (read-only)

`No lights selected` means the group is empty. `Waiting for light feedback`
means the group has yet to receive a level. The group shows `Online` once
feedback arrives, an offline count when some compatible members report a lost
connection, or `Offline` when all members report a loss.

#### Driver Version (read-only)

The driver's version.

#### Log Level \[ 0 - Fatal | 1 - Error | 2 - Warning | **_3 - Info_** | 4 - Debug | 5 - Trace | 6 - Ultra \]

How much the driver logs.

#### Log Mode \[ **_Off_** | Print | Log | Print and Log \]

Where the log goes. Any mode but Off returns to Off after three hours.

### Group Settings

#### Lights

The lights the group controls. A group cannot contain itself.

#### Group Summary (read-only)

How many of the group's lights are on, and whether they match each other.

#### Light Type \[ **_Automatic_** | On/Off | Dimmer | Color Temperature | Full Color \]

What the group offers in Navigator. `Automatic` offers whatever any of its
lights can do. Another choice sets it outright: `On/Off` makes a group of
dimmers a plain switch, and `Full Color` shows the color controls for lights
whose drivers do not report their abilities.

#### Off Command \[ **_Brightness 0_** | Off \]

How dimmable lights are turned off. `Brightness 0` fades them off at the ramp
rate. `Off` sends each light its Off command, for lights that handle a
brightness of 0 badly; it ignores the ramp rate.

#### Command Delay (ms) \[ 0 - 2000, default **_0_** \]

The time between the commands to each light. Leave it at 0 unless a lighting
system misses commands that arrive together.

### Feedback Settings

#### Keep Lights In Sync \[ **_Off_** | On \]

With `On`, a light in the group that is changed by itself, such as from its own
slider or keypad, takes the rest with it: the other lights are sent its level
and color, and the group shows them. With `Off`, the lights can be set apart,
and the group shows what the tracking settings below give.

#### Brightness Tracking \[ **_Average_** | Brightest | Dimmest | Selected Light | Ignore \]

What the group shows when its lights differ.

- `Average`: the average of the lights that are on. The group is off when every
  light is off.
- `Brightest`: the brightest light.
- `Dimmest`: the dimmest light, counting a light that is off. The group is on
  only while every light is on.
- `Selected Light`: the light chosen in **Tracked Light**.
- `Ignore`: the group shows what it was last set to, whatever the lights do.

#### Color Tracking \[ **_Average_** | Selected Light | Ignore \]

The same for color. `Average` is a color temperature while every light that is
on shows a white, and a color otherwise.

#### Tracked Light

The light **Selected Light** follows.

#### Feedback Delay (ms) \[ 0 - 30000, default **_1500_** \]

How long the lights are given to settle after the group's own command and its
ramp before they are read. Raise it if the group's level jumps after a command.

### Color Temperature Settings

#### Color Temperature Range \[ **_Automatic_** | Manual \]

`Automatic` uses the combined range of the group’s tunable-white members.
`Manual` uses the limits you enter below. The Settings view shows both limits in
either mode. Composer’s **Properties** tab shows them in `Manual` mode.

#### Minimum Color Temperature (K), Maximum Color Temperature (K)

The group's range when **Color Temperature Range** is `Manual`.

#### Color Temperature Mapping \[ **_Closest_** | Scaled \]

What a light is sent when the group's color temperature is outside the light's
own range. `Closest` sends the nearest it has. `Scaled` sends the same position
on the light's range, so every light moves across its whole range together.

#### Emulate Color Temperature \[ Off | **_On_** \]

Sends a color light that has no color temperature the color of the white asked
for. This also gives such lights color temperature in Navigator and with the
Daylight Agent.

### Scene Cycle Settings

The scene cycle steps through the Advanced Lighting Scenes that use the group's
lights, one scene for each press of a keypad button bound to the **Scene Cycle
Button Link**. See [Scene Cycle](#scene-cycle).

#### Scenes In Cycle \[ **_Any Of These Lights_** | Only These Lights \]

Which scenes the cycle offers: every scene that has the group or one of its
lights in it, or only scenes with no lights outside the group.

#### Skip Toggle Scenes \[ No | **_Yes_** \]

Leaves out the "(Toggle)" scenes Composer makes alongside a scene.

#### Track Current Scene \[ Off | **_Match Light Levels_** \]

With `Match Light Levels`, the cycle follows the lights. A scene is the current
one while the group's lights are where it leaves them, however they got there,
and no scene is current once they are changed. The next step then starts from
the scene the lights match, or from the first. With `Off`, the cycle keeps its
own place whatever the lights do.

#### Cycle Off Step \[ **_Off_** | On \]

Adds a last step that turns the group off.

#### Cycle Mode \[ **_Wrap Around_** | Back And Forth \]

After the last scene, the first again, or back down through the scenes.

#### Cycle Restart After (s) \[ 0 - 86400, default **_0_** \]

After this long without a step, the next step is the first scene. 0 never
restarts.

#### Cycle Hold Action \[ **_None_** | Previous Scene | Off | Restart Cycle \]

What holding the cycle's button does.

## Driver Actions

#### Update Drivers

Fetches the highest version allowed by **Update Channel**. A manual check can
reinstall the same version and skips older versions. For update results in the
Lua tab, set **Log Mode** to Print and **Log Level** to Info. Automatic checks
run every 30 minutes and install only a newer version.

#### Display Lights

Prints each light in the group to the Lua tab: what it can do and what it shows.

#### Display Control Log

Prints up to 50 recent control and feedback entries.

When a compatible light reports a nonzero level after its Off fade and feedback
delay have elapsed, Director logs `[Light Group Off Feedback]` even with **Log
Mode** set to Off. Include those entries when reporting a light that stayed on.

#### Sync Lights

Sends every light the group's level and color again.

#### Test Light Commands

Sends brightness and color-temperature test commands to the group’s first light
and prints the feedback after each command. The last command sets that light to
0% brightness. Include the output in a support request if the light doesn’t
respond as expected.

## Connections

#### On Button Link, Toggle Button Link, Off Button Link

Connect keypad buttons to turn the group on, off or toggle it. A hold ramps the
group, and the button's LED follows the group.

#### Scene Cycle Button Link

Connect a keypad button to step through the scene cycle. A click is the next
scene. The button's LED is lit while the cycle is on a scene.

# <span style="color:#109EFF">Scene Cycle</span>

1. Put the group, or its lights, in the Advanced Lighting Scenes you want.
1. Open the driver's **Settings** tab and its **Scenes** view. The tab reads the
   scenes from the controller, and lists the ones that use the group's lights.
1. Uncheck any scene to leave it out, and order the rest with **Up** and
   **Down**.
1. Connect a keypad button to the **Scene Cycle Button Link**, or use the
   programming commands below.

Each step activates the whole scene, as if it were chosen in Navigator, so a
scene that also has lights outside the group changes those too. Such scenes are
marked in the list; set **Scenes In Cycle** to `Only These Lights` to leave them
out.

> [!IMPORTANT]
> The driver’s **Settings** tab fetches the scene list when it connects to the
> controller. After adding, renaming, or editing a scene, use **Read scenes
> again** in the **Scenes** view.

Control4 does not tell a driver which scene is active, so the cycle compares the
group's lights with where each scene leaves them, a couple of seconds after they
stop changing. **Track Current Scene** turns this off.

# <span style="color:#109EFF">Programming</span>

The group has every command, event, conditional and variable of a Control4
light, plus:

## Events

- **All Lights On**: every light in the group is on
- **All Lights Off**: every light in the group is off
- **Lights Out Of Sync**: the lights stop matching each other
- **Lights In Sync**: the lights match each other again
- **Scene Cycle Changed**: the scene cycle moved to another scene
- **Scene Cycle Reached End**: the scene cycle reached its last scene

## Variables

- **LIGHTS_ON**: how many of the group's lights are on
- **LIGHTS_TOTAL**: how many lights the group has
- **LIGHTS_IN_SYNC**: whether the lights match each other
- **CURRENT_CYCLE_SCENE**: the name of the scene the cycle is on
- **CURRENT_CYCLE_SCENE_ID**: its scene id, or -1
- **CURRENT_CYCLE_POSITION**: its place in the cycle, from 1, or 0 before the
  first step

## Commands

- **Sync Lights**: sends every light the group's level and color again
- **Next Scene**, **Previous Scene**: step the scene cycle
- **Go To Scene**: activate one of the cycle's scenes
- **Restart Scene Cycle**: make the next step the first scene

# <span style="color:#109EFF">How The Group Reads Its Lights</span>

After the group sends a command it shows that command's result at once. When the
ramp and the **Feedback Delay** have passed, it reads the lights. If they ended
where they were sent, nothing changes. If a light was changed some other way,
such as at its own keypad or in a scene, the group's level and color move to
what the tracking settings give.

A switch has no level of its own, so one that is on counts as being at the
group's level.

A color set while the group is off is not sent to the lights, since some would
turn on for it. The lights get it when the group next turns on.

# <span style="color:#109EFF">Known Limitations</span>

- A light's abilities are read from what its driver reports to its Light V2
  proxy. For a light that reports nothing, the group assumes a dimmer; set
  **Light Type** to offer more.
- A group stops a ramp by sending each light the level reached, so lights may
  land slightly apart after a held button is released.
- Not yet included: custom Extras and Extras merged from the lights.

# <span style="color:#109EFF">Support</span>

Report problems and ask for features on
[GitHub](https://github.com/skialpine/control4-group-lighting/issues). Include
the driver version and the output of the **Display Lights** and **Display
Control Log** actions.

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
