# Monarch and Multi-Target Missiles proposal

## Monarch progression

Normal Monarch earns three selected native upgrades. Later Upgrade Cores refill shields. Evolution grants all nine native upgrades and makes Siphon mark enemies for bonus team damage. The proposed late-game Monarch grows into all five roles on the same Titan. Your starting kit and first three Core picks set which role comes online first. Further Cores add the tools for the other roles, whichever build you started with.

### Milestones to test

| Upgrade Core | Role | What Monarch can do |
| --- | --- | --- |
| 1–3 | Starting build | Earn the selected native upgrades. Ember's Multirole build can already soften a target with the XO-16, close with Rocket Salvo and finish with Energy Thief. A Medic, Rifleman, Rocketeer or Brawler start gets its own tools sooner. |
| 4 | Medic | Aim Energy Siphon at an ally to restore their shields, then Rearm for a follow-up. Siphoning an ally inside Monarch's Electric Smoke can share shields with one other ally in that cloud, once per cloud. Use the existing Energy Transfer behavior when equipped, with one shield grant per target per shot. |
| 5 | Rocketeer | All builds can use Multi-Target Missiles on their native ordnance input. Tap for aimed fire or hold to lock, using one missile supply. A visible enemy Monarch recently Siphoned locks instantly when aimed at again. Taking the stock missile upgrade gives lock-on at Core 3. Missile Racks still rewards picking a rocket-focused start. |
| 6 | Rifleman | Breaking an enemy Titan's shield with aimed XO-16 fire briefly highlights its exposed weak points for the team. Test a short delay before a projected barrier can redeploy when the XO-16 breaks it. Arc Rounds and the XO-16 Accelerator keep their stock effects when selected. |
| 7 | Brawler and Multirole | Electric Smoke briefly slows each enemy Titan the first time it enters that cloud, giving Monarch a chance to finish a doomed Titan in a choke. Executions return one spent dash so Monarch can move back to range or hunt the next target. An execution inside her own Smoke can also restore some shields. Energy Thief takes priority when it already provides that sustain. |

A late-game Monarch can shield a teammate, use Siphon and missiles to stop a Nuke Titan, pressure an exposed weak point from range, and then use Smoke to close on a doomed Titan. Each action uses its usual input and resources. Keep the selected kit effects, including Nuclear Ejection when equipped. The added progression uses ability interactions, normal shield caps and normal cooldowns.

For new Evolution rewards, try letting an enemy Siphon hit inside Monarch's own Electric Smoke trigger the same ally shield pulse. Both triggers share the one-pulse limit per cloud. The Core milestones give all five roles in either reward mode, including runs where a late Evolution card never appears. Existing Evolution rewards should keep their current effects for the lifetime the old rules already give them.

Use successful Upgrade Core activations that spend charge for progression. They still refill shields. Encore keeps its half-shield refill and earns zero progress. Life upgrades carry between waves and through disembark. Actual destruction starts a fresh Titan. On Retry, restore milestones earned before the failed attempt and discard milestones earned during it. Keep the first retry Titan's health and shield refill. Manual Resume still starts a fresh Titan life. Preserve saved builds and permanent progression.

### Additional role upgrade ideas

These are candidates for the shared Core milestones or Evolution. Each starting build can still grow into all five roles.

#### Multirole

- **Pass on spare shield charge.** If an execution would give Monarch more shields than she can hold, save some of the excess for her next Siphon on an ally. Carry one reserve at a time. This gives a ranged attack and execution run a follow-up in the support role.
- **Call out flankers.** Siphoning a Mortar unit or Nuke Titan briefly marks it on the team minimap. The mark lasts through a short loss of sight so teammates can pick it up while Monarch changes targets.
- **Save an unused Rearm refresh.** If one native ability is already ready when Monarch uses Rearm, save its unused refresh for a short window. Once that ability finishes its next use, it refreshes once. With missiles, apply the refresh after the burst ends and fire again with a new press and release.

#### Medic

- **Shield reserve.** If an ally receives more shields from a direct Siphon than they can hold, store some of the excess briefly. It refills part of their shields the next time they take damage. Allow one reserve per ally.
- **Cover a retreat.** Direct ally Siphon clears an ordinary movement slow, such as an Arc slow, so the ally can back out of a bad fight. Give each ally a short delay before Siphon can clear another slow.
- **Lend your own shields.** Hold Siphon on an ally to add some of Monarch's current shields to the normal transfer in one cast. Leave Monarch with a minimum reserve. A normal tap uses the usual Siphon.

