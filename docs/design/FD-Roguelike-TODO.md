# Remaining work

## Player tests

- [ ] Multiplayer step 1 on LAN. Check the FD menu without settings, Multiplayer (W.I.P) with its local-play note, Host Match and Host Game, Join Match with the address examples, the new Choose Difficulty screen, the Tab join line and player count, and the pause menu Join address. Check that a friend with no profile is disconnected with the profile message and the wave does not stall. Check that a friend joining a solo run sees "This is a solo run", that a fifth player is refused, and that a bad address shows a message. Check that a multiplayer run leaves the solo saved run and Resume unchanged. See the [multiplayer proposal](FD-Multiplayer-Proposal.md).
- [ ] Multiplayer steps 2 to 6, duo first on LAN. Check that the friend can buy, change and order Titans, use Self Destruct, and order and upgrade infantry, and that rows show "Bought by". Check one Mortar Hunter squad per team, repair by either player, and the drones after the buyer leaves and during Retry. Check start coins, the wave bonus, late-join coins, normal retries ending the run, and the friend's Continue message. Judge enemy health and damage, Harvester damage and trial goals.
- [ ] Play the reworked Overdrive (10-second ramp to +50%) and Extended Operation (kills add Core time) on Ion, Northstar, Ronin, Legion and Brute4. Check that Laser Core, Flight Core hover and Barrage Core really last longer after kills, that the Core bar matches, and Ion Aegis stacking. Judge the values.
- [ ] Play Titan Slide on several chassis. Judge the slide distance, speed, steering and cooldown, and check that it does not fire on foot, in the air, during Flight Core or hover, or from a standstill. Test hold and toggle crouch binds, controller and LAN.
- [ ] Play Clear Sight in waves with smoke walls (for example Homestead). Dash through a wall and check that it vanishes for you and, on LAN, for a second player, and that the stop sound plays. Check that friendly Titans and infantry start shooting through the cleared spot. Check Cloak Drone targets inside 40 m show the outline and that it ends when you leave or the cloak ends. Judge the 40 m range.
- [ ] Play a full match with Execution Cover and kill enemy Titans as a Titan; the run must not drop to the menu with a smokescreen.nut error. Watch for the short freeze about every 30 seconds (profile sync) and in Titan voice lines; both should be gone.
- [ ] Play the [Better Titan Kits](FD-Better-Kits-Proposal.md) with the [regression checklist](../MANUAL_TEST.md#better-titan-kits). Judge the values, especially the Bulwark bar, Pulse Echo's delayed ping and the Assault Chip AI.
- [ ] Check the 500-coin augment price over a full run and judge the economy.
- [ ] Check that the Command Centre infantry Attack and Defend buttons respond every time, including clicking again without moving the mouse right after an order, during a resupply countdown and while a retry squad is pending (buttons greyed out until it lands).
- [ ] Check the new prices in Command Centre: friendly Titans 400 > 800 > 1,200 (team count) and infantry upgrades 500 then 750, in solo and LAN.
- [ ] Run the [regression checklist](../MANUAL_TEST.md). Check full matches, natural Retry, manual Resume and LAN with a second player.
- [ ] Check repeated Retry in live combat on Easy and Insane, and the feel and audio timing of Legion spin-up, Northstar charge and Tone's Burst Loader at higher Fire Rate ranks.
- [ ] Play the Monarch six-Core path in live waves and LAN: Core 4 Siphon area and Smoke, Core 5 Full Rearm and faster executions, and the Core 6 Evolution. Judge the values and whether Core 6 is reachable. Play the Expedition Multi-Target Missiles (Monarch and borrowed): controls, lock rings, the pod and rocket count, rocket speed, crowd targeting and the 30-second refill. Judge Monarch's damage without the 80% FD cut. See the [Monarch proposal](FD-Monarch-Rework-Proposal.md).
- [ ] Play Evolution trials on each difficulty. Judge whether a player who works for it finishes in one wave, and whether the Sword, Arc Wave, Power Shot, Laser Shot and Thermite Launcher hit sizes feel right. See [Evolution trials](FD-Evolution-Trials.md).
- [ ] Play the Scorch Evolution thermite (+5 seconds on gun, Firewall, Incendiary Trap and Scorched Earth) and judge the strength. Check Scorch magazine ranks reload one shell at a time. Play the Napalm Launcher and Tempered Plating shield healing in [Evolution effects](FD-Evolution-Effects.md#scorch): blast size, ring spread, frame rate with many blobs, and LAN.
- [ ] Check Ion's Laser Core dash meter, quick ground and air dashes, G and Tactical hover steering, manual Core stop and continuous wall reflections. Test low ceilings, Borrowed Flight, shields, controller and LAN.
- [ ] Check Northstar's Evolution Flight Core height control: hold Shift to climb and Ctrl to descend, with hold and toggle crouch binds, and that Space still dashes. Test controller (sprint stick click and B) and LAN.
- [ ] Check ten-soldier deliveries across all maps, including a crowded Harvester, partial landings and ground arrivals. Test purchases from a Titan, the countdown, upgrades during flight, natural Retry, manual Resume and LAN. Watch for transport solid warnings and the [cover crash](../verification/FD-Infantry-Crash-2026-11-10.md).
- [ ] Check Self Destruct beside a Pilot and the Harvester during a real wave. Confirm the blast spares allies and the Titan returns after 30 seconds. Check Legion's Smart Core shotgun, Enhanced Electric Smoke and the minimap icons. Use the [verification records](../VERIFICATION.md) for test limits.
- [ ] Test infantry Defend in live waves on multiple maps, including Attack-to-Defend and danger avoidance near the return boundary. If soldiers still drift, record the map, position, current AI schedule and target position.
- [ ] Check friendly Titan ledge recovery on Homestead and Rise. Test a hunter chasing an enemy below and a defender returning to the Harvester. Record the spot if a Titan still gets stuck.
- [ ] Check Shield Breaker in a live wave with bullets and rockets. Break a Gun Shield, a grunt shield and Particle Wall. Check the Arc Trap effect and push through the opening.
- [ ] If reproducible, record Reaper tagging failures, Legion borrowed-power failures while firing and deployed-equipment loss. Retest the [October Save and Leave crash](../history/Verification-Evidence-2026-10-27.md) with a new log and dump.

## Release

- [ ] Complete the [release checks](../release/Release-Readiness.md). Run the friends test from the 0.1.0 ZIP. Record install, LAN and internet-join results.
- [ ] Play-test `FD-Expanded-0.1.1.zip` (built and package-tested 2026-12-07; see [release checks](../release/Release-Readiness.md)), then upload it to GitHub Releases.

## Deferred

Twenty waves and wave-15/20 pacing, Side Objectives, new recruits, commander features, Wingman trial compensation and larger HUD changes require a decision. Keep retired bot plugins out.

Player-test the separate [R2Roguelike loadout change](../research/R2Roguelike-Free-Loadouts.md). Use the [inspiration review](../research/R2Roguelike-Inspiration-Review.md) for discussion.
