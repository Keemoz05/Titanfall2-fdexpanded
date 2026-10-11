> Design record. The root README describes the current installed behavior; older entries below may describe superseded or paused work.

# Frontier Defense: selected categories and augments

Updated: 2026-10-11 (Asia/Kuala_Lumpur).

Local.FDRoguelike and Local.FDPowers **0.6.0** code **33 installed augments**.
The schema is 8; saving/loading and automatic resume remain paused. Same-session
retries, reconnect and Titan changes keep run ownership. New Starts are fresh.
Emergency Reserve and Long Stride are removed. Cash remains the fallback for
missing eligible cards. Coded effects still need player testing.

**Final plan confirmed, 2026-10-11:** one shared upgrade/augment collection per
player across all Titan types; chassis compatibility controls effects/counts.
Remove Core Reserve from the future reward/paid pool and its storage effect,
leaving 32 planned augments. The installed pool is still 33 and still uses
per-type builds. No gameplay code changed for planning. The Core Reserve row
below records installed behavior only. Exact shared shop/category/meter/UI rules
and checks are in the [final implementation plan](FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments).

## Approved rework rules (not installed)

- Focus categories: Defense, Mobility, Firepower and Core.
- Control is removed from the selected category list. Support is replaced here by the separate Side Objective feature.
- Each augment counts toward one primary category. Count distinct active augments; repeated ranks and currency-funded stat upgrades do not add category counts.
- Category milestones are at **2 and 4 usable augments only**. Use the confirmed values in the final plan; the old testing table below describes installed code. Four replaces two. No six-augment milestone.
- Natural combinations between effects are welcome; favor native functionality and simple triggers. No special cross-category set bonuses. Mixed builds receive their categories' independent bonuses.
- Luck, including bad luck, is part of the intended fun. Do not guarantee ideal offers or completed sets. The user is the main playtester and judges success.
- Show category labels in the category selection interface. Always use existing functionality when available; new visual designs need the user's approval of their looks.
- Three cards and the previously proposed three-section shop layout are approved; reuse existing interface components. See [FD-UI-Proposals.md](FD-UI-Proposals.md).
- Free rewards are selected before each new wave; no extra reward on retry. Paid random augments/rerolls are separate. Each free card gets one reroll per selection UI opening, including reopening, with no shared Titan quota. Ownership and economy rules are in the [current plan](FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments).
- Store one shared Titan augment/upgrade collection per player/run, used across all nine types. Apply/count only compatible owned augments for the equipped chassis; Pilot Firepower uses the selected type's compatible tier. Incompatible ownership remains available on other types. New runs clear custom ranks/ownership and retain native kit/Aegis upgrades. Northstar's current two-only Mobility limit is accepted; adding more is separate future work.
- Borrowed Titan abilities belong to their logical category, as listed below. They are **add-ons only**, activated through **1–9, then Shift+1–9**. Assign the next free key on acquisition and keep its shared assignment/cooldown across type changes, replacement and retry. Keep native abilities/inputs; no ability replacements or pages.
- Native Titan ability duplicates are allowed, with the added copy retaining an independent cooldown and the native copy/input. Northstar remains explicitly excluded from Borrowed Flight. Backup guns still exclude weapons already carried.
- Added abilities use **independent cooldowns**, rather than adding another chassis's native resource meter. Held shields have limited active time and proper activation/release handling; test timings are listed below. Flight, an added shield and attacks may coexist where supported, retaining native attack restrictions. Only one held defensive shield may be active at a time.
- View owned augments through the **Tab overlay: owned augments on the left, scoreboard on the right**, over live gameplay. No fullscreen inspection menu; layout details are in [FD-UI-Proposals.md](FD-UI-Proposals.md).
- Additional Titan powers have no designed ownership cap. Pilot augments with added active skills have a separate **one-combo limit**, with fixed keys 4/5, as defined below. Show cooldown icons where possible, text otherwise. The user selected Shift+1–9 for overflow. Both Shift keys work; release targets the key assigned at press time.

