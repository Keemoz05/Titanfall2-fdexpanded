# Frontier Defense Expanded - Roguelike

## Friendly Titans and support squads

Fight alongside 3 friendly Auto-Titans, funded by the Frontier Militia fleet.
Press **H** for the Reinforcement Command overlay. The host chooses a chassis and Kit
for each reserve Titan, then calls it in to defend the Harvester. Only called-in
Titans appear in the unit health display.

Friendly Titans use their normal abilities and Cores, including your personal
Auto-Titan without the Enhanced AI kit. They earn damage-based Core charge at
5 times the normal rate, including damage to infantry and Reapers.

On Master waves 1-3, enemy grunts deal half damage to the Harvester and do not
receive the Master damage bonus against friendly Auto-Titans.

Buy four Mortar Hunter drones in **Reinforcement Command** for **1,000 coins** to hunt
mortar enemies.

![In-game screenshot](https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/friendly-titans.png)

Buy a shared **Militia Support Squad** for **1,500 coins** in Reinforcement Command. Twenty soldiers
arrive in paired dropship flights between waves. They defend the Harvester with
rifles, Archers, grenades, a yellow dome and Titan battery support. Tap Use to
accept a technician's battery offer. Survivors heal and missing soldiers return
once per new wave.

## Build your own Titan with Augments

Choose an augment each wave, with a reroll for each card. Alternatively, buy from 46 augments from the shop to shape your build.

![In-game screenshot](https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/wave-rewards.png)

![In-game screenshot](https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/augment-shop.png)

Collecting different augments in the same category provides bonus powerful buffs...

## Combine Titan powers

Use abilities from different Titans. Use up to nine borrowed abilities or carry
backup Titan weapons such as Monarch's XO-16 and Ronin's Leadwall.

## Upgrades and Titan Evolutions

Spend coins to upgrade Titan/pilot stats. Stats Include:

![Upgrade shop](https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/upgrade-shop.png)

The last two waves offer **Titan Evolutions**. These are extremely strong upgrades available during endgame.

- **Ronin:** Swing your sword 25% faster, with each Sword Core swing releasing an Arc Wave. Phase Dash leaves a trail of fire.
- **Legion:** Gain a repeatable shotgun mode that spends 35 rounds per blast for full close-range Power Shot damage and knockback. Smart Core switches to close range, blocks shotgun mode and builds up to double damage as you keep firing.
- **Ion:** Each Laser Shot that hits an enemy grants a flat 50 percentage points of Core charge. Keep up to three Tripwire sets that rearm after 10 seconds.
- **Northstar:** Flight Core missiles create cluster explosions. Railgun weak-point hits deal 30% more damage to Titans and Reapers; Titan weak-point kills trigger nuclear ejection.
- **Tone:** Fire your primary weapon and Tracker Rockets 50% faster, including firing both together. Salvo Core deals 50% more damage with larger rockets and explosions.
- **Scorch:** Your own thermite restores shields without hurting you. Dealing damage with Heat Shield restores health.

![Titan Evolutions reward cards](https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/titan-evolutions.png)

Note: Changing Titans will take effect on next Titanfall, so try switching up your Titans!

## Pilot builds and saved runs

There are augments for pilot lovers too! Movement and combat perks include Triple
Jump, Air Control, Pilot Dash and larger anti-Titan magazines. **Titan Wingman**
keeps your Auto-Titan fighting beside you while disabling cockpit embark.

Pilot Dash stores two charges and restores one every seven seconds. Tap Shift
to dash; hold it to sprint. Air Control gives four times normal air acceleration
without an added fixed air-speed cap. Any normal Pilot gun can use the backup slot.

Fresh runs receive 1,000 run coins during the first wave-1 preparation.

Choose **Save and leave game**, then **Resume Previous Run** at the main menu to continue your run. Saving during combat returns you to the last wave checkpoint.

Choose **Normal Progression** or **Fully Maxed** on first launch. Use **Profiles**
in the Frontier Defense Expanded menu to create or switch separate saves. Each
profile keeps its own progress, loadouts and saved run. Saves are named **Profile 1**,
**Profile 2**, and so on; existing progress keeps its first slot. Fully Maxed starts
with all permanent levels and equipment unlocked, with normal starting credits.
Run upgrades and augments are earned in play.

![In-game screenshot](https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/pilot-build.png)

![In-game screenshot](https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/resume-run.png)



Player Core charge gain uses the normal rate, before earned build bonuses.
Friendly Auto-Titans use the separate 5x damage-based rate described above.



## Setup

Requires **Windows**, an installed copy of **Titanfall 2** and **Northstar 1.31.13**. Download this mod's release package.

Once the release package is ready:


1. Extract the package 
2. Back up your existing `R2Northstar` folder, including `save_data`, before installing.
3. Copy all bundled folders from the package's `mods` folder into
   `Titanfall2/R2Northstar/mods`. 
4. Open **NorthstarLauncher.exe** in your game folder. You should see Frontier Defense Expanded in the main menu.



## Current status

For a quick test, enter `fd_test_run` in the console from Main Menu or Frontier
Defense Expanded. This uses the selected map, difficulty and active loadouts
and goes straight to **wave 5 preparation with 5,000 coins**. An existing
unfinished run asks for replacement first.

**Development alpha 0.1.0.** 

The release is still being prepared. The existing local ZIP is an earlier review
copy; final packaging and upload are on hold while finishing touches are added.

[Report an issue](https://github.com/Keemoz05/Titanfall2FDModding/issues).

## Credits

Built on these community projects. Their original code, assets and credits remain
with their authors:

| Dependency                     | Author/project                                   | Source                                             |
| ------------------------------ | ------------------------------------------------ | -------------------------------------------------- |
| Northstar runtime              | R2Northstar contributors                         | https://github.com/R2Northstar/Northstar           |
| Frontier Defense NorthstarMods | R2Northstar contributors and Zanieon's FD branch | https://github.com/Zanieon/NorthstarMods           |
| TitanFramework                 | The_Peepeepoopoo_man / JMM889901                 | https://github.com/JMM889901/peepee.TitanFramework |
| Archon                         | GalacticMoblin                                   | https://github.com/GalacticMoblin/Moblin.Archon    |
| Brute4                         | Dinorush                                         | https://github.com/Dinorush/Brute4                 |
| EntityStatus                   | Team036 / RainTrap341                            | https://github.com/RainTrap341/EntityStatus        |
