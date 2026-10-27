# Manual player checks

Historical record. The owner later reported successful player testing on
2026-10-27. Use the current verification page and TODO for current status.

## Release candidate normal starts: 2026-10-27

- Restart and start a new run through Frontier Defense Expanded. Confirm wave 1,
  normal starting cash and no 5,000-coin grant. An old enabled
  `fd_rl_test_final_wave` setting must not change this behavior.
- Save during combat and between waves, restart, then manually Resume Previous
  Run. Confirm the saved checkpoint, money, purchases and permanent progression.
- The owner kept the free Titan/Core commands enabled; check their existing
  guards below. They do not authorize final-wave starts.
- Test the 0.1.0 ZIP installer on another game setup, then an update with real
  saves. Confirm the separate profile, backup, saved settings and normal profile.
- Check the actual mod-manager installation before advertising that path.
  Natural matches, controls, retries, balance and LAN remain player checks.

## Titan spawn test: 2026-10-26

- Restart the game and enter `cmd fd_test_titan` as a living Pilot on foot in FD.
  Confirm the selected Titan drops and can be entered. Repeat while owning or
  piloting a Titan; no extra Titan should appear.

## Core test command: 2026-10-26

- Restart the game. During FD, pilot Monarch or Ion with Borrowed Flight and
  enter `cmd fd_power_test_core`. Confirm Core becomes ready, then use the
  normal Core button. The command must not refill an already active Core.

## Afterburner restored: 2026-10-26

- After loading the updated scripts, check the shop footer: `Requires Flight.`,
  `Pilot combo owned.` and `Titanless active.` must stay inside their cards.
- Obtain Afterburner on Northstar with native VTOL, then on another Titan with
  Borrowed Flight. Check the 500-coin shop, free rewards and old saved ownership.
- During flight, test forward/backward/side dashes, direction changes, no-charge
  presses and repeated inputs. Dashes must spend normal charges. Steering should
  feel stronger, with normal cruise speed, flight time and cooldowns.
- Check Dash Reserve, Vector Thrusters, native dash kits and category recharge.
  Test Ion Laser Core with/without Afterburner, before/after Flight starts.
- Test landing near walls, cancelling Borrowed Flight, executions, death, eject,
  embark/disembark and changing Titans. Movement and dashes must return to normal.
- Test natural retries and Save/Resume, including older Afterburner ownership,
  once-only refunds, new runs and a second human on LAN.

## Final-wave test setup: 2026-10-26

- Restart through `NorthstarLauncher.exe`, then open Frontier Defense Expanded and
  start a new run. Confirm the map's last wave, exactly 5,000 coins and a fresh
  build. Buy upgrades, claim the opening reward and press Ready to begin combat.
- Save and use Resume Previous Run. Confirm the saved wave, purchases and
  remaining cash; Resume must not reset cash to 5,000.
- Check normal retries and final results. For a normal wave-1 new run, set
  `fd_rl_test_final_wave 0` in the console before starting it.

## Augment rework, Ronin and ground respawn: 2026-10-26

- Start fresh: confirm 44 normal augments, category counts 10/6/11/7/10 and the
  same 4x3 shop layout. Afterburner, borrowed Tripwire and borrowed Vortex Shield
  must not appear in offers/purchases. Native Ion abilities and gold Ion stay.
- Load an older run owning removed augments. Keep ownership readable but
  inactive, with no category count or key gap. Keep other borrowed keys in order,
  normal cooldowns, the nine-power cap and saved over-cap ownership.
- Try Blast Plating against Ticks/Reaper splash and ordinary bullets. Kill
  Reapers with Pilot/Titan attacks while owning a living Titan/Auto-Titan and
  check 25% shield return. Check Shield Recovery starts after five damage-free
  seconds, stops on a new hit and never exceeds full shields or heals health.
- Try Weakpoint Specialist on Titan/Reaper weak points and body hits, including
  native weapons, backup guns and gold Northstar. Check combat balance and no
  extra infantry-headshot bonus.
- Take Ordnance Scavenger and Hit and Run beside one Pilot combo. Rapid kills
  should give ordnance progress on every kill, without a cooldown or capacity
  overflow. Speed should refresh for three seconds, expire and stop on death or
  embark. Retain normal tactical and added Pilot powers.
- Check Triple Jump with physical jump presses: normal jump, native double jump,
  one extra jump, then no fourth. Land and repeat. Try wallruns, Grapple, Stim,
  ejecting, death and Titanless. Check Soft Landing on normal falls, slopes,
  slides, sideways/backward motion and near walls; no tunnel-through or speed gain.
- Fire/reload MGL at 12 rounds and Extended Ammo MGL at 16. Archer/Thunderbolt
  should hold two; Charge Rifle remains reserve-fed. Check primary weapons,
  pickups, loadout changes, death, retry/Resume, no free ammo on purchase and
  normal reserve use. Judge MGL sustained fire against the other AT weapons.
- Kill Titans normally and by execution with Execution Cover. Each killed Titan
  should leave one damaging smoke cloud; no smoke on mere doom, friendly deaths
  or retry cleanup. Check player ownership and normal smoke protection rules.
- With gold Ronin and XO-16, swing during Sword Core and watch the blade/wave
  timing in first and third person. Missed swings still shoot one wave. Repeated
  Q should return to the sword and retain backups. Check fast swings, phase,
  Core ending, death and interrupted attacks for late or duplicate waves.
- Die as a Pilot during combat on supported maps. Keep the normal respawn wait,
  then appear on valid ground without a ship or pod sequence. Check movement,
  camera, loadout and protection ending. Normal Titanfalls must still work.
- Buy the new augments, switch Titans, fail/retry and Save/Resume after restarting
  the game. Earlier purchases stay; failed-attempt purchases refund once at their
  real price. No duplicate wave rewards. Finish full matches and test LAN.

## Tone, coins and Ready follow-up: 2026-10-24

- With gold Tone, hold primary until a new enemy reaches three marks. Rockets
  should wait for a fresh Q press. Hold Q with zero/partial marks, then complete
  the lock; release and press Q again to fire. Also check rebound ordnance keys.
- Fire while dashing, jumping, flying and turning with movement upgrades. The
  pod should stay at the shoulder and each missile should use the current pose.
  Check aiming up/down, walls, normal expiry and fresh marks during a volley.
- Carry more than 5,000 coins. Use the bank, buy items, retry, Save and Leave,
  then Resume. Check cash, earlier purchases and failed-wave rollback.
- Leave fresh, between-wave and resumed breaks idle beyond one minute. Combat
  should wait for Ready and reward choices. Save while waiting and Resume again;
  check the same wave, choices and cash.
