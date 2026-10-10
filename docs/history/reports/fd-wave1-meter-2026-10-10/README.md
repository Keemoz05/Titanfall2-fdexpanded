> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Wave-1 Titan meter — 2026-10-10

Follow-up: the later retry-health trace found that higher-priority Northstar.Custom supplies the active FD override. The same authorized wave-1 change is now applied there, retaining Live Fire map restrictions. See the [retry health report](../fd-retry-health-2026-10-10/README.md).

User requested Titan meter charging from wave 1. Installed in the active R2NorthstarFDBots profile.

Changed `Northstar.CustomServers/mod/scripts/vscripts/gamemodes/_gamemode_fd.nut`: `StartFDMatch` enables meter gain on entering Playing, including retry. Removed the first-wave meter-disable call from pilot respawn. Existing wave incoming/completion callbacks still control passive gain. Kill rewards, rates, initial charge, later-wave free Titan grant and Titanless restrictions remain unchanged. Local checkpoints remain disabled.

Verification: source checks confirmed both changes and retained Titanless exclusion. Isolated Homestead/Easy server fixture `wave1-meter01` compiled and completed the existing native/model checks with no compile/script errors. Only its exact task-owned process was stopped; user processes were left alone. This empty-server fixture does not prove player meter gain. Check kill/passive gain, respawn and full-meter Titan calling in wave 1 after restarting through the normal launcher.

Original source: `.fd-preparation/backups/fd-wave1-meter-20261010/_gamemode_fd.nut`. Verification log/status are beside this report. The existing unused base Arc Cannon KeyValues warning remains.
