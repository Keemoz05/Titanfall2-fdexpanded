# Remaining work

Historical record. The owner later reported successful player testing on
2026-10-27. Use the current verification page and TODO for current status.

## Approved cleanup: 2026-10-27

- [x] Remove the five retired installer scripts/tests, temporary profiles,
  download cache and old game logs; freed about 845 MiB.
- [x] Keep recovery archives/backups, reports, test results, asset tool and frozen
  ZIP. Preserve saves and live source. Protected hashes and source hash checks verify this.
- [x] Explain `.fd-preparation` is local development data; player setup does not
  need it. Make setup backups recommended for updates, not required for fresh setup.
- [x] Retain cleanup evidence in `.fd-preparation/test-results/cleanup-2026-10-27`.
- [ ] Resolve the already-missing `CONTRIBUTING.md` separately. It prevents the
  full documentation-link check; cleanup did not delete or restore it.

## Northstar launch and Core note: 2026-10-27

- [x] Add the reduced Core charge gain multiplier note to the README.
- [x] Remove mod shortcut creation from the installer source; back up and retire
  previous mod shortcuts. Northstar is the intended launch method.
- [x] Document manual installation into normal `R2Northstar/mods` and direct
  Northstar launch. The owner confirmed no installer-script workflow.
- [x] Exclude Install.cmd and all three installer PowerShell scripts from future
  packages. Retain old tools/tests only as retired local workflow reference.
- [x] Fake-file installer checks pass for no shortcut creation, old-shortcut
  retirement with backups and retained saves/settings. Evidence:
  `.fd-preparation/test-results/northstar-launch-2026-10-27`.
- [ ] Player-test manual normal-profile installation. Existing ZIP stays unchanged.

## Public menu and shortcut name: 2026-10-27

- [x] Rename visible menus, launcher/installer messages, shortcut and current
  documentation to **Frontier Defense Expanded**. Keep the listing's Roguelike suffix.
- [x] Keep existing internal profile paths, module IDs and saves compatible.
- [x] Back up and replace the previous shortcut during installer updates.
- [x] Pass source/document checks, PowerShell syntax and both fake-file installer
  suites, including shortcut migration and save/settings retention. Evidence:
  `.fd-preparation/test-results/rename-2026-10-27`. No game launch.
- [ ] Player checks the main-menu label and setup title after restarting.
- [ ] Include the rename only after the owner requests a new package; keep the
  current ZIP frozen and do not upload.

## Final touches; do not package or upload yet: 2026-10-27

- [x] Record the owner's hold on new/final ZIP creation and all uploads.
  Leave the existing 0.1.0 candidate unchanged as an earlier review copy.
- [x] Add setup steps, update/backup notes and upstream credits to the root README.
  Keep Keemoz05 as the mod author and retain third-party notices.
- [x] List the existing ZIP's folders, files, dependencies and exclusions in
  [Package Contents](../release/Package-Contents.md).
- [ ] Owner finishes and reviews the README, screenshots, video, credits and
  setup wording. Keep editing source files without rebuilding the ZIP.
- [ ] Only after an explicit request, build a new candidate containing the final
  README and rerun the necessary package checks. Upload remains a separate action.

## Titan spawn test enabled: 2026-10-26

- [x] Enable `cmd fd_test_titan` separately, retaining the existing live Pilot,
  FD/team, parent and existing-Titan guards. Other quick-test commands stay gated.
- [ ] Restart and player-test the selected Titan hotdrop, embark, repeated calls
  and rejection while already piloting or owning a Titan.

## Core test command enabled: 2026-10-26

- [x] Enable `cmd fd_power_test_core` separately from other developer commands,
  retaining the existing Monarch/Ion and active-Core guards.
- [ ] Player-test after restarting: Monarch and Ion with Borrowed Flight should
  gain a ready Core, then activate it through the normal Core button.

## Shop warning text fix: 2026-10-26

- [x] Shorten the clipped Afterburner, Pilot-combo and Titanless warnings while
  keeping the approved card layout and the same purchase rules.
- [x] Verify all blocked warning widths at 720p/1080p, including a negative
  control for the original long warning; temporary profiles removed.
- [ ] Inspect the actual rendered Afterburner card. Isolated capture attempts
  stalled; keep their failed logs/status as evidence.
- [ ] Player-check the updated warning after restarting the game.

## Thunderstore release preparation: 2026-10-27

- [x] Confirm name **Frontier Defense Expanded - Roguelike**, package ID
  `Frontier_Defense_Expanded_Roguelike` and package version **0.1.0**.
- [x] Archive the previous README and dated decisions under
  [history](README-Development-Decisions-2026-10-27.md), preserving
  all text and fixing relative links. Add it to the history index.
- [x] Promote the owner's edited listing to the [root README](../../README.md).
  Keep the former draft as a redirect so there is one active listing.
- [x] Copy seven owner-provided screenshots into the repository. Replace local
  MarkText paths with owner-approved GitHub `main` URLs. Add the issue-report link.
- [x] Use the attached three-card screenshot for the 256x256 PNG icon, cropping
  away the heading and preserving all cards with dark padding. No AI image.
- [x] Create root manifest/icon/changelog and a reusable Thunderstore packager.
  Use the pinned Northstar runtime dependency, bundle the matched modified mods,
  retain notices and exclude game/runtime binaries and personal data.
- [x] Disable the final-wave/5,000-coin start, including stale enabled settings;
  keep saving, manual Resume, existing saves and normal retries.
- [x] Keep free Titan/Core test commands enabled, as explicitly requested.
  Preserve all five local mods and the matched three upstream FD mods.
- [x] Refresh reviewed source hashes and rebuild from six pinned dependency
  archives. The prior two-file hash mismatch is no longer present.
- [x] Add a package installer that reuses the verified installed Northstar DLL
  and the existing separate-profile/backed-up update flow. Fake-file checks pass:
  WhatIf, fresh install, refusal without Update, save/settings preservation,
  runtime mismatch and staging cleanup.
- [x] Finish ZIP integrity/inventory/hash checks. Native discovery recognizes
  all 12 mods; the package-path connected test stalls before map entry. The
  separate-profile normal-start/shop test passes with a stale enabled convar.
  Record exact limits in the [readiness report](../release/Thunderstore-Readiness.md).
- [x] Record the owner's report that TitanFramework and EntityStatus permissions
  were obtained. Do not claim evidence or scope that has not been supplied.
- [ ] Record the permission links/text, scope and required notices when supplied;
  complete adapted native-material distribution review.
- [ ] Owner pushes screenshots to GitHub, verifies public image URLs and supplies
  the YouTube showcase link. No media/source upload is performed by this task.
- [ ] Review the deliberately retained developer/test helpers against public
  package rules. Do not remove or disable them without a new owner instruction.
- [ ] Player-test natural full matches, victory/defeat, retries, Save/Resume,
  physical controls and real fresh installation/update with saves. LAN remains open.
- [ ] Resolve the native package-path startup stall, then test actual
  mod-manager installation and duplicate stock-mod handling;
  native package loading alone is not a manager compatibility claim.
- [x] Preview the listing text with Thunderstore Markdown Preview. The text
  renders; images need the owner push. Online manifest validation requires a
  logged-in publishing team; no upload was attempted.
- [ ] Add the borrowed-power screenshot and YouTube URL, verify the final public
  images/video and run the logged-in team manifest validator.
  Select the owner-controlled publishing team and categories;
  apply AI Generated if required and offered. Do not upload or commit without
  the owner's request; the owner commits manually.

## Afterburner restored: 2026-10-26

- [x] Restore the saved ID, 500-coin paid/free pool and Mobility count. Totals:
  Defense 10, Mobility 7, Firepower 11, Core 7, Pilot 10; 45 normal augments.
- [x] Support native Northstar VTOL and Borrowed Flight, with normal dash charges
  and doubled steering acceleration; preserve cruise speed, duration and cooldown.
- [x] Keep saved ownership, passive key budget and independent ability/Core locks.
- [x] Complete isolated native movement, repeated dash, interruption/landing,
  saved-ownership and Ion Core regression checks (`afterburner14` and
  `afterburner-ion-core02`); temporary profiles removed.
- [x] Pass all 45 catalog cards and 51 normal/gold summaries in native UI
  components at 720p/1080p; no rendered-frame or physical-click claim.
- [ ] Player-test physical controls, flight feel, combat, interruptions/landings,
  natural retries/Resume, full matches and LAN.

## Final-wave play testing restored: 2026-10-26

- [x] Restore new-run final-wave starts with exactly 5,000 coins; leave other
  development commands disabled and preserve saving/manual Resume.
- [x] Verify the live setting in an isolated native profile, including purchases
  and Resume without reseeding cash. `final-wave-restore01` passes with development
  grants disabled; its temporary profile was removed.
- [ ] Player-test the final wave, current augments, retries and match results.

## Approved augment implementation: 2026-10-26

- [x] Receive implementation approval and final Afterburner removal.
- [x] Add the nine selected augments; keep unselected brainstorm ideas out of the
  live pool. Counts are Defense 10, Mobility 6, Firepower 11, Core 7, Pilot 10.
- [x] Retire borrowed Tripwire/Vortex Shield and Afterburner while keeping old
  ownership, payments and keys readable; compact active keys without gaps.
- [x] Move Execution Cover to Firepower and trigger smoke once per enemy Titan
  kill; set Core Guard to 30% and implement the documented starting values.
- [x] Use native Sword Core cut events and its existing Arc Wave offhand; restore
  the sword after Q without removing backup weapons.
- [x] Use normal ground Pilot respawns with native protection and no ship/pod.
- [x] Complete isolated native effect, movement, damage, save/refund and UI checks;
  retain failures, refresh source hashes and review changed upstream files.
  `augment-revision07` passes; UI components pass at 720p and 1080p. Physical
  controls, rendered blade appearance and natural full matches remain below.
- [ ] Player-test combat balance, sword/wave appearance, physical controls,
  natural death respawns on supported maps, retries/Resume, full matches and LAN.

## Pilot selections and removal register: 2026-10-26 (planning only)

- [x] Keep an explicit register: borrowed Tripwire and Vortex Shield are confirmed
  removals; Afterburner is undecided; Execution Cover moves category and changes
  trigger rather than being removed.
- [x] Record Triple Jump, Soft Landing and Anti-Titan Magazines (working name) as
  selected Pilot passives alongside no-cooldown Ordnance Scavenger and Hit and Run.
- [x] Update planned counts to Defense 10, Mobility 7, Firepower 11, Core 7, Pilot
  10; Afterburner removal would reduce Mobility to 6. No live pool changes yet.
- [ ] Set Soft Landing values and anti-Titan magazine bonus/rounding. Compare MGL
  benefit against single-shot weapons, native capacity mods and reload behavior.
- [ ] After coding is requested, verify extra-jump reset, landing momentum,
  compatible magazine sizes, ammo retention, retry/Resume and legacy removals.
