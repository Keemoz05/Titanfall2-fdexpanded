> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Friendly Titan patrol and rooftop-target check

Version: Local.FDNativeTitans 0.3.0, 2026-10-08. The user performs gameplay checks. Native server fixtures support the implementation; they do not establish success in a real match.

1. Close the game normally. Stop the matching server with **Stop Local FD Titan Server.bat**, then use **Launch Frontier Defense.bat**. Restart both so the new scripts load. Current combined settings are Black Water Canal Hard, port 37016. The separate Manual Titan Team launchers still use Homestead Easy.
2. During quiet periods, watch both attackers. They should use different approach routes and briefly pause at checkpoints. Between waves, they should make short patrols near interception points. The Ion defender should make short rounds near its home beside the Harvester.
3. Watch attackers against high-ground Mortar Spectres. They should seek a reachable firing angle rather than continuously walking into the wall below the Spectre. When there is no usable position or movement stalls for about six seconds, the attacker should try a short recovery step and temporarily move on. The blocked target becomes eligible again after 20 seconds, or earlier if it becomes a usable native combat target.
4. Watch ground enemies and air drones interrupt quiet movement. Native combat should take priority. Check that attackers resume patrol after combat. Full native sensing/air-target acquisition was not established by the empty-server fixtures.
5. Check that the defender returns after being drawn outside its guard area. It should remain near the Harvester during quiet periods. Routes should not leave Titans repeatedly blocking the shop, player or drop zones.
6. Check a destroyed attacker's replacement and a real wave retry. Expect two attackers/one defender, no duplicate patrol controllers or Titans. Attacker types still reroll among the same six; defender remains Ion.

For a problem, use `cmd fd_titan_status` in the in-game console. The SERVER console/log reports `[FDTITAN] movement=... goal=... target=... deferred=...`, and logs each temporary target deferral. Report map, wave, Titan type and whether it was patrolling, firing or recovering. The Mortar Spectre wall-sticking issue stays open until the user confirms the fix.

Other maps have a navigation-checked local patrol fallback and need separate gameplay checks. No automatic save of exact patrol positions is added.
