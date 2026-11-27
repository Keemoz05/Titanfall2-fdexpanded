# Command, Pilot and Evolution verification

- `profiles-pointer-03` reproduced a missed Save click. `profiles-pointer-08` passed 21 real mouse inputs, including Back after mode selection. `ui-polish-06` checked naming, separate saves and legacy Profile 1.
- `ui-polish-command-04` passed order labels, blocked-upgrade text and native text fit at 1280x720.
- `profiles-delete-native-03` checked the confirmation, inactive profile save cleanup, automatic profile switching, and first-profile setup after deleting the last slot.
- `reinforcements-card-05` passed the Command Centre checks at 1280x720. In-game captures show the Infantry card with Inbound and Resupply text. The client received the friendly minimap state for all four Mortar Hunters.
- `ui-polish-trials-03` passed progress, completion, Retry, Resume, native Railgun weak points and Tone's 1.5x Salvo damage and radius. `ui-polish-salvo-01` timed out before match load.
- `slide-retain01` passed sprint-to-slide speed retention. `nuclear-four01` passed four-second charge, early-fire guards and magazine cost. `issues05` passed focused borrowed-power callbacks. These checks used controlled inputs.

Find logs and screenshots in `.fd-preparation/test-results`, including `fd-profiles-menu-2026-10-29`, `fd-command-2026-11-05` and `fd-combat-2026-11-07`. See [runner instructions](../../tests/README.md).

**Player checks.** Use physical mouse, keyboard and controller input. Test name entry, Delete, Command tooltips, and minimap icon readability when friendly units overlap. Test host and guest authority, trial notices beside wave banners and evolved Salvo visibility. Test movement and borrowed powers during combat.
