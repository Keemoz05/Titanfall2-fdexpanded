> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# FD expansion research and tests

Date: 2026-10-07 (Asia/Kuala_Lumpur).

The user authorized feasibility tests for Archon, Pilotable Reaper, Brute4 and reuse of existing units/story bosses. No reward/shop UI or gameplay integration was implemented in the active profile.

| Test | Outcome | Evidence |
| --- | --- | --- |
| Archon 1.7.1 + Brute4 1.8.15 + TitanFramework 2.4.5 | Compiled; both classes registered and correct primary weapons equipped on NPC fixtures. | Log (local evidence archive), status (local evidence archive). |
| Pilotable Reaper 1.4.0 | Compile failure: undefined `TitanPlayerHotDropsIntoLevel` in Reaper's replacement-Titan override, line 689. | Log (local evidence archive), status (local evidence archive). |
| Native friendly units | All 23 selected representative settings created on team 3; no detected script errors in the corrected run. | Log (local evidence archive), status (local evidence archive). |
| Native FD boss variants | All seven created with their class weapons. Campaign AI constant false; model skins observed as 0. | Log (local evidence archive), status (local evidence archive). |
| Original story boss API | Expected availability probe failed to compile: undefined `GetBossTitanData`. Original story boss system cannot be called directly in this FD context. | Log (local evidence archive), status (local evidence archive). |

All tests used isolated copies of the matched FD mods and existing helpers, hidden dedicated servers, Homestead Easy, port 37017 and `-noplugins`. Task-owned PIDs were 28916 (initial profile setup failure, stopped), 3244 (bosses, stopped), 34720/36028/36692 (custom fixture attempts, stopped), 24036/14856 (unit fixture attempts, stopped), 18616 (Reaper, exited on compile failure) and 17952 (campaign API, exited on compile failure). No user processes were stopped.

Initial fixture setup issues were corrected: copied the profile-local Northstar DLL; used native NPC AI settings for custom Titan base classes; gave infantry weapons after `DispatchSpawn`; retained native unit fixtures until server shutdown to avoid invalidating their startup threads. Final logs linked above supersede those fixture attempts. Raw attempts remain in archived research profiles.

The Arc Cannon KeyValues warning appeared in the baseline boss and unit runs as well as the custom run; it predates these packages. No claim is made that every warning is absent.

These tests prove compilation, registry/equipment or immediate creation only. They do not prove player selection, client assets, controls, combat, orders, aircraft routes, native special abilities, repeated buying, cleanup over time or full campaign boss encounters. Reaper failed before gameplay could be tested.

Planning artifacts: [UI proposals](../../../design/FD-UI-Proposals.md), [unit catalog](../../../design/FD-Unit-Catalog.md), all 144 installed native AI settings (local evidence archive). Diagnostic sources and staged packages: `.fd-preparation/staging/fd-expansion-2026-10-07`.
