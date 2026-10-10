> Design record. The root README describes the current installed behavior; older entries below may describe superseded or paused work.

# Frontier Defense: selected categories and augments

Updated: 2026-10-09 (Asia/Kuala_Lumpur).

Testing update: Local.FDRoguelike 0.5.1 disables local run checkpoint saving/loading. Ownership and key assignments remain live through same-session retries/type switching; restart starts fresh. Resume wording below describes the paused future save design. The requested horizontal equipped-augment Tab strip is proposed in FD-UI-Proposals.md.

This is the user's selected focus list. The first revision batch is installed in Local.FDRoguelike / Local.FDPowers **0.5.0**, with nine implemented catalog IDs and no starter placeholders. Cash remains the fallback for missing eligible cards. Remaining entries stay planned until their implementation/compatibility checks. See the [plan](../history/design/FD-Roguelike-Plan.md), [remaining work](../history/design/FD-Roguelike-TODO.md) and [batch test guide](../history/reports/fd-augments-2026-10-09/manual-test.md). Gameplay remains pending.

## Category rules

- Focus categories: Defense, Mobility, Firepower and Core.
- Control is removed from the selected category list. Support is replaced here by the separate Side Objective feature.
- Each augment counts toward one primary category. Count distinct active augments; repeated ranks and currency-funded stat upgrades do not add category counts.
- Category milestones are at **2 and 4 augments only**. Use simple testing bonuses first; see the table below. No six-augment milestone.
- Natural combinations between effects are welcome; favor native functionality and simple triggers. No special cross-category set bonuses. Mixed builds receive their categories' independent bonuses.
- Luck, including bad luck, is part of the intended fun. Do not guarantee ideal offers or completed sets. The user is the main playtester and judges success.
- Show category labels in the category selection interface. Always use existing functionality when available; new visual designs need the user's approval of their looks.
- Three cards and the previously proposed three-section shop layout are approved; reuse existing interface components. See [FD-UI-Proposals.md](FD-UI-Proposals.md).
- Free rewards are selected before each new wave; no extra reward on retry. Paid random augments/rerolls are separate. Ownership and economy rules are in the [plan](../history/design/FD-Roguelike-Plan.md).
- Store Titan augment builds per player Titan type within the run; apply only the equipped type's build. A fresh type starts empty and switching back restores its old build/category counts. Titanless and the pilot tactical combos below are explicit pilot exceptions; no NPC/Harvester effects. New runs clear custom builds/ranks and retain only base-game upgrades such as Aegis.
- Borrowed Titan abilities belong to their logical category, as listed below. They are **add-ons only**, activated through direct keys **1–9**. Assign the next free key when an active ability is acquired; retain assignments per type through replacement/retry/resume. Keep the Titan's native abilities and native inputs; no ability replacements and no ability pages.
- Native Titan ability duplicates are allowed, with the added copy retaining an independent cooldown and the native copy/input. Northstar remains explicitly excluded from Borrowed Flight. Backup guns still exclude weapons already carried.
- Added abilities use **independent cooldowns**, rather than adding another chassis's native resource meter. Held shields have limited active time and proper activation/release handling; exact test timings remain to be set. Flight, an added shield and attacks may coexist where supported, retaining native attack restrictions. Only one held defensive shield may be active at a time.
- View owned augments through the **Tab overlay: owned augments on the left, scoreboard on the right**, over live gameplay. No fullscreen inspection menu; layout details are in [FD-UI-Proposals.md](FD-UI-Proposals.md).
- Additional Titan powers have no designed ownership cap. Pilot active-skill combos have a separate **one-combo limit**, with fixed keys 4/5, as defined below. Show cooldown icons where possible, text otherwise. Mapping more than nine added Titan active powers remains a future decision; do not invent an overflow scheme here.

## Simple category bonuses for testing

Installed test bonuses: at 2 distinct active augments, +5% baseline stat/rate; at 4, +10% total. Recalculate from baseline and remove inactive bonuses. Titanless overrides all Titan bonuses. These category test bonuses are separate from the removed starter rewards. The new four-Core storage rule below is planned, not installed.

