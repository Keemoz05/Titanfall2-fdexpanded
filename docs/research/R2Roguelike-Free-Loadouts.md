# Direct Titan loadout choice in R2Roguelike

This local change applies to the separate campaign mod. Open `RoguelikeLauncher.exe`.

1. Start a new run. Use the Run Setup arrows to choose any installed Titan kit.
2. At the second-kit reward, use **Previous** or **Next** to browse the other kits.
3. Select a card and press **Confirm**.

Keep the two-kit limit and the normal reward timing. Browsing is free. Existing runs keep their chosen kits.

The local changes are in `Roguelike.UI`, in `menu_run_setup.nut` and `menu_limited_loadout_choice.nut`. The broader unlock cheat stays off.

Run `node tests/runners/test-r2roguelike-loadouts.cjs`. All six focused checks passed in a JavaScript adapter. See `.fd-preparation/test-results/r2roguelike-loadouts-2026-11-01/menu-mock.json`.

**Player check.** Test both menus with the installed kits. Confirm that the chosen pair works in the next chapter and after Resume.
