# R2Roguelike declaration catalog

Reviewed 2026-10-31. Scope: the separate R2Roguelike campaign mod. These are **source declarations**, not a claim that every effect loads or works in game. Read [the code breakdown](D:/Games/Titanfall2/docs/research/R2Roguelike-Code-Breakdown.md) for handler checks and limitations.

Energy means the chip budget, not money. The description column comes from the declared description, with UI tags removed. A description can disagree with its handler. Source links point to the declaration. There are 203 named chip-mod declarations, plus the separate empty-slot record. This count includes Brute behind BRUTE_ENABLED, two hidden penalty records, and the secret Ender Pearls unlock.

## archon.nut — 12 records

Titan. Default chip: `3`. Default loadout filter: `["mp_titanweapon_archon_arc_cannon"]`. Chip 3/4 entries move to the first/second loadout chip. Chassis and utility entries keep chip 1/2.

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Arc Shield** / `pylon_shield` [source](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/archon.nut:98) | 3 | `TITAN_CHIP_ABILITIES` | Arc Ball hits restore 100 shields per second. | Tags: `[ARCHON_BENEFIT_2]` |
| **Health Converter** / `health_convert` [source](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/archon.nut:108) | 2 | `3` | If you do not have enough shields for Archon's abilities, consume health instead. Shield regeneration delay reduced by 25%. | Stats: `[NewStatModifier("max_shields", 100)]`; Tags: `[ARCHON_BENEFIT_1]` |
| **Shock Shield Converter** / `shock_shield_shield` [source](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/archon.nut:118) | 2 | `TITAN_CHIP_ABILITIES` | Shock Shield restores damage absorbed as shields. | Tags: `[ARCHON_BENEFIT_1]` |
| **Shield Loss** / `shield_unprotect` [source](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/archon.nut:128) | 2 | `3` | Shields do not protect incoming damage. +50% Crit Rate, +1000 Battery Healing. | Stats: `[NewStatModifier("max_shields", 100), NewStatModifier("crit_rate", 0.5), NewStatModifier("battery_healing", 1000)]`; Tags: `[ARCHON_BENEFIT_1]` |
| **Eye of The Storm** / `eye_of_the_storm` [source](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/archon.nut:145) | 2 | `TITAN_CHIP_ABILITIES` | Shock Shield produces a damaging arc field. | Stats: `[NewStatModifier("max_shields", 100)]`; Tags: `[ARCHON_BENEFIT_1]` |
| **Balling** / `charge_balls` [source](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/archon.nut:156) | 1 | `TITAN_CHIP_ABILITIES` | Charge Ball fires 2 more balls in all forms. | Tags: `[ARCHON_BENEFIT_2]` |
| **Chain Reaction** / `chain_reaction` [source](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/archon.nut:166) | 2 | `TITAN_CHIP_WEAPON` | Arc Cannon and Shock Shield chain between targets. | Stats: `[NewStatModifier("max_shields", 100)]`; Tags: `[ARCHON_BENEFIT_1]` |
| **Arc Charger** / `arc_cannon_charge` [source](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/archon.nut:177) | 2 | `TITAN_CHIP_WEAPON` | -10% Arc Cannon Charge Time. Arc Cannon charge rate scales with fire rate, and is 400% more effective (100% fire rate = 500% faster charging). | Tags: `[ARCHON_BENEFIT_2]` |
| **ShieldSwap** / `other_loadout_shield` [source](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/archon.nut:187) | 2 | `TITAN_CHIP_UTILITY` | Restore shields on loadout swap. This may trigger every 2s. | Tags: `[ARCHON_BENEFIT_2]` |
| **Backup Power** / `shield_buff` [source](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/archon.nut:197) | 2 | `TITAN_CHIP_WEAPON` | While you don't have shields, +50% DMG and +50% Crit DMG. | Stats: `[NewStatModifier("max_shields", 100)]`; Tags: `[ARCHON_BENEFIT_1]` |
| **Shock Power** / `shock_power` [source](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/archon.nut:208) | 3 | `TITAN_CHIP_WEAPON` | Shock hits additionaly deal 25% damage of the original hit. | Tags: `[ARCHON_BENEFIT_2]` |
| **Shock Cycle** / `shock_cycle` [source](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/archon.nut:218) | 3 | `TITAN_CHIP_WEAPON` | Non-shocked enemies provide shields on hit. Shocked enemies provide +35% lasDMG to your other loadout. | Stats: `[NewStatModifier("max_shields", 100)]`; Tags: `[ARCHON_BENEFIT_1]` |

## brute_mods.nut — 14 records

Titan. Default chip: `3`. Default loadout filter: `[PRIMARY_BRUTE]`. Chip 3/4 entries move to the first/second loadout chip. Chassis and utility entries keep chip 1/2.

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Quickfire** / `quickload_firerate` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:10) | 2 | `TITAN_CHIP_WEAPON` | Gain +100% Quad Rocket Fire Rate for 3s after using Quickload. | Stats: `[NewStatModifier("mag_size", 0.15)]`; Tags: `[BRUTE_MAG_SIZE_TAG]` |
| **Rocket Machine Gun** / `auto_altfire` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:21) | 2 | `TITAN_CHIP_WEAPON` | +100% Base Fire Rate while using the Quad Rocket's alt fire. | Stats: `[NewStatModifier("mag_size", 0.15)]`; Tags: `[BRUTE_MAG_SIZE_TAG]` |
| **Dual Load** / `dual_load` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:32) | 2 | `TITAN_CHIP_ABILITIES` | When using Quickload - if ALL primaries are are missing ammo - gain +50% DMG for 20s. | Stats: `[NewStatModifier("mag_size", 0.15)]`; Tags: `[BRUTE_MAG_SIZE_TAG]` |
| **Infiniteload** / `infinite_ammo` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:43) | 2 | `TITAN_CHIP_ABILITIES` | When using Quickload - gain infinite ammo for all weapons for 10s after using. | Stats: `[NewStatModifier("fire_rate_titan", 0.15)]`; Tags: `[BRUTE_FIRE_RATE_TAG]` |
| **StrongArmed** / `arm_ed` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:54) | 2 | `TITAN_CHIP_ABILITIES` | When applying Armed against an already Tagged target, deal an enourmous amount of DMG. | Stats: `[NewStatModifier("fire_rate_titan", 0.15)]`; Tags: `[BRUTE_FIRE_RATE_TAG]` |
| **MultiArm** / `multi_arm` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:65) | 2 | `TITAN_CHIP_ABILITIES` | +1 Tagging Laser charge. You can Arm multiple targets at once. When Arming multiple rockets - the amount of rockets you fire increases, but ammo consumed does not. | Stats: `[NewStatModifier("fire_rate_titan", 0.15)]`; Tags: `[BRUTE_FIRE_RATE_TAG, EXTRA_OFFENSIVE_CHARGE]` |
| **QuickCharge** / `quick_charge` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:76) | 2 | `TITAN_CHIP_ABILITIES` | Quickload also resets the cooldown of his offensive. | Stats: `[NewStatModifier("fire_rate_titan", 0.15)]`; Tags: `[BRUTE_FIRE_RATE_TAG]` |
| **Shield Charger** / `instant_stun` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:87) | 2 | `TITAN_CHIP_ABILITIES` | Restore Shields as you craft a battery. | Stats: `[NewStatModifier("mag_size", 0.15)]`; Tags: `[BRUTE_MAG_SIZE_TAG]` |
| **Power Battery** / `power_battery` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:98) | 2 | `TITAN_CHIP_ABILITIES` | Crafting a battery grants invulnerability for 5s. | Stats: `[NewStatModifier("fire_rate_titan", 0.15)]`; Tags: `[BRUTE_FIRE_RATE_TAG]` |
| **Loading Arm** / `arm_load` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:109) | 2 | `TITAN_CHIP_ABILITIES` | Applying Armed reloads all weapons and grants +35% DMG for 12s. | Stats: `[NewStatModifier("fire_rate_titan", 0.15)]`; Tags: `[BRUTE_FIRE_RATE_TAG]` |
| **Burst Load** / `burst_load` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:120) | 2 | `TITAN_CHIP_ABILITIES` | Quickload makes your Quad Rocket dump it's entire mag the next time you fire. | Stats: `[NewStatModifier("mag_size", 0.15)]`; Tags: `[BRUTE_MAG_SIZE_TAG]` |
| **Double Craft** / `double_battery` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:131) | 2 | `TITAN_CHIP_CHASSIS` | When you have at least 66% Core: Right after crafting a battery, consume an additional 16% Core to craft another. | Stats: `[NewStatModifier("fire_rate_titan", 0.15)]`; Tags: `[BRUTE_FIRE_RATE_TAG]` |
| **Inversion** / `quad_inverted` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:142) | 2 | `3` | Quad Rocket alt fire homes onto enemies, but Primary Fire no longer does. | Stats: `[NewStatModifier("fire_rate_titan", 0.15)]`; Tags: `[BRUTE_FIRE_RATE_TAG]` |
| **SuperPower** / `power_fire` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:152) | 2 | `3` | Quad Rocket fires double the rockets, for double the ammo consumption. | Stats: `[NewStatModifier("fire_rate_titan", 0.15)]`; Tags: `[BRUTE_FIRE_RATE_TAG]` |

