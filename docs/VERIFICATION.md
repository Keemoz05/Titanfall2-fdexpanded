# Verification status

## Command and Pilot changes: 2026-11-05

See [focused evidence and player checks](verification/FD-Command-Pilot.md) for
Reinforcement Command, reserve Titans/Kits, Pilot Dash, Air Control, Titan Wingman,
secondary firearms and Ronin combat. Challenge evolutions and card changes stay
on hold. The native checks use disposable copies; player saves remain intact.

## Wave test and friendly rodeo repair: 2026-11-05

The owner's wave test reached wave 5 but stayed at the reward gate. The client
still installed dropship/countdown effects after the server skipped its intro.
The reward check also rejected gameplay when the native stack retained a closed
frontend menu. Both paths are repaired. The mounted-friendly welcome now uses
the native rodeo-start callback and a sound sent directly to the rider. Team
Titans use their chassis voice instead of the NPC loadout's default BT voice,
which lacks multiplayer rodeo/status aliases. Sound checks use `DoesAliasExist`.

`controls06 -Entry main-menu` passed the cleared client intro/control state,
natural reward menu and claim handler, actual native Ready handler, and real
wave-5 enemy spawns. A native friendly Ion mount reached the rider-only emitter;
the audio log recorded `diag_gs_titanIon_allyRodeoAttach` playing with audio enabled.
The same run passed purchases, checkpoint restoration, replacement cancellation
and a subsequent normal wave-1 Start. `controls07 -Entry fd-menu` also passed the
intro, natural reward claim, Ready/enemy spawn and native Ion welcome checks.
It verified friendly-rodeo sound aliases for all seven stock chassis and the
subsequent normal wave-1 Start. Both temporary profiles were removed; only their
own processes were stopped.
This closes gaps in the earlier checks,
which granted the reward on the server and checked Ready availability without
pressing it. The fresh test profile's Titanframework install notice is dismissed
before waiting for normal reward updates.

Evidence stays under `.fd-preparation/test-results/fd-test-run-2026-10-30`.
`controls01` through `controls05` are failed attempts, including fixture threading
errors, the fresh-install notice blocking reward UI, and the missing BT alias.
Physical input, audible volume and moving Titans remain player checks.

Source inventory/hashes passed for 297 local files and 74 upstream overrides,
with the generated Git allowlist and registered scripts. All 15 profile mocks,
PowerShell runner parsing and diff whitespace passed. The full source verifier
still has the existing missing `CONTRIBUTING.md`, `FD-Text-Review.md` and
`FD-Barrage-Control-Workaround.md` documentation issues.

## Fast test launch and Air Control: 2026-11-04

`fast08` started from Main Menu and skipped Titan selection and the dropship
intro. `fast09 -Entry fd-menu` also skipped the 14-second briefing wait and
opened wave 5 preparation about one second after the ground spawn finished.
Both verified exactly 5,000 coins, reward and Ready, saved-run replacement
cancellation, saved purchases and a subsequent normal wave 1 Start. The native
movement probe checked both Air Control values, recovery after a partial native
reset and return to the baseline after removing the augment.

The fixtures invoked the registered command through the UI script. Physical
console input and how the movement feels in combat still need player checks.
Early attempts with script errors or stalled map loads are retained as failed
test evidence under `.fd-preparation/test-results/fd-test-run-2026-10-30`.

## Early Master grunt damage: 2026-11-02

`Test-FDGruntDamage.ps1 -Label grunt07` passed 101 native server assertions for
the active `Northstar.Custom` FD override. The fixture checked waves 1-5 across
all five difficulty branches, actual NPC Titan damage, Harvester shield/health
damage, fixed Arc Grenade/SMR rules and Spectre/invalid/friendly controls. A
controlled 2.5 damage scalar was injected only into the test copy; the check
does not establish live playlist scalar values or practical combat balance.
The copy was removed and only its own process was stopped. Source/override
hashes, runner parsing and changed-file whitespace checks passed. See the
[full record](verification/FD-Grunt-Damage.md) for evidence and failed attempts.

## Main-menu test run: 2026-10-30

