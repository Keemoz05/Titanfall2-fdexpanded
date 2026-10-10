> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Native FD UI fixes — 2026-10-09

Installed: Local.FDRoguelike 0.5.3 plus local TitanFramework UI fixes. User screenshots showed small/blurry augment text, two blank initial-selection icons, BUTTON labels and overlapping Titan properties. The live client log confirmed custom hover failed with `No textEntry, label, or button element with name 'UnlockReq'` at the bridge's Hud_SetText call.

- Replace that incorrect label call with the native RUI text helper. Centralize the real custom hover preview so the fixture can invoke the same function as the menu event.
- Set native row `buttonText` directly on its RUI, preserving cached Titan names.
- Choose FD mode using the lobby flag or current playlist game mode. Only update the active information body. Explicitly hide the inactive body and its leaf widgets, including Aegis buttons; child icon/XP setup no longer leaves both bodies visible.
- Use known native FD loadout icons as placeholders: Ion for Archon and Northstar for Brute4. Keep normal selection and custom identities.
- Tab title/names use plain native 28px fonts; descriptions use 26px, white enabled labels and a darker panel. Larger text gets two-line description space. Three rows remain inside the approved upper-left bounds, above the native map/wave bar. Shop, checkpoint pause and friendly respawn rules are unchanged.

Native SERVER/UI/CLIENT regression fixture ui-regression02 passed. It seeds valid native loadouts only in the isolated profile, exercises all seven native row updates, calls actual custom hover for both types in both menus, checks FD/standard body exclusivity, Aegis focus and nonempty native placeholder assets. CLIENT Tab controls and state/hide checks also passed. The first fixture attempt found empty native loadouts in the isolated profile; the seed fixes the fixture, not user loadouts. Existing Arc Cannon and listen-server framework pilot-command warnings remain.

Unlike the prior fixture, this check invokes the actual hover path that crashed in the user's game. Native checks do not establish rendered visual quality. Restart game and server normally; confirm names, hover, Aegis layout, icons and full Tab lists at the user's resolution. Only exact task-owned verification processes were stopped. No test code is installed in active mods.

Backups: `.fd-preparation/backups/fd-native-ui-fixes-20261009`. Reproduce with `.fd-preparation/staging/Test-FDNativeUI.ps1 -Label <unique> -Refresh -Phase skip -NoUI -Client`. Ports 37017/37019. Changed file hashes are in installed-files.json.