## Simple category bonuses for testing

**2026-10-11 planning update:** the user selected replacement tiers: Defense
15%/30% damage reduction, Firepower +15%/+30% outgoing damage, Mobility 25%/50%
shorter dash recharge and Core 200%/400% storage. These are **not installed**.
Firepower includes Titan/Pilot guns, melee, abilities, all Cores, Electric Smoke,
traps and damage over time. Pilot damage uses the selected Titan's compatible
tier from the shared collection; apply once per hit. Spawned attacks need owner
attribution. Defense stacking and whole-number rounding are confirmed in the
[final implementation plan](FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments).
The old testing values below describe the current code. Borrowed Flight/Wall
currently have fixed cooldowns; most other borrowed powers use ability ranks.
Added Pilot combo cooldowns currently ignore tactical ranks. The rework will
cover native and added timed abilities; this confirmed scope is not installed.

Installed test bonuses: at 2 distinct active augments, +5% baseline stat/rate; at 4, +10% total. Recalculate from baseline and remove inactive bonuses. Titanless overrides all Titan bonuses. These category test bonuses are separate from the removed starter rewards. The four-Core storage rule below is coded.

| Category | Simple testing stat |
| --- | --- |
| Defense | Player Titan maximum shield |
| Mobility | Player Titan dash recharge rate |
| Firepower | Player Titan weapon reload rate |
| Core | Player Titan core charge gain rate; Titanless 0Ã— restriction takes priority |

## Defense

| Augment | Selected effect | Current status |
| --- | --- | --- |
| Field Repair | Deploying owned Particle Wall restores **50% maximum Titan shield**, capped at full. | Coded in Local.FDPowers 0.5.1. Requires Borrowed Particle Wall; separate ownership is retained. Buff needs player testing. |
| Last Stand | Entering doomed state refills shields once per Titan lifetime, giving time to escape or eject. | Coded: native doomed event, one full shield refill per actual Titan life. No health rescue or resurrection; player lifecycle checks pending. |
| Shield Gate | Shield break gives **80% damage reduction for 3 seconds**. Full recharge rearms it. | Coded with a separate three-second native FD shield HUD animation on activation. Native break-hit/subsequent-hit/expiry checks passed; visible animation and player gameplay pending. |
| Execution Cover | Completing an execution leaves native Electric Smoke at the execution spot. | Coded: successful execution leaves native Electric Smoke; damage/placement pending player checks. |
| Borrowed Energy Siphon | Add Monarch's Energy Siphon while retaining the native kit. | Coded: native attack, 12s independent cooldown. Shield recovery/compatibility pending player checks. |
| Borrowed Heat Shield | Add Scorch's Heat Shield while retaining the native kit. | Coded: hold up to 4s, 12s cooldown from activation, release/cancel handling and primary-fire restriction. Gameplay pending. |
| Borrowed Vortex Shield | Add Ion's Vortex Shield while retaining the native kit. | Coded: hold up to 4s, 12s cooldown, native catch/refire on release. Gameplay pending. |
| Borrowed Particle Wall | Add Tone's Particle Wall while retaining the native kit, including Legion's Gun Shield. | Coded: next-free saved key, 6-second wall and independent 10-second cooldown from deployment. Native creation/defensive-slot retention passed for all nine Titan identities. Tone is eligible too: the added copy has its own cooldown and retains the native Wall. Player combos pending. |
| Borrowed Tether Trap | Add Northstar's Tether Trap while retaining the native kit. | Coded: native placement, 12s independent cooldown. Placement/ownership pending player checks. |


### Near-death lifeline: Last Stand

Emergency Reserve is removed because of player-reported bugs. Its damage interception and health rescue are no longer active. Long Stride is also removed from the selected catalog.

Approved replacement, now coded:

