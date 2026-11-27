# Evolution trials

Each supported Titan rolls one of its two trials. Pilot it and hit enemies with the named attack. Health and shield damage count. Overkill and Auto-Titan damage do not. The HUD shows the goal and Tab shows progress. With no trial in progress, Tab shows no trial row. Finishing unlocks that Titan's Evolution until the Titan is destroyed. The roll and progress last through waves, disembark, Retry and Resume.

Targets scale with difficulty so a player who works for it can finish in one wave. Easy uses the base target. Regular, Hard, Master and Insane multiply it by 4, 6, 8 and 10. Attacks with a hit size count that many Titan hits instead, because one hit already passes the Easy target. In multiplayer, goals are multiplied by 0.8 for two players, 0.73 for three and 0.7 for four, set when the Titan drops.

| Titan | Attack | Easy | Hit size | Regular | Hard | Master | Insane |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Ronin | Sword | 500 | 800 | 3,200 | 4,800 | 6,400 | 8,000 |
| Ronin | Arc Wave | 300 | 1,000 | 4,000 | 6,000 | 8,000 | 10,000 |
| Legion | Predator Cannon | 800 | — | 3,200 | 4,800 | 6,400 | 8,000 |
| Legion | Power Shot | 500 | 1,000 | 4,000 | 6,000 | 8,000 | 10,000 |
| Ion | Laser Shot | 400 | 1,500 | 6,000 | 9,000 | 12,000 | 15,000 |
| Ion | Splitter Rifle | 600 | — | 2,400 | 3,600 | 4,800 | 6,000 |
| Northstar | Railgun weak spots | 500 | — | 2,000 | 3,000 | 4,000 | 5,000 |
| Northstar | Cluster Missile | 350 | — | 1,400 | 2,100 | 2,800 | 3,500 |
| Tone | 40mm cannon | 600 | — | 2,400 | 3,600 | 4,800 | 6,000 |
| Tone | Tracker Rockets | 500 | — | 2,000 | 3,000 | 4,000 | 5,000 |
| Scorch | Thermite Launcher | 600 | 800 | 3,200 | 4,800 | 6,400 | 8,000 |
| Scorch | Thermal Shield | 300 | — | 1,200 | 1,800 | 2,400 | 3,000 |

Hit sizes come from the mod's weapon files: Sword 800, Arc Wave 1,000, Laser Shot 1,500 with the FD boost, Thermite Launcher 800 on a direct hit. Power Shot uses 1,000 because its damage depends on range. Scorch's trial counts only the Thermite Launcher and the thermite it leaves, not Firewall, Incendiary Trap or Flame Core.

Monarch has no trial. Its Evolution comes from Core 6 (see [special Evolution rules](FD-Evolution-Effects.md#monarch)).

For testing, `fd_rl_trial_damage_override 1` sets every target to 1. An unfinished trial takes the current target and keeps its damage. A finished Evolution stays earned.

The old reward-cards mode (`fd_rl_reward_cards 1`) is no longer maintained.