| Category | Simple testing stat |
| --- | --- |
| Defense | Player Titan maximum shield |
| Mobility | Player Titan dash recharge rate |
| Firepower | Player Titan weapon reload rate |
| Core | Player Titan core charge gain rate; Titanless 0× restriction takes priority |

## Defense

| Augment | Selected effect | Current status |
| --- | --- | --- |
| Field Repair | Deploying owned Particle Wall restores some Titan shield. | Coded: 10% maximum shield per new added wall, capped. Requires Particle Wall. Native shield checks passed; player gameplay pending. |
| Emergency Reserve | Once per Titan lifetime, intercept damage **before entering doomed state** and leave 10% maximum health. | Coded: real death/new lifetime rearms; wave changes, retry/load cleanup and type switching retain consumed state. Schema 5 conservatively retains consumed legacy markers. Executions/forced destruction bypass it. Native damage/model checks passed; player lifecycle pending. |
| Shield Gate | Shield break gives **80% damage reduction for 3 seconds**. Full recharge rearms it. | Coded with a separate three-second native FD shield HUD animation on activation. Native break-hit/subsequent-hit/expiry checks passed; visible animation and player gameplay pending. |
| Execution Cover | Completing an execution leaves native Electric Smoke at the execution spot. | Planned; use the successful execution event and native smoke. |
| Borrowed Energy Siphon | Add Monarch's Energy Siphon while retaining the native kit. | Planned add-on; key 1–9, compatibility/native shield recovery checks required. |
| Borrowed Heat Shield | Add Scorch's Heat Shield while retaining the native kit. | Planned add-on; next free key 1–9, independent cooldown and limited held active time. |
| Borrowed Vortex Shield | Add Ion's Vortex Shield while retaining the native kit. | Planned add-on; next free key 1–9, independent cooldown/limited held active time and native catch/release checks. |
| Borrowed Particle Wall | Add Tone's Particle Wall while retaining the native kit, including Legion's Gun Shield. | Coded: next-free saved key, 6-second wall and independent 10-second cooldown from deployment. Native creation/defensive-slot retention passed for all nine Titan identities. Tone is eligible too: the added copy has its own cooldown and retains the native Wall. Player combos pending. |
| Borrowed Tether Trap | Add Northstar's Tether Trap while retaining the native kit. | Planned add-on; key 1–9, native placement/ownership checks required. |


## Mobility

| Augment | Selected effect | Current status |
| --- | --- | --- |
| Borrowed Flight / Northstar VTOL Hover | Add Northstar-style VTOL Hover/flight to **any Titan except Northstar**, retaining the native kit. | Coded for native/custom identities: next-free saved key, six-second flight and 18-second cooldown after ending. One Flight/Hover ID. Movement, community controls and airborne combat remain manual. |
| Afterburner | Keep native dash bursts during owned Borrowed Flight on **any Titan except Northstar**. | Wider eligibility coded. Requires Borrowed Flight and spends normal dash charges. Gameplay pending. |
| Borrowed Phase Dash | Add Ronin's Phase Dash while retaining the native kit. | Planned add-on; key 1–9, native phase/collision/exit checks required. |
| Emergency Thrusters | Gain a short burst of movement speed **when entering doomed state**. | Coded: confirmed +50% movement speed for 3 seconds, once per doomed transition. Native doom applies the boost; Reserve preventing doom does not trigger it. Actual movement timing remains manual. |
| Long Stride | Sprinting without interruption gradually increases speed; firing or taking damage resets it. | Planned. |


## Firepower

