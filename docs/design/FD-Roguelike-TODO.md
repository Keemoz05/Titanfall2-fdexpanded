# Remaining work

Updated **2026-11-03**. The owner has player-tested the mod and reports that the
game works successfully so far. Repeated general testing reminders are retired.

## Release preparation

- [ ] Player-check friendly combat AI in early and late waves: personal Auto-Titan
  abilities/Core without Enhanced AI, Follow/Guard, 5x damage-based gain, chassis
  Core targeting, native dialogue, squad fire and technician battery service.
  See [native evidence and limits](../verification/FD-Friendly-AI.md).

- [ ] Player-check Master waves 1-3 after the grunt damage reduction: Harvester
  shields/health, friendly Auto-Titan survival and pressure from several lanes.
  Check the transition to normal damage on wave 4. See the current plan for scope.

- [ ] Player-check `fd_test_run` from the main-menu console: selected map/difficulty,
  wave 5, 5,000 coins, opening shop, natural retries and manual saved-run continuation.

- [ ] Player-check first-launch Normal/Fully Maxed choice, existing progress in Profile 1,
  switching profiles and each profile's own saved run. Check the menu after Continue
  and that drone repair/spawn success popups are gone. The 2026-10-29 blank-menu repair
  passed native profile/menu and client/server startup checks plus disk/UI mocks;
  restart and confirm the owner's existing menu/progress and saved-run play. Confirm
  numbered profile labels and only one current-profile indicator in the Profiles dialog.

- [ ] Player-check Legion Smart Core from shotgun and long range: starts in close
  range, rejects shotgun toggling during Core, and allows it again afterward.
- [ ] Player-check weapon switching while riding moving friendly Titans, then
  jumping off. Include the mouse wheel, Pilot 1-3 and F1-F3.
- [ ] Player-check the 2026-10-28 fixes: gold Ion's flat 50-point Laser Shot
  bonus with Core gain boosts, and consistent Triple Jump with native boost sound.
- [ ] Owner finishes the README, screenshots, video and credits review.
- [ ] Record the promised TitanFramework and EntityStatus permission details;
  permission is owner-reported granted. Finish the adapted-material review.
- [ ] Verify public screenshot links after the owner pushes them; add the showcase
  video if still wanted.
- [ ] Review the retained test-run and free Titan/Core commands for the public package.
  Keep them enabled unless the owner requests a change.
- [ ] Verify fresh normal-profile installation and any advertised mod-manager/LAN
  support. The earlier native package-path startup stall has no recorded resolution.
- [ ] Complete the publishing-team manifest validation and category selection.
- [ ] Review missing documentation, including `CONTRIBUTING.md`, separately.
- [ ] Build a new ZIP only when the owner requests it. Upload needs its own request.

## Earlier reports to revisit if reproducible

General successful play does not identify which individual reports were retested:

- Save and Leave crash reported on 2026-10-22.
- Intermittent Reaper tagging and Legion borrowed-power activation while firing.
- Unexpected deployed-equipment losses during combat, retries or Resume.

Keep existing saves safe during investigation. Use the [regression checklist](../MANUAL_TEST.md).

## Later features

- [ ] Player-check the separate R2Roguelike mod's
  [direct Titan loadout choices](../research/R2Roguelike-Free-Loadouts.md): all
  starting kits, second-kit Previous/Next and Confirm, the next chapter and Resume.
  Six menu-state mock checks passed; native compilation/gameplay are not verified.

- [ ] Discuss the [R2Roguelike inspiration review](../research/R2Roguelike-Inspiration-Review.md)
  and select a small scope: direct build choices, visible behavior-changing
  augments, enemy roles and earned battery drops. Full two-kit switching and
  catalogue reductions remain proposals; no gameplay or layout implementation
  was selected on 2026-11-01.

- [ ] Player-check the installed [Militia Support Squad](FD-Roguelike-Plan.md#purchasable-infantry-squad-and-dropship-delivery-2026-10-29): physical Use tap versus hold-to-disembark/embark, visible green minimap/battery indicators, automatic dome and battery offers, Archer switching, native chatter and combat balance. Include controller purchase navigation, full matches, map routes, transport interruption, saved-run Resume and a second-human LAN session. See the [verification record](../verification/FD-Infantry.md); automated fixtures do not prove these results.
- Twenty waves and wave-15/20 pacing.
- Side Objectives and wider maps/recruits.
- Further native HUD polish and save/resume extensions after scope approval.

## Completed summary

The friendly AI repair passed seven-chassis native Core use/cleanup, 5x damage
credit including infantry/Reapers, role gunfire, actual Archer hits/switching and
the squad shop/service/retry/checkpoint regression. Personal chassis results and
remaining player checks are in [verification](../verification/FD-Friendly-AI.md).

The shared nine-person squad purchase, 5+4 native delivery, approved HP/upkeep,
autonomous defense, support and team checkpoint hooks are in source. Native rifle
fire, a native frag throw and full dropship delivery passed isolated checks.
The integration check passed actual shop payment/shared ownership, retry/upkeep,
disk state, dome/battery service and active transport cancellation/cleanup.

Player testing has been performed. The listing/media draft, normal Northstar
setup instructions, menu rename and normal wave-1 defaults are in source.
The explicit `fd_test_run` command starts a fresh wave-5/5,000-coin run on request.
Retired installers, temporary profiles, download cache and old logs were removed,
freeing about 845 MiB. Saves and the frozen review ZIP were preserved.

Detailed feature rules stay in the [plan](FD-Roguelike-Plan.md) and
[augment catalog](FD-Augment-Catalog.md). Prior dated tasks are kept in
[history](../history/TODO-Before-Player-Report-2026-10-27.md), not as the active checklist.
