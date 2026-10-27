# Titanfall 2: Solo Frontier Defense

**Titan spawn test enabled, 2026-10-26.** Restart the game, then use
`cmd fd_test_titan` as a living Pilot in FD to drop your selected Titan.
You must be on foot and have no existing Titan. The Core helper below stays
enabled; other developer commands stay disabled. In-game use needs player testing.

**Core test command enabled, 2026-10-26.** After restarting the game, use
`cmd fd_power_test_core` while piloting Monarch or Ion with Borrowed Flight.
It readies Core; press the normal Core button to use it. Other developer grant
commands stay disabled. In-game use still needs player testing.

**Afterburner restored, 2026-10-26.** Afterburner lets Titans dash during native
Northstar VTOL and Borrowed Flight. Flight steering acceleration doubles from
540 to 1,080; cruise speed, flight time, dash costs and cooldowns stay the same.
It is a 500-coin Mobility passive, with no extra key. Old saved ownership works
again. The pool now has 45 augments, including seven Mobility augments.
Its shop warning now says `Requires Flight.` so it fits inside the card.
Native input, cleanup, catalog and save verification are recorded in
[verification](../../docs/VERIFICATION.md); flight feel, physical controls, combat,
natural retries/Resume and LAN need player testing.

**Final-wave test setup, 2026-10-26.** New runs now start at the map's final
wave with exactly 5,000 coins. Launch `NorthstarLauncher.exe`, open Solo Frontier
Defense and start a new run. Buy upgrades and claim the opening reward before
using Ready. Saving and manual Resume remain enabled; Resume keeps saved cash
and purchases. Set `fd_rl_test_final_wave` to `0` before a new run to test wave 1.
Other developer grant commands remain disabled, except the Core and Titan helpers
above. This supersedes the older
retired-test setup below.

**Augment rework, 2026-10-26.** The live pool now has 45 augments: Defense 10,
Mobility 7, Firepower 11, Core 7 and Pilot 10. Nine selected augments add blast
protection, shield recovery, weak-point damage, Pilot kill rewards, Triple Jump,
Soft Landing and larger anti-Titan magazines. Borrowed Tripwire/
Vortex Shield are retired; older ownership stays readable but inactive.
Afterburner is restored by the follow-up above. Execution
Cover moves to Firepower and leaves smoke on enemy Titan kills. Core Guard is 30%.
Gold Ronin waves use the native cut event without temporary inventory changes;
native Q returns to the sword. Solo Pilot respawns use ground spawns without a
ship or pod. Initial values are in the [catalog](../../docs/design/FD-Augment-Catalog.md)
and [plan](../../docs/design/FD-Roguelike-Plan.md). Focused native effect, damage,
control-command, respawn and save checks pass, with shop bounds at 720p/1080p.
Combat feel, physical controls, balance, natural retries/Resume and LAN need players.

**Tone, coins and wave readiness, 2026-10-24.** Gold Tracker Rockets now require
a fresh ordnance press with a full lock. A failed press cannot fire later when
primary hits complete a lock. The native pod follows the aiming viewmodel
so fast movement and turns do not leave it behind. Run coins no longer have the
5,000 limit, including bank withdrawals, refunds, saving and Resume. Every wave,
including a resumed wave, waits for the native Ready control without a buy-time
countdown. Native results remain installed. Focused native checks pass; see
[verification](../../docs/VERIFICATION.md) and [player checks](../../docs/MANUAL_TEST.md).

