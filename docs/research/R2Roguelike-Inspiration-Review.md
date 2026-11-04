# R2Roguelike inspiration review

2026-11-01. Source investigation and design discussion for Frontier Defense
Expanded. This document records preferences and proposals, not approval to change
gameplay, menus, saves, prices or the current augment pool.

## Direction from the owner's play report

Keep visible weapon changes, timed defensive plays, useful movement, synergy
between chosen Titan tools, distinctive enemies and collectible battery rewards.
The owner's liked examples are Chain Reaction, Rocket Machine Gun, Rearm and
Reshield, From the Heavens, Ion pylons, First Class Flight, 500kg Missile,
Inevitable Pain, Perfect Technique, Phase Ammo, Flamethrower, 1+1 SALE and Tone Hack.

Avoid chip inventories, energy budgets, many equipment stats, hidden interacting
status systems, and random access to the desired Titan loadout. The owner wants
fewer effects with clearer purposes and more control over Titan strategy.
Repeated campaign maps, story and bosses also reduce replay value.

The proposed principle is: **choose the build's foundation; vary the battles and
the ways that build develops**. The current FD collection, native abilities,
borrowed-power cap, saves and manual Resume remain in place until a specific
rework is approved.

## Tone Hack: what it does and how to use it

In R2Roguelike, select Tone's kit, aim at an enemy Titan and press the offensive
ability binding normally used for Tracker Rockets. That slot is named **Hack**.
It fires a direct hit which switches an eligible enemy Titan onto the player's
team for **15 seconds**, multiplied by Ability Duration. The target returns to
its original team afterward. Boss/Merc Titans are excluded.

Hack does not need three tracker marks. The player activation check explicitly
returns true; the usual three-mark rocket barrage happens automatically through
Tone's other attack logic. The ability still has to be ready and its attack has
to hit. Follow the HUD/current binding rather than assuming a keyboard key.

Related mods make hacked Titans share damage, deal more damage, emit Sonar or
join rocket barrages. Those are optional additions, not necessary to understand
the basic temporary conversion.

For FD, a converted enemy must remain tracked so it cannot break wave completion.
Its Harvester targeting, credit, timer and return to the enemy team need explicit
rules. This is a larger feature than simply spawning a friendly Titan.

Sources: [Hack attack and timer](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/weapons/mp_titanweapon_tracker_rockets.nut:64),
[player activation check](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/weapons/mp_titanweapon_tracker_rockets.nut:199),
[Hack weapon definition](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/weapons/mp_titanweapon_tracker_rockets.txt:1).

## Ion pylons: what the turrets actually are

Ion's utility slot, normally Tripwire, deploys **three stationary firing pylons**
using the Tripwire models. Hit an enemy NPC Titan or Reaper with the Splitter
Rifle/Particle Accelerator to designate the target. Deployed pylons shoot at the
last designated living target in range. This gives the player a target-selection
action rather than a fully independent wandering ally.

The source limits the normal active pylon count to three. Each has a base
12-second firing lifetime, multiplied by Ability Duration. The ordinary firing
loop runs about every 0.249 seconds. Base range is 2,000 game units, about 50.8m,
and Ability Power increases it. Turret hits apply small amounts of Ion Charge.

**Pylon Combine** replaces the three with one enlarged pylon and changes its
firing interval to 0.049 seconds, about five times one normal pylon's firing rate.
That is not five times the combined damage of all three ordinary pylons.

Optional mods give nearby shield restoration, a crit buff, more pylons or a
five-missile response to offensive-ability use. The script's actual firing
lifetime is 12 seconds; the weapon's UI duration metadata says 20, so the source
already contains a description mismatch.

A simpler FD adaptation could keep only placement and Splitter target designation,
with a fixed lifetime and no new Charge/Disorder requirement. It would need a
clear native indicator showing which enemy the pylons are attacking. This is a
proposal, not a replacement for installed Ion Tripwire or the existing Ion evolution.

Sources: [deployment](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/weapons/mp_titanability_laser_trip.nut:117),
[firing loop](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/weapons/mp_titanability_laser_trip.nut:417),
[target designation](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/weapons/mp_titanweapon_particle_accelerator.nut:301),
[turret hit damage](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/weapons/mp_titanability_laser_trip.nut:595).

## The liked effects and the decisions they create

