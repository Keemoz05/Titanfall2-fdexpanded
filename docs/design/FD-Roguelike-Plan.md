# Current run plan

## Menu repairs and backup-slot correction: 2026-11-06

The owner reported broken shop headers, Command hover, a drone affordability
problem and the wrong Pilot weapon slot. These corrections are installed:

- Shop tabs accept mouse input above their caption labels. Command controls keep
  live hit targets and paint focus from the focus event itself.
- Augment categories show no bonus description before the first two-item buff.
  Earned bonus text is green. Each category has a native icon inside its panel;
  the sidebar and card area leave room above Back and Command.
- Command purchase handlers check cash before sending a request and disable
  purchases while waiting. The server retains its normal payment and duplicate
  ownership guards. Mortar Hunters cost 1,000 coins for four drones.
- Arc Field matches the enemy Arc Titan aura: native electric-field particle and
  sound, native inner/outer radii and falloff, 40 light/150 heavy damage per
  0.3-second tick, electrical damage and shield-regeneration suppression. It uses
  native radius damage rather than scripted per-NPC hits. Friendly rodeo stays
  enabled; cleanup removes the field and sound.
- Every normal Pilot firearm is offered in **Backup** (`weapon3`). Secondary
  returns to normal firearm restrictions. Backup uses native categories, the
  selected gun's mods/features and its cosmetics. Identical carried guns are
  rejected. During normal server loadout validation, an earlier primary gun in
  Secondary swaps into Backup with its mods/cosmetics, preserving both guns.

Native pointer, payment, backup persistence/migration and Kit checks pass. See
[the verification record](../verification/FD-Command-Pilot.md). These checks do
not replace player checks for full matches, natural retries/Resume or LAN.

## One-wave field trials: design brainstorm, 2026-11-05

The owner requested a trial brainstorm with randomness, completion within one
wave and rewards for skill. This updates the older non-random, run-long trial
proposal below. It does not authorize trial implementation or card removal.
The installed popup title is now **Reinforcement Command**.

Proposed fiction: the fleet sends a field calibration order before combat. The
Pilot proves a specific technique; verified telemetry authorizes an Evolution
package, installed between waves. Hardware/payload changes need a service pod,
not just a software download. This is mod fiction, not established canon.

Proposed rules:

- Roll two eligible trials before a wave; choose one. Randomize the skill task,
  not damage, enemy toughness or reward strength. Freeze the roll on retry/Resume.
- Check the upcoming wave's actual enemies, map and loadout first. Only offer
  reachable tasks; filter traps, weak spots, reflected shots and target counts.
  Short waves get lower targets or a different trial. The scheduler/weapon event
  support still needs investigation before any task can promise availability.
- Complete the entire trial during one wave, with no progress carried to the next.
  A broken combo can be attempted again during that wave. Fail without losing
  money, upgrades or an existing Evolution; offer a new eligible roll next wave.
- Count player hits, damage and assists instead of requiring the final kill.
  Use separate living targets when specified. Team units cannot complete player
  aim/timing requirements. No deliberate damage-taking or Harvester neglect.
- Proposed Evolution use: offer trials only at the existing Evolution window and
  install after successful wave completion. The reward is the existing chassis
  bundle, once per run, rather than a random power bonus. A completion on a failed
  wave is rolled back; earlier verified rewards remain. Existing saves keep earned
  packages. Timing and replacement of gold cards still require approval.
- Provide Pilot-compatible alternatives for Titan Wingman; never require cockpit
  embark to evolve its personal Titan. Unsupported loadouts get an eligible task.

Starting targets below are discussion values, not validated balance. Each row
is a complete alternative trial, not a checklist required for the same Evolution.

| Chassis | Trial | Complete during one wave |
| --- | --- | --- |
| Ronin | Blade Circuit | On two armored enemies, land Arc Wave followed by two sword hits within six seconds of the wave hit. |
| Ronin | Breach Drill | On two armored enemies, land Leadwall damage, a sword hit and another Leadwall hit within six seconds. |
| Legion | Controlled Burst | Within one ten-second firing window, deal 2,000 armor damage while at least 70% of fired rounds hit enemies. |
| Legion | Shield Counter | Twice, block hostile fire with Gun Shield, then damage an armored enemy with Power Shot within four seconds. |
| Ion | Laser Focus | Land three Laser Shot weak-spot hits on armored enemies without a missed Laser Shot between them. |
| Ion | Return Fire | Twice, catch hostile projectiles with Vortex Shield and damage an enemy with the returned volley. |
| Northstar | Rail Discipline | Land three fully charged railgun weak-spot hits without a missed railgun shot between them. |
| Northstar | Snare Shot | Fully charge and hit two different armored enemies while each is held by your Tether Trap. |
| Tone | Clean Lock | Complete three lock-and-rocket cycles, with all three lock-building cannon shots hitting and at least one rocket hit per cycle. |
| Tone | Sonar Strike | After one Sonar Pulse, land two cannon weak-spot hits and a damaging rocket salvo on a revealed armored target within ten seconds. |
| Scorch | Fire Lane | Twice, damage two armored enemies at once with a thermite-ignited gas trap. |
| Scorch | Heat Counter | Block 500 damage with Thermal Shield, then deal 1,000 thermite damage within six seconds; complete once. |

Pilot alternatives, assigned to the active personal chassis's calibration:

| Trial | Complete during one wave |
| --- | --- |
| Armor Hunter | Land four anti-Titan weapon weak-spot hits across two armored enemies, without dying. Filter by weapon weak-spot support. |
| Moving Target | Land three anti-Titan weapon weak-spot hits while wallrunning or airborne, across two armored enemies. Filter by weapon weak-spot support. |
| Combat Relay | On two armored enemies, land a grenade hit and an anti-Titan weapon hit within five seconds of each other. |

Avoid kill races, random rare spawns, required enemy chassis, taking damage on
purpose and whole-wave no-damage rules. These reward luck, upgrade strength or
passive play too much. Core-only trials are optional later variants, offered only
when a usable Core is available. Pure hit counts need harder sequencing/timing
before they qualify for the same reward as the more demanding trials.

## Implementation and initial tuning: 2026-11-05

The owner accepted the plan, allows repeated chassis and Kits, and requires
**host-only configuration and calls** for the three shared Titan slots. Initial
balance tuning is delegated. The owner also requested Air Control at **4x native
air acceleration with no fixed 1.5x air-speed ceiling**; native physics limits and
movement locks remain. The detailed three-row reference layout below is accepted.
Challenge evolutions and every card-selection rework remain **on hold**.

Implementation is in the live mods. Focused native evidence and the remaining
player checks are in [Command and Pilot verification](../verification/FD-Command-Pilot.md).
This section takes priority over the older planning-stage status below.

The owner's later UI revision uses a centered Command popup over gameplay,
dark neutral panels, white labels and amber focus accents, following the
R2Roguelike reference. Keep the three rows and two support cards. Remove the
standing instruction/Kit-description paragraphs and show health only for
called-in Titans, including their replacement state. Infantry and Mortar Hunters
use the native FD grunt and drone icons. The shop uses the same colors and flat
navigation, with a four-column, two-row upgrade grid and no separate description
or owned-totals panel. Augment categories, cards and acquisition rules stay intact.
The later owner request removes Infantry and Mortar Hunters from Upgrades.
Only the six stat upgrades remain there; both unit purchases stay in Command.

- H shows three shared reserve rows with native chassis images, separate Chassis
  and Kit choices, and a Call In button per row. Both choices are required. Calls
  remain free. All three defend the Harvester, with 30-second automatic replacement
  after death. Choices, call state and kit cooldowns are checkpointed; older saved
  teams retain their bodies with no new Kit. A shop/pause controller route is added.
- Infantry and Mortar Hunter cards use the existing purchase handlers and prices.
  Owned cards show status/service information. Drone repairs and technician offers
  retain physical Use acceptance; infantry still arrive between waves.
- Pilot Dash uses 650-unit native speed, two 50-power charges and 100/14 power regeneration per
  second. Tap Shift to dash; held Shift retains sprint. Native impulse settings
  match the R2Roguelike reference pattern, without resetting jump budgets. Its
  seven-second recharge is independent of tactical cooldown ranks and inherited
  Titan recharge scales. Explicit restoration protects saved remaining power.
- Titan Wingman keeps the saved `titanless` ID and all earlier Pilot benefits.
  The personal Auto-Titan stays alive and keeps compatible builds, meter/Core,
  upgrades and normal Titanfall. Cockpit embark is denied. Native target finding
  skips the owner's Titan, so a server bridge starts the stock scripted rodeo at
  native mount distance. It reserves the rider slot, keeps ownership, uses stock
  climb/idle/battery/jump-off sequences and clears the slot on exit. Other friendly
  mounts retain native target finding. The bridge has a 0.75-second remount delay.
- Initial Wingman tuning: about 5% maximum shield regeneration per second while
  friendly-rodeo attached; ordinary gun armor rounds use 25% of their native
  armor damage and no critical-hit requirement, with an extra 50% on valid weak
  spots. Native anti-Titan gun damage is retained. Damaging grenades apply a
  0.75-second 80% movement/dash slow and request a native hit reaction outside
  Core, with five seconds of target immunity. Player Titans also enter native
  staggering. Add two native tactical and ordnance charges; native Grapple
  costs are halved to expand two charges to four. Do not refill on stat refresh.
- Kit tuning: Arc Field now follows the enemy Arc Titan field as recorded in the
  2026-11-06 correction above.
  Core Accelerator changes friendly damage-based gain from 5x to 6.25x. Reinforced
  Chassis adds 25% maximum health. Tether Layer deploys every 20 seconds, at most two
  live traps per body, with a 30-second lifetime. A separate native tether carrier
  preserves each chassis's own weapons and charges. Old effects clear on removal.
- The backup picker uses native categories to expose normal Pilot primary,
  pistol and anti-Titan guns. Different guns in the same category are allowed;
  identical gun copies are excluded. Retain valid per-gun mods and saved profiles.
- Fresh wave-1 preparation grants +1,000 run coins once per player. Eligibility
  closes at first combat start; retry/reconnect/Resume cannot pay it again. Existing
  saves are not topped up. The explicit wave-5 test start stays at 5,000 coins.

The command/Pilot runner is `tests/runners/Test-FDCommand.ps1`; `-Fast` uses the
existing wave-5 test launch. Results and rendered menu frames are kept under
`.fd-preparation/test-results/fd-command-2026-11-05`. Ronin's focused native attack
fixture is `Test-FDArmy.ps1 -Mode ronin-combat`. `command-final04 -OwnRodeo`
passed the normal wave-1 flow, exact 1,000-coin grant, own Ronin ride and actual
personal Guard/Follow hits. Kit and Sword Core passes are in the verification record.

## Pilot combat, command menu and field trials: 2026-11-05 (planning only)

The owner requested planning first and then accepted the proposed direction on
2026-11-05, with the layout revision below. The following section records the
planning stage. The owner later supplied the remaining answers and authorized
implementation. The installed values and current status are recorded above.

**On hold:** challenge-based evolutions and every card-selection change. Keep the
current normal augment and gold evolution cards, timing, rerolls and rewards.
Retain the field-trial fiction below as a feasible future idea only; do not add
challenge tracking, trials UI, installation logic or new acquisition rules.

**Layout accepted with reference:** the owner's attached image replaces the
single-selected-Titan/tab layout. Show all three Titan rows together, each with
a chassis image, two adjacent selectors and its own Call In button. Put Infantry
and Drone cards side by side underneath. Players must explicitly choose both a
chassis and one Kit before a new reserve slot can be called.

**Owner answers received:** repeated chassis/Kits are allowed; only the host may
configure **and call** the three shared Titans; remaining Wingman/Arc Field tuning
is delegated. The later Air Control request removes its fixed air-speed ceiling
and doubles its previous acceleration multiplier from 2x to 4x.

### 1. Pilot Dash augment

- Add **Pilot Dash** to the separate Pilot augment pool. It works with the existing
  one-combo limit, uses no combo slot and does not count toward the nine borrowed
  Titan powers. Use the normal Pilot augment acquisition paths while cards remain.
- The requested settings are **two charges**, **seven seconds to recover a charge**
  and **Shift** to activate. Proposed recharge is sequential: empty to one charge
  takes seven seconds; empty to full takes fourteen. Keep seven seconds fixed in
  the first version, outside tactical recharge modifiers.
- Dash along movement input, or forward without input. Allow ground and air use;
  keep vertical momentum and normal collision. No phase, invulnerability, damage
  or automatic extra-jump reset is included. Use native jumpjet/dash presentation.
- One accepted press spends one charge; holding Shift must not spend both.
  Shift also serves sprint. Proposed handling is tap Shift to dash and hold Shift
  to sprint, with the tap threshold and response checked before implementation is
  accepted. Preserve toggle/auto-sprint and user bindings; do not silently rewrite
  them. Native Titan dash stays unchanged. No Shift-number controls are added.
- Block dash in menus, death, embark/climb, rodeo, phase and other movement locks.
  Refreshing a build or loadout must not refill it. Save remaining recharge time
  and restore it through the existing retry/checkpoint rules.
- Show two small charge marks and the recharge beside a native movement icon.
  Proposed description: "Tap Shift to dash. Stores 2 charges and restores one
  charge every 7 seconds."

Local reference: `R2Roguelike/.../players/mp/pilot_base.set` enables Pilot dodge;
`Roguelike.Upgrades/.../_amped_shield.nut` changes drain to 50 for Double Dash.
It uses `Roguelike_Player_SetDodgeDrain` and other campaign-runtime helpers.
Its `_inventory.nut` dodge callback also resets jump state. Do not copy that reset
or assume these helpers exist in Northstar. First verify a native settings-based,
client-predicted FD dash in a disposable copy after coding is authorized. If that
cannot provide the requested movement, report the limit before choosing a fallback.

### 2. Any Pilot gun in the secondary slot

Interpret "any guns" as **all normal equippable Pilot firearms**: primary guns,
pistols and anti-Titan weapons. Keep the primary and third weapon slots. Titan
guns, temporary ability weapons and NPC-only guns are outside this proposal.

The secondary picker should browse those firearm groups using the existing
loadout menu. A rifle in this slot needs its own valid attachments, mods, skin,
ammo, reloads and weapon XP; it must not inherit pistol-only validation. Preserve
the existing loadout and profile formats where possible. Update both frontend
selection and server validation, including reconnect, respawn and manual Resume.

The installed TitanFramework `sh_loadouts.nut` validates the secondary item type
and rejects a secondary/third-slot pair from the same menu category. Expanding
the visible list alone will not work. Relax the relevant rules within FD and
retain validation of real weapon IDs and compatible attachments. Proposed first
version permits two different guns from the same category, while duplicate
copies of the exact same gun remain a separate feasibility decision because
current selection also resolves weapons by class name. Keep 1-3, F1-F3, wheel
selection and armed friendly-rodeo switching working with the expanded inventory.
Stock weapon descriptions remain unchanged.

### 3. Replace Titanless with an Auto-Titan partnership

Proposed display name: **Titan Wingman**. Retain the saved `titanless` ID so old
owners receive the replacement without losing ownership or stored builds.

Requested behavior:

- Keep a living personal Titan alive. Keep normal Titan meter earning and
  Titanfall availability. The personal Auto-Titan is separate from the three
  shared command-menu Titans and keeps native Follow/Guard commands.
- Disable cockpit embark for this Pilot, including alternative/faster embark
  routes. Friendly rodeo stays available on the player's Auto-Titan, the three
  shared Titans and another friendly player's Titan. Never eject another player.
  If acquired while piloting, use a safe ordinary disembark; do not eject or
  destroy the chassis. Defer the transition during a committed context action.
- While this Pilot is attached in a valid friendly rodeo, regenerate the ridden
  Titan's shields up to its normal cap. Stop on detach/death/invalid attachment.
  This restores shields only, grants no Core or batteries, does not revive a
  Titan and does not turn nearby Pilots into passive repair auras. Proposed:
  use one regeneration rate per ridden Titan, without stacking multiple riders.
- Pilot bullets can damage Titan armor and receive extra damage on actual native
  weak spots. Armor piercing here means Titan armor, not firing through walls,
  shields or invulnerable states. Keep native shield and weak-spot rules. Check
  each gun's armor damage rather than copying its full infantry damage blindly.
  Handle shotgun pellets, burst weapons and delayed projectiles once per event.
- Add **two tactical charges** and **two grenade/ordnance charges** to the normal
  compatible capacities. Apply the tactical increase to the equipped native
  tactical, not every extra combo power. Combo powers keep independent timers.
  Keep native ammo-per-use and recharge behavior; refresh/respawn/retry cannot
  repeatedly grant extra ammunition. Single-use or unusual tacticals need checks.
- Damaging grenade hits can briefly stun/stagger enemy Titans. Preserve native
  immunities and committed-action safety. Proposed: one stagger per blast/target
  and a short per-target immunity window, so several grenades cannot permanently
  lock a Titan. Cluster ticks must not each trigger a new stagger.

**Proposed carry-over:** keep current double Pilot health, double tactical
recharge, Amped Weapons, +50% reload rate and Hard-or-higher unlimited reserves.
The request adds buffs without explicitly retiring these. Review their combined
strength before coding. Shield regeneration rate, armor conversion, weak-spot
bonus and stagger duration/immunity still need balance values.

**Proposed build policy:** allow this owner's shared Titan collection, upgrades
and compatible effects to work on the personal Auto-Titan again. This requires
reviewing every `titanless` gate: purchases/offers, damage ownership, meter/Core,
Monarch, HUD, retry refill and Resume. Merely removing Titan destruction would
leave those features blocked. Pilot augments stay separate; the one-combo limit,
nine borrowed-power cap and older saved ownership remain. No manual borrowed-power
activation by an unpiloted NPC is promised by this rework.

### 4. Ronin Auto-Titan investigation

Treat poor melee and gunfire as a reported bug, not a confirmed root cause.
The recent `melee-selector02` evidence covers an ownerless **Ion** hitting infantry;
earlier Ronin Core activation checks do not prove normal sword or Leadwall combat.

Compare a personal Ronin in Follow and Guard with a shared team Ronin. Test normal
combat, Sword Core and the return from Core, against infantry, Reapers and Titans
at useful sword and Leadwall ranges. Include moving targets, reloads, blocked
sightlines, turns, slopes and returning to a defense post after a fight.

Inspect the inherited Ronin AI settings, native melee range/schedules, Leadwall
attack/reload conditions, Sword Block release, Core weapon restoration and target
switching. The temporary infantry-melee selector suppresses normal shooting and
uses a generic 200-unit selection check with a 1.25-second window. That is a lead
to compare against Ronin's actual sword conditions, not proof of the bug. Inspect
competition between movement, combat and Core threads before changing timings.
Require actual sword damage, Leadwall pellets/reloads and recovery after the
engagement. Do not accept "spawned", "selected a target" or "Core started" as a fix.

### 5. H command menu: ASCII proposal

Follow the owner's image: all three Titan slots are visible on one page. Each row
has its chassis image at the left, two stacked selection boxes beside it, and its
own call button on the right. Infantry and Drone cards sit below the three rows.
Reuse native fonts, buttons, icons and chassis artwork. Exact spacing may be
adjusted for readable labels and controller focus. This replaces the earlier
tabbed proposal; it does not authorize unrelated menu redesigns.

```text
+------------------------------------------------------------------------+
| MILITIA COMMAND                                         Coins: 1,000    |
|------------------------------------------------------------------------|
| [ Titan 1 ]  [ Chassis: Choose...     ]                 [ CALL IN ]      |
| [ diagram ]  [ Kit:     Choose...     ]                 In reserve       |
|                                                        Defend Harvester|
|------------------------------------------------------------------------|
| [ Titan 2 ]  [ Chassis: Choose...     ]                 [ CALL IN ]      |
| [ diagram ]  [ Kit:     Choose...     ]                 In reserve       |
|                                                        Defend Harvester|
|------------------------------------------------------------------------|
| [ Titan 3 ]  [ Chassis: Choose...     ]                 [ CALL IN ]      |
| [ diagram ]  [ Kit:     Choose...     ]                 In reserve       |
|                                                        Defend Harvester|
|------------------------------------------------------------------------|
| +--------------------------------+  +--------------------------------+ |
| | INFANTRY                        |  | MORTAR HUNTER DRONES            | |
| | 20 soldiers / shared squad      |  | 4 drones / your squad           | |
| | [ Purchase / Manage ]           |  | [ Purchase / Manage ]           | |
| +--------------------------------+  +--------------------------------+ |
|------------------------------------------------------------------------|
| H / Back: Close          Choose a chassis and Kit before calling in.    |
+------------------------------------------------------------------------+
```

Proposed interaction: H opens/closes the menu during normal Pilot or Titan play;
Back also closes it. Do not open over chat, console, reward selection or another
modal menu. Suppress gameplay inputs while browsing and restore control on close,
death or transition. This menu does not pause combat or start the next wave.
Keep existing shop/Ready access and add a menu/controller route to Command.

Each row shows health/shields when deployed, or its landing/replacement status.
New slots start with both choices unset. Disable Call until the player selects a
valid chassis and one of the four Kits; do not silently pick defaults. Selecting
one must not clear the other valid choice. Also disable Call while reserved for
delivery, dropping, deployed or replacing, with a short reason. Chassis and Kit
changes apply only to a reserve slot or its next body, never heal, replace or
change a living Titan in place. Show current versus queued choices clearly.
Retain confirmed choices for replacements, retries and Resume. No live recall,
dismissal, refunds or teleport commands are planned.

### 6. Shared units and manual initial deployment

- Start a **new run** with three shared Titan slots in reserve and no automatic
  initial drops. Call each through H. Proposed: retain free Militia-funded calls;
  this request does not introduce Titan purchase prices. Keep the maximum at
  three shared Titans, regardless of human count, plus normal personal Titans.
- All three shared Titans use **Defend Harvester** for this version. This proposed
  change replaces the older one-guard/two-hunter setup. Give them separate reachable
  posts, fight nearby threats and return after short pursuits. Do not add Follow,
  Attack Here or selectable behavior modes yet.
- Proposed chassis list: the seven stock multiplayer types, with Monarch's NPC
  abilities verified. Choose explicitly instead of random rerolls. Archon/Brute4
  remain outside this NPC list until their normal autonomous combat is verified.
- A valid initial call starts the normal drop immediately; no added cooldown.
  Use safe landing zones near the Harvester, separate drop reservations and a
  clear failed/waiting status when no safe zone exists. Calls may occur during
  combat; prevent landing on the Harvester or another reserved drop.
- Preserve **30-second automatic replacements after a deployed Titan dies**.
  Slots never called remain in reserve. Keep the selected chassis/kit on replacement
  and show the countdown in H. Manual replacement after each death is an alternative
  requiring a later choice; it is not implied by removing start-of-run drops.
- Retry restores slot deployment intent: deployed/replacing slots use existing
  retry rules with no added initial delay; never-called slots stay in reserve.
  Keep the personal retry Titan's one-time health/shield refill. Manual Resume
  restores saved slot choices, deployed state and replacement time; it must not
  convert every slot into a fresh free drop. Preserve existing native body rules.
- Store team slots once. Validate slot, run, state and revision on the server;
  reserve atomically before yielding so two LAN players cannot call the same slot
  twice. The team sees one current state. Proposed: any teammate may call a reserve
  slot; only the host edits shared chassis/kit choices to prevent competing edits.
- Old saves lack reserve flags/kits. Proposed migration: retain their recorded
  bodies and pending replacement state, with Kit None. Apply the empty reserve
  start only to new runs; do not remove an existing saved team.

The two bottom cards make H the main unit hub. They open native management
details using current ownership and transactions:

| Card | Information and actions |
| --- | --- |
| Mortar Hunters | Show buyer, living/pending count out of four, 1,000-coin purchase, target role and repair readiness. Keep one squad per player, current mortar hunting, free wave restoration and physical E repair near the Harvester. H must not grant remote free repairs. |
| Infantry | Show shared ownership, count out of twenty, 1,500-coin purchase, transport status, engineer dome and technician battery readiness. Keep between-wave delivery/upkeep and physical Use acceptance. Combat purchases remain pending until preparation. |

The shop may retain shortcuts opening the matching unit card. Both routes must
use the same server purchase and state. Do not charge/spawn twice or create a
second squad. Mortar Hunters keep hunting mortar threats and infantry keep their
existing autonomous defense; "Defend Harvester" is the shared Titan order in this
scope. No new commandable unit families or remote battery service are included.

### 7. One support Kit per shared Titan

These are command-unit Kits, separate from stock player kits, Aegis and the
player's augment collection. One chosen Kit per shared Titan. Keep None only as
the legacy state for old saved bodies; new reserve calls require one of the four
Kits, explicitly selected by the player. Free selection is retained for now,
locked to that body until death.
They must not overwrite native chassis abilities or player kit descriptions.

| Kit | Requested effect and proposed first tuning |
| --- | --- |
| Arc Field | An electric field damages nearby enemies. Start from the native Arc Titan visual/field behavior, verify friendly use, then tune radius/damage; no ally or Harvester damage and no stacked permanent stun. |
| Core Accelerator | Faster earned Core charge. Proposed +25% to existing damage-based gain: the friendly 5x rate becomes 6.25x, applied once. No free timer charge or multiplication of restored/flat charge. |
| Tether Layer | Periodically deploy native tether traps near reachable combat/defense ground. Proposed one every 20 seconds, at most two live sets per Titan, expiring after 30 seconds; no deployment during landing, phase or committed actions. |
| Reinforced Chassis | A greater maximum health pool. Proposed +25% to the chassis baseline; keep native shields, doom and executions. Recalculation must not repeatedly heal; retry and Resume preserve the correct health fraction. |

Track kit cooldowns, source credit and effects by slot/body. Death removes its
field and traps; a new body cannot inherit abandoned effects. Restoring a save
must not duplicate them or reset cooldowns to grant an immediate extra deploy.
Native tether counts and shared-team density need a practical combat check.

### 8. First wave starting grant

Provide **1,000 run coins per player once at the initial wave-1 preparation**,
before opening purchases. Proposed meaning is a +1,000 grant, rather than setting
the wallet to 1,000 or changing permanent profile credits. Do not use a cash top-up
that can be repeated by spending below the target.

Track grant eligibility by player/run and include the consumed marker in saves.
Keep it outside failed-attempt combat earnings so a wave-1 retry preserves the
remaining cash and purchases without granting again. Resume, reconnect, repeated
preparation callbacks and banking cannot repeat it. Proposed: a first join during
initial wave-1 preparation qualifies; first joins after that phase do not. The
explicit wave-5/5,000-coin test run keeps its 5,000 budget and gets no extra grant.
Old saved runs keep their recorded wallet and receive no retroactive payment.

### 9. Evolution alternative: Militia field trials

**Owner decision: ON HOLD.** The fiction sounds feasible, but no challenge-based
evolution or card-selection work is part of the current implementation scope.
Everything below is retained future design only. Keep existing reward behavior.

**Recommendation for discussion:** the Titan OS records combat telemetry for
experimental Militia upgrade packages. A field trial proves that the chassis,
weapon and Pilot can use a package safely. Once enough data is verified, a fleet
uplink sends the combat software and support crews service the hardware between
waves. Physical changes can arrive as a sealed service package in the Titanfall
pod. This is proposed mod fiction, not a claim that evolutions are established
Titanfall canon. It explains earning upgrades through use without magical cards.

Keep the existing name **Evolution** if desired; radio and short UI text can call
the process "Field calibration". Software can explain improved tracking, firing
control or power routing. New thermite payloads and railgun warheads need the
hardware/service explanation; a download alone cannot supply ammunition.

Suggested loop:

1. Show a chassis-specific trial and progress from the start, accessible from a
   small Command-menu Field Trials page if this alternative is selected. No random
   challenge assignment, extra loot currency or hidden prerequisites.
2. Record useful normal play. Prefer credited damage, hits and assists to final
   kills; use the actual source chassis. Include the owner's personal Auto-Titan
   contribution, especially for Titan Wingman, and exclude unrelated team units.
3. Proposed timing: record data throughout the run, but certify/install no earlier
   than the existing last-two-wave evolution window. This preserves the current
   endgame power timing. Longer twenty-wave pacing needs separate tuning.
4. Once the trial qualifies, use a short OS line and a between-wave installation
   notice. Suggested text: "Combat data verified. Upgrade package ready."
   Prefer automatic installation at preparation, with no replacement card picker.
