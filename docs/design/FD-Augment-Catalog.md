# Frontier Defense augments

**Revision installed, 2026-10-19.** There are **41 coded augments**, with
Defense 10, Mobility 8, Firepower 11, Core 8 and four separate Pilot IDs. Augments
cost 500 and points cost 200, including testing mode; original-price retry refunds
remain. Monarch keeps native Superior Chassis and all nine upgrades, with full
normal shield refills and half-shield Encore, without custom growth or Core heals.
The tier-3 missile system has a larger blast, faster locks/recharge and hostile
infantry/drone targeting. Its new augment gives other Titans ten missiles per full
charge. Monarch's own six/twelve capacities remain native. Explicit solo saving
and manual Resume are enabled, including Mortar Hunter checkpoints. See the
[specification](FD-Roguelike-Plan.md#save-monarch-and-build-balance-plan-2026-10-19)
and [verification](../VERIFICATION.md). All effects still need natural player
combat tests. Schema 9 and existing augment IDs are retained; old run records are
accepted without repricing paid purchases. New Starts clear ownership.

The [shared rework](FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments)
is installed. Ownership, ranks and cooldowns are shared across all nine Titan types;
compatibility controls active effects and each chassis's numbered list. Core Reserve is removed.

The [agreed next additions](FD-Roguelike-Plan.md#seven-new-augments-and-starting-values)
are Dash Reserve, Combat Strafe, Slipstream, Vector Thrusters, Core Guard,
Core Conduit and Core Aftershock. They are coded in the installed 41-ID pool.
Category totals are Defense 10, Mobility 8, Firepower 11 and Core 8, plus four
separate Pilot IDs. Their values and acceptance rules stay in the next plan.

## Shared rules

- Categories: Defense, Mobility, Firepower and Core. Count distinct compatible
  Titan IDs, excluding shop/Pilot upgrades. Two/four milestones only; four replaces
  two. Mixed categories work independently, with no extra set bonus.
- One collection per player/run across nine types. Apply/count compatible ownership;
  offer only unowned eligible IDs. Pilot Firepower uses the selected next type.
  Every chassis now has at least four usable Mobility IDs, including Northstar.
- Keep normal abilities. Number usable borrowed powers 1–9 in acquisition order
  without gaps or Shift-number controls. Cooldowns are shared across types and
  independent of native copies. Release addresses the slot pressed. Flight excludes Northstar; backup guns
  exclude native duplicates. Field Repair needs Wall; Afterburner needs Flight.
- Cap new ownership at nine borrowed Titan powers; passives, backup guns and Pilot
  powers do not count. Preserve older over-cap ownership, activating only its first
  nine acquired borrowed powers. One active Pilot combo, separate from passive Battery
  Raider. One held shield; retain native attack restrictions and release handling.
- The paid shop lists all 41 augments, with no duplicate purchases. Augments cost
  500 coins, including testing mode. Free rewards keep three random
  unowned cards, with one free reroll per card per UI opening. The native Tab
  layout remains. See [UI rules](FD-UI-Proposals.md).
- Control is removed; Support becomes separate Side Objectives. Favor native effects;
  new visual layouts require approval.

## Category bonuses

**Installed:** Defense −15%/−30% ordinary damage; Firepower +15%/+30% all owned
Titan/Pilot damage; Mobility −25%/−50% dash recharge time; Core 200%/400% storage.
Exact stacking, compatibility and gain rules are in the final plan.

All listed timings are before shop points. Five Titan ability points reduce native
and added timed cooldowns by 40%, including Flight/Wall. Five Pilot points reduce
native/added tactical cooldowns and reload time by 40%, and raise ordnance to three
usable throws. Each point costs 200 coins, including testing mode.

## Defense

| Augment | Installed effect |
| --- | --- |
| Melee Repair | Each successful Titan melee hit on an enemy heals 5% of the attacking body's current maximum HP, capped at full. Includes swords/Sword Core and Auto-Titans. Works in the doomed health pool and preserves doom. |
| Field Repair | Owned Particle Wall restores 50% max shield, capped at full. Separate augment; requires Wall. |
| Last Stand | Native doomed entry refills shields once per actual Titan life; no health rescue/resurrection. See lifecycle rules below. |
| Shield Gate | Shield break gives 80% damage reduction for 3s; full shields rearm. Separate native FD HUD animation. Native break-hit/expiry checks passed; rendering pending. |
| Execution Cover | Successful execution leaves native Electric Smoke at the finish spot. |
| Monarch's Energy Siphon | Native Monarch attack and shield recovery; independent 12s cooldown. |
| Scorch's Heat Shield | Native Scorch shield; hold up to 4s, cooldown 12s from activation. Release/cancel supported; blocks primary fire. |
| Ion's Vortex Shield | Native Ion shield; hold up to 4s, 12s cooldown, catch/refire on release. |
| Tone's Particle Wall | Native Tone wall, 6s duration, 10s cooldown from deployment. Retains native defensive slots, including Legion Gun Shield. All nine creation/slot checks passed; Tone's native copy stays separate. |
| Northstar's Tether Trap | Native Northstar placement; independent 12s cooldown. |

### Near-death lifeline: Last Stand

Use the native doomed-entry event: refill shields fully once per actual Titan soul/
lifetime, including its Auto-Titan. Keep doomed health/state, executions, forced
destruction and health loss native. No friendly NPC/Harvester effect or resurrection.
Guard duplicate callbacks. Waves, embark, type changes, reconnect and artificial
retry cleanup do not rearm it; actual death/new lifetime does. Shield Gate/Thrusters
keep separate triggers. Native refill/repeated-callback/post-doom damage checks
passed; player lifecycle timing remains pending.

## Mobility

| Augment | Installed effect |
| --- | --- |
| Northstar's Flight | One ID; 6s flight, 18s cooldown after ending. Native/custom Titans except Northstar. |
| Afterburner | Native dash bursts during owned Flight, spending normal dash charges. Requires Flight; excludes Northstar. |
| Ronin's Phase Dash | Native Ronin phase, 1s duration, independent 12s cooldown. |
| Emergency Thrusters | +50% movement speed for 3s on native doomed entry, once per transition. |
| Dash Reserve | +1 dash capacity; preserve charged amount on acquisition and refresh. Native kit capacity remains. |
| Combat Strafe | Reduce aiming/firing movement penalties by 50%; keep ammo and fire rate. |
| Slipstream | +50% sprint speed for 3s after a dash; refresh without stacking. Updated at the player's request on 2026-10-13. |
| Vector Thrusters | +40% dash distance; normal charge cost and recharge rules. |

## Firepower

**Monarch's Multi-Target Missiles** is installed. It costs 500 coins, uses the
next free added Titan key and counts as one compatible Firepower augment. Hold to
lock and release to fire. A full charge holds ten missiles total across targets;
partial use keeps remaining charge. Recharge is 9 seconds plus a 1-second delay,
then the normal ability-rank multiplier applies. It is inactive on Monarch and
cannot be bought or offered there. Native Monarch still earns tier-3 missiles
through its selected third Core or a later unowned-upgrade roll.

| Augment | Installed effect |
| --- | --- |
| Monarch's Multi-Target Missiles | Hold/release native tier-3 locks; up to 10 missiles total, 9s recharge + 1s delay. Larger blast and faster locks; excludes Monarch. |
| Backup Gun: XO-16 | Native alternate primary; excludes Monarch. Normal ammo/reload/switching, retains original gun. Both backups can coexist. |
| Backup Gun: Leadwall | Native alternate shotgun; excludes Ronin. Same switching/ammo rules. |
| Ronin's Arc Wave | Native Ronin attack; independent 10s cooldown. |
| Scorch's Fire Wall | Native Scorch attack; independent 10s cooldown. |
| Ion's Laser Shot | Native Ion attack; independent 10s cooldown. |
| Northstar's Cluster Missile | Native Northstar attack; independent 12s cooldown. |
| Ion's Tripwire | Native Ion placement; independent 12s cooldown. |
| Salvage Drones | Actual Titan death spawns five friendly rocket drones for 30s; never retry/round-end cleanup. |
| Battery Thief | Successful execution applies one native battery benefit directly; no collectible. Deduplicate Monarch's native benefit. |
| Titanless pilot | No Titan: 2× Pilot health/tactical recharge, native Amped Weapons, +50% reload rate. Hard+ unlimited reserves with normal reloads. Eject/self-destruct; block calls/earning and Titan purchases/offers. Retain run ownership through retry; stored builds inactive. |

Each borrowed ability is a distinct ID in its listed category. The older Monarch
borrowed-Core idea is deferred; any future version must retain its native Core.

## Passive pilot augments

| Augment | Installed effect |
| --- | --- |
| Battery Raider | 2× enemy battery-stealing animation speed, +2 carrying capacity (FD total 3), +100% removal/rodeo-grenade damage. Passive Pilot ownership; Titanless eligible; cards/shop/Tab included. |

Pilot passives add no Titan category count and consume no combo slot. Death/type
changes/retry retain ownership; supported manual Resume keeps it; New Start clears it.
Native battery use/death drops remain.

## Pilot

Each Pilot row is one two-skill augment. Retain the normal tactical; added copies
use independent cooldowns and **4/5** on foot. Battery Raider is passive, labelled
Pilot and outside the one-combo limit.

| Augment | Key 4 | Key 5 | Automatic perk |
| --- | --- | --- | --- |
| Movement Demon | Stim | Grapple | — |
| Cloak + Phase Shift | Cloak | Phase Shift | — |
| Pulse Blade + Holo Pilot + Phase Embark | Pulse Blade | Holo Pilot | Native Phase Embark |

- One active combo per player/run, separate from Titan builds. Hide all combo
  offers/rerolls after acquisition and enforce the limit server-side, including
  stale offers. Native tactical duplicates remain allowed.
- Death/type changes/replacement/retry retain ownership; New Starts clear it.
  Manual Resume retains supported ownership. Pilot IDs never count toward Titan milestones.
- Deactivate Pilot effects/HUD while embarked; restore on disembark/eject. Use
  native cancellation and independent cooldowns, guarding overlapping copies.
- The compact ability list shows native icons, keys 4/5 and ready/active/cooldown.
  Tab lists
  the combo/perk. Pilot/Titanless paths can offer combos; Phase Embark has no effect
  when Titanless prevents embarking.

## Core

| Augment | Installed effect |
| --- | --- |
| Second Wind | Successful Core use refills shields to 100% once per activation; duplicate guard, no health healing. |
| Overdrive | +50% Core damage, −25% duration. |
| Extended Operation | +50% Core duration, −25% damage. |
| Emergency Activation | Duration Cores start at 50%, with proportional duration; instant/Monarch require 100%. |
| Encore | One free repeat: half duration or half instant damage, no charge spent or Encore chain. Monarch adds 50% max shields, capped at full, with no upgrade/stat step or health heal. |
| Core Guard | 20% incoming damage reduction during a duration Core, or for 3s after successful instant Core/Monarch activation. Multiply with Defense/Gate. |
| Core Conduit | +10% positive Titan Core gains, once; exclude restores, transfers and spending. |
| Core Aftershock | One 400-unit Arc pulse on normal completion or successful instant activation: 500 Titan/50 other damage and 2s slow. Encore halves damage. Solid walls block it; slow refreshes. Firepower applies once; Overdrive/Extended Operation do not change its damage. |

### Four-Core milestone: extended charge storage

With **2/4 distinct active Core augments**, the equipped Titan can store up to **200%/400% core charge**. Core activation remains available from **100%**; the player does not have to wait for 400%. This is a coded category milestone, not a separately offered augment.

- **Duration cores:** activation spends all stored charge. Duration is the otherwise applicable duration multiplied by spent charge / 100%; 200% gives 2× duration and 400% gives 4x duration.
- **Instant cores and Monarch Upgrade Core:** each paid activation spends 100% and retains the remainder. Monarch advances once per successful paid use; free Encore grants no progression.
- Encore spends no charge and uses half normal duration/instant strength, before other modifiers; it cannot chain. Emergency Activation starts duration Cores at 50%; instant/Monarch require 100%. Charge stays with its Titan life/type; shared ownership does not transfer it. Titanless blocks Core earning/activation.


## Monarch scaling: installed behavior to replace

Coded in Local.FDRoguelike: normal starting health/shield; first three selected native upgrades; paid uses 4–10 add an unowned native core upgrade and +10% baseline reload, dash/movement, health and shield per step. Track all nine IDs, including native/Aegis upgrades. Exhaustion gives stats only. Paid steps 1–10 heal 8% maximum health; later paid uses only refill shields. Free Encore restores half maximum shields, capped at full, without health healing, upgrades or stat steps. Second Wind still independently refills shields on successful use. Real Titan death resets progression; artificial retry cleanup preserves it. The old progression report was removed in the 2026-10-18 cleanup; current checks are in [verification](../VERIFICATION.md).

The 2026-10-19 target removes all custom stat steps and the 8% health heal,
retains all nine native upgrades including Superior Chassis, and keeps normal
Core full-shield refills after the pool is exhausted. Preserve charge, actual-death
reset, retry restoration, Encore and independent Second Wind. Existing saves need
normalization so old scaling cannot return. Fresh-Pilot Resume still resets player
Titan life/Monarch life upgrades and charge. This target is not yet implemented.

## Implementation status (2026-10-12)

All 40 IDs are coded in free/paid offers and Tab. Schema 9 retains per-type Last
Stand use, stored Core charge and Encore readiness. Actual death rearms Last Stand
and clears charge/Encore; artificial cleanup preserves them.

### Current test timings and controls

- Titan powers: keys 1–9 in acquisition order, without gaps. Flight/Wall retain their existing
  6s active time and 18s-after-flight/10s-from-wall cooldowns.
- Heat/Vortex: hold up to 4s, 12s cooldown from activation; only one held shield.
  They use native shield viewmodels, charge sequences and world/first-person
  effects. Dedicated augment definitions let the native model supply the required
  attachment on other chassis. Fire Wall uses Scorch's native attack sequence.
  The exact active primary and displaced backup return after the cast; no native
  offhand is replaced. Visible animation and combat checks remain manual.
  Siphon, Laser Shot, Arc Wave and Cluster Missile also use their native attack
  models/controllers. Pulse Blade uses the native kunai toss event. Borrowed
  copies keep the original damage source IDs and cast once. Tether, Tripwire
  and Particle Wall keep native instant effects without a new arm gesture.
  Only one borrowed carrier can use a temporary inventory slot at a time. The
  exact displaced gun returns on release, expiry or disembark.
  Native shields cancel an added shield. Arc Wave/Fire Wall/Laser Shot: 10s;
  Siphon/Tether/Phase Dash/Cluster/Tripwire: 12s. Ability ranks reduce these
  Titan cooldown times by 8% per point, up to 40%, including Flight/Wall.
- Pilot 4/5: Stim 6s/25s cooldown; Grapple up to 8s/15s cooldown, release to end;
  Cloak 8s/25s; Phase Shift 2s/20s; Pulse Blade 25s; Holo Pilot 20s.
  Added Grapple tracks its real owned hook, works beside other native tacticals
  and restores the native grapple meter after ending. Its cooldown starts only
  after a hook launches. Phase Embark is
  the native fast-embark passive. Pilot cooldowns use the shared Pilot package rank; timers remain independent.
- Native one-shot attacks keep native targeting/projectiles. A full main inventory
  lends an inactive gun slot to the short-lived carrier; the exact gun returns
  after casting and before native weapon transfers. Normal offhands stay equipped.
- New ownership is capped at nine borrowed Titan powers; native abilities,
  passives, backup guns and Pilot powers do not count. Old over-cap ownership stays
  saved, with only its first nine acquired borrowed powers active.
- The compact ability list uses keys 1, 2, 3... in acquisition order without gaps, with native
  ability icons, short names and cooldown/active states; Tab scrolls its existing
  owned rows with Up/Down. Combat visuals, input, custom Titan compatibility,
  weapon restoration, real executions, deaths/retries and LAN still need playtests.

## Side Objectives: deferred

One random objective on waves 2/4/6/... at 30 seconds after the wave starts. Implement and expand later; no new pick merely because the wave retries.

| Selected entry | Direction |
| --- | --- |
| High Stakes | Extra cash for clearing without losing the player Titan. |
| Salvage Rights | Marked enemies drop extra cash. |
| Bounty Contract | Mark a dangerous enemy; bonus for killing it before the wave ends. |
| Supply Cache | Limited recovery supplies. |
| Repair Beacon | Temporary slow repair of nearby friendly Titans; one beacon at a time. |

Duration, payouts and whether Cache/Beacon are tasks, tools or rewards are deferred with implementation.

## Later content work

Tune borrowed abilities with individual compatibility checks and numerical playtests. Keep selected entries separate from brainstorm ideas. Installed shop ranks are separate from augments; the approved replacement is in the final plan. Detailed wave pacing and broader objectives wait for harder-difficulty playtests.
