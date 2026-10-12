# Verification status

[Historical reports](history/README.md) retain implementation evidence;
raw logs/backups/profiles stay local. Use [README](../README.md) for current status.

Established native/model evidence includes:

- Matched Frontier Defense source initialization and five local mod metadata.
- All 60 installed map/difficulty initializations.
- Native title/selection/editor/reward menu paths and custom Titan kit transfer.
- Normal Playing on Homestead Easy and Black Water Canal Hard with a pilot,
  Harvester, three friendly NPC Titans and selected custom Titan hotdrops.
- Repeated fresh starts, return handlers, retry preparation, separated offline
  identities and one shared defender roll.
- Native retry health/shield refill for all nine Titan types.
- Reward hover/unchanged-render guards, immediate close and duplicate-click checks.

Not established by those fixtures:

- Physical missed mouse clicks/controller appearance.
- Complete player combat, real lost-wave retry or full victory/final defeat.
- Every friendly AI route, rooftop recovery and class-specific combat.
- Two-human LAN play/reconnect.
- Durable checkpoint saving/resume, which is disabled.

Repository checks cover source hashes, reproducible builds, script syntax,
doc/fixture paths and Git exclusions. They do not prove gameplay.

Shop prices were restored to 1 coin for testing on 2026-10-12. The earlier
native evidence below used 400-coin points. Current source checks cover the
price switch and matching UI costs; physical shop use still needs player testing.

## Next development checks: 2026-10-12

The controls and seven additions are installed. Permanent progression is enabled
only in isolated test copies; the live defaults and run-saving gate remain off.
Evidence is local under `.fd-preparation/test-results/fd-shared-upgrades-2026-10-12`
and `.fd-preparation/test-results/fd-augments-2026-10-09`.

- `next-focused-final01` and `next-full-regression01`: 39-ID compatibility pools,
  native reward controls, fresh profile defaults, seven augment callbacks, cash/
  retry accounting and existing Monarch/Core/Defense behavior.
- `profile-roundtrip-write01` and `profile-checkpoint20`: verified profile write
  and restoration after restarting the game, including native kit names, XP,
  the full custom library, selected kits and independent Aegis values. All nine
  Aegis thresholds and custom health/weapon packages passed. Failed-attempt XP
  retention and final-summary subtraction passed without duplicate grants.
- `storage-history03`: backup recovery, corrupt/unknown record refusal and
  finished-run history safeguards. This does not establish a complete exit flow.
- `checkpoint-sentry21`: JSON snapshot validation, native resource/weapon/timer
  restoration, three friendly Titan reconstruction and exact deployed sentry
  reconstruction. Oversized health and malformed data are rejected. The sentry
  restore keeps native refund handling and does not count another placement.
- `next-core-duration03`: real Brute4 Barrage activation, firing and recovery in
  normal, 2.25x duration and Encore cycles, with exactly one Aftershock per cycle,
  expired Core Guard, exact inventory, main-gun/ordnance/borrowed-shield use and
  disembark recovery. Native Arc slow refresh uses the soul and the engine's
  quantized status value; multiplicative Guard/Defense/Gate also passed.
- `checkpoint-effects06`: fresh Homestead Easy native listen test. Spent sentry
  shields, drone health/ammo/chassis context and independent remaining lifetimes,
  walls without another Field Repair, and flight without replayed lift-off passed.
  JSON Pilot cooldown keys, short remaining Stim, cloak cleanup and Phase Shift
  expiry passed. Complete snapshot/friendly reconstruction and existing 39-ID
  asset/control/augment checks also passed. Both checkpoint markers and the final
  player marker are present; no native compile/script errors. The test profile
  was removed and only the exact test-owned process was stopped.
  `packaging-checkpoint-effects.json` matches all 1,231 installed mod files;
  219 local source files and 50 upstream overrides verify.

Failed runs remain failures. Early profile/checkpoint runs exposed native UI/cache,
script typing, engine health bounds and test assumptions. Barrage duration runs
`01` and `02` failed; `03` fixes the target setup and passes all required markers.
These were isolated test profiles, not the user's saves or running game.

Complete wave resume remains unfinished: deployed traps/decoys and other active
controllers, dead-player/native inventory reconstruction, match metadata and
verified exit/resume lifecycle still need implementation and checks. Physical
controls, balance, full matches, natural retries and LAN remain player tests.

## Monarch Encore and retry cash: 2026-10-12

Approved changes are installed in the live profile. Fresh Homestead Easy listen
fixture `encore-retry-04` passed, with native UI/queue and explicit cash/Monarch
completion markers and no native script errors. Logs/status are local under
`.fd-preparation/test-results/fd-shared-upgrades-2026-10-12`.