- Finish a natural victory and final defeat. Native FD results must appear,
  offer each Titan and stay until Continue returns to Solo setup.

## Less in-game text: 2026-10-24

- Check Aegis in the Titan menu: only XP needed for the next rank under the bar;
  a small fractional remainder must show 1 XP, and the cap says `Max Aegis rank`.
- Check all three shorter reward cards at 720p and 1080p. Read Titanless and gold
  Northstar/Legion fully, with no clipped lines or overlap. Rerolls stay below
  their cards; test mouse edges, keyboard/controller focus and one normal claim.
- Confirm no long second paragraph, Pilot combo sentence/counter, Pilot reward
  footer or `No category bonus` / `Two Titan effects` footer. The normal category
  progress remains; cooldowns and Pilot keys use short labels where needed.
- Confirm `Use VTOL Flight`, Encore's `half power` summary, the revised Shield
  Gate owned summary and readable Titanless benefits in the existing shop grid.
- Check normal Save/Leave and manual Resume messages during play. Failure text
  must remain clear; saves, progression and the one-Pilot-pair limit still work.

## Tone, Legion and native results: 2026-10-24

- With gold Tone, press Q with no marked enemy, then with only one or two marks.
  No rockets or cooldown should be spent. At three marks, fire Q: clear that
  target to zero when its first missile launches. Shoot it during the volley:
  new marks must remain. Each target in a multi-target volley clears only once.
- Check normal 15-second expiry on partial marks. Hit Reapers with actual 40mm
  rounds, including splash and moving targets; record any hit that fails to tag.
  The reported intermittent Reaper failure has not been reproduced in fixtures.
- Watch the rocket pod open, fire and close while aiming, turning and firing
  the primary. Rockets should leave the shoulder without clipping nearby walls.
  Kill a locked enemy during the volley; its remaining missiles should finish.
  Check the normal six rockets and eight with Rocket Barrage.
- Use Legion for several waves. Borrowed powers must stay blocked during Smart
  Core, then work by their assigned numbers after every Core ends. Check death,
  ejection, executions, Save/Resume and Core extension/extra charges as well.
- Normal shotgun blasts require and spend 35 rounds. At 34 or fewer, reload
  before firing. Start Smart Core with fewer than 35 rounds: shotgun mode should
  still fire freely. Check shotgun toggling, the existing damage ramp,
  and normal mode/Power Shot return.
  Shotgun pellets still follow your aim during Core.
- Finish victory and final defeat. Use the native FD results screen's Next Titan
  control to view all nine Titans; check XP, level/rank changes, map, difficulty,
  waves and credits. Viewing results must not award XP again. Leave it open past
  the normal map timer, then Continue to Solo setup with progress saved.
- Check mouse, keyboard and controller navigation at 720p and 1080p, older saves,
  resumed runs, retained retry XP, high ranks/caps, full matches and LAN.

## Solo distribution acceptance: 2026-10-24

- With an existing save, open first Titan selection. Saved Aegis ranks, player
  level and credits should appear during sync, then remain correct after import.
- Start a fresh run and complete all five waves naturally. Record XP before and
  after for every used Titan. Queue a different next Titan while piloting Ion:
  normal XP should still credit Ion. Check damage-shared Aegis separately.
- Victory: no automatic Kodai/new match or Northstar lobby. The report must show
  the original map/difficulty, five completed waves and all final awards. Leave
  it open beyond a minute. Press Continue: return to Solo setup with saved gains.
- Save and Leave, restart and manually Resume. Finish the run: the report should
  include both sessions. An older save without a ledger must explain the missing
  earlier totals while keeping permanent progress.
- Exhaust normal retries (two on Easy-Master, zero on Insane). Intermediate
  retries must keep their normal flow. Final defeat must show completed waves
  and earned progression, wait for Continue and return to Solo setup.
- Check physical mouse/controller Continue and readable report text at 720p and
  1080p. Check all nine Titans, fractional Aegis, high ranks and capped XP.
- On another Windows game installation with Northstar already installed, extract
  the private candidate, use Install.cmd, then use its Solo shortcut. Update it
  with a saved run and verify the backup, manual Resume and normal Northstar.
  Keep permission-pending candidates private; do not publish them.

## Ion Laser Core movement: 2026-10-23

- Start Laser Core as Ion and dash in each direction. Spend normal dash charges;
  keep firing the beam, its normal damage and its Core time/charge use.
- With Borrowed Flight owned, use its assigned number during Laser Core. Check
  takeoff and air dash, including without Afterburner. Also start Laser Core while
  already flying. Other borrowed attacks should stay blocked during Core.
- Cancel Flight during Core: fall normally, keep the beam and pay the normal
  Flight cooldown. Check both effects ending naturally, death, ejection, execution
  and Save/Resume cleanup; retain other movement locks and normal dash behavior.
- Check base and extended/extra-charge/Encore Cores, full matches and LAN.

## Normal starts and plus buttons: 2026-10-23

- Use Start New Run: begin at wave 1 with normal cash and no test message or
  forced opening shop. Earn the first Titan normally; keep three friendly Titans.
- Check upgrade + backgrounds at 720p and 1080p. Hover brightens the matching
  button and selects its description; pressing gives a darker fill. Moving off
  returns its normal color. Controller focus also highlights the button.
- Buy one rank per click/Enter/controller press. Release a mouse press outside
  to cancel. Maxed, owned or unaffordable buttons stay dim and take no payment.
- Save and Leave, then use manual Resume: retain the saved wave, cash, purchases
  and rewards. Check normal retries and a full match; check LAN separately.

## Shop and stronger rewards: 2026-10-23

- Check Upgrades at 1280x720 and 1920x1080 with mouse, keyboard and controller.
  Hover/focus must update the left description. Plus buys one rank; current
  totals and five dots update, with a single dot for the drone squad.
  Press a plus then release outside it: no purchase. Gray or maxed buttons must
  never spend coins. Recheck keyboard/controller focus and one purchase per press.
- Check all five Augment categories: four columns, three equal rows, no scroll,
  no clipped names/descriptions, gray owned/locked cards and visible bonus counts.
- On the last two installed waves, select one gold Titan card and confirm both
  effects work on that Titan. Other Titans may be offered. Gold bundles never
  appear in the shop and never increase normal category bonuses. With only two,
  one or zero unowned bundles, normal augments fill the remaining choices.
- A gold card has no reroll if every other unowned gold card is already shown.
  Test stale claims, retry and manual Resume: rewards must never be paid twice.
- Buy five Titan fire-rate ranks: spend 1,000 coins total, cap at +50%, retain
  native kits/Aegis and both backup gun effects, and do not accelerate Pilot guns.
