# R2Roguelike code breakdown

Reviewed **2026-10-31**. Scope: `D:/Games/Titanfall2/R2Roguelike`,
`RoguelikeLauncher.exe`, and `Roguelike.dll`. This is the campaign roguelike,
separate from Frontier Defense Expanded.

This is a static source review. No game was launched, no save was opened or
changed, and no gameplay files were edited. The launcher and DLL were inspected
for file metadata and embedded strings; their native code was not decompiled.
Values below describe the local source, subject to the loading issues described
later. They are not measured in-game results.

The separate [declaration catalog](D:/Games/Titanfall2/docs/research/R2Roguelike-Catalog.md)
lists every named chip mod, weapon/grenade perk, and datacore perk found in the
registration code, with source links. Its descriptions are declarations; this
report explains the handler checks and important differences.

## What the game is built around

This mod turns the campaign into a run with random equipment, permanent loadout
unlocks, a money economy, rising enemy strength, and optional difficulty modifiers.
The main build choice is **two complete Titan kits on BT**, supported by separate
Pilot equipment. Switching weapons changes the active Titan abilities.

The strongest design feature is interaction between kits. Expedition can reset
both kits' cooldowns. Ronin generates enhanced shots for either primary. Scorch
makes enemies take more damage. Ion turns a prepared target into a large burst
hit. Tone makes rapid hits and other abilities generate extra rocket attacks.
Archon turns shields into a resource for attacks.

| Source content | Count | Meaning |
| --- | ---: | --- |
| Directories with `mod.json` | 18 | Several are framework or UI modules rather than separate features. |
| Squirrel source files | 234 | 172 `.nut` and 62 `.gnut` files, including campaign overrides and copies. |
| Titan kit declarations | 9 with Brute enabled | Eight in the main registry, including conditional Brute; Archon registers through a callback. |
| Chip-mod declarations | 203 | 51 Pilot, 32 general Titan, 120 in Titan-specific source files. Includes hidden and secret records. |
| Weapon/grenade perk declarations | 28 | Eight stat perks, other weapon perks, and four grenade perks. |
| Datacore perks | 16 | One perk rolls on each datacore. |
| Equipment chip stats | 25 | 12 Titan and 13 Pilot stats; UI headers are excluded. |
| Run modifiers | 15 registered | 13 appear in the normal setup menu. |

These are source counts, not a verified count of loaded features. Brute is gated
by `BRUTE_ENABLED`. The metadata conflicts below also prevent a firm conclusion
about the effective runtime registry without a startup check.

## Launcher and code structure

The launcher identifies itself as **Northstar Launcher / DEV** in its Windows
version metadata. Its embedded strings name `R2Roguelike` as its default profile,
support `-profile=`, reference `Roguelike.dll`, and name `InitialiseRoguelike`.
The DLL also names the Roguelike profile, mod configuration, and save-data paths.
This supports treating these files as the entry point and runtime for this folder.
It does not establish an exact release version or prove that it starts correctly.

`R2Roguelike/packages` was empty at review time. The loose mods are therefore the
available source for this analysis; the folder also contains packed asset files.

| Module group | Responsibility |
| --- | --- |
| `Roguelike.Loot` | New runs, run data, money, random items, chests, shops, run backups. |
| `Roguelike.Upgrades` | Stat and mod registry, chip rules, datacores, modifiers, elite enemies, shared combat effects. |
| `Roguelike.Inventory` | Equipment UI, chip budgets, equipping, upgrading, dismantling, sending the build to gameplay. |
| `Roguelike.ModdingUtils` | Dynamic weapon stats, kit switching, status effects, damage pipeline, native helper calls. |
| `EladNLG.ModWeaponTest` | Despite the name, this contains major player and NPC weapon-balance logic. |
| Eight `Roguelike.*` Titan folders | Expedition, Tone, Scorch, Brute, Ion, Ronin, Northstar, Legion. |
| `Moblin.Archon` | Extra Titan kit, its shield system, Shock, and 12 mod declarations. |
| `Roguelike.BaseGameOverrides` / `Roguelike.S2SMod` | Campaign changes, health, death rules, equipment, enemy behavior, and set pieces. |
| `Roguelike.UI` / `Roguelike.DamageNumbers` | Run setup, ranks, end screens, timer, status display, health bars, damage numbers. |

Build data lives mainly in UI-side `runData`. Equipment, perks and stats are sent
through convars such as `player_mods`, `player_stats`, and `player_weapons`.
Gameplay reads these and refreshes the player. The code explicitly describes this
as a single-player design. It is not evidence of working co-op or LAN support.

Main sources: [run manager](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Loot/mod/scripts/vscripts/run_manager.nut:147),
[registry](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/ui_mods.nut:208),
[gameplay inventory](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Inventory/mod/scripts/vscripts/_inventory.nut:142).

## Run progression and rewards

1. Choose a starting Titan kit, difficulty, route, optional modifiers, and optionally a seed.
2. A new run resets money, inventory, run mods and equipment. Permanent loadout unlocks remain.
3. Start with eight Common chips, a Common datacore, a random Pilot primary,
   a random movement weapon, and a Common frag grenade. The run unlocks four
   Titan mods and four Pilot mods, in addition to default entries.
