# Remaining work

Updated 2026-10-13. The [final plan](FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments)
contains exact values, file targets and acceptance checks. Shop prices are
currently 1 coin for testing, as requested on 2026-10-12; normal point price is 400. The
[older checklist](../history/design/FD-Roguelike-TODO.md) is historical.

## Reported gameplay issues: 2026-10-13

- [x] Replace Pilot wheel tap cycling with selection through all carried guns;
  explicitly preserve the MGL's Anti-Titan classification.
- [x] Reduce repeated permanent-profile transfers to changed fields, while verifying
  the complete file; add exit waiting/failure dialogs and return to the main menu.
- [ ] Player-test MGL retention/switching with an Alternator, ground pickups, Pilot
  abilities, respawns and Titan exits. Confirm both exit buttons, saved-run Resume
  and abandonment through natural combat and intermission.

## Next development: implementation in progress

The [next plan](FD-Roguelike-Plan.md#next-development-plan-local-progression-resume-and-controls)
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
player effects are deliberately excluded. Traps/decoys/other active controllers
and LAN ownership/join/reconnect work are deferred by the user.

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
- [ ] Deferred: reconstruct deployed Tether/Tripwire/Arc traps, decoys and remaining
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

- [x] Audit installed meter scaling and all 33 augment IDs; retain evidence in
  `.fd-preparation/test-results/fd-shop-category-audit-2026-10-11`.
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