- Ronin: all sword swings should feel 25% faster with Arc Sword. During Sword
  Core, each missed or connected swing emits one Arc Wave near the end. Check
  interrupted swings, death and Core expiry for stray waves.
- Legion: shotgun uses close Power Shot animation, full base damage and knockback,
  costs ten rounds per blast,
  supports held fire/reload and returns to the previous normal mode correctly.
- Borrowed Laser Shot: enemy hits grant 25% Core, or 50% with gold Ion, before
  charge bonuses; misses grant none. Check several Titans, shields and Conduit.
- Northstar: check +30% Railgun weak-point damage on Titans and Reapers. Only
  Titan weak-point kills cause nuclear ejection. Check ordinary infantry shots.
- Overdrive keeps +50% damage without reducing duration; Extended Operation
  keeps +50% duration without reducing damage. Check both together.
- Save and Leave during combat and between waves with active Tripwires, fire,
  drones and borrowed abilities. Resume manually and verify cash/builds/rewards.
  The October 22, 22:04:27 crash has not been reproduced. If it returns, keep the
  new log/dump; save-stage messages now show where leaving stopped.
- Check custom descriptions use one or two simple sentences; stock weapon,
  kit and Aegis descriptions must stay unchanged. Full matches and LAN remain
  player checks.

## Titan evolutions: 2026-10-22

In live play, obtain effects through gold wave rewards. The following command
checks require a disposable developer copy with development enabled. Use
`cmd fd_evolution all`, `cmd fd_evolution list`, or `cmd fd_evolution all off` there. These are
run grants, not paid augments. New Starts must clear them; manual Resume must
retain them. Check native and borrowed abilities on more than one chassis.

- Ronin: swing Sword Core at empty ground and several enemies. Each swing must
  create one Arc Wave. Phase Dash must leave visible, damaging ground fire for
  six seconds without crossing walls or stacking damage from overlapping segments.
- Legion: B toggles shotgun only when B has no custom binding. Test
  `cmd fd_shotgun` with a custom key. Hold fire for repeating blasts, ten rounds
  each; test reload, interrupted charge, normal mode switch, Gun Shield, both
  Power Shots, embark/disembark and Smart Core. Smart Core reaches 2x evolution
  damage after five seconds of firing, holds during pauses and resets next Core.
- Ion: an enemy-hit Laser Shot grants 50 extra Core points before gain bonuses;
  a miss grants none. Test native/borrowed copies, multiple victims, Core
  Conduit, meter upgrades, storage caps and firing during a Core.
- Tripwire: place four sets; only the newest three remain. Trigger, wait ten
  seconds and cross again. Destroy one pylon with an enemy. Sets must survive
  Titan deaths and wave changes, while retry and Resume restore checkpoint
  position, health, order and rearm time without duplicates.
- Northstar: Flight Core impacts create two-second cluster fields. Test a full
  volley in a crowded wave for damage, FPS and effect load. Railgun Titan
  weak-point kills must cause native nuclear ejection with correct kill credit.
  Infantry headshots, body kills and merely dooming a Titan must not trigger it.
- Tone: fire 40mm during Tracker Rockets, including target loss partway through
  a volley. Check faster rates, normal ammo, recharge and kit/Aegis rocket count.
  Salvo Core keeps its primary lock; assess larger rockets, blast coverage and
  explosion intensity without changed guidance or collision size.
- Scorch: stand in own thermite with empty shields, including Tempered Plating.
  Recover 10% max shields/sec and take no own-fire damage. Enemy/allied fire
  must not grant recovery. Heat Shield heals 20% of actual enemy damage, at
  most 5% max HP in one second across all targets, without clearing doom.
- Test Overdrive, Extended Operation, Encore, native kits/Aegis, retries,
  Save and Leave / manual Resume, full matches, other maps/difficulties and LAN.
  Check that disabling effects restores ordinary attacks and that older saves
  keep normal builds, cash, permanent progress and nine borrowed-power controls.

## Permanent friendly Titan buff: 2026-10-21

- Destroy each friendly Titan and check its independent 30-second return timer.
  Initial and retry drops must have no added delay. Keep one guard and two hunters.
- Resume an older checkpoint with a pending friendly replacement. Its remaining
  wait must be at most 30 seconds; shorter saved waits must stay shorter.

## Retired temporary final-wave testing: 2026-10-21

These older checks apply only to disposable developer copies. Live New Starts
begin at wave 1; console settings cannot enable the temporary setup.

- Start New Run and check the selected map's final wave, 5,000 run coins, a
  fresh build, one reward choice and shop time before combat. Buy upgrades and
  equipment at their normal prices.
- Fail and retry. Keep the normal retry count and rollback rules; do not grant
  another starting balance or another free reward for the same wave.
- Save and Leave during the shop break after spending coins, then Resume.
  Keep that wave, remaining cash and purchases. Repeat during combat and check
  the normal wave-start checkpoint restoration.
- In a disposable developer copy, `fd_rl_test_final_wave` selects the old start
  only when the shared development flag is enabled. Keep live development off.

## Wave payout balance: 2026-10-21

- Clear a solo non-final wave with enough wallet space. Its base payout must be
  four times the playlist base, plus the normal 100-coin bonuses when earned. Kill/damage earnings
  and upgrade, augment, drone and Armory prices must stay the same.
- In LAN, check base multipliers of x2 / x4/3 / x1 per human with two / three /
  four humans, rounding down. Dead humans still count; friendly NPC Titans do not count.
  Check joining/leaving before the next payout and native late-join catch-up.
- Spend, bank, fail and retry the next wave. Keep the completed payout and earlier
  purchases, remove failed-attempt earnings, and do not duplicate payouts on Resume.
- Check the existing 5,000-coin cap: payouts above available wallet space are still
  clipped. Assess purchasing power over a full match before further balance changes.

## Arc Trap Resume: 2026-10-21

- Resume the reported Homestead wave-5 run. The match must load without the Arc
  Trap offhand-slot error; carried items, deployed traps and sentries must remain.
- With a carried Arc Trap and deployed traps, Save and Leave during combat, then
  Resume. Check the wave-start positions, carried item order and once-only items.
- Repeat during intermission. Use, pick up and redeploy traps; check ammo, native
  equipment controls, rewards, natural failed-wave retries and a full match.
- Check LAN combat separately; this fix does not add LAN saving support.

## Augment revision: 2026-10-21

- Check 38 cards: Defense 9, Mobility 7, Firepower 10, Core 7 and Pilot 5.
  Retired cards must not be offered, rerolled, bought or claimed.
- Last Stand: first doom refills shields once; later shield damage does not refill
  them. Test 30% doomed protection with Defense, Shield Gate and Melee Repair.
  Doom drain, executions, destruction and actual-life reset must remain normal.