4. Find chests and shop consoles while completing campaign sections.
5. At the end of `sp_boomtown_start`, choose a second Titan kit from two random offers.
6. Section results grant money for the kill-score rank and new mods for the time rank.
7. Enemy strength rises as sections are completed. Ordinary loot rarity rises too.
8. Most combat deaths end the run. Selected environmental deaths can reload a
   checkpoint under the default rules.

The routes use campaign maps rather than generated levels. Normal starts at
`sp_sewers1` (Blood and Rust). Both longer routes start at `sp_crashsite`, start
point 7. Route logic skips or includes parts of Into the Abyss, Effect and Cause,
and The Beacon. The longest route keeps more campaign sections. This is a fixed
campaign route with random loot and encounters, rather than a random map graph.

The second-kit offers normally have **one shared reroll**, or two/zero with the
reroll modifier. They exclude the current kit. Most locked kits can appear as
second-kit offers; Archon is explicitly excluded until permanently unlocked.

The seed controls much of item and placement generation. It does **not** make
every result deterministic: chip-slot order uses `.randomize()`, weapon bonus-stat
selection uses `.getrandom()`, and combat includes ordinary random rolls.

Sources: [new run](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Loot/mod/scripts/vscripts/run_manager.nut:147),
[route and section rewards](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.UI/mod/scripts/vscripts/ui/menu_level_end.nut:69),
[second-kit choice](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.UI/mod/scripts/vscripts/ui/menu_limited_loadout_choice.nut:158).

### Cash and score

The section's displayed kill count is a **weighted score**, not a raw body count.
The normal credited rewards are:

| Enemy | Cash | Section kill-score points |
| --- | ---: | ---: |
| Titan | 50 | 25 |
| Reaper | 25 | 10 |
| Other counted small enemy / MRVN | 10 | 2 |

These rewards depend on the death-credit path. Other effects can add cash.
Treasure Chests adds 50 on first use of a chest or shop; Speed Is Cash adds 5 per
second while a Pilot exceeds the handler's speed threshold. Cash-gain modifiers
also apply through `Roguelike_AddMoney`, including to dismantling proceeds.

For the section just completed, let `n` be the new completed-section count:

| Rank | Kill-score payout | Time reward |
| --- | --- | --- |
| S | `300 + 75*n` | Two Titan mods and two Pilot mods |
| A | `200 + 50*n` | One Titan mod and one Pilot mod |
| B | `120 + 30*n` | No mods |

Ranks are separate: slow thorough clearing may give good money but fewer mod
unlocks. For example, Blood and Rust uses kill-score thresholds 350/250 and time
thresholds 720/1080 seconds for S/A. The run-end screen also tracks damage by
Pilot, Titan, and each kit, plus kills, obtained items, unlocked mods and chests.
Its score is a result-screen calculation, not spendable currency.

Sources: [kill rewards](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/mod/scripts/vscripts/sp/_sp_difficulty.gnut:90),
[rank thresholds](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.UI/mod/scripts/vscripts/sh_ranking.nut:3),
[end score](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.UI/mod/scripts/vscripts/ui/menu_run_end.nut:60).

### Chests, shops and item prices

The placement routine targets 120 chest/shop locations on a normal map. Overrides
are Blood and Rust 180, The Ark 75, Beacon 90, and Crashsite 90. Each candidate has
a 15% shop roll, but failed placement checks can affect the final mix. Locations
use floor traces, human navigation and hazard rejection. A location passing these
checks is not guaranteed to be reachable in the current campaign section.

A normal chest gives one item, with a 10% chance of a second. Each item rolls:

| Item | Chance |
| --- | ---: |
| Armor chip | 70% |
| Pilot weapon | 10% |
| Grenade | 10% |
| Titan datacore | 10% |

The shop generation code offers **one locked Titan mod and five random items**.
The registered mod reroll bookkeeping exists, but its visible button callback is
empty and the seed used to generate the offers does not use that reroll count.
This is not a confirmed working shop-reroll feature.

For rarity index `r` and current item upgrade level `L`:

- Equipment purchase: `100 + 100*r`.
- Titan-mod unlock purchase: `300 + 50*completedSections`.
- Item upgrade: `100 + 50*L + 50*r`.
- Chip promotion after level 3: 200, provided a higher-rarity item has been obtained.
- Dismantling: one quarter of `moneyInvested`, then the cash-gain modifier.

A generated item starts with investment value `80 + 20*r`. Paid upgrades increase
this value. The purchase handler does not replace it with the item's full shop
purchase price, so dismantling is not simply 25% of all cash spent buying it.

Sources: [chest placement](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Loot/mod/scripts/vscripts/_chests.nut:135),
[loot rolls](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Loot/mod/scripts/vscripts/run_manager.nut:444),
[shop](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.UI/mod/scripts/vscripts/ui/menu_roguelike_shop.nut:125),
[prices](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/upgrade_formulas.nut:18).

## Equipment chips, mod slots and stats

There are four equipped chips per side. Pilot slots cover defense, movement and
utility, weapons, and tactical/grenade effects. Titan chip 1 contains chassis
mods; chip 2 contains general utility, weapon and ability mods. Titan chips 3 and
4 hold mods tied to the first and second selected kit.

The source filenames `titan_chip_3.nut` and `titan_chip_4.nut` are misleading:
both factories actually assign their general mods to **chip 2**. Kit-specific
chassis/utility mods keep chip 1/2, while kit-specific weapon/core/ability mods
move to the appropriate kit's chip 3/4.