- [ ] Player-test movement feel and MGL/other anti-Titan sustained-fire balance.

## Selected augments, Ronin issues and ground respawn: 2026-10-25 (planning only)

- [x] Record selected Defense additions: Blast Plating, Reaper Salvage and Shield
  Recovery; Firepower: Weakpoint Specialist; Pilot: Ordnance Scavenger without a
  cooldown, and Hit and Run. All values remain to be set.
- [x] Draft a different Mobility direction, ten more passive Firepower ideas and
  ten more Pilot ideas focused on movement and anti-Titan weapons.
- [x] Read the live Sword Core wave timer, temporary carrier/inventory handling
  and FD ground/dropship/drop-pod respawn branches. This is source review only.
- [ ] Choose at least two new Mobility augments and one more passive Firepower
  augment; decide Afterburner's status. Keep each category at 12 entries or fewer.
- [ ] Set values, stacking, compatibility and repeat/refresh rules. Preserve the
  explicit no-cooldown rule for Ordnance Scavenger and the Pilot one-combo limit.
- [ ] After a coding request, align gold Sword Core wave release to the blade's
  forward cut, including faster swings and first-/third-person appearance.
- [ ] Reproduce native Q switching Sword Core to XO-16; investigate offhand return
  selection and temporary carriers without removing backup guns or blocking Q.
- [ ] After a coding request, make Pilot death respawns use normal ground spawn
  with no ship/pod sequence, retaining respawn delay and protection cleanup.
- [ ] Verify missed/hit/fast swings, repeated Q, all backup combinations, Core
  ending/interruption, death, valid ground respawns and unchanged save/retry rules.
- [ ] Player-test blade/wave sync, Q and weapon selection, natural respawns on
  supported maps, selected augment combat balance, retries/Resume and LAN.
- [ ] Keep this planning-only until coding is requested. Update upstream override
  records and source hashes when implementation changes live files.

## Augment rework and brainstorm: 2026-10-25 (do not code yet)

- [x] Record Execution Cover moving to Firepower and triggering Electric Smoke
  on enemy Titan kills credited to the player, without requiring an execution.
- [x] Record removal of borrowed Tripwire and Vortex Shield, and Core Guard at 30%.
- [x] Draft ten alternatives each for Defense, Mobility, passive Firepower and
  passive Pilot, including counters to Ticks, Reapers and Cloak Drones.
- [ ] Finish the selections and values recorded above; decide whether Afterburner
  stays. Keep each category at 12 entries or fewer.
- [ ] Settle smoke details and legacy ownership/key handling. Preserve saves,
  native Ion abilities, gold bundles and the Pilot one-combo limit.
- [ ] Review feasibility and stacking with native kits, Aegis and purchased ranks.
- [ ] Wait for a coding request before changing the live mods. After implementation,
  verify effects, offers, category counts, old saves, keys and retry refunds;
  player-test combat balance, natural retries/Resume, full matches and LAN.

## Augment category limit and Firepower review: 2026-10-25

- [x] Record the user's maximum of 12 normal entries per category; all current
  categories fit. This is a catalog limit, separate from player ownership limits.
- [x] Review the current 38 normal augments and keep six gold Titan bundles separate.
- [x] Identify Firepower's six borrowed attacks, two backup guns and two triggered
  effects; record passive offense as a recommendation, without changing gameplay.
- [ ] Settle Firepower additions, replacements or category moves and their values
  before implementation. Keep the category at 12 or fewer entries.
- [ ] After any implementation, player-test combat balance and chassis usefulness.

## Tone, uncapped coins and manual wave starts: 2026-10-24

- [x] Investigate lock-triggered fire, pod placement, wallet limits, Resume and
  native results; receive coding approval.
- [x] Add a fresh-press guard, remove burst continuation prediction, attach the
  native animated pod to the aiming viewmodel and retain primary fire.
- [x] Remove wallet/refund/save caps and extend native money replication/display.
- [x] Add native Ready gates for every wave/Resume without an automatic countdown.
- [x] Verify held failed Q through real primary lock acquisition, six/eight rocket
  counts, normal Tone placement and fast moving/turning volleys.
- [x] Verify large wallet/bank/refund/save balances and process-restarted Resume.
- [x] Verify fresh and between-wave waits beyond 75 seconds, both Resume phases,
  actual Ready commands, once-only rewards and waiting checkpoints.
- [x] Rerun native victory/final-defeat results and Continue/save safeguards.
- [ ] Player-test natural Tone/Reaper combat, fast dashes/jumps/turns, physical
  Ready, retries, Save/Resume, full matches and LAN.

## Text clutter plan: 2026-10-24

