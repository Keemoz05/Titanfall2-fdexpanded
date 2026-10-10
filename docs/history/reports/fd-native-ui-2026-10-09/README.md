> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Native FD UI extension — 2026-10-09

Installed in R2NorthstarFDBots: Local.FDRoguelike 0.5.2 and a local extension to TitanFramework 2.4.5. This follows the user's clarification to extend existing game UI. Shop layout remains unchanged and flexible.

## Changes

- Archon and Brute4 are rows 7/8 below Monarch in the normal Titan selection and edit lists. The normal initial FD row has nine buttons. Separate custom selection footers/button are removed or hidden. Existing framework model previews, validated loadout commands, kit editors and preference files are reused. Native persistent slots stay at seven. Each row uses the lowest numbered saved framework kit for that type; existing kits are retained. Returning from ready mode keeps the selected custom type.
- Archon's seven registered Aegis descriptions/icons are reused. Brute4 has native Northstar placeholder icons and descriptions marked Placeholder. Existing rank/lock behavior remains; this does not add independent custom Aegis progression or establish combat effects. Normal list panels show descriptions on rank focus; the existing per-Titan kit editor also uses the descriptions. Correct child/parent focus IDs are used.
- Equipped augments use added read-only controls in the native scoreboard resource, with native fonts/icons and native Tab callbacks. Use the full marked upper-left area over the background minimap. At the native 1920×1080 scale, bounds are x24–1104 / y24–374, above the map/wave bar. Three columns wrap into at most three rows. Show current type, names, short effects and assigned keys. Empty builds clear stale entries; Titanless shows its pilot exception. Server packets include only the equipped build. Creation uses the normal post-HUD client callback and buffers earlier packets.
- Wave loading/saving remains disabled from 0.5.1. Friendly NPC replacement remains 60 seconds from 0.4.1. These rules are unchanged.

## Verification

Native SERVER, UI and CLIENT compilation/initialization passed in isolated plugin-free profiles. The native-ui10 fixture passed native direct rows/independent kit indices, all seven Aegis controls and nonempty explanations for both Titans, nine team buttons, and hidden separate selection button. Actual CLIENT Tab controls passed owned/key data, empty/type-switched builds, Titanless, unrelated grant packets and hide behavior. The final fixture also passed rank focus checks and the default Black Water Canal Hard SERVER fixture; its CLIENT/UI local-map fixture uses Homestead Easy.

Earlier attempts and corrected compile/runtime errors are preserved in the testing UI report folder. They caught an incompatible payload ternary, a UI-only asset conversion, premature HUD creation and callback typing. The existing unused base Arc Cannon KeyValues warning and framework pilot-loadout command warnings in the listen-server fixture remain. These are not gameplay validation.

Tests use ports 37017/37019 and exact task-owned processes. User-launched game/server processes were left alone. No diagnostic code is installed in active mods. Reproduce with `.fd-preparation/staging/Test-FDNativeUI.ps1 -Label <unique> -Refresh -Phase skip -NoUI -Client`. Native game resources were extracted through the existing VPK tool; original VPKs were not edited.

## Manual checks

Restart the server and game normally after source changes. Check Archon/Brute4 selection before a match and during play, edit both kits, switch back to a native Titan, and return from ready mode. Check Aegis hover and controller focus. Check empty/full Tab lists at the actual resolution: no overlap with the map/wave bar, enemy summary or right scoreboard. Confirm selection, model/kit behavior and Aegis effects in combat. Screenshots and real gameplay remain user checks; native fixture passes do not prove visual fit or combat success.

Backups: `.fd-preparation/backups/fd-native-ui-20261009`. Changed file hashes: `installed-files.json`.