Each chip rolls **three different stats** from its side's stat pool. These are
independent of its mod category. For rarity `r`:

```text
Stat units per rolled stat = 3 + r + (level >= 1) + (level >= 3)
Chip energy               = 2 + r + (level >= 1) + (level >= 3)
Mod slots                 = 1 + (r >= 2) + (r >= 4) + (level >= 2)
```

Every mod has an energy cost, usually 1–3. Energy is a build budget on each chip,
not a combat resource. A mod must be unlocked, compatible, within budget, and in
an available slot. The normal UI rejects duplicates within the same chip.

| Rarity | Index | Stat units, level 0 / 3 | Energy, level 0 / 3 | Slots, level 0 / 3 |
| --- | ---: | --- | --- | --- |
| Common | 0 | 3 / 5 | 2 / 4 | 1 / 2 |
| Uncommon | 1 | 4 / 6 | 3 / 5 | 1 / 2 |
| Rare | 2 | 5 / 7 | 4 / 6 | 2 / 3 |
| Epic | 3 | 6 / 8 | 5 / 7 | 2 / 3 |
| Legendary | 4 | 7 / 9 | 6 / 8 | 3 / 4 |
| Mythic | 5 | 8 / 10 | 7 / 9 | 3 / 4 |
| Stellar | 6 | 9 / 11 | 8 / 10 | 3 / 4 |
| Radiant | 7 | 10 / 12 | 9 / 11 | 3 / 4 |

Loot rarity is roughly one tier per two completed sections: `floor(n/2)`, with a
50% chance of the next tier when `n` is odd, capped at Radiant. Non-shop chip drops
cycle through a shuffled eight-slot order. This reduces the chance of repeatedly
getting the same chip slot, but it is not a guarantee of a useful stat roll.

Promotion raises rarity by one and resets level to zero. For example, Common
level 3 has five stat units and four energy, but Uncommon level 0 has four units
and three energy. **Promotion can temporarily weaken a chip and remove mods that
no longer fit.** Higher rarity becomes better again as the chip is upgraded.

Sources: [chip formulas](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Loot/mod/scripts/vscripts/ui_armor_chip.nut:23),
[slot unlocks](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/ui_mods.nut:813),
[upgrade action](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Inventory/mod/scripts/vscripts/ui/menu_inventory.nut:1136).

### Titan stat values

These bases are before equipped chip rolls, datacore adjustments and mods. A new
run already has four random Titan chips, so its actual starting values are higher
for the rolled stats. One stat unit means the multiplier defined above.

| Stat | Base | Added per stat unit | Application |
| --- | ---: | ---: | --- |
| Crit Rate | 4.8% | 4.8 percentage points | Random Titan crit chance; special handling for weak-point weapons. |
| Crit DMG | +48% | +9.6 percentage points | Separate multiplier when the hit is critical. |
| DMG Resist | 0 raw | `1/22` raw | Damage multiplier `1/(1+raw)`. |
| Max Shields | 1,000 | 50 | Shield capacity. |
| Battery Healing | 800 | 40 | Flat restoration; run modifier and mods can change it. |
| Cooldown Reduction | 0 raw | `1/22` raw | Cooldown multiplier `1/(1+raw)`. Also affects Titan dash recharge. |
| Ability Duration | 0% | +7.2 percentage points | Longer supported effects and duration-based abilities. |
| Ability Power | 0 | +4 | Kit-specific damage, range, debuff or resource scaling. |
| Core Gain | 0% bonus | +5 percentage points | Multiplies supported Core-credit gain. |
| Reload Speed | 0% bonus | +3.2 percentage points | Reload time divided by `1+bonus`. |
| Fire Rate | 0% bonus | +7.2 percentage points | Primary fire rate multiplied by `1+bonus`. |
| Magazine Size | 0% bonus | +4.8 percentage points | Primary magazine size multiplied by `1+bonus`. |

Example: a fresh Common chip with Crit Rate adds 14.4 points, giving 19.2% total
before other gear. A Common damage-resistance roll gives `3/22` raw, so it reduces
damage by 12%. Raw 1 gives 50% resistance; raw 2 gives 66.7%. Adding two displayed
resistance percentages is therefore incorrect.

BT's source settings specify **12,500 normal HP**, 2,500 HP per segment, **2,500
doomed HP**, and 1,000 base shields. The base shield-regeneration delay is six
seconds. The Segment Loss modifier removes 2,500 maximum HP on qualifying doom
events, down to a 7,500 minimum. Its application to every Auto-Titan situation
needs a runtime check because the handler tests `titan.IsPlayer()`.

The shared Ion-energy pool is 10,000. The inventory handler sets regeneration to
`500 + 2*AbilityPower` per second; Ion-specific weapon logic also modifies its use.

Sources: [stat definitions](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/ui_stats.nut:5),
[BT settings](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.UI/keyvalues/scripts/players/mp/titan_buddy.set:1),
[stat application](D:/Games/Titanfall2/R2Roguelike/mods/EladNLG.ModWeaponTest/mod/scripts/vscripts/sh_mod_test.nut:113).

### Pilot stat values

Pilot base health is **100**, scaled by the Max HP bonus. All percentage bonuses
below start at zero before equipment. The ordinary SP health-regeneration code
starts after three seconds without damage; regeneration rate and delay stats
modify that behavior.