| Effect | Source behavior | Useful design lesson / FD proposal |
| --- | --- | --- |
| Chain Reaction | Archon's Arc Cannon chains/forks into nearby targets with visible lightning. Its description also names Shock Shield; that part needs gameplay confirmation. | Reward choosing a target inside a group. Use a short, clear chain count and range. |
| Rocket Machine Gun | Doubles Quad Rocket alt-fire rate. A separate baseline alt-fire multiplier of 1.5 also applies. | A clear weapon transformation. Keep ammo use and the current weapon mode readable. |
| Rearm and Reshield | Rearm fills shields and applies 30% damage resistance for 15 seconds, scaled by duration. | Choose between using Rearm offensively now and saving it for recovery. |
| From the Heavens | A Laser Core hit starts a five-second beam attack on the target; another trigger is gated for five seconds. Raw helper damage is roughly 2,000 per second before other modifiers. | A visible Core payoff. The helper uses 150 particle emitters; an FD version should use a smaller effect budget. |
| Ion pylons | Place firing pylons, designate a Titan/Reaper through Splitter hits. | Positioning plus deliberate focus fire. |
| First Class Flight | Doubles Flight Core duration and relaxes restrictions on using abilities and switching weapons while airborne. | Freedom of action can make a Core more interesting without another damage multiplier. |
| 500kg Missile | Cluster Missile impact adds a nuclear-looking blast: 1,000 ordinary / 1,500 heavy-armor raw damage, then the ordinary cluster detonation. Base inner/outer radii are 500/750 units and scale with Ability Power. | A clear area-denial choice. The name is flavor, not a physical explosive-weight simulation. |
| Inevitable Pain | Tethered targets are treated as weak-point hits for crit handling. Its main intended beneficiary is the Railgun. | Tether, line up the shot, then receive a reliable payoff. This can work without a random-crit equipment system. |
| Perfect Technique | Block damage in the first 0.35 seconds to enter the perfect-block state and gain three Overload charges. Later hits through that block handler are negated; supported projectiles can be reflected. State clears on release/deactivation. | Timing and feedback. An FD version can reward the parry directly without importing Overload. This is not proof of protection from every damage source. |
| Phase Ammo | Successful Phase Dash reloads the carried primary weapons and grants two Overload charges. | Evasive repositioning also prepares the next attack. Reloading alone is a clear possible FD adaptation. |
| Flamethrower | Turns Scorch's Thermite Launcher into automatic close-range fire, with a 30-round magazine and 12.5 base fire rate in the weapon mod. | A strong change in engagement range and weapon feel. It needs its own damage balance rather than a flat damage buff. |
| 1+1 SALE | Fires a second thermite projectile with a small spread offset. | Simple and visible, though it creates fewer decisions than a parry or tether combo. |
| Tone Hack | Turns a non-boss enemy Titan friendly temporarily. | Changes target priority and creates a timed combat opportunity. Wave ownership makes this a larger FD integration. |

Sources: [Archon chain implementation](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/weapons/mp_titanweapon_archon_arc_cannon.nut:692),
[Rocket Machine Gun handler](D:/Games/Titanfall2/R2Roguelike/mods/EladNLG.ModWeaponTest/mod/scripts/vscripts/sh_mod_test.nut:227),
[Rearm and Reshield](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/mod/scripts/vscripts/weapons/mp_titanability_rearm.nut:33),
[orbital trigger](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/weapons/mp_titancore_lasercannon.nut:311),
[orbital helper](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Inventory/mod/scripts/vscripts/_inventory.nut:363),
[500kg impact](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/weapons/mp_projectile_cluster_rocket.nut:12),
[tether crit](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/mod/scripts/vscripts/sh_damage_utility.gnut:202),
[perfect block](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/weapons/mp_titanability_basic_block.nut:235),
[Phase Ammo](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/weapons/mp_titanability_phase_dash.nut:38),
[Flamethrower weapon mod](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/keyvalues/scripts/weapons/mp_titanweapon_meteor.txt:15),
[second thermite projectile](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/weapons/mp_titanweapon_meteor.nut:483).

The registration comment saying Perfect Technique is NOT IMPLEMENTED is stale:
the block handler is present. That still does not confirm physical timing,
reflection, damage-source coverage or multiplayer prediction in game.

## Enemy mechanics found

Five elite types are registered in both the Titan and infantry pools. Allied
Militia units and Merc/boss Titans are excluded. Base chance rises from about 10%
to 20% through the first five completed sections; the modifier can add more.

