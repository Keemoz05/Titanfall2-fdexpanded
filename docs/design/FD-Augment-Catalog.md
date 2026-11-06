# Frontier Defense augments

Current status: the owner reports successful player testing on 2026-10-27.
See [verification](../VERIFICATION.md); dated review notes below are reference.

**Revision installed, 2026-11-05; focused native checks are recorded separately.** There are **46
available normal augments**: Defense 10, Mobility 7, Firepower 11, Core 7 and
Pilot 11. Each costs 500 run coins; upgrade points cost 200. Categories have a
maximum of 12 entries, not a player ownership limit or a target to fill.
Gold Titan bundles stay separate. Only selected additions were implemented.

Borrowed Tripwire and borrowed Vortex Shield join the retired
augments below. Existing ownership remains readable but inactive, and old paid
records retain their actual refund values. Native Ion abilities and gold bundles
stay. Execution Cover moves to Firepower and triggers smoke on enemy Titan kills.
New Starts clear run ownership. Saving and manual Resume stay enabled.
See the [Afterburner follow-up](FD-Roguelike-Plan.md#afterburner-restored-2026-10-26)
and [implementation values](FD-Roguelike-Plan.md#approved-augment-implementation-2026-10-26)
and [verification](../VERIFICATION.md). Natural combat, balance, controls,
retry/Resume, full matches and LAN still need player testing.

The shared collection, ranks and cooldowns apply across all nine Titan types;
compatibility controls active effects and each chassis's numbered list.

| Category | Available augments |
| --- | ---: |
| Defense | 10 |
| Mobility | 7 |
| Firepower | 11 |
| Core | 7 |
| Pilot | 11: eight outside the combo limit and three combos |
| **Total** | **46** |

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
  exclude native duplicates. Afterburner allows flight dashes and doubles steering
  acceleration with native VTOL or Borrowed Flight. Ion's existing Laser Core
  flight/dash exception remains.
- Cap new ownership at nine borrowed Titan powers; passives, backup guns and Pilot
  powers do not count. Preserve older over-cap ownership, activating only its first
  nine acquired active borrowed powers. One active Pilot combo, separate from
  Titan Wingman and the seven other Pilot augments. One held shield; retain native attack
  restrictions and release handling.
- The paid shop lists all 46 augments, with no duplicate purchases. Augments cost
  500 coins, including testing mode. Free rewards keep three random
  unowned cards, with one free reroll per card per UI opening. The native Tab
  layout remains. See [UI rules](FD-UI-Proposals.md).
- Control is removed; Support becomes separate Side Objectives. Favor native effects;
  new visual layouts require approval.

## Category bonuses

Only distinct, compatible Titan augments count. The four-augment bonus replaces
the two-augment bonus. Mixed categories work independently.

| Category | Two compatible augments | Four compatible augments |
| --- | --- | --- |
| Defense | Take 15% less ordinary damage. | Take 30% less ordinary damage. |
| Mobility | Dash recharge time is 25% shorter. | Dash recharge time is 50% shorter. |
| Firepower | Deal 15% more owned Titan/Pilot damage. | Deal 30% more owned Titan/Pilot damage. |
| Core | Store up to 200% Core charge. | Store up to 400% Core charge. |
| Pilot | No category milestone. | No category milestone. |

Exact stacking, compatibility and gain rules are in the [current plan](FD-Roguelike-Plan.md).

All listed timings are before shop points. Five Titan ability points reduce native
and added timed cooldowns by 40%, including Flight/Wall. Five Pilot points reduce
native/added tactical cooldowns and reload time by 40%, and raise ordnance to three
usable throws. Each point costs 200 coins, including testing mode.

## Defense

| Augment | Effect | Cooldown, trigger and limits |
| --- | --- | --- |
| Melee Repair | Each successful Titan melee hit heals 5% of the attacking body's maximum health, capped at full. | Includes punches, swords, Sword Core and Auto-Titans. Works in the doomed health pool and keeps doom active. |
| Last Stand | Fully refill shields when first doomed; take 30% less ordinary damage while doomed. | One shield refill per actual Titan life. Native doom drain, executions and destruction remain. |
| Shield Gate | Shield break grants 80% damage reduction for 3 seconds. | Full shields rearm the trigger. Native shield-break HUD rendering still needs player checks. |
| Blast Plating | Take 30% less explosion damage. | Multiplies with other reductions; ordinary non-explosive damage stays. |
| Reaper Salvage | Killing an enemy Reaper restores 25% maximum Titan shields. | Applies to the player's living Titan/Auto-Titan, capped at full; one reward per kill. |
| Shield Recovery | After five seconds without damage, recover 10% maximum shields per second. | Incoming ordinary damage restarts the delay. No health healing; works for the player's Titan/Auto-Titan. |
| Monarch's Energy Siphon | Adds Monarch's native Energy Siphon attack and shield recovery. | Independent 12-second cooldown. |
| Scorch's Heat Shield | Adds Scorch's shield and close-range burn effect. | Hold for up to 4 seconds; 12-second cooldown from activation. Blocks primary fire while held. |
| Tone's Particle Wall | Deploys Tone's protective wall for 6 seconds. | 10-second cooldown from deployment. Keeps normal defensive slots, including Legion's Gun Shield. Tone's native copy stays separate. |
| Northstar's Tether Trap | Adds Northstar's native tether-trap placement. | Independent 12-second cooldown. |

### Near-death lifeline: Last Stand

Use the native doomed-entry event: refill shields fully once per actual Titan soul/
lifetime, including its Auto-Titan. Keep doomed health/state, executions, forced
destruction and health loss native. No friendly NPC/Harvester effect or resurrection.
Guard duplicate callbacks. Waves, embark, type changes, reconnect and artificial
retry cleanup do not rearm it; actual death/new lifetime does. Shield Gate
keeps its separate trigger. The 30% reduction multiplies with Defense, Shield Gate
and Core Guard; native doom drain bypasses it. Melee Repair still heals without
clearing doom. Last Stand plus four Defense augments leaves 49% of ordinary
incoming damage: `0.7 * 0.7 = 0.49`, or 51% total reduction before other protection.
Player lifecycle timing and combat balance remain pending.

## Mobility

| Augment | Effect | Cooldown, trigger and limits |
| --- | --- | --- |
| Dash Reserve | Adds one extra dash capacity. | Keeps the charged amount on acquisition and refresh. Native dash-capacity kits remain. |
| Combat Strafe | Removes 70% of movement penalties while aiming or firing. | Reduces the penalty rather than adding 70% movement speed. Ammunition and fire rate stay the same. |
| Slipstream | After a dash, sprint 50% faster for 3 seconds. | Another dash refreshes the timer; the bonus does not stack with itself. |
| Vector Thrusters | Increases dash distance by 40%. | Normal dash cost and recharge rules remain. |
| Northstar's Flight | Adds a 6-second flight ability. Ion can fly and dash during Laser Core. | 18-second cooldown after flight ends. Inactive on Northstar. |
| Afterburner | Dash during VTOL Flight and steer more easily in the air. | Native Northstar VTOL or owned Borrowed Flight; doubles air acceleration from 540 to 1,080. Normal speed, flight time, dash costs and cooldowns. Passive; no extra key. |
| Ronin's Phase Dash | Adds Ronin's phase movement for 1 second. | Independent 12-second cooldown. |

## Firepower

**Monarch's Multi-Target Missiles** is installed. It costs 500 coins, uses the
next free added Titan key and counts as one compatible Firepower augment. Hold to
lock and release to fire. A full charge holds ten missiles total across targets;
partial use keeps remaining charge. Recharge is 9 seconds plus a 1-second delay,
then the normal ability-rank multiplier applies. It is inactive on Monarch and
cannot be bought or offered there. Native Monarch still earns tier-3 missiles
through its selected third Core or a later unowned-upgrade roll.

| Augment | Effect | Cooldown, trigger and limits |
| --- | --- | --- |
| Monarch's Multi-Target Missiles | Hold to lock; release to launch up to 10 missiles from a full charge, with the larger blast and faster tier-3 locks. | 9-second recharge plus a 1-second delay. Partial locks/charge fire fewer missiles and keep unused charge. Inactive and unavailable for purchase/offers on Monarch. |
| Backup Gun: XO-16 | Adds an XO-16 as another primary weapon. | Keeps the original gun and normal ammunition/reloading/switching. Inactive on Monarch. Can coexist with Leadwall. |
| Backup Gun: Leadwall | Adds a Leadwall shotgun as another primary weapon. | Keeps the original gun and normal ammunition/reloading/switching. Inactive on Ronin. Can coexist with XO-16. |
| Ronin's Arc Wave | Adds Ronin's native Arc Wave attack. | Independent 10-second cooldown. |
| Scorch's Fire Wall | Adds Scorch's native Fire Wall attack. | Independent 10-second cooldown. |
| Ion's Laser Shot | Adds Ion's Laser Shot and grants 25 percentage points of Core charge when it hits an enemy. | Independent 10-second cooldown. Once per shot; the gold Ion effect replaces the multiplied 25-point grant with a flat 50 points, ignoring all gain multipliers. Ordinary damage charge keeps its gain modifiers. |
| Northstar's Cluster Missile | Adds Northstar's native Cluster Missile attack. | Independent 12-second cooldown. |
| Execution Cover | Enemy Titans killed by the player leave damaging Electric Smoke. | One cloud per kill; no execution needed. Five-second cloud, one-second damage delay, 45 Pilot/450 Titan DPS before applicable bonuses. |
| Weakpoint Specialist | Deal 25% more weak-point damage to Titans and Reapers. | Applies once, including native charged Railgun damage and eligible owned Pilot attacks. No ordinary body-hit or infantry-headshot bonus. |
| Salvage Drones | Actual Titan death releases five friendly rocket drones for 30 seconds. | Does not trigger during artificial retry or round-end cleanup. |
| Battery Thief | A successful execution directly applies the benefit of one native battery. | No collectible battery. Does not duplicate Monarch's native execution benefit. |

Each borrowed ability is a distinct ID in its listed category. The older Monarch
borrowed-Core idea is deferred; any future version must retain its native Core.

## Pilot augments outside the combo limit

| Augment | Effect | Limits and compatibility |
| --- | --- | --- |
| Titan Wingman | Keep your personal Auto-Titan and Titanfall, with cockpit embark disabled. Retain double Pilot health/recharge, Amped Weapons, faster reload and Hard+ reserve ammunition. | Saved ID remains `titanless`. Friendly rodeo restores about 5% maximum shields/second. Gain two tactical and grenade charges, armor-piercing bullets with extra weak-spot damage, and grenade slow/stagger. Exact starting values are in the current plan; normal Titan builds stay active on the personal Auto-Titan. |
| Battery Raider | Double enemy battery-stealing animation speed, two extra carrying slots and 100% more battery-removal/rodeo-grenade damage. | FD carrying capacity becomes three batteries. Native battery use/death drops remain. |
| Ordnance Scavenger | Pilot kills restore 20% of one ordnance charge. | No cooldown; fractional progress carries until a whole ammo unit can be restored. Normal carrying capacity remains; excess is discarded at full. |
| Hit and Run | Pilot kills grant 25% more movement speed for three seconds. | Further kills refresh, not stack. Removed on death, embarking or ownership removal. |
| Triple Jump | Gain one extra midair jump, resetting on landing. | Release jump after native double jump, then press again; upward velocity 270, horizontal momentum retained, with native jumpjet boost sound. No timing gate or fourth jump; wall contact does not refill it. |
| Air Control | Four times native Pilot air acceleration, with no added fixed air-speed ceiling. | Saved ID remains `soft_landing`. Temporary native movement sequences keep control of their own values; normal engine limits remain. |
| Pilot Dash | Tap Shift to dash. Stores two charges and restores one every seven seconds. | Native ground/air movement, no phase or extra-jump reset. Hold Shift keeps sprint; independent of tactical cooldown and the nine borrowed Titan powers. |
| Anti-Titan Magazines | Double clip capacity for compatible anti-Titan weapons. | MGL 6/8 -> 12/16; Archer/Thunderbolt 1 -> 2. Charge Rifle has no clip and stays reserve-fed. No free ammo, reserve increase or ordinary primary/Titan magazine change. |

These seven entries consume no combo slot and add no Titan category count.
They can work with one Pilot combo. Earlier ownership survives retry;
failed-attempt paid purchases refund once at the actual paid price. Supported
manual Resume keeps ownership; New Start clears it. Older shared Titanless
ownership moves to Pilot in memory when loaded, without deleting the save.

## Pilot

Each Pilot row is one two-skill augment. Retain the normal tactical; added copies
use independent cooldowns and **4/5** on foot. Titan Wingman and Battery Raider are labelled
Pilot and remain outside the one-combo limit.

| Augment | Key 4 | Key 5 | Extra effect |
| --- | --- | --- | --- |
| Movement Demon | Stim: 6-second effect, 25-second cooldown. | Grapple: up to 8 seconds, 15-second cooldown; release to end. | Grapple cooldown starts after a hook launches. |
| Cloak + Phase Shift | Cloak: 8-second effect, 25-second cooldown. | Phase Shift: 2-second effect, 20-second cooldown. | Both added powers keep separate cooldowns. |
| Pulse Blade + Holo Pilot + Phase Embark | Pulse Blade: 25-second cooldown. | Holo Pilot: 20-second cooldown. | Native faster embarking; no benefit while Titanless prevents embarking. |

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

| Augment | Effect | Trigger and limits |
| --- | --- | --- |
| Second Wind | Successful Core use refills shields to 100%. | Once per activation; no health healing or repeated-callback refill. |
| Overdrive | 50% more Core damage. | No duration penalty. Can combine with Extended Operation. |
| Extended Operation | 50% longer Core duration. | No damage penalty. Can combine with Overdrive. |
| Encore | Grants one free repeat after a successful Core: half normal timed duration or half instant damage. | Spends no charge and cannot create another Encore. Monarch instead restores 50% maximum shields, capped at full, with no upgrade, stat step or health healing. Other modifiers still apply. |
| Core Guard | Reduces incoming damage by 30%. | Throughout a timed Core, or for 3 seconds after successful instant Core/Monarch activation. Multiplies with Defense, Shield Gate, Blast Plating and Last Stand. |
| Core Conduit | Multiplies earned Titan Core charge once by 1.5. | A gain of 10 percentage points becomes 15. No charge over time, extra storage or multiplied restores/transfers/spending. |
| Core Aftershock | Arc pulse in a 400-unit radius: 500 Titan damage or 50 damage to other enemies, plus a 2-second slow. | On natural timed-Core completion or successful instant activation. Solid walls block it. Encore halves damage; slow refreshes. Firepower applies once; Overdrive/Extended Operation do not change its damage. |

Core Conduit's description is `Gain 50% more Core charge.` A gain of 10
percentage points becomes 15. It does not generate charge over time or increase
maximum storage.

### Four-Core milestone: extended charge storage

With **2/4 distinct active Core augments**, the equipped Titan can store up to **200%/400% core charge**. Core activation remains available from **100%**; the player does not have to wait for 400%. This is a coded category milestone, not a separately offered augment.

- **Duration cores:** activation spends all stored charge. Duration is the otherwise applicable duration multiplied by spent charge / 100%; 200% gives 2× duration and 400% gives 4x duration.
- **Instant cores and Monarch Upgrade Core:** each paid activation spends 100% and retains the remainder. Monarch advances once per successful paid use; free Encore grants no progression.
- Encore spends no charge and uses half normal duration/instant strength, before other modifiers; it cannot chain. Charge stays with its Titan life/type; shared ownership does not transfer it. Titan Wingman keeps Auto-Titan Core earning and activation.

## Removed augments

| Augment | Current status |
| --- | --- |
| Field Repair | Removed; deploying a wall no longer grants its shield refill. |
| Emergency Thrusters | Removed; doom no longer grants its temporary speed boost. |
| Emergency Activation | Removed; normal Core activation requires 100% charge. Free Encore remains separate. |
| Borrowed Ion's Tripwire | Removed from offers, effects and category counts. Native Ion Tripwire and its gold effect stay. |
| Borrowed Ion's Vortex Shield | Removed from offers, effects and category counts. Native Ion Vortex Shield stays. |

These IDs cannot be bought, offered, rerolled or claimed. Older saved ownership
remains readable but inactive and gives no category count. Old reward cards
refresh, and failed-attempt paid purchases retain their original once-only refund.

## Monarch: installed behavior

Monarch keeps all nine native upgrades, including Superior Chassis, with no custom
Core health healing or stat growth. Paid Upgrade Cores refill shields; free Encore
restores half maximum shields without an upgrade. Second Wind remains independent.
Actual death resets life upgrades; supported retry restoration preserves them.
Fresh-Pilot Resume resets the player Titan life and charge.

## Implementation status (2026-10-26)

All 46 current IDs are coded in free/paid offers and Tab. Schema 9 retains per-type Last
Stand use, stored Core charge and Encore readiness. Actual death rearms Last Stand
and clears charge/Encore; artificial cleanup preserves them.

### Current test timings and controls

- Titan powers: keys 1–9 in acquisition order, without gaps. Flight/Wall retain their existing
  6s active time and 18s-after-flight/10s-from-wall cooldowns.
- Heat Shield: hold up to 4s, 12s cooldown from activation; one held shield.
  It uses its native shield viewmodel, charge sequences and world/first-person
  effects. Dedicated augment definitions let the native model supply the required
  attachment on other chassis. Fire Wall uses Scorch's native attack sequence.
  The exact active primary and displaced backup return after the cast; no native
  offhand is replaced. Visible animation and combat checks remain manual.
  Siphon, Laser Shot, Arc Wave and Cluster Missile also use their native attack
  models/controllers. Pulse Blade uses the native kunai toss event. Borrowed
  copies keep the original damage source IDs and cast once. Tether
  and Particle Wall keep native instant effects without a new arm gesture.
  Only one borrowed carrier can use a temporary inventory slot at a time. The
  exact displaced gun returns on release, expiry or disembark.
  Native shields cancel an added shield. Arc Wave/Fire Wall/Laser Shot: 10s;
  Siphon/Tether/Phase Dash/Cluster: 12s. Ability ranks reduce these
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
