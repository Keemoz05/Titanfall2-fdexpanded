# Command and Pilot verification

## Corrections verified on 2026-11-06

Final runs use fresh copies under `.fd-preparation/testing`, preserve live saves
and remove their temporary profiles. Only test-owned processes are stopped.
Reports and frames use the existing `fd-command-2026-11-05` and
`fd-army-2026-11-02` report folders.

- `pointer-final01`: **PASS**. Real mouse clicks produce native `UIE_CLICK`
  events on chassis, Kit, Call In, Augments, Upgrades and Armory. The fixture
  checks the resulting menu/call state without calling those handlers to satisfy
  pointer checks. Command focus visibly highlights one control and clears the
  previous control. All five category icons appear; unearned buff labels are
  empty. A controlled two-/four-item preview shows green earned descriptions and
  clear footer space at 1280x720. An ordinary upgrade still costs 200 coins.
  Server requests at 0 and 999 coins create no drones and spend nothing;
  exactly 1,000 buys four; a repeated request spends nothing.
- `ui-final01`: **PASS**. Same presentation/payment checks using direct handlers.
  This run is not pointer evidence.
- `backup-final01`: **PASS**. Native UI pools cover every visible normal Pilot
  firearm and fit the category buttons. A primary LMG equips in Backup, passes
  server validation and completes a persistence round trip. Secondary rejects
  that primary gun. Migration moves an earlier wrong-slot gun and its mod into
  Backup, retains the other gun in Secondary and does nothing on a second call.
  Existing Pilot Dash, Wingman, friendly ride and save validation checks also
  pass. `backup-native01` passed before the migration was added.
- `arc-native02`: **PASS**. The enemy Arc Titan's native aura deals actual enemy
  Titan damage. Health/Core Kit checks and Ion/Northstar tether creation,
  two-trap cap, weapon/ammo retention and cleanup also pass.

Earlier pointer attempts reproduced the header failure: the tab hit targets
were below the caption labels. Raising their input layer fixed it. Earlier new
fixture versions failed compilation/text assertions and were corrected; they
are not counted as successful verification. The first restricted Arc startup
stalled before script loading and needed test-owned cleanup. It does not count
as Kit or gameplay evidence.

Still needs player testing: backup mods/skins/XP across normal restarts and
manual Resume; physical keyboard/controller input; natural retries, LAN and full
matches; Arc Field sound, friendly/Harvester safety, phase transitions and
practical balance across chassis/maps. The server damage test does not establish
all of those results.

## Earlier implementation: 2026-11-05