| Stat | Per stat unit | Application |
| --- | ---: | --- |
| Max HP | +8 percentage points | HP = `100*(1+bonus)`. |
| Self DMG Resist | `1/12` raw | Self-damage multiplier `1/(1+raw)`. |
| Regeneration Rate | +10 percentage points | Multiplies healing rate. |
| Regeneration Delay | `1/12` raw | Delay multiplier `1/(1+raw)`. |
| Grenade DMG | +6 percentage points | Multiplies grenade damage. |
| Grenade Cooldown | `1/12` raw | Cooldown multiplier `1/(1+raw)`. |
| Tactical Cooldown | `1/12` raw | Cooldown multiplier `1/(1+raw)`. |
| Cloak Duration | +6 percentage points | Multiplies cloak duration. |
| Reload Speed | +6 percentage points | Reload time divided by `1+bonus`. |
| Magazine Size | +6 percentage points | Multiplies magazine size. |
| Movement Speed | +2 percentage points | Scales movement and Pilot dash speed in the normal movement mode. |
| Air Acceleration | +6 percentage points | Multiplies air acceleration. |
| Friction Reduction | `1/12` raw | Friction multiplier `1/(1+raw)`. |

Pilot movement is substantially changed: dashing, explosive movement tools,
extra-jump mods, friction mods and movement-linked combat bonuses are available.
The ordinary inventory handler sets Pilot dash speed to `400*(1+MovementSpeed)`;
native runtime helpers apply it. This is not stock campaign movement.

## Titan loadouts

The loadout is a kit on **BT**, not a choice of nine separately owned chassis.
Switching to a selected primary restores its offensive, defensive, utility,
melee and Core weapons. Offhands are stored and reused, with cooldown recovery
handling. The Core charge value is preserved across the swap: this is a shared
Core pool, not a second full Core meter for each kit.

| Kit | Primary | Offensive | Defensive | Utility | Core |
| --- | --- | --- | --- | --- | --- |
| Expedition | XO-16 | Multi-Target Missiles | Vortex Shield | Rearm | Burst Core |
| Tone | Sticky 40mm | Hack, using the tracker-rocket weapon | Particle Wall | Sonar Pulse | Salvo Core |
| Scorch | Thermite Launcher | Flame Wall | Heat Shield | Gas Canister | Flame Core |
| Brute, conditional | Quad Rocket | Tagging/Arm Laser | Craft Battery | Quickload | Power Core |
| Ion | Splitter/Particle Accelerator | Laser Shot | Ion Vortex Shield | Pylon turrets | Laser Core |
| Ronin | Leadwall and sword | Arc Wave | Sword Block | Phase Dash | Sword Core |
| Northstar | Railgun | Cluster Missile | Tether Trap | Hover | Flight Core |
| Legion | Predator Cannon | Power Shot | Gun Shield | Ammo Swap | Smart Core |
| Archon | Arc Cannon | Charge Ball | Shock Shield | Tesla Node | Storm Core |

Sources: [eight-kit registry](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/ui_mods.nut:32),
[Archon registry](D:/Games/Titanfall2/R2Roguelike/mods/Moblin.Archon/mod/scripts/vscripts/archon.nut:68),
[kit switching](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.ModdingUtils/mod/scripts/vscripts/mod_weapon_vars.nut:339).

### Each kit's main mechanic

**Expedition — cooldown support and Weaken.** Rearm resets abilities for both
kits except itself. Missiles apply Weaken; a weak enemy deals 50% damage and takes
an additive damage bonus of `35% + 0.3%*AbilityPower + 10%*WeakenTags`. Mods add
reloads, shields, more missile damage, battery drops, and sustained XO-16 bonuses.
It is useful alongside almost any ability-heavy kit.

**Tone — automatic barrages and temporary allies.** Three tracker marks trigger
an automatic rocket barrage. The player's offensive slot instead fires the Hack
attack, which temporarily converts a non-boss enemy Titan. Base Hack duration is
15 seconds, scaled by Ability Duration. Mods let other weapons, offensives,
nearby targets, the wall or Salvo Core supply marks. Other mods improve hacked
Titans, share damage with them, or make them fire matching barrages.

**Scorch — damage amplification through Burn.** Fire applies a debuff whose normal
strength is `25 + 0.3*AbilityPower` percentage points, lasting
`4*(1+AbilityDuration)` seconds. Damage against the target is multiplied by
`1 + Burn/100`; this benefits later hits from the other kit. High Temperature adds
25 points. Flame Core has a separate Burn path and causes an eruption. Mods offer
a flamethrower, extra thermite shots/walls, self-fire protection, battery rewards,
cooldown restoration and repeat Core opportunities.

**Brute — rockets, reload bursts and healing.** Tagging Laser applies Arm so Quad
Rocket primary fire can home onto the target. Quickload supports repeated firing
and, with mods, both weapons. Craft Battery spends **49.9% Core** per base craft.
Power Core enables infinite primary ammunition, faster ability use and dash
recharge, and damage resistance through the `brute_infinite_core` state. Mods add
extra marked targets, more rockets, damage after loading and double crafting.