## expedition_mods.nut — 13 records

Titan. Default chip: `3`. Default loadout filter: `[PRIMARY_EXPEDITION]`. Chip 3/4 entries move to the first/second loadout chip. Chassis and utility entries keep chip 1/2.

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Accuracy Burst** / `never_ending_burst` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/mods/expedition_mods.nut:14) | 3 | `TITAN_CHIP_WEAPON` | Burst Core duration is decreased by 50%, but is extended while hitting enemies. | Stats: `[NewStatModifier("cd_reduction", 0.05263)]`; Tags: `[EXPEDITION_REARM_TAG]` |
| **Addiction** / `addiction` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/mods/expedition_mods.nut:25) | 2 | `TITAN_CHIP_CHASSIS` | +100% Melee DMG. Enemy Titans finished off with Melee spawn an additional battery. | Stats: `[NewStatModifier("cd_reduction", 0.05263)]`; Tags: `[EXPEDITION_REARM_TAG]` |
| **Crippling Missiles** / `crippling_missiles` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/mods/expedition_mods.nut:36) | 2 | `TITAN_CHIP_WEAPON` | Missiles additionally deal damage over time. These Damage over Times stack. The duration scales with Ability Duration. | Stats: `[NewStatModifier("cd_reduction", 0.05263)]`; Tags: `[EXPEDITION_REARM_TAG]` |
| **Long Range Mode** / `xo16_long_range` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/mods/expedition_mods.nut:59) | 2 | `TITAN_CHIP_WEAPON` | The XO-16's accuracy and range are greatly increased. Base Damage increases by 10%. | Stats: `[NewStatModifier("cd_reduction", 0.05263)]`; Tags: `[EXPEDITION_REARM_TAG]` |
| **Accelerator** / `xo16_accelerator` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/mods/expedition_mods.nut:70) | 2 | `TITAN_CHIP_WEAPON` | Base fire rate reduced by 50%, but increases over time, up to 200%. | Tags: `[EXPEDITION_WEAKEN_TAG]` |
| **Rearm and Reshield** / `rearm_reshield` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/mods/expedition_mods.nut:80) | 1 | `TITAN_CHIP_ABILITIES` | Rearm restores shields to full and grants 30% DMG Resist for 15s. | Tags: `[EXPEDITION_WEAKEN_TAG]` |
| **Quick Rearm** / `quick_rearm` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/mods/expedition_mods.nut:90) | 2 | `TITAN_CHIP_ABILITIES` | Rearm cooldown reduced by 50%. Other abilty cooldowns increased by 300%. | Tags: `[EXPEDITION_WEAKEN_TAG]` |
| **Rearm and Reload** / `rearm_reload` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/mods/expedition_mods.nut:100) | 2 | `TITAN_CHIP_ABILITIES` | Rearm reloads your primary weapons and grants +25% DMG for 20s. | Stats: `[NewStatModifier("cd_reduction", 0.05263)]`; Tags: `[EXPEDITION_REARM_TAG]` |
| **Dumbfire Rockets** / `dumbfire_rockets` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/mods/expedition_mods.nut:111) | 2 | `TITAN_CHIP_ABILITIES` | Multi-Target Missile System no longer locks onto enemies, but instead fires 5 missiles in a burst. +150% Base Damage, Total rockets increased to 15. | Tags: `[EXPEDITION_WEAKEN_TAG]` |
| **AtG Missile** / `atg_missile` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/mods/expedition_mods.nut:121) | 3 | `TITAN_CHIP_UTILITY` | On Hit: 20% chance to launch a missile for 50% of damage dealt. | Tags: `[EXPEDITION_WEAKEN_TAG]` |
| **Intensifying Magazine** / `xo16_intensify` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/mods/expedition_mods.nut:131) | 3 | `TITAN_CHIP_WEAPON` | On XO16 hit: +3% DMG for 3s. Stacks. Repeated triggers refresh the duration. | Tags: `[EXPEDITION_WEAKEN_TAG]` |
| **Vortex Absorb** / `vortex_absorb_ammo` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/mods/expedition_mods.nut:143) | 2 | `TITAN_CHIP_ABILITIES` | Vortex Shield reloads your weapon if there are any projctiles caught, and converts rockets into energy. |  |
| **Power Vortex** / `vortex_anti_drain` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/mods/expedition_mods.nut:153) | 2 | `TITAN_CHIP_ABILITIES` | Vortex Shield will catch Cores unhindered, it's duration is reduced by 25%. |  |

## ion_mods.nut — 12 records

Titan. Default chip: `3`. Default loadout filter: `[PRIMARY_ION]`. Chip 3/4 entries move to the first/second loadout chip. Chassis and utility entries keep chip 1/2.

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **From the Heavens** / `orbital_strike` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/mods/ion_mods.nut:18) | 3 | `TITAN_CHIP_CORE` | Hitting an enemy with Laser Core will summon an Orbital Strike. | Tags: `[ION_TURRET_DMG_TAG]` |
| **Pylon Combine** / `pylon_charge` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/mods/ion_mods.nut:34) | 2 | `TITAN_CHIP_ABILITIES` | Instead of 3 Pylons, spawn one BIG pylon that fires FIVE TIMES AS FAST. | Tags: `[ION_TURRET_DMG_TAG]` |
| **Chargeback** / `laser_disorder` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/mods/ion_mods.nut:44) | 1 | `TITAN_CHIP_ABILITIES` | Gain up to 25% of your energy when you trigger a Discharge or a Disorder. | Tags: `[ION_DISCHARGE_RATE_TAG]` |
| **Snake-Ammo** / `snakesplitter_energy` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/mods/ion_mods.nut:54) | 2 | `TITAN_CHIP_WEAPON` | Snakesplitter (hold ADS after reflecting projectiles with Vortex Shield/Firing Laser Shot) does not consume ammo. | Tags: `[ION_TURRET_DMG_TAG]` |
| **Disorder Battery** / `discharge_battery` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/mods/ion_mods.nut:64) | 2 | `TITAN_CHIP_CHASSIS` | If an enemy is killed by a Disorder, spawn an additional battery. | Tags: `[ION_DISCHARGE_RATE_TAG]` |
| **CritOrder** / `discharge_crit` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/mods/ion_mods.nut:74) | 2 | `3` | Discharges and Disorders ALWAYS critically hit. | Tags: `[ION_DISCHARGE_RATE_TAG]` |
| **Energy Split** / `energy_split` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/mods/ion_mods.nut:83) | 2 | `TITAN_CHIP_WEAPON` | For every 10 Ability Power you have, Particle Accelerator's Alt Fire mode fires 1 additional projectile, up to 7 total projectiles. -33% Base Particle Accelerator Damage | Tags: `[ION_TURRET_DMG_TAG]` |
| **Energy Conversion** / `energy_conversion` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/mods/ion_mods.nut:93) | 2 | `3` | The Ability Duration stat increases your Ion Energy regeneration. +1% Ability Duration = +1% Energy Regen. | Tags: `[ION_TURRET_DMG_TAG]` |
| **Repair Turret** / `repair_turret` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/mods/ion_mods.nut:102) | 2 | `TITAN_CHIP_ABILITIES` | Your Turrets also restore shields when you're near them. (healing rate depends on fire rate.) | Tags: `[ION_TURRET_DMG_TAG]` |
| **Missile Turret** / `laser_turret` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/mods/ion_mods.nut:116) | 2 | `TITAN_CHIP_ABILITIES` | Your Turrets will fire a missile barrage when you fire an Offensive ability. | Tags: `[ION_TURRET_DMG_TAG]` |
| **Buff Turret** / `buff_turret` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/mods/ion_mods.nut:126) | 2 | `3` | Your Turrets will grant you a +10% Crit Rate buff when you're near them. | Tags: `[ION_TURRET_DMG_TAG]` |
| **Multi Turret** / `multi_turret` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/mods/ion_mods.nut:139) | 2 | `3` | Doubles the amount turrets you can deploy. -40% Turret Base DMG. | Tags: `[ION_DISCHARGE_RATE_TAG]` |