**Less in-game text, 2026-10-24.** Aegis shows only XP needed for the next rank.
Reward cards are shorter, with one main description and short controls/cooldowns.
Pilot combo messages and Pilot/gold reward footers are removed. Flight says
`Use VTOL Flight`; selected augment and save messages are simpler. See the
[text review](../../docs/design/FD-Text-Review.md#installed-text-cleanup-2026-10-24),
[verification](../../docs/VERIFICATION.md) and [player checks](../../docs/MANUAL_TEST.md).

**Tone, Legion and native results, 2026-10-24.** Gold Tracker Rockets require a
full enemy lock and clear that enemy's marks on its first missile launch. New
hits can build the next lock during the volley; normal mark expiry stays.
The rocket pod uses its native animation while primary fire remains available.
Legion clears its borrowed-power lock when Smart Core ends. Normal shotgun
blasts cost 35 rounds; Smart Core keeps free ammo and its existing damage ramp.
The whole-run report now uses the game's native FD results panel, with Next
Titan and Continue. See [verification](../../docs/VERIFICATION.md) for test limits and
[player checks](../../docs/MANUAL_TEST.md) for remaining combat and control checks.

**Solo distribution polish, 2026-10-24.** Victory and final defeat now use a
whole-run report that stays open until Continue. Continue verifies the save and
returns directly to Solo setup. The report includes per-Titan XP and Aegis ranks,
resumed sessions and the approved extra Aegis victory payment. Normal Titan XP
credits the living Titan in use. Validated saved progression is shown while the
first profile sync finishes. Older saves without a report ledger show a clear
earlier-session limitation.

The clean solo package has a separate-profile installer and update backup. It
keeps upstream license notices and omits about 22.4 MiB of unused EntityStatus
bitmaps. Original work is MIT, copyright Keemoz05. Public distribution remains
blocked by unresolved TitanFramework/EntityStatus permissions and review of
adapted game material. See installation (historical document removed),
[verification](../../docs/VERIFICATION.md) and [notices](../../THIRD_PARTY_NOTICES.md).
No public upload or multiplayer service is included.

**Ion Laser Core movement, 2026-10-23.** Ion can dash and use owned Borrowed
Flight during Laser Core, including starting Core while already flying. Dashes
use normal charges; Flight keeps its normal duration and cooldown. Other borrowed
attacks keep their Core lock. See [verification](../../docs/VERIFICATION.md) for checks
and remaining player testing.

**Normal starts and clearer upgrade buttons, 2026-10-23.** New runs start at
wave 1 with normal earnings. Development helpers and their messages are disabled,
including final-wave starts, free Titan/Core helpers and effect-grant commands.
The upgrade + buttons now have backgrounds, borders and hover/pressed feedback.
Saving and manual Resume remain enabled. See [verification](../../docs/VERIFICATION.md)
for checks and remaining player testing.

**Upgrade click repair, 2026-10-23.** The visible upgrade plus buttons now handle
mouse press/release over their drawn area and send purchases to the server.
Actual click testing at 720p and 1080p covers all six upgrades, the squad, rank caps and low cash;
see [verification](../../docs/VERIFICATION.md). The shop layout and prices stay the same.

**Legion shotgun follow-up, 2026-10-23.** The stronger shotgun mode now uses
full close-range Power Shot base damage and its knockback, as requested. Its
ten-round cost, repeating fire, charge time and Smart Core behavior stay the same.
Native checks and remaining player checks are in [verification](../../docs/VERIFICATION.md).

**Shop and Titan rewards, 2026-10-23.** Upgrades now follows the supplied
two-column layout with current totals and rank dots. Augments uses the category
sidebar and a fixed 4x3 grid. The last two installed waves offer gold Titan
bundles: one card grants both of that Titan's stronger effects. Missing gold
choices are filled with normal augments. Gold bundles cannot be bought and add
no category progress. Titan primary fire rate now has five 200-coin ranks, up to
50%. Ronin's sword speed/timing, Legion's shotgun animation, Laser Shot charge,
Northstar weak-point damage and both Core drawback removals are included.
Custom descriptions use one or two simple sentences; stock descriptions stay.
See the [current plan](../../docs/design/FD-Roguelike-Plan.md) and
[verification](../../docs/VERIFICATION.md) for checks and remaining player testing.
The reported Save and Leave crash has not been reproduced; save-stage logging
and active-effect cleanup were added. Saving and manual Resume remain enabled.

Older dated entries describe earlier versions; the latest dated rules above take priority.

**Titan evolutions, 2026-10-22.** Twelve powered-up effects are implemented for
testing. Unlock rules, normal-augment prerequisites and prices remain deferred.
The NPC Legion firing crash is fixed; friendly/enemy firing and the full native
evolution suite pass. Natural final-wave combat still needs player testing.
The old development activation commands are now disabled. Gold wave rewards
grant the stronger effects. Ownership is saved; New Starts begin without evolutions.
Normal augment offers and borrowed keys stay intact.
Legion uses a true third shotgun mode: press B if B is unbound, or use
`cmd fd_shotgun`. Custom B bindings take priority. See the
[effect values and controls](../../docs/design/FD-Roguelike-Plan.md#draft-super-power-ups-and-evolution-augments-2026-10-22)
and [player checks](../../docs/MANUAL_TEST.md#titan-evolutions-2026-10-22).
The combined native component suite passes. Controls, visible effects, balance,
full matches, natural retries/Resume and LAN still need player testing.

**Friendly Titan buff, 2026-10-21.** Destroyed friendly Titans now return after
30 seconds in all runs. This is a permanent balance change. Initial and retry
drops stay immediate. Older saves remain supported, with their remaining friendly
replacement waits capped at 30 seconds. Natural combat and retries need player testing.

**Final-wave testing retired, 2026-10-23.** The temporary final-wave start and
5,000-coin grant from October 21 are disabled. Start New Run begins at wave 1;
old console settings cannot enable the development start. Manual Resume keeps
its saved wave, cash and purchases. Saving and normal retry rules stay enabled.

**Wave payout balance, 2026-10-21.** The base between-wave payout now scales with
human defenders: x4 for one, x2 for two, x4/3 for three and normal for four.
For a 600-coin base, that is 2,400 / 1,200 / 800 / 600 coins each. The actual base
comes from the current playlist. NPC Titans and bots do not reduce the multiplier.
Kill/damage income,
achievement bonuses and all shop prices stay the same. The original wallet cap
was removed in the October 24 follow-up. Natural matches and LAN balance need
player testing.

**Arc Trap Resume fix, 2026-10-21.** Restoring deployed Arc Traps now reuses an
already equipped Arc Trap instead of giving the same weapon in another slot.
Carried items and existing save records stay intact. Natural Resume, trap use and
retries still need player testing; see [verification](../../docs/VERIFICATION.md).

**Augment revision, 2026-10-21.** The live pool now has **38 augments**: Defense 9,
Mobility 7, Firepower 10, Core 7 and Pilot 5. Field Repair, Emergency Thrusters and
Emergency Activation are removed from offers and purchases. Older saved ownership
remains readable but inactive. Last Stand refills shields on the first doom entry
and reduces ordinary damage by 30% while doomed. Combat Strafe removes 70% of the
movement penalty. Titanless is a Pilot augment, separate from the one-combo limit
and Battery Raider, with no Firepower count. Core Conduit multiplies positive Core
gains by 1.5; it does not add charge over time or raise storage. See the
[detailed augment tables](../../docs/design/FD-Augment-Catalog.md). Combat balance, natural
retries/Resume, full matches and LAN still need player testing.

A Northstar mod with three friendly NPC Titans, wave rewards, an Armory and an
in-game map/difficulty menu.

**Monarch missile volley follow-up, 2026-10-21.** Monarch's own Multi-Target
Missiles now preserves the shot count chosen at the start of each volley, using
its native six/twelve capacity. Partial locks and partial recharge remain. The
borrowed power keeps ten missiles. Native six/twelve firing and recharge checks
pass, including surviving targets and partial volleys; see
[verification](../../docs/VERIFICATION.md).

**Drone and text follow-up, 2026-10-20.** Salvage Drones now spawns five friendly
rocket drones on Titan death for 30 seconds. In-game descriptions must stay simple
using one or two sentences. Saving must never be disabled without the user's permission first.
The compact borrowed-ability HUD uses native icons and short names. New runs can
own at most nine borrowed Titan powers. Usable powers take keys 1, 2, 3... in
acquisition order without gaps; Shift-number controls are removed. Older over-cap
ownership is preserved, with only its first nine powers active. The missile fix
keeps all ten shots from a full-charge/full-lock cast after a target disappears;
partial charge or locks still fire fewer. These changes are recorded in the
[interface plan](../../docs/design/FD-UI-Proposals.md#borrowed-ability-hud-proposal-2026-10-20).
Flight, Wall and Pilot powers share the list. See [verification](../../docs/VERIFICATION.md)
for checks and remaining player testing.

**Save, Monarch and missiles revision, 2026-10-19.** Save and Leave and manual
Resume Previous Run are enabled. Combat saves restart from the wave checkpoint;
intermission saves keep current choices. Resume gives a fresh Pilot with zero
Titan meter. Mortar Hunter ownership, surviving count/health and wave/retry state
now survive supported checkpoints. Existing saves and permanent progress stay.

Augments cost 500 run coins and upgrade points cost 200 in both modes. Retry
refunds keep actual older payments. Drone squads remain 1,000; Armory prices stay.
Monarch keeps all nine native upgrades and shield refills, including Superior
Chassis, without custom Core healing or stat growth. Tier-3 Multi-Target Missiles
have 1.5x radius, infantry/drone targeting and half recharge/lock time. Other Titans
can get the new **Monarch's Multi-Target Missiles** augment: hold its added key to
lock and release to fire, with ten missiles per full charge and independent
recharge. Native Monarch retains six/twelve missiles and its tier-3 Core choice.
There are now 41 augments. See [verification](../../docs/VERIFICATION.md), the
[current specification](../../docs/design/FD-Roguelike-Plan.md#save-monarch-and-build-balance-plan-2026-10-19)
and [implementation checklist](../../docs/design/FD-Roguelike-TODO.md#save-monarch-and-build-balance-2026-10-19).
Native revision checks completed on 2026-10-20. Physical inputs, combat balance,
full matches and LAN still need player testing.
Older dated entries below describe previous installed versions.

**HUD and drone follow-up, 2026-10-19.** Friendly Titan stats no longer have a
Teammates heading or background. Their default sits near the right edge, level
with the information tooltip. Overlapping rows temporarily yield to the native card
and return when it closes. Purchased Mortar Hunter squads restore four full-health
drones each new wave. Free E repair
near the Harvester fills missing slots and heals survivors, using a screen prompt
without a world repair prop. Same-wave retries keep combat-start restoration.
Native checks and remaining player checks are in [verification](../../docs/VERIFICATION.md).
Legion's intermittent blocked borrowed power remains under investigation. Native
controlled casts work; logs now record Legion key input and rejection reasons.
The Smart Core restriction remains, as requested.

**Aegis audit and Mortar Hunter squad, 2026-10-18.** Upgrades sells one
four-drone squad for 1,000 run coins. It hunts Mortar Spectres, then Mortar Titans,
and otherwise supports the Harvester. The 2026-10-19 restoration and repair rules
above replace the original full-wipe-only rebuilding rule.
New failed-attempt purchases refund once; earlier squads restore their combat-start
count and health on retry. Native combat, shop and lifecycle checks are tracked in
[verification](../../docs/VERIFICATION.md); physical E use, other maps, balance, full
matches and LAN still need player testing.

The audit confirmed the native XP formula and 340/420/440 XP thresholds. It also
found and fixed a missing pause guard in the newer run-save path. That audit kept
saving/resume paused until the completed 2026-10-19 revision above. Abandon verifies
permanent XP and preserves existing run-save files. Retry settings
keep the normal game values: two retries on Easy-Master and zero on Insane,
confirmed by the user on 2026-10-19.

**HUD rework, 2026-10-18; position adjusted 2026-10-19.** Teammates now sits
near the right edge. The later stats-only adjustment above replaces its heading,
background and below-card position.
Entity Status settings has a
remembered **Show teammates HUD: Off / On** choice, default On. Old default
positions move automatically; custom positions stay. In Titan view the default
panel clears the native health bar and aiming reticle. The added Aegis progress
block is removed; its existing menus still show progress. Native checks and player checks are tracked in
[verification](../../docs/VERIFICATION.md). Drones use player-owned Aegis credit;
the later revision above adds their checkpoint support and manual continuation. See the
[current plan](../../docs/design/FD-Roguelike-Plan.md#next-work-hud-aegis-review-and-mortar-hunter-squad-2026-10-18)
and [four-part checklist](../../docs/design/FD-Roguelike-TODO.md#next-work-hud-aegis-review-and-mortar-hunter-squad-2026-10-18).

**Aegis numbers and friendly status, 2026-10-17.** Aegis rank, fractional XP,
percentage and XP to the next rank were added to the live HUD (removed on
2026-10-18). Existing Aegis
menus use a compact XP line beneath their native progress bar. EntityStatus 1.5.6
is installed and adapted to show only the three friendly NPC Titans: names,
GUARD/HUNTER roles and numeric health/shields. XP rates and friendly combat rules
stay the same. Native checks and remaining player tests are recorded in
[verification](../../docs/VERIFICATION.md) and [manual checks](../../docs/MANUAL_TEST.md).

**Armory button repair, 2026-10-17.** The separate heading Labels above the
buttons are hidden. Upgrades, Augments and the custom section tabs draw their
captions through native store buttons, with native hover/pressed feedback.
Their native 288x40 proportions are preserved and centered in the header rows,
so the captions no longer stretch into tall, narrow letters.
Real mouse clicks now pass both section routes and returns to ARMORY; the final
1080p run also checks all three custom tabs and button edges. The equipment
store stays native. See [verification](../../docs/VERIFICATION.md)
and [player checks](../../docs/MANUAL_TEST.md).

**Combat fixes, 2026-10-17.** Movement Demon's added Grapple now tracks its real
hook and preserves the native tactical. The new **Melee Repair** Defense augment
heals 5% maximum HP per successful Titan melee hit on an enemy, including swords, Sword Core, Auto-Titans
and doomed Titans. Healing keeps doom active. There are now 40 augments. Friendly
Titans use the complete native player-style Titan nameplate for their existing
names, including its health and shield bars. See
[verification](../../docs/VERIFICATION.md) and [player checks](../../docs/MANUAL_TEST.md).

**Native Solo FD menu installed 2026-10-16.** Selecting Solo Frontier Defense
opens a menu using the private lobby's native expandable controls. Match Setup
contains Map and Difficulty; Settings contains Controls, Audio and Video.
Customize was removed on 2026-10-17 after repeated failures when leaving its
local menu scene to start FD. The Solo screen no longer loads that scene.
Start New Run and conditional Resume use the direct launch path. The screen
keeps its map preview, with no team panels, chat or lobby connection.
Saved loadouts and in-match native customization/saving are kept.
See [verification](../../docs/VERIFICATION.md) and
[player checks](../../docs/MANUAL_TEST.md).

**Native Armory navigation and menu styling updated 2026-10-16.** Opening
Armory displays the native equipment store directly. Upgrades and Augments sit
beside its heading; Armory returns to the real store. Equipment artwork, prices,
purchases and Team Reserve keep their native implementation. Custom upgrade and
augment screens use native fonts, neutral panels and white/gold emphasis. Ability
names are bold, buffs are gold, and drawbacks stay neutral. Useful keys and
cooldowns stay; the generic added-key wording is removed. Normal 750/300 prices
also apply in testing mode. Native verification is recorded in
[verification](../../docs/VERIFICATION.md); physical navigation and real purchases
remain [player checks](../../docs/MANUAL_TEST.md).

**Larger shop and augment text installed 2026-10-16.** The shop now uses 88% of
the screen width and most of its height. Shop/reward descriptions and supporting
text are larger. Augment cards scroll inside a pane with a draggable scrollbar,
replacing Up/Down buttons. The existing tabs, category sidebar and three reward
cards remain. See [verification](../../docs/VERIFICATION.md) and
[player checks](../../docs/MANUAL_TEST.md) for test coverage and remaining input checks.

**Loadout saving fix installed 2026-10-15.** Accepted Pilot and Titan loadout
changes now request a verified save during the match, including kits and selected
slots. They no longer wait for the routine 30-second statistics save. Titan menus
retain saved kits during early native refreshes instead of reading empty data.
Native nine-Titan/ten-Pilot edit and interrupted-process restart checks pass,
including early menus and an actual restored Titan. Natural edits, crashes and
full matches still need player checks; see [verification](../../docs/VERIFICATION.md).

**Queued Titan selection fix installed 2026-10-15.** Selecting a Titan while
embarked now queues it for the next Titanfall, including shop/grace-period
refreshes. The current Titan keeps its body, soul, weapons and finisher. This fixes
the Ronin-to-Monarch mismatch that caused the Kodai sword-execution script error.
Native Kodai checks pass for all nine occupied Titans: 162 queued selections,
nine finishers, nine real replacement drops and normal embark. Current builds,
ammo/charge, health/shields and Core charge stay intact. Full matches still need
player tests.
See [verification](../../docs/VERIFICATION.md) and [player checks](../../docs/MANUAL_TEST.md).

**Arc Grenade crash fix installed 2026-10-15.** Pilot upgrade ranks 4 and 5
needed a missing native capacity modifier. The Angel City script error was
reproduced and fixed. All six Pilot ordnance types pass 96 native rank/kit checks,
including refresh, rank removal and spent-ammo preservation. Natural loadout edits
and grenade use still need player testing; see [verification](../../docs/VERIFICATION.md).

**Menu and friendly-name fixes installed 2026-10-15.** Shop category text no longer
draws twice. Reward cards use the shop's description style, with separate controls
and restrictions; their header shows category counts only. Aegis details have
separate unlock text and earned-rank locks. Brute4 uses its real upgrade descriptions
and custom icons. Three different names from the player's list stay with the
friendly slots through replacements, retries and supported checkpoint restore.

Aegis XP rates are unchanged. Sixty native summary cases match the installed FD
calculation, including five difficulties, wins/failures, retries and XP boosts.
Contribution splitting and hidden fractional XP can make one Titan's displayed
progress slower. Natural progression, controls and full matches still need player
testing; see [verification](../../docs/VERIFICATION.md).

**Shop and equipment rework installed 2026-10-14.** The Augments tab now has all
39 cards in the approved Category Sidebar. Purchases update the open shop. Owned
augments cannot be bought again or appear in free rewards. Augments cost 750 coins and upgrades cost 300 coins per point, including
testing mode (updated 2026-10-16). Curses are removed. Combat Strafe
reduces movement penalties by 50%; Vector Thrusters adds 40% dash distance.

Normal retries refund paid purchases from the failed wave's shop break and combat,
remove failed-attempt earnings, and restore earlier equipment/items to combat-start
condition. Free wave rewards remain claimed. Arc Traps now have checkpoint records
and a restore path. Native menu, weapon, money and storage component checks pass;
real equipment restoration, controls, combat, full matches and LAN need player tests.

**Resume Previous Run** appears below **Start New Run** only when
a supported unfinished run is available. It is hidden while checking or when no
run exists. Read failures have their own message; saved files are preserved.

Review fixes installed 2026-10-14: Monarch Resume uses integer life state and
handles null death data. Profile field types are checked before backup selection.
Pulse/Holo restores Fast Embark after native loadout resets. Failed frontend
edits stay pending through verified retries, including edits made during a write.
Mortar squad offsets now wrap safely beyond four members. Focused verification
and remaining player checks are in [verification](../../docs/VERIFICATION.md).

Mortar Spectre crash fix installed 2026-10-14: NPC mortars now use a primary-slot
Archer variant, while the Pilot Archer keeps its Anti-Titan type. The Angel City
inventory error was reproduced; repeated swaps, original-gun restoration and
native missile firing pass in a fresh copy. Natural mortar combat still needs
player testing.

Slipstream now applies a **50% Titan sprint boost for three seconds after a dash**.
Paid sprint upgrades use the native standing movement mask. Focused movement
checks cover refresh, expiry, walking and paid-rank stacking; player combat tests
remain. Pilot menus now protect saved loadouts during connection and refresh both
caches after native profile replication. Two-run/all-slot/native-edit checks pass.
Temporary buffs now show native icons, activation pulses and countdown bars on
the right, including Slipstream's sprint/waiting state. Natural edits and HUD
clarity during combat/other resolutions still need player testing.

Pilot controls restored 2026-10-13: **1/2/3** select weapons again. Titan number
keys still use added powers. The Colony Brute4 crash was reproduced with Turbo
Engine and Dash Reserve; Reserve now combines with the native dash cost without
conflicting settings. Native controls and dash checks pass; physical inputs,
embarking, replacement drops and full combat still need player testing.

Crash/stutter fixes installed 2026-10-13: friendly hunters keep hostile props out
of NPC path logic and spread expensive searches across frames. Repeated blocked
targets use 20/40/60-second backoff, released by movement or a clear native shot.
Routine permanent-profile saves now batch changes every 30 seconds; wave results
and explicit exits request prompt verified saves. A crash can lose roughly the
last 30 seconds of unsaved permanent progress, plus collection/write time.
Real combat, friendly routes and FPS improvement still need player testing.

Gameplay fixes installed 2026-10-13: Pilot wheel/F1-F3 now select every carried
gun, with native Anti-Titan classification kept in the weapon overrides. Save and
Abandon show waiting/failure dialogs and return to the main menu after verified
writes. Repeated progress writes transfer changed fields to reduce exit delays.
Real ground pickups, physical inputs and combat exits still need player testing.

Permanent credits now award immediately at one per actual Pilot, weapon or Titan
XP gained; Aegis/faction XP are excluded and local FD skips the old end payout.
Pilot menu refreshes retain the saved loadout instead of showing the old R-201
beside a spawned SMR. Slot selection, weapon swaps and first-run edits are saved.
Native coin/menu/save/restart checks pass; natural gameplay still needs player testing.

**Development alpha: 2026-10-12.** There are 39 coded augments and one
upgrade/augment collection per player across all nine Titan types. The
[shared-upgrade rework](../../docs/design/FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments)
is installed; focused checks and player testing are tracked in the TODO. Twenty waves are planned; Homestead and Black
Water Canal have five. Use **Save and leave game**, then **Resume previous run**
to keep the solo wave checkpoint. Same-session retries keep earlier-wave cash and
purchases, refund the failed wave's paid purchases, and remove failed-attempt earnings.
Monarch Encore restores half the
maximum shield amount without health healing or upgrade progression.

The [agreed next plan](../../docs/design/FD-Roguelike-Plan.md#next-development-plan-local-progression-resume-and-controls)
covers local progression/resume, weapon-wheel and Space-input fixes, and seven
new augments. The controls and seven augments are coded. Fresh native checks pass
for profile restart restoration, Aegis accounting, Titan resource snapshots,
friendly Titan and sentry reconstruction, and normal/extended/Encore Aftershock.
Checkpoint checks also pass for spent sentry shields, salvage drone lifetimes,
walls, flight phase, Pilot cooldown keys and remaining Stim/cloak/Phase Shift.
Local permanent progression and explicit solo saving are enabled. Resume spawns
a fresh Pilot with the current selected loadout, skips the intro and sets Titan
meter to zero. A combat save restarts the wave from its starting checkpoint; an
intermission save keeps current choices. Traps, decoys, other active effects and
LAN resume work are deferred. Native combat/intermission save, restart/resume,
failed-write, abandon/finish and replacement-confirmation checks pass. Full matches
and natural retries still need player testing.

## Play

Open **NorthstarLauncher.exe → Solo Frontier Defense**, choose a map and
difficulty, then **Start New Run**. Titan selection changes the next drop;
a living Titan keeps its kit.

- Added Titan powers: **1–9**, in acquisition order, without gaps; nine owned maximum.
- Added Pilot powers: **4/5**, alongside the normal tactical.
- Pilot weapons: **1/2/3**, mouse wheel or **F1/F2/F3**.
- Titan weapons: mouse wheel or **F1/F2/F3**. F1 replaces the loadout shortcut.
- Owned augments: **Tab**, with **Up/Down** scrolling.

Native checks passed for menu startup, friendly drops, borrowed powers and Barrage
recovery. Controls, visible animations, combat, retries, full matches and LAN still
need player testing. See [controls](#play), the
[augment catalog](../../docs/design/FD-Augment-Catalog.md) and [manual checks](../../docs/MANUAL_TEST.md).

## Install and develop

Requires Windows, your Titanfall 2 installation and Northstar 1.31.13. Tested game:
2.0.11.0. Source builds require Python 3.10+.

Read installation (historical document removed), contributing (historical document removed) and the
[documentation index](../../docs/README.md). Edit the live source in
`R2NorthstarSoloFD/mods`; `R2Northstar` links to that profile.
