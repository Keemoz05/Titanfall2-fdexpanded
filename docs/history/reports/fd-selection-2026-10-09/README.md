> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Saved defender and player Titan selection

Installed 2026-10-09 in **R2NorthstarFDBots**. User-authorized scope: random native defender, playable Archon/Brute4 through the initial Titan screen.

## Installed behavior

- Local.FDNativeTitans **0.4.0** waits for the run checkpoint to load, then spawns the stored defender through the existing native team helper. The first roll uses all seven native Titans equally: Ion, Scorch, Northstar, Ronin, Tone, Legion and Monarch. Death/retry does not reroll. The roll becomes durable with the next wave-end checkpoint. Guard, patrol, clear landing points and replacement rules are retained. Attackers still reroll among the original six types.
- TitanFramework **2.4.5**, Archon **1.7.1** and Brute4 **1.8.15** are installed and enabled on the active profile for server and client. The initial FD Titan screen has the framework's existing **Modded Loadouts** button. Named Archon/Brute4 kits are seeded into unused framework slots when missing; existing kits are kept. No new card/shop layout was introduced.
- Local.FDRoguelike **0.4.0** stores separate Archon/Brute4 augment builds and purchased ranks, distinct from their Ion/Northstar base chassis. Custom primary weapons receive the existing reload modifiers; all three abilities receive the existing cooldown ranks. Native selection clears the framework selection, and native spawn/stat refresh paths preserve explicit custom weapons.
- Schema **4** migrates schemas 1–3, preserves native offers/purchases and adds custom builds/offers. The old Ion defender field was only a placeholder; it becomes an unset field and rolls once when the migrated run starts. Wave-end checkpoints include the selected framework kit and all per-type builds. Resume restores the framework kit on the server and forwards it through the existing client/UI state channel. Resume still starts as a pilot with no Titan.
- Corrected two existing integration bugs: the engine reports integer values as `int`, while save validation expected `integer`; the Titan cooldown loop repeated the defensive slot and missed the tactical slot. New explicit tests cover both fixes.

Local.FDPowers remains **0.4.0**. Native five-wave content, test prices and Black Water Canal Hard / port 37016 launch settings are unchanged. Community Titans do not enter either NPC pool. Their supplied FD/Aegis behavior is retained, including package logic that enables their FD upgrades through the playlist setting; rank-specific balance is not established here.

## Verification

The final fixture uses explicit `FDSelectionCheck` throws. Release `Assert` can be omitted by this engine, including argument side effects; older PASS lines alone are not sufficient evidence for every old assertion.

Passed in isolated plugin-free profiles on port **37017**:

- 100 seeded defender rolls cover all seven outcomes. Repeated replacement/retry reads do not advance the seed; JSON round trips retain the same defender. Community defender IDs are rejected.
- Schema 1/2/3 migration, native paid-rank/offer retention, custom offers and separate custom/native builds. Full Archon/Brute4 checkpoint JSON round trips validate; malformed custom filenames are rejected.
- Native creation/equipment for all seven defender presets, team 3, no player owner and non-capturable souls. Earlier attempts also used the actual team helper successfully for all seven.
- Both seeded custom kits pass the framework's server field validators. Their snapshot round trips retain class, primary weapon and kit. Native refresh preserves custom weapons. Spawn equips Archon's Arc Cannon/Storm Core and Brute4's Quad Rocket/Barrage Core.
- Maximum custom reload and all three cooldown-slot settings, plus the real production stat application/removal path. Both custom Aegis registries contain seven upgrades.
- Existing typed roguelike UI/client stubs execute. Native UI compiles and initializes with the installed packages at the main menu.

Primary evidence: `final-homestead02-startup.log` / status, `final-black-water-canal-startup.log` / status, and `installed-final-startup.log` / status. `client-nslog2026-10-09 01-22-28.txt` records native UI startup. `connected-client-client.log` records a second UI startup; command-line `+connect` stayed at the main menu, so it did not establish CLIENT-map compilation or a visible initial FD screen.

An existing KeyValues warning for the unused base `mp_titanweapon_arc_cannon.txt` remains; the same warning appears in the 2026-10-07 custom Titan report. The tested Archon weapon is the separate `mp_titanweapon_archon_arc_cannon`, which equips and accepts its modifiers.

Early attempts caught typed fixture errors, custom spawn loadout replacement and an incorrect test slot alias. Empty-server waits also stopped advancing before fixture completion; the final fixture runs at entity load without simulation waits. Attempt logs remain as diagnostic history. All task-owned server/client processes were stopped by exact identity; user-launched processes were left alone.

## Gameplay still required

See [manual-test.md](manual-test.md). The user must confirm the visible initial selection, CLIENT map connection, controls/HUD/cores, combat, embark/death/replacement, native switching and real wave-end restart/resume. Model/weapon/UI-startup checks do not prove those outcomes. Existing patrol/wall-sticking and wider roguelike gameplay checks remain open.

## Files and recovery

Installed source inventory, package hashes and fixture-source comparisons: `installed-files.json` and `verification-summary.json`. `source-changes.diff` contains text changes to existing files and local framework adaptations. The exact runner is `.fd-preparation/staging/Test-FDSelection.ps1`; fixtures are `fd_selection_verify.nut` and `fd_selection_model.nut`. Test scripts/stubs are not installed in the normal profile.

Original edited files are under `.fd-preparation/backups/fd-selection-20261009`; original community packages remain in `.fd-preparation/staging/fd-expansion-2026-10-07`. The recovery index identifies any reconstructed backup separately. Intermediate generator scripts are historical one-time steps; do not replay them over the installed profile.