## legion_mods.nut — 16 records

Titan. Default chip: `3`. Default loadout filter: `[PRIMARY_LEGION]`. Chip 3/4 entries move to the first/second loadout chip. Chassis and utility entries keep chip 1/2.

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Mag Dump** / `mag_dump` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:9) | 1 | `TITAN_CHIP_ABILITIES` | +1 Power Shot Charge Power Shot consumes 50 ammo, but gains +20% DMG. This increases by 0.4% for every bullet left. | Tags: `[LEGION_POWER_SHOT_CHARGE]` |
| **Shields to Shields** / `gun_shield_shield` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:19) | 1 | `TITAN_CHIP_CHASSIS` | +25% Mag Size. -40% DMG Taken while Gun Shield is active. If your gun shield is hit, gain a +20% DMG buff. | Stats: `[NewStatModifier("mag_size_titan", 0.25)]` |
| **Stats to Bullets** / `stat_belt` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:29) | 1 | `TITAN_CHIP_WEAPON` | You also gain mag size from investing in the Duration stat. +1% Duration = +1 Mag Size. | Tags: `[LEGION_POWER_SHOT_CHARGE]` |
| **Bullet Condenser** / `mag_cap` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:39) | 1 | `3` | +25% Mag Size. Each bullet above 150 is converted to +DMG%. +0.5% DMG per bullet up to 75, +0.1% for every bullet above 75. | Stats: `[NewStatModifier("mag_size_titan", 0.25)]` |
| **Focus Crystal** / `focus_crystal` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:48) | 3 | `TITAN_CHIP_WEAPON` | +25% Mag Size. Close Range Mode: +15% DMG. Long Range Mode: +30% Crit DMG. | Stats: `[NewStatModifier("mag_size_titan", 0.25)]` |
| **Swapload** / `swap_load` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:59) | 1 | `TITAN_CHIP_ABILITIES` | +1 Power Shot charge. On Ammo Swap: if you have less than 20 bullets left, restore ammo to full. |  |
| **Alt Mode: Shotgun** / `shotgun_mode` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:68) | 2 | `TITAN_CHIP_WEAPON` | +25% Mag Size. Close Range Mode's Primary Fire transforms into an automatic shotgun. Consumes 6 ammo per shot. | Stats: `[NewStatModifier("mag_size_titan", 0.25)]` |
| **Alt Mode: Marksman** / `marksman_mode` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:78) | 2 | `TITAN_CHIP_WEAPON` | +25% Mag Size. Long Range Mode's Primary Fire fires 10 bullets at once, as one big bullet. Consumes 10 ammo per shot. | Stats: `[NewStatModifier("mag_size_titan", 0.25)]` |
| **Lightweight Alloys** / `ready_up` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:88) | 2 | `TITAN_CHIP_WEAPON` | +25% Mag Size. Predator Cannon: ADS is faster in every way. | Stats: `[NewStatModifier("mag_size_titan", 0.25)]` |
| **Bullet Overload** / `consumption` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:98) | 1 | `3` | +25% Mag Size. Predator Cannon: +100% bullet consumption, +25% damage. | Stats: `[NewStatModifier("mag_size_titan", 0.25)]` |
| **Power Charge** / `charge_power` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:107) | 1 | `TITAN_CHIP_ABILITIES` | Reduces your power shot cooldown for every power shot charge you have. If Close Range Power Shot misses, it knocks you back and 50% of the cooldown is restored. If Long Range Power Shot hits, Offensive cooldowns are reduced by 10% for each enemy hit. | Tags: `[LEGION_POWER_SHOT_CHARGE]` |
| **Threatening Shield** / `shield_threat` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:119) | 2 | `TITAN_CHIP_CHASSIS` | If your gun shield is destroyed, restore 100% of Predator Cannon ammo and 2 Power Shot charges. | Tags: `[LEGION_POWER_SHOT_CHARGE]` |
| **Efficency** / `long_range_ammo` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:129) | 2 | `3` | +25% Mag Size. Long Range Mode Base DMG increases with Ability Power. Close Range mode has a 25% chance to fire an additional time. | Stats: `[NewStatModifier("mag_size_titan", 0.25)]` |
| **Lucky Shot** / `lucky_shot` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:142) | 2 | `3` | Predator cannon hits gain +50% DMG when they Crit. | Tags: `[LEGION_POWER_SHOT_CHARGE]` |
| **Fear of the Unknown** / `support_puncture` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:151) | 1 | `TITAN_CHIP_ABILITIES` | Gain an additional +45% Crit DMG against Punctured targets, when using your other loadout. | Tags: `[LEGION_POWER_SHOT_CHARGE]` |
| **BounceShot** / `lrm_bounce` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Legion/mod/scripts/vscripts/mods/legion_mods.nut:161) | 1 | `TITAN_CHIP_ABILITIES` | Long Range Power Shot bounces between enemies. | Tags: `[LEGION_POWER_SHOT_CHARGE]` |

## northstar_mods.nut — 12 records

Titan. Default chip: `3`. Default loadout filter: `[PRIMARY_NORTHSTAR]`. Chip 3/4 entries move to the first/second loadout chip. Chassis and utility entries keep chip 1/2.

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Cluster Bananza** / `cluster_core` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/mods/northstar_mods.nut:8) | 3 | `TITAN_CHIP_CORE` | +10% Base Railgun DMG. Flight Core fires cluster rockets instead of normal ones. These are not cluster rockets from your offensive, and wont trigger benefits related to it. |  |
| **Big Finish** / `big_finish` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/mods/northstar_mods.nut:17) | 2 | `TITAN_CHIP_CHASSIS` | +10% Base Railgun DMG. If you finish an enemy with a hit that deals over 3,000 damage - spawn an additional battery. |  |
| **First Class Flight** / `first_class_flight` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/mods/northstar_mods.nut:26) | 1 | `TITAN_CHIP_CORE` | Flight Core base duration extended by 100%. Use abilities and swap to your other loadout while in flight core. |  |
| **Bloodshot** / `railgun_hp` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/mods/northstar_mods.nut:35) | 2 | `TITAN_CHIP_WEAPON` | +10% Base Railgun DMG. Railgun deals up to +30% damage relative to your missing Health. |  |
| **500kg Missile** / `500kg` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/mods/northstar_mods.nut:44) | 3 | `TITAN_CHIP_ABILITIES` | Firing a Cluster Missile will cause a very large explosion. |  |
| **No Skill Required** / `crit_backup` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/mods/northstar_mods.nut:53) | 1 | `TITAN_CHIP_WEAPON` | -10% Railgun Charge Time. When Fulminate is at maximum, the crit is guranteed. |  |
| **FlightSwitch** / `hover_toggle` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/mods/northstar_mods.nut:62) | 2 | `TITAN_CHIP_ABILITIES` | -10% Railgun Charge Time. Toggle between hover and not-hover. While Hovering: +25% Damage. |  |
| **CritCharge** / `crit_charge` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/mods/northstar_mods.nut:71) | 2 | `TITAN_CHIP_WEAPON` | +10% Base Railgun DMG. When Fully Charged Shots Crit: Your railgun instantly recharges. |  |
| **Inevitable Pain** / `tether_crit` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/mods/northstar_mods.nut:80) | 2 | `TITAN_CHIP_ABILITIES` | +10% Base Railgun DMG. Railgun Hits against tethered enemies will always be crits. |  |
| **Post-Railgun Trauma** / `railgun_trauma` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/mods/northstar_mods.nut:89) | 1 | `3` | -10% Railgun Charge Time. Fully charged Railgun shots get +50% Projectile Speed, and leave the enemy Traumatized, reducing their damage output by 50% and increasing Crit DMG against them by 35%. |  |
| **Penetration** / `pierce_dmg` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/mods/northstar_mods.nut:97) | 3 | `TITAN_CHIP_WEAPON` | -10% Railgun Charge Time. The railgun's base damage increases with Ability Power. 1 Ability Power = +1% Base Damage. |  |
| **No-Scoper** / `super_spread` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/mods/northstar_mods.nut:106) | 2 | `TITAN_CHIP_WEAPON` | +10% Base Railgun DMG. The Railgun does not lose charge when hipfiring. -75% Spread, -50% Damage in Hipfire. |  |

