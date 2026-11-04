# R2Roguelike — quick inspiration summary

**Main idea:** let players choose their build. Use a few clear upgrades that
change how they fight, and put more variety into enemies and battles.

Shortened on 2026-11-02 from the
[full review](D:/Games/Titanfall2/docs/research/R2Roguelike-Inspiration-Review.md).
FD ideas below are proposals, not implemented features.

## Keep / avoid

| Keep | Avoid |
| --- | --- |
| Visible weapon changes and skill-based effects | Large chip inventories and constant management |
| Fast movement and useful kit synergy | Too many stats, meters and hidden bonuses |
| Direct control over loadouts and strategy | Rerolling to get the desired loadout |
| Distinct enemy roles and dropped batteries | Repeated maps, story and boss order |

## Liked effects

| Effect | What it does |
| --- | --- |
| **Chain Reaction** | Archon's Arc Cannon chains lightning between nearby enemies. |
| **Rocket Machine Gun** | Doubles Quad Rocket alt-fire speed. |
| **Rearm and Reshield** | Rearm fills shields and grants 30% damage resistance for 15 seconds before duration bonuses. |
| **From the Heavens** | A Laser Core hit calls a five-second beam attack onto the target. |
| **Ion pylons** | Place three turrets; Splitter Rifle hits designate their Titan/Reaper target. |
| **First Class Flight** | Doubles Flight Core duration and allows ability use and weapon switching in flight. |
| **500kg Missile** | Adds a large, nuclear-looking explosion to Cluster Missile impact. |
| **Inevitable Pain** | Tethered targets count as weak-point hits for crit handling. |
| **Perfect Technique** | Block within 0.35 seconds to trigger perfect block; supported projectiles can be reflected. |
| **Phase Ammo** | Successful Phase Dash reloads carried primary weapons and grants Overload charges. |
| **Flamethrower** | Changes Scorch's launcher into an automatic close-range weapon. |
| **1+1 SALE** | Fires a second thermite projectile. |
| **Tone Hack** | Temporarily turns a non-boss enemy Titan into an ally. |

## How to use Hack and pylons

**Tone Hack:** aim at an enemy Titan and press Tone's offensive ability, normally
Tracker Rockets. No tracker marks are needed. A hit converts an eligible Titan
for **15 seconds**, before duration bonuses. Bosses are excluded.

**Ion pylons:** use Ion's utility ability, normally Tripwire. Hit a Titan or
Reaper with the Splitter Rifle to direct their fire. Base firing lifetime is
**12 seconds**; the UI's 20-second value disagrees with the script.

## Enemy mechanics worth borrowing

| Elite | Mechanic / response |
| --- | --- |
| **Bubble Shield** | Moving dome blocks weapons. Enter it or melee it; melee removes it for 30 seconds. |
| **Healing** | Deploys a pylon that heals nearby allies. Prioritize the support threat. |
| **Enraged** | Moves twice as fast. Titans can self-destruct at low health nearby; infantry can start a close-range, three-second nuclear-style blast. |
| **Linked Invulnerability** | Gains immunity through a nearby ally. Kill or separate that ally. |
| **Parry** | Punishes player melee with damage and knockback. Needs clearer warning and counterplay for FD. |

Infantry **self-destruct; they do not eject**. Bubble Shield, Healing and Enraged
are the clearest first candidates. Linked immunity and Parry need more redesign.

## Why Northstar feels stronger

- **Small base damage increase:** fully charged raw Titan damage rises from
  **1,750 to 1,800**, about **2.9%** versus stock single-player.
- **Better synergy:** the railgun charges while another primary is used;
  Fulminate and crit bonuses strengthen follow-up weak-point shots.
- **Strong optional upgrades:** longer Flight Core, tether crits, cluster
  explosions, instant charge after qualifying crits and toggled hover.
- **Shared BT body:** all kits use BT's **12,500 HP**, rather than Northstar's
  normal chassis.

Base magazine, charge time, reload and Flight Core damage are unchanged.
Flight Core missile guidance already exists in stock single-player.

## Batteries

Ordinary Titan deaths normally drop **one battery**; bosses drop **four**.
Certain finisher mods add more. Reapers do not have a guaranteed ordinary drop.

**FD idea:** drop a physical battery from selected elite Titans. This encourages
movement without flooding every wave with repairs. Keep FD's battery rules.

## Suggested FD shortlist

- **First upgrades to discuss:** Perfect Technique, Inevitable Pain, Phase Ammo,
  Rearm and Reshield, and Flamethrower.
- **Larger separate features:** Tone Hack, commanded pylons and full two-kit switching.
- **Build choice:** choose the Titan and tools directly; use fewer upgrades with
  clear effects. Check overlap with existing FD augments first.

Findings come from code inspection. Controls, timing, balance and save behavior
still need player testing; see the full review for source links and details.
