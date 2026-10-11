# Remaining work

Updated 2026-10-12. The [final plan](FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments)
contains exact values, file targets and acceptance checks. The
[older checklist](../history/design/FD-Roguelike-TODO.md) is historical.

## Shared-upgrade rework: installed, player checks pending

- [x] Audit installed meter scaling and all 33 augment IDs; retain evidence in
  `.fd-preparation/test-results/fd-shop-category-audit-2026-10-11`.
- [x] Confirm shared ownership, five 400-coin points, caps/rounding, category tiers,
  2.5% grunt gain, Core Reserve removal, Encore, per-opening rerolls and animations.
- [x] Record Northstar's accepted two-only Mobility limit and implementation order.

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

All 32 augments, shared upgrades/ownership/keys/cooldowns, compatibility tiers,
Last Stand, native borrowed powers/controllers, HUD/Tab, backup guns, execution
rewards, drones, 200%/400% Core storage, free Encore and three one-combo Pilot
choices are coded. Core Reserve/Emergency Reserve/Long Stride are removed.
Saving and automatic resume remain paused. Later features below remain separate.

Use [manual checks](../MANUAL_TEST.md) for the detailed procedures:

- [ ] Barrage firing/recovery with 0/1/2 backups, scaled duration/Encore and interrupted
  casts, death/eject/disembark. Check wheel/F1–F3 and held/Shift release handling.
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
- [ ] More Mobility augments and native HUD icon polish.
- [ ] Grunt reinforcement first; Side Objectives on even waves after 30s; wider
  maps/recruits after pacing and AI checks.
- [ ] Saving/resume only after explicit authorization and durable/corrupt-file checks.

## Project preparation

- [x] One live source, strict Git allowlist, current docs separate from history and
  reusable tests separate from disposable profiles/results.
- [ ] Owner chooses the release license, reviews tracked files and commits/uploads.
