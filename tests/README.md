# Tests

`Test-FDCatalog.ps1 -MenuOnly -DirectLaunch` waits for a real native player to
finish the intro, then checks all 39 reward descriptions against shop text and
882 Aegis lock/rank/detail states across nine Titans. It captures shop, reward and
locked/earned Brute4 screenshots under the catalog results folder. Only the test
copy isolates synthetic UI packets from ordinary server repaint packets.
The same run calls the actual FD summary function for 60 combinations of difficulty,
win/failure, halfway progress, remaining retries and XP boost. It also checks
duplicate payouts, fractional contribution credit and retained failed-attempt XP.
Both UI and XP completion markers are required. The runner removes its own profile
and moves only its named screenshots into the results folder.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDCatalog.ps1 -GameRoot 'D:\Games\Titanfall2' -Label presentation-check -MenuOnly -DirectLaunch -Port 37024 -Width 1280 -Height 720
```

The Titan AI fixture checks three different names from the player's list,
stable slot names, JSON restoration, old nameless records, invalid names and native
`SetTitle`. Real replacements, natural retries and full matches remain player checks.

The normal `Test-FDResume.ps1` stages now check the native Resume row's visibility,
its position between Start and Back, and menu bounds. Write invokes the row's
production click handler with no save; read stages invoke it with copied records,
require the confirmation dialog, then resume and verify the restored match.
Physical mouse/controller input remains a player check.

`Test-FDResume.ps1 -ReviewFixes` adds the six-finding review regression to all
three normal fresh-process stages. Write checks native profile field types,
integer Monarch snapshots/legacy acceptance, real Pilot passive replacement,
failed frontend writes/cache protection/retry and edits made during a write.
Every stage corrupts only its current test profile's XP field type and requires
backup recovery and verified repair. Read-combat rewrites only copied run records
to legacy float zero, then checks a real Monarch Auto-Titan, null death data and
normal death reset. Use fresh labels and the same new testing-only Records path.
The mortar runner now also exercises both production offset loops with five
actual squad members. Full player combat remains manual.

`tools/generate_profile_schema.py` regenerates native field-type patterns without
changing the saved field order. Check repeatability and run the native full-field
comparison after changing the persistence definition or profile path list.

`Test-FDTitanAI.ps1 -Map mp_angel_city -MortarWeapons` exercises the production
Mortar Spectre siege controller with occupied spare slots. Five swaps must keep
the primary-slot mortar, spare guns and original Mastiff/mods on interruption.
It also fires through the native Archer callback/mortar missile controller and
checks that the ordinary Archer remains Anti-Titan. Natural mortar combat and
damage remain player checks. The controller is exposed only in the fresh test
copy; the runner allows native quit to finish and retries brief DLL cleanup locks.

`Test-FDResume.ps1 -ProgressionMenus` adds native checks for immediate permanent
credits and the SMR Pilot menu correction. Use the normal write, read-combat and
read-intermission stages with a fresh shared `-Records` directory. It checks
first-boot edits, actual XP increments/custom Titan/caps/exclusions, duplicate
match-end suppression, verified credits, frontend refreshes, standalone swaps,
real Pilot slot callbacks and restart menu state. Temporary copies are removed.

`fixtures/` contains native Squirrel checks; `runners/` contains PowerShell runners
using `-GameRoot`. They copy the installed profile, disable plugins and stop only
test-owned processes. Use a new label and free ports for each run. Profiles/results
go under `.fd-preparation/testing` and `.fd-preparation/test-results`.

`Test-FDSharedUpgrades.ps1 -Listen -NextOnly -SlipstreamProbe` measures Brute4
sprint velocity after actual native dashes, refresh/expiry, all five paid sprint
ranks, combined sprint, walking and preservation of another native speed effect.
Only the temporary copy suppresses reward popup transfers and NPC collision during
velocity samples; long runs reset position inside a traced full-height corridor
while retaining velocity.

`-Listen -NextOnly -LoadoutProbe` independently traces frontend, connected and
second-run Pilot caches against native persistence without waiting for combat.
The loadout probe seeds only a read-only copy of the live permanent profile into
the test copy; it does not copy run saves or change live saves. The trace is
diagnostic, so a completed trace is not a claim that the Pilot menu bug is fixed.
`-SlipstreamBaseline` compares the working movement path at 20% only in the
temporary copy. It does not recreate the old inactive modifier bug.
`-PilotMenuFix` turns the two-run trace into automatic restoration/all-slot/open-
menu checks and a connected edit regression; no late refresh may rescue a failed
cache. No Save/Leave action is used.

`-Listen -NextOnly -BuffHUD` exercises real Pilot timers, Titan trigger state,
refresh/expiry, Core cancellation, death and native HUD visibility. It captures a
named JPEG from its own client for visual review. Borrowed Flight/Wall and Tab
visibility checks extend this fixture. Natural combat and other resolutions remain
player checks.

Startup/native checks do not prove physical controls, visible animations, real
executions, full matches, retries or LAN. Use [manual checks](../docs/MANUAL_TEST.md).
Require completion markers, reject SERVER/CLIENT errors and retain failed runs as
failures. Dedicated fixtures exit gracefully to flush logs. Use explicit failures;
release `Assert` may be omitted.

`Test-FDSharedUpgrades.ps1 -Listen -NextOnly -DashReserve -PilotControls` checks
the reported Brute4/Turbo Engine/Reserve crash in a fresh copy, then all nine
Titan settings with/without the mobility kit. It checks one extra capacity,
charged-amount preservation, refresh/removal, health/shields and null-damage
soul cleanup. The client invokes the production input handlers for Pilot 1–3,
Shift+1–3, F1–F3, both wheel directions/MGL, Pilot 4/5 and Titan 1–9/Shift routing
and release order. It records and forwards real ability commands. It does not
exercise Save/Leave. Physical keyboard events and full combat remain manual.

## Source and packaging checks

No game needed. Pinned archives plus live overrides must reproduce normalized
installed source hashes.

```powershell
py -3 tools/verify_source.py
py -3 tools/build_profile.py --archives 'C:\Downloads\fd-dependencies'
```

## Shared-upgrade regression

Use a fresh label and free port. The dedicated mode checks shared state, all nine
native chassis assets, capacities, cooldown rates, Monarch upgrades and Titanless.
The listen mode uses the real Solo menu, live server purchases, meter/damage/Core
callbacks, native card/shop controls and native announcement completion/interruption.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSharedUpgrades.ps1 -GameRoot 'D:\Games\Titanfall2' -Label shared-assets-01
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSharedUpgrades.ps1 -GameRoot 'D:\Games\Titanfall2' -Label shared-hard-01 -Listen -Playlist fd_hard -Port 37018
```