## ronin_mods.nut — 14 records

Titan. Default chip: `3`. Default loadout filter: `[PRIMARY_RONIN]`. Chip 3/4 entries move to the first/second loadout chip. Chassis and utility entries keep chip 1/2.

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Dash-Attack** / `ronin_dash_melee` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:10) | 1 | `TITAN_CHIP_UTILITY` | Timing your dash with your sword hit gurantees a critical hit. | Stats: `[NewStatModifier("core_gain", 0.15)]`; Tags: `[RONIN_CORE_GAIN_TAG]` |
| **Reflective Sword** / `reflective_sword` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:21) | 2 | `TITAN_CHIP_ABILITIES` | Sword block blocks 100% damage. Blocked damage grants up to +35% DMG. Sword block no longer blocks ANY damage while at max charge. | Stats: `[NewStatModifier("core_gain", 0.15)]`; Tags: `[RONIN_CORE_GAIN_TAG]` |
| **Perfect Technique** / `perfect_sword` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:33) | 2 | `TITAN_CHIP_ABILITIES` | If Sword block blocks damage during it's first 0.35s of usage, you are invulnerable for the duration of the sword block, and reflect projectiles. | Stats: `[NewStatModifier("dmg_taken", 0.17647)]`; Tags: `[RONIN_DMG_RESIST_TAG]` |
| **Quickswap** / `quickswap` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:45) | 3 | `TITAN_CHIP_WEAPON` | Firing your shotgun right after switching to it deals +50% damage. | Stats: `[NewStatModifier("dmg_taken", 0.17647)]`; Tags: `[RONIN_DMG_RESIST_TAG]` |
| **Conductive Sword** / `offensive_daze_hits` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:56) | 2 | `TITAN_CHIP_ABILITIES` | Sword hits while the target has Daze charge your offensives and deal +50% DMG. | Stats: `[NewStatModifier("dmg_taken", 0.17647)]`; Tags: `[RONIN_DMG_RESIST_TAG]` |
| **Overcharged Waves** / `overcharged_arc_wave` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:67) | 2 | `TITAN_CHIP_CORE` | Arc Wave and Phase Dash recharge rapidly when using Sword Core. | Stats: `[NewStatModifier("core_gain", 0.15)]`; Tags: `[RONIN_CORE_GAIN_TAG]` |
| **Conduction** / `conduction` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:78) | 1 | `TITAN_CHIP_ABILITIES` | Arc Wave hits restore Dash Energy. Dashing restores Arc Wave cooldown. | Stats: `[NewStatModifier("dmg_taken", 0.17647)]`; Tags: `[RONIN_DMG_RESIST_TAG]` |
| **Unrelenting Sword** / `sword_core_use` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:89) | 2 | `TITAN_CHIP_CORE` | Less Sword Core duration is consumed while swinging your sword. | Stats: `[NewStatModifier("core_gain", 0.15)]`; Tags: `[RONIN_CORE_GAIN_TAG]` |
| **Overdaze** / `overdaze` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:108) | 2 | `3` | Overload stacks no longer have a cap. Sword Core may consume Overload stacks for +50% DMG. | Stats: `[NewStatModifier("core_gain", 0.15)]`; Tags: `[RONIN_CORE_GAIN_TAG]` |
| **Executioners Meal** / `executioner_meal` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:118) | 3 | `TITAN_CHIP_CHASSIS` | Enemies finished off with a sword hit spawn an additional battery. | Stats: `[NewStatModifier("dmg_taken", 0.17647)]`; Tags: `[RONIN_DMG_RESIST_TAG]` |
| **Daze to All** / `offensive_overload` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:129) | 2 | `TITAN_CHIP_ABILITIES` | When dealing damage with any offensive ability - the target is inflicted Daze. This can trigger every 10s. | Stats: `[NewStatModifier("core_gain", 0.15)]`; Tags: `[RONIN_CORE_GAIN_TAG]` |
| **Dazed and Slayed** / `daze_dmg` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:140) | 2 | `TITAN_CHIP_UTILITY` | Dazed enemies take +35% DMG from all sources. | Stats: `[NewStatModifier("core_gain", 0.15)]`; Tags: `[RONIN_CORE_GAIN_TAG]` |
| **Phase Ammo** / `phase_ammo` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:151) | 1 | `TITAN_CHIP_ABILITIES` | Phase Dash reloads all weapons, and grants 2 Overload charges. | Stats: `[NewStatModifier("dmg_taken", 0.17647)]`; Tags: `[RONIN_DMG_RESIST_TAG]` |
| **Oath of the Sword** / `love_diviiiiiiiiiiiiiiiiiiiiiiiiiiiides` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/mods/ronin_mods.nut:162) | 1 | `TITAN_CHIP_ABILITIES` | 60% damage resistance while in Sword Core. | Stats: `[NewStatModifier("core_gain", 0.15)]`; Tags: `[RONIN_CORE_GAIN_TAG]` |

## scorch_mods.nut — 12 records