- Use the native **entered doomed state** event. Refill shields to 100% once per actual Titan lifetime; keep doomed health/state unchanged. Do not rewrite incoming damage, prevent doom or resurrect a destroyed Titan.
- Apply only to the owner's equipped Titan build, including its Auto-Titan; no friendly NPC or Harvester effect. Bind consumption to the Titan soul so embark/disembark cannot retrigger it.
- Actual Titan death/new lifetime rearms it. Waves, switching away/back, reconnect and artificial retry cleanup must not refresh a consumed use.
- Executions, forced destruction and doomed health loss remain native. Guard repeated callbacks. Shield Gate and Emergency Thrusters must retain their own triggers.
- Native fixtures check shield refill, repeated callbacks and shield damage after doom. Actual player Titans, custom chassis and retry/death timing remain manual checks.


## Mobility

| Augment | Selected effect | Current status |
| --- | --- | --- |
| Borrowed Flight / Northstar VTOL Hover | Add Northstar-style VTOL Hover/flight to **any Titan except Northstar**, retaining the native kit. | Coded for native/custom identities: next-free saved key, six-second flight and 18-second cooldown after ending. One Flight/Hover ID. Movement, community controls and airborne combat remain manual. |
| Afterburner | Keep native dash bursts during owned Borrowed Flight on **any Titan except Northstar**. | Wider eligibility coded. Requires Borrowed Flight and spends normal dash charges. Gameplay pending. |
| Borrowed Phase Dash | Add Ronin's Phase Dash while retaining the native kit. | Coded: 1s native phase dash, 12s independent cooldown. Movement/collision pending player checks. |
| Emergency Thrusters | Gain a short burst of movement speed **when entering doomed state**. | Coded: confirmed +50% movement speed for 3 seconds, once per doomed transition. Native doom applies the boost; actual movement timing remains manual. |


## Firepower

| Augment or reward group | Selected effect | Current status |
| --- | --- | --- |
| Backup Gun: Monarch XO-16 | Gain Monarch's native XO-16 as an alternate primary. Retain the original weapon and switch using normal weapon controls. | Coded: native alternate primary, normal ammo/reload/switching; Monarch excluded. Both backups can coexist. Animations/player switching pending. |
| Backup Gun: Ronin Leadwall | Gain Ronin's native Leadwall shotgun as an alternate primary. Retain the original weapon and switch using normal weapon controls. | Coded: native alternate primary, normal ammo/reload/switching; Ronin excluded. Both backups can coexist. Animations/player switching pending. |
| Borrowed Arc Wave | Add Ronin's Arc Wave while retaining the native kit. | Coded: native attack, 10s independent cooldown. Combat pending. |
| Borrowed Fire Wall | Add Scorch's Fire Wall while retaining the native kit. | Coded: native attack, 10s independent cooldown. Combat pending. |
| Borrowed Laser Shot | Add Ion's Laser Shot while retaining the native kit. | Coded: native attack, 10s independent cooldown. Combat pending. |
| Borrowed Cluster Missile | Add Northstar's Cluster Missile while retaining the native kit. | Coded: native attack, 12s independent cooldown. Combat pending. |
| Borrowed Tripwire | Add Ion's Tripwire while retaining the native kit. | Coded: native placement, 12s independent cooldown. Combat pending. |
| Salvage Drones | Titan destruction releases temporary friendly combat drones during recovery. | Coded: two friendly rocket drones for 30s after actual Titan death. No retry/round-end spawn; combat/navigation pending. |
| Battery Thief | Completing an execution applies the native battery benefit **directly to the executing Titan**. | Coded: one native battery benefit directly after a successful execution, deduplicated against native Monarch benefit. No collectible drop; actual executions pending. |
| Titanless pilot | No Titan; 2Ã— pilot health/tactical recharge, native Amped Weapons and +50% reload rate. Hard+ gives unlimited reserves with normal reloads. | Coded pilot exception: eject/self-destruct, block calls/earning and Titan purchases/offers. Global run state survives retry/resume; stored Titan builds stay inactive. Gameplay pending. |