5. Keep the existing evolution bundles/effects. Grant each earned package once,
   using shared ownership and chassis compatibility. Do not add Monarch, Archon
   or Brute4 evolution effects as an unstated part of this acquisition change.

Example trial themes below are proposals; counts and damage thresholds are unset.
Each can have several valid routes so short maps, allies and enemy composition do
not make it impossible. Do not require an evolved effect to earn its own package.

| Chassis | Trial theme | In-world explanation |
| --- | --- | --- |
| Ronin | Land sword hits and Arc Waves across several engagements. | Servo calibration and Arc Wave discharge timing; serviced phase-exhaust hardware supports the fire trail. |
| Legion | Maintain accurate fire during heavy engagements and use Power Shot. | Feed-system stress test, close-range fire-control calibration and shotgun ammunition package. |
| Ion | Land Laser Shots and use Tripwires against enemies. | Capacitor telemetry supports stronger Core routing and tripwire rearming. |
| Northstar | Land railgun weak-spot hits and damage enemies during Flight Core. | Targeting calibration, serviced cluster payloads and special railgun warheads. |
| Tone | Build locks, land Tracker Rockets and use Salvo Core. | Faster targeting/fire-control processing and upgraded missile payloads. |
| Scorch | Deal thermite damage and block enemy damage with Thermal Shield. | Heat-recovery calibration, protective shielding and serviced thermite systems. |

Save progress and completion per run; retry removes failed-attempt challenge
progress, while retaining earlier verified progress and already earned packages.
Installation must remain once-only across retry/Resume, matching existing reward
retention. New Start resets trials. Existing saves keep their earned evolutions.
If introducing trials into an older run, begin new tracking at its next safe
preparation and provide a reachable remaining-run route; never remove an earned
package or guess unrecorded historical damage.

The scope of "remove card selection" is still open. Recommended first step:
replace **gold evolution cards only**, keeping normal wave augment rewards and
their once-only markers. Removing all augment cards also needs a replacement for
normal wave rewards, build access and cash fallbacks. A later whole-cardless design
could deliver standard upgrades through the Armory and earned supply orders, but
must define equivalent access and prices before retiring the approved card menu.
Do not enable two sources that can award the same evolution twice.

### Implementation order and acceptance after approval

1. The owner accepted the direction and supplied the three-row layout. Resolve
   repeated chassis/Kits, LAN configuration permissions and delegation of unset
   tuning before implementation. Shift/sprint handling, retained Titanless buffs
   and automatic replacements follow the accepted proposal. All trial/card work
   stays on hold and is not a prerequisite for this scope.
2. Isolate the Ronin report and verify Pilot dash feasibility in fresh test copies.
   Then handle the starting grant, expanded secondary validation and Pilot changes.
3. Implement shared reserve-slot state and save compatibility before connecting
   the approved H menu. Add manual calls, defensive posts and one Kit per slot.
   Route existing squad purchases through the same state. Do not add field trials
   or change any card-selection behavior.
4. Test actual native movement/charge timing, every Pilot gun family in secondary,
   safe disembark/embark denial with allowed rodeo, shield regen, real armor and
   weak-spot damage, grenade stagger/recovery and Ronin sword/Leadwall hits.
5. Check repeated/racing calls and purchases, three-slot limits, kit stacking,
   blocked landing, death/replacements, never-called slots, wave-1 grant and bank
   rollback, old/new saves, normal retries, manual Resume and a second-human LAN
   session. Use fresh `.fd-preparation/testing` copies, keep reusable checks and
   results under `.fd-preparation/test-results`, then remove temporary copies.
6. Player checks cover Shift/sprint feel, visible H layout and focus, combat balance,
   defensive navigation, full matches, natural retries/Resume and LAN ownership.
   Source inspection or startup alone does not prove these results. Update current
   feature docs and changed-source manifests only when implementation is present.

## Test launch and rodeo repair: 2026-11-05

The fast test launch skips the client dropship and countdown effects as well as
the server intro. Spawn the Pilot on the selected ground point with normal
controls. Allow the opening reward when gameplay is active even if the native
menu stack still contains a closed frontend menu. Claiming that reward must
reach the normal shop and Ready control, and Ready must start enemy spawning.

Ownerless team Titans use their chassis voice. Their default NPC loadout voice
is BT, which lacks multiplayer rodeo/status aliases. Check real sound aliases,
and send the friendly-mount welcome directly to the rider from the native rodeo
start callback. A short retry allows urgent chatter to finish while the rider
remains attached. Keep the three Titans' existing combat and replacement rules.

## Fast test starts and Militia combat changes: 2026-11-04

### Test run and Pilot mobility

- Make `fd_test_run` use one launch path from Main Menu and Frontier Defense
  Expanded. Start on the selected map and difficulty as soon as the profile and
  save checks pass. Keep the replacement confirmation for an unfinished run.
  Use the saved active loadouts and skip the opening Titan selection and dropship
  intro for this launch. Skip the usual 14-second Harvester briefing wait.
  Land in the wave 5 preparation phase with 5,000 coins and the normal shop,
  reward and Ready controls. A shorter map uses its last wave.
- The original player log shows a test launch connecting at 20:46:33, opening Titan
  selection at 20:46:38 and seeding wave 5 at 20:47:28 after the intro.
  The exact console error is unconfirmed. The current command can race the
  saved-run scan that starts when it opens FD setup, and native menu opening
  asserts if a dialog is already active. Reproduce with the visible console and
  test both entry points with and without an unfinished save. Reserve one
  request across async checks and clear it on cancellation or failure.
- Replace Soft Landing with **Air Control**. Use the existing saved augment ID
  so current owners receive the replacement. Start tuning at double normal Pilot
  air acceleration and 1.5 times normal air speed. Remove the landing momentum
  effect. Apply the new effect only to Pilot movement and respect temporary
  native movement controls during rodeo and scripted sequences. Check acquisition,
  respawn, disembark, loadout refresh, retry and Resume.

### Militia Support Squad

- Use **18 riflemen, one shield engineer and one Titan technician**. Each carries
  an R-201 and an Archer. Pick the Archer for visible Titans and Reapers when a
  usable shot is available. Switch back for infantry or when the heavy target is
  lost. Keep the native lock-on, reload and attack behavior. Keep one shared
  1,500-coin purchase and the existing upkeep and role services. Read old
  nine-slot checkpoints, preserve the retained roles and their state, and add
  the new slots to the next safe preparation delivery without a second charge.
- Use a matched pair of ships with separate safe flight and unloading paths
  and a shared arrival time near the Harvester. The native zipline path has
  six seats per ship. A full roster uses two paired deliveries, with 6+6 and
  4+4 soldiers. A single 10+10 pair needs a verified ramp or ground unload.
  Track each ship's manifest separately. Keep undelivered slots pending if
  combat begins. A hard failure before any soldier deploys can refund once.
- Use the yellow dome look from `R2Roguelike`'s `_elites.nut` for the engineer.
  Its reference shows the yellow `xo_shield` model. The FD dome hides that
  model and uses team-colored effects. Tint only the engineer's dome and keep
  its existing stationary placement, eight-second duration, 45-second cooldown
  and collision rules.
- Reproduce the soldier bump and record the role, map, active schedule, nearby
  hazards and movement goal. The current code allows cover and danger
  displacement, and its human navigation snap checks reachability without an
  explicit Harvester clearance check. This is a lead. If the goal or cover node
  is inside the collision area, enforce a safe offset and reassign stalled posts.
  Give 20 soldiers separate reachable posts in staggered rings. Keep genuine
  danger reactions and check whether technician approach has the same issue.

### Friendly Titans

The ownerless Titans have two layers. The guard patrols around the Harvester and
returns when it strays too far. Two hunters look for reachable attack points
and temporarily skip targets they cannot reach or shoot. Chassis AI chooses
shots, abilities and melee. FD helps with nearby infantry aim and Core target
selection. Damage earns Core at five times the normal rate. Offensive Cores
favor visible Titans, Reapers or groups of three or more infantry in range.
Monarch can use Upgrade Core as soon as it is ready.

Add a brief melee priority for the three team Titans against enemy infantry
within a clear native swing. Reuse the native melee schedule and validate range,
height, facing and obstructions. Resume the previous heavy target or defense
order after the swing. Verify actual melee hits across chassis and keep flight,
active Cores and other committed actions in control.

Route stock Titan OS lines from the speaking team Titan. The stock Auto-Titan
route requires a player owner, and FD already attempts spatial combat and Core
lines. Check each resolved voice alias and whether it plays in a live match.
Give rodeo and critical status priority and share a cooldown across the team
for routine chatter.

| Event | Stock voice to verify |
| --- | --- |
| Engages infantry, one Titan or multiple Titans | `autoEngageGrunt`, `autoEngageTitan`, `autoEngageTitans` |
| Hostile or friendly Pilot mounts the Titan | `rodeoWarning`, `allyRodeoAttach` |
| Enemy rider is knocked off | `killEnemyRodeo` |
| Takes critical damage or enters a doomed state | `briefCriticalDamage`, `doomState` |
| Core ready or activated | Chassis weapon dialogue fields |
| Friendly Pilot or Titan helps, or target goes down | `assistedByFriendlyPilot`, `assistedByFriendlyTitan`, `elimTarget` |

Use fresh test copies for launch, movement values, old checkpoint loading,
paired transport cancellation, weapon switches, dome cleanup and real melee
hits. Player checks cover both visible console entry points, air handling,
Harvester navigation, paired arrivals, audible callouts and LAN combat.

## Friendly combat AI: 2026-11-03

The owner selected AI repairs for the three team Titans, the personal Auto-Titan
and the existing infantry squad. Paid army training was removed. The squad keeps
its one-time 1,500-coin purchase, existing health, free wave upkeep and support
cooldowns. No new army purchase, progression field or save migration was added.

Friendly NPC Titans earn **5 times damage-based Core charge**. Infantry and Reaper
damage now qualify as well as Titan damage. Piloted Titans, enemy Titans and flat
Core grants retain their normal rules. There is no timer that grants free charge.
Native Core-in-use checks, earned-charge caps and existing player builds remain.

The personal Auto-Titan can use its normal abilities and Core without Enhanced
Auto-Titan. Native weapons still control normal ability cooldowns and use checks.
Follow and Guard retain native movement; only flight chassis receive flight
schedules. A ready offensive Core gets priority over a held normal offhand when
the target fits: a visible Titan/Reaper or at least three visible infantry close
together, within the weapon's native range. Monarch uses its configured Upgrade
Core as soon as ready, including its owner's saved Monarch progression. NPC-safe
native Smart Core and Upgrade Core sounds prevent player-only sound errors.

Friendly Titans aim directly at nearby small enemies, prefer useful close shots
and keep nearby heavy engagements. Infantry prefer visible Harvester threats;
the anti-Titan specialist selects Archer by inventory type, then returns to the
rifle for infantry. Separate friendly rifle/Spitfire variants improve bursts and
damage without changing player or enemy guns. Rifle damage is 18/10 near/far,
with 2/1 against heavy armor; Spitfire is 22/12 and 4/2. Native Archer damage stays.
Cosmetic reactions no longer repeatedly interrupt support-squad combat; native
danger avoidance, cover, grenades and dialogue remain. The owner approved using
the stock Militia grunt model for technicians after the Pilot model failed a
native movement/firing comparison. Their battery role and 750 HP remain.

Initial/retry Titan drops, three team slots, guard/hunter jobs, 30-second
replacements, retry refill, saving and manual Resume keep their existing rules.
See [verification](../verification/FD-Friendly-AI.md) for native evidence and the
remaining player checks across early/late waves and difficulties.

## Early Master grunt damage: 2026-11-02

The owner approved reducing enemy grunt damage on **Master waves 1-3** after
reporting fast Harvester and Auto-Titan losses before builds develop. Enemy
grunts no longer receive the Master playlist damage multiplier against friendly
NPC Titans, including personal Auto-Titans. Their damage to the Harvester's
shields and health is halved after the existing weapon-specific calculations.

The rule uses the current zero-based wave index (0-2), so the same reduction
applies on retries and manual Resume without new saved state. Player Pilots and
piloted Titans keep their existing incoming damage. Other attackers, other
difficulties and waves 4 onward keep their existing damage rules. Spawns, rewards,
friendly replacement timing and player builds are unchanged. Unit management,
army investment and side objectives remain design work; pilotable friendly
Titans remain a possible future feature.

Focused checks use `tests/runners/Test-FDGruntDamage.ps1` and its native fixture.
The `grunt07` pass completed 101 native assertions, using a controlled 2.5 damage
multiplier only in its temporary copy. See [verification](../verification/FD-Grunt-Damage.md).
Player testing must establish early-wave survival, crossfire pressure and the
transition to wave 4; component damage checks cannot establish combat balance.

## Separate R2Roguelike loadout access: 2026-11-01

The owner authorized a small code change in the separate campaign mod to allow
direct Titan kit choices. All registered kits are available in Run Setup, and
the existing second-kit screen uses unlimited Previous/Next browsing. Its normal
reward timing remains. No FD code or saves changed. See the
[change and verification notes](../research/R2Roguelike-Free-Loadouts.md).

## R2Roguelike inspiration and simpler builds: 2026-11-01 (planning only)

The owner played the separate `R2Roguelike` campaign mod and wants inspiration
from visible effects, useful movement, smarter combat choices, two-kit synergy,
distinctive enemies and dropped batteries. They prefer fewer effects and direct
control over the Titan/loadout and strategy. Avoid importing its chip inventory,
energy budgets, many equipment stats, hidden status interactions or random access
to the desired loadout. Repeated campaign story/boss order is also a drawback.

Liked examples: Chain Reaction, Rocket Machine Gun, Rearm and Reshield, From the
Heavens, Ion pylons, First Class Flight, 500kg Missile, Inevitable Pain, Perfect
Technique, Phase Ammo, Flamethrower, 1+1 SALE and Tone Hack. These are preferences
for discussion, not a selected implementation list or a new ownership limit.

The [inspiration review](../research/R2Roguelike-Inspiration-Review.md) records
activation instructions for Hack/pylons, effect triggers, five registered elite
types, battery-drop rules and a comparison with installed stock Northstar files.
It separates baseline changes from chip effects and already-stock behavior.

Proposed direction: choose the build foundation, use fewer visible behavior
changes, and vary enemy roles/waves. Full second-kit switching, elite variants,
battery rewards and specific augment adaptations still need a concrete scope.
Keep current native abilities, shared ownership, older saved powers, the nine
borrowed-power cap, prices, saves/Resume, retries and approved menus. No installed
augment is retired and no gameplay/layout change is authorized by this review.

## Main-menu test run command: 2026-10-30

The owner requested a simple console entry for the former wave-5/5,000-coin test
environment. Enter **`fd_test_run`** at the main menu. The registered UI command
opens the existing FD setup and starts a fresh run on its selected map/difficulty.
It uses the normal profile/loadout readiness and saved-run replacement checks;
Cancel keeps the previous run. The replacement dialog explains the test start.

Only the validated launch arms a non-archived request. The server consumes it
once, starts at wave index 4 (wave 5), grants exactly 5,000 run coins without
skipped-wave payments, and keeps the opening shop/reward/Ready flow. A shorter
map uses its last available wave. Normal retries, purchases, saving, permanent
progression and manual Resume remain enabled. Resume never reseeds the balance.
Normal Start, Resume, launch cancellation/failure and return to the main menu
clear the request. The command is ignored during an active match or launch.
Old `fd_rl_test_final_wave` settings and both developer gates remain disabled in
the live build; the explicit command is independent of those older test settings.

Focused native coverage uses `tests/runners/Test-FDTestRun.ps1` and
`tests/fixtures/fd_test_run_verify.nut`. The `test-run07` native pass verified the
command, exact wave/cash, purchases, checkpoint restoration, cancelled replacement
and a subsequent normal wave-1 Start. See [verification](../VERIFICATION.md).
Player checks still cover entering the
command in the visible console, natural combat/retries and saved-run continuation.

## Numbered profile labels: 2026-10-29

The owner requested **Profile 1**, **Profile 2**, and so on for all profile labels,
including existing saves and the FD setup screen. Use catalog order for stable
numbers; profile deletion is still unavailable. Remove the repeated **Current
profile:** line from the Profiles dialog and retain **(Current)** on its selected
button. Keep the Normal Progression/Fully Maxed creation choices and save data.
Existing stored names can remain in their records; display the numbered labels
without a save migration or an extra catalog write.

## Blank main menu repair: 2026-10-29

The player's startup log showed a UI compile error in `fd_rl_profiles.nut`.
The new profile code passed untyped JSON fields into typed functions and assigned
them to typed variables without `expect` checks. This stopped the whole UI VM,
leaving only the background video. Add the required string, table and integer
checks, including the profile creation marker validator.

Native testing also found that Fully Maxed creation read empty XP caches in the
disconnected frontend. Read the same native XP datatables directly, using the
native 99-generation Titan/weapon/faction caps and weapon row-to-save mapping.
Keep normal credits, fresh statistics, existing save paths and manual Resume.
Do not initialize a connected lobby or change the approved menu layout.

The reusable native profile/menu check passed first choice, both profile modes,
profile switching, visible FD setup controls, server/client compilation and a
comparison with native XP limits. The 15 disk/UI mock checks passed too. Evidence
is under `.fd-preparation/test-results/fd-profiles-menu-2026-10-29`, with the final
native pass in `fix07-*`. Temporary profiles were removed. The player still needs
to restart the game and confirm the menu and their existing Current Progress;
these checks do not establish physical controls, full matches or saved-run play.

## Purchasable infantry squad and dropship delivery: 2026-10-29

The **Militia Support Squad** is installed. The owner approved implementation,
compatible native human model choices, **1,500 run coins**, free upkeep once per
genuinely new wave, role health, and the support values below. The squad uses the
empty eighth tile in **Upgrades**, beside Mortar Hunter Drones. The approved menu
layout is retained. See the [unit catalog](FD-Unit-Catalog.md).

### Purchase and shared ownership

One buyer pays for **one nine-person squad for the whole Militia team**. The
shared slot is reserved before payment without yielding, so repeated or competing
requests cannot charge twice. Every player's shop shows shared ownership and the
living/pending count. The purchase is available to Pilot builds, including Titanless.

The buyer's identity is retained for payment and damage/Aegis attribution. Their
death, embark, Titan change or disconnect does not dismiss the squad or reopen
the purchase slot. While that buyer is absent, the squad keeps fighting without
assigning their credit to another player. Credit resumes when the buyer returns.
Spawned damage retains its source context. Support may help any friendly Titan.

### Roster, appearance and weapons

| Count | Role | Model, equipment and health |
| --- | --- | --- |
| 5 | Riflemen | Native Militia rifle grunt, R-201, 500 HP each. |
| 1 | Heavy gunner | Shield Captain model, Spitfire, 1,000 HP. |
| 1 | Shield engineer | Generic Geist Pilot model, rifle, 750 HP; native dome shield. |
| 1 | Titan technician | Militia grunt model, rifle, 750 HP; accepted battery service. |
| 1 | Anti-Titan specialist | Militia rifle grunt model, rifle and Archer with native NPC switching, 750 HP. |

Dedicated AI settings preserve stock/enemy grunts. Role health is reapplied after
native deployment, so the cosmetic model and difficulty callbacks do not replace
it. Native human animation compatibility takes priority over a distinct costume;
no story characters, robot model swaps, equipment pickup or role transfer are added.
The technician uses the native overhead battery icon rather than a collectible prop.

All living, deployed soldiers receive always-visible green native minimap dots
for Militia players. Reserved passengers and corpses do not receive extra deployed
markers. The ready battery icon is separate. Effective visibility for late joins
and all human teammates remains a player/LAN check.

Every role can throw ordinary native frag grenades. A dedicated friendly behavior
selector enables the native grenade schedule while keeping MP cover, movement,
melee, hazard avoidance and combat. One rotating three-second opportunity prevents
a nine-soldier volley; a successful throw imposes an additional 18-second role
cooldown. Native range, safety, trajectory, animation and weapon cooldown rules
still apply. Battery work takes priority over grenade opportunities. Cooldowns
survive soldier replacement, retry and Resume. Stock enemy selectors are unchanged.

### Dropships, upkeep and casualties

Initial delivery and replacements happen **between waves**. A combat purchase
stays paid and pending until a preparation phase. There are no casualty-triggered
combat flights, minimum casualty thresholds or 60-second replacement loops.

A full roster uses **two native dropships, five passengers then four**. Each ship
has at most six native zipline seats. Up to six replacements use one ship; seven
or eight use two. A fixed reserved manifest prevents later casualties joining an
airborne batch. Surviving soldiers remain in place. At each genuinely new wave,
heal survivors and mark missing roles for one free replacement batch. Repeated
pre-wave callbacks do not heal again. A full wipe retains ownership but waits
until the next new-wave preparation phase.

Routes are checked near the Harvester for flight clearance and human navigation
at every dismount point. Dispatch pins the checked animation and route rather
than searching again. New arrivals walk to separate nearby defense posts; there
is no silent ground-spawn fallback for transport failure. Native ships leave after
unloading. Flight waits are bounded at 35 seconds per ship, and combat start
cancels unfinished arrivals while retaining undelivered slots as pending.

No safe route leaves a visible pending order for a later preparation opportunity
without blocking Ready. A hard transport failure before any successful dismount
returns the original fee once and clears ownership. Partial delivery retains the
purchase and only its undelivered roles remain pending. A soldier killed after
deployment is a combat casualty, never a reason for a full refund.

Death removes the living role, minimap marker and support availability; corpses
are bounded to ten seconds. Other soldiers do not inherit specialist equipment.
Friendly Militia damage is blocked; enemy attacks and world hazards remain lethal.
The squad is not registered as wave enemies and cannot hold up wave completion.
Native no-weapon-drop flags prevent equipment farming.

### Autonomous defense and native dialogue

The squad defends around the Harvester using distinct reachable human navigation
goals: riflemen/heavy about 420 units out, specialists about 280. Native combat,
cover, weapon handling, awareness, reloads, melee and immediate hazard reactions
remain in control. Nearby fights can interrupt movement; periodic goals draw
soldiers back from long pursuits. Technician approach/service temporarily owns
its movement goal. Survivors are not teleported to a player or replacement ship.

The normal NPC spawn path retains installed multiplayer Militia sighting and
friendly-proximity dialogue hooks and their gates/cooldowns. Campaign chatter
controllers are not copied into FD. Physical model gestures, chatter variety,
covering fire, stuck-route recovery and avoidance of the existing three friendly
Titans still require player checks on each map. No claim of all-map navigation
support is made from Homestead fixtures.

Player commands are deferred: no Follow Me, Defend Here, leader takeover, command
menu or new squad-command key. Native Pilot abilities, parkour, autonomous Titan
piloting, Pilot healing, Stim and overshields are not part of this purchase.

### Automatic dome shield

The engineer deploys a native dome when at least two soldiers within 700 units
have taken hostile/world damage during the last four seconds. Duration is **eight
seconds**, with a **45-second** role cooldown. The independent projector survives
engineer death until its original expiry. A restored active shield receives only
its saved remaining duration; replacing the engineer does not refresh cooldown.

The installed native bubble blocks bullets in both directions and radius damage,
damages enemy contacts and restricts enemy Titanfall nearby. These are native dome
rules, not a one-way firing wall. Practical placement/protection and friendly
firing interactions remain player checks. It consumes no borrowed-power slot.

### Technician battery offers and Use acceptance

The technician selects the lowest-health eligible friendly player Titan,
Auto-Titan or team NPC Titan within **1,200 units of the Harvester**, below **60%
health**, with useful health restoration available. It approaches a reachable
side point; unsafe, interrupted or unreachable offers cancel with backoff. Offers
expire after 20 seconds. A native ready icon and brief approach/Use hint identify
the technician and the current offer.

No proximity heal is allowed. The player must **tap the current Use binding**
(normally E) while looking at the technician, within 320 units; technician and
patient must be within 260 units and the Titan moving below 100 units/second.
Acceptance requires a release within 0.3 seconds. A piloted Titan's driver accepts
its own offer; a nearby friendly player explicitly accepts for an unpiloted Titan.
Held Use, stale offers, another recipient and repeated input cannot spend it twice.
The existing drone-repair handler yields while a valid battery offer targets Use.
Physical hold-to-disembark/embark priority remains a player check.

An accepted service takes **two seconds** and cancels on invalid target, movement,
technician/player death, context action, incoming fire, leaving/save or external
healing. During service the technician pauses combat. Only completion heals and
starts a **60-second** recharge; cancellation does not consume the ready service.
The amount follows the installed ordinary battery rule: native health segment
times `battery_health_frac` (default 0.5), capped at the current normal/doomed
health maximum, plus full native shields. It grants **no Core charge, undoom or
resurrection**. No forced rodeo/climb animation or battery pickup is created.

### Retry, checkpoints and cleanup

Normal retries restore the squad's **combat-start condition**, positions and
remaining support/grenade cooldowns, without new upkeep. A purchase made during
the failed attempt remains paid and pending; it does not open another team slot
between failure and restoration. Previously undelivered passengers may resume
between waves, but combat casualties do not receive an extra retry replacement.
The existing failed-attempt earnings rollback and ordinary retry limits remain.

Team checkpoints store the squad **once**, including buyer, role health/positions,
delivery reservations, service-wave marker, cooldowns and active dome duration.
Repeated restore replaces the old runtime rather than duplicating units. Older
saves without the optional squad field load as no purchase. Existing progression,
save paths and manual Resume stay enabled and unchanged.

New Start, terminal finish, abandon and world replacement remove squad bodies,
transports, active shields and prompts. Epoch guards and flight cancellation stop
stale arrival callbacks affecting a new run. Buyer death/embark alone is not cleanup.

### Verification and remaining player checks

Reusable checks are in `tests/fixtures/fd_infantry_verify.nut` and
`tests/runners/Test-FDInfantry.ps1`. Native evidence is retained under
`.fd-preparation/test-results/fd-infantry-2026-10-29`. Fresh test copies are removed.
The `combat24` pass observed real rifle hits and a native frag projectile;
`delivery25` deployed all nine soldiers through actual 5+4 ships with role HP.
Integration results and limitations are recorded in `docs/verification/FD-Infantry.md`.

The owner still checks physical Use/hold and controller navigation, visible green
markers and battery icons, automatic support in combat, Archer switching against
Titans/Reapers, Militia chatter, survivability, full matches, map routes and LAN.
Transport interruption/bad routes, disconnect/reconnect and repeated manual Resume
need broader player coverage. These fixtures do not prove those gameplay results.

## Separate progression profiles and menu cleanup: 2026-10-28

The owner approved implementation with focused mock testing. First-time players
choose **Normal Progression** or **Fully Maxed**. Existing local progress is adopted
in place as **Current Progress**, including its saved run and finish markers.
Never copy an earned profile into the fresh Fully Maxed option or reset existing
progress. Its starting credits stay at the normal 20, as confirmed by the owner.

The FD setup menu adds **Profiles**, using native dialogs and their actual button
capacity. Players can create and load full separate profiles; names are automatic
and the list uses pages when needed, with up to 100 profiles. Each keeps its own
Pilot/weapon/Titan/faction progression, Aegis values for nine Titans, credits,
loadouts, run report and one manually resumable run. Switch only outside matches,
after loadout writes and run reads finish. No profile deletion is included.

Fresh Fully Maxed profiles use the native maximum XP/levels, all normal equipment
unlocks, and fresh statistics/default loadouts. Normal profiles start with zero
earned XP. Both keep all chassis and cosmetic access. Run cash, purchases, augments,
retries and wave rewards keep their normal rules. Creating a profile grants no XP
credits, match wins or run rewards. Initialization happens once; later earnings and
loadout changes use the existing verified permanent-save flow.

The verified `fd_profiles_v1` catalog selects a safe file prefix. The existing
profile uses its unchanged `fd_profile_v1` / `fd_run_v1` files; new profiles use
`fd_slot_<id>_profile_v1` / `fd_slot_<id>_run_v1` and their own finish markers.
Each record retains verified alternating data/head backups. Failed/corrupt reads
report an error and preserve files. A late profile packet cannot replace a different
profile identity. Switching never launches a run or grants XP.

Remove only the successful mortar-drone purchase/spawn and repair notices. Keep
the repair input hint, repair behavior, failure messages and refunds. Hide the
extra launch-cancel button and clear launch text when returning from a match;
native footer Back remains available.

