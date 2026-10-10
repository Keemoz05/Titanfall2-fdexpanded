> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# In-game Solo Frontier Defense

Installed 2026-10-10: Local.FDSolo **0.1.0**, Local.FDRoguelike **0.5.9 / schema 6**, plus small native menu and TitanFramework changes. Run checkpoint reads/writes remain disabled.

## Play

Open **NorthstarLauncher.exe** normally. Choose **Solo Frontier Defense**, beside **Launch Northstar**, then Map → Difficulty → Start. The normal profile folder now points to the existing FD setup; no shortcut is required. Match hosting happens inside Northstar. The normal online Northstar entry remains available and requests token consent when clicked.

The new screen uses native controls, fonts and existing map artwork. It offers all 12 installed FD maps and Easy, Regular, Hard, Master and Insane. Last map/difficulty use archived player preferences, separate from run saving. Default is Black Water Canal / Hard.

Each accepted Start loads a new listen-server VM and a fresh custom run. Double Start is blocked. Native wave retry retains the current run and keeps the existing retry-Titan refill. Leaving as host ends the match; leaving as guest keeps the host running. Native postmatch return reopens selection. Public listing stays off, minimum players stays one, and existing test prices/pacing/playlist overrides remain in use.

## Friends through LAN/direct address

The host's pause-menu **LAN address** option shows the detected address and configured hosting port. Guests launch the same FD profile/mods, open the console and enter `connect ADDRESS:PORT`. Default port is 37016; use the address shown in your current match.

Northstar binds UDP before UI scripts run. Changing `hostport` alone does not rebind it, and a busy dual-stack port silently moves the engine to the next port. Direct launch uses `-port 37016 +hostport 37016` in `ns_startup_args.txt`; close the old dedicated server before launching to keep that port free. Edit both port values and restart to use another port. The optional `Northstar.lnk` still offers a port/existing-game preflight. Direct launch bypasses that preflight, so an occupied port can make the shown LAN port inaccurate. The `.nut` menu does not launch external processes.

This path enables Northstar insecure connections and does not require Northstar masterserver authentication. The existing FD playlists allow four humans including the host; the three NPC Titans remain separate. No firewall/router/Steam/EA settings were changed. Direct joining from another computer remains a manual check.

Nonzero UIDs retain personal state through reconnect and concurrent duplicate UIDs are rejected instead of merging builds. Missing/zero UIDs use separate name/occupied-slot identities. A released name slot can be reused on reconnect; clients with identical names and no stable UID have limited identity evidence. The team defender roll is shared across players and retained when a guest joins or a player leaves.

## TitanFramework command issue

The commands were registered. The warnings came from handlers returning false for valid incomplete/duplicate Titan batches and empty pilot slots. Northstar treats false as an unhandled command.

The local repair accepts valid buffered/duplicate batches, accepts an empty pilot slot as a clear operation, validates slot bounds, and uses CLIENT as the single full-Titan-kit sender. Selection stays synchronized through the existing framework path. Malformed requests are still rejected.

`transfer07` passed actual server acceptance and selection of Brute4, including its correct primary weapon and all ten empty pilot slots. `menu06` repeated the same transfer through the production Start button. Neither passing log has TitanFramework unknown-command warnings. The separate native `ClientStatus` and `AllDialogueFinished` warnings remain; those are not framework registration failures.

## Native checks

| Check | Evidence |
| --- | --- |
| Native selection/editor/reward regression, cleared session UI and actual kit transfer | `transfer07-startup.log`, passed |
| Production Start without online consent, duplicate guard, invalid preferences/port, prelaunch cancel | `menu06-startup.log`, passed |
| Three fresh starts, same/changed map, cash/build/rank reset, production retry preparation retention | `menu06-startup.log`, passed |
| Host exit and native Postmatch return reopen usable selection | `menu06-startup.log`, passed |
| Native offline identity allocation, released-slot reuse, separate personal state, shared defender | `menu06-startup.log`, passed |
| Normal shortcut loads FD UI, binds UDP 37016 and reuses the game, without starting a match | `default-launch-startup.log`, `default-launch-status.json`, passed |
| Bare NorthstarLauncher.exe, no arguments: FD menu at title screen, actual UDP 37016, no retired plugins | `bare-launch-startup.log`, `bare-launch-status.json`, passed |
| Busy dual-stack UDP port rejected; free-port retry allowed; existing processes unchanged | `launch-preflight-status.json`, passed |
| All 60 map/difficulty initializations and native menu bounds | `sweep01-startup.log`, passed |
| Natural Playing state, living pilot/Harvester, exactly three NPC friends and selected Archon/Brute4 Auto-Titan hotdrops | `playing01-startup.log`, passed on Homestead Easy and Black Water Canal Hard |

Native fixtures do not prove mouse/controller appearance, player combat, a real lost-wave retry, complete victories/defeats or a second human LAN connection. Follow [manual-test.md](manual-test.md).

The earlier `sweep01` and `playing01` fixtures bound the engine's default UDP 37015 even though their UI requested 37019. Their map/VM/game-state evidence remains valid; they do not prove the displayed LAN port. Later fixtures use explicit launch ports. The `busy03` diagnostic established the silent increment that the launch preflight now prevents.

## Files and rollback

After the user's updated launch preference, `R2Northstar` is a Windows directory junction to `R2NorthstarFDBots`. The original stock folder is preserved as `R2NorthstarStock`; its content hashes were checked after moving. The baseline launcher selects it explicitly and ignores the FD startup arguments. `ns_startup_args.txt` now supplies the normal FD launch flags and port. Retired FD plugin DLLs are preserved under `.fd-preparation/backups/fd-normal-launch-20261010/retired-fd-plugins`, outside the active plugin folder. No executable or DLL content was changed. Existing dedicated batch launchers remain fallback tools.

Normal-launch rollback: remove only the `R2Northstar` junction (never recursively delete its target), rename `R2NorthstarStock` back to `R2Northstar`, and restore the startup file and baseline launcher from `.fd-preparation/backups/fd-normal-launch-20261010`. Leave retired plugin DLLs outside the active folder for plugin-free FD use.

Source backups: `.fd-preparation/backups/fd-solo-menu-20261010`, with hashes in `before.json`; `installed-files.json` records the current files. The original source copies were hash-checked. The Roguelike metadata rollback restores version 0.5.8 from 0.5.9; that reconstructed metadata is marked in the manifest. New mod: `R2NorthstarFDBots/mods/Local.FDSolo`. Native wiring is in Northstar.Client `_menus.nut`, `panel_mainmenu.nut`, `menu_main.nut` and `menu_ingame.nut`; framework changes are in its persistence sender/receiver and FD bridge. No compiled asset or executable was edited. Tests use copied profiles, disable plugins and stop only their own exact processes.

Early diagnostic runs found declaration/type errors, buffered verdict logging and a test hook that replaced Titanfall's single menu-open handler. Those were corrected before the passing tests. The passing lifecycle fixture preserves the native handler. Diagnostic source stays under `.fd-preparation/staging`; it is not installed in active mods.