Each borrowed ability is a distinct reward in its listed logical category. Reuse native functionality and check chassis compatibility before offering it. The earlier Monarch borrowed-core idea remains deferred; it must preserve the native core and follow the add-on rule if pursued.


## Passive pilot augments

| Augment | Effect | Current status |
| --- | --- | --- |
| Battery Raider | Steal enemy Titan batteries at 2Ã— animation speed, carry 2 extra batteries and deal +100% battery-removal/rodeo-grenade damage. | Installed in Local.FDRoguelike 0.5.6, schema 6. Current FD capacity: 3. Passive run ownership, separate from Titan type and tactical-combo limit; eligible for Titanless. Cards/shop and Tab include it. Player animation, carrying and damage checks remain manual. |

Pilot passives do not contribute to Titan milestones. Same-session death, type changes and retry retain ownership; new sessions clear it while checkpoints are paused. Native battery use/death drops stay normal.

## Pilot

Each row is **one augment containing two added tactical abilities**. Keep the pilot's normal tactical and its native input: **three active ability slots total**, with the two additions fixed to **keys 4 and 5**. A matching normal tactical is allowed; its added copy has an independent cooldown and does not share the normal tactical's recharge.

The category/display label is **Pilot**, replacing **Pilot combo**. Individual augment names and the one-combo limit remain unchanged. Battery Raider also uses Pilot, but is passive and does not consume that limit.

| Augment | Key 4 | Key 5 | Automatic perk | Status |
| --- | --- | --- | --- | --- |
| Movement Demon | Stim | Grapple | None | Coded: native actions, independent cooldowns and one-combo limit. Movement/visual/input checks pending. |
| Cloak + Phase Shift | Cloak | Phase Shift | None | Coded: native actions, independent cooldowns and one-combo limit. Movement/visual/input checks pending. |
| Pulse Blade + Holo Pilot + Phase Embark | Pulse Blade | Holo Pilot | Native Phase Embark when embarking | Coded: native actions, independent cooldowns and one-combo limit. Movement/visual/input checks pending. |

- Choose **only one pilot active-skill combo per player per run**. Store it separately from per-Titan builds; retain it through pilot death, Titan switching, replacement, retry and unfinished-run resume. A new run clears it. This active-skill limit does not turn passive Titanless into another active slot.
- Once a combo is owned, **hide every active Pilot option** from free offers, paid offers and rerolls. Validate the same limit on the server so stale offers cannot grant a second combo. Native tactical duplicates do not hide a combo.
- Use independent cooldowns for both added abilities. Reuse native activation/cancellation behavior; current test values are listed below. Prevent overlapping duplicate copies from leaving broken effects while keeping their cooldowns independent.
- Keys 4/5 control the combo only while the player is a pilot; while embarked, the Titan's own key assignments apply. Pilot powers and their HUD states deactivate while embarked and return on disembark/ejection. Do not replace the normal pilot tactical or native weapon controls.
- Show both added abilities on the **gameplay HUD**, using the current text fallback, key labels **4/5** and ready/active/cooldown state; native icon polish remains. Also list the owned combo and its automatic perk in the Tab overlay.
- Pilot ownership does not add IDs to the equipped Titan's category milestones. Keep active Pilot augments eligible in the pilot/Titanless reward path; Titanless still blocks Titan rewards, not this pilot group. Phase Embark has no effect when Titanless prevents embarking.

## Core