The read-only Aegis review found that the older native-summary totals below omit
the approved extra final-wave payment. With five waves, no boosts/failures/caps,
the actual solo victory totals are Easy/Regular **15**, Hard **22**, Master **29**,
and Insane **34**. Saving after wave 4's halfway payment retains that XP; replaying
and completing the run adds one more than those totals. Saving before halfway
adds no Aegis payment. Keep the existing accepted permanent-XP replay rule.

Focused adapted-source disk/UI mock checks and a small HTML menu mock are kept
under `.fd-preparation/test-results/fd-profiles-2026-10-28`. Native compilation,
first-launch controls, profile switching, actual save/resume and full matches
still need player checks. Do not describe the mock as a native/gameplay pass.

## Legion Smart Core shotgun limit: 2026-10-28

Smart Core activation exits Legion's shotgun mode and selects close range,
including the native mode-switch and Power Shot icons. Clear the remembered
long-range selection so Core ending cannot restore shotgun or the old range.
Reject B/`fd_shotgun` throughout Core startup and use. After Core ends, the
player can turn shotgun mode on again; each normal blast still requires and
spends 35 rounds. Keep native Power Shot and range switching, Smart Core's free
ammo and its firing-time damage ramp. This supersedes older rules allowing
shotgun blasts during Smart Core. Natural controls and combat need player testing.

## Friendly Titan weapon switching: 2026-10-28

The custom weapon selector now allows an armed Pilot to change carried weapons
while riding a living friendly Titan. Number keys 1-3, F1-F3 and both mouse-wheel
directions use the same validated selector, including the anti-Titan weapon.
The Pilot must have a real native rodeo attachment to that Titan. The armed
ride's idle animation still reports a native context action, so allow that
specific state. Keep climb/battery weapon locks, phase locks and other context
or parented states blocked.
Switching must not detach the rider or change inventory/ammo. Natural movement,
physical controls and riding another human's Titan still need player testing.

## Ion charge and Triple Jump fix: 2026-10-28

The gold Ion Laser Shot bonus grants a flat 50 percentage points once per shot
that hits an enemy. It bypasses all gain multipliers, including meter upgrades,
Core Conduit, native passives, Hot Streak and playlist scaling. This replaces
the earlier multiplied gold-grant rule below. Ordinary damage/kill charge and
the normal borrowed Laser Shot's 25-point grant keep their existing gain rules.
The gold grant replaces the borrowed grant, keeps storage caps and cannot earn
charge during Core use. Misses give no bonus.

Triple Jump now arms on releasing jump after the native double jump. A fresh
press gives the extra 270 upward velocity, preserving horizontal momentum,
without the old 50 ms timing gate. Play the native first/third-person jumpjet
boost sound on the accepted extra jump. Keep one extra jump per landing and
normal wallrun, wall-jump, tactical and jump controls. Wall contact does not
refill the extra jump. Fast/slow input, movement feel and sound need player testing.

## Current status: 2026-10-27

The owner has player-tested the mod and reports successful gameplay so far.
Use [verification](../VERIFICATION.md) and the short [TODO](FD-Roguelike-TODO.md)
for current status. Older dated testing reminders below are historical; they do
not override this report. Detailed feature rules remain here. Packaging stays on hold.

## Approved cleanup: 2026-10-27

Removed the five retired installer scripts/tests, temporary test profiles,
download cache and old game logs. Retain `.fd-preparation` recovery archives,
backups, reports, test evidence, asset tool and frozen ZIP. Empty testing/log
folders remain. Player setup does not need `.fd-preparation`; backups are
recommended for replacing existing mods or updating, not required for fresh
setup. This supersedes the earlier instruction to retain old installer tools.
No source/gameplay changes, save changes, game launch, new ZIP or upload.

## Northstar launch and Core note: 2026-10-27

The owner wants normal Northstar launch and no separate mod shortcut. This
supersedes the shortcut creation below. Remove shortcut creation from installer
source; back up and retire either old mod shortcut during updates. Add a short
README note that the Core charge gain multiplier has been reduced; this task
does not change gameplay values. Document manual installation into normal
`R2Northstar/mods` and launching `NorthstarLauncher.exe`. The owner confirmed no
Install.cmd workflow: exclude all installer scripts from future packages. Keep
legacy installer source/tests only as retired local workflow reference.
Do not rebuild the ZIP or run the installer on the owner's live game.

## Public menu and shortcut name: 2026-10-27

Use **Frontier Defense Expanded** for the main-menu entry, setup title, Windows
shortcut, launcher/installer messages and current documentation. Keep the listing
title **Frontier Defense Expanded - Roguelike**. Keep internal profile paths,
module IDs, commands and save IDs unchanged so existing installations can resume.
Installer updates back up and retire the old shortcut. Historical archives and
the frozen ZIP retain their original names. Do not rebuild or upload a ZIP.
Player testing must confirm the longer menu label and title fit on screen.

## Final touches; packaging on hold: 2026-10-27

The owner wants to review the contents and add final touches before packaging.
Do not create, rebuild or update a ZIP until the owner explicitly requests final
packaging. Do not upload. The existing local 0.1.0 candidate may remain unchanged
as an earlier review snapshot; it is not the final release.

Continue editing the source README and documentation. Add self-contained setup
steps and upstream credits, preserving Keemoz05 as the mod author. Explain the
existing archive in [Package Contents](../release/Package-Contents.md). README
changes made after that snapshot are not in its bundled README yet.

## Release preparation: 2026-10-27

The owner approved promoting the edited Thunderstore listing to the root README
and archiving the previous dated decision record under `docs/history`. Keep
one active listing. Preserve the owner's screenshots in the repository and use
public GitHub `main` image links; pushing remains the owner's task.

Package identity: **Frontier Defense Expanded - Roguelike**, package ID
`Frontier_Defense_Expanded_Roguelike`, version **0.1.0**. The icon uses all three
cards in the attached screenshot, cropping away the top heading and fitting
the complete card row into 256x256 with dark padding. No generated replacement.

Disable the final-wave/5,000-coin start: default convar 0 and a separate false
compile-time gate so stale settings cannot activate it. Keep saving, progression,
manual Resume, existing saves and normal retries. Explicit test copies can opt
in through the reusable runner. The owner explicitly kept `fd_test_titan` and
`fd_power_test_core` enabled; do not disable them in this task.

Prepare a local Thunderstore-format ZIP with root `mods/`, matched upstream FD
modules and all five local modules. Depend on Northstar 1.31.13; bundle the
modified dependencies rather than silently substituting stock packages. Keep
notices and the separate-profile installer with backups/save retention, using
the already installed verified runtime. Ship no game/runtime binaries.

The owner reports TitanFramework/EntityStatus redistribution permission granted
and will provide details. Record this accurately; permission evidence/notices,
adapted native-material review, public screenshots/video, test-helper policy,
real manager installation and player acceptance remain release tasks. Do not
upload or commit. Earlier instructions to retain final-wave starts are superseded.

## Titan spawn test enabled: 2026-10-26

Enable `cmd fd_test_titan` independently of the shared developer flag. Keep the
native selected-Titan replacement point and hotdrop path. Require a living
Militia Pilot during active FD play, with no parent or existing Titan. Do not
enable retired bot/mode commands or the developer status command. The Core test
helper remains enabled. Saving, manual Resume and normal Titan earning stay.
Player testing must confirm the hotdrop and repeated-call protection.

## Core test command enabled: 2026-10-26

Register `cmd fd_power_test_core` independently of the disabled shared developer
flag. Keep its existing limits: a living Militia player piloting Monarch in a
run, or Ion with Borrowed Flight, during active FD play. It readies Core without
activating it; reject use during a Core or context action and for Titanless.
Other developer grants stay disabled. Saving and manual Resume stay enabled.
Player testing must confirm the console command and normal Core activation.

## Shop warning text fix: 2026-10-26

The reported Afterburner purchase warning wrapped below its card. Use the short
`Requires Flight.` warning; the same prerequisite still applies. Shorten the
Pilot-combo warning to `Pilot combo owned.` because it also exceeds the footer
width at 720p. Use `Titanless active.` for the warning that was slightly too
wide at 1080p. Keep the approved layout, fonts, prices and purchase rules.

The catalog check now reads warning strings from the live server function and
measures them with an unwrapped copy of the footer's native font in the test
profile. Include the old Afterburner warning as a negative control. Wrapped
labels report their box width, so that value cannot prove that text fits.

## Thunderstore listing and README: 2026-10-26

The public mod name is **Frontier Defense Expanded - Roguelike**. The user
wants a short, direct listing with core features first and in-game screenshots
beside those features. Do not explain the base game. The owner will supply the
screenshots and YouTube showcase. Keep detailed mechanics and release checks
in their separate docs. This supersedes the earlier request for a long draft.
Move the existing
dated development/decision record to `docs/history` when the replacement is
approved, preserving its content and correcting links. This task drafts the
replacement separately; it does not move the current README yet.

The [player guide draft](../release/Thunderstore-README-Draft.md) describes
installed features and separates planned work and regression references.
The [readiness report](../release/Thunderstore-Readiness.md) records current
publishing requirements and the fresh-build/package audit. The current private
installer is not an upload-ready Thunderstore package. Media, package metadata,
installation compatibility, permissions and player acceptance remain open.
Keep the live final-wave test setting, saving and existing saves unchanged.
No upload, commit, dependency update or gameplay change is part of this task.

## Afterburner restored: 2026-10-26

The user requested Afterburner back with dashes during VTOL and better movement
control in flight. This supersedes its removal below. Restore the existing
`afterburner` ID as a Mobility passive in the paid and free pools. There are now
**45 normal augments**: Defense 10, Mobility 7, Firepower 11, Core 7 and Pilot 10.
The price remains 500 coins. No extra ability key or borrowed-power slot is used.

Northstar can obtain and use Afterburner with its native VTOL. Other chassis
require owned Borrowed Flight before a purchase or offer, and count/apply
Afterburner only while compatible. Shared saved ownership becomes active again;
keep old payments, normal refunds, retries, saving and manual Resume.

Both native VTOL and Borrowed Flight use **1,080 air acceleration instead of
540** while Afterburner is active. This improves steering and direction changes.
Keep their normal cruise speed, lift curve, flight duration and cooldown. Dashes
use native charges and recharge. Tag accepted native dash events and sustain
their direction, kit-adjusted speed, duration and native dash-slow scaling during
Borrowed Flight, with a 0.3-second window before returning to cruise control.
Charge rescaling alone cannot start an impulse. Skip only native hover's own dash lock and
65% dash slow for Afterburner; retain other slows and Core/context locks.
Borrowed Flight owns and releases only its own dash lock, including when Ion's
existing Laser Core exception starts or ends during flight. Restore normal
movement on flight end or interruption without writing onto a replacement body.

Check scope and evidence are in [verification](../VERIFICATION.md).

## Final-wave play testing restored: 2026-10-26

The user requested the final wave with 5,000 coins again. Enable
`fd_rl_test_final_wave` by default, independently of development grant commands.
A new run starts at the last wave defined for its map, with exactly 5,000 coins,
a fresh build, no skipped-wave earnings and the normal opening reward/shop and
Ready gate. Keep normal retries and saving. Manual Resume restores its saved
wave, cash and purchases without granting another 5,000 coins. Existing saves
and progression stay intact. Setting the convar to `0` restores wave-1 starts.
This supersedes the older retired-test configuration, not normal run rules.

## Approved augment implementation: 2026-10-26

The user confirmed Afterburner removal and requested implementation. This
supersedes the earlier planning-only instructions and tentative removal status.
Implement selected entries only; other brainstorm ideas remain unselected.
No Titan Mobility additions or second new passive Firepower augment were chosen.

The new normal pool has **44 entries**: Defense 10, Mobility 6, Firepower 11,
Core 7 and Pilot 10. All categories remain below the 12-entry ceiling and keep
the approved shop layout. Gold bundles remain separate. Normal abilities, the
nine-borrowed-power limit, shared ownership, prices, saving, manual Resume and
normal retries remain. Pilot passives do not use the one-combo slot.

| Selected augment | Starting implementation value |
| --- | --- |
| Blast Plating | 30% less explosion damage, multiplied with other reductions. |
| Reaper Salvage | An enemy Reaper kill restores 25% maximum shields to the player's living Titan or Auto-Titan, capped at full. |
| Shield Recovery | After five seconds without ordinary incoming damage, regenerate 10% maximum shields per second. New damage restarts the delay; no health healing. |
| Weakpoint Specialist | 25% more actual weak-point damage to Titans and Reapers, including owned Pilot attacks when Titan augments are active. Apply once after native Railgun charged-shot damage. |
| Ordnance Scavenger | Each enemy kill credited to a living Pilot on foot restores 20% of one ordnance charge, with fractional progress and no cooldown. Cap at normal capacity and discard excess at full. |
| Hit and Run | Pilot kills grant 25% movement speed for three seconds. Further kills refresh rather than stack the effect. Cancel on death, embarking or ownership removal. |
| Triple Jump | One extra fresh jump press after native double jump; upward velocity 270, horizontal velocity retained. One extra jump per landing, with native tactical, wallrun and jump controls retained. |
| Soft Landing | Preserve at least 90% of the horizontal velocity sampled immediately before a fall landing, only with room ahead. No extra speed beyond pre-landing momentum or movement through a blocked route. |
| Anti-Titan Magazines | Double native kit-adjusted clip capacity for compatible Pilot anti-Titan weapons. MGL 6 -> 12, Extended Ammo 8 -> 16; Archer/Thunderbolt 1 -> 2. Charge Rifle feeds from reserves and stays unchanged. Acquisition/refresh does not grant ammo; reserve counts and primary/Titan magazines stay. |

These are initial balance values chosen for implementation, not measured final
balance. The MGL gains six/eight extra shots per reload; the one-shot launchers
gain one. No direct MGL damage increase or extra reserve ammo is included.

Confirmed removals: borrowed **Tripwire**, borrowed **Vortex Shield**, and
**Afterburner**. Keep their old ownership, cooldown and paid-record data readable,
but exclude effects, offers, purchases, category progress and active keys.
Rebuild active keys in acquisition order without gaps, retaining up to nine.
Retain native Ion abilities and the gold Ion bundle. Borrowed Flight keeps its
normal no-dash rule, with the already approved Ion Laser Core exception.

Execution Cover keeps its saved ID/name and moves to Firepower. Each credited
enemy Titan kill creates one five-second Electric Smoke at that Titan's death
location, with the old 45 Pilot / 450 Titan DPS, 320/375 damage radii and one-second
damage delay. Executions are not required and no second cloud is granted by the
execution callback. Keep attack ownership so Firepower applies once.
Core Guard becomes 30% reduction with the existing timed/instant-Core windows.

Gold Ronin now arms a wave at swing start and releases it from the native melee
contact animation event, including misses, once per swing. Use Ronin's existing
Arc Wave offhand without changing inventory or consuming Q ammo. Restore the
sword after native Q while Sword Core remains active; keep the backup guns.

Solo Pilot respawns route directly to the existing normal ground location and
native protection cleanup; bypass both ship and pod sequences. Keep normal
respawn delay, loadout, Titanfall and manual continuation rules. Ground respawns
do not consume double jump for a dropship sequence that never occurs.

Focused native checks pass in `augment-revision07`, including real damage,
native input commands, actual death respawn, legacy refunds and checkpoint disk
round trips. UI component checks pass at 720p/1080p; these are not rendered-frame
or physical-click checks. See verification/manual tests for exact scope and
retained failed attempts. Combat feel, balance, natural retries/Resume, full
matches, other-map placement and LAN still need player testing.

## Pilot selections and removal register: 2026-10-26 (planning only)

No coding has been requested. These selections supersede the earlier Pilot
shortlist and planned counts below. Keep all previous Ronin, respawn, category
move and Core Guard requirements pending implementation.

### Planned removals and category changes

| Augment | Planned status |
| --- | --- |
| Ion's Tripwire | Confirmed removal of the borrowed Firepower augment. |
| Ion's Vortex Shield | Confirmed removal of the borrowed Defense augment. |
| Afterburner | Possible Mobility removal; no final decision yet. |
| Execution Cover | Keep and move from Defense to Firepower; enemy Titan kills credited to the player create Electric Smoke without requiring an execution. |

Removing borrowed Ion augments does not remove native Ion abilities or the gold
Ion bundle. Preserve saved ownership and permanent progress; settle inactive
legacy records, category counts and key compaction before implementation. The
already retired augments remain retired; this register does not restore them.

### Three additional selected Pilot passives

| Augment | Planned effect |
| --- | --- |
| Triple Jump | Gain one extra midair jump, resetting on landing. |
| Soft Landing | Keep more movement momentum when landing from a fall. |
| Anti-Titan Magazines (working name) | Increase magazine capacity for compatible Pilot anti-Titan weapons, with the aim of improving MGL sustained fire through fewer reloads. |

Triple Jump and Soft Landing are Pilot passives, not Titan Mobility entries.
These three join the selected Ordnance Scavenger (explicitly no cooldown) and
Hit and Run. They use no extra power keys and stay outside the one-combo limit.
Triple Jump's extra jump is selected; Soft Landing's momentum handling and the
magazine bonus still need values and compatibility rules.

The user wants the magazine augment to indirectly help the MGL more, describing
it as the weakest anti-Titan weapon. Treat this as the balance goal, not a measured
weapon-ranking result. Do not add a direct MGL damage buff. Review bonus size,
rounding and single-shot weapon handling before claiming the effect favors MGL:
giving every weapon one extra round could benefit a single-shot weapon more in
relative terms. Compare MGL, Archer, Thunderbolt and Charge Rifle capacity and
reload behavior. The bonus is magazine capacity, not reserve ammunition, and does
not expand ordinary primary or Titan weapon magazines. Stacking with native
capacity mods, ammo retention and acquisition/retry/Resume handling remain open.

Current planned counts, including all selected additions and confirmed removals:
Defense **10**, Mobility **7**, Firepower **11**, Core **7**, Pilot **10**;
**45 normal augments** total. If Afterburner is removed, Mobility becomes 6 and
the total becomes 44. No new Titan Mobility augment or second passive Firepower
addition has been selected. Keep the 12-entry ceiling; Pilot has two spaces left.
Implementation and player checks remain pending.

## Selected augments, Ronin issues and ground respawn: 2026-10-25 (planning only)

The earlier instruction not to code remains in force. The following choices and
requirements supersede the initial shortlist below. No live mod changes yet.

### Selected additions and revised direction

- Defense: **Blast Plating, Reaper Salvage and Shield Recovery**. Reduction,
  shield-return amount, regeneration delay/rate and interruption rules are undecided.
- Firepower: **Weakpoint Specialist**. Its damage bonus and exact weak-point scope
  are undecided. The earlier name Weak-point Specialist refers to this same idea.
- Pilot: **Ordnance Scavenger with no cooldown**, and **Hit and Run**. Every valid
  credited Pilot kill can restore the agreed amount of ordnance recharge, with no
  timer or hidden rate limit. Retain normal carrying capacity and once-only kill
  credit; refund amount and full-charge handling remain to be set. Hit and Run's
  speed, duration and refresh rules remain to be set. Both are passive, outside
  the one-combo limit, and do not add power keys.
- Mobility: propose vertical access, airborne control, footing and collision
  handling rather than more sprint speed, dash capacity or dash recharge.
  No new Mobility augment is selected. Afterburner removal is still undecided.
- More Pilot candidates should cover movement and anti-Titan weapons.
- The earlier Machine Breaker proposal's exclusion of Titans does not have a
  clear in-game reason. Do not carry that exclusion forward. A reconsidered
  mechanical-target bonus would include enemy Titans, but that revision is not
  selected. Prefer effects with understandable physical or tactical triggers.
- Address Reapers releasing too many Ticks, hiding far away and firing in distant
  groups. Propose detection, attack disruption, reach and group damage rather
  than only more damage to a named enemy class.

After the agreed pool changes and these selections, planned counts are Defense
10, Mobility 7, Firepower 11, Core 7 and Pilot 7. Adding two Mobility choices and
one more Firepower choice gives **10/9/12/7/7 = 45 normal augments**. Removing
Afterburner would give Mobility 8 and 44 total. These are future counts, not
installed counts. Keep the 12-entry ceiling and separate gold bundles.

### Reported Ronin problems

1. Gold Sword Core Arc Waves look late. The player wants the blade to appear to
   shoot each wave during the cut. The live `FDRL_EvolutionSwordFinish` waits
   `melee_attack_animtime - 0.03`, with a 0.05-second minimum, before firing from
   near the Titan's feet. This confirms the timer-based, near-end release, not a
   measured animation sync. Replace the earlier end-of-animation requirement
   with release aligned to the visible forward cut, accounting for the 25%
   sword-speed change. Review an animation event or measured cut timing and
   a blade-aligned visual origin with safe ground projection. Keep one wave per
   accepted swing, including misses, correct direction, Core damage ownership
   and cancellation on interrupted swings, death, phase or Core ending.
2. Native Q Arc Wave during Sword Core reportedly switches to the backup XO-16.
   This is a reported gameplay failure, not yet reproduced. Automatic sword
   waves create temporary main-inventory carriers; full inventories lend a slot,
   then return the displaced gun. This is a candidate interaction to investigate,
   not a confirmed cause. Check native offhand return selection and carrier
   creation/removal during Q and overlapping sword waves. Preserve the active
   Sword Core sword and the exact backup inventory/ammo. Do not solve it by
   removing the player's backup weapon or blocking native Q.

### Requested Pilot death respawn

After Pilot death, use a valid normal ground spawn with no drop-pod or dropship
sequence. Keep the normal respawn wait, loadout and temporary spawn protection;
the request is to remove the insertion sequence, not grant instant respawns.
Limit this change to Pilot death respawns; keep Titanfalls and existing New Start,
retry and manual Resume rules. Verify safe placement on each supported map and
that protection, camera, input and targeting return to normal.

The installed FD respawn branch in `Northstar.Custom/.../_gamemode_fd.nut` can
choose `FD_SpawnPlayerDroppod` even when `ns_fd_disable_respawn_dropship` is true.
That setting alone does not meet the request. A later implementation must route
Pilot death respawns directly to the ground path and finish normal protection
cleanup. Record any changed upstream file in the dependency override manifest.

### Mobility alternatives: a different angle

These are proposals requiring source and map feasibility checks, not promises
that a native Titan animation or movement controller already supports them.

| Candidate | Proposed effect |
| --- | --- |
| Jump Jets | Use the normal jump input for a short powered hop over low obstacles. |
| Air Control | Improve airborne steering without increasing travel speed or flight time. |
| Descent Brake | Hold crouch while falling to slow descent and line up a landing. |
| Sure Footing | Step over slightly taller low obstacles without needing a dash. |
| Impact Stabilizers | Reduce incoming knockback so attacks do not push the Titan out of position. |
| Friendly Passage | Move through friendly NPC Titans to avoid blocked narrow routes; keep terrain and enemy collision. |

### Ten more passive Firepower alternatives

These are alternatives for the one remaining Firepower slot after Weakpoint
Specialist. They do not retain Machine Breaker's arbitrary Titan exclusion.

| Candidate | Proposed effect |
| --- | --- |
| Counter-Battery | An enemy damaging you is briefly marked and takes more damage from your return fire. Helps locate distant Reapers. |
| Disruption Rounds | Sustained direct hits briefly interrupt an enemy's firing or deployment action, including Reaper Tick release where supported. |
| Arc Link | Primary hits arc a portion of damage to a nearby enemy, helping clear Tick packs and grouped enemies. |
| Penetrating Rounds | Compatible primary shots pass through one enemy to hit another; solid cover still blocks them. |
| Fragmentation | Weak-point hits throw short-range fragments that damage enemies around the struck target. |
| Long Barrel | Reduce weapon damage falloff and increase projectile speed where applicable, improving distant engagements. |
| Blast Reach | Increase explosive attack radius without raising direct-hit damage. |
| Chambered Shot | The first primary shot after a completed reload deals more damage. |
| Crossfire | Attacks from an enemy's side or rear deal more damage, rewarding flanking. |
| Afterburn | Primary hits apply a brief, capped burn that continues damaging an enemy after it moves behind cover. |

Disruption requires a later review of enemy action state and native immunities;
do not assume damage alone cancels Tick production. Area damage, arcs, fragments
and burns must not recursively trigger themselves or multiply per pellet/tick.
Damage through cover is not added to ordinary shots; Afterburn only continues
damage already applied to a target. Values, compatibility and repeat limits are
undecided. Recommend Counter-Battery or Arc Link for the remaining slot.

### More passive Pilot alternatives: movement and anti-Titan weapons

These are future alternatives alongside the two selected Pilot passives. They
retain the native tactical and one-combo limit. All ten are passive and use
existing movement/weapon inputs rather than adding another power button.

| Candidate | Proposed effect |
| --- | --- |
| Triple Jump | Add one extra midair jump, resetting on landing. |
| Wall Kick | Jumping away from a wall grants extra height; prevent repeated boosts on the same wall. |
| Air Control | Improve midair steering for dodging and aiming heavy weapons. |
| Slide Loader | Reload faster while sliding; review stacking with paid reload ranks and Titanless. |
| Soft Landing | Retain more movement momentum when landing from a fall. |
| Tank Hunter | Anti-Titan weapons deal more damage to armored targets, including Titans and Reapers. |
| Quick Shoulder | Draw and put away anti-Titan weapons faster. |
| Charged Capacitors | Shorten the Charge Rifle's charging delay without speeding up every weapon. |
| Missile Guidance | Shorten Archer lock-on time. |
| Heavy Ordnance | Increase blast radius for compatible explosive anti-Titan weapons such as the MGL and Archer. |

Triple Jump + Tank Hunter are the first suggested pair if more Pilot entries are
wanted beyond the selected two. Names, values, compatibility and stacking remain
open. Do not add all ten: with the selected passives, Pilot has five free slots.

## Augment rework and brainstorm: 2026-10-25 (initial ideas; choices above)

The user explicitly said not to code yet. These decisions supersede the earlier
Firepower review below, but the live game still has the installed 38-ID pool.

### Confirmed changes for later implementation

- Move Execution Cover from Defense to Firepower. Each enemy Titan kill credited
  to the player creates damaging Electric Smoke at that enemy's death location;
  an execution is not required. Count one cloud per killed Titan. A clearer name,
  smoke strength/duration and damage-source details remain to be settled.
- Remove borrowed Ion's Tripwire and borrowed Ion's Vortex Shield from the normal
  augment pool. This does not remove native Ion abilities or the separate gold
  Ion bundle. Preserve old saves; settle inactive legacy ownership and keys before
  implementation rather than deleting saved ownership.
- Increase Core Guard from 20% to **30%** damage reduction. Keep its existing
  timed-Core duration and three-second instant-Core window and multiply reductions.
- Add at least two Defense, two Mobility, two passive offense Firepower and two
  passive Pilot augments. New passive Pilot augments stay outside the one-combo
  limit and use no added power keys. Later selections are recorded above; values
  remain undecided.
- Afterburner may be removed; this is not a final removal decision.
- Keep a maximum of 12 normal entries per category. These brainstorm lists are
  alternatives, not ten additions to each category. Keep gold bundles separate.

After the confirmed moves/removals, the planned baseline is Defense 7, Mobility 7,
Firepower 10, Core 7 and Pilot 5: **36 normal entries**. Adding two to each requested
category gives **9/9/12/7/7 = 44**. If Afterburner is removed, Mobility becomes 8 and
the total becomes 43. Firepower has room for exactly two additions unless another
entry is moved or removed. Its resulting mix would be five borrowed attacks,
two backup guns and five passive/triggered effects, including the revised smoke.

### Candidate ideas

All effects below are proposals. Names and balance values are provisional.
Automatic pulses, reveals, cloak disruption, movement effects and ammo returns
need a later source/feasibility review. Use existing effects and HUD marks where
possible; no new UI layout is proposed. Temporary effects need bounded duration,
repeat limits and cleanup. No candidate grants Harvester protection by default.

| Defense candidate | Proposed effect |
| --- | --- |
| Blast Plating | Reduce incoming explosion damage, including Tick blasts and Reaper splash. |
| Reaper Salvage | Destroying an enemy Reaper restores part of the player's Titan shields. |
| Tick Sweeper | Automatically pulse damage at nearby hostile Ticks, with a cooldown. |
| Reactive Armor | Repeated hits from the same attacker briefly build capped damage resistance. |
| Shield Recovery | Slowly regenerate shields after avoiding damage for a while. |
| Frontline Plating | Reduce damage from attacks arriving from the Titan's front. |
| EMP Failsafe | Shield break briefly disrupts nearby Reapers and Cloak Drones, with a cooldown. |
| Insulated Armor | Reduce the strength and duration of enemy slows. |
| Hull Patch | Enemy Titan kills restore a small amount of health without clearing doom. |
| Bulwark | Gain damage resistance after holding position; moving removes it. |