| Enemy | Actual mechanic | Counterplay and adaptation |
| --- | --- | --- |
| Bubble Shield | A moving weapon-blocking bubble blocks bullets, projectiles and radius damage. Players/AI can pass through. A melee hit removes it for 30 seconds. Titan carriers move slower. | Close distance, enter the bubble or punch it. Strong FD candidate because it changes positioning. |
| Healing | Injured carriers deploy a healing pylon, with a 20-second interval between uses. After six seconds, the pylon can heal a visible nearby ally by 2% maximum HP every 0.19 seconds while connected. | Prioritize the support unit or its deployed device. For FD, use modest healing and a clear beam so it does not undo a whole wave's damage. |
| Enraged | Doubles NPC movement speed and pushes pursuit. Titans self-destruct when low on health near the player. Infantry can start a three-second nuclear-style self-destruct when close. | Recognize the warning and separate from the blast. Infantry do not literally eject. |
| Invulnerable | Links to another nearby eligible ally and becomes invulnerable while that ally stays alive and in range. It searches again after a delay. Disabled on The Ark. | Kill or separate the linked ally. For FD, a destructible shield source or a limited shield window would give clearer wave-completion rules. |
| Parry | A player melee hit triggers strong knockback and a raw 1,000-damage retaliation. | Use ranged attacks. A direct copy would conflict with FD melee builds; it would need a clear stance and a timed counter. |

The infantry self-destruct helper waits three seconds and uses 100 ordinary /
2,000 heavy-armor raw blast damage with 400/500 inner/outer radius. Those are raw
source values, not measured damage after difficulty and player protection.

More enemy pressure comes from shared NPC weapon changes: quarter-length reload
animations, removed pre-fire delays, reduced firing pauses, difficulty-scaled
ability cooldowns, and separate defensive/Core cooldown modifiers. These are
behavior-pressure changes, not additional elite identities.

There is also a **Sacrifice** elite implementation which applies temporary
health/damage trades, but it is not in the five registered elite calls. It must
not be listed as an ordinary active enemy type. Reaper death/nuke routines are
also present; some are inherited game behavior rather than a new Roguelike idea.

Sources: [elite registration and selection](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/_elites.nut:14),
[Enraged and self-destruct](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/_elites.nut:93),
[Bubble Shield](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/_elites.nut:202),
[healing pylon](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/_elites.nut:445),
[NPC weapon changes](D:/Games/Titanfall2/R2Roguelike/mods/EladNLG.ModWeaponTest/mod/scripts/vscripts/sh_mod_test.nut:642).

## What actually makes Northstar stronger

Stock weapon files and three stock weapon scripts were read directly from the
installed `vpk/englishclient_mp_common.bsp.pak000_dir.vpk` and its data archives.
The local `tf2-vpk2tar.exe` tool supplied selected entries through memory; no
extracted source copy or archive modification was made. The comparison below
uses **stock single-player values**, because R2Roguelike runs in single-player.

### Baseline changes and unchanged values

| Part | Stock SP | R2Roguelike before chip effects | Meaning |
| --- | --- | --- | --- |
| Railgun base Titan hit | 250 | 300 | +50 raw damage. |
| Additional damage per charge level against Titans | 300 | 300 | Unchanged. Five extra levels give 1,500 additional damage. |
| Fully charged raw Titan hit | 1,750 | 1,800 | About +2.9%, before crits and other effects. It is not a blanket 20% full-charge buff. |
| Extra damage per charge level against ordinary targets | 250 | 300 | A separate non-Titan increase. |
| Magazine | 6 | 6 | No base magazine buff. |
| Charge time / levels | 2.25 seconds / 5 | Same | Faster charge needs a modifier or other system. |
| Reload / fire rate | 2 seconds / 0.9 shots per second | Same | Extra speed comes from equipment or effects. |
| Railgun projectile speed | 10,000 units/second | Same | Post-Railgun Trauma can add 50% on a qualifying charged shot. |
| Hover base duration / movement | 3 seconds / 250 horizontal speed, 350 with native flight passive | Same baseline; duration scales with equipment | Mobility is not all a new base buff. |
| Flight Core base duration | 6 seconds | Inherited base; First Class Flight doubles it | The 12-second form is an upgrade effect. |
| Flight Core SP direct/splash Titan damage | 200 / 200 | Same | Additional strength is from modifiers and cluster effects. |
| Flight Core missile guidance | Delayed guidance toward aimed position | Existing guidance retained | This is already in the stock weapon script. |