Titan. Default chip: `3`. Default loadout filter: `[ PRIMARY_SCORCH ]`. Chip 3/4 entries move to the first/second loadout chip. Chassis and utility entries keep chip 1/2.

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Offense Canister** / `offense_canister` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/mods/scorch_mods.nut:12) | 2 | `TITAN_CHIP_ABILITIES` | Fire 2 Gas Canisters per use. Your gas canister conentrates it's fire forward. On Gas Canister hit, inflict Burn on yourself, increasing DMG taken by 50%, but granting +50% DMG. | Stats: `[SCORCH_ABILITY_POWER_MODIFIER]`; Tags: `[SCORCH_ABILITY_POWER_TAG]` |
| **Split Fire** / `dash_wall` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/mods/scorch_mods.nut:25) | 2 | `TITAN_CHIP_ABILITIES` | Flame Wall casts 3 walls, and an additional 2 Walls for every 10 Ability Power you have up to a total of 9. | Stats: `[SCORCH_ABILITY_DURATION_MODIFIER]`; Tags: `[SCORCH_ABILITY_DURATION_TAG]` |
| **High Wall** / `high_wall` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/mods/scorch_mods.nut:36) | 1 | `TITAN_CHIP_ABILITIES` | Dashing right before casting Flame Wall grants your fire walls have increased height, increasing their damage by 100%. Additionally, gain +10% Crit Rate against burning enemies. |  |
| **Warm Embrance** / `warmth` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/mods/scorch_mods.nut:45) | 2 | `TITAN_CHIP_UTILITY` | You no longer take self damage from your own fire, but instead gain damage resistance while in it. | Stats: `[SCORCH_ABILITY_DURATION_MODIFIER]`; Tags: `[SCORCH_ABILITY_DURATION_TAG]` |
| **Flamethrower** / `flamethrower` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/mods/scorch_mods.nut:56) | 3 | `TITAN_CHIP_WEAPON` | Your Thermite Launcher transforms into a rapid-fire flamethrower. | Stats: `[SCORCH_ABILITY_POWER_MODIFIER]`; Tags: `[SCORCH_ABILITY_POWER_TAG]` |
| **1+1 SALE** / `buy1get1free` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/mods/scorch_mods.nut:67) | 2 | `TITAN_CHIP_WEAPON` | Your Thermite Launcher fires two projectiles at once. | Stats: `[SCORCH_ABILITY_POWER_MODIFIER]`; Tags: `[SCORCH_ABILITY_POWER_TAG]` |
| **AGAIN!** / `again` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/mods/scorch_mods.nut:78) | 2 | `TITAN_CHIP_CORE` | Killing a Titan up to 15s after hitting it with Flame Core gives you 100% Core charge. For the best experience, scream "AGAIN!" at the top of your lungs every time you use your core. | Stats: `[SCORCH_ABILITY_DURATION_MODIFIER]`; Tags: `[SCORCH_ABILITY_DURATION_TAG]` |
| **The Perfect Dish** / `let_[insert_pronoun_here]_cook` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/mods/scorch_mods.nut:90) | 1 | `TITAN_CHIP_CHASSIS` | Burning Enemies killed by NON-fire damage, spawn a battery. "I'll give you healing, I'll give you everything, just PLEASE start swapping like an individual on crack" -EladNLG | Stats: `[SCORCH_ABILITY_DURATION_MODIFIER]`; Tags: `[SCORCH_ABILITY_DURATION_TAG]` |
| **Photosynthesis** / `gas_recycle` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/mods/scorch_mods.nut:101) | 3 | `TITAN_CHIP_ABILITIES` | Fire hits restore energy for your offensives. This is done at a rate of 3%/sec per fire source. | Stats: `[SCORCH_ABILITY_POWER_MODIFIER]`; Tags: `[SCORCH_ABILITY_POWER_TAG]` |
| **Second Degree Burn** / `second_degree_burn` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/mods/scorch_mods.nut:112) | 2 | `TITAN_CHIP_UTILITY` | Burning enemies spew fire around them on non-fire hit. | Stats: `[SCORCH_ABILITY_DURATION_MODIFIER]`; Tags: `[SCORCH_ABILITY_DURATION_TAG]` |
| **Overburn** / `flame_core_burn_dmg` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/mods/scorch_mods.nut:123) | 2 | `TITAN_CHIP_WEAPON` | Flame Core applies a 200% DMG Taken debuff onto enemies. | Stats: `[SCORCH_ABILITY_POWER_MODIFIER]`; Tags: `[SCORCH_ABILITY_POWER_TAG]` |
| **High Temperature** / `scorch_burn_dmg` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/mods/scorch_mods.nut:134) | 2 | `TITAN_CHIP_WEAPON` | Burn DMG Multiplier +25%. | Stats: `[SCORCH_ABILITY_DURATION_MODIFIER]`; Tags: `[SCORCH_ABILITY_DURATION_TAG]` |

## tone_mods.nut — 15 records

Titan. Default chip: `3`. Default loadout filter: `[PRIMARY_TONE]`. Chip 3/4 entries move to the first/second loadout chip. Chassis and utility entries keep chip 1/2.

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Distributed Armor** / `hacked_battery` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:12) | 2 | `TITAN_CHIP_CHASSIS` | When taking damage, your Hacked Titan(s) will take some of the damage for you. | Tags: `[TONE_BENEFIT_1]` |
| **Routine Exposure** / `routine_exposure` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:22) | 2 | `TITAN_CHIP_ABILITIES` | Sonar Pulse emits 3 additional pulses. Additionally, Hacked Titans emit Sonar Pulses. | Tags: `[TONE_BENEFIT_2]` |
| **Wallock** / `wall_locks` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:32) | 3 | `TITAN_CHIP_ABILITIES` | +400% Particle Wall Max HP. Instantly fire a rocket barrage against enemies that hit your particle wall. This has a 2s cooldown. "Wallock. Wallock. Wallock, Wallock, Wallock, Wallock." | Tags: `[TONE_BENEFIT_1]` |
| **Animal Cruelty** / `you_fucking_bitch` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:43) | 2 | `3` | Friendly fire is enabled against hacked enemies. You cruel, cruel bastard. | Tags: `[TONE_BENEFIT_1]` |
| **Power Lock** / `clone_lockons_offensive` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:52) | 2 | `3` | Offensive abilities apply a mark on hit. Power Shot counts as Weapon DMG, and does not proc this. | Tags: `[TONE_BENEFIT_2]` |
| **Sticky Weapons** / `clone_lockons_primary` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:61) | 2 | `3` | Weapon DMG applies a mark. | Tags: `[TONE_BENEFIT_2]` |
| **Lock-on Generation** / `hit_locks` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:70) | 2 | `3` | Enemies within 20m automatically accumulate 1 Mark every 1s. | Tags: `[TONE_BENEFIT_2]` |
| **Sonar Barrage** / `barrage_cd` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:79) | 2 | `TITAN_CHIP_ABILITIES` | Firing a rocket barrage reduces Sonar Pulse cooldown by 1s. | Tags: `[TONE_BENEFIT_1]` |
| **Salvo Lock** / `salvo_locks` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:89) | 2 | `TITAN_CHIP_CORE` | Salvo Core rockets apply lockons. | Tags: `[TONE_BENEFIT_2]` |
| **Overclock** / `hack_dmg` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:99) | 2 | `3` | Hacked enemies are overclocked, increasing their damage by 50%. | Tags: `[TONE_BENEFIT_2]` |
| **Crit Marks** / `crit_marks` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:108) | 2 | `TITAN_CHIP_WEAPON` | Critical hits from Tone's Primary apply an additional Mark. | Tags: `[TONE_BENEFIT_1]` |
| **Exposed** / `red_sonar` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:118) | 2 | `TITAN_CHIP_ABILITIES` | Enemies take +DMG% while revealed by Sonar Pulse. | Tags: `[TONE_BENEFIT_1]` |
| **40MM RPM** / `40mm_fire_rate` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:132) | 2 | `TITAN_CHIP_WEAPON` | 40MM Fire Rate increased. Scales with Ability Power. | Tags: `[TONE_BENEFIT_2]` |
| **Dual Barrage** / `dual_fire` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:145) | 3 | `3` | When firing a rocket barrage: Your hacked Titan(s) also fires a Rocket Barrage at the same target. The Hacked Titan's rocket barrage base damage is equivalent to 30% of your own. | Tags: `[TONE_BENEFIT_1]` |
| **Sonar Bullets** / `sonar_proc` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/mods/tone_mods.nut:154) | 3 | `3` | Hits have a 10% chance to emit a Sonar Pulse. | Tags: `[TONE_BENEFIT_2]` |

## pilot_chip_1.nut — 8 records

Pilot. Default chip: `1`. 

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Bloodthirst** / `bloodthirst` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_1.nut:6) | 2 | `1` | Dealing Fire damage within 10 meters starts regeneration immediately. |  |
| **Endurance+2** / `endurance_2` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_1.nut:14) | 2 | `1` | +10% Max HP. | Stats: `[NewStatModifier("max_hp", 0.1)]` |
| **Titan Aptitude** / `titan_aptitude` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_1.nut:23) | 2 | `1` | One-Shot protection and 60% damage reduction against titans. |  |
| **Anti-Bullshitinator** / `pilot_long_range_resist` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_1.nut:32) | 2 | `1` | Take reduced damage from faraway targets. |  |
| **Brawler** / `pilot_brawler` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_1.nut:40) | 1 | `1` | Take reduced damage from close targets. |  |
| **SPEED-BASED SHIELD** / `speed_shield` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_1.nut:48) | 3 | `1` | When moving at 50km/h or above, you are invulnerable. |  |
| **Quick Regen** / `quick_regen` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_1.nut:56) | 2 | `1` | Health regeneration rate increased by 100%. | Stats: `[NewStatModifier("regen_rate", 1)]` |
| **Immediate Regen** / `always_regen` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_1.nut:65) | 2 | `1` | Regeneration delay reduced by 50%. Regeneration rate reduced by 25%. | Stats: `[NewStatModifier("regen_rate", -0.25), NewStatModifier("regen_delay", 1)]` |

## pilot_chip_2.nut — 13 records

