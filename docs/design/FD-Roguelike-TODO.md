# Remaining work

Updated 2026-10-11. Follow the [current plan](FD-Roguelike-Plan.md),
[catalog](FD-Augment-Catalog.md) and [roadmap](../ROADMAP.md).
The [older detailed checklist](../history/design/FD-Roguelike-TODO.md) is historical.

## Final shared-upgrade rework: approved plan, not implemented

Use the [final specification, file map and required checks](FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments).
Only planning/documentation is complete. Gameplay/UI coding was not requested.
The implementation checklist is separate from the installed checks below.

- [x] Read the working rules, README/current docs and live source; retain meter
  constants, pool/metadata audit and source-derived reachability evidence under
  `.fd-preparation/test-results/fd-shop-category-audit-2026-10-11`.
- [x] Confirm all decisions: one shared collection per player across all types,
  compatibility-filtered counts, five 400-coin points, exact targets/rounding,
  15%/30% all-source Firepower including Pilot, multiplicative Defense,
  2.5% grunt reward for both meters, 200%/400% storage, retained Encore,
  Core Reserve removal, card-local rerolls per UI opening and serial animations.
- [x] Record the accepted Northstar Mobility limitation and update the working
  ownership rule. More Mobility augments are separate future work.
- [x] Write the final implementation order, affected-file map and acceptance checks;
  keep installed rank-10/per-type/500%-Core behavior clearly labelled separately.

Implement in this order when coding is requested:

- [ ] 1. Replace per-type purchased ranks/augment ownership with one collection
  per player/run. Separate ownership, offer eligibility and active compatibility;
  share ability key/cooldown state and retain once-only wave claims.
- [ ] 2. Implement the five shared point rows at 400 coins each, five-point caps,
  native kit/Aegis magazine rounding, Scorch points 2/4, rounded Pilot ordnance
  and bundled reload/tactical changes. Cover native and added timed abilities.
- [ ] 3. Fix four-human score/damage baselines regardless of player count; set
  both normal grunt meter rewards to 2.5% before bonuses. Apply each legitimate
  gain multiplier once across kills/damage/batteries/assists/shared credit;
  exclude restores/refills/spending and correct repeated score scalar use.
- [ ] 4. Implement compatibility-filtered Defense/Firepower/Mobility tiers.
  Multiply Defense reductions; amplify all owned outgoing damage by 15%/30%,
  including Pilot's selected-type tier, smoke/traps/drones/ticks and every Core.
- [ ] 5. Remove Core Reserve pool/metadata/effect/counts; implement 200%/400%
  storage and retain duration/instant spending, Encore, Emergency Activation,
  native Monarch rules and post-Core/Barrage weapon recovery.
- [ ] 6. Add native serialized category notifications and three icon-only card
  rerolls. Validate opening/offer revisions, consume once per card per opening,
  refresh allowances on reopen and never grant another reward for the same wave.
- [ ] 7. Update HUD/Tab/shop/catalog text for shared ownership and current-type
  compatibility. Preserve approved layout, native controls and assigned keys.
- [ ] 8. Extend focused reusable native/model fixtures for shared state, costs,
  rounding, all-source damage/gain, ownership, lifecycle, UI races and animations.
  Run on fresh test copies and retain results; failed checks must report clearly.
- [ ] 9. Player-confirm all nine chassis, ordinary controls/combat, visible
  animations, Cores/Encore/Monarch, full matches, retries and a second-human LAN
  session. Do not claim gameplay success from startup/model checks.
- [ ] 10. Update changed upstream/local-source manifests and installed docs once
  source actually changes. Keep saving paused and user processes untouched.

## Player checks before a wider release

- [ ] Player-confirm the installed Brute4 Barrage fix: native firing, scaled
  duration, Encore, post-core gun/ability use, backups and interruption/death/ejection/disembark. Check
  wheel/F1/F2/F3 selection and 1-9/Shift release with borrowed Fire Wall.
  See the [fix and controls](FD-Barrage-Control-Workaround.md).
- [ ] Ordinary mouse/controller use: Solo selection, cards, shop, native Titan menus,
  Aegis descriptions and Tab. Confirm native map images/names, focus feedback,
  full-card single clicks and the reported missed-card-click fix.
  Check the empty former summary/credit area, button contrast, Start focus and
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
  All 12 maps passed the Regular three-landed-Titan listen sweep; this does not
  confirm full-match movement, replacement timing, retries or other difficulties.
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
  Also check native Siphon/Laser Shot/Arc Wave/Cluster animations and Pulse Blade's
  kunai throw, aim, damage, interruption, native duplicate abilities and gun restoration.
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
