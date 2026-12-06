# Special Evolution rules

See the [player guide](../../README.md#upgrades-and-titan-evolutions) for all seven Titan effects.

## Ion

Laser Shot hits grant 50 percentage points of Core charge. When Laser Core starts firing, fill Ion's dash meter, use Sword Core's yellow meter effect, and recharge dashes at 6.5 times the base rate until the beam stops.

Press G or your bound Tactical input during the beam to launch and hover. Press either again to descend while the beam keeps firing. If G is bound to Tactical, each press toggles hover once. Hover uses 450 air speed and 1,350 air acceleration. If Borrowed Flight is active, the first press ends it. Core hover uses no Borrowed Flight cooldown.

Press Core again to cancel during windup or firing. A short hint shows G, Tactical, and the Core button when the beam starts. Canceling spends the Core charge used to start it. Hover ends when the beam ends. Laser Core reflects continuously off up to two solid walls at full damage. The reflected segments use a wider glow and double the normal hit width. All three segments share the normal 6,000-unit range. Map geometry and shields can stop the beam.

Older Permanent Tripwire rewards carry over to Laser Core Mobility. Old deployed Evolution traps are skipped on restore. Base Tripwire still uses its normal behavior.

## Monarch

Monarch has no trial or Evolution card. Count Upgrade Cores in one Titan life. Encore does not count. Destruction and manual Resume reset the count; Retry keeps it. Cores 1–3 give the three selected native upgrades.

- **Core 4.** Energy Siphon hits a 350 area, or 500 with Energy Field. One Electric Smoke cloud appears where the beam lands. It slows enemies by 30%, restores 10% of allied Titan shields per second and costs no Smoke charge.
- **Core 5.** Full Rearm, below. Executions, including Energy Thief, play 50% faster.
- **Core 6.** Monarch's Evolution: all nine native upgrades for this Titan life. Superior Chassis adds its health to the current bar once per Titan and fully heals a doomed Titan, as in the base game.

The Core 4 cloud uses native Electric Smoke damage: 450 per second to Titans, or 1,350 with Maelstrom. Maelstrom comes from picking it at Core 2 or from Core 6.

Each Upgrade Core refills shields. Encore restores half of maximum shields and gives no upgrade progress.

**Full Rearm.** When the pilot uses Rearm after Core 5, it also refills shields and readies borrowed powers that are on cooldown. Powers in use and Electric Smoke charges stay as they are. See the [Monarch proposal](FD-Monarch-Rework-Proposal.md#core-5--full-rearm).

Monarch's Multi-Target Missiles use the Expedition rules in the [Monarch proposal](FD-Monarch-Rework-Proposal.md#multi-target-missiles--expedition-rules). Monarch's XO-16, Rocket Salvo and Multi-Target Missiles have no FD 80% damage cut.

## Northstar

**Flight Core.** Horizontal flight speed rises by 350: 550, or 700 with Viper Thrusters. Air acceleration is 1,620. After liftoff, hold Shift (sprint) to climb at 450 and hold Ctrl to descend at 450. Both the hold and toggle crouch binds count. Space stays the dash key. Otherwise the native slow rise applies. Native dash works during the flight, with no hover dash slow. A short hint shows these keys when the Core starts. Press Core again after the first half second to cancel; like Ion, cancelling spends the charge and gives no Aftershock.

Each Flight Core missile impact releases ten small blasts over two seconds: 8.25 damage, 18.75 to heavy armor, 150 inner and 220 outer radius.

**Nuclear Supershot.** Fully charge the Railgun. Hold aim and press B. While aiming at full charge, a native key hint reads "Press B to charge Nuclear Supershot". Wait four seconds for the curved bar to turn orange. Fire manually to empty the magazine. A direct hit kills the enemy and bypasses doom.

Firing a Supershot starts a 30-second cooldown. During the cooldown the hint reads "Nuclear Supershot in cooldown (12s)", counting down, and B does nothing.

The blast uses native Nuke Titan cover, falloff and owner immunity. Damage is 750 light and 25,000 heavy. Radii are 350 inner and 750 outer. Extra fire effects last 0.75 seconds. Retain Flight Core clusters and 30% bonus weak-point damage to Titans and Reapers.

## Ronin

Sword swings, lunges and swing recovery are 50% faster.

## Scorch

All thermite from an evolved Scorch lasts 5 seconds longer: Thermite Launcher pools, Firewall, Incendiary Trap fire and Scorched Earth (Flame Core kit). Damage per tick is unchanged; each pool keeps the native once-per-tick rule. Borrowed powers on other Titans and the Ronin Phase Fire trail are not extended.

Heat Shield damage restores health equal to 40% of the damage dealt. Healing is capped at 10% of max health per second.

**Napalm Launcher.** With the Scorch Evolution, a player Scorch's Thermite Launcher always fires napalm. Friendly NPC Scorch Titans keep the normal gun.

- Flight, ammo, fire rate and reload stay native, including magazine ranks. The shell bursts on first touch as now.
- The impact blast grows to 150 damage to pilots and grunts, 600 to Titans, radius 150 inner / 450 outer. Direct-hit damage stays 800. Self-damage follows the native rule.
- The burst throws 12 thermite blobs in an even ring, landing about 2–4 m from impact (24 with Wildfire Launcher, which keeps its native doubling). Ticks use native thermite damage; the +5 second linger applies.
- Reuse native effects: the charged blast (`P_wpn_meteor_exp_amp`) and the Incendiary Trap explosion (`P_meteor_trap_EXP`). No new assets.
- Code: the `fd_evo_napalm` mod on `mp_titanweapon_meteor` (from `tools/generate_evolution_assets.py`) holds the blast values. `FDRL_EvolutionWeapon` sets it for player Scorches only, so it drops when the Titan becomes an auto-Titan. `Proto_MeteorCreatesThermite` sees the mod and throws the ring with `CreatePhysicsThermiteTrail`.

**Thermite Shields.** Standing in your own thermite restores 10% of max shields per second, or 20% with Tempered Plating.

## Tone

Keep the native Salvo Core trail, impact, guidance and hit bounds. Use larger rockets with 1.5x damage and blast radius. Omit the extra impact burst.