Repeat listen mode with `fd_easy`, `fd_normal`, `fd_hard`, `fd_master` and
`fd_insane`. It rejects missing completion markers and native script/startup errors,
keeps status/log evidence and removes its test profile. Synthetic damage checks
cover the callback routes; actual attacks/animations still need player tests.
The native speed API does not expose stance speeds, so sprint/walk/dash measurement
stays manual. Three card rerolls use opening/revision/ID tokens and separate targets.

The listen fixture also checks failed-attempt cash removal, retained purchases/
cash rewards, repeated failures, native cash-cap credit, bank bookkeeping,
disconnected state and permanent cleared-wave earnings. It uses the real Monarch
Upgrade Core attack callback at paid levels 1/4/10 and the cap, then checks Encore's
half-shield restoration, unchanged health/progression/seed, retained charge,
no chain and independent Second Wind. Both completion markers are required.
Natural wave failures, bank UI use and two-human reconnect remain player checks.

Current 2026-10-12 evidence is local under
`.fd-preparation/test-results/fd-shared-upgrades-2026-10-12`.

## Progression and checkpoint development checks

`Test-FDSharedUpgrades.ps1` also supports these isolated development options:

| Option | Coverage |
| --- | --- |
| `-NextOnly` | Seven additions and native reward/weapon control checks on a real player. |
| `-Listen -Progression` | Verify permanent profiles in the test copy; first-boot defaults, profile transport and nine-chassis Aegis thresholds. |
| `-ProfileRoundTrip write/read -ProfileRecords <path>` | Preserve verified profile records beneath `.fd-preparation/testing`, then copy them into a separate fresh test profile for restart restoration. Requires `-Listen -Progression`; write precedes read. |
| `-CheckpointProbe` | Snapshot validation, spent resources, friendly Titans, sentry shields, salvage drone lifetimes, walls/Field Repair, flight phase, Pilot cooldown keys, Stim, cloak and Phase Shift expiry. Requires `-Listen -NextOnly`. |