#### Rifleman

- **Clear a line of infantry.** Aimed XO-16 fire can pass through one light infantry target into a second enemy standing behind it. Solid cover and Titan barriers still stop the shot.
- **Shoot down a mortar shell.** Give selected incoming mortar shells a readable target marker and let a short aimed burst break one in flight. Monarch can cover the Harvester while another Titan hunts the mortar team.
- **Rearm while holding an angle.** After an aimed weak-point hit, using Rearm within a short window can also load rounds from the XO-16 reserve. The rifle reload uses the same Rearm activation as the normal ability refresh.

#### Rocketeer

- **Prioritise a lock.** Sweep to tag several enemies, then aim back at the most dangerous one before releasing. Give the others one missile each when charge allows, then send the rest to the aimed target. Preview the split while holding. Use the normal even split when releasing away from the locked targets.
- **Spend a pair on a small target.** As a tap-fire variant, tap to send up to two straight rockets and keep the rest in the rack. Hold and release to commit the full ready volley. Use the same missile supply and show the committed count for both inputs.
- **Keep one lock through Rearm.** Rearm can carry the previous volley’s priority target into the next lock-on hold if it is still alive, visible and in range. Show the retained lock before release and consume it on the next cast.

#### Brawler

- **Lay Smoke across a lane.** Deploy Electric Smoke during a dash to spread one cloud along the dash path. It costs one use and counts as one cloud for slows and shield pulses. Deploy while standing still to place the normal cloud.
- **Push an enemy away from the Harvester.** A melee hit can shove a non-doomed Titan a short distance while it is in Monarch's Smoke. Limit the shove to once per target per cloud and use normal collision. Doomed enemies remain execution targets.
- **Keep cover after a finisher.** The first execution in a cloud extends its remaining life briefly. Monarch can hold that choke a little longer or back out under cover before the smoke clears.

## Multi-Target Missiles reset

Monarch's native ordnance and the borrowed power both use native smart targeting, with separate logic to keep their bursts going. Set the firing rules first, then use one volley rule for both. Keep Monarch's ordnance input, the borrowed numbered key, native visuals and the existing rack sizes. Preserve partial recharge, Rearm's normal native refill and the borrowed power's separate cooldown.

1. **Hold to lock.** Sweep over visible enemies to lock them. A completed lock stays briefly as you sweep to another target. Show completed locks and how many missiles are ready. Use one clear confirmation sound when a new target locks.
2. **Release once to fire one burst.** At release, commit the available missile count and the valid targets. One locked target gets the entire burst. Split missiles evenly across several locks, with any extra missiles assigned in lock order. If there are fewer missiles than locks, use the earliest locks that are still valid. Releasing with no valid locks fires straight where you were aiming at release. A quick tap uses the same rule. With zero missiles ready, show that the weapon is recharging.
3. **Finish the burst at a fixed rhythm.** Moving the crosshair after release leaves assignments in place. If a target dies or becomes invalid after release, its remaining missiles fly straight toward its last clear position. Keep normal collision and team safety. Spend charge for missiles that actually launch. Disembark, Titan destruction or wave cleanup cancels pending shots. Check Rearm during a burst so its refill cannot start a duplicate burst.

This changes early release. A completed lock decides where missiles go. Available charge decides how many fire. If players miss being able to fire a smaller volley at full charge, compare a version where each confirmed lock reserves one rocket and the HUD shows that count before release.

## Player testing after a prototype

- Test missiles first, before attaching a new Siphon effect. Check native six- and twelve-missile racks and the borrowed ten-missile rack. Try tap, short hold, a single target, sweeping across several enemies, partial recharge and rapid repeat casts. Compare the displayed count and targets with the actual projectiles. Try a Reaper, a target crossing cover or dying before or during release, and looking away mid-volley. Check Rearm, primary weapon return after borrowed use, keyboard, controller and LAN.
- Play full runs from several starting builds on the current wave count. Check whether long-lived Monarchs reach all five roles before the final stretch on more than one difficulty. Try them in solo and LAN. Test whether shielding allies, focusing a high-value target with missiles, and moving between rifle range and a smoke fight all stay useful once every tool is unlocked. Check both reward modes, disembark and re-enter, real Titan loss, Retry and manual Resume. If Core 7 rarely arrives in time, test combining two milestones before raising charge gain.
