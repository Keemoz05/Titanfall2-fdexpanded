> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Friendly Titan AI update

Date: 2026-10-08 (Asia/Kuala_Lumpur). Installed: **Local.FDNativeTitans 0.3.0**. User-authorized patrol and elevated-target work. Gameplay confirmation is pending.

The user reported attackers firing/walking into walls below Mortar Spectres on higher ground. This issue is recorded in [FD-Roguelike-TODO.md](../../design/FD-Roguelike-TODO.md) and remains open until the user confirms the result in play.

## Installed behavior

- Attackers use separate Black Water Canal/Homestead patrol lanes when quiet. Between waves they make short rounds near interception points. Checkpoint pauses last three seconds. The defender makes short rounds within 300 units of its existing home.
- Ground goals must be Titan-reachable. Mortar Spectres/elevated enemies use reachable stand-off firing positions with a clear shot from Titan eye height and a conservative upward angle. Shooting straight up from below a roof is rejected.
- Six seconds without approach progress while lacking a shot, or an obstructed arrived firing position, defers that target for 20 seconds and tries a short recovery step. A deferred native enemy with a usable shot can become eligible earlier. Invalid/occupied patrol points are skipped; safe waiting is allowed when no point is usable.
- Native combat takes priority over quiet patrol, including air enemies. `cmd fd_titan_status` now also prints movement mode, goal, target and deferred-target count.

Existing native combat, health/loadouts, the Ion defender, six-type attacker rerolls, replacement timing and no-player-slot setup remain. The seven-type defender/save integration is separate later work. Other maps use a local navigation-checked fallback and remain unverified.

## Verification

| Map / final evidence | Result |
| --- | --- |
| Black Water Canal log (local evidence archive) / status (local evidence archive) | 26 checks passed. Three reachable checkpoints per attacker lane. Native patrol fixture moved about 751 units over five seconds. |
| Homestead log (local evidence archive) / status (local evidence archive) | 26 checks passed. Three reachable checkpoints per attacker lane. Native patrol fixture moved about 1268 units over five seconds. |

Checks cover native compilation/APIs, ownerless team-3 creation, reachable route candidates, guard bounds, real map-wall traces, synthetic elevated Mortar Spectre firing goals, rejected targets, recovery decisions, a supplied live air-target interruption decision and death-state cleanup. No script compile/runtime errors were detected. An Arc Cannon KeyValues asset warning also appears in the logs; this is not an all-assets-clean claim.

Limits: fixtures ran on empty Easy servers. Actual native air sensing/acquisition could not be established there, so the air test supplies a live enemy to the patrol decision. Full route traversal, real rooftop kills, all six classes, Hard combat, replacement, guard return and real retry cleanup remain user checks. Native startup logs do not establish gameplay success.

An early Homestead lane had only one reachable checkpoint; it was replaced and the requirement raised to at least two. Earlier labels also cover fixture declaration order, empty-server air sensing and native log buffering. Only the final labels above are acceptance evidence.

## Files and isolation

- Gameplay source/metadata: `R2NorthstarFDBots/mods/Local.FDNativeTitans`. Its 0.3.0 enabled-mod entry is explicit; other entries were preserved.
- Runner/fixtures: `.fd-preparation/staging/Test-FDTitanAI.ps1` and `fd_titan_ai_verify.nut`. Fixtures are appended only in task-owned test profiles, never in the active mod.
- Backup: `.fd-preparation/backups/fd-ai-patrol-20261008`.
- Tests used separate profiles and port **37018**, with plugins disabled. All exact task-owned processes were stopped; user-launched game/server processes were left alone. No launcher/settings or other gameplay mod was edited for this task.
- Summary (local evidence archive) records source hash, final fixture results, matching installed/latest-tested source, unchanged other-mod snapshot hashes and cleanup.

Next: restart server and game normally, then follow the [short manual guide](manual-test.md).
