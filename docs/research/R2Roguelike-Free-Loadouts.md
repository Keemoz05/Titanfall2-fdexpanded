# R2Roguelike: direct Titan loadout choice

Installed locally on **2026-11-01**, at the owner's request. This change is for
`R2Roguelike` and `RoguelikeLauncher.exe`. It does not change FD Expanded.

## How to use

1. Restart R2Roguelike with `RoguelikeLauncher.exe`.
2. Open a new run's **Run Setup**. Use its existing arrows to choose any installed
   Titan kit, including Archon and Brute when their mods are enabled.
3. At the normal second-kit campaign reward, use **Previous** and **Next** to
   browse all remaining kits. Select a card, then press **Confirm**.

There is no reroll cost, limit or random selection for the second kit. The
existing two-kit limit, second-kit reward timing, combat and equipment systems
remain in place. Existing runs keep their current kits. A new run lets the owner
choose a different starting kit. No saves were deleted or reset.

## Code

Only two live scripts changed:

- [menu_run_setup.nut](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.UI/mod/scripts/vscripts/ui/menu_run_setup.nut):
  the Titan loadout unlock check returns true for every registered kit. The wider
  `roguelike_unlock_all` cheat is not enabled; that cheat also affects shops,
  chip availability and upgrade checks.
- [menu_limited_loadout_choice.nut](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.UI/mod/scripts/vscripts/ui/menu_limited_loadout_choice.nut):
  the existing two cards show kits in registry order. The former reroll buttons
  move backward or forward through that list. Browsing clears the selected card.
  Confirmation rejects duplicate kits and a third kit. Small or empty lists do
  not cause random-selection loops or invalid array reads.

The launcher binary, save format and menu layout were not edited. These local
R2Roguelike scripts are outside the FD source files tracked by this repository.

## Verification

Run `node tests/runners/test-r2roguelike-loadouts.cjs` from the game directory.
All six focused checks passed. The runner copies the two scripts into
`.fd-preparation/testing`, executes their selected functions through a small
JavaScript adapter, and removes the temporary copies. Results are in
`.fd-preparation/test-results/r2roguelike-loadouts-2026-11-01/menu-mock.json`.

Coverage includes every starting kit in eight- and nine-kit registries, access to
every alternative, repeated forward/backward browsing, reopening the menu,
zero/one/two choices, confirmation data and chip-pool updates, stale selection,
duplicate prevention and callback names. No live saves or game processes were
used by the test.

This is not native Squirrel compilation or a gameplay test. The owner still
needs to check Run Setup, Previous/Next and Confirm in game, then confirm the
chosen pair works after the next chapter loads and after resuming a saved run.