Pilot. Default chip: `2`. 

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Treasure Chests** / `treasure_chests` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_2.nut:7) | 2 | `2` | Gain 50$ when opening chests or shops for the first time. |  |
| **Tacticool** / `tactical_cd` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_2.nut:15) | 2 | `2` | Kills restore tactical energy. |  |
| **Shiny Boots** / `ground_friction` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_2.nut:23) | 2 | `2` | Ground friction reduced by 30%. |  |
| **Anti-friction Jumpkit** / `wall_friction` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_2.nut:31) | 2 | `2` | Wall friction reduced by 30%. |  |
| **Moonboots** / `moonboots` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_2.nut:39) | 2 | `2` | Gravity reduced by 25%. |  |
| **2Much4ZBlock** / `bhopper` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_2.nut:47) | 3 | `2` | +300% air acceleration. |  |
| **Triple Jump** / `triplejump` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_2.nut:55) | 2 | `2` | You can double jump twice. |  |
| **Double Dash** / `double_dash` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_2.nut:63) | 1 | `2` | You can dash twice. |  |
| **Speed Is Cash** / `70kmh` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_2.nut:71) | 1 | `2` | Going above 70kmh grants you 5$ per second!!!! Tip: hit yourself with laser |  |
| **MRVN Robber** / `morality` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_2.nut:79) | 1 | `2` | MRVN kills as a pilot reward triple the cash. |  |
| **Dash Recovery** / `dash_recovery` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_2.nut:87) | 1 | `2` | Dash cooldown reduced by 25%. |  |
| **Killer Dash** / `dash_on_kill` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_2.nut:95) | 1 | `2` | Restore a dash on kill. |  |
| **X-Ray** / `xray` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_2.nut:103) | 1 | `2` | See nearby chests through walls. not all of them may be reachable! activate your brain! |  |

## pilot_chip_3.nut — 19 records

Pilot. Default chip: `3`. 

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Pistol+** / `pistol_plus` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:6) | 2 | `3` | +30% Base Pistol DMG. Pistol Range increased. |  |
| **Shotgun+** / `shotgun_plus` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:14) | 2 | `3` | +20% Base Shotgun DMG. Shotgun Range increased. |  |
| **SMG+** / `smg_plus` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:22) | 2 | `3` | +20% Base SMG DMG. SMG Range increased. |  |
| **Assault Rifle+** / `ar_plus` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:31) | 2 | `3` | +20% Base Assault Rifle DMG. AR Spread & Recoil decreased. |  |
| **Machine Gun+** / `lmg_plus` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:39) | 2 | `3` | +20% Base Machine Gun DMG. LMG Mag Size increased. |  |
| **All-Sniper Style** / `snipers_dream` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:47) | 3 | `3` | For Snipers ONLY: -80% Hipfire Spread Zoom reduced by 25% +33% Fire Rate -25% Reload Time Instant Zoom In/Out +50% Titan Damage |  |
| **Ranger** / `ranger` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:61) | 2 | `3` | Hipfire spread decreased and range increased for all weapons. Overall recoil reduced. |  |
| **Loader** / `loader` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:69) | 2 | `3` | Reload time slightly decreased for all weapons. |  |
| **Extended Mag** / `mag_size_pilot` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:77) | 2 | `3` | +5 Mag Size for weapons that match your grenade type. |  |
| **Blood Mag** / `mag_size_inf` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:85) | 2 | `3` | +1 Mag Size per kill. Resets between levels. |  |
| **Impending Impact** / `physical_gain` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:93) | 2 | `3` | Physical kills make your next hit a guranteed headshot. |  |
| **Energy Recycler** / `energy_gain` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:101) | 2 | `3` | Energy kills restore ammo. |  |
| **Mending Death** / `fire_gain` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:109) | 2 | `3` | Fire kills heal you for a small amount. |  |
| **Headshot Booster** / `headshot_booster` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:117) | 2 | `3` | Hitting a headshot heals you and grants that headshot a +50% damage bonus. |  |
| **Inner Molotov** / `fire_spread` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:125) | 2 | `3` | Fire kills apply damage over time to nearby enemies. |  |
| **Explosive Energy** / `energy_spread` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:133) | 2 | `3` | Energy kills spread damage to nearby enemies. |  |
| **Bounty Collector** / `physical_spread` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:141) | 2 | `3` | Physical kills grant additional cash. |  |
| **Random Crits** / `random_headshot` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:149) | 2 | `3` | All hits have a 50% chance to become a headshot. |  |
| **Act of Physics** / `force_dmg` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_3.nut:157) | 2 | `3` | Movement tools gain increased damage against enemies. |  |

## pilot_chip_4.nut — 11 records

Pilot. Default chip: `4`. 

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Stealth++** / `uninterruptable_cloak` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_4.nut:6) | 2 | `4` | Cloak isn't interrupted from weapon fire. -50% Cloak duration. |  |
| **Backstab** / `cloak_damage` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_4.nut:14) | 1 | `4` | Damage dealt while cloaked is increased. |  |
| **Nades from the Dark** / `cloak_nades` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_4.nut:22) | 1 | `4` | Grenades restore faster when your Tactical is active. |  |
| **Ender Pearls** / `ender_pearl` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_4.nut:30) | 3 | `4` | Ordnances teleport you to them when they expire. Firestars teleport when they end. All other grenades teleport when they detonate. Grenades must hit a valid surface to teleport. You may get crushed, softlocked, and/or end up in very weird situations. I take no responsibility! | Secret; excluded from normal unlock pool |
| **Big Boom** / `big_boom` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_4.nut:42) | 1 | `4` | Grenade blast radius increased by 25%. |  |
| **Inexistence** / `cloak_infinite` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_4.nut:50) | 2 | `4` | +150% Tactical duration... but tacticals end when you take damage. |  |
| **SpeedCloak** / `cloak_speed` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_4.nut:58) | 2 | `4` | +40% speed while in cloak. |  |
| **Pain to Gain** / `pain_to_gain` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_4.nut:66) | 2 | `4` | Damage that matches your Grenade's damage type restores grenade cooldown. |  |
| **Explosive Beginning** / `explosive_start` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_4.nut:74) | 2 | `4` | Throwing a grenade grants weapons that match it's damage type +30% DMG. |  |
| **Explosive End** / `explosive_end` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_4.nut:82) | 2 | `4` | On hit: Gain +1% Grenade DMG. Stacks. All stacks end 1s after the next grenade hit. |  |
| **MultiStar** / `multi_star` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/pilot_chip_4.nut:90) | 2 | `4` | Throw 3 stars at once for each use of Gravity or Fire Star. |  |

## titan_chip_1.nut — 13 records

Titan. Default chip: `1`. 

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Extra Shield** / `max_shield` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_1.nut:6) | 3 | `1` | Max shields increased by 50%. This is multiplicative. |  |
| **Armor+2** / `armor_2` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_1.nut:14) | 2 | `1` | -10% DMG Taken. | Stats: `[NewStatModifier("dmg_taken", 0.11111)]` |
| **Jumpstart** / `lifesteal` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_1.nut:23) | 3 | `1` | On hit: Start shield regeneration immediately. |  |
| **Anti-Bullshitinator** / `titan_long_range_resist` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_1.nut:31) | 2 | `1` | Reduce damage taken by 25% from faraway targets. |  |
| **Offensive Restoration** / `battery_core` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_1.nut:39) | 2 | `1` | Gain 15% Core when you pick up a battery. |  |
| **Superior Restoration** / `battery_shield` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_1.nut:47) | 2 | `1` | Gain 500 Shields when you pick up a battery. |  |
| **Brawler** / `titan_brawler` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_1.nut:55) | 1 | `1` | Reduce damage taken by 33% from close targets. |  |
| **Sliding With Style** / `titan_slide` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_1.nut:63) | 1 | `1` | BT gains +25% Dash Speed and can now Slide. BT is Invulnerable while sliding. |  |
| **Healing++** / `battery_heals` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_1.nut:72) | 2 | `1` | Healing from batteries increased by 35%. This is multiplicative. |  |
| **Shield Defensive** / `shield_core` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_1.nut:80) | 1 | `1` | On Defensive use: Start shield regeneration immediately. |  |
| **???'s Time Machine** / `checkpoint` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_1.nut:88) | 3 | `1` | The next death will ALWAYS load a checkpoint. Once consumed, this mod cannot be swapped, -15% Base DMG and no more checkpoints for this run. AT ALL. This mod may be used multiple times. |  |
| **Consumed Time Machine** / `checkpoint_used` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_1.nut:97) | 3 | `1` | YOU AVOIDED DEATH ALREADY. NOW BEAR THE COST. Your next death loses the run REGARDLESS OF THE REASON. | Hidden penalty record |
| **>:(** / `checkpoint_used_2` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_1.nut:107) | 99 | `1` | YOU THINK THIS IS FUNNY? THAT YOU HIDE YOUR PROBLEMS BENEATH THE RUG? FUCK YOU. ALL Heatmodifiers at maximum now. | Hidden penalty record |