| Augment or reward group | Selected effect | Current status |
| --- | --- | --- |
| Backup Gun: Monarch XO-16 | Gain Monarch's native XO-16 as an alternate primary. Retain the original weapon and switch using normal weapon controls. | Separate planned augment; only offer to compatible Titans that do not already carry this weapon. Keep its normal ammo/reload behavior; check native animations and coexistence with the other backup gun. |
| Backup Gun: Ronin Leadwall | Gain Ronin's native Leadwall shotgun as an alternate primary. Retain the original weapon and switch using normal weapon controls. | Separate planned augment; only offer to compatible Titans that do not already carry this weapon. Keep its normal ammo/reload behavior; check native animations and coexistence with the other backup gun. |
| Borrowed Arc Wave | Add Ronin's Arc Wave while retaining the native kit. | Planned add-on; key 1–9. |
| Borrowed Fire Wall | Add Scorch's Fire Wall while retaining the native kit. | Planned add-on; key 1–9. |
| Borrowed Laser Shot | Add Ion's Laser Shot while retaining the native kit. | Planned add-on; key 1–9. |
| Borrowed Cluster Missile | Add Northstar's Cluster Missile while retaining the native kit. | Planned add-on; key 1–9. |
| Borrowed Tripwire | Add Ion's Tripwire while retaining the native kit. | Planned add-on; key 1–9. |
| Salvage Drones | Titan destruction releases temporary friendly combat drones during recovery. | Planned; exclude cloak drones. |
| Battery Thief | Completing an execution applies the native battery benefit **directly to the executing Titan**. | Planned; the **battery function is required, matching Monarch's execution animation is optional**. If that animation is incompatible, keep the chassis's normal execution. No collectible battery drop; verify one application per successful execution and native battery handling. |
| Titanless pilot | No Titan; 2× pilot health/tactical recharge, native Amped Weapons and +50% reload rate. Hard+ gives unlimited reserves with normal reloads. | Coded pilot exception: eject/self-destruct, block calls/earning and Titan purchases/offers. Global run state survives retry/resume; stored Titan builds stay inactive. Gameplay pending. |

Each borrowed ability is a distinct reward in its listed logical category. Reuse native functionality and check chassis compatibility before offering it. The earlier Monarch borrowed-core idea remains deferred; it must preserve the native core and follow the add-on rule if pursued.


## Passive pilot augments

| Augment | Effect | Current status |
| --- | --- | --- |
| Battery Raider | Steal enemy Titan batteries at 2× animation speed, carry 2 extra batteries and deal +100% battery-removal/rodeo-grenade damage. | Installed in Local.FDRoguelike 0.5.6, schema 6. Current FD capacity: 3. Passive run ownership, separate from Titan type and tactical-combo limit; eligible for Titanless. Cards/shop and Tab include it. Player animation, carrying and damage checks remain manual. |

Pilot passives do not contribute to Titan milestones. Same-session death, type changes and retry retain ownership; new sessions clear it while checkpoints are paused. Native battery use/death drops stay normal.

## Pilot tactical combos

Each row is **one augment containing two added tactical abilities**. Keep the pilot's normal tactical and its native input: **three active ability slots total**, with the two additions fixed to **keys 4 and 5**. A matching normal tactical is allowed; its added copy has an independent cooldown and does not share the normal tactical's recharge.

| Pilot augment | Key 4 | Key 5 | Automatic perk | Status |
| --- | --- | --- | --- | --- |
| Movement Demon | Stim | Grapple | None | Planned; reuse native tacticals. |
| Cloak + Phase Shift | Cloak | Phase Shift | None | Planned; reuse native tacticals. |
| Pulse Blade + Holo Pilot + Phase Embark | Pulse Blade | Holo Pilot | Native Phase Embark when embarking | Planned; Phase Embark is automatic, not a fourth active ability or another key binding. |

- Choose **only one pilot active-skill combo per player per run**. Store it separately from per-Titan builds; retain it through pilot death, Titan switching, replacement, retry and unfinished-run resume. A new run clears it. This active-skill limit does not turn passive Titanless into another active slot.
- Once a combo is owned, **hide every pilot combo option** from free offers, paid offers and rerolls. Validate the same limit on the server so stale offers cannot grant a second combo. Native tactical duplicates do not hide a combo.
- Use independent cooldowns for both added abilities. Reuse native activation/cancellation behavior; exact cooldown values remain to be set. Prevent overlapping duplicate copies from leaving broken effects while keeping their cooldowns independent.
- Keys 4/5 control the combo only while the player is a pilot; while embarked, the Titan's own key assignments apply. Pilot powers and their HUD states deactivate while embarked and return on disembark/ejection. Do not replace the normal pilot tactical or native weapon controls.
- Show both added abilities on the **gameplay HUD**, with native icons, key labels **4/5** and ready/active/cooldown state. Also list the owned combo and its automatic perk in the Tab overlay.
- Pilot ownership does not add IDs to the equipped Titan's category milestones. Keep pilot combos eligible in the pilot/Titanless reward path; Titanless still blocks Titan rewards, not this pilot group. Phase Embark has no effect when Titanless prevents embarking.

