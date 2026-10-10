> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Retry Titan health — 2026-10-10

Installed Local.FDRoguelike **0.5.7**, schema 6 unchanged, in R2NorthstarFDBots.

The active Northstar.Custom FD flow cleared `file.waveRestart` before passing it to `FDRL_PreWave`, so that callback always received false. It now captures and passes the real flag. Retry preparation arms one refill for each non-Titanless player. After normal build/Monarch restoration and stat application, the player's Titan or Auto-Titan receives full health and shields at its current upgraded maximum. Drop/embark actions defer the refill until stat restoration can complete. Consuming the marker prevents later damage, periodic refresh or transfer from healing again. New-wave preparation, cleanup and disconnect clear stale markers. No run ownership/progression or checkpoint I/O rule changed.

During this trace, the active Northstar.Custom override was found to retain the wave-1 meter restrictions despite the earlier lower-priority Northstar.CustomServers patch. The already-authorized charging change is now applied to the active override, preserving Live Fire map restrictions and Titanless exclusion.

Validation: `retry-health02` passed native SERVER compilation and explicit entity assertions for Ion, Scorch, Northstar, Ronin, Tone, Legion, Monarch, Archon and Brute4 on **Black Water Canal / Hard**. Each test used damaged health/shields, increased capacity through health rank 3 and shield rank 2, checked ordinary refresh preserves damage, checked cleanup cannot consume a refill, verified 100% upgraded health/shields, and verified later damage remains. Existing model/Monarch/custom kit/save-pause tests also passed. Source checks confirm retry capture precedes flag clearing and the active wave-1 meter restrictions are removed. Only exact task-owned verification processes were stopped; user game/server processes were left alone.

Limits: the fixture uses native NPC Titan entities and directly exercises the production stat/refill functions. It does not prove physical player drop/embark timing or the complete Harvester-failure retry flow. After restarting game/server normally, damage a Titan, retry the wave, check full health/shields and retained build, then take damage and embark/disembark to confirm no repeated refill.

Evidence: `retry-health02-startup.log` and `retry-health02-status.json` beside this report. Earlier `retry-health01` stopped on an unrelated native Ion weapon modifier error because the fixture applied custom cooldown-rank checks to native Titans; the final native cases use health/shield ranks only. The existing unused base Arc Cannon KeyValues warning remains. Original source backups are in `.fd-preparation/backups/fd-retry-health-20261010`.