## titan_chip_2.nut — 7 records

Titan. Default chip: `2`. 

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Weapon Holster** / `titan_holster` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_2.nut:8) | 2 | `2` | Titan primary weapons regenerate ammo while unequipped. |  |
| **Tick-Tock O'Clock** / `tick_spawner` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_2.nut:36) | 2 | `2` | Killing an enemy Titan or Reaper spawns ticks. These ticks deal heavily increased damage to enemies and are invulnerable to enemy projectiles. |  |
| **Titan Leg Day** / `titan_move_speed` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_2.nut:57) | 1 | `2` | Base movement speed increased by 20%. |  |
| **Ricochet** / `shock_bullets` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_2.nut:65) | 2 | `2` | On hitting a Titan: 20% chance to cause another Titan within 20m to take a hit for 30% of the damage. |  |
| **Offensive Theft** / `offensive_charge` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_2.nut:73) | 2 | `2` | Titan Kills restore an offensive charge for both loadouts. | Tags: `[EXTRA_OFFENSIVE_CHARGE]` |
| **Crit Exchange** / `puncture_crit_dmg` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_2.nut:82) | 3 | `TITAN_CHIP_UTILITY` | +100% Crit Rate. The lower your original Crit Rate, the lower your Crit DMG. |  |
| **Shield Breaching Rounds** / `anti_shield` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_2.nut:91) | 1 | `TITAN_CHIP_UTILITY` | +400% DMG against non-combatants (e.g. Particle Walls, Laser Pylons, etc.). Weapon rounds drain Vortex Shields. |  |

## titan_chip_3.nut — 4 records

Titan. Default chip: `2`. 

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Ammo++** / `bonus_mag` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_3.nut:6) | 2 | `2` | Mag size increased for all weapons. | Stats: `[NewStatModifier("mag_size_titan", value / 100.0)]` |
| **Overcrit** / `weapon_crit` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_3.nut:22) | 2 | `2` | On hit, increase Crit Rate by 1% for 3s. Stacks infinitely, BUT stacks do not refresh. |  |
| **Crit Gurantee** / `weapon_crit_cd` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_3.nut:30) | 1 | `2` | If an enemy has not taken damage for 1s, the next hit is a guranteed Crit. |  |
| **Fast Loader** / `weapon_load` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_3.nut:38) | 2 | `2` | Reload Speed increased. | Stats: `[NewStatModifier("reload_speed_titan", value / 100.0)]` |

## titan_chip_4.nut — 8 records

Titan. Default chip: `2`. 

| Mod / ID | Energy | Chip setting | Declared effect | Extra stats / flags |
| --- | ---: | --- | --- | --- |
| **Frost Walker** / `frost_walker` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_4.nut:6) | 2 | `2` | While sprinting, ability cooldowns reduced by 35%. |  |
| **Parry** / `titan_parry` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_4.nut:14) | 2 | `2` | Using a defensive ability restores energy for your offensives. |  |
| **Counter** / `titan_counter` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_4.nut:22) | 2 | `2` | Using an offensive ability restores energy for your defensives. |  |
| **Offensive Accelerator** / `offensive_cd` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_4.nut:30) | 2 | `2` | Cooldown reduced for offensive abilities. |  |
| **Duration Extender** / `ability_duration` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_4.nut:45) | 2 | `2` | Duration extended for all abilities. | Stats: `[NewStatModifier("ability_duration", 0.36)]` |
| **Empowerment** / `ability_power` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_4.nut:60) | 3 | `2` | Ability Power increased. | Stats: `[NewStatModifier("ability_power", 20)]` |
| **Utility Accelerator** / `utility_cd` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_4.nut:75) | 2 | `2` | Cooldown reduced for utility abilities. |  |
| **Defensive Accelerator** / `defensive_cd` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/titan_chip_4.nut:90) | 2 | `2` | Cooldown reduced for defensive abilities. |  |

## Weapon and grenade perks — 28 records

Values are declaration units. Weapon stat perks use fractions; datacore values usually use percentage points or seconds. Their final application depends on the handler.

| Name / ID | Slot / tier | Base | Per level or rarity | Declared effect | Weapon filter |
| --- | --- | ---: | ---: | --- | --- |
| **reload_time** / `reload_time` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:14) | `PERK_SLOT_STAT` | 0.15 | 0.1 | -%.0f%% Reload Time. | `all permitted by generator` |
| **mag_size** / `mag_size` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:29) | `PERK_SLOT_STAT` | 0.2 | 0.1 | +%.0f%% Mag Size. | `all permitted by generator` |
| **viewkick** / `viewkick` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:43) | `PERK_SLOT_STAT` | 0.25 | 0.1 | -%.0f%% Recoil. | `all permitted by generator` |
| **hipfire_spread** / `hipfire_spread` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:63) | `PERK_SLOT_STAT` | 0.25 | 0.15 | -%.0f%% Hipfire Spread. | `spreadWeapons` |
| **range** / `range` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:82) | `PERK_SLOT_STAT` | 0.2 | 0.1 | +%.0f%% Range/Blast Radius. | `ROGUELIKE_PILOT_WEAPONS` |
| **velocity** / `velocity` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:102) | `PERK_SLOT_STAT` | 0.4 | 0.2 | +%.0f%% Projectile Velocity. | `projectileWeapons` |
| **titan_dmg** / `titan_dmg` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:118) | `PERK_SLOT_STAT` | 0.1 | 0.05 | +%.0f%% Titan DMG. | `all permitted by generator` |
| **handling** / `handling` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:135) | `PERK_SLOT_STAT` | 0.25 | 0.15 | -%.0f%% Swap and ADS in/out Time. | `all permitted by generator` |
| **Explosive Contents** / `explode_kill` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:158) | `PERK_SLOT_PERK` | 0 | 0 | Enemies explode on kill. | `all permitted by generator` |
| **Heal Clip** / `heal_clip` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:164) | `PERK_SLOT_PERK` | 0 | 0 | Rapidly killing enemies heals you. | `all permitted by generator` |
| **Deal with Death** / `kill_self_dmg` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:170) | `PERK_SLOT_PERK` | 0 | 0 | Enemy kills grant a stacking damage reduction buff. | `ROGUELIKE_MOVEMENT_TOOLS` |
| **Debt Collector** / `cash_bonus` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:177) | `PERK_SLOT_PERK` | 0 | 0 | Enemy kills grant additional cash. | `all permitted by generator` |
| **Sidearm** / `load_other_weapon_on_kill` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:183) | `PERK_SLOT_INHERIT` | 0 | 0 | On kill, reload your other weapon. | `["mp_weapon_autopistol", "mp_weapon_wingman", "mp_weapon_wingman_n", "mp_weapon_semipistol", "mp_weapon_shotgun_pistol"]` |
| **Rush** / `rush` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:190) | `PERK_SLOT_PERK` | 0 | 0 | Kills with this weapon grant +40% movement speed for 8s. | `all permitted by generator` |
| **Patience** / `patience` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:196) | `PERK_SLOT_PERK` | 0 | 0 | Waiting before firing this weapon increases damage. Includes self-damage! Resets when holstered or reloaded. | `all permitted by generator` |
| **Regen Ammo** / `regen_ammo` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:208) | `PERK_SLOT_PERK` | 0 | 0 | This weapon regenerates ammo when not firing, as long as its not empty. | `all permitted by generator` |
| **Choke** / `eva_choke` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:222) | `PERK_SLOT_PERK` | 0 | 0 | Spread +100%, Range +50%. | `["mp_weapon_shotgun"]` |
| **Gamblok** / `star_burst` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:241) | `PERK_SLOT_PERK` | 0 | 0 | +25% DMG. Fires a random amount of shots each burst. | `["mp_weapon_hemlok"]` |
| **Super Shotgun** / `doom_shotgun` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:259) | `PERK_SLOT_PERK` | 0 | 0 | +100% DMG, Reloads after every shot. No self-damage, no shotgun launching. | `["mp_weapon_mastiff"]` |
| **Turbocharger** / `turbocharger` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:280) | `PERK_SLOT_PERK` | 0 | 0 | Fire rate speeds up much quicker. | `["mp_weapon_esaw"]` |
| **Double-Double Take** / `quintuple_take` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:295) | `PERK_SLOT_PERK` | 0 | 0 | Fires double the projectiles, in bursts of two. -25% DMG per projectile | `["mp_weapon_doubletake"]` |
| **Infinite Overheat** / `w-star` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:312) | `PERK_SLOT_PERK` | 0 | 0 | Instead of overheating, the L-star deals damage to you. | `["mp_weapon_lstar"]` |
| **Firestar Rifle** / `firestar-launcher` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:332) | `PERK_SLOT_PERK` | 0 | 0 | Launches firestars as projectiles. | `["mp_weapon_sniper"]` |
| **Glock Switch** / `glock-switch` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:351) | `PERK_SLOT_PERK` | 0 | 0 | Full Auto. | `["mp_weapon_semipistol"]` |
| **Extra Charge** / `extra_charge` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:372) | `PERK_SLOT_GRENADE` | 0 | 0 | +1 Charge. | `all permitted by generator` |
| **Cooldown++** / `extra_cd` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:384) | `PERK_SLOT_GRENADE` | 0 | 0 | -25% cooldown. | `all permitted by generator` |
| **Impact Frag** / `impact_nade` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:396) | `PERK_SLOT_GRENADE` | 0 | 0 | Detonates on impact. -50% DMG. | `["mp_weapon_frag_grenade"]` |
| **Concussive** / `blast_nade` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:410) | `PERK_SLOT_GRENADE` | 0 | 0 | -50% DMG, +25% knockback. | `["mp_weapon_frag_grenade", "mp_weapon_satchel"]` |