**Ion — Charge, Discharge and Disorder.** The primary and pylons build Charge.
Normal primary projectiles add 0.03; split/Snakesplitter projectiles add 0.015,
with a 15% application-rate bonus per relevant tag. Once Charge exceeds 0.99, an
eligible player hit greater than 400 damage triggers Discharge. The primary,
several Scorch damage-over-time sources, and proc-generated hits are excluded.
The base damage multiplier is `2 + 0.01*AbilityPower`. Each consumed compatible
status adds `1 + 0.005*AbilityPower`; Disorder adds another 0.5. With one eligible
status and zero Ability Power, that is a **3.5x hit** before other parts of the
damage pipeline. It consumes Charge and the participating statuses. This is a
deliberate setup-and-finish mechanic, not a bonus on every bullet.

**Ronin — Daze and Overload shots.** Arc Wave applies ten seconds of Daze. Reusing
it on a Dazed target grants three Overload charges. A normal sword hit grants one,
or four when it consumes Daze. The normal cap is seven; Overdaze raises the actual
handler cap to 99. Enhanced primary shots have a **1.65x base-damage multiplier**
and consume no magazine ammo. Firing a Titan primary consumes an Overload charge,
so the other kit can use the benefit too. Mods support dash crits, block timing,
phase reloads, sword batteries and longer Core use.

**Northstar — weak-point burst.** Railgun crits use weak points rather than normal
random rolls, and Crit Rate converts into extra Crit DMG. Other damage builds
Fulminate, up to one. The railgun handler adds **up to 35 percentage points of Crit
DMG** when consuming it; the kit description says 45%. Mods support instant
recharge after a fully charged crit, more Flight Core access, larger cluster
explosions, tether crits and Ability Power scaling. This is a precise burst kit.

**Legion — sustained weapon damage and Puncture.** Its damage is classified as
weapon damage, including Power Shot. Power Shot's damage path applies Puncture
for ten seconds, adding 25 percentage points of Crit Rate against the target.
Mods turn primary fire into shotgun/marksman modes, improve ammo economy, convert
magazine capacity into damage, add Power Shot charges and help the other kit crit.
Smart Core applies the Smart Core weapon mod plus an Ability Power-scaled damage
amp. These rules are separate from Frontier Defense Expanded's Legion evolution.

**Archon — shields as ammunition.** Charge Ball and Tesla Node spend shields;
Arc Cannon restores them on hit. Cooldown-restoration effects are adapted into
shield restoration. Its Shock mechanic adds a separate 100-damage hit to attacks
against active Shock, with mods changing scaling and interactions. Mods support
shield return, chains, extra balls, health conversion, shield-based damage buffs
and swap-based shielding. It can support rapid-hit kits, but those interactions
need combat checks because some effects use separate proc damage.

Handler sources: [Weaken](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Expedition/mod/scripts/vscripts/_weaken.nut:39),
[Hack](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Tone/mod/scripts/vscripts/weapons/mp_titanweapon_tracker_rockets.nut:64),
[Burn](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Scorch/mod/scripts/vscripts/_burn.nut:180),
[Discharge](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ion/mod/scripts/vscripts/_charge.nut:38),
[Overload](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Ronin/mod/scripts/vscripts/_daze.nut:98),
[railgun](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod/scripts/vscripts/weapons/mp_titanweapon_sniper.nut:50),
[critical hits](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/mod/scripts/vscripts/sh_damage_utility.gnut:67),
[central damage pipeline](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.ModdingUtils/mod/scripts/vscripts/mp/_codecallbacks.gnut:348).

### Permanent kit unlocks

Expedition and Legion are available by default. Hidden fixed chests unlock:

| Kit | Chest map |
| --- | --- |
| Tone | `sp_sewers1` |
| Ion | `sp_boomtown_start` |
| Ronin | `sp_beacon` |
| Northstar | `sp_tday` |
| Brute | `sp_timeshift_spoke02` |
| Scorch | `sp_crashsite` or `sp_skyway_v1` |

Archon's unlock call appears in the late `sp_skyway_v1` sequence when Heat is at
least 15 and at least one section has been completed. These are permanent unlock
bits, separate from the run's unlocked chip mods.

Sources: [unlock chests](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Loot/mod/scripts/vscripts/_chests.nut:85),
[Archon unlock](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/mod/scripts/vscripts/sp/sp_skyway_v1.nut:5765).

## Pilot weapons, grenades and builds

The primary loot list contains 17 weapon IDs: R-201, R-101, Flatline, G2, Hemlok,
R-97, CAR, Volt, Alternator, Spitfire, L-STAR, Devotion, Kraber, Double Take,
Longbow DMR, Wingman Elite, and Thunderbolt. The eight movement-tool IDs are EPG,
Softball, EVA-8, Mozambique, Mastiff, Wingman, P2016, and RE-45. Their special
explosive/force behavior makes the movement slot different from a stock sidearm.

Grenades are Frag, Firestar, Gravity Star, Arc Grenade, Electric Smoke, and Satchel.
Pilot damage is divided into Physical, Energy and Fire. The mod assigns elements
to weapon IDs; these are gameplay choices, not just the weapon's visual effect.
For example CAR is in the Fire list, while R-201 is in the Energy list. Mods can
reward matching the weapon and grenade element with ammo, cooldown recovery,
damage, healing or kill effects.

Common weapons have no extra stat roll. Uncommon or better adds one stat perk;
Rare or better adds a main perk if a compatible one exists. A separate inherited
perk can also be supplied by the allowed-weapon rules. Weapon and grenade upgrade
levels run from 0 to 3; datacores have no normal upgrade levels.