- Combat Strafe: compare aiming/firing movement on several Titans and guns. Check
  switching, refresh, ammo and fire rate; penalty removal is now 70%.
- Core Conduit: 10 percentage points of base charge becomes 15 before independent
  modifiers. No idle charge, extra storage or multiplied restores. Normal Cores
  need 100%; free Encore still works.
- Titanless: acquire it before and after each Pilot combo and Battery Raider.
  Keep all effects and block a second combo. Check Pilot cards/Tab and no Firepower
  contribution. Load an older run and test once-only failed-attempt refunds at
  the actual paid price. Earlier ownership must remain.
- Finish natural retry/Save/Resume, full-match and LAN checks. Component checks
  alone do not confirm these player results.

## Monarch native missile volleys: 2026-10-21

- On Monarch with Multi-Target Missiles, fully recharge and complete all six locks;
  repeat with Missile Racks for twelve. All committed shots must launch against a
  surviving target, after looking away and after a target dies during firing.
- Repeat several casts on the same Titan. Use Rearm and change upgrade states;
  do not carry an old volley count into a new cast or refill spent charge by firing.
- Release at partial locks or partial recharge. Fire fewer missiles and preserve
  unused charge. Normal Rocket Salvo and the borrowed ten-shot power must still work.
- Check normal ordnance press/release, the primary gun, charge/recharge, death,
  disembark/ejection, Core use, retries and Save/Resume. Combat and LAN remain player checks.

## Compact borrowed-ability list: 2026-10-20

- Acquire borrowed Titan powers in a mixed order. Read keys 1, 2, 3... in
  acquisition order without gaps. Check renumbering after Titan compatibility
  changes, retry removals and Resume. No Shift-number powers remain.
- Own nine borrowed Titan powers, then try buying, claiming or rerolling a tenth.
  Keep passive, backup-gun, native ability and Pilot choices available. Older
  over-cap saves must preserve all ownership but activate only the first nine.
  Check the correct native icon beside each short name.
- Check icon size, name/status alignment and one-line text at your resolution.
  Avoid the minimap, wave bar, aiming area, native abilities and teammate/buff HUD.
- Use ready, held/active and cooling powers, including Flight, Wall, shields and
  Pilot 4/5. Check countdown/refill indicators and native controls. For missiles,
  check the available count out of ten separately from locks and full recharge.
- Open/close Tab, die/eject, embark/disembark and replace Titans. The list should
  hide or switch to current compatible powers without stale or duplicate text.
- Fully charge and lock all ten borrowed missiles. Let the target die or disappear
  after firing starts: all ten must still launch. Partial locks/charge fire fewer
  and retain unused charge. Keep native shields, collision and normal cleanup.

## Save, Monarch and price revision: installed 2026-10-19