The accepted changes are installed in the live mods. Challenge evolutions and
all card-selection changes remain on hold. Starting balance values are in the
[current plan](../design/FD-Roguelike-Plan.md#implementation-and-initial-tuning-2026-11-05).

## Focused native evidence

| Check | Evidence |
| --- | --- |
| Menu/server/Pilot integration | `command28 -Fast`: UI, CLIENT and SERVER passed. Three empty reserves, both choices required, one requested drop, duplicate/stale orders rejected, repeated choices and never-called slots preserved through restore. All 30 normal guns are reachable in the secondary categories; an LMG equipped, validated and completed a persistence setter/getter round trip. |
| Dash and Air Control | The same run used real native dodge input twice, rejected an empty third tap, measured seven seconds per charge and asserted 4x air acceleration. Native timing fields belong in Pilot global settings; putting them only in a ClassMod caused rapid second taps to fail. No jump reset is added. |
| Wingman on a shared friendly | `command28`: living personal Titan and active meter retained, cockpit embark denied, real shared-friendly mount, shield increase and detach. A grenade-source damage event applied native slow and five-second immunity; repeated hits did not extend it. |
| Wingman on the owner's Titan | `own-rodeo08 -Fast -OwnRodeo`: stock scripted climb completed, weapons deployed, shields increased, native pet ownership stayed intact and real client jump input detached cleanly. The bridge does not use the engine's ordinary attachment bit; it uses the stock script's parent, rider slot, soul, animations and cleanup. |
| Own Ronin and armor tuning | `own-rodeo09 -Fast -OwnRodeo`: the full CLIENT/UI/SERVER run passed, including Ronin armed rodeo/jump-off, actual personal Guard sword and Follow Leadwall hits, and native ordinary-gun armor damage at 25% of its Amped baseline, within native integer rounding. |
| Dash restoration and Titan scaling | `command-final03 -Fast -OwnRodeo`: the full run passed, including normal recharge after an inherited 2x Titan scale and restoration of 13 saved power without an Apply refill. |
| Fresh normal wave 1 | `command-final04 -OwnRodeo`: full UI/CLIENT/SERVER pass with exactly 1,000 coins, no repeated payment, all three uncalled reserves, the command flow, secondary persistence, restored Dash power, own Ronin rodeo, actual Guard/Follow hits and grenade immunity. Combat targets use a traced flat lane; the earlier normal-run Follow target fell below the firing lane and that run remains failed. |
| Final live-source integration | `command-final05 -Fast -OwnRodeo`: full pass, including forward dash with no movement input, empty-charge rejection, recharge/restore, the command flow, secondary persistence, own Ronin armed ride/jump-off, actual Guard/Follow hits, armor tuning and grenade immunity. |
| Four Kits | `command-kits10`: exact +25% health, no repeated health gain on restore, 6.25x Core gain, actual Arc Field damage, native tether creation on Ion and Northstar, unchanged native weapons/ammo, two-trap limit, cooldown snapshot and removal with the body. |
| Ronin team combat/Core | `ronin-combat01`: actual sword and Leadwall hits. `ronin-core02`: real Sword Core activation and cleanup. |

Command/Pilot logs, status JSON and rendered menu frames are under
`.fd-preparation/test-results/fd-command-2026-11-05`. Kit/Ronin logs are under
`.fd-preparation/test-results/fd-army-2026-11-02`. The 1280x720 command frame was
visually reviewed against the accepted three-row layout. Earlier failures remain
failed evidence; a later pass does not turn them into passes.

The command fixture bypasses its reward gate to isolate these changes. It does
not claim to test reward acquisition. Existing reward/Ready evidence stays in
[the main verification record](../VERIFICATION.md).

## Command and shop visual revision

The later owner request replaces the opaque Command screen with a centered
popup over blurred gameplay. It removes standing instructions and Kit paragraphs,
uses native grunt/drone icons and keeps the three rows and two support cards.
The shop uses the same neutral/white/amber style, flat tabs and a four-column,
two-row upgrade grid. Current upgrade totals, prices, rank dots and the augment
category/card workflow remain available; the separate description/totals panels
are hidden.

The health HUD now clears never-called reserves. Called slots retain their health,
shields and replacement/inbound state. Its packet contains only HUD fields, so
Command selection metadata cannot exceed EntityStatus's existing size limit.

`ui-overlay08 -UIOnly` passed UI/CLIENT/SERVER checks: centered popup margins,
hidden reserve status, native support icons, both required choices, only the
requested slot called, four-column upgrades, preserved augment catalog and one
200-coin magazine purchase (5,000 to 4,800 coins). The client confirmed zero
health rows before calling and one afterward. Native menu opening now enters the
UI environment before registering footer input, matching the report-menu repair.

The reserve, inbound, upgrade and augment frames were reviewed at 1280x720.
Text, prices and icons fit; Command leaves gameplay margins and the shop keeps
its category/card structure. Frames are named `fd_command_ui-overlay08-*.jpg`
beside the native log and status JSON in the Command evidence directory above.
The temporary profile was removed. Earlier `ui-overlay01` through `07` remain
failed evidence, covering the corrected string, native button type, test-only
helper declaration order, footer environment and oversized HUD packet.
This short check covers presentation and a purchase, not actual Titan combat or
landing. Those retain the earlier focused evidence and player checks.

The later unit-card removal passed `command-only-units01 -UIOnly`: both former
support slots are hidden and disabled in Upgrades, their old shop actions do
not spend coins, and a normal 200-coin upgrade still buys correctly. Command
keeps both support cards. The six-tile upgrade frame was reviewed at 1280x720;
the temporary profile was removed. Controller navigation now skips the removed
slots, with physical navigation still a player check. The infantry fixture now
uses Command for its purchase flow; that full combat fixture was not rerun for
this UI-only removal.

## Remaining player checks

- Physical H and controller routes; host-only choices/calls with LAN clients;
  purchases/status for infantry and Mortar Hunters, and queued chassis/Kit changes.
  Check popup text and pointer/controller focus at the player's own resolution.
- Physical tap/held Shift, sprint preferences and high-speed Air Control steering.
- Wingman camera, aiming and weapon switching while riding a moving personal
  Titan; battery use, death, Titan destruction and saved/retried mounted states.
  Check actual gun body/weak-spot damage and visible NPC grenade hit reactions.
- Secondary scopes, mods, skins, XP, switching/reloading, respawn and reconnect.
- Natural friendly deaths, 30-second replacement, retries/manual Resume and
  Kit balance in real combat. Full matches and LAN remain player checks.

Every native runner uses a fresh profile under `.fd-preparation/testing`, stops
only its own verified process and removes that temporary profile. No user save,
permanent progression or user-launched game/server process is used by the checks.

Source inventory/hash checks cover 303 local files and 76 upstream overrides,
the Git allowlist, registered scripts, existing document links and runner fixtures.
All 15 profile disk/UI mocks and PowerShell runner parsing pass. Python is not
installed here; the source checks used an equivalent local Node audit. Existing
references to two retired reports were changed to plain text.