Weapon stat perks cover reload time, magazine size, recoil, spread, range/blast
radius, projectile velocity, Titan damage and handling. Other perks include Heal
Clip, Debt Collector, Patience, ammo regeneration, alternate weapon behavior and
extra grenade charges. See the catalog for all 28 declarations and restrictions.

The UI describes primary weapon upgrades as +20% non-Titan damage per level and
movement-tool upgrades as +25% force per level. Those values are applied through
weapon/perk mods and dynamic weapon handling; final damage also depends on the
weapon definition, rarity, elements, hit type and enemy. A single damage or DPS
number per weapon would conceal those differences.

The scripted late-game Smart Pistol is a special Legendary item with extra mods;
it is not in the normal random weapon list.

Examples of build directions, inferred from the code rather than ranked by play:

| Pilot build | Main pieces | Stats to favor |
| --- | --- | --- |
| Fast movement and survival | Triple Jump, Double Dash, friction/air mods, Speed-Based Shield, movement tool | Movement speed, air acceleration, friction and self-damage resistance |
| Cloak attacker | Stealth++, Backstab, cloak-duration/cooldown mods | Tactical cooldown, cloak duration, reload and magazine |
| Grenade engine | Pain to Gain, matching weapon/grenade elements, MultiStar, grenade perks | Grenade cooldown, grenade damage, magazine and reload |
| Precision gun build | Headshot Booster, Impending Impact or Random Crits, weapon-family mod | Reload, magazine, health and regeneration |
| Loot and money | Treasure Chests, Speed Is Cash, X-Ray, Debt Collector | Movement and enough survival to explore |

Sources: [weapon pools](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/upgrades_init.nut:320),
[weapon rolls](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Loot/mod/scripts/vscripts/ui_weapon.nut:73),
[perk definitions](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/weapon_perks.nut:1),
[Pilot mods](D:/Games/Titanfall2/docs/research/R2Roguelike-Catalog.md).

## Titan datacores

A datacore rolls one to three dashes and one perk. The generator admits perk tier
`<= rarity+1`, so Common can already roll tier 1, Uncommon tier 2, Rare tier 3,
and Epic tier 4. Comments in the perk file call those groups Uncommon through
Legendary; the generator makes them available one rarity earlier.

The dash roll is stored and sent in `player_datacore`. The reviewed script-side
inventory application reads its perk and value, but does not apply that first
dash-count field. Its effect on live dash capacity needs a native/runtime check.

Most perk values use `base + increment*rarity`, not equipment upgrade level.

| Perk | Main declared behavior | Handler note |
| --- | --- | --- |
| Sharp | +15% weapon damage, +5 points per rarity | Applies to Titan weapon damage. |
| Cooled | -15% ability cooldown, -5 points per rarity | Converted into the shared cooldown stat. |
| Ableist | +15% ability damage, +5 points per rarity | Titan non-weapon damage path. |
| Encorical | +18% Core damage, +6 points per rarity | Declaration found; a full application check remains. |
| Polarized | Alternate defense and damage polarity every ten hits | Reviewed handlers use fixed 25% bonuses, rather than the declared rarity-scaled value. |
| Batterized | Batteries give stacking +25% damage buffs | Declared duration is 20s +5s per rarity. |
| Divided | Swapping gives +40% damage, +5 points per rarity, for six seconds | Encourages frequent swaps. |
| Shielded | No shield-regeneration delay, half regeneration rate | Direct shield handlers implement this trade. |
| Malware-Contaminated | +30% damage, +10 points per rarity | Applied to Titan damage. |
| Dashing | +50% damage, +5 points per rarity after a dash | Handler duration is four seconds; description says three. Two damage-addition sites need a combat check. |
| Offended | +35% offensive damage, +5 points per rarity | Reviewed damage path uses fixed +35%. |
| Trigger-Happy | +50% weapon damage, +10 points per rarity, with slower abilities | Handler cooldown penalty scales with perk value; description says +25%. |
| Fractured | +100% damage, +25 points per rarity; 1,000 damage-per-hit cap | Favors many small hits over large single hits. |
| Gambler | Crit chance capped at 50%; +150% Crit DMG, +30 points per rarity | Risk/reward changes crit scaling. |
| Risky | Non-crits deal zero; +100% Crit DMG, +25 points per rarity | Requires reliable critical hits. |
| Backed-Up | Titan kills undoom you, but reduce battery healing | Kill handler and battery-stat adjustment are present. |

The full formulas and source links are in the
[datacore catalog](D:/Games/Titanfall2/docs/research/R2Roguelike-Catalog.md).

## Difficulty, enemy scaling and elites

The selectable difficulty labels are **Easy, Normal, Hard and Masochist**.
Hard and Masochist do not simply increase the normal damage scalar: much of the
challenge comes from health, accuracy, cooldowns, encounters and battery access.

On each completed section `n`, the code adds `base + 25*n` to enemy power:

| Difficulty | Base increment | Titan difficulty HP multiplier | General NPC cooldown multiplier, before exceptions |
| --- | ---: | ---: | ---: |
| Easy | 150 | 1.0 | 1.0 |
| Normal | 175 | about 1.3333 | about 0.6833 |
| Hard | 200 | about 1.6667 | about 0.3667 |
| Masochist | 225 | about 1.6667 | 0.05 |

