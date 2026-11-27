# Augment effects and bonuses

The shop has 44 normal augments. It offers eligible, unowned effects for 350 coins. See [pool, names and descriptions](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_shared.nut). Gold Evolution bundles use separate rules. Keep names and descriptions short enough to read in Tab without overflow: borrowed powers drop the chassis prefix in their name (for example, Laser Shot), and descriptions stay within about 64 characters. Extra detail belongs in the shop detail line.

Count distinct compatible Titan augments. The four-item bonus replaces the two-item bonus. Each category works independently. Shop ranks and Pilot augments do not count.

- **Defense** — Take 15% or 30% less damage.
- **Mobility** — Reduce dash recharge by 25% or 50%.
- **Firepower** — Deal 15% or 30% more damage.
- **Core** — Store up to 200% or 400% charge.

Shield Recovery starts after ten seconds without damage. Restore 5% of maximum shields each second. Damage restarts the delay. Restore shields only.

Enhanced Smoke (Enhanced Electric Smoke) is a Firepower augment with Monarch's Maelstrom icon and damage. While the deploying Titan is inside its own Electric Smoke, restore 10% of its maximum shields per second. Overlapping clouds keep the same recharge rate. On Monarch with native Maelstrom, damage does not stack: both use Maelstrom damage, so the augment adds only the shield recharge and its visuals.

Shield Breaker is a Firepower augment. Bullets and projectiles deal triple damage to enemy Gun Shields, grunt shields, Particle Walls and Mortar Spectre barriers. Breaking one releases a native Arc Trap stun with a 50% larger radius. Saved Salvage Drones ownership becomes Shield Breaker automatically.

Timed Cores spend all stored charge and scale duration with charge spent. Instant Cores and Monarch spend 100%. Encore gives one free repeat at half strength. Apply damage bonuses once, with the original owner and chassis.

Overdrive and Extended Operation work only on timed Cores: Ion, Northstar, Ronin, Legion and Brute4. Scorch, Tone, Monarch and Archon are not offered them.

- **Overdrive.** Core damage rises by 5% each second of Core time, up to +50% at 10 seconds. The ramp starts when the Core starts and restarts on every Core, Encore included. Delayed damage (Flight clusters, Sword Arc) uses the value when it was fired. With Legion's Ramping Smart Core, the two bonuses add together for at most 2.5× Predator damage.
- **Extended Operation.** Kills during your Core add time: 2.5 seconds per Titan, 1.5 per Reaper and 0.5 per other enemy. Kills can add at most the Core's starting length, stored charge included. Ion's Aegis Laser Core upgrade uses the same numbers and stacks on top, outside the cap. The Core bar, beam, Flight hover and Core Guard all follow the new end time.

Retired augments include Field Repair, Emergency Thrusters, Emergency Activation, borrowed Tripwire, borrowed Vortex Shield, Ordnance Scavenger, Hit and Run and Afterburner. Retain old ownership records and actual payments. Retired effects stay inactive. Keep native versions.

## Augment proposals

- **Piercing Rounds.** The first primary hit every two seconds sends 25% of its damage through a physical shield. The shield still takes the normal hit.
- **Shield Jammer.** Breaking a physical shield delays its owner's next shield deployment by three seconds.
- **Suppressive Fire.** Repeated primary hits on an enemy slow its movement by 25% for three seconds. Give each target a short cooldown to leave room for recovery.