## Core

| Augment | Selected effect | Current status |
| --- | --- | --- |
| Core Reserve | Earning charge beyond a full meter stores a small amount for the next core. | Planned; accepted test rule stores up to 25% overflow before the four-Core milestone and adds no capacity above 500%. |
| Second Wind | Activating a core restores some missing shield once per activation. | Coded test: 10% maximum shield on actual core use, capped; user check pending. |
| Overdrive | A stronger core with a shorter duration. | Planned. |
| Extended Operation | A longer core with reduced damage. | Planned. |
| Emergency Activation | Allow core activation below full charge, with strength or duration proportional to the charge spent. | Planned; accepted test starts at 50% for proportional duration cores. Instant/Monarch cores still require 100%. |
| Encore | After your core ends, gain one shorter second activation. It cannot generate another Encore. | Planned. |

### Four-Core milestone: extended charge storage

With **4 distinct active Core augments**, the equipped Titan can store up to **500% core charge**. Core activation remains available from **100%**; the player does not have to wait for 500%. This is a category milestone, not a separately offered augment, and is not installed yet.

- **Duration cores:** activation spends all stored charge. Duration is the otherwise applicable duration multiplied by spent charge / 100%; 200% gives 2× duration and 500% gives 5× duration.
- **Instant cores and Monarch Upgrade Core:** each activation spends 100% and retains the remainder. Monarch advances normally once per successful use, never several steps from one activation.
- Accepted test interactions: Core Reserve adds up to 25% overflow before this milestone, nothing above its 500% cap. Emergency Activation starts at 50% for proportional duration cores; instant/Monarch cores still require 100%. Keep storage run-owned and per Titan type; Titanless still blocks core earning/activation.


## Monarch scaling

Coded in Local.FDRoguelike 0.3.0: normal starting health/shield; first three selected native upgrades; uses 4–10 add an unowned native core upgrade and +10% baseline reload, dash/movement, health and shield per step. Track all nine IDs, including native/Aegis upgrades. Exhaustion gives stats only. Steps 1–10 heal 8% maximum health; later uses only refill shields. Real Titan death resets core progression; artificial retry/load cleanup preserves it. Model/native fixtures and manual limits are in the [report](../history/reports/fd-monarch-augments-2026-10-08/README.md).

## Implementation status (2026-10-09)

**Installed behavior, gameplay checks pending:** wider Borrowed Flight/Afterburner, added Particle Wall/Field Repair, Second Wind, lifetime Emergency Reserve, 80%/3s Shield Gate with active HUD animation, +50%/3s Emergency Thrusters and Titanless. Direct keys 1–9 are registered; Flight/Wall receive saved next-free assignments and cooldown text. Schema 5 removes retired starters and preserves valid state.

**Pending:** Execution Cover, both Backup Gun augments, the remaining borrowed add-ons, Long Stride, Salvage Drones, Battery Thief, pilot tactical combos/HUD, remaining Core effects, the four-Core 500% storage milestone and Tab overlay. Battery Thief needs functional execution/battery checks; animation matching is not a blocker. Wider compatibility/visual/lifecycle gameplay checks remain manual.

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

Expand borrowed abilities with individual compatibility checks and tune numerical values. Keep selected entries separate from brainstorm ideas. Shop stat ranks are not augments: 10-point cap, +20% per point, 400 coins final / 1 testing. Detailed wave pacing and broader objectives wait for harder-difficulty playtests.