The runner checks explicit completion markers and script errors. Progression tests
take longer because profile transport is paced to the engine's reliable-message
limit. Use a fresh label for every attempt. These component checks do not prove full-wave resume. The checkpoint probe requires both snapshot and
effect completion markers. Deployed traps, decoys, other active controllers,
inventory and match-lifecycle reconstruction still need work.

The `barrage-player` fixture additionally checks no activation Aftershock and one
pulse at each natural normal, extended and Encore ending, with Core Guard expired.

## Native checks

Use a compatible installed FD profile:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-menu-01 -Menu
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-difficulty-01 -DifficultySweep
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-sweep-01 -Sweep
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-playing-01 -Playing
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-titan-switch-01 -TitanSwitch
```

| Solo runner option | Coverage |
| --- | --- |
| `-Menu` | Map artwork/names/bounds, reward Back/reopen and duplicate submissions. |
| `-DifficultySweep` | All five Homestead difficulties through production Start. |
| `-Sweep` | Map/difficulty initialization only. |
| `-Playing` | Living pilot/Harvester and three landed friendlies. |
| `-SpawnSweep` | Playing/landed-friendly checks on all 12 maps at Regular. |
| `-TitanSwitch` | Real loadout handlers in fresh Hard Homestead: seven actual drops, native/custom/rapid changes, focus-only preview, meter refresh, unchanged Auto-Titan kit and retained cash/shared upgrades. Test wrappers exist only in the copy. |

Other runners cover UI, Pilot rodeo, paused saving, selection and friendly AI.
Review live source before copying. Older specialized fixtures have been adapted
to shared ranks and 200%/400% storage. The paused-saving/selection test and full
three-gun Barrage test were rerun for this rework. Other specialized phases are
retained; they are not new gameplay passes. Use the shared runner above for the
current rework acceptance checks. The default augment checks also cover Field
Repair, Second Wind, Gate/Thrusters and native doom:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDAugments.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-augment-balance-01 -NoUI
```

## Expansion phases

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDAugments.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-augment-attacks-01 -Phase expansion-attacks
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDAugments.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-augment-drones-01 -Phase expansion-salvage
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDAugments.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-augment-player-01 -Phase expansion-player -Client -DirectClientMap -NoUI
```

| Phase | Coverage |
| --- | --- |
| `expansion-attacks` | Native Siphon/Arc Wave/Fire Wall/Laser Shot/Cluster on all nine types; actual charge/caps, duration/spending, Encore and Core-only damage. |
| `expansion-salvage` | Two native friendly drones and 30s expiry. |
| `expansion-player` | Private listen ports 37017/37019; Pilot actions, Tether/Tripwire, Heat/Vortex, Phase Dash, backups, execution battery deduplication and disembark inventory restoration. Requires its own player marker. |
| `barrage-stats` with `-NoUI` | Brute primary/Leadwall/active launcher survive periodic shared-magazine/curse modifiers. Does not activate/fire Core. `-ServerSource` overlays proposed source only in the disposable copy. |
| `barrage-player` with `-Client -DirectClientMap -NoUI` | Real Brute player: fire/end normal, scaled and Encore Barrage; borrowed-shield cleanup, interrupted Fire Wall, Core cast blocking, launcher mods, exact guns/offhands and three-gun disembark. Native callback counts firing; own completion marker required. |

`-BarrageGuns 1/2/3` covers native-only, one-backup and full inventories. After each
Core, require server/client main-gun readiness, actual gun/grenade callbacks and
working borrowed Heat Shield. Check offhand-disable stack/Core guard; wait for
native deployment/grenade animations. Wait for Playing and Pilot intro before
synthetic Brute transfer. Client phases allow extra map-loading time.

The player phase also checks borrowed models/sequences, shield spheres, primary
guards, charge-controller advancement, single Fire Wall cast/early release,
Siphon/Laser/Arc/Cluster fire controllers, Pulse Blade toss, original damage IDs
and exact weapon restoration. A separate client animation marker is required;
this does not prove visible playback.

`-PlayerTitan scorch` tests native/borrowed duplicates; default Tone. Seven native
types are supported (`vanguard` = Monarch). Keep existing XO-16/Leadwall without
expecting duplicate backups. `-ClientPort` selects another free private port.

## Single-map regression

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-wargames-regular-01 -Playing -Map mp_wargames -Playlist fd_normal
```