The full revision is installed and ready for player checks. Follow the
[new plan](../design/FD-Roguelike-Plan.md#save-monarch-and-build-balance-plan-2026-10-19).
These expectations replace conflicting older checks.

- Buy augments for 500 and upgrade points for 200 in normal/testing modes. Check
  displayed/current prices, insufficient cash, full ranks and stale clicks. Refund
  actual paid prices on retry, including old-save purchases at 750/300. Keep native
  Armory prices, the 1,000-coin drone squad and free reward rules.
- Use Monarch Cores before/after three upgrades and after exhaustion. Each normal
  use refills shields without custom health healing, stat or capacity scaling.
  Superior Chassis still grants its native benefit. Verify movement, dash, reload,
  health/shield capacity and health before/after uses, refresh, actual death, retry
  and old-save Resume. Encore adds half max shields; Second Wind remains separate.
- Check missile explosion radius at 1.5x baseline, hostile infantry/drone/Titan locks,
  half lock/cooldown times, normal obstruction and shields, and ability-rank stacking.
  Check ordinary/Missile Racks variants, borrowed keys, native ability retention,
  animations, gun/ammo return, failed casts and no duplicate modifiers. Monarch
  retains its tier-3 choice and cannot acquire a second copy. Offer the augment to
  other Titans only; ownership is inactive and does not count on Monarch after
  switching. Buff only tier 3 and its borrowed copy; base Rocket Salvo stays unchanged.
- Gain Monarch's missiles through the selected third Core and through a later
  unowned-upgrade roll after choosing a different tier-3 upgrade. Preserve native
  Rapid Rearm reload and Rearm missile/Siphon/dash restoration. Count 10 missiles
  per full augment volley on one/multiple enemies, fewer on partial use, and no
  accidental six/twelve-shot or per-target 10-shot augment. Keep native Monarch
  tier-3 capacities without/with Missile Racks. Check charge, HUD, real full-recharge
  time and no-lock fallback; ten missiles does not mean ten distinct targets.
- Check Save and Leave during combat and intermission, failed writes, valid backups,
  restart and manual Resume. No automatic match entry. Preserve old saves/newer
  permanent XP; retain wave-start rollback, free rewards, paid refunds and all owned
  equipment, including the newer Mortar Hunter squad without duplicate restoration.
- Play full matches and natural retries with trap, build and mixed spending. Test
  other maps/difficulties and LAN combat separately; LAN saving remains deferred.

Older pause checks below describe the previous guard. The installed revision
replaces that pause with explicit solo saving and manual continuation.

## HUD, Aegis audit and drone checks, 2026-10-18

The HUD changes, four-drone squad and save-pause guard are installed. Native
checks cover accounting, copied save paths and squad lifecycle; the following
checks still need players. Follow the [four-part checklist](TODO-Before-Player-Report-2026-10-27.md#next-work-hud-aegis-review-and-mortar-hunter-squad-2026-10-18).

- Check friendly Titan stats near the right edge in Pilot/Titan views, HUD scales
  and different resolutions. There is no Teammates heading/background. The first
  row starts with the information tooltip; that tooltip must appear above the
  stats when shown. A custom position stays fixed. Toggle it off/on, restart
  and confirm the choice stays saved.
  Keep three NPC Titan rows, numeric HP/shields, roles and overhead nameplates;
  verify native messages and buffs remain clear.
- Confirm no live Aegis HUD remains. Compare all nine Titans in the existing menus
  for fractional progress, rank changes and maximum rank, including open-menu updates.
- Compare Aegis before/after halfway, wave completion, failure/retry and final
  defeat. Earned XP must survive while summary/milestone events pay only once.
  Abandon must keep earned XP without adding victory or completion XP. Verify
  disk and fresh-process values as well as the visible menu. Save and Leave/Resume
  are now enabled; test the fresh-Pilot and checkpoint rules listed above.
- Buy the four-drone squad in Upgrades for 1,000 coins. Reject duplicate buying.
  Check mortar priority, rooftop routes, shield flanking, nearby Harvester support,
  player-owned Aegis credit and the 6-10-second ordinary Spectre-squad target.
- Damage drones or lose one/two/three/all four: a screen prompt near the Harvester
  offers free E repair, restoring four full-health drones during combat or breaks.
  There must be no world text/repair prop. Repeat/hold E without making extra
  squads; keep other Harvester interactions usable. Each new wave restores four
  full-health drones once; same-wave retries keep combat-start restoration. Test
  paid refunds/earlier-squad restoration on retry, full matches and second-player LAN.
- As Legion, use borrowed attacks and held shields while idle, spinning and
  firing the minigun. Check the original gun, ammunition/mods and normal abilities
  return after each cast. Keep normal Core/Power Shot restrictions. For a failed
  press without a new cooldown, retain the game's log: `[FDRL-POWER]` now records
  Legion client key input and server rejection reasons without extra HUD messages.

## Installed Aegis numbers and friendly EntityStatus: 2026-10-17

- Check Aegis rank, fractional XP, percentage and XP to the next rank in the
  existing menus. The live Aegis HUD was removed on 2026-10-18; Teammates now uses
  the top right. Check normal wave/match
  awards, contribution splits, a rank boundary and maximum rank on all nine types.
- Embark/disembark, queue another chassis, lose the current Titan and drop its
  replacement. Menu progress follows the inspected type and updates while open.
- EntityStatus must list only the three friendly NPCs, with stable names, GUARD/
  HUNTER roles, numeric HP and numeric shields. Damage them in combat, watch a
  destroyed row and its replacement, then retry. No human row or countdown.
- Check Pilot/Titan views, scoreboard, menus, replay, different resolutions,
  full matches and a second-human LAN game. Existing overhead nameplates stay.

## Grapple, Melee Repair and player-style names: 2026-10-17

- Buy Movement Demon beside a non-Grapple tactical. Hold key 5 at a valid surface:
  check hook travel, attachment, pull and release. Repeat beside native Grapple,
  with cooldown ranks and after death, embark/disembark and retry. Keep normal
  tactical charges, grenades and all guns. Rejected casts do not start a cooldown.
- Buy Melee Repair once. Check punches, swords, Sword Core and Auto-Titan melee
  against Titans and infantry: each enemy hit heals 5% current maximum HP, capped
  at full. Shield-only and shield/health hits heal once. Misses, blocked hits,
  friendly damage, guns and executions do not heal. Enter doom normally: healing
  stays in the doomed health pool, with doom, drain and execution vulnerability
  intact. Also buy Melee Repair while already doomed and refresh upgrades: keep
  the doomed HP cap. Check all nine chassis, shared ownership and normal retry rules.
- Check each existing friendly name in the native player-name position above its
  health/shield bar from Pilot and Titan views. There must be one integrated
  nameplate per Titan, with no separate floating text. Check long names, movement, walls, screen edges, scoreboard, death,
  30-second replacements and retries. Names stay with their slots. Keep one guard,
  two hunters and the existing initial/retry drop timing.
- Finish a match and check LAN. Native fixtures do not prove these player checks.

## Native Frontier Defense Expanded menu: 2026-10-16

Restart, then select Frontier Defense Expanded. Check the native Match Setup and
Settings headings expand with mouse, arrows and controller input.
There must be no team panels, chat or connection screen. Choose a map and each
difficulty, return and confirm the map preview/name/difficulty update. Check
long map names and the full screen at your normal resolution.

Customize must be absent, with Settings directly after Match Setup and no empty
navigation row. Opening Solo setup must stay disconnected and must not load
`mp_lobby`. Start a new FD match directly. In-match native Pilot/Titan editors
and their existing saving must still work; check saved choices after restarting.
The Customize scene-to-match route was removed on 2026-10-17 after repeated
transition failures. No game process was launched for the removal checks.

Open Controls,
Audio and Video and return. Back must return to the main menu. With a supported
unfinished run, Resume appears below Start without covering Match Setup; without
one it stays hidden and navigation skips it. Test Start New Run, replacement
confirmation, Resume, cancel and return after a match. Complete a normal match;
the automated menu fixture does not prove physical input or gameplay.

## Armory heading repair: 2026-10-17

Restart and open the native Armory. UPGRADES and AUGMENTS must appear fully to the
right of ARMORY, in the same header row, before the coin icon. Click both words
at their left/right edges; each must open its own section. The native buttons
must show hover/pressed feedback with readable text, including the three tabs
inside the custom sections. Captions must keep normal letter proportions and
the shorter buttons must stay centered in their rows. Return through ARMORY
and repeat with mouse, keyboard and controller. Native tutorials may require
dismissal before the store accepts input. Change the balance through normal
purchases or Team Reserve and check the headings stay clear of the currency.
Check the same row at the normal resolution and after changing resolution.

## Native Armory and text styling: 2026-10-16

Open Armory during a shop break. It must show the original equipment grid, art,
item details and Team Reserve immediately. Upgrades and Augments must be beside
ARMORY. Check mouse, keyboard and controller movement from equipment to those
sections and back through ARMORY; no Open Armory gate should appear. Buy native
equipment, contribute/withdraw cash and confirm native costs/limits still work.

Check neutral panels, white headings, bold ability names and gold buff values.
Drawbacks must remain clear and neutral. Inspect long text at your resolution,
including Titanless, Core Aftershock and Pilot combos. Assigned Titan keys, Pilot
4/5, durations, recharge and restrictions must stay. Confirm augments cost 750
and upgrade points 300 with testing both off and on. Check affordability, blocked
purchases and exact paid refunds on retry. Complete a normal match.

## Larger shop and augment text: 2026-10-16

Restart to load the updated menus. Open the shop and check all three tabs at your
normal resolution. On Augments, use the wheel and drag the scrollbar thumb through
the whole category. Cards must stay below the tabs and above the bottom counter.
Check the first and last rows, the single-card last row and Pilot's short list.
Change categories/tabs and buy an augment; the previous position should remain.

Use keyboard arrows and a controller to reach cards below the pane. Focus should
scroll them into view. Click an empty area or scrollbar without buying a card.
Press a card, scroll before releasing, then release: that must not purchase it.
Check long text on Core Aftershock, Titanless, Flight and Battery Raider in the
shop and three-card reward screen. Confirm all text fits and feels large enough.
Play a normal shop break/reward choice and a full match; native render checks do
not confirm physical controls or normal combat purchases.

## Loadout saving on change: 2026-10-15

Restart to load the fix. During Frontier Defense Expanded, change each Titan's general kit away
from Assault Chip, including Archon and Brute4. Also change a chassis kit, a Pilot
weapon and its mods, a Pilot slot name and the selected Pilot/Titan slots. Reopen
the menus and confirm the choices remain. Make another change while a previous
one is saving; the last choice must win. The living Titan must retain its current
kit, with the selected build used by the next drop.

After restarting again, check the main-menu kits before starting a run, then the
in-match menus, Pilot respawn and next Titan drop. Do not depend on Save and Leave
to keep loadout choices. If a natural crash occurs, check the same choices on the
next restart. Automated tests interrupt only their own disposable process; do not
deliberately crash the player's game. Test physical controls and a full match.

## Queued Titan selection: 2026-10-15

Restart the game. On Forwardbase Kodai, enter Ronin and select Monarch from the
Titan menu while still inside Ronin. Confirm Ronin keeps its body, sword, powers,
health, shields, spent ammo and augments. Complete a finisher with Ronin. The
selection should show the existing next-Titan message. The next actual Titanfall
must be Monarch, with Monarch's normal finisher and chosen kit.

Repeat with another native Titan, Archon and Brute4; select several choices and
confirm the last choice controls the next drop. Check menu edits during the shop
break and while doomed. When disembarked, an existing Auto-Titan must keep its
current build. Confirm ordinary Pilot edits, retries and new drops still work.
The automated matrix covers all nine default chassis with shared upgrades and
augments. Also check your usual kits, Prime variants and higher earned Aegis ranks
during a full match.

## Arc Grenade crash: 2026-10-15

Restart the game to load the corrected weapon definition. In a new Frontier Defense Expanded run,
raise the Pilot upgrade to ranks 4 and 5 with Arc Grenades equipped. Also switch
from another grenade to Arc Grenades at those ranks, close the loadout menus,
and repeat with Ordnance Expert. Confirm the match continues, capacity reaches
three throws, and the upgrade does not refill spent charges. Throw, recharge,
respawn and retry; check that capacity and the chosen loadout remain correct.

## Menu, Aegis and friendly names: 2026-10-15

- Check the Augments shop with mouse and controller, including focus, Up/Down,
  wheel scrolling, prices/errors and all five category rows. No duplicated names,
  clipped descriptions or bright focus fill should cover the text.
- Open the free reward menu. Its header should show category counts only. Check
  long names, Pilot/Titanless descriptions, controls and restrictions; all should
  fit inside their cards and use the same wording as the shop.
- Inspect locked and earned Aegis upgrades in selection and editing for all nine
  Titans. Check native padlocks, rank requirements, readable descriptions and no
  raw formatting tokens. Brute4 should show its real icons after unlocking, with
  no Placeholder label. Check focus on both native and custom icons.
- Complete and fail waves while using one Titan, then several. Compare permanent
  Aegis XP after the match summary and restart. Contributions split XP; fractions
  accumulate even before an integer pip changes. Retry keeps earned XP.
- Check three different friendly names from the five-name list. Their roles stay
  one guard and two hunters. Check names after death, 30-second replacement,
  retry and a supported checkpoint restore. Check full matches and LAN separately.

Shop/equipment rework (2026-10-14): restart Northstar and use Frontier Defense Expanded.

1. Open Augments. Check all five categories, all 39 cards, the current Titan,
   category counts and scrolling with mouse, keyboard and controller. Buy several
   cards; the shop stays open and keeps your place. Repeated clicks must take no
   extra money. Requirements and the one-Pilot-combo limit must block payment.
   Change Titans and confirm inactive ownership still blocks another purchase.
2. Buy an augment shown in a ready free reward. That card must change; an old
   click must not claim it. Exhaust eligible choices and check the 100-coin Cash
   Reserve. A free reward stays claimed through retries and Resume.
3. Check 750 for augments and 300 for upgrade points with testing on and off,
   including insufficient cash and actual paid retry refunds.
   Check Combat Strafe and Vector Thrusters on all
   nine Titans, kits, Aegis ranks and Cores. Keep normal abilities and added keys.
4. Place both sentries and Arc Traps in an earlier wave. Keep unused items and
   Shield Boost charges. In the next shop break, buy augments, points and more
   equipment. Damage, pick up, use or destroy earlier items during combat, then
   fail. Paid break/combat purchases must be removed and refunded once at their
   actual prices. Earlier items return to combat-start condition and charges.
   Free rewards, earlier cash, earned XP/credits and normal Titan retry rules stay.
5. Repeat failures with spending, deposits and withdrawals. Confirm no extra
   coins, duplicate items or repeated trap pulse. Check sentry owner/count/limits,
   disabled/repair behavior, pickup kills, shields and survival into later waves.
6. Save during combat, restart and Resume. Break purchases stay; combat changes
   rewind. Save between waves and check save-time choices/items. Check deployed
   traps, sentries and drones, a fresh Pilot, zero Titan meter and no used retry.
   Check full matches and LAN separately. Natural unexplained equipment loss has
   not yet been reproduced.

Resume menu check (2026-10-14): restart Northstar and open Frontier Defense Expanded.
Check that **Resume Previous Run** appears below **Start New Run**
only for a supported unfinished run. Its row and background must be hidden while
checking, with no save, or after finishing/abandoning. Navigation must skip it.
Check read-error messages and valid backup recovery without changing saved files.
Select it with the mouse and controller; check the saved map/difficulty/wave in
the confirmation, cancel once, then resume. Check the message and Back stay
readable at your usual resolution.

Code review fixes (2026-10-14): save/leave, restart and Resume, then drop/embark
Monarch. Check normal stats, Upgrade Core progression and reset after actual
death; repeat through a natural retry. With Pulse/Holo, change Pilot loadouts and
respawn, then confirm Fast Embark remains available. Edit several frontend slots,
restart and check they persist. If a real save fails, pending edits must remain in
the menu and retry on reopening/editing, with a visible failure after three
attempts. Keep the full Angel City mortar combat checks below.

Mortar Spectre crash checks (2026-10-14): restart Northstar and play Angel City
Regular. Let mortar squads begin firing, approach them so they switch to their
normal guns, then move away so they resume mortars. Confirm normal Harvester
damage, visible missiles and no inventory error through repeated switching,
hacking/death and a full match. Check that the Pilot Archer still uses its normal
Anti-Titan slot and weapon controls.

Slipstream checks (2026-10-13):

1. Restart Northstar. Sprint in a Titan before and after a dash with Slipstream;
   confirm the stronger 50% boost, three-second expiry and duration refresh without
   stacking. Test with zero and five paid sprint ranks.
2. Walk during the buff, stop/resume sprint and embark/disembark. Check other Titan
   types, native speed buffs and ordinary dash behavior during combat. Check the animated buff rows/countdowns on the right; Slipstream should show
   SPRINT while walking and return to its active color while sprinting.
3. Change a Pilot slot name and guns in the frontend, then start two runs and
   restart Northstar. Check every edited slot and the selected slot. Open the menu
   during connection; saved names/guns must remain visible while importing. Make
   a normal connected edit after import and confirm it survives a later refresh.
4. Check Shield Gate, Thrusters, Core buffs, borrowed Flight/Wall, held shields and
   Pilot Stim/Cloak/Phase timers. Cancel/release an effect, die, change body and open
   Tab: rows should expire/hide, without hiding normal native ability indicators.

Immediate credits and Pilot menu checks (2026-10-13):

1. Put SMR in Custom Loadout 1. Save/leave, restart, and start another run.
   Confirm both the menu and spawned primary show SMR. Change it to R-201 and
   back once to check an ordinary edit. Check slot selection and side-weapon swaps.
2. Watch permanent credits while gaining Pilot, weapon or Titan XP: one credit
   per actual XP point, including custom Titans. Aegis/faction XP gives none.
   Check the match cash separately. Finish a match and check there is no second
   conversion of the same XP to credits.
3. Retry a failed wave, then use Save/leave and Abandon on separate runs. Earned
   credits should remain saved. A normal exit verifies the profile; a crash can
   lose the last routine batch. Check the saved balance after restarting.

These checks cover installed shared upgrades/ownership and 200%/400% Core
storage. The [shared rework](../design/FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments)
is installed. Restart the source-built profile; test Homestead/Easy, then
Black Water Canal/Hard.

Check Pilot 1/2/3 weapon selection, including holding Shift and returning from a
Titan. Wheel and F1/F2/F3 also select Pilot guns. In a Titan, wheel/F1/F2/F3 select
guns, while 1-9 activate acquired borrowed powers without Shift-number bindings.
F1 now selects a gun; choose Titans through the loadout menu. Check matching key
release, held shield release and Fire Wall while switching between Leadwall and
Brute4's primary. With magazine upgrades and both backup guns, activate/fire/end
Barrage; repeat with scaled duration and Encore, with no backups, one backup and
both backups. Confirm the normal gun visibly returns and can fire, and native
and borrowed abilities work again after the core ends. Repeat through death/ejection/disembark; borrowed casts must stay blocked during Core.

For the 2026-10-13 fixes, equip an Alternator and MGL. Wheel in both directions
through every gun and use F1/F2/F3. Check that ground pickups cannot replace the
MGL with a normal gun, and borrowed Pulse Blade returns the same guns and ammo.
Repeat after respawning and leaving a Titan. Click Save and leave game during
combat and intermission: a waiting dialog must appear, then the main menu. Resume
and verify the checkpoint. Click Leave and abandon: return to the main menu with
permanent progress kept and no resumable run. Failed writes must show a clear dialog
and keep you in the match. Repeat clicks must not start several exits.

For the Colony crash fix, equip Brute4 with Turbo Engine, acquire Dash Reserve,
then embark, disembark and call a replacement Titan. It should have four dash
charges. Acquiring Reserve must retain the charged amount without adding a free
dash or refilling health/shields/ammo. Repeat normal combat and a full match.

For the crash/search/save-batching fixes, play Relic through wave 2 with enemy
Laser Tripwires. Friendly hunters must keep fighting without a game-logic exit.
Watch rooftop and blocked targets: hunters must recover or choose another target,
then reconsider after movement. Initial/retry drops stay immediate and destroyed
slots still return after 30 seconds. Compare stutter during sustained combat and
at wave results. Routine profile writes should be about 30 seconds apart, except
for wave results and explicit exits. Save/Abandon must keep the latest earned XP
and stats after a restart. A crash may lose the unsaved portion of that interval.
Repeat on Homestead/Easy and Black Water Canal/Hard; full matches/LAN remain open.

1. Open NorthstarLauncher.exe and choose Frontier Defense Expanded. Check all 12 map
   entries with native images/names and no test-status text, five difficulties,
   remembered selection, Back and one-click Start. Check that the feature-summary
   and credit sections are absent, leaving their space empty. Check
   visible button backgrounds, initial Start focus and Cancel Start during launch.
   Start Hard after Easy and confirm the match HUD shows Hard. Check Regular,
   Master and Insane as well.
2. Select a native Titan, Archon and Brute4. Check labels/Aegis text, correct weapons,
   hotdrop, embark, normal inputs, HUD, core use and switching back to a native type.
   During the same run, choose Tone then Brute4 in both loadout menus. The next
   drop must have Brute4's quad rockets. Try rapid changes and selecting while
   embarked: the current Titan stays the same and the next drop uses the clicked
   type. Focus/hover another setup row without clicking; selection must stay put.
   Switch back to an upgraded type and confirm shared ownership/ranks/keys/cooldowns and cash remain.
3. Confirm one Harvester defender and two attackers. Check combat, patrol/return,
   rooftop Mortar Spectres, air threats and each slot's 30-second replacement delay.
   On War Games / Regular, check that all three land clear of players and walls,
   the defender remains near the Harvester and both attackers reach the lanes.
4. Click a reward once on its icon, title, description and empty card area across
   several waves. Check all cards/controller selection: one grant, prompt close, no hover/update disruption. Dismiss with Back, reopen through Armory and
   confirm the same offers. The next wave must still require a valid choice.
5. Buy an upgrade/augment as a pilot, then call a Titan. Check immediate stats,
   shared ownership, compatibility, type switching, acquisition-order keys without gaps and independent cooldowns
   and preserved native abilities. Check the Tab strip and native scoreboard.
6. Confirm Core Reserve, Emergency Reserve, Field Repair, Emergency Thrusters and
   Emergency Activation never appear. Normal damage must still enter doom.
   Check Shield Gate's 80% reduction/3-second indicator, Flight/Afterburner and
   the separate Particle Wall. A new wall must not grant Field Repair shields.
   Last Stand must refill shields only on first doom per Titan life and reduce
   ordinary doomed damage by 30%, while keeping native drain and executions.
   Second Wind must refill shields only on actual Core use, without health healing
   or repeated-callback refills. Check death, embark and ejection.
7. Check Pilot Battery Raider: faster stealing, capacity three, increased removal/
   grenade damage and normal animation speed after an interrupted rodeo. Check
   Titanless eligibility and ownership through death/type changes/retry.
8. Check Monarch native paid upgrades/shield refills without custom health healing,
   real death reset and retained state
   through retry cleanup. Free Encore must add 50% maximum shields, capped at full,
   with no health heal, upgrade/stat step or chain. Test with and without Second
   Wind, whose independent full-shield effect remains. Lose a wave: remove its
   combat earnings, keep earlier cash/purchases/builds, and refill the first retry
   Titan once to restored health/shield capacity. Repeat a failure; check no double
   deduction or extra reward. Include purchases during combat, bank deposits/
   withdrawals, the 5000-coin cap and guest disconnect/reconnect. Clear a wave:
   its earnings must remain permanent on a later failure.
9. Finish a match and lose all retries in another. Check native results and return
   to selection. Starting another run must request replacement if an unfinished save
   exists. Confirming replacement starts fresh and keeps permanent progress.
10. On Medium/Regular or above, check wave-5 curse display/activation and the 1-coin testing
    intermission reroll restriction (normal price: 200). Other shop actions use the documented test prices.
11. On a second PC with identical dependencies/mods, use pause → LAN address and
    `connect ADDRESS:PORT`. Check separate builds/cash/rewards, reconnect, unchanged
    shared defender and correct behavior when guest/host leaves.

Close old dedicated servers before using the default 37016 port. Do not treat a
successful initialization as a completed match. Record map/difficulty, mod versions,
steps, expected/actual behavior and useful log excerpts when reporting an issue.

## Shared rework and augment expansion (0.7.0)

- Acquire up to nine borrowed Titan powers. Use consecutive keys 1–9 in acquisition
  order; verify a tenth is blocked and Pilot 4/5 returns after ejecting. Scroll Tab with
  Up/Down; inspect every owned augment without changing the scoreboard layout.
- Hold Heat/Vortex, release early and hold until timeout. Catch/refire shots,
  check the native arm animation and first-person/world shield effects;
  try native shields, melee, primary fire, phase, Flight and embark/disembark.
  Confirm all original weapons return with the same ammo/mods, including both backups.
- Cast borrowed Fire Wall on Scorch and another chassis. Check Scorch's native
  arm animation, one fire wall per press, native damage and return to the same
  active weapon. Test the normal shield/Fire Wall separately from their borrowed
  copies and confirm independent cooldowns. Test firing, reload, weapon switching,
  phase, core use and disembark during either borrowed animation.
- Cast Siphon, Laser Shot, Arc Wave and Cluster Missile on their native chassis
  and a different chassis. Check native arm/pod/sword animations, aim and one
  attack per press. Confirm Siphon restores shield on a hit and all original
  weapons return with the same ammo/mods. Test normal duplicates independently.
- Use added Pilot Pulse Blade: native kunai throw, one projectile, sonar activation,
  retained tactical/grenades, no stuck primary input and return to the same gun.
- Enter native doom with Last Stand: full shield once, unchanged doomed health,
  ordinary shield damage afterwards, no refill on repeat callback/retry cleanup.
  Actual Titan death rearms it. Executions/forced death must still destroy the Titan.
- Execute with Cover/Thief, including Monarch's battery execution: one battery
  benefit, native smoke at the finish spot; interrupted executions give neither.
  Actual Titan destruction releases five rocket drones for 30s, never on retry cleanup.
- Earn 200% with two and 400% with four distinct Core augments. Activate
  duration cores at 100/200/400%, and instant/Monarch cores repeatedly while retaining
  remaining charge. Test Emergency at 50%, Overdrive/Extended damage and duration,
  Encore once without a chain, full Second Wind on each successful activation.
- Test all three Pilot choices separately: 4/5, native tactical duplicates,
  independent cooldowns, no broken cloak/phase/grapple after death or embark,
  Phase Embark, one-combo offers/stale grants, Titanless eligibility and retry ownership.

## Exact shared-upgrade checks

- Buy five points in each row at 300 coins each, including testing; the sixth click takes no cash.
  Check immediate effects after changing type. Native kit/Aegis capacities stay
  part of the baseline. Check half-up rounding, Scorch 1/2/2/3/3 rounds, and three
  actual ordnance throws. Ordinary refresh/purchases must not refill ammunition.
- Measure Pilot/Titan sprint +10% per point, with unchanged walk/dash speed.
  Check native and added cooldown time -8% per point, including Flight/Wall and
  Pilot combos. Energy costs, active duration and cooldown-start timing stay native.
- Check Defense 15%/30%, Firepower 15%/30% and dash recharge time -25%/-50% at
  two/four compatible augments. Native difficulty modifiers still apply. Shield
  Gate and the top Defense tier leave 14% of otherwise identical incoming damage.
  Firepower covers Pilot selected-type attacks, pellets, melee, Cores, smoke,
  traps, explosions and drone attacks, with original ownership after a type/life change.
- On each difficulty, compare the HUD and actual meter: grunt 2.5% before bonuses,
  5% with five meter points. Check damage, batteries, assists/shared credit and
  reconnect/join/leave. Refills/restores/spending must not receive gain bonuses.
- Reroll each card once using its circular icon below the card. Check independent
  controller focus, repeated clicks, unchanged other cards and disabled exhausted
  buttons. Back/reopen gives fresh allowances; repaint does not. Choose one card:
  another opening/retry cannot grant another wave reward. Check native acquisition
  and category messages visibly finish in order, including interruptions.
- With 400% stored charge, a duration Core lasts four normal durations before
  other modifiers; Encore then lasts half normal, spends no charge and cannot chain.
  Paid instant/Monarch use 100% and keep 300%. Free Encore retains that charge;
  Monarch gets half maximum shields and no health heal or progression.
  Check Tab's inactive ownership and acquisition-order keys without gaps across all nine types.

## Local save and resume

- During combat, use **Save and leave game**. Restart Northstar and choose
  **Resume previous run**. Check the saved map/difficulty/wave, starting money,
  bank, purchased ranks/augments, offers and claimed reward. Late combat purchases
  and earnings must roll back; earned permanent XP must remain.
- Resume must spawn a fresh Pilot with the current selected Pilot loadout and
  normal ammunition, skip the dropship intro and start Titan meter at zero.
  A player Titan, Auto-Titan, dead body or active player effect must not return.
- Save during intermission after buying/rerolling/claiming. Resume must keep those
  choices and purchased equipment and continue at the correct next wave.
- Check Harvester health/shields, three friendly slots/replacement timers and
  supported deployed sentries. Traps/decoys and other active controllers are deferred.
- Cancel replacement: keep the saved run. Confirm replacement: start fresh. Abandon,
  victory and final defeat must prevent resume even if an older backup is recovered.
- A failed write must show an error and leave the player connected. Normal retries
  must still remove failed-attempt earnings, retain earlier purchases and spend
  one of the normal game retries. Full matches and natural failures remain manual.
- LAN checkpoint ownership, joining and reconnecting are deferred. The verified
  save-and-leave action currently supports a solo local host.
