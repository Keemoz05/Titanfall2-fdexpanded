# Remaining work

Updated **2026-11-06**. The owner has player-tested the mod and reports that the
game works successfully so far. Repeated general testing reminders are retired.

## Command and Pilot changes: 2026-11-05

The 2026-11-06 corrections are installed: working mouse targets above shop
captions, Command focus painting, blank unearned category descriptions, green
earned buffs, native sidebar icons, footer space, client purchase cash guards,
the enemy Arc Titan aura and the correct Backup weapon slot. Final native runs
`pointer-final01`, `backup-final01` and `arc-native02` pass. See the
[current correction](FD-Roguelike-Plan.md#menu-repairs-and-backup-slot-correction-2026-11-06).

The accepted changes are installed in the live mods. Repeated chassis/Kits are
allowed; only the host chooses and calls the three shared Titans. See the
[current values](FD-Roguelike-Plan.md#implementation-and-initial-tuning-2026-11-05)
and [focused evidence](../verification/FD-Command-Pilot.md).

- [x] Pilot Dash: two charges, seven seconds per charge and tap Shift. Native
  consecutive dashes, empty-charge rejection and recharge pass.
- [x] Air Control: 4x native acceleration and no added fixed speed ceiling.
- [x] All normal Pilot firearms in Backup (`weapon3`), native categories, per-gun
  mod feature validation and a primary-gun persistence round trip. Secondary is
  restored; earlier wrong-slot gun/mod selections migrate without losing guns.
- [x] Titan Wingman: living/callable personal Titan, no cockpit embark, friendly
  and own-Titan rodeo, shield regeneration, armor rounds, weak-spot bonus, two
  extra tactical/grenade charges and native grenade slow/hit reactions.
- [x] Ronin normal combat: actual team sword/Leadwall hits; personal Guard sword
  and Follow Leadwall hits without Enhanced AI. Native Sword Core starts/ends.
- [x] Accepted H menu: three visible chassis-image rows, separate chassis/Kit
  selectors and Call In buttons; both selections required for each reserve.
- [x] Shared reserve state, all-defensive orders, 30-second replacements,
  checkpoint fields and legacy-team compatibility.
- [x] Arc Field, Core Accelerator, Tether Layer and Reinforced Chassis Kits.
  Native health/Core/damage/trap limits, weapon retention and cleanup pass.
- [x] Command support cards use existing infantry/Mortar Hunter purchases,
  prices, ownership and physical service rules.
- [x] Remove duplicate Infantry/Mortar Hunter cards and purchase routes from
  Upgrades; keep those units in Command. Controller navigation skips their old slots.
- [x] Rename the popup title to Reinforcement Command.
- [x] Command/shop visual revision: centered Command popup, dark neutral panels,
  amber focus, native grunt/drone icons, shorter text and four-column upgrade tiles.
  Reserve Titans are hidden from the health HUD and Command status fields.
- [x] Once-only +1,000 coins in fresh wave-1 preparation; no old-save top-up,
  no repeat payment and no extra grant for the 5,000-coin wave-5 test start.
- [ ] Player-check the new controls, moving mounted camera/combat, all backup
  mods/skins/XP, natural retries/manual Resume and LAN host/client authority.
  Check visible grenade reactions and starting balance in a match. Check popup
  text/focus at the player's resolution with mouse, keyboard and controller.
- [ ] ON HOLD: challenge evolutions and all card-selection changes. Keep normal
  and gold cards, timing, rewards, earned ownership and saving/manual Resume.
  The later one-wave trial brainstorm is design only; no tracking is implemented.

## Release preparation

- [ ] Player-check friendly combat AI in early and late waves: personal Auto-Titan
  abilities/Core without Enhanced AI, Follow/Guard, 5x damage-based gain, chassis
  Core targeting, native dialogue, squad fire and technician battery service.
  See [native evidence and limits](../verification/FD-Friendly-AI.md).

- [ ] Player-check Master waves 1-3 after the grunt damage reduction: Harvester
  shields/health, friendly Auto-Titan survival and pressure from several lanes.
  Check the transition to normal damage on wave 4. See the current plan for scope.

- [ ] Player-check `fd_test_run` from Main Menu and Frontier Defense Expanded:
  direct entry into wave 5 preparation, 5,000 coins, reward claim, actual Ready
  start and clear intro effects after the 2026-11-05 repair. Include retries and Resume.
- [ ] Player-check Air Control steering and momentum after jumping, rodeo and
  disembark. Check team Titan melee hits, audible rodeo and status calls, 20-soldier
  paired delivery, Archer switching, the yellow dome and the reported Harvester bump.
  Retest the friendly-mount welcome after the chassis-voice/native rodeo callback repair.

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
