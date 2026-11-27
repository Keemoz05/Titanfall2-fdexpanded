# Monarch and Multi-Target Missiles proposal

## Current decisions

- **Missiles use the Expedition loadout (built).** Monarch's Multi-Target Missiles and the borrowed power copy the campaign Expedition missiles. See [Multi-Target Missiles — Expedition rules](#multi-target-missiles--expedition-rules) below. Rocket Salvo keeps base-game values.
- **No FD damage cut on Monarch (built).** Monarch's XO-16, Rocket Salvo, Multi-Target Missiles and the borrowed missiles no longer get the native 80% FD damage cut. Ion keeps its native FD damage boosts.
- **Six-Core path (built).** Cores 4, 5 and 6 below are built. Monarch has no damage trial or Evolution card; Core 6 is the Evolution.
- **Siphon mark removed.** The old trial, card and Siphon mark are gone. Old saves that still hold them are not supported.

## Multi-Target Missiles — Expedition rules

Built. Monarch's native upgrade and the borrowed power use the same rules. The player keeps the XO-16 (or their own gun) in hand while painting.

- **Rocket pool.** 12 rockets. Missile Racks makes Monarch's pool 18. The pool refills from empty in 30 seconds, after a 2-second delay that restarts with each rocket. Ability cooldown ranks shorten both. Monarch's pool shows on the native ordnance icon; the borrowed pool shows on its numbered power.
- **Tap.** Fires one unguided rocket at the crosshair.
- **Hold.** Paints enemies within 4000 units (about 100 m, Monarch's native smart-ammo distance) and 15 degrees of the crosshair with clear line of sight. Each lock takes 0.25 seconds. Titans and other heavy targets can take every lock; infantry, Spectres and drones take one. Locks never exceed the rockets in the pool. A lock stays for 2 seconds out of sight and drops at once if the target dies. Painting puts a lock ring on each target (with a lock count on heavy targets), plays the native paint sound and raises the Expedition rocket pod at the native viewmodel spot. The pod shows the rockets left as the native rocket icons: bright rockets are free, dim rockets are already locked.
- **Release.** Fires one homing rocket per lock at the weapon's fire rate, spread across targets one per round. A target lost after release still gets its rockets at its last position. Release with no locks fires one unguided rocket.
- **While painting.** Primary fire, Energy Siphon, dash, Electric Smoke and Rearm keep the paint. Rearm also refills the pool.
- **Cancels.** Melee, Core activation, executions, Phase and leaving the Titan drop all locks. Nothing fires and no rockets are spent.
- **Flight and damage.** Rockets use the Expedition flight shape, spreading out from the pod before curving in, at Monarch's multiplayer speed: 2200, homing 550. Damage, blast radius and fire rate stay at the multiplayer values (350 to Titans, 120 radius, 12 rockets a second) with no FD damage cut.
- **Auto-Titans and other modes.** A Monarch Auto-Titan keeps the native weapon. Outside Frontier Defense nothing changes.

The pod, rocket icons and lock rings are the game's own art drawn by script. The game draws its own copies only while the missile weapon is in hand, which would lower the gun.

The earlier automatic-painting idea (painting with no button held) was replaced by these rules.

The [earlier proposal](../history/FD-Monarch-Earlier-Proposal-2026-11-16.md) and the local patch in `.fd-preparation/archive/monarch-missiles-2026-11-16.patch` preserve the older designs and dedicated missile files.

## Monarch progression

The starting build sets Monarch's early role. A long-lived Monarch should grow into Multirole, Medic, Rifleman, Rocketeer and Brawler on the same Titan. The sixth Upgrade Core that spends charge is Monarch's Evolution and peak strength in either reward mode. New runs use this path in place of Monarch's separate Evolution challenge and all-nine Evolution reward. Preserve earned rewards in existing saves. Later Upgrade Cores refill shields as usual. Encore keeps its half-shield refill and grants zero progression.

### Six-Core progression to test

| Core | Unlock |
| --- | --- |
| 1 | Apply the selected first-tier upgrade. Arc Rounds starts the Rifleman build, Missile Racks starts the rocket build, and Energy Transfer starts the Medic build. |
| 2 | Apply the selected second-tier upgrade. Reload and Rearm supports the repeat-salvo loop, Maelstrom gives the Brawler stronger Smoke, and Energy Field gives Medic wider Siphon coverage. |
| 3 | Apply the selected third-tier upgrade. XO-16 Accelerator, Superior Chassis or Multi-Target Missiles define the early build. A Monarch who selected Multi-Target Missiles gets the Expedition missiles as soon as that upgrade is equipped. |
| 4 | **Siphon and support Smoke (built).** Energy Siphon hits a 350 area, or 500 with Energy Field. One Electric Smoke cloud appears where the beam lands. It slows enemies by 30% and restores 10% of allied Titan shields per second. It costs no Smoke charge. |
| 5 | **Full Rearm and faster executions (built).** Rearm keeps its normal dash, ordnance and Energy Siphon refill. It also refills Monarch's shields and readies borrowed Titan powers that are on cooldown. Executions, including Energy Thief, play 50% faster. |
| 6 | **Evolution (built).** Monarch gains all nine native upgrades for this Titan life. The weapon upgrade below is on hold and may replace or add to this later. |

Cores 4, 5 and 6 show the native orange upgrade popup used by Cores 1–3:

- **Siphon Smoke** — Energy Siphon leaves Electric Smoke and slows enemies.
- **Full Rearm** — Rearm refills shields and additional abilities. Faster executions.
- **Monarch Evolution** — Monarch gains all upgrades. (New runs only.)

Play a first pass with different starting picks and difficulties. Check that Cores 1–3 still apply the selected native upgrades and that a surviving Monarch has time to use Core 6 before the run ends.

### Core 4 — Energy Siphon and shield Smoke

Built. Energy Transfer still works for builds that pick it. The cloud uses native Titan Electric Smoke damage, with Maelstrom damage when Monarch has Maelstrom. It lasts five seconds. Its shield restore shares Enhanced Electric Smoke's rate, so overlapping clouds do not stack. Monarch's Auto-Titan also makes the cloud.

Player checks: the two Siphon radii, aiming at a choke or at allies, overlapping Smoke after Rearm, and whether the 30% slow and 10%-per-second shields feel right.

### Core 5 — Full Rearm

This is built and runs now, ahead of the rest of the six-Core path. The fifth Upgrade Core that spends charge in one Titan life unlocks it. Encore does not count. Titan destruction and manual Resume start the count again. Retry keeps it, like the other Monarch upgrades.

After Core 5, each Rearm keeps the native refill of dash, ordnance and Energy Siphon. It also restores Monarch's shields to full and readies every active borrowed Titan power (keys 1–9) that is on cooldown. Powers in use are left alone: a held shield, Phase Dash, a flight in progress, a standing Particle Wall or a missile volley. Electric Smoke keeps its native earned charges. Pilot powers are not included. Rearm keeps the native rule for when it can be pressed. Only the piloting player gets Full Rearm; the Auto-Titan's Rearm stays normal.

Player checks: Rearm with several powers on cooldown, a doomed Titan, Rapid Rearm and a LAN client. Check that the ability HUD shows every reset power as ready.

### Core 5 — Faster executions

Built. From Core 5, Monarch's whole execution plays 50% faster, including Energy Thief. A native test measured 4.7 seconds before and 3.3 seconds after; Energy Thief still gives its battery. This also applies when Monarch's Auto-Titan executes.

Player checks: the attacker, target, camera and sounds stay in sync, and control returns promptly in solo and LAN.

### Other Core 5 ideas — Super punch (for discussion)

Give the primed fist an electric glow and a distinct impact sound. Use the normal melee input and range. A successful Rearm primes one punch at a time. Test standard execution priority when the target is doomed.

- **Knock one Titan into another.** Shove the first enemy Titan back. If it hits a second enemy, both briefly stagger in an arc flash. A wall stops the shove and gives a clear impact flash. Use it to break up a packed choke or push a Titan into the Core 4 Smoke.
- **Punch the floor.** Aim down and punch to send a short, wide electrical shockwave along the ground. It clears space in front of Monarch by knocking back light enemies and briefly staggering Titans. Keep the normal close-range strike when aiming at a target.
- **Break a guard.** Use the charged punch to disrupt a projected shield at melee range, opening a brief shot for the team. Give the barrier a bright electrical collapse effect so teammates can see the opening.

#### Super punches that reuse existing effects

- **Flame wave on impact.** Land the charged punch on a Titan and send a short Flame Core-style wave along the ground behind it. Start with the borrowed Firewall attack or the existing `CreateThermiteTrail` path for a standalone fire effect. Check access to the native Flame Core wave separately. The punch spends the Rearm prime and the wave leaves a short line of fire for enemies in the next rank.
- **Arc Trap on impact.** Put the existing Shield Breaker Arc Trap burst at the fist's impact point. It flashes around the target and briefly staggers the group closing around it. Test one burst when Shield Breaker and the punch trigger together on a barrier.
- **Vortex counterpunch.** During the charged swing, give the fist a brief Vortex window that can return one incoming hostile projectile in Monarch's aiming direction. Reuse Vortex absorb and refire through the current melee input. This needs a feasibility check because the current Vortex code uses an active weapon and shield entity.

Start by comparing the shove against the existing Titan melee knockback. Test walls, ledges, a crowded Harvester lane and different enemy sizes to see where displacement works cleanly.

### Core 6 — Weapon Evolution ideas

**XO-16**

- **Electric lance.** A deliberate alternate fire spends part of the magazine on one bright shot that pierces enemies lined up in a lane. Solid cover stops it. Use the normal rifle for tracking a single target and the lance when enemies line up.
- **Arcing weak-point fire.** While the XO-16 is at full Accelerator speed, aimed weak-point hits send a visible arc to a nearby enemy. Test adding the Accelerator at Core 6 as part of this option for builds that did not pick it at Core 3. The moment to look for is a sustained burst that starts jumping through a group.

**Missiles**

- **Fire the whole rack at once.** Both pods fire together and the rockets fan out toward their painted targets. Keep the same rocket count and split. With the entire rack already in the air, Monarch can start Rearm's normal windup without waiting for a firing sequence to finish.
- **Send rockets up and down.** The rockets rise in a visible fan and dive onto their painted targets from above. Keep the normal cover check when painting and test a direct flight path in low rooms where the upward path is blocked.
- **Pass a rocket to the next target.** If a painted target dies while rockets are on their way, its remaining rockets can curve once to another living target from the original volley. Keep the original rocket count. An early kill can visibly swing the rest of the volley into the next Titan.

#### Weapon upgrades that reuse existing effects

- **XO-16 bank shot using Ion's reflection.** Once the rifle reaches full Accelerator speed, an aimed shot into a solid wall can bounce once with a bright tracer. Deliberately use the wall to hit enemies just around a corner. Reuse the existing reflection trace and tracer logic, with one bounce and the normal shot's range. Check that barriers still stop the shot.
- **XO-16 blast using Legion's Power Shot.** The last few rounds in the magazine can fire together as one close-range Power Shot when fired from the hip. Aim if you want to use those rounds normally. Reuse the game's short-range blast and knockback so Monarch can push a Titan back before reloading.
- **Cluster missile using Northstar's Flight Core.** Give the last rocket assigned to the target closest to the crosshair a short cluster burst on impact. Aim to choose which group gets the secondary explosions, then use Rearm to place the next burst somewhere else. One cluster per volley uses the existing cluster effect and keeps the painted split and rocket count.
- **Missile-delivered Tether Trap.** Drop a Northstar Tether Trap at the first missile impact on the target closest to the crosshair. That lets Monarch aim to pin a specific Titan so later rockets can catch it. Reuse the existing trap's normal placement and anchoring behavior. Test whether it can arm in time to affect the volley.

For the missile candidates, use the Expedition missile rules as the baseline. A missile Evolution may grant native Multi-Target Missiles to Monarch if she did not select them, as part of that same weapon unlock. The borrowed power keeps its regular Expedition behavior. Compare a single cluster per volley and the full-rack launch for the fire → Rearm → fire loop.

### Brawler candidate — Electric Smoke during a dash

Press Electric Smoke during a dash to lay one cloud along the remaining dash path. This spends one normal Smoke use. If the dash ends early, the trail ends there. Press Smoke outside a dash to deploy it normally. Treat the trail as one cloud for existing smoke effects.

This gives the player a choice about where to spend Smoke. Drop it in place to hold a choke or spend a dash to cover a wider route. Test short dashes, corners, walls, overlapping clouds, Maelstrom and Enhanced Electric Smoke. Check that the trail is easy to place in live play and only spends one Smoke use.

### Rocketeer candidate — Change angles during Rearm

Build on the normal fire → Rearm → fire loop. Test it with the Expedition missiles. One candidate is to let Monarch dash during Rearm's windup so she can fire the first salvo down one lane, then fire the second from a different angle. The dash spends a normal charge. The player aims and fires the second salvo using the normal ordnance input after Rearm. Try Rocket Salvo and Multi-Target Missiles with the same rule.

Check what stock already allows before calling this an upgrade. Test whether changing angles during Rearm is useful under pressure and feels distinct from firing twice from cover. Also check whether pressing Rearm during the first volley cuts it short or drops the input. If that happens, compare accepting one early Rearm press and starting its normal windup when the first burst ends.

### Ideas for Multirole, Medic and Rifleman

These are options for discussion. Each builds on a stock move and uses the usual button.

#### Multirole — Get into or out of an Energy Thief execution

- **Execute out of a dash.** Press Melee as you dash toward a doomed Titan. If you reach normal execution range during that dash, go straight into the execution. This lets Monarch fire rockets to doom a target and close the gap in one move. Check whether stock already accepts the input at that moment.
- **Choose your exit dash.** Press Dash with a direction near the end of an execution. Monarch spends one normal dash charge and moves that way as soon as the animation releases her. You can steal a battery in a pack and pull back to rifle range or move on to the next target.

#### Medic — Decide where Energy Transfer lands

- **Siphon through a teammate.** Line up a friendly Titan and the enemy it is fighting. One shot shields the ally it passes through and hits the first enemy behind it. Solid cover stops the beam. This gives Monarch a reason to reposition behind the frontline before firing.
- **Shield allies by shooting your Smoke.** Aim Siphon at your own Electric Smoke to give allies inside one shield pulse. Deploy the cloud where you want the team to hold or retreat through, then choose when to spend the Siphon. One pulse per cloud, including a dash-laid cloud.
- **Restore allied cover.** Siphon an allied Tone's Particle Wall or Legion's Gun Shield to restore part of the barrier. Spend the cast on the barrier if it is protecting several units, or on a Titan who needs to move. The barrier keeps its normal maximum and expiry.

#### Rifleman — Use the XO-16 to hold a lane

- **Interrupt a mortar setup.** Land an aimed XO-16 weak-point burst while a Mortar Titan is visibly setting up. It has to set up again before firing. Start with this one attack and check whether the window is readable from rifle range.
- **Keep the Accelerator ready through a reload.** Test carrying the current XO-16 Accelerator ramp through one reload by holding Aim. This lets Monarch stay on the same lane and resume firing as soon as the fresh magazine is in. Compare with stock ramp decay and normal reload timing before treating it as an upgrade.

Compare the Multirole options separately with one real dash charge and normal execution range. Try the Medic options with friendly NPC Titans and a LAN teammate, including overlapping Smoke and Energy Field. Try Rifleman on a live wave with ground cover, moving targets and Mortar Titans.

Any future life upgrades should carry between waves and through disembark. Actual destruction starts a fresh Titan. Retry keeps upgrades earned before the failed attempt and the existing one-time refill. Manual Resume follows the current fresh-Titan behavior. Preserve saved builds, earned rewards and permanent progression.