Starting at zero, normal section progression gives:

```text
EnemyPower(n) = base*n + 12.5*n*(n+1)
Titan HP power multiplier = 1 + EnemyPower/500
Core gain from damage multiplier = 500/(500+EnemyPower)
```

On Normal after five section rewards, power is 1,250. The power part alone gives
3.5x enemy Titan HP and roughly 28.6% of initial Core charge per damage dealt.
Difficulty, boss and other health multipliers apply on top. Ordinary infantry
also gets 5% extra base-health scaling per completed section.

Although the variable is named enemy DEF, the reviewed player/NPC damage pipeline
sets its direct damage-reduction input to zero. Progression instead scales Titan
HP and lowers Core gain from damage. Counting an additional DEF damage reduction
would overstate the scaling.

The Enemy Base HP modifier adds 1,500 base HP per level before multiplication,
rather than applying a universal percentage. Rescaled enemy maximum HP is capped
at 500,000. Boss Titans can also receive a separate 2x multiplier.

Elite chance starts around 10% and reaches 20% after five completed sections;
each Elite Frequency setting adds ten percentage points, up to about 60% total.
Allied units and boss Titans are excluded. Five types are registered:

- **Bubble Shield:** weapon-blocking bubble; melee removes it for 30 seconds.
- **Healing:** deploys a healing pylon when injured.
- **Enraged:** faster pursuit and a nuclear/self-destruct threat.
- **Invulnerable:** protection linked to a nearby eligible ally; this type is disabled on The Ark.
- **Parry:** punishes melee hits with knockback and a damage attack.

Sources: [section progression](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.UI/mod/scripts/vscripts/ui/menu_level_end.nut:106),
[enemy HP](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/mod/scripts/vscripts/sp/_sp_difficulty.gnut:691),
[NPC weapon rules](D:/Games/Titanfall2/R2Roguelike/mods/EladNLG.ModWeaponTest/mod/scripts/vscripts/sh_mod_test.nut:642),
[elites](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/_elites.nut:14).

### Heat modifiers

The setup menu exposes Route, Damage Taken, Segment Loss, Pilot Walk Speed, Enemy
Core Cooldown, Enemy Defensive Cooldown, Enemy Base HP, Cash Gained, Elite Enemies,
Loadout Rerolls, Checkpoints, Battery Healing, and Speedrun Mode. Projectile Speed
and Vanilla Movement are registered but not included in those 13 setup panels.

Heat is a sum of each modifier's configured costs. It is not a hidden universal
damage multiplier. Easier-than-default options can subtract large amounts of
Heat. Speedrun Mode changes the timer display and has zero Heat cost.

For a modifier above its default, cost is
`baseCost + (stepsAboveDefault-1)*costPerLevel`. Below default, it uses the
modifier's negative cost. The 15-Heat display is tied to Archon's unlock condition;
the reviewed Start handler does not require 15 Heat to begin a run.

Examples of selectable values are damage taken from -20% to +100%, cash gain from
+25% to -50%, battery healing from 1,200 to 400, two/one/zero loadout rerolls, and
default/never checkpoint reloads. Chips and other gear can further change actual
battery healing.

Source: [modifier definitions](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/mods/run_modifiers.nut:1).

## Saving, death and permanent progression

`save.json` holds persistent unlocks, helmet flags and selected preferences, with
three rotating backup files. `run_backup.json` holds the run checkpoint data.
The backup includes route progress, inventory, unlocked run mods, money, seed,
difficulty, Titan health and settings. Loading it makes continuation available;
the visible code does not automatically launch the map.

Normal combat death ends the run and deletes `run_backup.json`. Under default
checkpoint rules, selected environmental causes such as falls, crushing, hazards
and out-of-bounds can reload. Selecting Never makes those deaths end the run too.

The Time Machine chip mod provides a separate escape from death. Its consumed
form is locked in, applies a 15% base-damage penalty per consumed record, and
blocks normal environmental checkpoint protection. The source contains a second
hidden penalty form that makes all Heat modifiers maximum if the consumed mod is
forced out of its slot. This is gameplay logic, not ordinary save corruption.

The mod declares native saves disabled for `sp_tday`, `sp_s2s`,
`sp_skyway_v1` and `sp_beacon`; those maps use the mod's checkpoint approach to
avoid native save-buffer problems. This should not be described as unrestricted
mid-combat save-anywhere support. Recovery and chapter-transition behavior need
player checks.

Sources: [persistent and run saves](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Loot/mod/scripts/vscripts/run_manager.nut:58),
[death categories](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/mod/scripts/vscripts/sp/_base_gametype_sp.gnut:393),
[reload decision](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/mod/scripts/vscripts/sp/_savegame.gnut:521),
[save exclusions](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/upgrades_init.nut:202).

## Build combinations suggested by the implementation

These are mechanical pairings inferred from the source, not tested rankings.
Actual strength depends on the unlocked mods, chip rolls, datacore and enemy mix.