- Cash bookkeeping: only actual credited combat earnings are removed on failure;
  earlier cash, purchases, cash rewards and once-only wave claims remain. Repeated
  failures, the 5000-coin cap, spending beyond earlier funds, bank transfers,
  disconnected run state, cleared-wave earnings and late combat rejection passed.
  These calls exercise the production bookkeeping; natural Harvester loss, bank
  buttons and real two-human disconnect/reconnect remain player checks.
- Real Monarch player and native Upgrade Core attack callback: paid levels 1/4/10
  and capped use keep their progression/healing/full shields. Encore adds 50% max
  shields without health healing, upgrade/stat steps or random rolls; stored 300%
  charge remains and no new Encore is granted. Shield cap/Second Wind also passed.
  Leadwall backup accepts the missing Monarch reload modifiers added in this fix.
- Source manifests/44 upstream overrides, Git diff whitespace and all PowerShell
  runner parsing passed. Native fixtures do not confirm physical inputs, balance
  during real combat, full matches or natural retries.

Earlier attempts remain failures: `encore-retry-01` produced no native completion
evidence; `02` exposed a missing spawn step in the new transfer fixture; `03`
exposed missing Monarch reload modifiers on the Leadwall backup. All four temporary
profiles were removed; only test-owned processes were used. Saving stays paused.

## Shared-upgrade rework: 2026-10-12

Local.FDRoguelike/Local.FDPowers 0.7.0, schema 9, is installed. Raw logs/status
files are retained locally in
`.fd-preparation/test-results/fd-shared-upgrades-2026-10-12`.

Focused native checks passed:

- Shared state, keys/timers, five 400-coin ranks, half-up capacity rounding,
  Scorch steps, Pilot ammo cost/three throws, invalid/full/insufficient purchases,
  card revisions/openings/repeated claims and once-only wave markers.
- All nine chassis weapon/cooldown modifiers, ammo/charge preservation and native
  Monarch upgrades/final reload step. Pool reachability is 32 on six types, 30 on
  Northstar and 31 on Ronin/Monarch; excluded IDs are intentional compatibility.
- Live Pilot/Titan grunt gains of 2.5%, 5% with the shop and 10% with an independent
  fixture 2x; direct gain multiplied once and restored charge untouched. All five
  selected difficulties passed through the production Solo Start path.
- Native damage callbacks: guns/melee and synthetic owned Core/smoke/trap events,
  ownerless friendly exclusion, Titanless suppression, and Defense/Gate leaving
  14% of each difficulty's native damage. Synthetic events do not prove actual
  projectile, trap, smoke or drone combat across every life/type change.
- Native duration/instant Core spending, 400% storage, free half-normal Encore,
  no chain and duration restoration. Real Brute4 Barrage firing/recovery passed
  with three guns, normal/scaled/Encore cycles, main-gun fire, native ordnance,
  borrowed shield use and exact disembark inventory.
- Native reward/shop controls and distinct reroll targets; native announcement
  completion/interruption and serial processing. Physical appearance/focus and
  all real category-acquisition playback remain player checks.
- Paused-saving/selection checks: ignored stale saves, disabled writer, retained
  retry state, independent 60s friendly deadlines and one-time retry refill on
  all nine Titans. Existing save files were preserved.

The native speed API did not expose stance speeds. The engine accepted the sprint
modifier, but physical sprint/walk/dash measurement remains manual. Full matches,
real lost-wave retries, all attacks/animations, reconnect and two-human LAN remain
unverified. Saving/automatic resume remain disabled.

Source hashes, 43 live dependency overrides, documentation links and PowerShell
parsing passed. A pinned build matched all 1,223 installed mod files after text
line-ending normalization. Failed attempts are retained as failures; temporary
profiles/caches were removed. No commits or uploads were made.

## Repository preparation: 2026-10-10

- Five local mods / 188 files verified against their source manifests.
- 34 live dependency overrides are tracked directly and assembled with pinned archives.
- All 1,200 built mod files matched the installed setup, normalizing text line endings.
- Ten PowerShell files passed parsing; all repository documentation links and runner fixture paths passed.
- The earlier source-snapshot installer passed in an isolated fake game folder,
  preserving the original profile/startup arguments and creating the default-profile
  junction. That installation test predates the game-folder conversion; the relocated
  helper was parsed and its startup-source path checked, not deployed to the real game.
- Git add dry-run included 323 project files, including 222 live mod-source files;
  it excluded caches, generated profiles, unmodified dependencies and runtime data.
- The existing installed game profile and its default junction were preserved.

The build used the original downloaded archives and their recorded SHA-256 hashes.
Live network downloads and a second-PC installation were not exercised. Native
gameplay runners were relocated and parsed, but not launched for this task.