These are raw definitions and handler arithmetic. Damage callbacks, native
passives, chip rolls, crits and targets can change the final numbers.

### Added systems and optional Northstar mods

- **Background charging:** the railgun charges while another primary is in use.
  This rewards firing, swapping to the second kit, and returning to a charged shot.
  The background timer has separate initialization and post-shot paths, so a
  single exact holstered recharge time should not be promised without play.
- **Crit conversion:** the Roguelike crit system converts Crit Rate into extra
  Crit DMG for the Railgun's weak-point hits. Those stats can come from chips and
  the other kit's effects.
- **Fulminate:** other damage builds a bonus which the railgun crit can consume.
  The handler gives up to **35 percentage points of Crit DMG**, although the kit
  description says 45. Ion Charge can preserve it long enough for Disorder.
- **First Class Flight:** longer Flight Core, ability use and weapon switching
  while airborne. This is an optional mod, not normal Northstar's base behavior.
- **Inevitable Pain:** tethered targets qualify for weak-point crit handling.
- **CritCharge:** a qualifying fully charged crit immediately restores railgun charge.
- **Cluster Bananza:** Flight Core impacts gain cluster explosions.
- **500kg Missile:** Cluster Missile gets the extra blast described above.
- **FlightSwitch:** toggled hover and +25% damage while hovering.
- **Penetration:** the implementation adds `15*AbilityPower` raw railgun damage;
  this is not a uniform 1% increase to every possible charge level.
- **Post-Railgun Trauma:** qualifying charged critical hits apply a five-second
  debuff, cutting enemy outgoing damage by 50% and adding 35 points of Crit DMG
  against it; charged shots can also gain projectile speed.

There are extra side benefits: five named Northstar mods add about ten percentage
points each to the railgun's raw-damage multiplier; four other named mods reduce
charge time by ten percentage points each. Those side benefits are part of the
complexity the owner wants to avoid importing.

All kits also share BT's 12,500-HP body. The player is changing kits on BT, not
spawning a stock Stryder Northstar each time. Rapid swapping and shared random
chip stats contribute strongly to the perceived power.

Sources: [railgun definition](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/keyvalues/scripts/weapons/mp_titanweapon_sniper.txt:68),
[railgun hit effects](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/weapons/mp_titanweapon_sniper.nut:50),
[background charging](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.ModdingUtils/mod/scripts/vscripts/mod_weapon_vars.nut:268),
[Northstar mod definitions](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/mods/northstar_mods.nut:1),
[charge modifiers](D:/Games/Titanfall2/R2Roguelike/mods/EladNLG.ModWeaponTest/mod/scripts/vscripts/sh_mod_test.nut:39),
[Flight Core access](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/weapons/mp_titancore_flight_core.nut:61).

### Other kits' baseline changes

| Kit | Major strength beyond stock-style kit use |
| --- | --- |
| Expedition | Rearm affects stored abilities from both kits, fills Ion energy and dash power; missiles add Weaken. |
| Tone | Automatic three-mark barrages free the offensive button for Hack. |
| Scorch | Ordinary fire applies damage amplification, benefiting the second kit too. |
| Brute | Arm-guided rockets, Quickload and Core-funded healing are its basic kit identity. |
| Ion | Deployable turrets plus Charge/Discharge support large follow-up hits. |
| Ronin | Daze and Overload let sword/Arc Wave play strengthen either primary. |
| Legion | Puncture adds crit chance; Power Shot counts as weapon damage in this system. |
| Archon | Shield-funded attacks, shield restoration and Shock define the added kit. |

Shared changes include effectively unlimited weapon reserves, minimum projectile
penetration handling, very fast Titan weapon raising/deployment and dynamic
equipment bonuses. These are not all desirable transfers to FD. The useful
lesson is to remove awkward restrictions and reward weapon use, rather than
increasing every weapon's damage by one fixed amount.

## Dropped batteries

The reviewed SP death handler normally grants **one battery for an ordinary
Titan death** after player spawn. Boss/Merc Titans use a separate **four-battery**
case. The old health-based chance helper remains in the file, but the visible
ordinary death path does not call it.

