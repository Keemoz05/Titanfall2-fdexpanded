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