| Mobility candidate | Proposed effect |
| --- | --- |
| Skirmisher | Enemy kills return a small amount of dash charge, with a short cooldown. |
| Breakaway | Dashing clears enemy movement slows; it does not grant invulnerability. |
| Air Control | Improve steering while airborne without adding flight or hover time. |
| Reverse Thrusters | Move backward faster, helping maintain distance from Reapers. |
| Emergency Burn | Shield break restores one dash charge, with a cooldown. |
| Shockwake | Dashes leave a brief slowing wake for pursuing Ticks and Reapers. |
| Overrun | Sprinting destroys nearby Ticks within a small radius before they detonate. |
| Interceptor | Sprint faster while closing on an enemy Reaper or Cloak Drone. |
| Cruise Control | Sustained sprinting gradually increases sprint speed; damage ends the bonus. |
| Landing Jets | Remove heavy-landing slowdown and briefly increase movement speed afterward. |

| Passive Firepower candidate | Proposed effect |
| --- | --- |
| Weak-point Specialist | Increase weak-point damage without raising ordinary body-hit damage. |
| Machine Breaker | Deal extra damage to Reapers, Ticks and Cloak Drones, excluding Titans. |
| Heavy Hands | Increase Titan melee damage and knockback. |
| Sustained Fire | Consecutive primary hits on one enemy build a capped damage bonus. |
| Chain Reaction | Destroying a Tick or Reaper creates a small damaging EMP burst. |
| Anti-Air Rounds | Deal extra weapon damage to airborne enemies, including Cloak Drones. |
| Signal Disruptor | Damaging a Cloak Drone briefly suppresses its cloak field. |
| Armor Breach | Repeated hits make that target take more damage from the owner's attacks. |
| Hunter's Mark | Damaging a cloaked enemy briefly reveals it with an existing HUD mark. |
| Finishing Blows | Deal more damage to enemies below a low-health threshold. |

| Passive Pilot candidate | Proposed effect |
| --- | --- |
| Blastweave | Take less explosion damage while on foot, including Tick blasts. |
| Threat Sense | Automatically mark nearby Ticks and Cloak Drones within line of sight. |
| Reaper Saboteur | Deal more Pilot weapon damage to Reaper weak points. |
| Drone Disruptor | Pilot weapon hits briefly suppress a Cloak Drone's cloak field. |
| Quick Hands | Switch Pilot weapons faster without changing reload speed. |
| Field Recovery | Begin Pilot health regeneration sooner after avoiding damage. |
| Ordnance Scavenger | Enemy kills return a small amount of ordnance recharge, with no cooldown, as later selected. |
| Hit and Run | Pilot kills briefly increase movement speed. |
| Airborne Marksman | Reduce Pilot weapon spread while airborne. |
| Reserve Holster | Holstered Pilot weapons slowly reload using reserve ammunition. |

Initial shortlist, superseded by the selections above: Blast Plating + Reaper Salvage;
Skirmisher + Breakaway; Weak-point Specialist + Machine Breaker; Blastweave +
Threat Sense. This covers Tick survival, Reaper pressure and Cloak Drone detection
without more borrowed power buttons. Review stacking with native kits, Aegis,
Titanless and paid upgrades before choosing values. Every later implementation
needs player combat, natural retry/Resume and full-match tests.

## Augment category limit and Firepower review: 2026-10-25

The user set a maximum of **12 normal augment entries per category**, including
Pilot. This limits the category catalog, not how many augments a player can own.
Twelve is a ceiling, not a target. Current counts are Defense 9, Mobility 7,
Firepower 10, Core 7 and Pilot 5. Keep gold Titan bundles separate from normal
categories and their milestones. The nine-borrowed-power ownership limit remains.

The user raised Firepower's reliance on borrowed powers. Its ten entries contain
six borrowed attacks, two backup guns and two triggered effects: Salvage Drones
and Battery Thief. There is no general passive weapon or melee damage augment.
Battery Thief mainly provides recovery, while Salvage Drones requires Titan death.

Recommendation only: use the two remaining Firepower slots for passive offense,
such as stronger weak-point hits and stronger melee attacks, before adding more
borrowed attacks. Names, values, replacements and category moves are undecided.
Adding two passives would leave six borrowed attacks out of twelve entries;
a larger change in the mix would require replacing or moving existing entries.
This review changes documentation only. No augment effect, pool, ownership,
save data or approved menu layout changes. Future balance changes need player
combat testing after implementation.

## Tone, uncapped coins and manual wave starts: 2026-10-24

The user approved implementation after investigation. Gold Tone requires a fresh
native ordnance press with a full enemy lock. Reaching three marks while firing
primary, holding a failed Q press and old native burst callbacks must not start
a volley. Keep normal mark expiry, six/eight rockets per committed target,
simultaneous primary fire and one mark reset at each target's first missile.

Use the native pod's draw/fire/holster sequences, attached to the native aiming
viewmodel. CAMERA_BASE does not follow the live aim frame.
Detach only while changing a sequence, then reattach in the same frame; this
model has no REF tag. Check placement against normal Tone and fast moving/turning
volleys. Resolve each missile's launch position from the current pose, including
pitch, and keep wall clearance checks. Drive the firing animation from actual
server launches, so a slow server cannot outlast a separate client volley timer.

Remove the 5,000 wallet limit from payments, withdrawals, retry refunds and saved
run validation. Keep integer balances, prices and earnings/retry rules. Extend
native money replication beyond two bytes and show the same total in HUD, shop
and friendly status. Preserve old saves; test large balances across Resume.

All waves, including combat/intermission Resume, wait for the existing native
Ready control without an automatic buy-time countdown. Keep reward choices,
shops, retries and short wave-start announcements. Reset Ready for each break;
reject combat/post-match Ready input. Saving while waiting keeps the same wave
and claimed rewards. The new wave-1 break must not grant a free Titan; retain
normal meter, between-wave Titans and the existing retry refill. Verify native
victory/final-defeat results and Continue.
Focused results and regression references go in verification/manual tests.

## Reduce in-game text clutter: 2026-10-24

The user approved implementation after the audit, with these final changes:
Flight says `Use VTOL Flight`; Encore says `Repeat your Core once for free at
half power.`; remove all combo wording from the sidebar and control notes;
remove both gold reward footer sentences, not just shorten them. The one-combo
gameplay limit still applies. Blocked purchases say `Pilot abilities already chosen.`

The custom Aegis line shows only whole XP needed for the next rank, rounded up
for display, such as `8 XP to rank 4`. The cap says `Max Aegis rank`. Exact XP,
native rank calculations, rank labels, bars and stock upgrade descriptions stay.

The three reward cards are equally reduced from 770 to 550 units at 1080p,
retaining native fonts/icons, main descriptions and category progress where
applicable. Remove the second mechanics paragraph and its large reserved area.
Useful cooldown/control text uses one short metadata row. Rerolls remain below
the cards, with matching visible-card and selection bounds. Pilot and gold
reward footers are hidden. The shop retains its fixed 4x3 grid; Titanless's
existing card gets more description space to show its main benefits.

Apply the requested Melee Repair, Core Aftershock, Execution Cover, Battery
Raider, backup-gun, missile and owned Shield Gate wording. Titanless's main text
states that Titans are given up and lists the Pilot benefits. Its detailed
mechanics and Encore's Monarch exception stay in the catalog. Simplify custom
menu/save messages without changing their failure handling or save checks.

The text review (retired report) records the
final wording and the earlier audit. Verification and regression references
are recorded in [verification](../VERIFICATION.md) and [manual checks](../MANUAL_TEST.md).

## Tone, Legion and native results follow-up: 2026-10-24

The user approved coding after clarification. Gold Tone's Tracker Rockets must
require a living enemy with three marks. Clear each committed target's marks when
its first missile launches, once only; later primary hits build fresh marks.
Keep normal mark expiry, committed volleys after target death, 1.5x firing rates,
simultaneous primary fire and native rocket-pod animation/launch placement. Check
actual 40mm hits on Reapers; directly inserted marks are not tagging evidence.

Legion's log shows rejected numbered inputs with native Core inactive but the
custom Core flag active. Smart Core's native deactivation path must finish custom
Core state on expiry and interruption. Keep the lock during active Smart Core,
and verify repeated real activations followed by numbered borrowed powers.
Normal shotgun mode now costs and requires 35 rounds per blast. Preserve its
damage, knockback and timing, and Smart Core's free ammo and damage ramp.
Use a separate normal-shotgun ammo modifier; remove it during Smart Core and
normal Power Shot. Stay within 31 weapon-mod names by removing the unused
two-round capacity bit. Multiplayer FD's 100/140-round magazines still support
all five upgrade ranks; the 150-round single-player base is not used by FD.
Focused native checks pass two real Core/key cycles, free firing from 30 rounds,
normal Power Shot, maximum fire-rate rank and all FD magazine ranks.

Replace the custom report table with the existing native PostGameMenu and FD
panel/RUIs. Use the frozen whole-run ledger for each Titan's normal and Aegis XP;
offer native footer navigation between Titans. Keep Continue, verified saving,
manual Resume, retained retry XP and the extra victory Aegis payment. Viewing
results must never award XP again. Natural gameplay and visible controls still
need player testing; focused evidence is recorded in verification.

## Solo distribution polish: 2026-10-24

The user approved implementation and these choices: hold the final report until
Continue; cover the entire run across Resume; credit normal XP to the living
Titan in use; show validated saved values during sync; keep the extra Aegis
victory payment; apply MIT to original work only.

After the final wave succeeds, pay all awards, freeze a per-Titan report, finish
the checkpoint and verify permanent progress. After the native result interval,
show that report in the current map and stop native map rotation. Final defeat
uses the same path after normal retries are exhausted. A retry is not a final
defeat report. Continue verifies the save again, cleans up and returns directly
to Solo setup. Failed verification keeps the report open for another attempt.

The report ledger is permanent-profile data keyed by run identity. Checkpoint
rollback does not erase earned permanent XP. Resume reuses that ledger; an older
save without a ledger starts a partial report with an explicit limitation.
Normal Titan XP and Aegis XP remain separate. Aegis follows damage contributions,
keeps fractional XP, native thresholds and caps, retained retry XP, and the extra
completion award. Report ranks are calculated on the server after all awards.

The first Titan selection uses the validated local profile while replication
finishes. Server status cannot replace it with default zero values before import.
This removes the misleading initial level 1 / 20 credits display; it does not
claim the roughly ten-second profile transport has been accelerated.

Solo comes first: a clean ZIP, a folder picker installer, a separate profile and
a launch shortcut. Updates back up the old profile and preserve saves/configs.
Northstar must already be installed. No player saves or logs enter the package.
No public release until dependency permissions and game-material review clear.
Private lobbies remain a later phase; prefer existing Northstar browser/password
features before building a code service. A host PC or dedicated gameplay server
is still needed. No networking settings or services are changed here.

## Ion Laser Core movement: 2026-10-23

The user requested dashes and Borrowed Flight while Ion uses Laser Core. The
native Laser Core script now skips acquiring its dash lock for player Ion in
FD, and only releases a dash lock it acquired. Keep normal dash charges and
recharge, native offhand locks, Core movement/turn slow, damage, duration and
charge use. Other chassis and game modes keep their native Laser Core locks.

The numbered ability handler lets only owned, assigned Borrowed Flight pass
Ion's Laser Core lock. Other borrowed attacks remain blocked. Keep Flight's
six-second duration and 18-second cooldown after landing/cancel, with existing
cooldown modifiers and cleanup. Either Core or Flight can start first. During
Ion's active Laser Core, Flight preserves native dash bursts without requiring
Afterburner; outside this exception, Afterburner keeps its existing role.
Death, ejection, executions, phase and other movement checks still apply. Saving,
normal starts and disabled developer helpers remain as before.

Fresh native checks use real Core/dash/numbered-ability input in a disposable
profile. Player checks cover aiming, beam damage during movement, control feel,
extended Cores, natural interruption/retry/Resume, full matches and LAN.

## Normal starts and upgrade button clarity: 2026-10-23

The user requested normal play again. New runs start at wave 1 with normal
cash and reward timing, without a forced opening shop break or skipped waves.
`fd_rl_test_final_wave` defaults to 0. The live shared development flag is false,
so even an old enabled console setting cannot activate the final-wave start.
Free Titan/Core and evolution-grant development commands are unregistered and
guarded; their help and test messages do not appear in normal play. Keep all five
local mods and the reusable test helpers. Only disposable developer test copies
enable those helpers. Gold rewards, owned effects, saving, manual Resume, normal
retry rules and the friendly Titan team remain enabled.

Each upgrade + now has a dark background and gold border matching its existing
click area. Hover and controller focus brighten it; mouse press darkens it.
Unavailable or owned buttons are dim. Keep the existing grid, purchase guards,
prices and input paths. Player checks cover visible hover/press feedback, controls,
natural starts, retries, Resume, full matches and LAN.

## Planning: shop layouts, stronger rewards and balance: 2026-10-23