- [x] Review the supplied Aegis/reward screenshots and live custom text; list
  findings and draft replacements in the [text audit](../design/FD-Text-Review.md#text-clutter-audit-2026-10-24-proposal-only).
- [x] Record the four requested changes as planning only; identify Encore and
  Titanless information that must survive removal of the details paragraph.
- [x] Receive the coding request and final wording: `Use VTOL Flight`, Encore
  `half power`, no combo wording, and no gold or Pilot reward footer sentences.
- [x] Apply the shorter equal reward cards, one-line metadata, simplified custom
  Aegis progress and selected descriptions/save messages; retain stock text and
  gameplay/save rules, and refresh source hashes.
- [x] Check Aegis display rounding/max rank, blank Pilot sidebar, longest normal/
  gold cards, equal heights, rerolls and click areas at 720p and 1080p.
- [ ] Player-test readability and physical reward/shop selection during normal play.

## Tone, Legion and native results follow-up: 2026-10-24

- [x] Verify gold Tone rejects zero/partial marks, clears each target once at its
  first rocket, keeps new marks, completes target-loss volleys, and retains native
  rocket-pod animation/placement and simultaneous primary input.
- [x] Verify real 40mm Reaper tagging and normal mark expiry in a native fixture.
- [ ] Reproduce the reported intermittent Reaper tagging failure in natural combat.
- [x] Verify repeated native Smart Cores reject powers during Core and allow
  numbered borrowed powers afterward, without a stale Core lock.
- [x] Verify 35-round normal shotgun blasts, rejection below 35 and free Smart
  Core ammo with the existing timing/damage ramp.
- [x] Keep normal Power Shot's one-round requirement and verify the highest
  fire-rate rank and all normal/extended FD magazine ranks within 31 mod names.
- [x] Verify native post-match rendering for all nine Titans, stable saved totals,
  hold until Continue, save-failure retry and return to Solo setup.
- [ ] Player-test natural Tone/Reaper combat, native rocket animation, prolonged
  Legion use, Core interruptions, native results navigation, full matches and LAN.

## Solo distribution polish: 2026-10-24

- [x] Add a whole-run per-Titan report, preserve its ledger across Resume and
  checkpoint rollback, and mark old saves with unavailable earlier totals.
- [x] Freeze victory after the approved extra Aegis award; stop native rotation.
- [x] Hold victory/final-defeat reports until Continue; verify saves before exit
  and allow retry after a verification failure; return directly to Solo setup.
- [x] Credit normal XP to the living Titan rather than the next queued chassis.
- [x] Use validated saved progression during sync and suppress premature status.
- [x] Preserve pinned upstream licenses/credits and add MIT for original work.
- [x] Add separate-profile installation/update backups and clean local packaging.
- [x] Omit three unused EntityStatus bitmaps from clean builds (~22.4 MiB).
- [x] Record passing native victory at 1080p, seeded defeat/save-failure checks
  at 720p, installer preservation checks and clean ZIP/hash verification.
- [ ] Player-test natural five-wave victory, exhausted retries/final defeat,
  Save/Resume across sessions, all Titan XP/ranks and physical Continue input.
- [ ] Obtain TitanFramework/EntityStatus permissions and review adapted native
  game material before public redistribution. Do not treat original MIT as
  permission for dependencies.
- [ ] Profile real combat before making CPU/FPS performance claims.
- [ ] Later: test existing Northstar private hosting/password workflow and decide
  whether a shared-code service adds enough value to justify its upkeep.

## Ion Laser Core movement: 2026-10-23

- [x] Skip Ion's native Laser Core dash lock in FD while keeping native offhand
  locks and symmetric dash-lock cleanup; record the changed upstream file.
- [x] Let owned, assigned Borrowed Flight use its number during Ion's Laser Core;
  preserve normal cooldowns and other borrowed attack restrictions.
- [x] Preserve native air dash bursts during Ion's Laser Core without Afterburner.
- [x] Fresh native input checks pass: Core/dash/Flight in both orders, normal
  dash charges and burst speed, blocked other attacks, unchanged Core expiry,
  cancel/gravity, actual cooldown, post-Core dash and enabled saving. Source and
  pinned override-base checks pass; failed attempts and passing evidence retained.
- [ ] Player-test aim/beam damage, physical controls, charge and extended Cores,
  interruptions, retries, manual Resume, full matches and LAN.

## Normal starts and upgrade button clarity: 2026-10-23

- [x] Disable live development helpers, command registration and test messages;
  block stale final-wave settings, keep all five local mods and reusable tests.
- [x] Restore wave 1 New Starts with normal cash/reward timing; retain saving,
  manual Resume, older ownership and normal retry rules.
- [x] Give all seven upgrade + buttons backgrounds, borders and hover/pressed
  states, using their existing click areas and gray unavailable states.
- [x] Confirm fresh-copy native wave 1 despite stale test settings, blocked effect
  grants, enabled saving and native button bounds/section visibility at 1080p;
  review the screenshot and retain failed attempts and passing evidence.
- [ ] Player-test natural wave 1 starts, hover/pressed clarity, mouse/keyboard/
  controller purchases, retries, manual Resume, full matches and LAN.

## Shop layouts, stronger rewards and balance: 2026-10-23

**Installed on 2026-10-23; focused native checks pass. The original crash remains open.** See the
[current planning section](../design/FD-Roguelike-Plan.md#planning-shop-layouts-stronger-rewards-and-balance-2026-10-23)
and [supplied layout notes](../design/FD-UI-Proposals.md#shop-mockups-2026-10-23).

- [x] Review the two mockups, current plan, writing policy and relevant live code.
- [x] Confirm current reward timing on each map's last two installed waves, three
  stronger cards, no owned duplicates, and no stronger augments in the shop.
- [x] Keep category bonus counts and text in the augment sidebar; apply Ronin's
  25% speed bonus to all sword swings and the fire-rate upgrade to Titan primaries.
- [x] Confirm the October 22, 22:04:27 dump/log matches the reported crash.
- [x] Confirm six gold Titan bundles: one card grants both stronger effects for
  that Titan together, with choices allowed for other Titans in the same run.
- [x] Fill fewer-than-three gold choices with normal augments; block owned bundles.
- [x] Confirm game thematic colors, current upgrade totals, and one or two simple
  sentences for custom descriptions only; stock weapon/kit/Aegis text is excluded.
- [x] Confirm normal borrowed Laser Shot gives 25% Core on an enemy hit, stronger
  Laser Shot gives 50%, and Northstar's damage bonus covers Titan/Reaper weak points.
- [x] Record the user's likely Save and Leave trigger for the crash investigation.
- [x] Keep gold bundles separate from normal categories: no category progress
  from either bundled effect, and no change to existing normal augment counts.
- [x] Specify low-pool rerolls; no normal-augment prerequisite is approved.
- [x] Rework Upgrades to the mockup: left description/owned totals and a two-column
  tile grid with icons, costs, plus buttons and rank dots.
- [x] Reproduce and fix the unclickable upgrade plus using actual Windows mouse
  input; verify real payments, all seven buttons, caps and insufficient coins.
- [x] Rework Augments to the mockup: category sidebar, equal 4x3 cards, no scrolling,
  and gray owned/locked states.
- [x] Offer up to three distinct gold Titan bundles on each map's last two waves,
  at the current timing; fill remaining slots with normal augments. One selected
  gold card grants both of its Titan's stronger effects together.
- [x] Block stronger augment purchases in game logic as well as the menu; preserve
  saved ownership and once-only free rewards through retries and manual Resume.
- [x] Exclude gold bundles and their effect flags from all category counts,
  bonuses and progress displays while preserving normal augment counts.
- [x] Add 25% attack speed to all Ronin sword swings with his Arc Wave augment.
- [x] Inspect the confirmed crash dump/log; test real Save and Leave from combat
  and intermission checkpoints. Add save-stage logging and pre-exit effect cleanup.
- [ ] Investigate and fix the confirmed October 22, 22:04:27 crash, likely during
  Save and Leave; reproduce it, preserve save data and retain clear evidence.
- [x] Spawn Ronin's Sword Core Arc Wave at the end of the melee animation, using
  a slight delay if needed and guarding interrupted or faster consecutive swings.
- [x] Reuse Legion's close-range Power Shot animation in shotgun mode.
- [x] Apply and verify the user's full close-range Power Shot base damage and
  native knockback follow-up, keeping the shotgun's cost and repeat timing.
- [x] Remove Extended Operation's drawback, keeping its duration bonus.
- [x] Make normal borrowed Laser Shot grant 25% Core charge on an enemy hit for
  all Titan types; stronger Laser Shot replaces that with 50%, once per shot.
- [x] Add 30% Railgun weak-point damage against Titans and Reapers with Northstar's
  nuclear-ejection effect; retain Titan-only nuclear ejection.
- [x] Add a Titan primary weapon fire-rate upgrade capped at +50%; settle backup
  guns, five-rank progression, price and stacking. Pilot weapons are excluded.
- [x] Remove Overdrive's drawback, keeping its damage bonus.
- [x] Review custom in-game descriptions: one or two simple sentences without
  jargon, allowing wrapping; keep controls/status separate and stock text unchanged.
- [x] Earlier request kept final-wave testing; the later normal-start request
  above disables it while preserving manual Resume.
- [x] Receive the coding request after planning and clarification.
- [x] Complete shop/reward/balance implementation and focused fresh-copy checks, preserve saves,
  and update source/override manifests.
- [ ] Player-test menu fit, input, combat/animations, crash recovery, natural
  wave rewards/rerolls, retries, Save/Resume, full matches and LAN.

## Draft super power-ups and evolutions: 2026-10-22

Implementation requested on 2026-10-22 after planning. See the
[feasibility review and draft plan](../design/FD-Roguelike-Plan.md#draft-super-power-ups-and-evolution-augments-2026-10-22).
Effects and focused native checks are complete. The 2026-10-23 section replaces
the deferred acquisition rules; player checks remain open.

- [x] Read current plans, catalog, live hooks and native weapon sources; rate
  all twelve ideas and identify weapon, trap, ownership and stacking risks.
- [x] Confirm Scorch gains shields while standing in his own thermite, Smart
  Core ramps to 2x total damage, and Laser Shot grants charge once per enemy-hit shot.
- [x] Confirm native and borrowed evolution effects, Legion's preferred third
  mode with close-range replacement fallback, Arc Waves on every Sword Core
  swing including misses, and nuclear-rodeo-style ejection on Railgun Titan
  weak-point kills.
- [x] Confirm three evolved Tripwire sets per player, oldest-set replacement,
  10-second trigger rearm, removal by enemy destruction or replacement, and
  persistence across waves and Titan deaths; remove Scorch's own-thermite damage.
- [x] Confirm Smart Core reaches 2x after five accumulated seconds of firing,
  holds progress during pauses until Core ends and allows other damage bonuses;
  Laser Shot grants a base 50 extra points multiplied by existing gain bonuses.
- [x] Confirm thermite shield recovery at 10% maximum shields per second and
  Heat Shield healing at 20% actual enemy damage, capped at 5% maximum health
  per second; Tone's simultaneous primary fire applies to Tracker Rockets only.
- [x] Choose provisional effect values for later player testing: Legion's
  0.2-second charge/2 blasts per second/10-round cost; the initial half Power Shot
  damage was replaced by full base damage and knockback on 2026-10-23;
  Tone's 1.5x rates, 6-second half-strength fire trail, 2-second quarter-strength
  Flight Core clusters and 1.5x Salvo Core damage/radii/visual scale.
- [x] Confirm a separate Legion shotgun toggle while keeping the normal two-mode
  switch; limit Railgun nuclear ejection to Titan weak-point kills only.
- [x] Defer normal-augment parents and acquisition decisions; prioritize evolution
  effects. The user confirmed continued planning with no code yet and authorized
  choosing provisional starting values for player testing.
- [x] Suggest B for Legion's separate shotgun toggle after checking installed
  default controls; protect existing personal bindings.
- [x] Implement the proposed B toggle and mode-switch/Power Shot return behavior;
  an existing custom B binding wins and no binding is overwritten.
- [ ] Complete bundle acquisition under the 2026-10-23 plan above: no purchases
  or category counts, and no new normal-augment prerequisites are approved.
- [x] Receive a coding request before prototypes or gameplay changes.
- [x] Prototype Legion's repeatable shotgun mode, Tone's simultaneous firing,
  missile impact effects and permanent Tripwire rearming in fresh copies.
- [x] Implement separate saved evolution flags, development activation/list
  commands, compatible effects, damage stacking and once-only event handling.
  Keep normal offers and descriptions until acquisition rules are chosen.
- [x] Add old-save support and evolved Tripwire checkpoint/retry reconstruction;
  retain saving, permanent progress, fresh Starts and manual Resume. Development
  grants have no price; paid evolution rollback remains part of deferred acquisition.
- [x] Recheck the native catalog and ordinary augment/damage regression,
  including old records, nine chassis, ammo, prices and actual-price refunds.
- [x] Pass the combined `evolution-full04` native checks for all twelve effects,
  checkpoint disk read/write, trap limits/rearm/damage deduplication/retry,
  real Railgun weak-point projectiles, nuclear kill credit and negative triggers.
- [x] Fix the live NPC Legion null-return comparison and reproduce the old failure
  with a friendly/enemy NPC firing regression in a fresh copy.
- [x] Pass `evolution-npc-fixed01`: fixed native NPC firing and the complete
  existing evolution suite without script errors or a crash.
- [x] Update the plan, manual checks, reusable tests and source/override manifests.
- [ ] Verify effects and combinations with native kits/Aegis, Core modifiers,
  death, replacements and retries; test long volleys and trap/entity limits.
- [ ] Player-test controls, visuals, combat balance, full matches, retries,
  Save/Resume and LAN. Record limits and update manifests after coding.

## Permanent friendly Titan buff: 2026-10-21

- [x] Reduce destroyed friendly Titan replacement waits from 60 to 30 seconds
  in all runs; keep initial/retry drops immediate and slot timers independent.
- [x] Keep older checkpoints readable and cap restored waits at 30 seconds.
- [ ] Player-test deaths, replacements, retries and older-save Resume in combat.

## Retired temporary final-wave testing: 2026-10-21

The 2026-10-23 normal-start request above disables this live setup. These items
record the earlier developer work; normal play uses wave 1.

- [x] Enable new runs at the selected map's final installed wave with 5,000 run
  coins, fresh ownership and an opening shop break; add a normal-start switch.
- [x] Keep saving, manual Resume, normal prices and retry rules; do not grant
  skipped-wave coins or rewards.
- [x] Verify native final-wave start, exact cash, purchases, valid checkpoints
  and Resume retaining spent coins with the test setting on.
- [ ] Player-test final-wave combat, natural retries and Save and Leave / Resume.
- [x] Turn off the temporary default and disable live development helpers
  following the 2026-10-23 normal-start request.

Use the newest dated section for current behavior. Older plans and completed
checklists keep their original values; the [augment catalog](../design/FD-Augment-Catalog.md)
lists all 38 current augments with effects, cooldowns, limits and category bonuses.

## Wave payout balance: 2026-10-21

- [x] Scale only the current playlist's base between-wave payout by human count:
  x4 / x2 / x4/3 / x1 for one / two / three / four humans.
- [x] Exclude NPCs/bots from the count; preserve native bonuses, late-join catch-up,
  prices, refunds, transfers, saves, progression and the then-current wallet cap.
- [x] Verify native solo payments/bonuses, all count calculations, unchanged combat
  cash/prices, retry/bank rollback and verified checkpoint balances.
- [ ] Player-test full-match purchasing power, large balances,
  natural retries/Resume and two-to-four-human LAN population changes.

## Arc Trap Resume crash: 2026-10-21

- [x] Identify both Homestead wave-5 failures as a duplicate offhand-class give.
- [x] Reuse an equipped Arc Trap while rebuilding deployed traps; preserve carried
  state and keep the temporary-launcher cleanup when no Arc Trap is equipped.
- [x] Verify baseline reproduction, exact carried state, failure cleanup,
  repeated multi-trap restore and fresh-process combat/intermission Resume.
- [ ] Player-test the reported Homestead wave-5 Resume, trap pickup/deployment,
  natural retries, Save and Leave, full matches and LAN.

## Augment revision: 2026-10-21

- [x] Remove Field Repair, Emergency Thrusters and Emergency Activation from new
  acquisition and active effects; accept older ownership/cards/payment records.
- [x] Add Last Stand's 30% doomed damage reduction and keep its first-doom refill,
  native doom, drain, executions and destruction.
- [x] Set Combat Strafe to 70% penalty removal and refresh generated weapon assets.
- [x] Move Titanless to Pilot, outside the combo limit, with Battery Raider and
  without Firepower counts; migrate old ownership and retain actual-price refunds.
- [x] Set Core Conduit to 1.5x positive charge gains and use the requested text.
- [x] Focused native/model/menu/player checks, native asset limits and pinned-source
  build checks; see verification for exact coverage and remaining player tests.
- [ ] Player-test Last Stand alone and with Defense, Shield Gate and Melee Repair;
  check balance, executions, doom drain, Titan death and replacements.
- [ ] Player-test Combat Strafe, Conduit, Titanless with each combo/Battery Raider,
  old saves, failed purchases/refunds, natural retry/Resume, full matches and LAN.

## Monarch native missile volleys: 2026-10-21

- [x] Confirm that shortened volleys also happen while targets stay alive; receive
  approval to extend volley protection to Monarch's own launcher.
- [x] Protect its committed shot count across native callbacks; reset per cast,
  keep native six/twelve capacities and partial locks/charge, and reuse native fire.
- [x] Complete only missing committed shot indexes if the native offhand stalls;
  use a bounded continuation, original native fire, cancellation guards and no
  duplicate shots. Clear recovered pending state and keep the native firing rate.
- [x] Run copied-profile native offhand checks with actual projectile counts for
  both capacities, surviving/repeated/turn-away/lost targets and partial/no-lock casts.
  `monarch-missiles-native10` passes fourteen cases, plus empty pending state,
  recharge, unchanged primary/ammo/offhand and saving enabled.
- [x] Rerun the borrowed missile suite after sharing its budget calculation.
  `monarch-borrowed-regression01` passes ten-shot full/target-loss cases, partial
  locks/charge, infantry/drone/multiple locks, exact guns/ammo and recharge.
- [ ] Player-test physical ordnance input, natural living/dying targets, Rearm,
  interruptions, combat balance, retries, full matches and LAN.

## Drone, text and borrowed-ability follow-up: 2026-10-20

- [x] Record simple one-line in-game descriptions and no disabling saving without
  the user's permission in the working rules and current plan.
- [x] Increase Salvage Drones from two to five on actual Titan death; keep 30s life
  and existing ownership/cleanup rules. Update its description and reusable checks.
- [x] Verify native five-drone spawning/expiry in a fresh copy; record results.
  `salvage-five-20261020-03` passes; source verification passes. Disposable test
  profiles were removed; the first two sandbox startup failures remain recorded.
- [ ] Player-test actual Titan death, drone combat, expiry, retries and Save/Resume
  with surviving drones. Old partial squads must restore their saved count.
- [x] Explain the missile source findings before any missile changes: partial
  charge and a possible mid-volley invalid-target fallback/burst reset.
- [x] Confirm full-charge/full-lock casts launch all ten missiles after target loss;
  partial locks/charge still fire fewer. Preserve native fallback and interruptions.
- [x] Latch the committed missile volley and stop native fallback from shortening
  it mid-burst; use completion-based carrier cleanup with a bounded timeout.
- [x] `nine-missile02` passes actual ten-projectile launch after target invalidation
  on shot three, single/multiple/infantry/drone locks, partial locks, three shots
  from partial charge, exact gun/ammo return and independent recharge.
- [x] Record a compact borrowed-ability HUD proposal with stable key order.
- [x] User approved the compact HUD list on 2026-10-20, with ascending assigned
  key order and appropriately sized native ability icons.
- [x] Replace the text block with compact native icon/name/state rows, using the
  final numbering rules and including Flight/Wall and Pilot 4/5 without duplicate text rows.
- [x] Confirm nine owned borrowed powers maximum, acquisition-order keys without
  gaps and no Shift controls; native/Pilot/passive/backup choices remain separate.
- [x] Preserve older over-cap ownership; activate only the first nine acquired.
- [x] Native model checks pass for the cap, paid/free guards, key normalization,
  chassis compatibility, retry gap closure and legacy ownership preservation.
  Existing prices, saves and checkpoint/refund checks also pass (`powers-nine-model02`).
- [x] Verify native nine-row states, icon/text bounds, scoreboard hiding and
  Pilot/Titan/removal behavior at 1080p and 720p in fresh copies. `nine-hud03` and
  `nine-hud04` pass; reviewed captures fit below the minimap. Menu hiding uses the
  native menu flags; actual menu navigation remains part of player checks.
- [ ] Player-test combat visibility, controls, other HUD elements/resolutions,
  death, replacement Titans, retries and reconnect.

## Save, Monarch and build balance: 2026-10-19

Implementation requested on 2026-10-19 after planning. The
[new plan](../design/FD-Roguelike-Plan.md#save-monarch-and-build-balance-plan-2026-10-19)
overrides conflicting instructions below. All requested code paths are installed:
500/200 prices, fixed Monarch stats/no Core heal, tier-3 missiles and the new
compatible augment, Mortar Hunter checkpoints, and manual save continuation.
Earlier 750/300 payments remain refundable at their original amounts. Native
checks completed on 2026-10-20; evidence is recorded in the verification guide.
Physical controls, balance and full matches remain player checks. LAN saving and
the twenty-wave schedule remain deferred.

- [x] Replace the project saving/resume pause rule with approval to restore Save
  and Leave and continuation; preserve existing saves and permanent progression.
- [x] Record 500-coin augments and 200-coin upgrade points in normal/testing modes.
- [x] Plan removal of Monarch Upgrade Core health healing and custom movement,
  dash, reload and maximum-health/shield scaling, retaining shield refills.
- [x] Record the missile targets: 1.5x radius, infantry/drone targeting, half
  cooldown time and half lock-on time, plus a new missile augment.
- [x] Confirm Save and Leave plus manual Resume; no automatic saved-match entry.
- [x] Keep native Superior Chassis and all nine native upgrades. Remove only custom
  scaling and the added Core heal; preserve unrelated Aegis/kit benefits.
- [x] Confirm the buff targets tier-3 Multi-Target Missile System and the new
  augment borrows that upgraded version. Base Rocket Salvo stays unchanged.
- [x] Keep Monarch's native tier-3 Core choice. Offer the new Firepower augment
  only to other Titans; shared ownership is inactive and does not count on Monarch.
- [x] Confirm the augment has 10 missiles total at full charge. Native Monarch
  retains its own capacity/Missile Racks rules and can earn tier-3 missiles through
  later Core levels even if another tier-3 upgrade was selected.
- [x] Review Monarch's source abilities and record assumptions about native reload/
  Rearm/dash benefits, real missile counts, charge, targeting and MP/FD branches.
- [x] Receive the user's coding request after planning (2026-10-19).
- [x] Implement 500/200 payments, prices/defaults/UI and actual-paid retry refunds.
  Keep 1,000-coin drones, native Armory prices and all current upgrade effects.
  Native model/disk checks pass for mixed old/new price refunds and once-only
  bookkeeping. Connected payment checks pass; natural retries remain player checks;
  see [verification](../VERIFICATION.md).
- [x] Remove Monarch scaling/healing on activation, refresh and checkpoint restore;
  preserve native upgrades/charge in normal play and retries. Keep fresh-Pilot
  Resume's existing player-Titan life/Monarch progression/charge reset.
- [x] Implement missile buff and the compatible Firepower augment; update pools,
  keys/cooldowns, category counts, native UI text and Missile Racks combinations.
- [x] Check selected-third-Core and later random ID-7 grants, including pre-owned
  Aegis/native upgrades. Buff only the earned locking weapon, not the base salvo.
- [x] Verify 10-missile full augment volleys, single/multiple targets, partial locks,
  no-lock fallback, charge/HUD limits and independent cooldowns. Keep native six/
  twelve tier-3 capacities and native Rearm resets; preserve native Rapid Rearm.
  Native component checks pass, including later ID-7 conversion of 48/120 Salvo
  ammo into 0.6 charge debt. Physical controls, Rearm sequences and combat balance
  still need the player checks below.
- [x] Add/check Mortar Hunter checkpoint ownership, condition and restoration
  bookkeeping alongside all previously supported equipment before enabling saves.
- [x] Restore Save and Leave and the agreed continuation entry; verify writes,
  backups, old-save normalization, fresh-Pilot/wave-start/intermission semantics,
  permanent XP, purchased equipment and once-only cash/rewards/refunds.
- [x] Run focused native checks in fresh copies, retain clear evidence, remove
  temporary copies and update manifests after source changes. No commits/uploads.
  Full combat components, three-process continuation and the connected 41-card
  catalog/payment/equipment suite pass. Reviewed native menu captures fit at 1080p.
- [ ] Player-test payments, Monarch survival/fixed stats, missile locks/radius/
  cooldowns/animations, physical controls, natural retries, restart continuation,
  five-wave balance, full matches and LAN combat. Do not claim LAN saving support.

The dated completed entries below are evidence for earlier installed work, not
proof that this new specification is implemented or tested.

Updated 2026-10-19. The [final plan](../design/FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments)
contains exact values, file targets and acceptance checks. Shop prices are
now 500 per augment and 200 per upgrade point in installed code, including
testing mode. Older dated price entries below are historical. Superseded history
documents and raw logs through 2026-10-11 were removed in the 2026-10-18 cleanup. Keep test summaries/status files, screenshots,
crash dumps, newer logs and reusable tests.

## Next work: HUD, Aegis review and mortar hunter squad: 2026-10-18

### Follow-up confirmed 2026-10-19

These rules replace the earlier container placement and full-wipe-only repair.

- [x] Remove the Teammates heading/background and place the three stat rows level
  with the information tooltip, near the right edge with a scaled 30-unit margin.
  The later 2026-10-19 adjustment moves them farther right. Keep the stats/toggle.
- [x] Verify information-card priority and returning stats in native Pilot/Titan
  captures at 1080p. Other resolutions and combat readability remain player checks.
- [x] Add once-per-new-wave restoration to four full-health purchased drones.
  Keep living bodies and preserve same-wave retry snapshots/refund rules.
- [x] Replace the repair prop with a screen popup and native use input near the
  Harvester. Free repair fills missing drones and heals survivors, including
  partial squads; block healthy/repeated requests and stale squad references.
- [x] Verify new-wave restoration, partial/health-only/full-wipe manual repairs,
  repair prompt visibility/binding, native use callbacks, retries and cleanup.
- [x] Investigate Legion's cast guards and recent installed-game logs; add native
  minigun/key-command checks and client/server rejection traces. Keep Core locks.
- [ ] Reproduce and fix Legion borrowed-power failures while the minigun spins
  or fires. Controlled casts work, while the player's intermittent no-cooldown
  failure remains unconfirmed. Use the new trace from a natural failing press.
- [ ] Player-test actual E/number keys, HUD readability/tooltip overlap, Legion
  combat, drone repairs/survival, full matches and LAN.

Implementation requested on 2026-10-18. HUD changes, the drone squad and the
save-pause repair were installed then. The 2026-10-19 revision above replaces
that pause with manual continuation and preserves existing save files. The older
sections below describe installed work; the HUD changes here replace their
placement/display requirements when implementation is requested.

### 1. Move the Teammates HUD and add a setting

- [x] Move the existing Teammates panel near the right edge, scaled with the HUD
  and below the large native notification card. The farther-right adjustment was
  requested on 2026-10-19 after the earlier position appeared too central.
- [x] Keep the three friendly NPC Titan rows, stable names, GUARD/HUNTER roles,
  numeric health/shields and destroyed states. Keep native overhead nameplates.
- [x] Add **Show teammates HUD: On / Off** to the existing Entity Status settings.
  Default to On, remember the choice and apply changes immediately. This controls
  the panel only, without changing friendly AI or overhead nameplates.
- [x] Handle old saved default positions so existing players get the new default;
  preserve deliberately customized positions. Keep menu/scoreboard/replay hiding.
- [ ] Check Pilot/Titan views, different resolutions and HUD scales. Player-test
  readability and overlap during combat, replacements, retries and LAN.

### 2. Remove Aegis progress from the HUD; keep it in menus

- [x] Remove the live Aegis HUD block and its unused display work. Preserve the
  XP updates needed by the existing Aegis menus and progression logic.
- [x] Keep the native menu progress bar and compact XP line below it: earned rank,
  fractional XP, percentage, XP remaining and maximum-rank state. Keep the approved
  menu layout, native fonts/icons and updates while the menu is open.
- [ ] Check all nine Titan types, rank boundaries and Titan switching. Player-test
  menu navigation and confirm the Aegis HUD stays absent in Pilot/Titan views.

Native results and remaining player checks are in [verification](../VERIFICATION.md).
The HUD changes remove display work only; XP rates, retries, friendly AI and the
paused live save/resume policy are unchanged.

### 3. Double-check Aegis XP calculation and every run exit

- [x] Compare the real native match-summary formula with our implementation.
  Separate base-game rank thresholds, wave/completion/retry/composition/victory
  bonuses and applicable XP boosts from our early payouts, damage-based chassis
  split, local permanent storage and retained failed-attempt XP.
- [x] Verify 1 XP at the half-enemy-count milestone and 1 XP at wave completion.
  Check that the final summary pays only its unpaid balance, with no repeated
  milestone, completion or summary payment for the same event.
- [x] Verify damage contribution for each award interval and the final balance:
  effective health/shield damage, owned attacks, fractions, multiple chassis,
  Auto-Titans and the selected-next-Titan fallback when no Titan damage exists.
  Unrelated friendly NPC damage must not become the player's contribution.
- [x] **Failed wave and retry:** retain earned permanent Aegis XP; reset the
  attempt's counters correctly. A replay may earn new milestone XP, but old failed
  payouts must not wrongly reduce or duplicate the final attempt's summary.
- [ ] **Final run failure:** pay the correct native loss-summary balance once,
  without victory bonuses. Verify retained XP in memory, menus, disk and after a
  fresh process starts, including failure before/after the halfway milestone.
- [x] **Abandon run:** retain and verify already-earned permanent XP before exit.
  Check whether any summary path runs; do not invent completion/victory awards or
  pay twice through abandon, disconnect, cleanup or repeated exit requests.
- [x] **Save and Leave:** retain and verify already-earned permanent XP separately
  from the run checkpoint. Saving must not create milestone/completion/victory XP.
  Resume must not roll back newer XP or pay old events again. Cover combat and
  intermission exits, repeated requests, failed writes and valid-backup recovery.
- [x] Test save/exit paths in fresh isolated copies; do not enable saving or resume
  in the live profile as part of this audit. Confirm paused live actions behave
  clearly and preserve existing saves.
- [x] Verify the loaded native rank table and maximum display against the earlier
  source calculation: 340 XP for rank 20/all upgrades, 420 XP to reach rank 24,
  and 440 XP stored cap. Distinguish reaching max rank from filling the stored cap.
- [x] Recheck the earlier five-wave solo win estimates with no boosts, no failed
  attempts and all contribution on one Titan: Easy/Regular 14 XP, Hard 21,
  Master 28, Insane 33. Verify all five difficulties, boosts, composition and
  different wave counts against actual native summaries before calling them final.
- [x] Retry requirement resolved by the user on 2026-10-19: keep normal game
  retries, two on Easy-Master and none on Insane. This replaces the earlier
  three-retry working rule; no code or XP-rate change is needed.
- [ ] Keep reusable checks and clear pass/fail evidence. Player-test natural rank
  gains, failed waves, final defeat, abandon and full matches. Actual Save and
  Leave/Resume gameplay checks remain deferred while live saving is paused.

Native accounting covers wins/losses before/after halfway, five difficulty formulas,
1/5/20 wave counts, boosts and composition, with normal and double-XP playlists.
Real health/shield hits cover nine chassis, overkill, fractions, Auto-Titans,
unowned-friendly exclusion and the selected-next fallback. A real paused Abandon
and final-exit write barriers pass, with existing run records unchanged. Fresh
processes test the separate permanent store against run-checkpoint rollback.
Natural final defeat, menus after a complete match, controls and LAN remain player
checks. The user approved enabling saving only in disposable audit copies.

### 4. Add the Mortar Hunter Drone squad

Confirmed by the player on 2026-10-18: free rebuilding works during combat and
between waves, and the squad uses player-owned attack credit for Aegis.

- [x] Add **Mortar Hunter Drone** as a 1,000-run-coin purchase in **Upgrades**.
  One purchase gives access to one squad for that run: **four drones**, with at
  most one active squad per player. Keep the five existing upgrade rows and
  their prices/caps. Block duplicate purchases and repeated payment.
- [x] Use a separate rocket-drone variant so this work does not change enemy or
  Salvage Drones. Prove flight, target selection and damage before shop integration;
  existing friendly drone creation is not proof of working rooftop combat.
- [x] Prioritize Mortar Spectres, then Mortar Titans. Without a mortar target,
  return near the Harvester and provide support fire against nearby enemies.
  Keep the original three friendly Titans and their roles/drop/replacement rules.
- [ ] Fly to clear positions above or beside targets, and reposition around roofs
  and shields. Respect collision, line of sight and normal damage rules. Prevent
  stuck searches and needless travel between targets; do not shoot through walls
  or bypass shields. Validate difficult rooftop positions on each supported map.
- [ ] Tune the **four-drone squad together** to clear an ordinary mortar Spectre
  squad in roughly **6-10 seconds after reaching a clear firing position**.
  Mortar Titans take longer. Treat this as a balance target requiring combat tests.
- [x] Keep surviving drones and their condition across waves until destroyed.
  Individual losses stay lost; do not automatically refill a partial squad.
- [x] When **all four drones are destroyed**, allow the owning player to rebuild
  four drones **for free with E at the Harvester**, during combat or between waves.
  Reuse a sentry-style interaction and native use bindings. Require the initial
  purchase, block rebuilding while any squad member lives, and guard repeated or
  simultaneous requests so they cannot create extra squads. Keep other Harvester
  interactions usable. No automatic replacement.
- [ ] Use player-owned attack credit for squad kills/damage and Aegis contribution.
  Verify buyer/source attribution in Pilot and Titan views, Auto-Titan use,
  selected-next-Titan changes, rebuilds and LAN. Apply legitimate owned-attack
  modifiers once; do not add a separate Aegis XP rate or per-kill payout.
- [x] Use native icons and short status text only. Do not add a detailed drone
  panel or extra drone rows to the three-Titan Teammates HUD.
- [x] Apply existing paid-purchase and equipment retry rules: refund/remove a
  squad bought in the failed wave's preceding break/combat; restore earlier-wave
  squad count/condition to combat start. Include partial squads, free rebuilds,
  repeated restoration and terminal cleanup without duplicate units or refunds.
- [x] Keep any future checkpoint support separate from permanent Aegis storage.
  Do not enable run saving/resume. New Starts clear the purchase and squad;
  run finish/abandon cleans up the units.
- [ ] Test fresh isolated copies, retain reusable tests/results and remove temporary
  copies. Player-test E interaction, rooftop routes, shields, support fire, squad
  damage/survival, full wipes/free rebuilds, prices, retries, full matches and LAN.
- [x] After implementation, update current plan, installed docs, manual checks and
  source/dependency manifests. No commits, uploads or pull requests are requested.

The implementation is installed. Native Homestead checks cover rooftop combat,
shield flanking, target changes, player credit, the native shop response,
rebuild guards and retry count/condition. The open flight/tuning/attribution rows
retain their all-map, natural Pilot/Titan/Auto-Titan and LAN player checks.

## Aegis numbers and EntityStatus: 2026-10-17

- [x] Confirm HUD plus existing Aegis menus, AI-only teammate rows and name/role/
  numeric HP/shields without a visible replacement countdown.
- [x] Confirm a compact XP line below the native Aegis bar in the existing menus.
- [x] Add fractional Aegis reads, native threshold calculations, per-type live
  updates and maximum-rank presentation without changing XP awards.
- [x] Pin/install EntityStatus 1.5.6 and adapt its rows for the three real NPC slots.
- [x] Complete fresh native HUD/menu, rank boundary, destroyed/replacement and
  rendered 1080p/720p checks (`grouped-1080-final`, `grouped-720-final`). Retain
  failures, verify the clean twelve-mod build and remove temporary copies.
- [ ] Player-test readability during combat, all nine types, natural rank gains,
  menu navigation, Titan switching, retries, full matches and LAN.

## Grapple, Melee Repair and player-style names: 2026-10-17

- [x] Confirm 5% maximum HP per enemy melee hit, swords/Sword Core/Auto-Titan,
  healing while doomed and coding authorization.
- [x] Implement actual Grapple hook lifecycle handling with retained equipment,
  native meter and separate cooldowns.
- [x] Add Melee Repair to the 40-ID pool, Defense, all-nine-chassis compatibility,
  shop/reward/Tab text and native damage handling.
- [x] Replace the rejected floating labels with the complete native player-style
  Titan nameplate and existing friendly slot names. Keep the Titans ownerless NPCs.
- [x] Pass fresh native hook/pull/release/repeat, blocked-cast, exact equipment,
  healing/doom/purchase-cap and native nameplate checks (`combat-notes-final20`).
  Review the rendered frame and retain earlier failures.
- [ ] Player-test physical key 5, native tactical duplicates, respawn, embark/retry;
  melee healing on different enemies, Sword Core, Auto-Titans, doom and executions;
  name placement, walls, screen edges and replacements at the player's resolution.
- [ ] Player-test full matches and LAN. Keep failed checks as failures.

## Native Frontier Defense Expanded menu: 2026-10-16

- [x] Confirm UI-only reuse of private-match controls, removing team panels and
  chat without opening or connecting to a lobby. Coding was requested.
- [x] Add native Match Setup and Settings rows, Start/conditional
  Resume, map/difficulty preview and Back using existing Frontier Defense Expanded actions.
- [x] Complete isolated native checks and rendered review at actual 1920x1080
  and 1280x720. Retain failures and remove the disposable profiles.
- [x] Fix initial Start focus after native menu activation. Offline editor runs
  also reach actual 1280x800; final shell checks retain explicit focus assertions.
- [ ] Player-test physical mouse/keyboard/controller navigation, all submenus,
  natural Start/Resume and a normal match after restart.

## Solo Customize removed: 2026-10-17

- [x] Remove the Customize heading and Pilot/Titan buttons as requested.
- [x] Remove local menu-scene startup, scoped profile services and special
  exit/start handlers; keep the normal direct Solo launch path.
- [x] Move Settings directly below Match Setup and update navigation.
- [x] Keep saved loadouts and existing in-match native editing/saving.
- [ ] Player-test Solo setup, settings, direct Start, Back and in-match loadouts
  after restarting. Static checks do not prove the game no longer crashes.

Setup customization is paused. Do not recreate an editor or retry the withdrawn
scene route without a new approved plan. Prior failure evidence stays local.

## Armory heading repair: 2026-10-17

- [x] Repair the approved row with measured positions and matching click targets.
- [x] Use defined native heading fonts and full-text measurement widths.
- [x] Keep native store controls and tutorials; refresh after balance changes.
- [x] Complete connected rendered bounds, focus and section/return checks at
  1920x1080 and 1280x720; review the final custom heading/currency frames.
- [x] Hide the separate caption Labels and use native store-button captions
  and focus feedback after the player reported that the headings still did not click.
- [x] Confirm actual native click events for both native buttons and all three
  custom tabs, including edge clicks and both returns (`actual-pointer08`).
  Callback-only checks remain separate from input checks.
- [x] Preserve the native 288x40 button ratio and center the buttons in the
  existing heading rows to remove stretched, compressed captions.
- [x] Verify the corrected caption proportions, centered bounds and actual mouse
  routes in `button-aspect01` at 1280x720, including all three custom tabs.
- [ ] Player-test physical mouse, keyboard and controller navigation at the normal
  resolution, including a first-visit tutorial and Team Reserve transfers.

## Native Armory navigation and styling: 2026-10-16

- [x] Confirm coding approval and the requirement to keep the real native Armory.
- [x] Open native equipment directly; add Upgrades/Augments beside its heading
  and return through Armory without an intermediate gate.
- [x] Keep native equipment, purchase, artwork and Team Reserve implementations.
- [x] Use native regular/bold fonts, neutral panels and gold buff/price emphasis.
  Remove generic added-key wording; retain bindings, cooldowns and restrictions.
- [x] Complete isolated native glyph/relative-bounds, scroll and normal-price
  checks. Native VPK comparison preserves every original Armory control.
- [x] Review connected rendered sections and real mouse activation in the final
  native button repair. Retain the earlier stalled comparison runs as history.
- [ ] Player-test physical tab navigation, scrolling, long text, real equipment
  and augment/upgrade purchases, affordability, retries and full matches.

## Shop price rebalance: 2026-10-16

- [x] Set normal augment prices to 750 and all upgrade points to 300 coins.
  Use the same normal prices in testing; preserve existing Armory prices.
- [x] Update current price docs and native price-switch expectations. Refunds
  continue to use the amount actually paid, including older purchases.
- [x] Pass isolated native normal/testing price and actual-payment refund checks; refresh the
  source manifest. The test copy is removed and its results are retained.
- [ ] Player-test 750/300 payments, affordability and retry refunds including testing mode.

## Larger shop and augment text: 2026-10-16

- [x] Confirm 85-90% screen width, most of the height and about 50% larger
  descriptions/supporting text. Coding was requested after this agreement.
- [x] Use an 88% responsive shop, fixed tabs/sidebar and a two-column card pane.
  Enlarge the separate three-card reward menu with the same game fonts and art.
- [x] Replace Up/Down buttons with wheel scrolling and a native draggable thumb.
  Keep category/tab/purchase-update position; hide a scrollbar when cards fit.
- [x] Use clipped native card fills/borders. Restrict RUI icons to the pane;
  the engine does not clip those images through their VGUI parent.
- [x] Protect card press/release against scrolling, stale focus, clicks outside
  the pane and a background application. Keep all server purchase rules.
- [x] Pass native component checks and rendered review at actual 1920x1080,
  1280x720 and 1280x800. Retain failures and remove disposable profiles. The
  separate connected Playing/intro harness timed out before its UI checks.
- [ ] Player-test wheel and thumb dragging, keyboard/controller navigation,
  card purchases and long text in an actual match at the player's resolution.

## Save loadouts when changed: 2026-10-15

- [x] Confirm the reported path: kits edited during Frontier Defense Expanded, then Assault Chip
  displayed in the menu after a crash/restart. Do not change kit defaults.
- [x] Request prompt verified saves after accepted native/custom Titan and Pilot
  edits, slot selection and Pilot side-weapon swaps; keep statistics batched.
- [x] Protect saved/pending Titan kits and selected slots from older native menu
  refreshes; wait for imported kit replication before using live native caches.
- [x] Native before/after comparisons, nine-Titan/ten-Pilot edits, interrupted exit,
  fresh-process menu/server restoration and an actual restored Titan.
- [x] Inject one failed profile-head write and verify automatic retry keeps the
  latest in-match edits without Save/Leave or the routine statistics timer.
- [ ] Player-test physical menu edits, selected kits after a natural crash/restart,
  weapon/kit changes during combat, next drops and full matches.

## Queued Titan selection and execution crash: 2026-10-15

- [x] Reproduce the occupied Ronin changing to Monarch while its soul and
  execution remain Ronin. Retain the failed native check and player crash log.
- [x] Queue FD menu selections for the next Titanfall, including grace/crate
  refreshes. Use the existing next-Titan HUD message and native permission check.
- [x] Complete native checks for current-body retention, repeated native/custom
  selection, Ronin/Monarch finishers and an actual queued Monarch Titanfall.
- [x] Run the full nine-occupied-by-nine-next-Titan matrix in two refresh
  contexts, with retained builds/stats, all nine finishers, Auto-Titan retention,
  nine actual next drops and normal embark.
- [ ] Player-test selecting while embarked, disembarked, doomed and during shop
  breaks; check finishers, upgrades, retries and the next drop in a full match.

## Arc Grenade crash: 2026-10-15

- [x] Reproduce the Angel City capacity-modifier script error in a fresh copy.
- [x] Add the missing Arc Grenade capacity modifier without changing charge limits.
- [x] Validate all six Pilot ordnance definitions at ranks 0-5. Pass 96 native
  rank/Ordnance Expert cases, refresh/rank removal and spent-ammo preservation.
- [ ] Player-test Arc Grenades after Pilot ranks 4/5 and after changing loadouts.
  Check throwing, recharge, respawn and retries during a real match.

## Menu readability, Aegis and friendly names: 2026-10-15

- [x] Correct native label alignment, remove duplicate category text and hide
  hit-target RUI paint without removing input/focus. Keep paging and errors visible.
- [x] Use shop descriptions and separate controls/restrictions on reward cards.
  Remove the reward wave/Titan header line and retain category counts.
- [x] Use earned Aegis locks and native locked art on all nine chassis. Match custom
  rank thresholds to combat; separate and fix unlock text. Remove Brute4's
  Placeholder prefix and use its existing custom icons with the correct renderer.
- [x] Keep Aegis rates unchanged after 60 actual native summary comparisons across
  all difficulties, wins/failures, halfway progress, retries and XP boosts. Check
  duplicate summaries, fractional contributions and permanent failed-attempt XP.
- [x] Assign distinct friendly names from the player's five-name list. Retain slot
  names through replacement/retry and checkpoint restore; accept old nameless saves.
- [x] Native 39-card, 882 Aegis threshold/lock/detail and friendly-name/AI checks.
  Keep failed checks and screenshots as local evidence; remove temporary profiles.
- [ ] Player-test readability at the player's resolution, all focus states and
  mouse/controller paging/selection. Check long Pilot/Titanless descriptions.
- [ ] Player-test natural Aegis progression and earned icons, friendly names after
  deaths/retries, full matches and LAN. Component checks do not prove gameplay.

## Augment shop rework and equipment fixes: 2026-10-14

Coding was requested on 2026-10-14. The code is installed; live gameplay and
some integration checks remain. See the [plan](../design/FD-Roguelike-Plan.md), [text review](../design/FD-Text-Review.md)
and [chosen layout](../design/FD-UI-Proposals.md).

### Agreed decisions

- [x] Choose Category Sidebar: category progress on the left, cards on the right.
- [x] Buy with one card click, with no popup.
- [x] Keep one sentence per augment description and current category bonus.
  Remove the Titan/Pilot footer and all “1 more” or next-bonus hints.
- [x] Name added powers after their original Titan; keep Backup Gun names.
- [x] Set Combat Strafe to 50% and Vector Thrusters to 40%. These values are installed.
- [x] Share Titan augments across all nine Titans. Keep Pilot augments separate.
- [x] Block buying any augment already owned, including after changing Titans.
  Allow buying it again only after a retry has removed and refunded it.
- [x] Keep owned augments out of free wave cards and their rerolls.
- [x] Agree retry refunds and equipment restore, including the preceding shop break.
  The player confirmed the examples; all asked retention questions are answered.
- [x] Clarify that the equipment request covers deployed Armory Arc Traps.
- [x] Inspect current cleanup, save restore and Resume visibility; check the preview.

### Shop and descriptions

- [x] Replace the random paid offer and paid reroll with all 39 augments in
  Defense, Mobility, Firepower, Core and Pilot categories.
- [x] Build the chosen sidebar with game fonts/icons, scrolling cards and
  mouse, keyboard and controller navigation. Keep Armory and Upgrades;
  rename Augments & curses to Augments.
- [x] Show name, one-sentence description, price and owned or blocked state.
  Put needed requirements, keys and Titan restrictions in separate fields.
- [x] Buy immediately on click. Keep the shop open and preserve focus/scroll.
  Update coins, cards and counts there; show errors without a popup.
- [x] Keep owned cards visible but prevent another purchase or payment.
  Check ownership in the game logic as well as the menu, including repeated clicks.
  Allow buying different augments without a per-wave purchase limit.
- [x] Set augment prices to 750 and upgrade points to 300, including testing mode,
  following the 2026-10-16 request.
  Keep Armory prices unchanged.
- [x] Keep one Titan collection across all nine Titans; allow buying for later
  use on another Titan. Apply and count effects only where usable.
  Keep one Pilot combo, separate Battery Raider, Titanless restrictions and
  required augments.
- [x] Apply the reviewed descriptions to shop, rewards, owned list and HUD.
  Use “Use [Titan]'s [ability] as an additional ability.” for added powers.
  Keep Backup Gun names and only their first proposed sentence.
- [x] Review remaining menu/error wording before adding the information board.
- [x] Show real category counts/progress with one current-bonus sentence.
  Remove the footer, next-bonus hints and highest-bonus sentence.
  Count usable Titan augments only; exclude Pilot augments and upgrade points.
  At four, replace the two-augment bonus. Use the values in the plan.
- [x] Keep free three-card wave rewards and their rerolls. Exclude all owned
  Titan/Pilot augments, including inactive Titan augments. Replace ready cards
  after a purchase and reject old card clicks for an owned augment.
- [x] Keep each free reward once-only through retry/Resume. Use the 100-coin
  Cash Reserve when no eligible augment remains. Removed, refunded augments
  can become eligible again.

### Buffs and curse removal

- [x] Apply Combat Strafe's 50% reduction to aiming/firing movement penalties.
  Update live effects and their generator; keep normal movement and fire rate.
- [x] Apply Vector Thrusters' 40% dash distance increase in both places.
  Keep dash cost and recharge rules. Actual dash/Core checks remain below.
- [x] Keep normal abilities, added Titan keys 1–9/Shift+1–9, Pilot keys 4/5
  and separate cooldowns.
- [x] Remove all curse rules, rolls/rerolls, commands, prices, messages, stored
  state and weapon/player penalties. Preserve saves and prevent old curse data
  from bringing effects back. Report broken save files clearly.

### Unlocks and Resume button

- [x] Make all nine Titans available from the start in Frontier Defense Expanded selection,
  editing and game checks, before the first match and on fresh/existing profiles.
  Keep earned kits/Aegis, saved loadouts and other modes.
- [x] Make both sentries and Harvester Shield Boost available from the start.
  Keep prices, equipment limits and other purchase rules.
- [x] Show Resume Previous Run only for a readable, supported, unfinished run.
  Hide button/background while checking or for absent/finished/abandoned runs.
  Skip it in navigation. Check on menu open/return and before Resume launch.
- [x] Keep save errors separate from “no run”; preserve files and backup recovery.
  Do not enable saving or automatic Resume without a request.

### Retry refunds and equipment

- [x] Record paid purchases from before the preceding shop break, separately
  from equipment condition recorded at combat start. Keep free rewards separate.
- [x] On a normal retry, remove and refund every paid purchase from that break
  and failed combat: augments, upgrade points, equipment and unused items.
  Refund the actual coins paid once, including testing prices.
- [x] Remove failed-attempt earnings and bank transfers while keeping earlier
  money. Check refunds, bank totals and cash limits together; create no extra coins.
- [x] Restore earlier-wave equipment to combat-start positions, health, shields
  and remaining resources, even if destroyed during the failed attempt.
  Restore earlier unused items and Shield Boost charges. Exclude refunded items.
- [x] Change cleanup that clears all carried items/boosts. Prevent duplicate
  refunds, equipment or damage when retry/cleanup runs more than once.
- [x] Keep combat-save Resume separate: restore combat-start state, including
  preceding-break purchases; undo combat purchases/earnings. Between-wave saves
  keep save-time choices/items. Resume uses no retry, a fresh Pilot, current
  loadout and zero Titan meter.
- [x] Keep claimed free rewards and permanent XP/credits/unlocks. Successful
  waves keep their earnings/purchases for later retries. Keep fresh New Starts,
  normal game retries, normal Titan/Monarch rules and first retry Titan's one-time refill.
  Keep three friendly Titans and their existing roles and return timing.
- [x] Add deployed Arc Trap save/restore: location, direction, owner, remaining
  resources and deployment wave. Restore once without replaying damage.
- [ ] Check sentries beyond their first restored spawn: health, shields, owner,
  deployment wave, kills, disabled/repair state, pickup/refund and counts.
- [ ] Reproduce and fix unexpected losses during combat, Resume, retries and
  later waves. Check placement, owners and limits. Combat loss is not yet reproduced.
- [x] Coding request received on 2026-10-14. Ask before adding a new important behavior choice.

### Testing and completion

- [x] Native server/model checks: ownership, prerequisites, nine-Titan compatibility,
  ready/old reward cards, exhaustion, prices, real failure-hook refunds, spent
  earnings, bank transfers, cash caps and repeated calls.
- [x] Actual native Combat Strafe weapon checks on nine chassis, base/max Aegis
  and mobility kits, with unchanged fire rate and ammo.
- [x] Native card/menu bounds at 1280x900 and 1920x1080, all 39 IDs, owned guards,
  retained scroll, bonus text, hidden unchecked Resume and frontend availability.
- [x] Native checkpoint schema and combat/intermission writes/read-back with retry
  ledger, Arc Trap recharge, item IDs and reward claim; semantic backup recovery,
  legacy penalty cleanup and finish marker. This is not entity reconstruction.

The live fixture did not advance past the hidden frontend in this environment.
Its failures/timeouts are retained. The full integration/player checks below
remain open; component results do not count as gameplay passes.

- [x] Use fresh copies under `.fd-preparation/testing`. Keep reusable checks and
  clear results under `.fd-preparation/test-results`; remove temporary copies.
- [ ] Check all 39 cards, repeated/old clicks, prices, required augments, Pilot
  combo/Titanless limits, all Titans and every category bonus.
- [ ] Buy augments, change Titans and finish later waves. Check reward cards and
  rerolls, ready cards, nearly empty choices, retry/Resume and the cash fallback.
- [ ] Check no-run, finished, broken and valid saves; Resume navigation; all nine
  Titans with no earned unlocks; and the three unlocked support items.
- [ ] Check new games, combat/between-wave saves, fresh-process Resume, earlier
  destroyed equipment, restored charges, repair, pickup/refund and later waves.
- [ ] Check break/combat refunds, earlier items, free rewards, actual paid prices,
  cash limits, bank transfers and repeated retries. Never refund or reward twice.
- [ ] Player-test controls, combat, both buffs, equipment survival, natural retries,
  full matches and LAN. Preview/startup checks do not prove gameplay works.
- [x] After coding, update installed docs, manual checks, local-source manifest
  and changed upstream files in `manifests/dependency-overrides.json`.
  Keep five local mods and pinned dependencies. No commits or uploads.

## Visible Resume button: 2026-10-14

- [x] Add Resume previous run between Start New Run and Back, using the existing
  native button style, confirmation and save checks.
- [x] Fresh native menu bounds, absent-save message, confirmation, restored
  combat match and verified save/leave; pinned dependency rebuild/source checks.
- [ ] Player-test mouse/controller selection and Resume after restarting the game.

## First code review fixes: 2026-10-14

- [x] Store integer Monarch checkpoint scaling and normalize the supported old
  zero-float life state during Resume; reject other malformed life state.
- [x] Protect Monarch's soul-death callback from null damage records.
- [x] Validate profile field types before selecting a head, including first-boot
  edits; generate/copy the types from the pinned native persistence definition.
- [x] Restore Pulse/Holo Fast Embark after native loadout resets.
- [x] Retain frontend dirty slots through failed writes, bounded retries and edits
  made during an in-flight write; keep pending menu caches protected.
- [x] Correct both Mortar Spectre index loops for squads larger than four.
- [x] Fresh native write/combat/intermission restart checks, including old Monarch
  float zero, null/real deaths, actual passive reset, failed/concurrent frontend
  edits and current-record type corruption with valid backup recovery; five-NPC
  mortar loops, pinned rebuild, field-schema repeatability and source checks.
- [ ] Player-test Monarch drops after Resume, normal deaths/retries, Pulse/Holo
  loadout changes/respawns, frontend edit persistence and full mortar combat.

## Reported gameplay issues: 2026-10-13

- [x] Diagnose the 2026-10-14 Angel City Mortar Spectre inventory crash; reproduce
  occupied-slot exhaustion in the native siege controller.
- [x] Give NPC mortars a primary-slot Archer variant; preserve the Pilot Archer's
  Anti-Titan type, native mortar settings and original-gun cleanup.
- [x] Fresh native repeated swaps, spare-gun retention, exact Mastiff/mod cleanup,
  native missile firing/mortar controller and ordinary Archer classification.
- [ ] Player-test Angel City Regular mortar combat, nearby-enemy weapon switching,
  Harvester damage, hacking/death and a full match.

- [x] Apply Slipstream as a sprint-only 50% native speed effect; restore paid sprint
  through the standing pose mask and respect the four-entry native stance limit.
- [x] Verify actual native dash/sprint, refresh/expiry, all paid ranks and their
  Slipstream combination, unchanged walking and cleanup preserving another buff.
- [ ] Player-test Slipstream in natural combat and across other chassis, embark
  transitions and native effects.
- [x] Reproduce Pilot menu cache reverting during connection despite correct
  saved MyLadout/SMR and later correct UI-player persistence.
- [x] Protect import-time caches and refresh/repaint both client and UI after
  native replication; preserve saved files and the existing menu layout.
- [x] Add temporary buff icons, activation pulse, duration bars/countdowns, paused
  Slipstream state and expiry/death/body/scoreboard cleanup.
- [x] Native two-run checks for all Pilot slots, open menus and connected edits;
  native HUD timers/refresh/expiry/Core cancellation/death, real Flight/Wall,
  scoreboard visibility and a rendered image.
- [ ] Player-test natural edits across runs/restart and buff clarity in combat,
  other resolutions/chassis, borrowed defenses and full matches.

- [x] Restore Pilot 1/2/3 weapon slots while keeping Titan numbered powers,
  Pilot 4/5, F1/F2/F3 and both wheel directions. Use valid native slot commands.
- [x] Reproduce Colony Brute4 + Turbo Engine + Dash Reserve settings crash;
  use multiplicative Reserve cost modifiers and update the asset generator.
- [x] Ignore null soul-death damage information during shutdown.
- [x] Fresh native controls and nine-chassis/kit dash checks, including charged
  amount, refresh/removal and unchanged health/shields. See verification.
- [ ] Player-test physical Pilot 1/2/3, MGL pickups, embark/disembark and replacement
  Brute4 with Turbo Engine + Reserve on Colony; complete a full combat match.

- [x] Add immediate permanent credits for actual Pilot/weapon/Titan XP increments;
  exclude Aegis/faction XP, capped excess and the old duplicate match-end payout.
- [x] Preserve saved Pilot fields across native frontend cache refreshes; persist
  slot selection, side-weapon swaps and first-boot edits. Read local menu credits.
- [x] Native checks: immediate credits, cap/exclusions, duplicate prevention,
  saved balances, SMR menu/spawn agreement, first-boot edits, slot selection,
  side-weapon swaps, combat/intermission restart and living-Pilot Save/Abandon.
- [ ] Player-test natural XP/coins, menu edits and SMR agreement, failed waves,
  full matches and permanent balances after Save/Abandon and restart.

- [x] Keep hostile props out of friendly NPC path/AI-settings calls; guard the
  firing-point helper and retain native equipment combat.
- [x] Budget shared hunter searches across frames, stagger decisions after landing
  and back off unchanged failed positions with movement/clear-shot recovery.
- [x] Batch routine permanent-profile saves every 30 seconds, pace native field
  collection, cache paths, reuse snapshots and serialize/coalesce player writes.
  Keep prompt wave-result/exit saves and verified backups. Crash-loss tradeoff approved.
- [x] Native checks: Relic/Canal hostile props and shared search/backoff rules;
  timed continuous-stat batching, unchanged writes, boundary saves, failed-write
  recovery and fresh-process combat/intermission Resume/Abandon. See
  [verification](../VERIFICATION.md) for limits and retained failure evidence.
- [ ] Player-test Relic tripwires, friendly hunting/rooftops, FPS stutter, natural
  failed waves, full matches and Save/Resume with batched permanent progress.

- [x] Replace Pilot wheel tap cycling with selection through all carried guns;
  explicitly preserve the MGL's Anti-Titan classification.
- [x] Reduce repeated permanent-profile transfers to changed fields, while verifying
  the complete file; add exit waiting/failure dialogs and return to the main menu.
- [x] Fresh native checks: MGL type/three-slot controls/carrier ammo, verified
  profile deltas, failed writes, combat/intermission save/resume, Abandon and
  replacement confirmation. Titan wheel/direct controls and Core/carrier locks
  passed the existing regression. See [verification](../VERIFICATION.md).
- [ ] Player-test MGL retention/switching with an Alternator, ground pickups, Pilot
  abilities, respawns and Titan exits. Confirm both exit buttons, saved-run Resume
  and abandonment through natural combat and intermission.

## Next development: implementation in progress

The [next plan](../design/FD-Roguelike-Plan.md#next-development-plan-local-progression-resume-and-controls)
records the user decisions and exact starting values. Coding was requested on
2026-10-12. The user authorized enabling saving with the fresh-Pilot resume rule.

- [x] Agree first-boot defaults, gameplay unlock progression, retained cosmetics,
  all nine selectable chassis and independent Aegis progress.
- [x] Agree full wave-start rollback for active-wave saves, retaining all permanent
  XP; abandon keeps permanent progress. Preserve the different normal retry rules.
- [x] Select four Mobility and three Core additions with starting values; confirm
  Core Guard instant protection and half-damage Encore Aftershock.
- [x] Confirm free save/resume rewinds, combat-contribution Aegis allocation and
  Aftershock ignoring Overdrive/Extended Operation while retaining Firepower.
- [x] Settle the Aegis contribution metric/Pilot-only credit, restored Aegis ranks,
  deployed equipment/temporary effect snapshots, Mobility stacking and dash
  acquisition rules, Aftershock obstruction/slow refresh, borrowed unlock rules,
  LAN save scope and the proposed single-save-slot policy before affected coding.

Native development checks now pass for first-boot defaults, profile restart and
full custom-loadout library restoration, nine-chassis Aegis thresholds, failed
attempt/final-summary Aegis accounting, backup/history safeguards, Titan resources,
three friendly Titans and sentry reconstruction. Normal, extended and Encore
Barrage Aftershock also pass. `checkpoint-effects06` adds spent sentry shields,
salvage drone resources/independent expiry, walls without replayed Field Repair,
flight phase without another lift-off, JSON Pilot cooldown keys and remaining
Stim/cloak/Phase Shift expiry. These checks use isolated copies. Local permanent profiles and the new checkpoint
save path are enabled. Native integrated combat/intermission save, fresh-process
resume, failed-write, abandon/finish and replacement checks pass.
Resume gives a fresh living Pilot with the current selected loadout, intro skipped
and Titan meter zero. Player bodies, Pilot ammo, Titans/Auto-Titans and active
player effects are deliberately excluded. Armory Arc Trap reconstruction is now
part of the rework checklist above. Other traps, decoys/active controllers and
LAN ownership/join/reconnect work remain deferred.

- [x] Fix Titan wheel cycling through all regular guns in both directions; keep
  F1-F3, native inventory, borrowed carriers and Core locks intact. Pilot wheel
  cycling now covers all three slots after the reported MGL fix.
- [x] Ignore Space in reward selection; require fresh mouse/Enter/controller
  activation and keep reroll/claim targets separate.
- [x] Audit native progression, stable local identity, all loadout storage and
  Archon/Brute4 earned Aegis thresholds.
- [ ] Deferred: LAN host/guest save ownership, joining and reconnecting.
- [x] Implement separate permanent profile storage: first-boot defaults, weapon/
  kit progression, independent nine-Titan Aegis and unchanged cosmetic unlocks.
- [x] Implement versioned wave checkpoints and the revised resume reconstruction,
  including money/bank, purchases, offers, once-only rewards, retries, Harvester,
  three friendly slots and supported equipment. Use fresh-Pilot spawn on resume.
- [x] Verify sentry shields, salvage drone resources/lifetimes, walls/Field Repair,
  flight phase and remaining Stim/cloak/Phase Shift; retain Pilot cooldown slots
  across JSON restoration. This does not complete wave reconstruction.
- [ ] Deferred: reconstruct deployed Tether/Tripwire traps, decoys and remaining
  native or borrowed active controllers. This does not block the revised resume.
- [x] Replace dead-player/Pilot combat-inventory reconstruction with the approved
  fresh-Pilot spawn rule. Purchased equipment remains part of the run checkpoint.
- [x] Check coherent wave/world metadata through a fresh server and explicit resume.
- [x] Add Leave and abandon / Save and leave game / Cancel; verify both records
  before exit and show failures without disconnecting or losing the valid backup.
- [x] Add explicit Resume previous run and finished-run/replacement handling.
- [x] Add Dash Reserve, Combat Strafe, Slipstream and Vector Thrusters.
- [x] Add Core Guard, Core Conduit and Core Aftershock with the agreed Encore rule.
- [x] Audit 39-ID free/paid pools, category totals 9/8/10/8 and at least four usable
  Mobility augments per chassis; keep Pilot separate and all existing IDs.
- [x] Native checks: first boot, XP retention, restart/rollback, intermission changes,
  duplicate claims, failed writes/backups, abandoned/finished runs and replacement
  confirmation on fresh copies. Retain clear failure evidence.
- [ ] Player-test natural retries, full-match victory/final defeat and long gameplay.
- [ ] Player-test real saving/resume, controls, progression, seven augment effects,
  Core endings/Encore, full matches and LAN; update docs/manifests after coding.

## Shared-upgrade rework: installed, player checks pending

- [x] Audit installed meter scaling and all 33 augment IDs. The old raw audit
  logs were removed in the 2026-10-18 cleanup; summaries and the decision remain.
- [x] Confirm shared ownership, five 400-coin points, caps/rounding, category tiers,
  2.5% grunt gain, Core Reserve removal, Encore, per-opening rerolls and animations.
- [x] Record the original Northstar Mobility limit and implementation order;
  the seven additions now provide at least four usable Mobility IDs on every chassis.

Installed in Local.FDRoguelike/Local.FDPowers 0.7.0, schema 9. Focused evidence:
`.fd-preparation/test-results/fd-shared-upgrades-2026-10-12/README.md`.

- [x] Share purchased ranks, Titan augment ownership, keys and cooldowns per player/
  run. Separate ownership, offer eligibility and compatibility; retain one wave claim.
- [x] Add the five shop rows/caps/400-coin costs, magazine rounding, Scorch points
  2/4 and bundled Pilot charges/reload/tactical. Cover native/added timed abilities.
- [x] Fix four-human meter baselines, both 2.5% grunt rewards and once-only gain
  multipliers. Exclude restores/refills/spending; correct repeated score scalar use.
- [x] Add compatible Defense/Firepower/Mobility tiers, multiplicative reductions and
  all owned outgoing damage, including selected-type Pilot damage and spawned attacks.
- [x] Remove Core Reserve; add 200%/400% storage. Retain duration/instant spending,
  Encore, Emergency Activation, Monarch and post-Core/Barrage recovery.
- [x] Add queued category notifications and three icon-only card rerolls. Validate
  opening/card revisions, reset on reopen and preserve one reward per wave.
- [x] Update shop/HUD/Tab text without changing approved layout or assigned keys.
- [x] Run focused shared-state, cost, rounding, damage/gain, lifecycle and UI checks
  on fresh copies. Record failures clearly; retain reusable tests/results.
- [ ] Player-test all nine types, controls/combat, animations, Cores, full matches,
  retries and two-human LAN. Startup/model checks do not prove gameplay.
- [x] Update local/upstream manifests and installed docs after source changes.

## Installed features: player checks pending

- [x] Apply approved 2026-10-12 Monarch Encore balance: half max shields, no
  progression/stat step or health heal; keep independent Second Wind.
- [x] Add missing Monarch reload-step modifiers to the Leadwall backup so paid
  progression can apply its normal weapon stats without a script error.
- [x] Remove failed-attempt combat earnings on retry, including bank transfers;
  retain earlier cash/purchases/rewards and clear earnings only once.
- [x] Pass fresh native cash bookkeeping and Monarch paid/Encore attack checks;
  retain failure evidence and remove all temporary test profiles. See verification.
- [ ] Player-test these changes through natural failures/retries and Monarch combat.

All 39 augments, shared upgrades/ownership/keys/cooldowns, compatibility tiers,
Last Stand, native borrowed powers/controllers, HUD/Tab, backup guns, execution
rewards, drones, 200%/400% Core storage, free Encore and three one-combo Pilot
choices are coded. Core Reserve/Emergency Reserve/Long Stride are removed.
Explicit solo saving is enabled; automatic resume is not used. Later features below remain separate.

Use [manual checks](../MANUAL_TEST.md) for the detailed procedures:

- [ ] Barrage firing/recovery with 0/1/2 backups, scaled duration/Encore and interrupted
  casts, death/eject/disembark. Check wheel/F1â€“F3 and held/Shift release handling.
- [ ] Solo/card/shop/Titan/Aegis/Tab mouse/controller use, focus, full-card clicks,
  empty summary/credit area and spacing at the player's resolution.
- [ ] All five menu difficulties match the HUD/combat, including Hard after Easy.
- [ ] Full Homestead Easy/Black Water Canal Hard matches, real retries, one-time
  refill, retained state, victory/final defeat and fresh Start.
- [ ] Friendly guard/hunter routes, rooftop/air targets, 60s replacements and War
  Games landing clearance. The 12-map Regular spawn check is not a full-match pass.
- [ ] All augment effects, native duplicates, animations and weapon/ammo restoration
  across death, switching, embark, retry and reconnect; custom Titans/Aegis included.
- [ ] Two-human LAN join/reconnect/host exit with separate player state.
- [ ] Fresh source installation in another folder/PC.

## Later features

- [ ] Twenty-wave schedule and wave-15/20 pacing; full-match validation.
- [ ] Native HUD icon polish beyond the agreed additions above.
- [ ] Grunt reinforcement first; Side Objectives on even waves after 30s; wider
  maps/recruits after pacing and AI checks.
- [ ] Further save/resume features beyond the agreed wave-checkpoint plan, after
  durable/corrupt-file checks and any new required user decisions.

## Project preparation

- [x] One live source, strict Git allowlist, current docs separate from history and
  reusable tests separate from disposable profiles/results.
- [ ] Owner chooses the release license, reviews tracked files and commits/uploads.
