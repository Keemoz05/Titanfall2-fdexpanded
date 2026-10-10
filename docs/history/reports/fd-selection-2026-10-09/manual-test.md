> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Short defender and custom Titan test

Restart both the server and game using the normal launchers. Normal settings remain Black Water Canal Hard, five waves. If startup stays at the menu, use the in-game console: `connect 127.0.0.1:37016`.

1. At the initial FD Titan screen, open **Modded Loadouts**. Select **Archon** or **Brute4**. The kits should already exist. If the framework shows its first-use welcome message, close it and continue. Check the selected Titan name and preview.
2. Call the Titan normally, embark and test primary, three abilities, core, HUD and normal movement. Test both Titans. Confirm no base Ion/Northstar weapon replaces the custom primary.
3. While a pilot, buy a reload or ability rank. Check the change on the custom Titan. Switch to a native Titan and back; builds and purchased Titan ranks should stay separate. Pilot ranks remain shared. Test changing the next selected type while the old Titan is still alive.
4. Use `cmd fd_titan_status`. Note the defender's type. Let it fight, return to the Harvester and be destroyed. Its replacement must keep that type. Attackers may change type as before. Monarch's guard combat needs particular attention.
5. Finish a wave. Note defender type, selected kit, custom ranks/builds, cash and Harvester health. Close normally, stop/restart the server, then join the same map/difficulty. The checkpoint should resume automatically as a full-health pilot with no Titan. Call the Titan; its selected custom kit/build should return. The defender must keep the recorded type.
6. Test a real retry: retain defender type, custom ranks/builds and offers without a duplicate free reward. A fresh run may roll any of the seven native defender types, including Ion.

Old schema-3 saves never had a real defender roll. Their first load with this update rolls once. Changes since the last wave-end checkpoint retain the existing rollback rule. Changing map/difficulty starts a different custom run.

Report the screen or action that fails and any console error. `cmd fd_rl_status` and `cmd fd_titan_status` print detailed state in the server log. No diagnostic spawn command is needed for normal play.