**Implementation requested on 2026-10-23 after planning and clarification.**
The layouts, rewards and balance changes are installed. Native checks and
regression references are recorded in [verification](../VERIFICATION.md).
The original Save and Leave crash remains unconfirmed.
See the [task list](../history/TODO-Before-Player-Report-2026-10-27.md#shop-layouts-stronger-rewards-and-balance-2026-10-23)
and [mockup layout notes](FD-UI-Proposals.md#shop-mockups-2026-10-23).

### Requested layouts

- Keep Armory, Upgrades and Augments across the top, with coins at the right.
  Reuse game fonts, icons and native controls.
- Upgrades: selected upgrade description at the upper left, owned upgrade totals
  below it, and a two-column purchase grid at the right. Each tile has an icon,
  price, upgrade label, plus button and rank dots. The drone squad has one dot.
  Show the current total benefit on each tile, not the next point's benefit.
  Include the new primary fire-rate upgrade in the same layout.
  The 2026-10-23 click repair uses the visible plus area for mouse input instead
  of trusting the hidden native control's pointer focus. Buy once when release
  stays inside that same plus; releasing outside or changing the run/type/rank
  cancels the press. Keyboard/controller use the focused upgrade, with one input
  handler and the same affordability/cap checks. Forward purchases with `cmd fd_rl`.
- Augments: five categories on the left and equal-size cards in four columns and
  three rows at the right, with no scrolling. Cards show icon, name and a simple
  description; owned and locked cards are gray and cannot take payment. Keep
  category bonus counts and the current bonus text in the left sidebar.
- Mockup numbers and repeated sample cards are examples, not new balance values.
  Keep the live 200-coin upgrade point, 500-coin normal augment and 1,000-coin drone
  prices unless a later answer changes them. Use the game's thematic colors with
  the supplied layout; the mockup's blue/gray colors are not literal requirements.
  Keep readable selected/focus feedback and native fonts/icons.

### Stronger Titan rewards

The twelve effects from 2026-10-22 already exist behind development commands.
The user clarified that they form **six Titan bundles, not twelve separate
reward choices**. One gold card grants both stronger effects for its named Titan
together. The player selects one card from the current selection screen.

| Gold card | Both effects granted together |
| --- | --- |
| Ronin | Sword Core swings create Arc Waves, with 25% faster sword swings inside and outside Core; Phase Dash leaves fire. |
| Legion | Repeatable shotgun mode; Smart Core damage ramps up with firing time. |
| Ion | Laser Shot grants 50% Core charge on an enemy hit; Tripwire sets persist and rearm. |
| Northstar | Flight Core missile impacts create clusters; Railgun Titan weak-point kills cause nuclear ejection, with 30% more Railgun weak-point damage against Titans and Reapers. |
| Tone | Faster primary/Tracker Rockets with primary fire during Tracker Rockets; stronger and larger Salvo Core attacks. |
| Scorch | Standing in own thermite restores shields without own-fire damage; Heat Shield damage heals health. |

Use the existing reward-selection timing on the last two installed waves of each
map. A five-wave map therefore uses waves 4 and 5. Choose up to three distinct
unowned Titan bundles, including other Titans to encourage switching within a run.
Do not require the currently selected Titan to use the bundle. No new required
normal augment has been requested; do not import the earlier suggested parents.
If only two, one or zero gold choices remain, fill the other slots with normal
eligible augments. This replaces the earlier no-mixing interpretation. Owned
bundles cannot be picked again. Stronger augments cannot be bought, stay out of
the shop entirely and have a distinct gold reward-card background.

Preserve shared saved ownership and once-only rewards. Both effect flags are
granted together, while actual effects retain their weapon/Core/ability
compatibility and independent native/borrowed cooldowns. Owning a bundle does
not itself grant a missing borrowed ability. Preserve older partial test-effect
ownership and prevent duplicate effect grants when adding bundle records.
Confirmed: gold Titan bundles stay separate from normal augment categories.
Neither the bundle nor its two effects adds category progress or unlocks category
bonuses. Existing normal augments keep their usual compatible counts; acquiring
a gold bundle does not replace or subtract those counts.
Apply the gold-first, normal-fill rule to rerolls, pending-card refresh and claims,
preserving existing reroll allowances and duplicate exclusion. Exact reroll
behavior: if all remaining gold bundles are already shown, a gold card cannot
reroll into a normal card. Its reroll is disabled without spending the allowance.
Normal cards can still reroll among available normal choices.
Never grant an owned effect again or grant another reward on retry/Resume.
Keep the existing 100-coin fallback if both eligible pools are exhausted.

The later normal-start request above disables the earlier final-wave testing
default. Manual Resume keeps its saved wave and purchases.

### Requested combat and upgrade tasks

These changes are installed; combat feel and natural matches remain player checks.

| Task | Intended result and question still open |
| --- | --- |
| Ronin Arc Sword speed | Confirmed: add 25% attack speed to all sword swings while owning the sword Arc Wave augment, including outside Sword Core; this does not boost his gun. |
| Recent crash | The user confirmed the October 22, 22:04:27 dump/log and thinks it happened on Save and Leave. The log shows an engine access violation in server.dll + 0x30312 after pause/dialog events. Prioritize save/exit, active-effect cleanup and disconnect ordering in the investigation; the cause is not established. Preserve saves and permanent progress while reproducing and fixing it. |
| Ronin Arc Wave timing | Emit one wave at the end of each Sword Core melee animation, with a small delay if needed; retain waves on missed swings. Check cancellation, death, Core ending and faster consecutive swings without duplicates or leftover delayed attacks. |
| Legion shotgun | Reuse close-range Power Shot animation for shotgun mode. The user then requested full close-range Power Shot base damage and native knockback, replacing the provisional half-damage value. Keep the separate mode, ten-round cost, charge and repeat timing. Check charge, repeat fire, reload, cancellation and return to normal Power Shot. |
| Extended Operation | Remove its damage penalty and keep its 50% longer Core duration. |
| Borrowed Laser Shot charge | Confirmed: the normal borrowed ability grants 25 percentage points of Core charge on an enemy hit for all Titan types; the stronger version grants 50. Treat 50 as replacing 25, not adding them. Misses give no extra charge. Preserve the existing once-per-shot rule, ordinary earned damage/kill charge, gain modifiers and storage caps; verify bonuses apply once. The native Ion baseline is unchanged without the stronger effect. |
| Nuclear Railgun damage | Confirmed: add 30% weak-point damage against Titans and Reapers while owning the nuclear-ejection effect. Do not extend this damage bonus to infantry headshots. Nuclear ejection remains limited to Titan weak-point kills; Reapers receive the damage bonus without gaining the Titan ejection behavior. |
| Primary weapon fire-rate upgrade | Five +10% ranks at 200 coins each, capped at +50%, for all nine Titan primaries and the two backup guns. Pilot weapons, borrowed powers and Core launchers are excluded. Multiply native kit/Aegis and stronger primary fire-rate modifiers once; repeated stat updates do not compound or refill ammo. Legion shotgun keeps its 0.2-second charge, so this upgrade shortens the firing interval after that charge. |
| Overdrive | Remove its duration penalty and keep its 50% Core damage bonus. |

### Writing and verification

The user now allows **one or two simple sentences per custom description**, with
no jargon. This supersedes the earlier one-sentence/one-display-line restriction
for this rework; text may wrap to fit the supplied card layout. Keep useful values;
put keys, price, cooldown, ownership and requirements in separate short fields.
Full mechanics belong in documentation. Review custom Frontier Defense Expanded shop, reward,
owned-list, HUD, menu and save/error text; do not rewrite stock weapon, kit or
Aegis descriptions. Use short wording before making fonts too small to read.
Gold cards must explain both effects together within the one-or-two-sentence limit.

Implementation was requested after the answers above. Use focused checks in
fresh test copies for reward exhaustion/rerolls/stale claims, actual prices,
new/old saves, rank stacking, retries, animations and 1080p/720p menu fit. Keep all
saving and permanent progression. The player still confirms physical controls,
combat feel, natural crash recovery, full matches, retries, Resume and LAN.

## Draft: super power-ups and evolution augments: 2026-10-22

**Implemented, 2026-10-22; focused native checks pass.** These
are twelve evolution effects, with evolution augments as a possible acquisition method.
The 2026-10-23 section above replaces the deferred acquisition rules and amended
combat values below; this older section retains the original implementation notes.
The acquisition method, prerequisites and prices are still open. Confirmed effect
values and provisional balance values are distinguished below.
Keep the existing menu layout.
The latest priority is the evolution effects themselves. Acquisition rules and
normal-augment parents are deferred. After planning and choosing provisional
starting values, the user explicitly requested implementation. Implement the
effects and a development activation command; do not invent prices or prerequisites.
These activation commands are now disabled in live play. Disposable developer
copies can use `cmd fd_evolution all` or `cmd fd_evolution <id> on/off`.
Ownership is shared for that player's run and saved separately from normal
augments. New Starts have no evolutions. Use `cmd fd_evolution list` for the IDs.

The combined native acceptance run is `evolution-full04`. It covers all twelve
effects, saved ownership, trap checkpoint/retry state and native kill credit.
The later live NPC Legion firing failure exposed a redundant wrapper around a
native callback that returns null. The fix preserves the native NPC callback;
the shared primary hook still tracks player shots. See the latest verification
entry for the crash evidence and NPC regression results.
Legion uses the preferred true third mode; the replacement fallback was not needed.
Tripwire keeps native damage once per victim across its three pylons, resetting
that limit for each new activation. See [verification](../history/Verification-Evidence-2026-10-27.md#titan-evolutions-2026-10-22)
for controlled-test details and regression references.

### Confirmed effect choices

- Scorch recovers shields while standing in his own thermite. Damage dealt to
  enemies is not the trigger. This evolution removes own-thermite self-damage.
  Recover 10% of maximum shields per second, capped at full shields: empty to
  full takes 10 seconds without incoming damage. Own-fire contact must be
  detectable with immunity kits. Enemy and allied thermite do not grant recovery.
- Heat Shield heals 20% of actual damage dealt to enemies, capped at 5% of the
  attacking Titan's maximum health per second and at full health. Cover native
  and borrowed copies and preserve doom state.
- Tone can fire the 40mm primary during Tracker Rockets. This does not allow
  primary fire during Salvo Core. Provisional faster fire rates are listed below.
- Smart Core's ramp reaches 2x after five accumulated seconds of firing. Pauses
  hold progress until that Core ends; each activation starts a fresh ramp.
  The ramp itself reaches 2x, not +200%; other damage bonuses such as Overdrive
  and Firepower still apply, so final damage may exceed 2x normal weapon damage.
- Laser Shot grants a base 50 extra percentage points of Core charge once per
  shot that hits an enemy. Misses grant nothing. Existing gain bonuses, including
  Core Conduit and meter upgrades, multiply this extra grant once. Keep ordinary
  earned damage/kill charge separate without duplicating either grant.
- Ability evolutions enhance both native and borrowed copies where applicable.
  Keep native and borrowed cooldowns independent; do not grant another copy.
- Prefer a true third shotgun mode for Legion. If that is not feasible, replacing
  close-range primary fire is the accepted fallback. Both designs use ammo and a
  shorter charge without an ability cooldown. Use a separate shotgun toggle and
  keep the existing close/long-range mode switch. The user requested a suggested
  toggle key; the implementation uses the suggested B behavior below without
  overwriting a custom binding.
- Every Sword Core sword swing creates one Arc Wave, including missed swings.
- Railgun killing hits on Titan weak points trigger nuclear ejection similar to
  nuclear rodeo. A kill-site blast alone is not the requested target behavior.
  Only Titan weak-point kills qualify; infantry headshots do not trigger it.
- Each player can keep three evolved Tripwire sets. Placing a fourth replaces
  the oldest set. Triggering a set disables it for 10 seconds before it rearms.
  Enemy destruction or replacement removes it; otherwise it survives waves and
  the owner's Titan deaths. Retry and manual Resume still use checkpoint state.

### Feasibility and difficulty

The planning review found a script-based route for all twelve effects. The
implementation now follows those routes; see verification for the tested limits.
Difficulty includes integration with the existing mod.
Low means an existing hook can do most of the work; Medium needs new effect or
event handling; High needs a new controller, weapon behavior or persistent world
state. The complete feature is a substantial update, not a small balance patch.

| Proposed power-up | Difficulty | Proposed approach and main issue |
| --- | --- | --- |
| Ronin: Sword Core melee creates Arc Waves | Medium | Emit a native-style Arc Wave from every accepted Sword Core sword swing, including misses. Use one wave per swing, even if the sword hits several enemies. Generated waves must not trigger more waves. |
| Phase Dash leaves a fire trail | Medium | Trace the Titan's actual path during phase movement and place short-lived thermite on valid ground. Cover both native and borrowed Phase Dash. Bound trail segments and lifetime; do not place fire across walls or empty space. |
| Legion: fast short-range shotgun mode without an ability cooldown | High for the preferred third mode; Medium-High for the accepted close-range replacement fallback | Reuse the close-range Power Shot blast as a repeatable primary attack with shorter charge and a defined firing interval. Native Power Shot is a temporary one-shot modifier with cleanup, not a persistent third mode. Try a true third mode first; replace close-range primary fire only if that is not feasible. Use a separate shotgun toggle and preserve the existing close/long-range mode switch, Gun Shield, normal Power Shot and Smart Core. See provisional values and proposed B control below. No cooldown does not mean unlimited shots per frame. |
| Smart Core ramps damage up to 200% | Low-Medium | Add a per-activation ramp reaching 2x after five seconds of firing; pauses hold progress and Core ending resets it. Other damage bonuses still apply. Preserve native Smart Core's damage amp and existing Core/Firepower modifiers without applying a modifier twice. |
| Ion: Laser Shot grants 50% Core charge | Low-Medium | Grant a base 50 extra percentage points once per shot that hits an enemy, not once per victim or callback; misses grant nothing. Existing Core gain bonuses multiply this grant once. Keep storage caps and normal Core-use earning rules. |
| Ion: permanent Tripwire that rearms every 10 seconds | High | Native Tripwire destroys its linked pylons when triggered and also has lifetime cleanup. Give each evolved placement an armed/spent/rearming lifecycle, then rebuild its beams after 10 seconds. Keep three sets per player; a fourth replaces the oldest. Enemy destruction removes a set; triggered sets rearm and otherwise survive waves and Titan deaths. Persistent sets also need checkpoint and retry reconstruction. |
| Northstar: Flight Core missile impacts create clusters | Medium-High | Create a native-style cluster explosion field at each actual missile impact. Track each missile once and do not count expiry as impact. See provisional cluster damage and duration below. Mark clusters as Flight Core damage for intended modifiers and prevent recursive spawning. Dense volleys need entity and effect load checks. |
| Northstar: Railgun Titan weak-point kills cause nuclear ejection | High | Recognize the killing Railgun weak-point hit and start nuclear ejection similar to nuclear rodeo. Only Titan weak-point kills qualify; infantry headshots do not. Native Titan nuclear ejection starts before death, so intercept the lethal event while preserving kill credit and wave completion. Nuclear damage must not retrigger this power or duplicate a native nuclear death. |
| Tone: fire primary during missiles; faster primary and missiles | Medium-High, prototype required | First check primary input during a real Tracker Rocket burst, then adjust the weapon lock or add a dedicated volley controller only if needed. Keeping the primary visible is already a native setting, but does not prove simultaneous firing works. Preserve committed rocket counts, locks, primary ammo, reloads and cancellation. Confirmed simultaneous-fire scope is Tracker Rockets only; keep Salvo Core's primary lock. Start with 1.5x primary and rocket burst fire rates. |
| Tone: larger, stronger Salvo Core rockets and explosions | Medium | Start with 1.5x damage, blast radii, rocket visual size and explosion visual size, reusing native effects. Visual projectile scale must not silently change collision size. Start with native sound, force and camera shake; test whether larger native effects give enough visual intensity. Preserve guidance and apply Core/Firepower bonuses once. |
| Scorch: standing in own thermite restores shields | Medium | Detect contact with Scorch's own thermite, remove its self-damage and restore 10% of maximum shields per second, capped at full shields. Damage dealt to enemies is not the trigger. Recovery must work with native self-damage immunity such as Tempered Plating. Never gain shields from enemy or allied fire by accident. |
| Scorch: Heat Shield damage heals health | Low-Medium | Heal 20% of actual hostile Heat Shield damage, capped at 5% of the attacking Titan's maximum health per second and at full health. Cover both native and borrowed Heat Shield. Exclude blocked bullets, allies and damage that was rejected. Preserve doom. |

### Suggested shotgun control and provisional starting values

The user authorized choosing unspecified starting values and later requested
implementation. Values in this section are provisional and may be tuned after
combat testing; they do not replace the confirmed choices above.

Suggest **B** as a separate Legion shotgun toggle. The installed default PC
keyboard layout in `r2/cfg/config_default_pc.cfg` does not bind B. It binds V to
Titan Core and G to Titan utility; those defaults and borrowed keys 1-9 should
stay intact. No personal binding file was found in the inspected locations, so B
is not confirmed free in the user's custom controls. Do not overwrite a custom
binding. The implementation observes an unbound B without writing a binding;
the explicit `cmd fd_shotgun` command remains available for a user-chosen key.

Proposed toggle behavior: B enters shotgun mode and remembers the current native
close/long-range selection; B again restores that selection. If the player uses
the normal mode-switch control while in shotgun mode, exit shotgun mode and
perform the normal close/long-range switch. Keep standard Power Shot available
using the remembered native mode, then return to shotgun mode when the cast ends.
This switching behavior is part of the implementation requested after the plan;
native verification and player testing must confirm it works.

| Effect | Provisional starting balance | Main player check |
| --- | --- | --- |
| Sword Core Arc Waves | One native-strength Arc Wave per sword swing, with native range and slow. Count generated waves as Core attacks for the existing Core damage modifiers, applied once alongside Firepower. | Wave direction, ground following, multi-target swings and damage stacking. |
| Phase Dash fire trail | Each ground segment lasts 6 seconds and deals 50% of normal native Fire Wall damage per second. Use native fire width, with no added fuel-canister effects. Overlapping segments from the same trail do not multiply its damage. | Ground coverage, visibility, damage ownership and native/borrowed movement. |
| Legion shotgun | Hold primary fire for repeating 16-pellet blasts. Each blast has a 0.2-second charge; total interval is 0.5 seconds including charge, for at most 2 blasts per second. Spend 10 Predator Cannon rounds per blast and use full normal close-range Power Shot base damage and knockback, with native spread and range. This replaces the provisional 50% damage value at the user's request on 2026-10-23. No separate ability cooldown. | Close-range damage, knockback, reload/ammo cost, charge responsiveness and interrupt handling. |
| Legion shotgun during Smart Core | Keep Smart Core's native ammo behavior and the confirmed firing-time damage ramp. Apply both to shotgun blasts; do not add a separate shotgun Core bonus. | Sustained firing and correct cleanup after Core ends. |
| Tone primary and Tracker Rockets | Multiply 40mm primary fire rate and Tracker Rocket burst fire rate by 1.5. Keep rocket count, lock requirements, reload time and ability recharge unchanged. | Faster primary rhythm, complete rocket volleys and simultaneous physical inputs. |
| Salvo Core | Multiply direct/explosion damage, inner/outer damage radii, rocket visual size and explosion visual size by 1.5. Keep missile count, firing rate, guidance, collision size, sound, force and camera shake native initially. | Visible strength, actual blast coverage, aiming and effect load. |
| Flight Core clusters | Each actual missile impact creates one cluster field with native Cluster Missile radius, 25% of normal native cluster damage per burst/tick and 2 seconds of cluster activity. Keep the original Flight Core missile damage. Added fields cannot create more fields. | Many overlapping impacts, damage totals, entity load and FPS. |
| Railgun nuclear ejection | Use the native nuclear-rodeo blast damage, radius and timing as the starting reference, with no added evolution multiplier. Preserve player ownership and normal kill/wave credit. | Weak-point lethal-hit detection, nuclear animation, already-nuclear targets and friendly/Harvester damage rules. |
| Evolved Tripwire durability | Keep native pylon health and placement/build time. Apply the confirmed three-set limit and 10-second rearm, with no extra damage bonus. | Enemy destruction, oldest replacement and persistence through death, waves and checkpoints. |

Confirmed rates remain: Scorch's own-fire shield recovery is 10% of maximum
shields per second; Heat Shield heals 20% of actual enemy damage, capped at 5%
maximum health per second. Multiple owned fire patches do not multiply the
shield recovery rate. The Heat Shield cap is shared by all victims and native/
borrowed copies on that Titan, rather than being a new cap for every victim.

Smart Core's starting implementation plan uses a linear ramp from 1x to 2x over
five accumulated seconds of actual firing. Wind-up, charge without a shot and
dry fire do not advance it. Pauses hold progress; Core ending resets it. These
event details must be checked with the native cannon and proposed shotgun.

### Evolution acquisition proposal

**Deferred:** the user wants to focus on the evolution effects first. The
following acquisition ideas remain proposals, not required decisions before
effect work. Do not add new base augments or choose permanent prerequisites yet.

- Prefer an evolution that enhances its base augment in place, rather than
  adding another active button. Keep one shared collection per player and run;
  chassis compatibility controls effects. A passive evolution adds no borrowed
  power slot and must not move an existing key or reset its cooldown.
- Keep the base augment recorded, with a separate evolution flag. Do not give
  both versions' replacement effects twice. Proposed category rule: one evolved
  branch still counts as one augment; unrelated owned bases keep their own counts.
- Offer an evolution only after its required normal augment is owned and while
  the current chassis can use the result. Validate free cards, rerolls and paid
  purchases on the server, including stale cards. Use the existing menus and
  simple one-line descriptions. Do not add a new layout without approval.
- Phase Dash, Laser Shot, Tripwire and Heat Shield have clear ability-augment
  parents. Core Conduit is another possible parent for Laser Shot's charge power.
  Arc Wave or Melee Repair could unlock Ronin's sword evolution; Cluster Missile
  could unlock Northstar's Flight Core evolution. These are examples, not choices.
- Legion's weapon mode, Smart Core, Tone's native attacks, Railgun nuclear kills
  and some Scorch effects do not have exact matching normal augments today.
  Select suitable existing parents, add simple base augments, or use a separate
  evolution unlock condition. Native ability ownership alone does not meet the
  proposed requirement to acquire a normal augment first.
- Enhance both native and borrowed copies where applicable, as confirmed.
  Keep independent native/borrowed cooldowns and apply each effect once. Core
  and weapon evolutions still require the matching actual Core or weapon.
- Price, offer frequency, a run-wide evolution limit, multiple evolution branches
  from one base, and whether acquiring the parent enables same-opening offers
  remain undecided. Do not silently inherit the normal 500-coin price.

### State, stacking and testing plan

Save evolution ownership with the existing shared build. New Starts clear it;
manual Resume retains supported ownership and keeps the fresh-Pilot rule.
Development grants remain owned during retries. When paid acquisition is added,
retries must remove failed-attempt paid acquisitions and refund the real amount
once, while preserving once-only free wave rewards. No evolution price or paid
purchase path is implemented yet; normal augment refunds remain in place.
Older saves load without evolution flags. Keep permanent progression and saving.
The live Smart Core ramp resets per activation and cannot leak into later Cores,
another chassis, a replacement Titan or an Encore activation.

New Arc Waves, fire trails, clusters and nuclear blasts need explicit ownership
and source tags. Apply normal Firepower and intended Core modifiers once; never
let their added damage create an endless proc chain. Test Overdrive, Extended
Operation, Encore, stored Core duration and native Aegis/kit effects. Healing and
other damage-based recovery use actual permitted damage, not an unbounded
per-target reward. Scorch's thermite shield recovery instead uses confirmed
contact with his own fire and a defined recovery rate; it is not damage lifesteal.

Permanent evolved Tripwire is new persistent equipment. Existing deferred
Tripwire/Tether reconstruction does not already support it. Specify placement,
health, owner, armed state and remaining rearm time in checkpoints, with silent
cleanup and no duplicated damage or traps during retries and Resume. Preserve
the three-set placement order so replacement still removes the oldest set after
restoring. Ordinary Titan death and wave transitions must not delete these sets;
enemy destruction and replacement must not start a new rearm cycle.

Suggested implementation order, only after a coding request:

1. Settle remaining effect controls, triggers and numeric starting values;
   leave acquisition rules and parent augments deferred.
2. Prototype Legion's mode and Tone's simultaneous fire in fresh test copies;
   prove impact handling and Tripwire rearming before building the full system.
3. Add evolution ownership, a development test activation path, retry rollback
   and backward-compatible saves. Keep acquisition separate so later prerequisite
   and shop decisions do not require rewriting the effects or saved ownership.
4. Add the damage ramp, charge gain, healing and shield effects first, then
   Salvo Core scaling, sword Arc Waves, fire trails and Flight Core clusters.
5. Finish nuclear behavior and permanent Tripwire with persistence support,
   then integrate the proven Legion/Tone behavior.
6. Run focused native tests in fresh copies under `.fd-preparation/testing`,
   retain clear results and remove temporary copies. Update dependency override
   records if upstream files change. Do not touch the user's running game.

Player testing must still confirm physical controls, visible effects, combat
balance, sustained firing, full matches, normal retries, Save/Resume and LAN.
Source review and startup tests cannot confirm these. Native firing checks now
prove the true third Legion mode and Tone primary input during Tracker Rockets;
the full match, control and balance checks still need players.

## Permanent friendly Titan buff: 2026-10-21

Destroyed friendly Titans return after 30 seconds instead of 60. This applies
to all runs, independently of final-wave testing. Keep one guard and two hunters,
independent slot timers, immediate initial/retry drops and the first-retry refill.
Old checkpoints still accept waits up to 60 seconds; restoring them caps remaining
waits at 30 seconds without changing their saved files. Shorter saved waits stay.

## Retired temporary final-wave testing: 2026-10-21

Retired by the 2026-10-23 normal-start request above. The following records the
old developer behavior; live play cannot activate it through a console setting.
The user had requested final-wave starts with 5,000 run coins for testing.
Read the final index from the selected map's installed `WaveSpawnEvents` rather
than assuming five or the planned twenty waves. Start with fresh ownership and
normal prices, one reward choice for that wave and a normal opening shop break.
Do not pay or grant rewards for skipped waves. Set matching checkpoint wave
metadata so combat and intermission saves remain valid. This metadata advances
the run's wave position; it is not a normal full-match progression benchmark.

Apply the 5,000 coins once during new-match setup. Manual Resume must retain its
saved wave, coins and purchases even while this setting is on. Preserve saving,
permanent profiles, normal retries and failed-attempt rollback. No menu layout
changes are needed. Player tests must cover natural combat, retries and actual
Save and Leave / Resume with this temporary setup.

Use the newest dated section for current behavior. Older plans and completed
checklists keep their original values; the [augment catalog](FD-Augment-Catalog.md)
lists all 38 current augments with effects, cooldowns, limits and category bonuses.

## Wave payout balance: 2026-10-21

The user approved increasing the base wave payout according to human player
count. Scale only the normal between-wave `fd_money_per_round` payout by
`4 / human defenders`. A 600-coin base becomes 2,400 / 1,200 / 800 / 600
per human with one / two / three / four humans. Use exact 4/3 for three humans;
round down to whole coins for other configured bases. Clamp the divisor to 1–4.
Read the current playlist's actual base rather than replacing it with the script's
600-coin fallback.

Count human Militia players once when the base payout is issued, including dead
humans. Exclude player bots, friendly NPC Titans and enemies from the count. Use
that same roster and amount throughout the base payment. Bots keep their native
base payment; native late-join catch-up stays unscaled so it does not accumulate
historic solo multipliers. The existing final-wave finish path is unchanged.

Keep combat earnings, MVP/no-death/flawless bonuses, free reward choices, prices,
refunds, bank transfers, saves, permanent progression and native retry rules.
Restored money must not receive another multiplier or replay a completed payout.
The original 5,000 wallet cap was removed in the October 24 follow-up above.
Do not rebalance NPC kill credit or automatically bank money here.

Check native solo payments and unchanged bonuses, 1–4-player calculations,
NPC exclusion, failed-attempt bank rollback and durable checkpoint balances in a
fresh copy. Natural matches, large balances and real LAN population changes remain
player checks before further economy tuning.

## Arc Trap Resume crash: 2026-10-21

The Homestead wave-5 Resume failed twice because carried inventory already held
`mp_weapon_arc_trap`, while deployed-trap reconstruction tried to give another
copy in `OFFHAND_EQUIPMENT`. The engine rejects that second slot. Reuse an
existing offhand Arc Trap for projectile creation without changing its entity,
mods, ammo, carried inventory or metadata. Use the existing temporary-launcher
path only when no Arc Trap is equipped, and clean it up on success or failure.

Preserve existing saves, including carried/deployed records with matching IDs.
The overlap alone does not establish which record should be removed. Keep world
restoration idempotent by deployed ID; never consume a carried item just to rebuild
the world. Verify copied-profile component checks and combat/intermission Resume
across fresh processes. Physical trap use, natural retries and full matches remain
player checks.

## Augment revision: 2026-10-21

Approved implementation: remove Field Repair, Emergency Thrusters and Emergency
Activation. The 38-ID pool has Defense 9, Mobility 7, Firepower 10, Core 7 and
Pilot 5. Block retired IDs in paid/free/reroll/claim paths and active builds.
Accept older checkpoint ownership, cards and actual-price payment records;
keep retired ownership inactive and refresh stale cards. Preserve saves,
permanent progress, once-only rewards and normal retry rules.

- Last Stand: refill shields once at first native doom entry per actual Titan
  life; take 30% less ordinary damage throughout doom. Multiply this with Defense,
  Shield Gate and Core Guard. Preserve native doom drain, executions, instant
  destruction and forced kills. Melee Repair still heals without removing doom.
- Combat Strafe: remove 70% of the aiming/firing movement penalty. For native
  movement scale `s < 1`, use `0.7 + 0.3*s`; preserve ammo/fire rate and refresh.
- Titanless: Pilot ownership, separate from the one-combo limit and Battery
  Raider. Keep its effects and Titan restrictions. Migrate legacy shared Titanless
  into Pilot ownership in memory; retain original paid cost and refund it once
  on a failed-attempt retry. Earlier Titanless ownership survives retry. It adds
  no Firepower or other Titan category count.
- Core Conduit: multiply positive Core charge gains once by 1.5. A gain of 10
  percentage points becomes 15 before other independent gain modifiers. No passive
  generation, extra storage or multiplication of restores/transfers/spending.
  In-game description: `Gain a 1.5x core multiplier .`
- Without Emergency Activation, normal Core activation requires 100%; preserve
  the separate free Encore path and 200%/400% category storage.

Keep native menus and one-line descriptions. Check components on fresh test
copies; the player still tests combat balance, especially Last Stand with Defense
and Melee Repair, physical controls, natural retry/Resume, full matches and LAN.

Updated 2026-10-21. [README](../../README.md) describes installed behavior;
[remaining work](FD-Roguelike-TODO.md) separates future work and manual checks.
Superseded history through 2026-10-11 was removed in the 2026-10-18 cleanup;
[recent history](../history/README.md) and current guides remain.

## Monarch native missile volleys: 2026-10-21

The user reports shortened fully locked volleys on Monarch even while the target
stays alive, and approves extending the borrowed-power fix to its native launcher.
Keep partial locks, partial recharge, native six/twelve capacities, damage, recharge
and normal death/body/Core interruptions. Do not force every cast to a full volley.

The local shoulder-launcher weapon definition now calls a small MP wrapper. In
Frontier Defense, player Monarch casts snapshot available charge and completed
locks on the first shot and restore that committed total after every native firing
callback. Reset the snapshot at each new burst because the native offhand persists
between casts. Native projectile targeting/fallback stays in use; other owners
and game modes pass through unchanged. Both launchers share the budget calculation;
the borrowed launcher retains its ten-shot capacity and one-volley carrier limit.

Native input reproduced six completed locks but only five actual missiles against
a surviving target. Preserve the burst budget on the client as well as the server,
even when the native client callback skips predicted projectile spawning. That
native early return must not skip the wrapper's burst state. Keep native charge
accounting and the entry check unchanged. Test traces and failed diagnostic
experiments belong in the local verification report, not the feature rules.

Burst protection alone still reproduces the short volley. A bounded server
continuation now uses the native firing callback for only missing committed shot
indexes if the offhand controller stalls. It cancels on death/body changes,
offhand replacement, phase/context actions, weapon-controlling Cores, cleanup or
an external refill. Each cast has a serial and three-second limit; duplicate shot
indexes cannot spend charge or spawn another missile. Normal offhand-to-primary
animation transitions must not cancel this continuation. After detecting a 0.2s
stall, recover remaining shots at the weapon's native fire interval. Prepare the
native burst count before recovered shots so final target cleanup works, then
clear pending state when recovery completes. Native charge accounting is unchanged.

Test real native offhand input for both capacities: surviving targets, repeated
casts, aim turned away mid-volley, target removal mid-volley, partial locks, partial
charge and unguided shots. Count actual new projectiles and check native offhand,
primary gun/ammo and saving remain. `monarch-missiles-native10` passes all fourteen
firing cases, empty pending state and recharge checks. Local evidence records the
original five-of-six reproduction and failed diagnostic experiments. The borrowed
ten-shot regression passes in `monarch-borrowed-regression01`. Physical input, recovery presentation, Rearm,
interruptions and natural combat remain player checks.

## Drone, text and borrowed-ability follow-up: 2026-10-20

**Final clarification:** cap new ownership at **nine borrowed Titan powers**.
Native abilities, passive augments, backup guns and Pilot powers do not count.
Block a tenth borrowed power in purchases, offers, rerolls and claims. Number the
compatible powers **1, 2, 3... in acquisition order without gaps**, including after
chassis changes or retry removals. Remove Shift-number controls. This replaces the
earlier stable/gapped-key and 18-slot proposal below. Shared ownership remains;
only the compatible list's numbering changes with the chassis. Preserve older
over-cap ownership as requested; activate its first nine acquired borrowed powers
only and keep the remaining owned powers inactive. Do not delete saved ownership.

**Approved missile behavior:** a fully charged, fully locked borrowed missile cast
launches all ten missiles even if a stored target disappears during the volley.
Preserve native targeting/fallback, collision and interruptions on death/body
changes. Latch the volley size at its start and prevent the native mid-volley
fallback from shortening that total. Partial charge or completed partial locks
still fire fewer; keep unused charge and independent recharge. Native Monarch
retains its own six/twelve capacities. `nine-missile02` passes all ten actual
projectiles after removing the target on shot three, plus full/partial, infantry,
drone, multi-target, gun/ammo-return and recharge cases. Native cap/save/refund
model checks pass in `powers-nine-model02`; the final nine-row HUD passes at
1920x1080 in `nine-hud03` and 1280x720 in `nine-hud04`. Reviewed captures show the
list below the minimap, clear of native ability controls, with no clipped labels.

- Standing rule: keep all in-game descriptions simple and on one line. Put full
  feature details in documentation; preserve useful values and controls.
- Standing rule: never disable saving without the user's permission first.
  Saving and manual Resume remain enabled; preserve saves and permanent progress.
- Implemented count change: Salvage Drones spawns **five** friendly rocket drones
  on actual Titan death. Keep the 30-second lifetime, damage ownership and existing
  cleanup/retry guards. Saved equipment restores its recorded count, including
  older partial squads; do not refill it to five on restore.
- Investigate the player's fully locked short missile volley before changing it.
  A lock and full recharge are separate conditions. The native SmartAmmo controller
  returns zero for an invalid stored target; shoulder rockets then enter unlocked
  fallback and reset the burst length using current charge. The borrowed wrapper
  corrects that length only when the first shot is unlocked, so a mid-volley
  fallback can shorten the burst. It also removes the temporary launcher after
  three seconds or an interrupt. These are source findings, not a reproduction of
  the player's exact incident. Earlier full-volley tests used high-health targets.
  Reproduce a full-charge/full-lock target dying or becoming invalid during fire,
  and record projectile counts, burst indexes, target validity and charge before
  selecting a fix. The approved correction above now replaces the investigation-only step.
- The user approved implementing the compact list on 2026-10-20 and explicitly
  required ascending key order, appropriate native ability images and compact
  icon sizes. The [selected layout](FD-UI-Proposals.md#borrowed-ability-hud-proposal-2026-10-20)
  uses square 24-unit icons, short names, aligned keys/status and thin cooldown
  indicators. Use the final nine-power/acquisition-order rules above. Include
  compatible Flight/Wall and Pilot 4/5 in the same list.
  Keep normal abilities, independent cooldowns, full details in Tab/shop and
  separate missile capacity. Hide during scoreboard, death or a different view;
  clear stale or previous-body rows. Hide during native menus as well, so the
  list does not show through reward/shop panels. Native HUD checks pass at both
  sizes; crowded combat, physical controls and further resolutions need player testing.

## Save, Monarch and build balance plan: 2026-10-19

This section is the current approved direction and overrides conflicting save
pause, price and Monarch scaling rules below. Planning came first; the user
requested implementation on 2026-10-19 and then asked to continue until finished.
The revision is coded: 500/200 prices, fixed Monarch stats/no Core heal, buffed
tier-3 missiles and a ten-missile augment, Mortar Hunter checkpoint records, and
manual Save and Leave/Resume. Existing saves and original-price refunds remain
supported. Focused native verification completed on 2026-10-20; results and
regression references are tracked in the TODO and verification guide.
Twenty waves and LAN saving remain separate future work.

### Save and Leave and continuation

- Replace the earlier instruction to keep saving and automatic resume paused.
  Re-enable **Save and leave game** and supported run continuation in the planned
  implementation. Keep **Leave and abandon** and Cancel with their existing layout.
- Preserve existing run saves, valid backups and separate permanent progression.
  Verify run and permanent records before leaving; failed writes keep the player
  in the match with a clear error. Do not roll back newer permanent XP on Resume.
- Retain the approved checkpoint rules: combat saves restart the wave from its
  starting checkpoint; intermission saves retain current choices. Resume creates
  a fresh Pilot with the selected loadout, skips the intro and starts Titan meter
  at zero. Do not promise restoration of an active player body or combat moment.
- Keep once-only free rewards, failed-attempt cash rollback, real paid-price
  refunds, bank transfers and normal retries: two on Easy-Master, none on Insane.
- Check all current purchased equipment before enabling continuation, including
  the newer Mortar Hunter squad. Plan checkpoint support for its purchase, owner,
  surviving count/health and wave/retry restoration state. Resume must neither
  lose an owned squad nor duplicate it or grant an extra same-wave restoration.
  Match the existing combat-start/intermission checkpoint semantics.
- Keep the existing solo local-host scope. LAN saving/join/reconnect support and
  reconstruction of other deferred temporary effects remain separate work.
- **Confirmed:** use manual **Resume Previous Run** selection. Do not automatically
  launch a saved run. Show Resume only for a supported unfinished run, with read
  failures handled separately. This replaces the old blanket pause rule without
  enabling automatic match entry.

### Monarch Upgrade Core without health or stat growth

- Remove the custom 8%-maximum-health heal from every Upgrade Core activation.
- Remove all custom post-core movement, dash-speed, reload-rate, maximum-health
  and maximum-shield scaling. No replacement damage or stat bonus is requested.
  Stop applying old modifiers on restore/refresh as well as on new activations.
- Every successful normal charge-spending Upgrade Core activation fully refills
  shields, including uses after the upgrade pool is exhausted. Refilling shields
  must not increase shield capacity or heal health.
- Retain the first three selected native upgrades and later random unowned native
  upgrades, including Superior Chassis as confirmed below. Once no upgrades remain,
  activations give the shield refill only. No stat-only progression steps remain.
- Multi-Target Missile System remains native upgrade ID 7. If selected for tier 3,
  the third normal Core activation grants it. If another tier-3 upgrade was selected,
  later normal Core levels can grant it from the unowned upgrade pool. Keep that
  progression route; it must not require a shop purchase or free augment reward.
  Detect already-owned native/Aegis upgrades so later rolls do not duplicate them.
- Preserve native upgrade combinations, Missile Racks compatibility, actual-death
  reset and retry preservation. Preserve unrelated kit/Aegis/augment effects and
  the first retry Titan's one-time refill; this change targets Upgrade Core effects.
- Keep Encore's existing exception: add 50% maximum shields, capped at full,
  without health healing or upgrade progression. Second Wind remains an independent
  full-shield effect. Stored charge still spends 100% per normal Monarch use.
- Preserve existing save files and accept supported old Monarch fields when reading
  them; old scaling must never become active again. Remove stale modifiers without
  converting excess capacity into healing. Preserve valid native upgrades and
  charge during ordinary play and retry restoration. Explicit Resume still follows
  the existing fresh-Pilot rule: player Titan life, Monarch life upgrades, stored
  Core charge and Encore reset. Do not introduce player-Titan restoration here.
- **Confirmed:** keep native **Superior Chassis**, including selections, random
  grants and restored ownership. Its native maximum-health increase is the explicit
  exception; remove only the custom scaling and added 8% Core heal. Retain all nine
  native upgrade IDs and unrelated Aegis/kit benefits. Do not add healing when
  applying or restoring the retained upgrade. The old tenth stat step is removed;
  once all upgrades are owned, further normal cores refill shields only.

### Build prices

- Augments cost **500 run coins**; each of the five upgrade rows costs **200 run
  coins per point**, with five points per row. Use these prices in normal and
  testing modes. A full row costs 1,000 coins; two bought augments cost 1,000.
- Keep all existing effects, rank caps, compatibility/category bonuses and free
  reward rules. Keep Arc Trap and other native Armory prices and behavior. Keep
  the separate Mortar Hunter squad at 1,000 coins. No trap nerf is approved here.
- Update server payment, defaults, displayed prices, affordability and retry
  records together. Refund the actual amount originally paid, including older
  750/300 purchases restored from a valid save; do not recompute old refunds from
  the new price. Do not retroactively refund existing purchases.

### Multi-Target Missile System buff and new augment

Confirmed targets: **1.5x explosion radius**, targets include hostile infantry
and drones as well as Titans, **half cooldown time**, and **half lock-on time**.
These are multipliers against the applicable native Multi-Target Missile System
baseline, not against the previous result of applying the buff.

The user clarified that this is the **tier-3 Multi-Target Missile System**, not
Monarch's base Rocket Salvo. Leave the base salvo unchanged. Buff the
tier-3 version and use that upgraded version for the new borrowed augment.

- **Confirmed:** keep Multi-Target Missile System as Monarch's normal tier-3 Core
  choice and offer the **Firepower** augment to other Titans only. It does not
  replace a Core choice. Monarch cannot buy, receive or activate a second copy
  through the augment. Shared ownership can remain while switching to Monarch,
  but the augment is inactive and adds no compatible Firepower count on Monarch.
- Installed augment: **Monarch's Multi-Target Missiles**, price 500, one distinct
  Firepower ID in the shared collection. Offer through paid and free pools only
  when compatible. It retains normal chassis abilities, uses the next free added
  Titan key (1-9, then Shift+1-9), and has its own cooldown under borrowed-power
  rules. Do not grant other Monarch upgrades to the borrowed copy.
- **Confirmed 10-missile augment:** a full charge holds **10 missiles total** for
  one full volley, allocated among locked enemies; this is not 10 per target or
  10 distinct targets. Align full-volley budget, per-target lock ceiling, actual
  projectile spawning, charge consumption and HUD so one target can receive all
  10 and multiple targets share the same 10. Retain native partial-lock/partial-
  charge firing behavior; an incomplete use may fire fewer. Do not infer capacity
  from the 400 raw ammo units in the native shoulder-rocket file.
- Keep Monarch's native missile capacities unchanged by this 10-missile request:
  the source tier-3 system uses six without Missile Racks and twelve with it.
  The borrowed augment has a fixed 10-missile capacity, without requiring or
  inheriting Missile Racks, Monarch Core levels or other Monarch upgrades.
- Start with native per-missile damage, range, flight speed and distinct-target
  limits. The new augment's count is the explicit exception. Increase radius;
  do not also increase direct or splash damage per missile. Preserve
  normal collision, shields, hostile-only targeting and line-of-sight restrictions.
  Drones means hostile NPC drones, not friendly Mortar Hunter/Salvage Drones or
  interception of arbitrary projectiles. Check supported drone classes explicitly.
- Audit effective FD weapon mods before choosing exact constants. The source has
  120/200-unit radius branches, 18-second recharge and a 2-second delay, plus
  native upgrade variants and lock/new-target delays. Use the active FD variant;
  do not treat an unused branch as the gameplay baseline. Apply the radius,
  cooldown and lock multipliers to both tier-3 variants, with and without Missile
  Racks. Do not apply them to base Rocket Salvo without tier 3.
- Timing interpretation: halve both recharge and post-fire recharge
  delay, and halve each acquisition/new-target delay once. Retain native firing
  and cooldown-start behavior. Apply the existing ability shop time multiplier
  afterwards: baseline T becomes 0.5T without ranks and 0.3T at rank five. This
  interprets "2x faster" as half time, retaining existing shop cooldown stacking.
- Use native missile fonts, icons, lock feedback and animations in the approved
  menus. Update the catalog, category/pool totals, Tab text, cooldown handling and
  source manifests. The installed catalog has 41 augments, with 11 Firepower IDs.
  Guard temporary weapon return,
  held-shield/Core restrictions, ammo,
  failed casts and cooldown cleanup on death, disembark and retries.

### Monarch source audit and corrected assumptions: 2026-10-19

This is a read-only source review for planning, not a native gameplay pass. Checked
the live `fd_rl_monarch.nut`, managed/native `mp_titancore_upgrade.nut`, Monarch
weapon/settings files and the available native missile/Rearm/Siphon controller
copies. Verify effective values in a fresh native test copy during implementation.

| Part | Existing role and what this revision must preserve |
| --- | --- |
| Base kit | XO-16, Rocket Salvo, Energy Siphon, Rearm and Upgrade Core. The missile augment does not grant this whole kit. |
| Tier 1 | Arc Rounds changes the XO-16 and magazine; Missile Racks increases missile capacity; Energy Transfer lets Siphon restore friendly Titan shields. |
| Tier 2 | Rearm and Reload (Rapid Rearm) improves Rearm activation and XO-16 reload; Maelstrom upgrades smoke; Energy Field gives Siphon an area effect. |
| Tier 3 | Multi-Target Missile System replaces the ordinary salvo with the locking weapon; Superior Chassis increases native health capacity and prevents critical hits; XO-16 Accelerator changes the gun's damage/firing behavior. |
| Later Core levels | The solo mod rolls unowned upgrades across all nine IDs after the first three selected uses, including tier-3 missiles. Core category storage and shop meter gain affect charge, not ownership of these native upgrades. |

Corrections and implementation checks:

- **Names do not establish missile counts.** Earlier conversation called the base
  weapon "quad missiles". Its live multiplayer Rocket Salvo definition specifies
  a six-shot burst and Missile Racks specifies twelve; do not change the base
  weapon to four to match that wording. The tier-3 locking weapon is a separate
  class. Its no-Racks mod sets six total/heavy-target locks; its Racks variant
  inherits twelve. NPC burst settings of three/six are not the player capacity.
- **Native benefits are not the removed custom scaling.** Keep Rapid Rearm's native
  reload-time multiplier of 0.75, normal Rearm resetting missile/Siphon resources
  and dash charge, and Superior Chassis's native +5,000 maximum health/critical-hit
  protection. The request removes repeated custom stat steps and the custom 8%
  health heal, not these native upgrades, Siphon shield recovery or batteries.
- **Rearm changes practical missile uptime.** Test a native tier-3 volley, Rearm,
  another volley and natural recharge, with ability ranks and Missile Racks.
  The borrowed augment gets its independent timer; no new ability reset by
  another chassis's tactical, battery or Core is implied by borrowing missiles.
- **Cooldown is resource-based.** Shoulder rockets spend charge in fractions tied
  to the total missile budget. The source has 18-second recharge plus 2-second
  delay; the planned multipliers give 9+1 before other legitimate modifiers and
  5.4+0.6 at ability rank five. Launch time, partial charge and Rearm affect actual
  time between volleys, so a single tooltip number is not proof of full recovery.
  Match the augment's full-capacity recharge duration to this buffed native basis;
  do not recharge 10 missiles at a rate accidentally inherited from a six-shot copy.
- **Salvo conversion uses ammo.** Rocket Salvo reports a charge weapon because of
  its firing windup, but its cooldown resource is regenerating ammo. When ID 7
  replaces it with the locking weapon, convert remaining clip/max-clip into
  available charge. Do not treat a zero windup-charge reading as a full refill.
- **Locks have multiple limits.** The source has eight distinct targets, separate
  total/heavy-target lock budgets, 0.3-second acquisition settings and a separate
  0.3-second new-target delay. Halving those acquisition delays does not mean all
  ten missiles lock in 0.15 seconds. Keep lock retention/debounce separate from
  faster acquisition; do not shorten retention without a reason. Replace the
  tier-3 large-target-only filter so enemy infantry and NPC drones really qualify.
- **Use multiplayer/FD values.** The source MP explosion radius is 120, so the
  expected target is 180; the 200-unit SP branch is not the Frontier Defense Expanded baseline.
  Preserve the native FD per-missile damage modifier and apply legitimate owned
  Firepower damage once. Confirm effective loaded values before claiming results.
- **Capacity and balance need separate checks.** Ten missiles is more than the
  six-shot native tier-3 no-Racks capacity and less than its twelve-shot Racks
  capacity. Test single-target and multi-target volleys, partial locks, drones,
  no-lock fallback and exactly 10 maximum projectiles per full augment volley.
  Do not compensate with an unrequested per-missile damage change.

### Implementation order and acceptance

1. Planning decisions are confirmed: manual Resume, retained Superior Chassis,
   buffed native tier-3 missiles and a borrowed augment for other Titans only.
2. After a separate coding request, implement new prices and Monarch state cleanup.
3. Implement and verify the native missile buff and borrowed copy with shared
   collection/offer/key/cooldown integration, without replacing normal abilities.
4. Complete checkpoint compatibility for the changed Monarch state and current
   equipment; verify save/leave/restart/continuation before removing live pause gates.
5. Use fresh test copies, preserve evidence and remove temporary copies. Update
   local/upstream manifests only when game source changes. No commits or uploads.

Native checks must cover actual payments, old/new-price refunds, all nine chassis,
Monarch health unchanged on Core use, capacities unchanged except for retained
native upgrades such as Superior Chassis, fixed movement/reload scaling, shield
refills after exhaustion, Encore/Second Wind, old saves and failed writes. Check
missile infantry/drone locks, unchanged base Rocket Salvo, obstruction/shields,
both tier-3 upgrade variants,
radius and timing ratios, Firepower ownership and exactly-once modifiers. Player
checks remain for physical lock/release input and animations, crowded combat,
Monarch survival, equipment/reward/retry continuation, full matches and LAN combat.
Measure balance on current five-wave maps; twenty waves remain planned.

## Next work: HUD, Aegis review and mortar hunter squad: 2026-10-18

### Player changes confirmed 2026-10-19

These decisions replace the older HUD/container and drone repair rules below.
Remove the Teammates heading and background, leaving the existing three Titan
stat rows. The first row stays level with the information tooltip and sits near
the right edge with a scaled 30-unit margin, as requested in the later adjustment
on 2026-10-19. The information tooltip has priority when it appears. Keep the toggle,
custom positions, names/roles, numeric health/shields and destroyed states.
Native cockpit RUI cannot reliably cover VGUI text through sort order alone.
Keep the native information card unchanged and temporarily hide only stat rows
that intersect its area during its ten-second display. Rows outside that area
keep drawing; covered rows return when the card closes. The title remains only
as an invisible zero-height layout anchor. No visible container is retained.

An already-purchased Mortar Hunter squad returns to four full-health drones at
each new wave. Fill missing slots and heal living bodies; do not replace or warp
survivors. Reuse a missing drone's flight sector so surviving and replacement
drones keep distinct flight goals. Apply this once per wave, before freezing retry equipment. A retry of
the same wave keeps combat-start restoration and must not add another free refill.
Free manual repair near the Harvester is available whenever any drone is damaged
or missing, restoring all four to full health. Use the native screen hint and use
binding: **Press E to repair Mortar Hunter Drones** (following the user's binding).
There is no repair prop, world label or drone HUD panel. Keep the purchase price,
buyer ownership, duplicate guards, paid refunds and normal game retries.
The separate drone AI settings suppress native drone name/owner plates; the
three friendly Titan overhead plates remain unchanged.

Investigate Legion borrowed-power failures while spinning/firing the minigun.
Check native model deployment, attack callbacks, exact weapon return, ammo/mods,
held-shield release and cooldown behavior. The user confirmed that failed presses
do not start cooldowns and occur outside Smart Core. Keep the Smart Core
restriction, as explicitly requested, and native Power Shot safety rules.
Record reproduced failures and focused native checks separately from
physical controls, full matches and LAN.

Implementation requested on 2026-10-18. The Teammates placement/toggle and removal
of live Aegis HUD work are installed; native verification and player checks are
tracked in the TODO. The drone squad and save-pause repair are installed;
native audit results and regression references are in verification.
This section replaces the older HUD placement requirements below.
The later 2026-10-19 revision above replaces this section's original save pause
and full-wipe repair rules. Manual continuation and partial squad repairs are now
installed. The [four-part checklist](../history/TODO-Before-Player-Report-2026-10-27.md#next-work-hud-aegis-review-and-mortar-hunter-squad-2026-10-18)
tracks implementation, verification and player checks.

1. **Teammates:** place the existing three-Titan panel near the right edge, below
   the large native notification card and Titan health bar. The user requested
   the farther-right adjustment on 2026-10-19. Keep names, GUARD/HUNTER roles, numeric HP and
   shields, destroyed states and native overhead nameplates. Add a remembered
   **Show teammates HUD: On / Off** setting, default On, in Entity Status settings.
   Apply it immediately. Preserve intentional custom positions and HUD scaling.
2. **Aegis display:** remove the live HUD block. Keep existing menus, their native
   bar and compact rank/fractional XP/percentage/remaining-XP line, including live
   menu updates and maximum-rank presentation. Do not change the approved layout.
3. **Aegis audit:** compare the actual native rank table and summary bonuses with
   our early milestone payments, unpaid-summary balance, contribution splitting
   and permanent local storage. Check failed attempts/retries, final defeat,
   abandon and Save and Leave, including write failures and restart. Keep earned
   XP without duplicate awards or invented victory bonuses. A checkpoint must not
   roll back newer permanent XP. Test save paths in isolated copies; do not enable
   live saving. Verify the earlier 340/420/440 XP thresholds and five-wave payout
   estimates, rather than treating source calculations as gameplay proof. Review
   the effective retry settings against the working rules before changing them.
4. **Mortar Hunter Drone:** sell one four-drone squad for **1,000 run coins** in
   **Upgrades**, with at most one active squad per player. Use a separate rocket-
   drone variant. Hunt Mortar Spectres first, then Mortar Titans; otherwise return
   near the Harvester and provide nearby support fire. Find clear positions above
   or beside enemies and move around roofs/shields with normal collision, sight
   and damage rules. The whole squad's tuning target is **6-10 seconds** to clear
   an ordinary mortar Spectre squad after reaching a clear shot; Titans take longer.

Keep surviving drones and their condition across waves; individual losses are not
automatically replaced. After a full wipe, the buyer can rebuild four drones
**for free with E at the Harvester**, during combat and between waves, through a
sentry-style interaction. Require the purchase, block partial-squad rebuilding
and repeated/concurrent requests, and preserve other Harvester interactions.
Keep the existing three friendly Titans and their replacement rules.

The squad uses player-owned kill/damage credit for Aegis, with correct owner/source
attribution and normal owned-attack modifiers applied once. No separate Aegis rate
or per-kill Aegis award is added. Use native icons and brief text; no detailed drone
panel or extra Teammates rows. New Starts clear the purchase and units. Follow
existing paid-purchase refunds and combat-start equipment restoration on retry,
including partial squads/free rebuilds. Run finish/abandon cleans up the drones.

Prove rooftop flight, shield flanking, target changes and native attacks before
shop integration. Player testing must cover combat time, durability, prices,
physical E use, wipes/rebuilding, retries, full matches and LAN. Reaper rooftop
movement is unproved here; a Reaper is not the selected first implementation.

Installed implementation: a separate 250-HP drone and rocket weapon leave stock
and Salvage Drones unchanged. A bounded collision-tested flight search handles
roofs and shield arcs, keeps useful firing angles and holds a clear firing
position; native missiles handle hits and shield absorption. Each
volley captures its owner's current living Titan/Auto-Titan, or selected next
Titan when none is alive. Native attacks use that captured player/run/chassis
context and the existing Aegis ledger. The six-row Upgrades list keeps its five
upgrade rows. The native use screen prompt repairs damaged or missing drones near
the Harvester. Retry restores exact earlier count, health and positions, including
an empty squad. Stale callbacks cannot repair a replaced squad. Drone checkpoints
now preserve owner, condition and the wave-restoration marker.

The Aegis audit keeps the native formula: remaining retries + completed waves +
attempted-wave milestones + composition + applicable victory/boost bonuses.
Early halfway/completion payments are 1 XP each; the summary pays its unpaid
balance once. Failed-attempt XP remains permanent and is removed from the next
attempt's summary deduction. With the installed retry defaults, five-wave solo
wins without boosts give Easy/Regular 14, Hard 21, Master 28 and Insane 33 XP.
Native rank 20 needs 340 XP, rank 24 starts at 420 XP, and stored XP caps at 440.
On 2026-10-19 the user confirmed normal game retries: two on Easy-Master and zero
on Insane. This replaces the earlier three-retry requirement; no retry change is needed.

The original audit used a false pause constant in UI/server and enabled saving
only in disposable copies. The 2026-10-19 revision above enables explicit solo
saving and manual Resume after checkpoint checks. Abandon and final-match exit
verify permanent progression; failed verification keeps the player connected.
Existing run records are preserved.

## Aegis numbers and EntityStatus: 2026-10-17

The player selected live HUD plus existing Aegis menus. Show earned rank,
fractional XP within that rank, the next threshold, percentage and XP remaining.
Use native thresholds and a clear maximum-rank state. Keep the underlying XP
rates, contribution splitting, unlock rules and integer native progression APIs.
The HUD follows the living Titan/Auto-Titan, or the selected next Titan when none
is alive. Menus show the Titan being inspected. Display XP to three decimal places.
The player chose a compact menu XP line directly below the existing Aegis bar,
instead of a separate block beside the Titan model. Keep the existing panel layout.
After reviewing the normal Pilot view, the player chose the live Aegis block
below the minimap, with the AI status panel directly underneath. Scale this
default group with the HUD and recognize EntityStatus's old saved default position.
Send changed XP for all nine types to the client/UI without waiting for a disk save.
Keep run saving/resume paused.

Install the pinned Team036 EntityStatus 1.5.6 dependency and reuse its display.
The player chose **only the three friendly AI Titans**, with **name, role and
numeric health/shields**. Do not show humans, the local player or a replacement
countdown in this panel. Keep the existing overhead native nameplates. Friendly
rows use server snapshots and keep slot names/roles when a body dies or returns.
Show a destroyed state while absent; retain one guard/two hunters, the 60-second
replacement rule and immediate initial/retry drops. Never create fake players or
give NPCs player ownership. NPC rendering must skip player-only APIs.

Keep EntityStatus's native resources/settings. Remove its unused missing
ModSettings_AddHelp call for the pinned FD runtime, guard zero shield capacity,
and keep enough row spacing for the added shield text, including old saved gaps;
hide the HUD in menus/scoreboard/replay and expire stale NPC snapshots. Track
modified dependency files and the package hash. Native checks and player testing
are recorded in verification and the TODO.

## Grapple, Melee Repair and player-style names: 2026-10-17

The player approved coding after confirming these rules:

- Movement Demon's added Grapple uses key 5, up to eight seconds, release to end,
  and a separate 15-second base cooldown affected by Pilot ranks. Track the actual
  launched hook by its movement; the hook entity remains after a cast ends,
  and `HasGrapple` reports native weapon availability. Start cooldown only after a hook launches.
  Supply native Grapple weapon settings in an empty unused Pilot offhand slot
  when the normal tactical is different; remove that temporary weapon at the end.
  Preserve the exact tactical, grenades, guns and native
  grapple meter. Restore the meter only after native cleanup. Movement Demon
  enables the engine Grapple setting through the normal resource-preserving stat
  update; remove that setting when ownership ends or the player becomes a Titan.
- **Melee Repair** is a passive Defense augment. Each successful enemy Titan melee
  hit heals 5% of the attacking body's current maximum HP, capped at full. Include
  punches, Ronin swords/Sword Core and the player's Auto-Titan. Native doom still
  allows healing within the doomed health pool; keep doom and execution rules.
  Buying/applying augments or refreshing ranks while doomed must retain that
  native HP cap instead of restoring the healthy Titan maximum.
  Misses, blocked/zero damage, friendly damage, guns, executions and unrelated
  friendly NPC attacks do not heal. Shield-only and shield/health hits heal once.
- Use normal shared ownership, purchase/reward duplicate guards and retry rules.
  All nine chassis can use and count it. The pool is now 40 IDs: Defense 10,
  Mobility 8, Firepower 10, Core 8 and four separate Pilot IDs. No new ability key.
- The player rejected separate floating labels on 2026-10-17. Use the complete
  native `ui/targetinfo_titan` player-style nameplate, with each slot name in the
  player-name field above its health/shield bar. The native automatic plate reads
  the empty boss-player name for ownerless NPCs, so friendly-only AI settings
  suppress that automatic plate and the client supplies the same native asset.
  Keep real NPC ownership and combat AI; presentation flags do not create players.
  Keep the five-name list, distinct stable slot names, one guard/two hunters and
  drop timings. Hide plates during scoreboard, replay, blocked sight and invalid
  viewer/dead entity states. Remove the rejected Label resource.

Focused native results and regression references belong in verification and the
TODO. Physical controls, full combat, replacements/retries and LAN need players.

## Native Frontier Defense Expanded menu: 2026-10-16

The player approved replacing the screen after Frontier Defense Expanded with the
private match menu's native controls. Remove team panels and chat. Reuse the
expandable heading/button rows, start buttons, game fonts, highlights and map
preview without opening a server lobby or using private-match connection logic.

Keep Start New Run and conditional Resume Previous Run above Match Setup
(Map/Difficulty) and Settings (Controls/Audio/Video). Use the existing Frontier Defense Expanded
map/difficulty pickers and direct launch/save-check actions. Show the selected
map and difficulty on the preview. Hide Resume while checking or when no
supported unfinished run exists, and skip it during navigation. Keep Back/cancel.

On 2026-10-17 the player requested removing and undoing Customize for now.
Remove its heading, Pilot/Titan buttons and local menu-scene integration,
including special profile services, exit/save barriers and scene-to-match
handlers. Settings moves directly below Match Setup. Solo setup stays
disconnected until the normal direct FD launch. Keep saved loadouts, the native
in-match editors and existing verified in-match loadout saving. Keep run saving
paused. Do not restore the rejected separate editor or introduce another UI.

Native list editing and save/reload checks passed during the experiment, but
leaving the local menu scene repeatedly failed during map shutdown/change.
A captured client.dll access violation does not establish the exact cause.
The experiment is withdrawn; any return to setup customization needs a new plan
and approval. Preserve its failure logs under local test results.

Native checks must cover disconnected opening, expanded rows, all 12 maps/five
difficulties, settings and return, conditional Resume, launch locks/cancel and
multiple resolutions. Physical mouse/controller
navigation, Start/Resume and full matches need player tests.

## Armory heading repair: 2026-10-17

The player reported Upgrades clipped at the left edge, Augments missing and the
Upgrades heading not clickable. Keep the approved ARMORY / UPGRADES / AUGMENTS
row and the actual native equipment store. This is a repair of that layout.

Use measured menu coordinates after native grid/header layout, with identical
label and hit-target rectangles. Remove the added controls' sibling pins. Use a
font that exists in the installed native scheme, with enough minimum label
width for each full heading. Native text measurements can already be ellipsized.
Keep input panels opaque and mouse-enabled, with their native RUI visible for
button feedback and normal input. Refresh after the
native cash label changes width. Preserve native tutorials, equipment, prices,
Team Reserve, section content and gameplay.

Keep the same three headings in the custom sections. Allow their full native-font
width and place the coin number after its icon with a clear gap.

Check a connected rendered Armory, label/target alignment, full heading text,
zero/four-digit cash, native focus, both real click callbacks and server replies,
and returns through ARMORY. Keep physical mouse/controller checks separate.

The player reported that the aligned headings still did not click. The first
tests forced focus and directly called handlers, so they did not verify mouse
activation. Real input reproduced the failure: the pointer was over UPGRADES,
but focus remained on a grid item and no native click event arrived. Restoring
RUI visibility alone did not fix it.

Hide the sibling caption Labels and put each caption in its native button RUI.
Use the installed StoreMenuButtonSmall template for normal game text and button
feedback. The old Labels remain hidden layout guides. Preserve the approved
row and actual native equipment store. Do not count callback-only tests as input
passes; the interactive fixture must wait for native click events without
forcing focus or directly invoking handlers.

The player then reported tall, compressed button captions. Preserve the native
StoreMenuButtonSmall aspect ratio (288x40) when assigning button bounds. Keep the
current widths and center the shorter buttons vertically in their existing
heading rows, including the three custom section tabs. Keep captions in their
native RUI and the sibling Labels hidden, so the mouse fix stays intact.

## Native Armory navigation and styling: 2026-10-16

The player approved the proposal and explicitly required the native game Armory.
Open the existing BoostStoreMenu directly. Preserve its grid, artwork, item details,
equipment purchase logic, costs, tutorial handling and Team Reserve. Add Upgrades
and Augments beside the native Armory heading. These open the existing custom
sections; selecting Armory returns to the real store without an Open Armory gate.
Keep the approved large sidebar, scrolling two-column catalog and reward layout.

Use native Default/DefaultBold fonts, charcoal panels, white/gray structure and
native gold for price/buff emphasis. Keep native category icons without rainbow
panel tints. Bold ability names and highlight benefits; show drawbacks in neutral
bold. Remove only generic added-Titan-key wording. Preserve assigned Titan bindings,
Pilot 4/5, cooldowns, hold instructions, prerequisites and chassis restrictions.
Use normal 750/300 prices even in testing. Do not change save/gameplay settings.

Test native resources and section navigation, all 39 card descriptions/details,
real glyph wrapping, scroll/input guards, normal/testing prices and actual-paid
refunds in fresh copies. Physical controls, equipment use and full matches remain
player checks.

## Shop price rebalance: 2026-10-16

The player requested 750 coins per augment and 300 coins per upgrade point.
These replace the former normal prices of 1,000 and 400. Use the same server
price functions for payment, affordability, shop display and paid retry records.
Keep Armory prices, five-point caps, ownership and actual-price refunds unchanged.
Normal prices also apply with `fd_rl_test_prices` enabled. Keep that legacy
setting for config compatibility, but it no longer changes payments. Player
checks must cover payments and refunds in a real match.

## Larger shop and augment text: 2026-10-16

The player approved the size and then requested coding. Use 88% of the screen
width and most of its height. Keep the three shop tabs, category sidebar, two
card columns, three-card reward selection and existing game fonts/icons/colours.
Increase augment descriptions and supporting text from Default_16 to Default_24.
Increase card/category titles to Default_28. Use responsive pixel bounds, with
vertical spacing scaled to the screen height, so the menu fits other aspect ratios.

The Augments tab uses a clipped nested card pane. Keep every card for the selected
category in that pane; mouse-wheel input moves the content rather than replacing
four card slots. Replace the Up/Down buttons with a native draggable scrollbar.
Hide the scrollbar when the category fits. Keyboard/controller focus must reveal
the selected card. Keep each category's position through tab changes and purchase
updates. Scrolling between mouse press and release cancels that pending purchase.
Keep existing server purchase guards, ownership, prices and reward rules.

Use fresh native UI checks for all 39 entries, pane bounds, scrollbar overflow,
wheel/drag clamps, retained position and long reward text. Inspect actual rendered
screens at multiple resolutions. Physical mouse/controller input, text comfort
at the player's resolution and purchases during a real match remain player tests.

## Save loadouts when changed: 2026-10-15

The player changes Titan kits during a Frontier Defense Expanded match. After a crash and restart,
the menu shows Assault Chip again. This reports lost or incorrectly displayed
choices; it is not a request to change the default kit. Coding was authorized
after confirming the in-match edit and restarted-menu path.

Save accepted Pilot and Titan loadout changes promptly, including native/custom
Titan kits, Pilot weapon swaps and selected slots. Request the existing verified
profile write after native validation and child-field resets. Combine changes
made in the same frame, serialize writes and capture newer edits made during a
write. Keep routine statistics on the 30-second timer and retain verified backups
and visible write failures. No clean exit or run checkpoint should be required
to retain a completed loadout save.

Protect native Titan menu caches and selection from older frontend/connection
data, as already done for Pilot menus. Release the protection when native kit
replication matches the imported profile. Keep current Titan bodies and the
queued-next-Titan behavior. Do not reset existing saves or choose kits for the
player. A crash before an edit finishes writing can still lose that edit.

Use isolated native comparisons of menu caches against disk, accepted in-match
edits with the routine timer postponed, interrupted process exit and fresh-process
restoration. Physical input, combat, natural crashes and full matches remain
player checks.

## Queued Titan selection and execution crash: 2026-10-15

Selecting another Titan while inside a living Titan must change the next
Titanfall only. Keep the current body, soul, execution, weapons, ammo, health,
shields and upgrades. This also applies during FD grace periods, shop breaks and
loadout-crate refreshes. Keep an existing Auto-Titan when selecting while a Pilot.

Use the existing selection, earn-meter and Titanfall functions. Stop FD's native
grace-period menu handler from reapplying the selected kit to the current Titan;
show the existing `#LOADOUT_CHANGE_NEXT_TITAN` message. The native permission
function also rejects direct FD Titan reapplication. Normal replacement Titanfall
and embark paths still apply the selected kit. Keep other modes and Pilot edits
on their existing paths.

The reported Ronin-to-Monarch change altered the body but retained Ronin's soul
and sword execution. Correct the selection lifecycle rather than changing the
execution animations or replacing Monarch's normal finisher.

The expanded regression uses each of the nine Titans as the occupied chassis.
For each one, select all nine next Titans under ordinary and grace/crate refresh
conditions (162 cases). Retain the complete soul loadout, model, weapon entities,
weapon mods, current/reserve ammo, native passives, health/shields, Core charge
and shared purchases. Complete that chassis's native finisher, check its
Auto-Titan after disembarking, then make and embark the queued replacement drop.
Use damaged health/shields and a partly filled Core meter. Spend magazine ammo
only on weapons that have a clip; preserve Archon's charge state instead.

## Arc Grenade crash: 2026-10-15

Keep the existing Pilot charge calculation and native weapon functions. Arc
Grenades use 200 ammo per throw. Pilot ranks 4 and 5 allow three throws, requiring
400 extra ammo over the native 200. Their weapon definition now includes the
missing `fdrl_clip_8` additive 256 modifier, combined with the existing 16 and 128.
Keep current ammo and native recharge/kit settings; do not grant free charges.
Check every Pilot ordnance type and rank in the asset validator and native fixture.

## Menu readability, Aegis and friendly names: 2026-10-15

Implementation was approved after the planning review. Keep the Category Sidebar
and three-card reward layout, using existing game labels, fonts, buttons and RUI.

- Use the native `north-west` alignment. Draw each category name once. Hide the
  native button paint on card hit targets while keeping mouse/controller focus
  and the existing border feedback. Keep text, paging and errors within the menu.
- Reward cards use the same one-sentence description and extra details as the
  shop, in separate text areas. Keep category progress separate at the bottom.
  The reward header retains category counts and removes the wave/Titan line.
- Use native Aegis unlock checks, locked images and button functions. Locked
  upgrades remain inspectable. Separate title, description and plain unlock text;
  do not expose inline RUI colour tokens through ordinary labels.
- Archon/Brute4 UI thresholds match their combat packages at ranks
  **2/5/8/11/14/17/20**. Their menu locks read their own earned XP. Brute4's real
  descriptions have no Placeholder prefix. Its existing icons use Titanframework's
  custom-image renderer; native locked art remains visible before each unlock.
- Select three different names with the existing random function: **Aimbot**,
  **Archimedes!**, **ChuckleNutes**, **NumNutz**, **TinyBabyMan**. Display the name
  through native `SetTitle`, without role prefixes. Each slot keeps its name on
  replacement/retry. New checkpoint records include the names; old records without
  them remain readable and receive names once. Keep the one guard, two hunters,
  60-second replacement delay and immediate initial/retry drops.
- Keep Aegis rates unchanged. The native rank table and match-summary formula
  remain in use: 1 XP at half-wave, 1 on completion, then the unpaid summary
  balance. Damage contribution splits the award between chassis; fractions stay
  in the permanent profile even when the integer display has not advanced.
  Failed-attempt XP remains earned and repeated summaries cannot pay twice.

Focused native verification covers all 39 descriptions, 882 nine-chassis
rank/lock/detail checks, 60 real summary-function cases and friendly names/restore.
Rendered screenshots are local evidence. See the TODO and verification.

## Planned shop, availability and equipment changes: 2026-10-14

Coding was requested on 2026-10-14. The changes below are installed in the live
mods. Native component checks pass; equipment reconstruction in a real match,
physical controls, full matches and LAN still need player testing. Older sections
may show values replaced by this rework.

### Augment shop

- Show all 39 augments instead of a random paid offer and paid reroll.
  Keep the Armory and Upgrades tabs; rename Augments & curses to Augments.
- Use the chosen **Category Sidebar**: categories and collection progress on the
  left, scrolling augment cards on the right. Reuse game fonts, icons and controls.
- Show each card's name, one-sentence description, price and owned or blocked
  state. Show required augments, controls and Titan restrictions separately.
- Click a card to buy immediately. No popup. Keep the shop open and update coins,
  cards and category progress without losing the player's place. Show errors there.
- An augment can be owned only once. Keep owned cards visible, but block another
  purchase and payment, including repeated clicks. There is no limit on buying
  different augments during a wave or shop break.
- If a retry removes and refunds an augment, it can be bought again because the
  player no longer owns it. The player confirmed this exception on 2026-10-14.
- Set the normal augment price to **750 coins**, following the 2026-10-16
  rebalance. Use **750 coins**, including testing mode.
  Normal upgrade points cost 300 coins. Keep Armory prices unchanged.
- Titan augments belong to one collection per player across all nine Titans.
  Changing Titans does not let the player buy another copy. Allow buying an
  augment for later use on another Titan; only usable effects apply and count.
- Keep Pilot augments separate, with one Pilot combo and Battery Raider as its
  separate passive. Keep Titanless restrictions and required augments:
  Field Repair needs Tone's Particle Wall; Afterburner needs Northstar's Flight.

### Free wave rewards

- Keep the separate free three-card reward and its card rerolls.
- Never show an owned augment in reward cards or their rerolls, even if it is
  inactive on the selected Titan. Check both Titan and Pilot collections.
- Buying an augment must replace any ready reward card for it. Reject an old
  card click if the player now owns that augment.
- If no eligible augment remains, use the **100-coin Cash Reserve** fallback.
- Give each wave's free reward only once. Keep a claimed free reward through
  retries and Resume. A removed, refunded augment can appear again when eligible.

### Category information

The sidebar is an information board. The player cannot buy category bonuses.
Show each category's count and progress markers, with **one sentence** for its
current bonus. Keep the selected Titan in the shop header.

Count only owned Titan augments usable on the selected Titan. Pilot augments and
upgrade points do not count. At four augments, use the four-augment bonus instead
of adding it to the two-augment bonus.

| Category | Before 2 augments | At 2 augments | At 4 augments |
| --- | --- | --- | --- |
| Defense | No damage reduction yet. | Take 15% less damage. | Take 30% less damage. |
| Mobility | Normal dash recharge time. | Dash recharge time is 25% shorter. | Dash recharge time is 50% shorter. |
| Firepower | No extra damage yet. | Deal 15% more damage. | Deal 30% more damage. |
| Core | Hold up to 100% Core charge. | Hold up to 200% Core charge. | Hold up to 400% Core charge. |

The Pilot row says “Choose one Pilot combo.” or “Pilot combo chosen.”
Remove the note “Bonuses apply to Ion. Pilot augments are separate.”
Remove “1 more”, “2 more”, other next-bonus hints and the extra highest-bonus sentence.

### Descriptions and balance

Use simple, direct wording. Keep only the first descriptive sentence for each
augment. The text review (retired report) contains all proposed descriptions
and menu text. Review the remaining menu and error text before adding the board.

Replace “Borrowed” with the original Titan's name. Use this description pattern:
“Use Scorch's Heat Shield as an additional ability.”
Apply it to Monarch's Energy Siphon, Scorch's Heat Shield, Ion's Vortex Shield,
Northstar's Tether Trap, Northstar's Flight, Ronin's Phase Dash, Ronin's Arc Wave,
Scorch's Fire Wall, Ion's Laser Shot, Northstar's Cluster Missile, Ion's Tripwire
and Tone's Particle Wall.

Keep the Backup Gun names and only the first sentence of their proposed
descriptions. Each Pilot combo still names both added abilities in one sentence.

- **Combat Strafe:** reduce movement penalties while aiming or firing by **50%**
  instead of 25%. Keep normal movement and fire rate.
- **Vector Thrusters:** dash **40% farther** instead of 20%. Keep dash charge cost
  and recharge rules.
- Check both changes with all nine Titans and their kits, Aegis bonuses and Cores.
- Keep normal abilities. Added Titan powers use 1–9, then Shift+1–9, with separate
  cooldowns. Added Pilot powers keep keys 4/5.

### Remove curses and unlock Frontier Defense Expanded items

- Remove curses completely: wave rules, rolls, rerolls, commands, prices,
  messages, stored state and all damage, movement and weapon penalties.
  Old saves must not bring curse effects back. Preserve existing save files.
- Make both sentries and Harvester Shield Boost available from the start in
  Frontier Defense Expanded. Keep their prices, equipment limits and other purchase rules.
- Make all nine Titans available from the start: Ion, Scorch, Northstar, Ronin,
  Tone, Legion, Monarch, Archon and Brute4. Cover selection and editing before
  the first match, fresh and existing profiles, and the game's purchase/spawn checks.
  Kits and Aegis ranks are still earned. Keep loadouts, progress and other modes.

### Resume button and equipment findings

“Arc waves” means **deployed Armory Arc Traps** in this request.

- Show Resume Previous Run only when a readable, supported, unfinished run exists.
  Hide the button and its background while checking, or when there is no run or
  it has finished or been abandoned. Navigation must skip the hidden button.
  Check again when the menu opens or returns, and before launching Resume.
- Show save read errors separately from “no run”. Preserve files and valid backup
  recovery. Do not enable saving or automatic Resume without a request.
- The current Resume button checks whether storage is ready, but not whether a
  run exists. Its menu row is never hidden.
- Existing save restore handles sentries and salvage drones, but not deployed
  Arc Traps. Add traps with their location, direction, owner, remaining resources
  and deployment wave. Restore each once, without replaying damage.
- Existing sentry restore covers health, shields, owner, deployment wave and kills.
  Survival through later waves, disabled/repair state, pickup/refund and counts
  still need checking.
- Current retry cleanup removes equipment placed during the failed wave and
  clears all carried items and Shield Boost charges. Earlier surviving sentries
  can remain. This must change to follow the agreed rules below.
- Unexpected equipment loss during combat has not been reproduced. Check owner
  loss, pickup/refund, disabled sentries, repair, placement, limits and wave changes.
  Source inspection and menu previews do not prove gameplay works.

### What a retry keeps and refunds

The player confirmed these rules and the worked examples on 2026-10-14.

| Action | Purchases and coins | Equipment and unused items |
| --- | --- | --- |
| Normal retry | Remove and refund all paid purchases from the preceding shop break and failed combat. Remove failed-attempt earnings, including bank transfers. | Restore earlier-wave equipment and items to their state at combat start. Do not restore the refunded purchases. |
| Resume a combat save | Keep preceding-break purchases. Undo combat purchases and earnings by returning to combat start. | Restore the equipment and items present at combat start. |
| Resume a between-wave save | Keep choices, purchases and coins as saved. | Keep equipment and items as saved. |
| Complete a wave | Keep earned coins and purchases. | Kept equipment and items count as earlier-wave items for later retries. |

A normal retry refunds paid augments, upgrade points, deployed equipment and
unused items from the failed wave's shop break and combat. Refund the coins
actually paid, including testing prices, and remove the purchase only once.

Earlier-wave items return to their combat-start positions, health, shields and
remaining resources. Restore unused items and Shield Boost charges used during
the failed attempt, and earlier equipment destroyed during it.

Keep free rewards already claimed, permanent XP, credits and unlocks. Resume
uses no retry and spawns a fresh Pilot with the current loadout and zero Titan
meter. Keep normal game retries, normal Titan/Monarch retry rules and the
first retry Titan's one-time health/shield refill. New Starts remain fresh.
Keep three friendly Titans: one guards the Harvester and two hunt enemies.
Destroyed friendlies return after 60 seconds; initial and retry drops have no delay.

### Implementation and checks

Two records are needed: paid purchases starting **before the shop break**, and
equipment condition **at combat start**. The existing combat-start save can help
restore equipment, but it already includes break purchases. It cannot alone
decide which purchases to refund on a normal retry.

Record what was paid and bought, including upgrade points; keep free rewards
separate. Armory spending totals currently use base prices, so they cannot be
used as refunds when the actual payment differs. Check refunds together with
failed-attempt earnings, bank transfers and cash limits to avoid extra coins.
Repeated cleanup or retry calls must not duplicate refunds or equipment.

Restore only the agreed purchase and equipment state on a normal retry. Do not
replace all run state with a Resume save: Resume uses different Pilot/Titan rules.
Change the cleanup that clears every carried item and boost.

No important retention question remains unanswered. Coding was requested on
2026-10-14. Ask the player before adding a new important behavior choice. The
implementation and acceptance checklist is:

1. Apply the reviewed wording, chosen shop, curse removal, unlocks and buffs.
2. Add the agreed retry refunds and equipment restore; fix any reproduced loss.
3. Test fresh copies under `.fd-preparation/testing`; keep clear results under
   `.fd-preparation/test-results`, keep reusable checks and remove temporary copies.
4. Check all cards, repeated and old clicks, prices, requirements, Titan changes,
   category counts, exhausted rewards and one free claim per wave.
5. Check empty, finished, corrupt and valid saves; menu navigation; all nine Titans
   with no earned unlocks; and both sentries and Shield Boost.
6. Check combat/between-wave saves, fresh-process Resume, repeated retries, earlier
   destroyed equipment, restored charges, repair, pickup/refund and later waves.
7. Player-test physical controls, combat, buffs, equipment survival, retries, full
   matches and LAN. Leave the player's active processes alone.
8. After coding, update installed docs, manual checks and source/dependency lists.
   Keep all five local mods and the pinned upstream versions.

The live implementation records actual paid prices before each shop break and
tags equipment and inventory items with stable IDs. Combat-start records keep
only earlier items for a normal retry. The combat Resume checkpoint separately
keeps all items and break purchases. Refunds and failed-attempt earnings are
combined before the 5,000-coin cash cap. Repeated failure/restore calls are guarded.
Native pickups carry the item ID, deployment wave and sentry kills into inventory.
Restored sentries join the normal owner count and disabled/repair controller.
Arc Traps keep their owner, position, direction and remaining recharge; restoring
them does not repeat a previous pulse. Earlier salvage drones also keep their
remaining resources and lifetime.

Checkpoint schema 2 accepts the new optional inventory/paid-purchase records and
keeps older supported records readable. Old curse fields and weapon modifiers
are discarded from live restored state; the original saved files are not edited.
An older checkpoint without a purchase ledger cannot identify or refund purchases
made before that record. Its existing items become the earlier baseline, and new
purchases follow the new rules. Saving settings and automatic Resume are unchanged.

Evidence is in [verification](../VERIFICATION.md). Native checks cover the real
failure hook, bank/cash caps, repeated refunds, card revisions/exhaustion, actual
weapons on nine chassis, base/max Aegis and mobility kits, native menu bounds,
checkpoint writes/read-back, semantic backup recovery and terminal markers.
Hidden listen-client tests did not advance beyond the frontend in this environment.
They are failed/incomplete checks, not gameplay passes. The retained live fixture
still needs a real player session for deployed equipment, purchases and Resume.

## Visible Resume button: 2026-10-14

The player requested a Resume row between Start New Run and Back. The previous
footer action was inaccessible because this menu has no footer panel. Resume
now uses a normal native menu button and the existing saved-run confirmation.
Start navigates down to Resume, then Back. Back and the message move down one
row; map, difficulty, preview and Start keep their existing positions. Resume
is disabled during launch or a saved-run check, and when storage is unavailable.
An absent or invalid saved run shows the existing message without changing files.

## First code review fixes: 2026-10-14

The player approved the six reported findings. New checkpoints store Monarch's
fresh-life scaling as integer zero. Validation retains support for the old
count-zero/empty-owned/float-zero checkpoint; Resume resets its life state to the
same integer form used by new runs. Other malformed Monarch snapshots are
rejected. A null soul-death damage record is treated as cleanup and does not read
damage fields or reset progression; normal damage deaths still reset it.

Profile validation now checks each saved value and pending first-boot loadout
edit against the native persistence field type before storage chooses a head.
This lets a wrong-type current record fall back to a valid previous head. The
type patterns are generated from the pinned live pdef by
`tools/generate_profile_schema.py`; resolved paths are cached. No profile schema
version change or conversion of live save files is needed.

Pulse/Holo checks the actual Fast Embark passive on each apply, regranting it
after native loadout replacement while keeping the original ownership marker.
Frontend dirty slots stay protected until a verified write succeeds. Each slot
has a revision, so an edit made during a write remains pending for another
snapshot. Failed writes get three bounded attempts, then a native failure dialog;
reopening a pending Pilot loadout menu or another edit retries them. Existing
heads/backups and pending edits remain available.

Both Mortar Spectre position loops wrap the index before the next member reads
the four-entry array. Normal four-member spawning is unchanged. Verification
covers five actual squad members, profile fallback/failed writes, native passive
replacement and fresh-process Monarch Resume; natural play still needs the
checks recorded in [verification](../VERIFICATION.md).

## Mortar Spectre inventory crash: 2026-10-14

The Angel City Regular log ended at 09:42:53 when a Mortar Spectre replaced its
Mastiff with the Archer: no inventory room remained. The earlier Pilot Archer
classification fix made that weapon Anti-Titan. Mortar swaps need the first
primary slot; with other slots occupied, the launcher can enter a different slot
and repeated swaps exhaust the inventory.

Use `mp_weapon_fdrl_spectre_mortar`, inheriting the Archer settings with native
`default` weapon type. Keep the existing `fd_mortar_mode` settings and missile
callback. The siege controller recognizes this variant both when switching and
when restoring the original gun on interruption. Precache it during normal FD
initialization. Pilot Archer classification and controls stay as installed.
The engine rejects `weaponType` inside a weapon modifier, so use a separate
definition rather than changing the shared Archer's type.

Fresh native checks reproduce occupied-slot exhaustion and verify five repeated
swaps, preserved spare guns, exact original Mastiff/mod restoration, native
missile creation/mortar controller and the ordinary Archer's Anti-Titan type. Evidence is in [verification](../VERIFICATION.md).

## Pilot menus and temporary buff HUD: 2026-10-14

The player authorized the Pilot menu fix and active-buff HUD. Keep the current
loadout/menu layout, saved files, controls and Slipstream's existing 50% balance.

Both CLIENT and UI protect saved Pilot caches while the profile is importing.
After all persistent values are assigned, the server notifies them before Titan
library/spawn setup. Each waits for imported names, suits, guns, ordnance, kits
and selected slot to replicate, then refreshes the complete native cache. Native
validation can change unused/invalid child mod fields, so these are read from the
validated native loadout rather than blocking readiness. UI tracks its connection
separately from game entities. Disconnect cancels old work. Menu-open refreshes
the cache, and import/verified profile updates repaint an open menu without
changing the player's focused slot. Normal connected edits use native persistence
again after readiness; frontend edit saving remains unchanged.

A compact native HUD list on the right shows only timed active effects, using
existing fonts and icons. Rows pulse on activation/refresh and drain a remaining-
duration bar with a numeric countdown. Slipstream stays visible for its three-
second window: cyan while sprinting, amber with SPRINT while the boost is available
but not being used. Other rows cover Shield Gate, Emergency Thrusters, Core Guard,
Overdrive, Extended Operation, borrowed Flight/Wall, held Heat/Vortex Shield,
Stim, Cloak and Phase Shift. Instant heals and permanent ownership are not timed
buffs. Deployed Wall uses the surviving wall entity's expiry. Native effect state
controls Pilot timers; Core cancellation clears its rows. Metadata timestamps for
Thrusters/held shields follow their existing gameplay timers without changing them.

The server sends small changed/removed-row packets at a 0.1-second check interval.
Client countdown/bar animation runs locally; it does not request repeated profile
writes or full menu snapshots. Titan rows belong to the current soul, resolved
from the server's handle; stale rows hide during body changes. Death, expiry,
cancellation and scoreboard display hide rows. Keep the existing acquisition
announcements, Shield Gate animation and added-ability cooldown text.

Native evidence and visual checks are in [verification](../VERIFICATION.md).

## Slipstream movement and menu diagnosis: 2026-10-13

The old Slipstream flag appeared active but actual Brute4 sprint stayed near 400
units/second. The installed three-second boost uses its own 0.25 native speed
effect only while sprinting; Titan movement doubles that severity. Paid sprint
uses three additive standing PoseMods and their separate native mask. Native pose
storage has four entries, leaving room for the Pilot Coliseum mod. Applying a pose
multiplier before additive paid ranks gave the wrong combination, so the native
speed effect scales the finished sprint value instead. Keep refresh without
stacking, walking/dash rules and removal of only Slipstream's own effect.

The seeded two-run diagnosis found frontend MyLadout/SMR, an early connected
refresh reading defaults, then correct UI-player persistence beside a stale
R-201 menu cache. Import refreshed CLIENT while UI held another cache. A late
manual UI refresh repaired both runs. The October 14 implementation above removes
that manual step.

## Pilot keys and Dash Reserve crash: 2026-10-13

The player requested Pilot weapon selection on 1/2/3 again. Number callbacks now
select Pilot slots 1/2/3, including while Shift is held; they send no added-power
press or release for those Pilot inputs. Titan 1–9/Shift+1–9 and Pilot 4/5 keep
their power routing. Both wheel directions and F1/F2/F3 remain available. Native
gun selection uses the existing `weaponSelectPrimary0/1/2` commands; the previous
Anti-Titan command was rejected as unknown by the live game.

The Colony log showed Brute4 crashing on embark with Turbo Engine and Dash
Reserve. A fresh native test reproduced the same settings error. Both modifiers
assigned an absolute dash cost. Reserve now multiplies the existing native cost,
so Turbo Engine's three charges become four without a settings conflict. Update
the generator as well as the live settings definitions. Preserve the charged
amount on acquisition, refresh and removal; do not refill health, shields or ammo.
The soul-death callback also ignores null damage information during shutdown,
preventing the second error recorded after the match was interrupted.

Focused native checks cover Pilot number/F-key/wheel selection, MGL classification,
Pilot 4/5 routing, Titan number/both-Shift routing and release order, and all nine
Titan settings with/without the native mobility kit.

## Gameplay crash and save batching: 2026-10-13

The Relic wave-2 log showed a friendly Northstar passing a Laser Tripwire Base
to an NPC-only AI-settings call. Hunters now let native AI fight hostile equipment
without passing props to the custom NPC path search. The firing-point helper also
checks the class before reading NPC settings; enemy players use geometric checks.

Both hunters share a budget of two search candidates per server frame, including
recovery steps. Hunter 2 starts its decisions half a second later after landing;
initial/retry drops are unchanged. A clear shot from the current position avoids
a path search. Existing goals remain usable until movement, blockage or stalling
requires another search. Searches recheck entity lifetime after yielding, and
controllers discard results after large Titan/target movement. Failed positions
back off for 20, 40 and 60 seconds, capped at 60. Movement over 300 units clears
the failed-position record; a clear native shot also releases the native target.

The player approved a 30-second routine permanent-profile save interval and its
crash-loss tradeoff. Native combat statistics had triggered full profile commits
every five seconds. The field list is now cached; routine collection reads at
most 128 native fields before yielding. One snapshot supplies comparison, delta
transport and the acknowledged baseline. Unchanged records do not write another
generation. One worker per player combines queued requests and serializes direct
flushes. A wave result during collection requests a fresh follow-up snapshot.
Wave completion/failure, match summary and explicit Save/Abandon still request
prompt verified saves. Exit uses coherent current snapshots and verifies newer
earnings before disconnecting. Existing full-file validation, previous heads,
backup slots and failed-write handling remain. No save format or migration changes.
An unexpected crash can lose roughly the latest 30 seconds of unsaved permanent
progress plus collection/transport/write time. Dialogue logging is unchanged.

Focused native evidence belongs in [verification](../VERIFICATION.md). Frame-time
improvement, natural retries, Relic routes/rooftop combat and full matches remain
player checks. Generic Relic offsets are not a complete map-specific route plan.

## Gameplay fixes: MGL and exit actions, 2026-10-13

The player reported an Anti-Titan MGL becoming an Alternator and unreachable guns,
plus exit buttons with no visible response. A native check reproduced the Pilot
wheel skipping the MGL, while direct slot selection worked. The wheel now visits
all carried regular Pilot guns in both directions using native selection. The MGL
override and the other three Anti-Titan overrides explicitly retain their native
weapon type, protecting inventory and pickup rules. Direct selection uses native
primary-slot commands, including the Anti-Titan slot. Borrowed carriers must
return the exact guns and spent ammo.

The live log showed a verified save 37 seconds after a click. Later permanent
profile transfers now send changed fields against an acknowledged baseline. The
client rebuilds and verifies the full file before acknowledging; stale baselines
fail safely and the next transfer sends a full record. Exit shows native waiting
and failure dialogs. Verified Save and Abandon return to the main menu. Pilot
and Titan resource threads stop before disconnect unregisters their network variables.
Physical inputs, actual ground pickups and natural combat still need player tests.

## Next development plan: local progression, resume and controls

### Immediate credits and Pilot menu correction: 2026-10-13

The user approved immediate permanent credits and the Pilot loadout menu fix.
Award one credit for each actual Pilot, weapon or Titan XP increase, including
Archon/Brute4 Titan XP. A capped increase pays only the XP actually added. Aegis
and faction XP do not award credits. Profile restoration and run rollback do not
award credits. Skip the old match-end conversion in local FD to prevent a second
payout. Credits use the existing permanent profile, routine combat save batching
and verified exit writes; this does not add a disk write for every kill.

The reported slot-1 mismatch was SMR in the spawned inventory while the menu
still showed the old R-201. Native frontend cache refreshes must use the restored
local Pilot fields. Refresh connected menus after the server imports the profile.
Persist ordinary edits, selected Pilot slots and side-weapon swaps separately
from the run. First-boot frontend edits are stored as pending loadout fields;
the first match still initializes earned progression from zero. Keep the existing
native menu layout. The credit label reads the saved local balance when outside
a match. Natural combat, full matches and physical menu interaction need player
testing after the focused native checks.

Agreed 2026-10-12; implementation requested the same day. Work is in progress.
The user authorized enabling local saving and completing the resume flow.
The revised resume rule below replaces the earlier player-body restoration plan.

Confirmed implementation choices:

- Titan contribution uses damage dealt, including owned spawned attacks. Pilot-only
  Aegis credit goes to the selected next Titan. New drops use current earned ranks.
- One run slot per local profile, with replacement confirmation. Each LAN player
  keeps their own permanent profile; LAN ownership, joining and reconnecting are
  deferred. The implemented save/leave path supports a solo listen host.
- Apply native movement bonuses once. Dash Reserve increases capacity without an
  immediate free dash. Aftershock respects solid walls and refreshes Arc slow.
- Borrowed augments stay independent of native unlocks. Capture durable deployed
  equipment and remaining temporary-effect durations without replaying damage.

Checkpoint reconstruction milestone, 2026-10-12: native checks now cover spent
sentry shields, individual salvage drone lifetimes and original chassis damage
context, restored walls without another Field Repair, remaining flight without
another lift-off thrust, and remaining Stim/cloak/Phase Shift controllers. Pilot
cooldowns use string slot keys so JSON restoration retains the same input slots.
Short Stim durations and native cloak cleanup order are handled. These are focused
reconstruction checks. Deployed traps, decoys and other active controllers are
deferred. Player-body/inventory reconstruction is no longer required for resume.
The revised wave/exit/resume lifecycle now passes native integration checks.
Lifecycle evidence is in `.fd-preparation/test-results/fd-resume-2026-10-12`.
Earlier component evidence is `checkpoint-effects06` in
`.fd-preparation/test-results/fd-shared-upgrades-2026-10-12`.

### Local profile and first boot

- Keep permanent progression separate from the current run checkpoint. Save
  Pilot/weapon/Titan XP, gameplay unlocks, all equipped loadouts and independent
  Aegis XP/upgrades for all nine Titans locally.
- On the first boot without a local profile, use default loadouts and zero earned
  Aegis progress. Enable normal weapon and kit progression. All nine Titan chassis
  remain selectable from the beginning with basic loadouts. Keep cosmetic unlocks.
- First-boot initialization happens once. Later boots restore the local profile.
  A damaged profile must report failure or recover a valid backup; it must never
  silently reset progression or overwrite an unknown existing file.
- Retain all actually earned XP, including unfinished and failed waves. This is
  an explicit choice: replaying a wave can earn more XP. Loading a checkpoint must
  not award XP again or roll back newer permanent XP/unlocks.
- Split Aegis XP across the chassis used according to each chassis's combat
  contribution, not the selected next loadout or time used. The contribution
  metric is damage dealt, including owned attacks; Pilot-only credit goes to the
  selected next Titan. Award incremental wave progress and prevent duplicate
  awards when the match summary runs.
- Loadout edits persist independently from run saves. Resume uses the current
  selected Pilot loadout. A living Titan keeps its kit during ordinary gameplay;
  the player Titan and Auto-Titan are not reconstructed on resume.
- Archon and Brute4 currently apply their Aegis packages through the playlist
  switch. Replace that all-at-once behavior with their own earned rank checks.
  Check zero XP, each unlock threshold and displayed rank on all nine types.
- Preserve existing old save files. Audit their format before deciding whether
  they can be imported; no automatic historical-run migration is approved here.

### Wave checkpoints and leaving

- Offer **Leave and abandon**, **Save and leave game**, and Cancel in the existing
  exit flow, using native menus/fonts/controls. Abandon discards the current run
  but keeps permanent XP, unlocks, loadouts and cosmetics.
- Save and leave is available anytime. During combat, save the complete starting
  checkpoint for that attempt. Resume restarts that wave with its starting money,
  purchases and offers. All later changes to run state roll back;
  permanent XP/unlocks earned during the attempt stay saved separately.
- During intermission, save the current choices/purchases. Refresh the checkpoint
  after reward claims and other durable intermission changes; freeze a coherent
  starting snapshot immediately before combat begins.
- Capture map, difficulty, next/current wave, remaining retries, player money,
  team bank, shared upgrades/ownership/ability keys, separate Pilot ownership,
  pending cards and paid offers, reward claim/reroll state, curses, purchased
  equipment, Harvester state and friendly slots/replacement timers. Rebuild
  supported world entities; never save entity handles or mid-battle enemies.
- Resume spawns a fresh living Pilot with their current selected loadout/ammo,
  skips the intro and starts Titan meter at zero. Do not save or restore dead
  bodies, Pilot weapons/ammo, player Titans, Auto-Titans or active player effects.
  Titan life resources, Last Stand/Encore state and Monarch life upgrades reset
  with the fresh spawn. Shared purchases, augments, keys and remaining added
  power cooldowns stay in the checkpoint. Friendly replacement durations use
  remaining seconds. Resume never grants the same wave reward twice or costs
  a retry. Traps, decoys and remaining active-controller restoration are deferred.
- Normal retries remain separate: remove failed-attempt earnings, retain purchases
  and earlier cash/builds, and keep normal game retries. A save/resume rollback
  must not silently change that existing retry rule.
- Free save/resume rewinds are explicitly accepted. A player can save before
  losing and restart that wave repeatedly without spending a retry. Actual failed
  waves still follow the normal retry rules; finished-run handling remains intact.
- Add **Resume previous run** to Frontier Defense Expanded with its saved map, difficulty and wave.
  Resume is an explicit action. Keep New Start fresh. Initial design uses one run
  slot per local profile and confirms replacement before starting another run.
- Verify profile and run writes before disconnecting. On failure, retain the last
  valid files, stay in the match and show a clear error. Use versioned validation,
  coherent snapshots and backup recovery; do not just enable the dormant writer.
- Victory, final defeat and abandonment finish the run. Backup recovery must not
  resurrect an abandoned/finished run. Permanent progression is still retained.

### Titan weapon wheel and augment input

- Replace reliance on both wheel directions using native `+weaponCycle` with a
  reliable cycle through every available regular Titan gun. Include both backups,
  wrap in either direction, and keep F1/F2/F3 direct selection.
- Exclude temporary borrowed-ability carriers from the regular gun cycle. Respect
  forced Core weapon locks; preserve exact weapons/ammo after borrowed abilities,
  Barrage, embark, replacement and death. Pilot wheel switching uses the same
  full-inventory selection after the 2026-10-13 MGL fix; native inventory rules stay intact.
- Ignore Space throughout augment selection, including card and reroll activation.
  Accept mouse click, Enter and controller confirm only as fresh input after the
  screen opens. A held gameplay input must not claim/reroll on opening or repaint.
  Keep native controller navigation, separate targets and the approved layout.

### Seven new augments and starting values

Preserve all 32 existing IDs. Add four Mobility and three Core IDs: **39 total**.
Titan category totals become **Defense 9, Mobility 8, Firepower 10, Core 8**; the
four Pilot augments stay separate. Aim for 8-10 per Titan category and at least
four usable Mobility IDs on every chassis, including Northstar. Keep two/four
category milestones, shared ownership, prerequisites and the Pilot combo limit.

| Category | New augment | Agreed starting effect |
| --- | --- | --- |
| Mobility | Dash Reserve | +1 dash charge capacity. |
| Mobility | Combat Strafe | Reduce aiming/firing movement penalties by 25%. |
| Mobility | Slipstream | +50% sprint speed for 3 seconds after a dash; refresh without stacking. Revised by the player on 2026-10-13. |
| Mobility | Vector Thrusters | +20% dash distance, with normal charge cost and recharge rules. |
| Core | Core Guard | 20% damage reduction while a duration Core is active; instant Cores/Monarch get 3 seconds after successful activation. |
| Core | Core Conduit | +10% positive Titan Core-charge gains. |
| Core | Core Aftershock | On normal Core completion, a 400-unit Arc pulse deals 500 base damage to Titans and 50 to other enemies, with a 2-second native Arc slow. Instant Cores/Monarch trigger it after successful activation. |

- Dash Reserve must retain native kit/Aegis/Core charge-capacity overrides without
  accumulating extra charges on refresh. Combat Strafe changes movement penalties,
  not damage or weapon fire rate. Slipstream changes sprint, not walk/dash speed.
  Vector Thrusters is the approved augment-specific distance change; it does not
  change normal dash cost/recharge or the shop/category recharge rules.
- Core Guard applies once and multiplies with Defense/Shield Gate. It does not
  heal or refill shields. Repeated instant activations refresh protection rather
  than stacking another reduction; Encore keeps its existing native effects.
- Core Conduit applies once to actual positive Titan Core gains, alongside other
  independent modifiers. Exclude restores, transfers and spending; preserve caps
  and native Core-in-use earning restrictions. It does not boost Pilot Titan meter.
- Aftershock triggers once per successful activation/completion. No pulse on
  death, eject or interruption. Free Encore produces **half damage (250/25)**,
  with the normal radius and slow duration. Preserve original player/chassis
  damage ownership and apply compatible Firepower once. No friendly damage.
- Aftershock ignores Overdrive and Extended Operation damage modifiers. Use its
  stated base damage, halve that base once for Encore, then retain the existing
  once-only Firepower damage handling. No special Core damage boost is added.
- These are starting balance values. Audit stacking with native kits, Aegis,
  Monarch, shop points and Core modifiers before coding each effect; do not
  compound modifiers through refresh or allow a restore to replay a trigger.

### Implementation order and acceptance

1. Fix wheel enumeration and fresh-input/Space handling in the existing controls
   and reward UI, with native input checks followed by player testing.
2. Audit local identity, native progression/loadout storage and custom Aegis
   thresholds. Build independent profile persistence with safe first-boot and
   failure handling before run restore. Review LAN host/guest save ownership.
3. Add coherent wave checkpoints, verified exit actions and explicit Solo resume.
   Replace incomplete old validation; preserve existing files and retry rules.
4. Add the seven augments, then update pools, compatibility, category counts,
   native HUD/Tab descriptions and source/override manifests.

Use fresh test copies and keep failure evidence. Check first boot/restart, default
and edited loadouts, all nine Aegis progressions, gameplay unlocks/cosmetics,
profile/run separation, active-wave rollback with retained XP, intermission saves,
retries, stale/repeated rewards, remaining timers, interrupted/failed writes,
backup recovery and finished-run handling. Check all seven effects, original
damage ownership, stacking, Encore and natural/interrupted Core ends.

Player checks must cover physical wheel use with one/two/three guns, Space held
before menu opening, fresh keyboard/mouse/controller input, all nine chassis,
resume through real combat, full matches and existing LAN behavior. Native
startup/model checks do not establish these gameplay results. Twenty waves,
reinforcements and Side Objectives remain separate work. Testing prices stay 1.

## Final implementation plan: shared upgrades and augments

Confirmed 2026-10-11; implemented 2026-10-12 in Local.FDRoguelike/Local.FDPowers
0.7.0, schema 9. Focused test evidence and regression references are in
[verification](../VERIFICATION.md). This replaces the earlier shop/shared-build
drafts. Original raw audit logs through 2026-10-11 were removed in the 2026-10-18
cleanup; local summaries/status files and reusable tests remain.

### 1. One collection per player and run

- Store one shared collection of Titan augment IDs, all five shop ranks, assigned
  added-ability keys and added-ability cooldowns. All nine Titan types use it,
  including Archon and Brute4. Each human has separate state; sharing is across
  that player's Titans, not across the team.
- Switching type never clears or duplicates purchases/ownership, reassigns keys,
  resets an added cooldown or makes an owned augment eligible to buy again.
- Keep Pilot augment ownership/context separate, including the one-active-combo
  limit and passive Battery Raider. The Pilot package rank is shared for the run.
- Separate global ownership from compatibility. Only usable owned Titan augments
  apply/count for the current chassis. Acquisition checks also exclude globally
  owned IDs and enforce prerequisites. Do not reuse an ownership-rejecting offer
  predicate to calculate active effects, or all owned augments would disappear.
- Borrowed Flight and Afterburner stay inactive on Northstar. XO-16 backup stays
  inactive on Monarch, and Leadwall backup on Ronin; do not add duplicate native
  guns. Borrowed native ability copies otherwise remain allowed and independent.
- Preserve incompatible augment ownership and key assignments for later use on
  a compatible type. Northstar has only Phase Dash and Emergency
  Thrusters as usable Mobility augments, so its four-augment tier is unavailable.
  This limitation is accepted; more Mobility augments are future work.
- Titan effects use the actual attacking/equipped chassis. Pilot Firepower uses
  the selected next Titan's compatible category tier from the shared collection.
  Changing the next selection must not rewrite a living Titan's kit or effects.
- Keep health, ammo, shields, Last Stand consumption, Core charge/Encore readiness
  and Monarch progression in their normal life/lifecycle state. Sharing purchases
  must not clone resources, heal on refresh, rearm life-limited effects or transfer
  Monarch's native progression to another chassis. Preserve retry restoration.
- New Start initializes empty shared ownership/ranks. Retries/reconnect reuse
  live state. Saving uses the new versioned checkpoint; no old-save migration or file deletion.

### 2. Shop points and exact progression

Keep the shop tabs, native controls and point purchase flow. Replace only
its existing upgrade sections with these five rows. Keep Armory, paid augments,
paid offer rerolls and curses with their existing rules/prices. Remove the old
shop health, shield, dash speed, dash recharge and Titan reload purchases; native
kit/Aegis/Monarch/augment effects remain.

Each row has five points maximum, with a normal balance price of **200 coins per
point**, and stops taking payment when full. One click buys one point. The 2026-10-19
price slice applies to both testing and normal play: 200 per point and the 500
default in `fd_rl_augment_price`. Refunds retain actual older payments. The legacy
`fd_rl_test_prices` setting defaults to 0 and no longer changes payment. Curses and paid offer rerolls were removed on 2026-10-14.
Validate cash/rank/row on the server and
apply the change immediately under the existing purchase restrictions.

The user chose the earlier final targets at point five. Steps are therefore
adapted to those targets: +10% sprint, +20% magazine/meter gain and 8 percentage
points of time reduction per point. Values are measured from baseline, rather
than compounded on the preceding point.

| Upgrade | Point 1 | Point 2 | Point 3 | Point 4 | Point 5 |
| --- | --- | --- | --- | --- | --- |
| Titan magazine capacity | 1.2x | 1.4x | 1.6x | 1.8x | 2x |
| Pilot and Titan sprint speed | +10% | +20% | +30% | +40% | +50% |
| Titan ability cooldown time | -8% | -16% | -24% | -32% | -40% |
| Core and Titan meter gain | 1.2x | 1.4x | 1.6x | 1.8x | 2x |
| Pilot reload/tactical time | -8% | -16% | -24% | -32% | -40% |

Magazine baseline is the normal kit/Aegis-adjusted capacity before this shop
modifier. Round to the nearest whole round, with halves rounded up; respect the
2x cap. Apply to genuine Titan primary/backup guns, not temporary borrowed
carriers or dedicated Core weapons. Reapplying/changing weapons must not compound
capacity or refill ammo repeatedly. Display actual current/next capacity.

Scorch is the confirmed exception: add one round at point 2 and another at point
4 to its normal kit/Aegis-adjusted baseline. From a one-round baseline the five
points give **1/2/2/3/3 rounds**, even above the ordinary 2x cap. Some points do not
change capacity immediately; show this honestly without adding another buff.

One Pilot package point improves ordnance capacity, reload and tactical together.
Round capacity smoothly toward three usable charges, using nearest-whole rounding:

| Native usable charges | Point 1 | Point 2 | Point 3 | Point 4 | Point 5 |
| --- | --- | --- | --- | --- | --- |
| 1 | 1 | 2 | 2 | 3 | 3 |
| 2 | 2 | 2 | 3 | 3 | 3 |
| 3 | 3 | 3 | 3 | 3 | 3 |

Convert usable charges to the native ammo cost per throw. Three charges means
three throws, not three raw ammo units. Preserve current ammo on ordinary refresh;
reload/tactical still improve at every point when capacity has not changed.

Sprint affects sprint only. Do not change walk speed, dash distance or dash burst
speed. Cooldown reductions affect native and added timed Titan abilities, including
Flight/Particle Wall, and native/added Pilot tacticals/combos. Keep resource/energy
costs, active duration, native cooldown-start timing and independent ability timers.
40% shorter time means 10 seconds becomes 6; if a native API takes a recharge rate,
convert the time target to its reciprocal rate. Respect temporary native Core
ability/recharge overrides and restore the correct upgrade effect afterwards.

### 3. Category counts and bonuses

Count distinct usable owned Titan augments in the shared collection for the
current chassis. Shop ranks and Pilot augments do not count. Four replaces two;
there is no six-augment tier or extra mixed-category set bonus.

| Category | 2 usable augments | 4 usable augments |
| --- | --- | --- |
| Defense | 15% less incoming damage | 30% less incoming damage |
| Firepower | +15% outgoing damage | +30% outgoing damage |
| Mobility | 25% shorter dash recharge | 50% shorter dash recharge |
| Core | Store up to 200% charge | Store up to 400% charge |

Defense covers ordinary Titan damage across shields/health, including ordinary
self/environment damage. Apply once per hit, not once to shields and again to
health. Executions, forced destruction, kill volumes and native doomed health loss
keep their rules. Reductions multiply: 30% category reduction with 80% Shield Gate
leaves **14% incoming damage**. No reduction totals above 100% are added together.

Firepower covers player-owned Titan/Pilot guns, all melee, native/borrowed abilities,
all Cores including Sword Core, Electric Smoke, traps, explosions and damage over
time. Include owned summoned attacks such as Salvage Drones. Resolve the owner and
source chassis/Pilot context; do not boost unrelated friendly NPCs, the Harvester
or another player's damage. Preserve appropriate source ownership for projectiles,
smoke/traps and drones after disembark, switching or Titan death.

Apply Firepower once per damage event/pellet/tick alongside other legitimate native
and augment modifiers. A 100-damage attack becomes 115 or 130 before other bonuses.
Normal executions/forced deaths remain native; healing/shield restoration is not
outgoing damage. All-source damage does not mean team-wide damage amplification.

Mobility changes dash recharge time, not dash speed or number of dash charges.
Recalculate compatibility/tier on acquisition and real chassis changes without
losing the shared collection. Preserve the accepted Northstar limitation.

### 4. Meter baseline and all-source multipliers

Use fixed four-human FD score/damage baselines regardless of actual human count.
Join/leave updates must not reintroduce solo scaling. Friendly NPCs never count as
humans. The explicitly confirmed normal grunt reward is **2.5% to both Pilot Titan
meter and Titan Core charge before player bonuses**, replacing the old installed
2.52%/1.8% four-human results. Normalize native playlist factors so they do not
multiply this final baseline a second time. This exact grunt target applies across
the selected difficulties; preserve other difficulty behavior.

Other score/damage grants retain their four-human FD baseline and legitimate
native passive/kit factors. Apply the shared shop multiplier once to every actual
positive gain, including kills/assists/shared credit, direct damage, batteries and
applicable native grant paths. Do not multiply restored stored charge, retry/admin
refills, resource transfers or Core spending. Preserve normal Core-in-use earning
restrictions, caps and Titanless meter restrictions.

Independent bonuses multiply: **2.5% -> 5% with one 2x -> 10% with another independent
2x**. The shop itself supplies at most one 2x multiplier; this example adds no new
augment or modifier. Remove the old +5%/+10% Core category gain bonus because that
category now provides storage only.

Use one authoritative application point per meter: a score route must not multiply
before forwarding into another route that applies it again. Review/correct the
existing repeated `coreMeterScalar` application in `_score.nut`, keeping HUD score,
actual gain and shared credit consistent. Legitimate separate modifiers remain.

More damage can legitimately earn more damage-based charge: +30% Firepower with
2x shop gain can produce **2.6x charge per otherwise identical shot**. This is not
duplicate application. Clamp after legitimate gain multiplication at the actual
Titan meter/Core storage limit.

### 5. Core storage, Encore and Core Reserve removal

Storage cap is 100% normally, 200% at two usable Core augments and 400% at four.
Remove Core Reserve from free/paid pools, metadata, ownership effects, category
counts and its 125% storage path. No replacement is requested. Future pool size is
**32**. Emergency Activation remains 50% activation for duration Cores only.

Duration Cores spend all stored charge and scale normal duration proportionally.
At 400%, normal duration is 4x. Instant Cores/Monarch spend 100% and retain the rest:
at 400% they leave 300%. Keep current Overdrive/Extended Operation modifications.

Encore is free: half normal duration for duration Cores or half normal strength
for instant Cores, before other existing modifiers. It does not use half the
preceding stored-charge extension and consumes no charge. After a 400% duration
Core, Encore is 0.5x normal duration; after an instant Core, it still leaves 300%.
Encore cannot generate Encore; a later paid activation can earn a new Encore.
Confirmed balance change 2026-10-12: Monarch Encore restores 50% of maximum
shields, added to current shields and capped at full. It grants no upgrade,
progression/stat step, health heal or random upgrade roll. Only paid activations
advance Monarch's progression. Keep paid cap/healing rules, actual-death reset and
retry preservation. Second Wind remains an independent full-shield augment on
successful Core use, including Encore.

### 6. Category acquisition animation

Apply the new effect immediately, then serialize the native augment acquisition
and category-tier messages. Use native fonts/icons/FD presentation. No overlapping
acquisition/category animations. Do not rely on a fixed queue delay alone; verify
actual completion and native announcement interruption.

A tier notification happens only on acquisition reaching that tier, once per
player/run/category/tier. Shared ownership must not create one announcement per
Titan type. Switching, embark, retry and reconnect update effects/UI without
replaying acquisition. Never delay or duplicate the reward grant while animating.

### 7. One reroll under each reward card

Keep the three cards/art/whole-card claim layout. Add an icon-only circular reroll
button directly below each card, outside its claim target. Use native art/control
assets and separate mouse/controller focus; tooltips can explain availability.

Each selection UI opening gives each of the three displayed cards one free reroll.
A used button stays used for that opening; its replacement does not acquire a new
use within the same opening. Closing/reopening supplies fresh allowances, as
confirmed. Normal state repaints are not new openings. There is no shared Titan
quota or player-wide three-per-wave cap. Keep the paid shop offer reroll separate.

Reroll changes only that card, never the other two or the paid offer. Choose an
eligible, globally unowned alternative, excluding the outgoing ID and the other
two card IDs where possible. If none exists, disable without consumption. Existing
cash fallback remains. Reroll does not acquire an augment or increment categories.

Server commands must validate player/run/wave, selection-opening ID, card position,
offer revision/ID and current chassis compatibility. Consume once atomically;
reject repeated clicks, stale openings and old claims against a replacement. Once
a reward is claimed, close all three and forbid further rerolls/reward grants.
Keep a once-only wave claim marker across all types, menu openings and retries.
A pending card made incompatible by a type/ownership change must not grant an
unusable augment; refresh only invalid entries or use the cash fallback with a
new revision, preserving other cards and the already-used buttons for that opening.

### 8. Availability audit and acceptance rules

Installed meter findings explain the original report: a solo grunt gives 14%
Pilot Titan meter on Easy through Master, while the four-human baseline gives
2.52% Titan meter and 1.8% Core charge before bonuses. Native credited Titan
damage gives about 3.5% Core per 1,000 damage, so a 4,000-damage event can give 14%.
A solo Pilot's 500 credited Titan damage can also give 14% Titan meter. These are
source findings, not measurements of the user's live session. The final 2.5%
grunt targets above deliberately replace both old four-human grunt results.

The old Core category rate affects score grants but skips direct damage/batteries.
The score function also applies non-unit Core scalars twice. Neither proves an
extra hidden grunt multiplier: grunts use scalar 1. Implement the all-source
once-only rule and verify HUD versus actual meter in gameplay.

The read-only audit found 33 unique installed IDs with display/category metadata;
source-derived sampling found no globally unreachable ID. That sampled model is
not a gameplay pass or a guarantee of random offers. Existing native fixtures
include both backup guns; player combat/switching still needs checks.

Keep shared duplicate exclusion, current-type compatibility, Field Repair's owned
Particle Wall prerequisite, Afterburner's owned Flight prerequisite and the Pilot
one-combo limit. Owned compatible abilities are enabled on every compatible Titan.
Borrowed Energy Siphon may still be offered on Monarch as an independent copy.
Do not guarantee ideal offers, and do not add Mobility augments in this change.

Recheck both free and paid pools after Core Reserve removal/shared ownership.
Test that prerequisites acquired in the shared collection enable later offers
and card rerolls; a prepared unchanged offer does not magically grant the new ID.
Audit reachability for eligible IDs on each chassis, prerequisite state and Pilot
context. Report intentionally incompatible IDs separately from missing pool entries.

### 9. Implementation order and affected files

All edits target the live `R2NorthstarSoloFD/mods` source. Keep the five
local mods, pinned upstream dependencies and current Barrage/control fixes.

| Step | Work | Main files/areas |
| --- | --- | --- |
| 1 | Shared ownership/ranks, active compatibility, keys/cooldowns, once-only wave rewards | `Local.FDRoguelike/.../fd_rl_server.nut`, `fd_rl_shared.nut`, `fd_rl_augments.nut`, all callers of per-type builds |
| 2 | Five 200-coin point rows, rounding, sprint and timed cooldowns | `fd_rl_server.nut`, `fd_rl_powers.nut`, `Local.FDPowers/.../fd_powers.nut`, native weapon/settings modifiers |
| 3 | Fixed meter baseline and one gain multiplier per path | `Northstar.Custom/.../gamemodes/_gamemode_fd.nut`, `Northstar.CustomServers/.../earn_meter/sv_earn_meter.gnut`, `mp/_codecallbacks.gnut`, `mp/_score.nut`, `titan/_titan_health.gnut`, battery/rodeo grant paths |
| 4 | Defense/Firepower/Mobility tiers and ownership of spawned damage | `fd_rl_augments.nut`, `fd_rl_cores.nut`, `fd_rl_lifelines.nut`, native damage callbacks |
| 5 | 200%/400% storage, Core Reserve retirement, retained Encore/Monarch behavior | `fd_rl_cores.nut`, `fd_rl_monarch.nut`, `fd_rl_server.nut`, `fd_rl_shared.nut`, client Core HUD/readiness |
| 6 | Serial tier notifications and independent card rerolls | `fd_rl_presentation.nut`, `fd_rl_client.nut`, `ui/fd_rl_menu.nut`, `resource/ui/menus/fd_rl_reward.menu`, native announcement queue integration |
| 7 | Focused regression checks and final installed documentation | existing reusable `tests/fixtures`/`tests/runners`, this plan, TODO, catalog/UI notes and changed-source manifests |

Search all per-type ownership/rank/UI references before refactoring. Preserve
normal abilities, native animation controllers, backup switching and dedicated
Core weapon exclusions from generic magazine/reload modifications. Register changed
upstream files in `manifests/dependency-overrides.json` and update local source
manifests when actual source edits occur. No commits/PRs/uploads are requested.

### 10. Required checks and completion criteria

Use fresh copies under `.fd-preparation/testing`; retain reusable tests and record
results under `.fd-preparation/test-results`, then remove temporary copies. Do not
launch the user's game for documentation work or stop their processes.

- Model/server: one collection shared across nine types but separate humans; fresh
  New Starts; earlier cash/ranks/ownership retained on retry/reconnect; failed-
  attempt cash removed once, including bank transfers/disconnected players; no duplicate grants.
  Buying through another type must not buy the same augment twice or reset keys.
- Shop/native: all five points and 200-coin costs, caps, kit/Aegis baselines,
  nearest-whole rounding, Scorch milestones, ordnance ammo-per-throw, no free refill
  on refresh, sprint-only behavior and native/borrowed/Pilot cooldowns.
- Compatibility/categories: usable IDs/counts on all chassis, inactive ownership
  retained, backup duplicate suppression, Pilot selected-type Firepower, one combo,
  Northstar's two-only Mobility limit and 32-ID free/paid pool reachability.
- Damage/native: Defense across shields/health with Shield Gate gives 14% incoming
  damage at the specified combination; native doom/executions preserved. Firepower
  gives 15%/30% once for guns/pellets/melee/all Cores/Pilot/smoke/traps/drones/ticks,
  with correct owner attribution after switching/disembark/death.
- Meter/native: both grunt meters give 2.5% unbuffed, 5% at shop 2x, 10% with a
  separate fixture-supplied 2x modifier; no join/leave scaling. Check damage,
  batteries, assists/shared credit, HUD/bar agreement, caps, no restored-charge
  multiplication and no duplicate score scalar. Test each difficulty.
- Core/native: 200%/400% caps, no 125% Reserve path, duration/instant spending,
  free Encore/no chain, Emergency Activation, Overdrive/Extended Operation,
  Monarch progression and post-Core native/borrowed weapon recovery.
- UI/native: distinct claim/reroll targets, controller navigation, only one changed
  card, exhaustion, repeated/stale/racing clicks, new opening vs repaint, fresh
  allowances on reopen and exactly one wave reward regardless of openings/types.
- Presentation: queued acquisition/category animations, multiple events, native
  interruption and no duplicate notifications on switch/retry/reconnect.
- Player: ordinary controls/combat, all nine chassis, full matches, natural retries,
  Titan/Pilot/type changes, visible animations and a second-human LAN session.
  Startup/model/native fixtures alone do not prove these gameplay results.

The shared rework is installed. Focused checks cover state, native assets, purchases,
reroll tokens and native announcement completion/interruption. Player controls,
visible animation timing, full combat/matches and LAN still need testing. Wider 20-wave/Mobility expansion remains
separate work. Saving uses the revised fresh-Pilot resume rule; three friendly Titans, normal game retries
and the first retry Titan's one-time health/shield refill remain unchanged.

## Installed behavior

The detailed shared rules above are installed, with these lifecycle rules:

- **Runs:** 12-map/five-difficulty Solo menu; fresh New Starts; normal game retries
  preserve earlier cash, purchases, ownership, offers and the team defender roll.
  Failed attempts lose their actual credited combat earnings, including money
  moved through the team bank; purchases stay owned, with no refund or cash debt.
  Successful wave earnings become permanent. Late combat callbacks after failure
  cannot grant cash. Repeated failure/cleanup cannot deduct twice. One
  free three-card reward per new wave, never another on retry. Back dismisses;
  Armory reopens the same cards, and the wave waits for a choice.
- **Saving:** explicit local wave checkpoint save/resume is enabled. Keep old
  saves. Resume restores the selected checkpoint; New Start creates a fresh run.
  Normal retries retain live purchases. Menu preferences are separate. Homestead/Black Water Canal have five waves; twenty,
  with harder waves 15/20, remain planned.
- **Builds:** shared ranks/ownership/keys/cooldowns per player across all nine types.
  Compatibility controls active effects. Selected next type does not change a
  living Titan/Auto-Titan kit. Pilot augment ownership remains separate. Native and custom selection share the validated
  command queue; custom indices cannot enter native slots.
- **Shop:** five shared rows, five points each, at **200 coins per point**.
  Augments cost **500 coins**, including testing mode (2026-10-19 price slice). The native Armory keeps
  its existing equipment prices. Paid offer rerolls and curses remain removed.
- **Categories:** two/four compatible IDs give 15%/30% Defense or Firepower,
  25%/50% shorter dash recharge, or 200%/400% Core storage. Core Reserve is removed.
  Duration Cores spend all charge; instant/Monarch spend 100%. Free Encore uses
  half normal duration/strength. See the [catalog](FD-Augment-Catalog.md).
- **Controls:** added Titan powers use 1–9 then Shift+1–9, with independent
  cooldowns. Keep native abilities; one held shield at a time. Pilot combos use
  4/5, one combo per run; Battery Raider is passive. Backups use normal switching.
  Borrowed carriers restore the exact displaced gun without replacing offhands.
- **Monarch:** normal starting health/shields and three selected native upgrades.
  Paid uses 4–10 add unowned native upgrades plus baseline stat steps; exhaustion
  gives stats only. Paid uses 1–10 heal 8% max health and refill shields; later paid
  uses only refill shields. Free Encore adds half maximum shields, capped at full,
  without health healing or progression. Actual death resets progression; retry cleanup preserves it.
  Earning charge/stat refresh does not heal. First retry Titan/Auto-Titan gets
  one full health/shield refill after build restoration.
- **Friendlies:** three ownerless NPC Titans: one defender retains a seven-native-
  type roll; two hunters reroll from six types excluding Monarch. Destroyed slots
  return after 60s; initial/retry drops have no added delay. Landing search reaches
  1440 units and checks navigation within 768 vertical units, with drop clearance/
  reservations. All 12 maps passed Regular three-landed-Titan listen checks;
  routes, replacements and retries still need player testing.

The Barrage fix (retired report) protects the temporary launcher,
restores guns/ability use and keeps wheel/F1/F2/F3 weapon selection. The
[UI record](FD-UI-Proposals.md) covers menus, placeholders and Tab.

Mortar Hunter Drones and the shared 20-person Militia Support Squad are installed.
The squad follows the 2026-11-04 rules above. Side Objectives/pacing
expansion remain later work. Radio,
cloak drones, named story recruits, Pilotable Reaper and custom permanent upgrades
remain excluded/deferred. See the [unit catalog](FD-Unit-Catalog.md).
