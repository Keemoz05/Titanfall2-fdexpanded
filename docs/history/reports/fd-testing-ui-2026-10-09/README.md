> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Testing pause, friendly Titan replacements and UI proposal

Follow-up: the user clarified native UI extensions and the full marked Tab area over the background minimap. Those changes are installed in 0.5.2; see [native UI report](../fd-native-ui-2026-10-09/README.md). The proposal-only section below records the earlier turn and is superseded for Titan/Tab layout.

Updated: 2026-10-09 (Asia/Kuala_Lumpur). Active profile: R2NorthstarFDBots.

## Installed

- Local.FDRoguelike **0.5.1** starts a fresh custom run when a new server session begins. Main/previous checkpoint reads, previous-wave restore, wave-end snapshots/writes, final-defeat writes and diagnostic checkpoint I/O are disabled by `FDRL_LOCAL_CHECKPOINTS_ENABLED = false`. Old save files are ignored and not removed. The combined local profile/pdata snapshot is paused too. Native progression code and the framework's loadout preference files are separate from custom wave checkpoints.
- Same-session reconnect and native retry keep live augments, purchased ranks, cash, offers and reward markers. Wave completion still prepares the next reward in memory. No save/resume notices are sent. Restore persistence only after an explicit later decision; old files will still exist at that time.
- Local.FDNativeTitans **0.4.1** adds separate 60-second replacement deadlines for the defender and each attacker. Dead slots arm once; repeated checks or blocked landing points do not restart the timer. Initial drops and native retry setup stay immediate. Cleanup resets timers and never replaces allies. Destruction is observed on the normal 0.25-second check; clear landing points and the native Titanfall animation can delay actual arrival beyond 60 seconds. Defender keeps its run type; attackers reroll at replacement. `cmd fd_titan_status` includes replacement countdowns.

## UI proposal only

The user asked to see the proposed look and limitations first. No shop, scoreboard or Titan-menu layout was changed in this turn. The interactive preview has Shop / Tab overlay / Titan selection views; its icons and model area are illustrative.

- **Shop:** native FD Armory style, dark blue-grey panels, white text, orange focus accents, small category accents. Keep the three current sections. Eight upgrade buttons in two columns, rank/cost on each, short detail text below. Armory opens the existing native store; purchase prices and rules remain the same.
- **Equipped augments:** compact horizontal icon/text list above the left map/wave header, beside the minimap. Rows wrap without covering the minimap, native enemy summary or right scoreboard. Show only the equipped type's active build and its assigned ability keys. Titanless uses its pilot exception. The current compatible Titan pool can contain eight entries; future wider pools need reviewed overflow handling.
- **Archon / Brute4:** nine direct entries in normal loadout selection, initial FD selection and in-game selection; no custom submenu/button needed for either. Keep the existing Titan model/name/kit presentation. Use TitanFramework selection/validation beneath the new normal buttons, retaining native/custom build identities. Do not extend native persistent slots or replace their pdata schema.
- **Aegis:** both packages already register seven names/descriptions. Reuse Archon's text and available icons. Use native placeholder icons and short Brute4 descriptions. Focus/hover shows one effect description. Show real rank/lock status when available; otherwise clearly mark it unavailable. A description does not prove its gameplay effect.

Source evidence: framework `ui/menu_team_titan_select.nut` iterates the seven native loadout slots and separately opens `CustomTitanButton`; `ui/menu_titan_loadouts.nut` uses native slot arrays and a Modded Loadouts footer. Package `archon_TitanFrameworkInit.nut` / `TitanFrameworkInitBrute4.nut` and English localization files contain all seven Aegis descriptions. The extracted native `client/cl_scoreboard_mp.nut` exposes native show/hide behavior and scoreboard elements.

Limits: scripts/menu resources can reuse existing RUI inputs, fonts and icons. This proposal does not supply new compiled RUI artwork. Native custom icon/rank dispatch and controller navigation need menu code, not a label rename. The screenshot leaves limited space above the map header; exact bounds must be checked in game at the user's resolution. The responsive HTML preview proves its own layout only and is not an exact native rendering.

The full design is in [FD-UI-Proposals.md](../../../design/FD-UI-Proposals.md).

## Verification

The isolated plugin-free Homestead Easy fixture uses port 37017 and explicit throwing checks. `testing-pause06` passes stale wave/cash/build/profile rejection, synchronous fresh initialization, disabled writer/previous-file recovery/diagnostic I/O, retained live build/rank/claim markers through cleanup, immediate first/retry deadlines, exactly 60-second eligibility, unchanged deadlines while blocked, independent slots and a fresh timer after later destruction. Seven native defender presets and both custom Titan weapon/cooldown/Aegis registry fixtures also pass.

The final source is additionally checked on the default Black Water Canal Hard fixture. Status/log files are saved beside this report. The runner stops only its exact task-owned server; no user-launched game/server was restarted or stopped.

Preview JavaScript and browser interaction checks pass: screen tabs, focused shop effect, Brute4 selection and Aegis description, reserved minimap/header bounds, and no horizontal overflow at 1024/736/360px. `ui-preview-status.json` records results. `ui-shop.png`, `ui-tab.png` and `ui-titan.png` were visually inspected.

Earlier attempts are retained: a sandbox launch failed before script compilation; later private test declarations/boxed values were corrected. The historical selection UI/migration fixtures predate the Firepower rename and removal of starter IDs, so the current runner omits those stale cases and runs the new explicit testing-pause checks plus native Titan fixtures. The existing unused base Arc Cannon KeyValues warning remains.

Reproduce with `.fd-preparation/staging/Test-FDTestingPause.ps1 -Label <new-label> -Refresh -Phase skip -NoUI`; the explicit private fixture is `fd_testing_pause_model.nut`. Preview QA uses `verify_fd_ui_preview.cjs`. Private verification code is not installed in the active mods.

## Manual checks

1. Close the game normally and restart the matching local server using the existing launchers. Start a match with an old checkpoint present: it must begin at wave 1 with empty custom builds/ranks.
2. Choose a reward and buy an upgrade. Retry the wave: retain both, cash and the original claim marker; no duplicate free reward.
3. Destroy one friendly Titan. It must wait one minute before requesting the next drop; other living slots stay active. Destroy a second later and check its independent timer with `cmd fd_titan_status`.
4. Retry while a replacement is pending: native cleanup must produce a fresh immediate team setup, without a delayed duplicate. Check defender type retention and attacker rerolls.
5. Finish a wave, restart the server, and confirm a fresh wave-1 custom run. No new wave checkpoint or checkpoint notices should appear.

Real gameplay and elapsed respawn timing remain user checks. The UI remains at proposal stage.