Native `Test-FDTestRun.ps1 -Label test-run07 -Port 37025` passed the registered
`fd_test_run` command from MainMenu with both live developer gates disabled.
It verified wave 5, exactly 5,000 coins, fresh builds, the opening reward/Ready
gate, a 200-coin upgrade, ignored in-match calls, a verified checkpoint and
component Resume retaining 4,800 coins and the upgrade. After returning, Cancel
kept the saved run; ordinary Start then began at wave 1. Saving and two Easy
retries stayed enabled. Both server/client compilation and UI checks passed.
Evidence is in `.fd-preparation/test-results/fd-test-run-2026-10-30`.
The temporary copy was removed and only test-owned processes were stopped.

All 15 existing profile disk/UI mocks passed. Local source inventory/hashes,
dependency override hashes, Git allowlist, registered scripts, runner fixtures,
PowerShell parsing and changed-file whitespace checks passed. The full source
validator still stops at the previously missing `CONTRIBUTING.md`; existing plan
links to `FD-Text-Review.md` and `FD-Barrage-Control-Workaround.md` are also missing.
Those documentation repairs remain separate work.

Earlier failed native attempts are retained as failures. They found a console
callback menu crash, fixed by deferring menu work to the next frame, and fixture
type/VM/reward-order/JSON-normalization problems corrected before `test-run07`.
Visible console typing, natural combat/retries and full manual Save/Resume still
need player checks. Component restoration is not a full saved-run gameplay pass.

## Militia Support Squad: 2026-10-30

The shared purchase and gameplay hooks are installed. Native `combat24` and final `combat34` observed
real rifle damage and a native grenade projectile; `delivery25` deployed all nine
roles through actual 5+4 dropships with approved HP. State guards, model/drop idle
compatibility and client/server compilation passed in those fresh profiles.
`integration32` passed the actual shop purchase, charge/ownership guards,
retry/upkeep/disk state, dome and accepted battery service, plus active transport
cancellation and cleanup. Integration results, test commands and exact limits are in the
[squad verification record](verification/FD-Infantry.md). Physical inputs,
visible indicators, combat balance, full matches, all-map routes and LAN need
player checks. Temporary copies are removed; only test-owned processes are stopped.

## Numbered profile labels: 2026-10-29

Profiles now display as Profile 1, Profile 2 and so on, including older catalogs
and the setup screen. The Profiles dialog keeps its selected-button (Current)
marker and removes the repeated Current profile line. Save identities and files
are preserved; no catalog migration is needed. The existing 15 mock checks and
native `profile-labels01` menu/client/server regression passed. Evidence is under
`.fd-preparation/test-results/fd-profiles-menu-2026-10-29`; its test copy was
removed. The player still needs to check the updated labels on screen after restart.

## Blank menu and native profiles: 2026-10-29

The player's retained startup log confirms the UI VM stopped on a profile-script
type error, leaving the background video without menus. Required `expect` checks
now pass native compilation. Fully Maxed initialization also reads the native XP
datatables directly because the disconnected frontend's XP caches are empty.

`Test-FDProfilesNative.ps1 -Label fix07` passed actual first-choice dialog loading,
Normal and Fully Maxed creation, switching back to Normal, visible FD controls,
and server/client compile/init on Homestead. The server compared fresh maxed
Pilot, Titan, Aegis, faction and weapon XP against the native APIs. All matched.
The fixture used fresh temporary saves, then removed its test copy and stopped
only its own game process. Logs/status are under
`.fd-preparation/test-results/fd-profiles-menu-2026-10-29/fix07-*`; failed attempts
and the player's original blank-menu log are retained beside them.

The 15 disk/UI mock checks passed with unchanged live-save hashes. The player
must restart to load the corrected scripts and confirm Current Progress and
their menu. Physical controls, full matches, saved-run gameplay and LAN were
not verified by this focused regression.

The source manifest was refreshed and its live inventory/hash check passed.
The full repository verifier remains blocked by the already missing
`CONTRIBUTING.md`, listed separately in the remaining work.

## Progression profiles: 2026-10-28