| Pair | Main loop | Useful stats / mods | Main limit |
| --- | --- | --- | --- |
| Expedition + Legion | Weaken, fire sustained weapon damage, Rearm both kits | Crit, magazine, cooldown; Rearm and Reload, Shields to Shields, Offensive Theft | Cooldowns and battery availability still matter. |
| Ion + Northstar | Build Charge and Fulminate, finish with a large railgun crit/Disorder | Ability Power, Crit DMG, recharge; CritOrder, CritCharge | Requires a valid large finishing hit and a weak point or guaranteed-crit setup. |
| Scorch + Legion | Apply Burn, swap to rapid weapon hits | Burn duration/power, fire rate, crit; High Temperature, magazine mods | Burn expires and repeated swapping costs attention. |
| Ronin + Northstar | Apply Daze, sword for Overload, spend enhanced railgun shots | Crit DMG, Ability Power; Phase Ammo, Penetration | Melee exposure and limited Overload charges. |
| Tone + Legion | Apply marks through many weapon hits, trigger barrages, Hack a helper | Fire rate, magazine, cooldown; Sticky Weapons, Dual Barrage | Mark cooldowns prevent a barrage on every bullet. |
| Expedition + Brute | Alternate Rearm/Quickload and loaded weapon bursts; craft healing | Cooldown, duration, fire rate; Dual Load, Infiniteload, Rearm and Reload | Battery crafting spends the same Core resource used for Cores. |
| Archon + rapid-hit kit | Restore shields, spend them on abilities, trigger extra Shock hits | Shields, fire rate and cooldown interactions; ShieldSwap, Shock Power | Shield spending also changes survival; proc interactions need testing. |

There is no universal best stat. Crit DMG has high value for a reliable railgun
crit. Fire rate and per-hit effects support sustained weapons. Ability Power has
different meanings on different kits, so a flat amount is not a uniform damage
increase. Survival and healing become more valuable as enemy health and
cooldown pressure rise.

## Source issues and differences worth checking

No fixes were made during this analysis. These findings explain why a declaration
catalog alone cannot establish live behavior.

| Finding | What the source shows | Likely effect / confidence |
| --- | --- | --- |
| Duplicate module names | Upgrades declares `Roguelike.Loot`; Northstar declares `Roguelike.Legion`. | Definite metadata collisions. Whether the runtime loads both folders correctly needs startup confirmation. |
| Pilot slot check uses Titan chip | In run serialization, both Titan and Pilot mods call `IsSlotLocked(i, true, j)`. | Definite wrong-side argument. Pilot mod activation can differ when the two sides' chip rarity/levels differ. |
| Crit callbacks discard returned values | Both callback loops invoke callbacks without adding their returned float to the result. | Definite code behavior. Archon's callback-based Crit DMG benefit is among the affected paths. |
| Brute magazine side bonuses target Pilot stat | Several Brute mods add `mag_size`, while Titan magazine scaling reads `mag_size_titan`. | Definite stat-key mismatch. The advertised Quad Rocket magazine benefit needs correction or a separate explanation. |
| Anti-friction Jumpkit has equal branches | `wall_friction` true/false branches both set the same wall friction scale. | Its extra advertised 30% wall-friction reduction is absent from that handler. |
| Northstar Fulminate description differs | Kit description says up to +45% Crit DMG; railgun handler adds up to +35%. | Definite value mismatch in reviewed source. |
| Other mod numbers differ | Intensifying Magazine says +3% per hit; damage handler uses +1%. Power Battery says five seconds; craft handler schedules three. | Definite declaration/handler differences. |
| Datacore numbers differ | Polarized and Offended use fixed values; Trigger-Happy cooldown uses its full rarity-scaled value. | Their descriptions do not reliably state the applied numbers. |
| Shop reroll is unfinished | Empty click callback; reroll count does not alter the generation seed. | Present bookkeeping is not evidence of a usable feature. |
| Debug power differs from normal progression | `__SetPower(n)` adds `25*n*n`; normal section increments sum to `12.5*n*(n+1)`. | Debug setups can have different enemy power from natural progression. |

Evidence: [duplicate Loot name](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod.json:2),
[duplicate Legion name](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Northstar/mod.json:2),
[Pilot serialization](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Loot/mod/scripts/vscripts/run_manager.nut:293),
[crit callback loops](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.BaseGameOverrides/mod/scripts/vscripts/sh_damage_utility.gnut:98),
[Brute stat key](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/mods/brute_mods.nut:19),
[friction application](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Upgrades/mod/scripts/vscripts/_amped_shield.nut:225),
[Intensifying Magazine handler](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.ModdingUtils/mod/scripts/vscripts/mp/_codecallbacks.gnut:490),
[Power Battery handler](D:/Games/Titanfall2/R2Roguelike/mods/Roguelike.Brute/mod/scripts/vscripts/weapons/mp_titanability_craft_battery.nut:48).

Some comments also say NOT IMPLEMENTED beside effects that now have handlers,
such as Quickswap and Pilot long-range resistance. Those comments cannot be used
as the sole feature-status test. Likewise, a present handler does not prove that
its trigger, registration and native runtime all work together.

## What still needs player testing

The useful next checks are targeted: confirm all expected modules register; check
Brute's compile gate; start, end and resume a run; swap both kits with abilities
partly recharged; compare Pilot/Titan chip-slot activation; and measure the listed
description differences in combat. Ion finishing hits, Tone Hack/barrages,
Archon shields/Shock, grenade movement, death exceptions and chapter checkpoints
need actual play to establish their behavior and balance.

The review created this report and its declaration catalog only. Existing
Frontier Defense Expanded work, game processes, saves and launcher files were
left unchanged.
