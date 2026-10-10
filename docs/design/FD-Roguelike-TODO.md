# Remaining work

Updated 2026-10-11. Follow the [current plan](FD-Roguelike-Plan.md),
[catalog](FD-Augment-Catalog.md) and [roadmap](../ROADMAP.md).
The [older detailed checklist](../history/design/FD-Roguelike-TODO.md) is historical.

## Player checks before a wider release

- [ ] Ordinary mouse/controller use: Solo selection, cards, shop, native Titan menus,
  Aegis descriptions and Tab. Confirm native map images/names, focus feedback,
  full-card single clicks and the reported missed-card-click fix.
  Check the Solo feature summary/Keemoz0 credit, button contrast, Start focus and
  Cancel Start label at the player's resolution; confirm text never overlaps.
- [ ] Confirm each selected difficulty in the match HUD and in combat. Native
  checks must compare the actual level with the menu choice, including Hard after Easy.
- [ ] Full Homestead Easy and Black Water Canal Hard matches: combat, victory/final
  defeat, exit/new Start and natural lost-wave retry.
- [ ] Retry health refill happens once; ownership/cash/builds/Monarch state remain;
  no duplicate rewards or unwanted offer refresh.
- [ ] Friendly guard return, rooftop/air target behavior, routes and 60-second replacements.
  Recheck War Games / Regular: three friendly drops, clear landing, guard position
  and attacker routes after widening the navigation search.
- [ ] Field Repair restores 50% maximum shield per new wall and caps at full;
  Second Wind refills shields fully only on core use. Confirm normal doom without Reserve.
- [ ] Battery Raider timing/capacity/damage and animation reset after interruption;
  augment effects across death, Titan changes, retry and reconnect.
- [ ] Mid-run Titan changes through both loadout menus, including Tone -> Brute4,
  rapid native/custom switching, next-drop behavior while inside a Titan, and
  separate owned builds after switching back. Confirm Archon/Brute4 combat and Aegis.
- [ ] A second-human LAN join/reconnect/host exit with separate player ownership.
- [ ] Fresh installation from a source checkout on another folder/PC.

## Feature implementation

- [ ] Full 20-wave schedule with wave-15/20 difficulty/pacing; validate full matches.
- [x] Code all 33 selected augments, including approved Last Stand; remove Emergency Reserve/Long Stride.
- [x] Borrowed native powers, independent cooldowns, 1–9/Shift+1–9 controls and HUD/Tab.
- [x] Execution Cover, both Backup Gun augments, Battery Thief and Salvage Drones.
- [x] Four-Core 500% charge, proportional duration, instant/Monarch spending,
  Core Reserve, Overdrive, Extended Operation, Emergency Activation and Encore.
- [x] Three active Pilot choices: one-combo limit, 4/5, retained tactical and independent cooldowns.
- [ ] Player-test the expansion: all chassis/native duplicates, inventory restoration,
  held shields/refire, Pilot movement, cores/damage, execution benefits, drones,
  death/embark/retry/reconnect, Shift release order and the scrolling Tab list.
- [ ] Native HUD icon polish for added skills; current text HUD is installed.
- [ ] Player-confirm borrowed Heat/Vortex native arm animations and first-person
  shield effects, plus Scorch's native Fire Wall animation on other chassis.
- [ ] Grunt reinforcement first, then Side Objectives on even waves after 30 seconds;
  wider maps/recruits after appropriate pacing and AI checks.
- [ ] Re-enable saving/resume only after explicit authorization and durable restart/corrupt-file checks.

## Project preparation

- [x] One authoritative source in the game profile, with strict Git allowlist.
- [x] Consolidated guides/current decisions and separate historical evidence.
- [x] Reusable test runners separated from disposable profiles/results.
- [ ] Choose the project license before an open-source release.
- [ ] Owner reviews tracked files and creates the first commit/upload.

Native/model/UI checks have passed for implemented portions; they do not establish
the player checks above. Use [manual testing](../MANUAL_TEST.md) to record results.