All runners pass PowerShell parsing. The 2026-10-12 shared regression evidence is
recorded separately from older repository preparation. Mouse/controller use, embarked switching, visible
animation and Barrage death/ejection/disembark remain player checks.

## Complete local save/leave/restart/resume

`Test-FDResume.ps1` uses the real Solo Start/Resume/Save-and-leave functions. Run
three fresh processes in order, sharing only verified records inside the testing
directory. Every stage requires explicit gameplay and frontend completion markers.
Failed stages retain logs and are never counted as passes.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDResume.ps1 -GameRoot 'D:\Games\Titanfall2' -Label resume-write-01 -Stage write -Records .fd-preparation/testing/fd-resume/records
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDResume.ps1 -GameRoot 'D:\Games\Titanfall2' -Label resume-combat-01 -Stage read-combat -Records .fd-preparation/testing/fd-resume/records
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDResume.ps1 -GameRoot 'D:\Games\Titanfall2' -Label resume-intermission-01 -Stage read-intermission -Records .fd-preparation/testing/fd-resume/records
```

The write stage enters real combat, captures its starting state, changes money,
upgrades and permanent XP, then injects a failed run-head commit. It requires the
player to stay connected with the previous valid checkpoint. It then saves/leaves
with a dead Pilot and living Auto-Titan. The saved run excludes both. A newer
selected Pilot weapon and earned XP remain in the permanent profile.
It also checks MGL weapon type, F1/F2/F3, wheel access to every Pilot gun in both
directions, exact borrowed-carrier gun/ammo return and verified profile-delta
reconstruction with stale-base rejection. Successful exits must stay on MainMenu.
The second process resumes and checks fresh Pilot/zero meter, retained permanent
XP, wave/retries/money/bank/upgrades/offers/rewards/purchased equipment/world,
including deployed sentry ownership, spent health/shields and kill count.
It calls the cleared-wave handler to prepare and save an intermission checkpoint.
The third process resumes that checkpoint and checks finished/abandoned safeguards
and the native replacement-confirmation/Cancel callbacks.
Full natural wave completion, actual lost-wave retries and LAN remain player tests.

Add `-ProfileBatching` to a fresh `write` stage to check the real 30-second manager
with continuously changing native statistics, paced capture, unchanged-save
suppression, combined urgent failed-wave requests and a failed profile-head commit
followed by a verified retry. A boundary arriving during a routine transfer must
recapture and verify the newer statistics. The fixture then runs the existing
combat Save/leave check.
Use its records for both restart stages. The AI runner also accepts `mp_grave`
for the hostile CScriptProp regression and search-budget/backoff checks. Relic
generic-offset coverage is recorded separately from established Canal/Homestead
route thresholds; neither establishes full combat routes or FPS improvement.
## Catalog and retry components

`Test-FDCatalog.ps1` creates fresh copies under
`.fd-preparation/testing/fd-catalog`, retains logs/status under
`.fd-preparation/test-results/fd-catalog-2026-10-14`, and stops only its own
verified process. No live saves are imported.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDCatalog.ps1 -GameRoot 'D:\Games\Titanfall2' -Label catalog-model-check -ModelOnly -Port 37021
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDCatalog.ps1 -GameRoot 'D:\Games\Titanfall2' -Label catalog-menu-check -MenuOnly -Port 37022 -Width 1920 -Height 1080
```

Model checks call the live purchase/reward guards, real failure hook and native
weapons/storage. Pilot ordnance checks cover all six types at ranks 0-5 with
Ordnance Expert on/off, repeated refresh, rank removal, spent ammo, native cost
and recharge (96 cases). The asset validator also checks each required capacity
modifier; Arc Grenades need bit 8 at Pilot ranks 4/5.
Model checks also cover refunds, spent earnings, bank/cash caps, old reward
tokens, ownership, prerequisites, nine chassis, normal/test prices, checkpoint
records, semantic backup recovery and legacy cleanup. Menu-only checks run
during native UI initialization and cover all 39 card controls, bounds, scroll,
bonus text and frontend availability. Neither proves physical input or a match.

Without either switch, the retained live fixture starts through Solo FD and
checks purchases, earlier destroyed equipment, charges, sentry counts, Arc Trap
reconstruction and repeated restore. It did not advance beyond the hidden
frontend here. Its timeouts and compile failures are not passes.
`-DirectLaunch` is an isolated listen diagnostic, also incomplete here.
Real purchases/reconstruction, natural retry/Resume, Core movement and LAN
remain player checks.