| Augment | Selected effect | Current status |
| --- | --- | --- |
| Core Reserve (planned removal) | Installed effect: earning charge beyond a full meter stores a small amount for the next core. | Still coded: 125% cap before four Core augments; no extra capacity beyond 500%. User requested removal in the pending rework. |
| Second Wind | Actual core activation refills Titan shields to **100% maximum** once per activation. | Coded in Local.FDRoguelike 0.5.10. Duplicate callback guard retained; does not heal health. Buff needs player testing. |
| Overdrive | A stronger core with a shorter duration. | Coded: +50% core damage, -25% duration. Damage/combat pending. |
| Extended Operation | A longer core with reduced damage. | Coded: +50% core duration, -25% damage. Damage/combat pending. |
| Emergency Activation | Allow core activation below full charge, with strength or duration proportional to the charge spent. | Coded: duration cores start at 50% with proportional duration; instant/Monarch require 100%. Native input/HUD pending. |
| Encore | After your core ends, gain one shorter second activation. It cannot generate another Encore. | Coded: one free second core, half duration or half instant damage; no charge consumed and no Encore chain. Monarch advances one normal step per successful activation. Gameplay pending. |

### Four-Core milestone: extended charge storage

With **4 distinct active Core augments**, the equipped Titan can store up to **500% core charge**. Core activation remains available from **100%**; the player does not have to wait for 500%. This is a coded category milestone, not a separately offered augment.

- **Duration cores:** activation spends all stored charge. Duration is the otherwise applicable duration multiplied by spent charge / 100%; 200% gives 2Ã— duration and 500% gives 5Ã— duration.
- **Instant cores and Monarch Upgrade Core:** each activation spends 100% and retains the remainder. Monarch advances normally once per successful use, never several steps from one activation.
- Accepted test interactions: Core Reserve adds up to 25% overflow before this milestone, nothing above its 500% cap. Emergency Activation starts at 50% for proportional duration cores; instant/Monarch cores still require 100%. Keep storage run-owned and per Titan type; Titanless still blocks core earning/activation.


## Monarch scaling

Coded in Local.FDRoguelike 0.3.0: normal starting health/shield; first three selected native upgrades; uses 4â€“10 add an unowned native core upgrade and +10% baseline reload, dash/movement, health and shield per step. Track all nine IDs, including native/Aegis upgrades. Exhaustion gives stats only. Steps 1â€“10 heal 8% maximum health; later uses only refill shields. Real Titan death resets core progression; artificial retry/load cleanup preserves it. Model/native fixtures and manual limits are in the [report](../history/reports/fd-monarch-augments-2026-10-08/README.md).

## Implementation status (2026-10-11)

All 33 catalog augments are coded and included in offers/shop/Tab. Schema 8 retains
per-type Last Stand consumption, real stored core charge and Encore readiness.
Actual Titan death rearms Last Stand and clears charge/Encore; artificial cleanup
preserves them. Pilot effects are separate and only one active combo is allowed.
Saving/resume remain paused. Emergency Reserve and Long Stride are absent.

### Current test timings and controls

- Titan powers: next free 1–9, then Shift+1–9. Flight/Wall retain their existing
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
  Titan cooldowns by 5% per rank, up to 50%.
- Pilot 4/5: Stim 6s/25s cooldown; Grapple up to 8s/15s cooldown, release to end;
  Cloak 8s/25s; Phase Shift 2s/20s; Pulse Blade 25s; Holo Pilot 20s.
  Added Grapple restores the native grapple meter after ending. Phase Embark is
  the native fast-embark passive. Pilot cooldowns remain separate from Titan ranks.
- Native one-shot attacks keep native targeting/projectiles. A full main inventory
  lends an inactive gun slot to the short-lived carrier; the exact gun returns
  after casting and before native weapon transfers. Normal offhands stay equipped.
- Text HUD shows keys/cooldowns and held/active effects; Tab scrolls its existing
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

Tune borrowed abilities with individual compatibility checks and numerical playtests. Keep selected entries separate from brainstorm ideas. Shop stat ranks are not augments: 10-point cap, +20% per point, 400 coins final / 1 testing. Detailed wave pacing and broader objectives wait for harder-difficulty playtests.