`node tests/runners/test-fd-profiles.cjs` runs selected production storage/profile
functions through a small Squirrel-to-JavaScript syntax adapter with disk and UI
mocks. Fresh test copies are created under `.fd-preparation/testing` and removed.
Results and a simple interactive HTML mock are under
`.fd-preparation/test-results/fd-profiles-2026-10-28`.

The checks cover safe separate file paths, first-launch choice, fresh Normal/Maxed
values, 20 credits and fresh statistics, separate checkpoints/finish markers,
profile identity guards, connected/launch/write blocking, failed catalog writes,
corrupt-profile rejection, dialog pagination and unchanged legacy/live save files.
Source checks cover the return message, hidden cancel control, metadata retention
and cross-script state access. Live save files were only hashed for comparison.
No native compiler, game, physical controls, full match, save/resume match or LAN
was run. The owner approved simple testing/mock UI for the menu changes.

Updated **2026-10-28**.

Legion's Smart Core change passed the focused native `legion-core-close04` run.
Two real Cores started from shotgun and long range, immediately selected close
range with matching ability icons, rejected shotgun toggles, and fired without
spending a 30-round magazine. The five-second damage ramp, pause, 2x damage,
expiry cleanup, later shotgun toggles and numbered borrowed powers passed.
Normal shotgun damage/knockback, 35-round cost, Power Shot, fire-rate and magazine
ranks also passed. Evidence is under
`.fd-preparation/test-results/fd-next-2026-10-18/legion-core-close04-*` and
`.fd-preparation/test-results/fd-legion-core-20261028/`. Test profiles were removed.
Physical B input, natural interruptions and combat balance remain player checks.

Friendly-Titan weapon switching passed the native `friendly-ride07` run. The
Pilot mounted a Titan made by the normal friendly spawner. Client Pilot 1-3,
F1-F3 routing and both wheel directions reached all three carried guns on foot,
while riding and after dismounting. Switching kept the rider attached and left
inventory/ammo intact. Native offhand weapon locks and unrelated parenting were
still rejected. The trace confirmed that an armed friendly ride remains a
native context action; the selector now permits that specific state.

Evidence is under `.fd-preparation/test-results/fd-next-2026-10-18/friendly-ride07-*`
and `.fd-preparation/test-results/fd-friendly-ride-20261028/`. Test copies were
removed. Physical keys/wheel, moving Titans and another human's Titan remain
player checks.

The Ion/Triple Jump fix passed the focused native `laser-jump05` run on
2026-10-28. Native and borrowed gold Laser Shot add a flat 50-point bonus with
meter ranks 0/5 and Core Conduit off/on. Normal borrowed grants, misses, storage
caps and existing charge were checked. Actual client jump input passed at
16/80/220 ms gaps, with gravity-adjusted lift, fourth-jump rejection and landing
reset. Direct checks also cover horizontal momentum, fresh-press ordering,
wall-jump budget and ownership. Native sound calls ran, but the runner uses
`-nosound`: boost sound, movement feel and natural wallrun transitions still
need player testing.

Evidence is under `.fd-preparation/test-results/fd-next-2026-10-18/laser-jump05-*`
and `.fd-preparation/test-results/fd-ion-jump-20261028/`. The test profile was
removed. Source hashes, 73 upstream override hashes, the Git allowlist, runner
syntax and diff whitespace passed. The full repository verifier still stops at
the pre-existing missing `CONTRIBUTING.md`.

The owner has performed player testing and reports that the game works
successfully so far. This replaces the earlier general gameplay-testing warnings.
Specific maps, full-match outcomes, LAN and fresh-install coverage were not listed.

- Source hash checks passed: 275 local files and 73 upstream overrides.
- Earlier native checks and failures remain in the [evidence record](history/Verification-Evidence-2026-10-27.md).
- The earlier native `packages/` startup stall is not marked fixed by this report.
- Documentation links pass. The full repository verifier still expects the
  already-missing `CONTRIBUTING.md`.

Use the [regression checklist](MANUAL_TEST.md) after future changes. It is a
reference, not a list of newly reported failures.

Packaging and upload remain on hold. The existing ZIP is an outdated review
snapshot. See [release readiness](release/Thunderstore-Readiness.md) and
[remaining work](design/FD-Roguelike-TODO.md).