## Datacore perks — 16 records

Values are declaration units. Weapon stat perks use fractions; datacore values usually use percentage points or seconds. Their final application depends on the handler.

| Name / ID | Slot / tier | Base | Per level or rarity | Declared effect | Weapon filter |
| --- | --- | ---: | ---: | --- | --- |
| **Sharp** / `weapon_dmg` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:7) | `1` | 15.0 | 5.0 | +%.0f%% Weapon DMG. | `all permitted by generator` |
| **Cooled** / `ability_cd` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:15) | `1` | 15.0 | 5.0 | -%.0f%% ability cooldowns. | `all permitted by generator` |
| **Ableist** / `ability_dmg` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:23) | `1` | 15.0 | 5.0 | +%.0f%% Ability DMG. | `all permitted by generator` |
| **Encorical** / `core_dmg` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:31) | `1` | 18.0 | 6.0 | +%.0f%% Core DMG. | `all permitted by generator` |
| **Polarized** / `polarity` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:40) | `2` | 15.0 | 5.0 | Gain a stack of Polarity every hit. When you reach 10 stacks, swap Polarity. Blue polarity reduces damage taken by %.0f%%. Red polarity grants +%.0f%% DMG. | `all permitted by generator` |
| **Batterized** / `tanky` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:48) | `2` | 20.0 | 5.0 | Picking up batteries grants +25%% DMG for %.0fs. Stacks, but each stack is calculated separately. | `all permitted by generator` |
| **Divided** / `swap` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:56) | `2` | 40.0 | 5.0 | Swapping loadouts grants +%.0f%% DMG for 6s. | `all permitted by generator` |
| **Shielded** / `shield` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:64) | `2` | 0 | 0 | Shield regeneration delay reduced by 100%%. Shield regeneration rate reduced by 50%%. | `all permitted by generator` |
| **Malware-Contaminated** / `unlocalized` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:71) | `3` | 30.0 | 10.0 | +%.0f%% DMG. :) | `all permitted by generator` |
| **Dashing** / `dash+` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:79) | `3` | 50.0 | 5.0 | Dashing grants +%.0f%% DMG for 3s. | `all permitted by generator` |
| **Offended** / `offended` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:87) | `3` | 35.0 | 5.0 | +%.0f%% Offensive Ability DMG. | `all permitted by generator` |
| **Trigger-Happy** / `gun` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:95) | `3` | 50.0 | 10.0 | +%.0f%% Weapon DMG. +25%% Ability Cooldowns. | `all permitted by generator` |
| **Fractured** / `damage_cap` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:104) | `4` | 100.0 | 25.0 | +%.0f%% DMG, but you can only deal up to 1000 DMG per hit. | `all permitted by generator` |
| **Gambler** / `gambling` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:112) | `4` | 150.0 | 30.0 | Crit Rate is capped at 50%%, but Crit DMG increases by %.0f%%. | `all permitted by generator` |
| **Risky** / `damage_min` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:120) | `4` | 100.0 | 25.0 | Non-critical hits do 0 damage. +%.0f%% Crit DMG. | `all permitted by generator` |
| **Backed-Up** / `second_wind` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/datacore_perks.nut:128) | `4` | 90.0 | -10.0 | Titan kills while doomed undoom you. Battery healing reduced by %.0f%%. | `all permitted by generator` |


## Run modifiers — 15 registered records

Defaults are option indices, starting at zero. Positive Heat uses the first-step cost plus the repeat-step cost. Negative Heat is multiplied by steps below default. Options below have display color codes removed. Projectile Speed and Vanilla Movement have no normal setup panel.

| Modifier | Options in order | Default index | First harder step | Further step | Per easier step |
| --- | --- | ---: | ---: | ---: | ---: |
| **Route** / `the_long_way` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:6) | Normal; Long; Stupidly Long | 0 | 1 | 1 | 0 |
| **DMG Taken** / `pain` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:14) | -20%; +0%; +25%; +50%; +75%; +100% | 1 | 1 | 3 | -15 |
| **Segment Loss** / `titan_health` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:24) | 0; 1 | 0 | 5 | 0 | 0 |
| **Pilot Walk Speed** / `unwalkable` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:31) | 0%; -15%; -30% | 0 | 2 | 2 | 0 |
| **Enemy Core CD** / `core_gain` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:39) | 0%; -99% | 0 | 4 | 0 | 0 |
| **Enemy Defensive CD** / `defense` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:47) | -0%; -50%; -75%; -99% | 0 | 2 | 2 | 0 |
| **Enemy Base HP** / `enemy_hp` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:55) | +0; +33%; +66%; +100% | 0 | 2 | 3 | 0 |
| **Cash Gained** / `cash_gain` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:63) | +25%; +0%; -15%; -30%; -50% | 1 | 2 | 3 | -15 |
| **Enemy Projectile Spd** / `proj_speed` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:73) | +0%; +50%; +100% | 0 | 2 | 1 | 0 |
| **Elite Enemies** / `elite_freq` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:81) | NORMAL; MORE; WAY MORE; WAY MORE!; WAY MORE!! | 0 | 3 | 2 | 0 |
| **Vanilla Movement** / `vanilla_movement` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:89) | NO; YES | 0 | 0 | 0 | 0 |
| **Speedrun Mode** / `speedrun` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:97) | NO; YES | 0 | 0 | 0 | 0 |
| **Checkpoints** / `checkpoints` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:105) | DEFAULT; NEVER | 0 | 10 | 0 | -100 |
| **Battery Healing** / `battery_healing` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:117) | 1200; 1000; 800; 600; 400 | 2 | 5 | 5 | -10 |
| **Loadout Rerolls** / `rerolls` [source](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:127) | 2; 1; 0 | 1 | 2 | 0 | -15 |