Additional drops can stack when conditions are met:

- Expedition's Addiction: a melee finish.
- Ronin's Executioners Meal: sword or Sword Core finish.
- Northstar's Big Finish: a final damage event greater than 3,000.
- Scorch's Perfect Dish: finish a burning target with non-fire damage.
- Ion's Disorder Battery: a Disorder kill.

Reapers call some shared battery routines, but the ordinary +1 check specifically
tests whether the dead entity is a Titan. Do not infer a guaranteed battery from
every Reaper. Fixed map batteries and battery generators are disabled at the
highest difficulty; earned kill/mod drops have separate logic.

The physical battery creates a reason to leave cover and move toward a kill.
Its SP use can also undoom BT, while FD's native multiplayer battery rules differ.
An FD adaptation should keep FD's existing battery restoration and Monarch rules
unless a separate change is selected.

Proposed FD approach: a guaranteed physical battery from designated elite Titans,
with any additional finisher-based reward selected deliberately. Avoid importing
one drop from every Titan plus many stacking bonus drops into dense FD waves.
That could overwhelm the existing repair, squad-technician and battery economy.
Keep one grant per real enemy death; friendly replacements and temporary Hack
team changes must not become repeatable rewards.

Sources: [death drops](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/mod/scripts/vscripts/mp/_titan_npc.nut:585),
[boss drop count](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/mod/scripts/vscripts/mp/_titan_npc.nut:34),
[SP battery restoration](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/mod/scripts/vscripts/rodeo/_rodeo_titan.gnut:1697),
[map generator gate](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/mod/scripts/vscripts/titan/_battery_generator.gnut:24).

## A smaller FD design to discuss

1. **Choose the Titan and intended style directly.** Progression should develop
   that choice. Access to the desired foundation should not require a random
   second-loadout offer or repeated rerolls.
2. **Use fewer changes that are easy to notice.** Prefer a weapon transformation,
   a skill-timed defensive reward, a movement tool or a clear control-and-damage
   combo. Do not import chip rarity, chip energy, random stat rolls or hidden
   per-mod side bonuses.
3. **Keep equipment recognizable.** Describe actions in one or two sentences:
   for example, “Phase Dash reloads your weapons.” Avoid requiring players to
   understand several new meters or status formulas to use an upgrade.
4. **Put variety into the opposition.** Use different lanes, wave compositions,
   a small number of identifiable elite roles and later optional objectives.
   Repeated campaign dialogue and the same boss order are not needed for FD.
   Random encounters should still have sensible combinations and limits.
5. **Retain deliberate synergy.** Two selected kits could support this, but full
   kit switching would be a separate rework involving native abilities, Core
   state, Monarch, controls and Aegis. A smaller alternative is the present native
   kit plus deliberately chosen borrowed tools. Neither change is approved here.

Example Northstar choices for discussion are an airborne style, a tether-and-shot
style, or a heavy Cluster Missile style. These are examples of clear strategic
choices, not three new menus or an approved three-slot build limit.

For a first shortlist, prioritize Perfect Technique, Inevitable Pain, Phase Ammo,
Rearm and Reshield and one weapon transformation such as Flamethrower. First
Class Flight is also attractive, but overlaps existing movement/Core work and
needs a clear scope. Keep the more expensive features—Hack and commanded pylons—
as separate candidates until their lifecycle rules are settled.

For enemies, Bubble Shield, Healing and Enraged offer the clearest first set of
distinct responses. Parry and linked invulnerability need more redesign. FD must
still let the player clear a wave and protect the Harvester through readable
actions, including with melee-focused builds.

Current FD already has Afterburner, weak-point upgrades, borrowed abilities,
Shield Recovery, battery support, and Northstar's evolution with cluster Flight
Core missiles. Check these overlaps before adding another version of an effect.
This review does not retire any installed augment or replace an approved layout.

## Verification limits

Confirmed by source inspection: the described handlers, elite registration,
battery-drop branches, and the stock-versus-mod Northstar fields above. Existing
source inconsistencies were not repaired. No game or server was launched.

Player checks still need to establish Tone Hack input/return behavior, Ion pylon
placement and designation, Perfect Technique timing and reflection, Northstar
background charging and Flight Core swapping, elite counterplay, and actual
battery pickup behavior. Any FD implementation would also need combat, wave
completion, retry, save/Resume, source ownership and LAN checks.
