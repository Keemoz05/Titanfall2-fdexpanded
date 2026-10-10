> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Menu overlap and input fix - 2026-10-09

Installed: Local.FDRoguelike 0.5.4 and local TitanFramework changes. The screenshot showed augment cards over the Archon kit editor, with editor controls above the card layer. The live log showed rewards interrupting native passive/class menus.

- Defer reward opening while native menus or dialogs are active. The periodic server update opens pending cards after setup closes. Open cards over gameplay with their own menu stack; raise their native Frame display layer above the editor. Native card layout and click controls stay the same.
- Add reward Back. It closes without granting; periodic updates respect dismissal for the same wave/type. Opening Armory or requesting a reward restores the same cards. The server still requires a valid claim before the next wave.
- Hide and disable the editor rename field, remove its focus handler, remove the delete footer and unused rename/delete callbacks. Remove the obsolete delete navigation target.
- Show Archon/Brute4 by Titan type instead of a saved custom kit alias such as Wraith. Do not rewrite saved kit data.
- Apply exclusive FD/standard property bodies to the actual Titan kit editor, not only the selection list. Detect installed fd_* playlists as well as the native lobby FD flag. Hide inactive leaf controls after updates.

Native SERVER/UI/CLIENT fixture `menu-isolation05` passed, with no script/compile errors. Logs and status are alongside this report. It opens both custom editors and checks native Back, reward deferral, hidden rename, stale alias handling, standalone enabled cards, reward Back/reopen and single submission. Existing native hover/Aegis/placeholder and CLIENT Tab checks passed too. Delete removal is also checked in installed source/resources. Existing Arc Cannon KeyValues and listen-server framework command warnings remain.

Earlier attempts corrected diagnostic declaration order, an unthreaded wait, post-connect setup timing, the selected Titan fixture index, and the fixture's incorrect Particle Wall ID. The successful fixture uses the installed `legion_wall` catalog ID and waits for native persistence/model setup. This replaces the previous hover-only regression for this reported path. Only isolated task-owned processes/profiles use diagnostic code; all exact fixture processes were stopped.

Restart game and server normally to load installed changes. Confirm card clicks, native Back, absence of rename/delete/Wraith and clean editor rendering at the user's resolution. Native script checks cannot prove rendered appearance or player gameplay. Local checkpoint loading/saving remains paused; friendly respawn timing and the shop layout are unchanged.

Backups: `.fd-preparation/backups/fd-menu-input-fix-20261009`. Reproduce with `.fd-preparation/staging/Test-FDNativeUI.ps1 -Label <unique> -Refresh -Phase skip -NoUI -Client`, ports 37017/37019. No diagnostic code is installed in active mods.
