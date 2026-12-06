# Tests

`Test-FDBetterKits.ps1 -Label FRESH_LABEL -Port 37024` checks every Better Titan
Kit on Homestead in one hidden disposable game (about 4 minutes). It builds real
Titans from native loadouts with each kit, checks weapon values, fires real
shells and pellets at pinned grunts and Titans, and runs the Assault Chip AI.
`-Only tone,bulwark` runs some sections (tone, alloys, bulwark, legion_ai, ronin,
phase, fuel, scorched, ion, monarch_ai, chip, enemy); `diag` adds a mod-loading
report. It does not prove feel, the HUD, melee with Bulwark up, LAN or full waves.

`Test-FDScorch.ps1 -Label FRESH_LABEL -Port 37025` checks Scorch on Homestead in
one hidden disposable game. It applies magazine ranks 0, 2 and 4 to the Thermite
Launcher, with and without the FD weapon upgrades, and checks shell counts and
shell-by-shell reload times. With the Scorch Evolution it checks the +5 second
bonus, that Firewall-path thermite burns to about 10.2 seconds and keeps hurting
a still grunt after the native end, and that a real gun bolt's thermite lasts
past 7 seconds. It does not prove the reload animation, Incendiary Trap fire,
Flame Core, LAN or feel.

`Test-FDHitch.ps1 -Label FRESH_LABEL -Port 37027` checks the crash and stutter
fixes on Homestead in one hidden disposable game. As a live Titan it drops
Execution Cover smoke (this used to throw in `smokescreen.nut`), checks that real
Titan weapons still have class `weaponx` for Recharging Smoke, runs a full profile
sync to the client, and times the old and new hex helpers on a 42 KB profile-sized
payload (old about 0.45 s, new about 0.03 s). It does not prove how smooth a real
match feels.

`Test-FDClearSight.ps1 -Label FRESH_LABEL -Port 37027` checks the Clear Sight
Mobility augment on Homestead in one hidden disposable game. It drops a real wave
sky smoke wall and a Cloak-Drone-style cloaked grunt. Without the augment a dash
leaves the wall and the grunt has no outline. With it, the grunt gets the sonar
outline inside 40 m, a dash inside the wall clears it, the outline ends after
leaving range or losing the augment and returns in range. The runner adds two
test-only helpers to its copy (`SpawnSmoke` as a global and a sky-wall list). It
keeps screenshots of the outline and the cleared wall. It does not prove real dash
input, AI sight through the cleared spot, sound, LAN or a real Cloak Drone.

`Test-FDCommand.ps1 -Balance -Label FRESH_LABEL -Port 37026` uses normal Start
and checks 500 once-only starting coins, 500-coin augments in both reward modes,
an actual purchase/payment ledger, and live ten-second/5%-per-second Shield
Recovery with no Titan health overflow. It retains evidence and removes its
temporary profile. See the [balance record](../docs/verification/FD-Balance-2026-11-08.md).

`Test-FDCommand.ps1 -Friendly -Label FRESH_LABEL -Map mp_homestead -Port 37026`
checks the friendly-unit repair and Wingman ordnance regression. Repeat with
`-Map mp_rise` and a fresh label for the other reported map. It uses temporary
copies, retains evidence and removes its profile. See
[scope, results and limits](../docs/verification/FD-Friendly-Repairs.md).
The battery checks include NPC pickup at 40/60/90/100% health, native Pilot carry,
full-inventory rejection, installation, recharge and saved ground-drop ownership.
Command checks require the three current-order labels and default bottom note
to be gone while selected buttons, Kit effects and focus help remain.
`-Nuclear` additionally checks player Titan pickup at 40/60/90/100% health and
actual discharge/impact fire-emitter cleanup after a native Supershot.

`Test-FDCommand.ps1 -UIOnly -Pointer -Label FRESH_LABEL -Port 37024` opens a
visible disposable game for actual mouse clicks. It waits for native click events
on Command chassis, Kit and Call In, then Augments, Upgrades and Armory. It also
checks blank unearned category text, native sidebar icons, earned buff text and
drone purchases at 0, 999 and 1,000 coins plus duplicate ownership. Only this
interactive mode uses a visible window. Omitting `-Pointer` runs the same
presentation/payment checks with direct handlers and does not prove pointer input.
The `-Fast` command/Pilot regression now checks Backup (`weapon3`), rejects a
primary firearm in Secondary and verifies migration of earlier wrong-slot guns
and mods. Use normal game access for native runners; a sandboxed startup can stall
before script loading. Results stay under the runner's existing report folder.

`Test-FDGruntDamage.ps1 -Label FRESH_LABEL -Port 37028` runs a dedicated native
server in a fresh test copy. It checks grunt damage against an NPC Titan, a
damageable prop and both layers of the Harvester on waves 1–5 across all five
difficulties. It also checks preparation, Harvester weapon rules, and Spectre,
invalid-attacker and friendly-Grunt controls. Run again with `-Insane` and a
fresh label to check full damage in a separate Insane match. The fixture uses a
controlled 2.5× playlist multiplier in its copy. Logs and status are saved under
`.fd-preparation/test-results/fd-grunt-damage-2026-11-13`. The runner removes its
test profile and stops only its own process. Practical balance needs a player test.

`Test-FDTestRun.ps1 -Label FRESH_LABEL -Port 37024` checks the registered
`fd_test_run` command from MainMenu in a fresh isolated profile with live developer
gates disabled. Use `-Entry fd-menu` for the Frontier Defense Expanded menu.
It checks wave 5, exactly 5,000 coins, cleared client intro effects and controls,
the opening reward claim, and the native Ready handler starting
combat with actual enemy spawns. It also checks all seven stock chassis welcome
aliases and mounts a friendly Ion through native rodeo to verify the sound is
sent to its rider. Audio stays enabled and played events are logged. The fresh
profile's Titanframework first-install notice is dismissed by the fixture before
waiting for normal reward updates. The runner also checks
normal-price purchases, in-match rejection, checkpoint write/restore, saved-run
replacement cancellation and a normal wave-1 Start afterward. It keeps logs under
`.fd-preparation/test-results/fd-test-run-2026-10-30` and removes its temporary copy.
Visible console input, natural combat/retries and full manual Resume remain player
checks; checkpoint restoration in this fixture is a component check. On 2026-12-06 the
"fresh start has no builds or rewards" check and the old reward-card menu claim were
retired, and the Air Control check was updated to 1.25x speed and 2.5x acceleration.

`Test-FDInfantry.ps1 -Mode progression -Label FRESH_LABEL -Port 37024`
checks actual 500+500+750 purchases, ten/twelve/twenty capacity, the Archer and
specialist unlocks, upgrade tooltip bounds, stale requests, a full wipeout and its
real upgraded resupply deadline, up to ten soldiers per casualty flight, disk saves,
remaining waits, Retry and older-squad migration. It also checks a restored
wipeout and an empty transport retry. The fixture shortens later waits after
checking their normal values. See the
[upgrade record](../docs/verification/FD-Infantry-Upgrades-2026-11-10.md).

`-Mode reinforcements` starts with a restored ten-rifleman squad. It checks
specialist delivery, the live Command Centre countdown, a real 40-second wipeout
wait, the ground fallback after two empty transports, wave transitions during
flight, Retry cleanup, restoration of pending slots and the 30-second max-rank
wait. Repeat with `-Map mp_rise` and a fresh label.
The same runner accepts the other supported Frontier Defense maps with `-Map`.

`-Mode upgrade-access` checks both paid infantry ranks before the first
landing, as a Titan and as a dead host. It also checks the native Tab
description labels for equipped, inactive and Pilot augments.

`-Mode retry-purchases` buys the squad from inside a Titan through Command Centre.
It checks ten passengers on one dropship and forces two Harvester losses to
check paid ownership, fees, old flight cleanup, paid upgrades and restored health.

`Test-FDArmy.ps1 -Mode command-kits -Label FRESH_LABEL` checks health, Core
gain, tether limits and the Arc Field particle and damage after 30 seconds.

`Test-FDArmy.ps1 -Mode infantry-defense -Map mp_homestead -Label FRESH_LABEL`
checks a defender moving toward a nearby enemy, native target rejection, distant
Attack goals, a forced unavailable defense post, and a soldier walking back to the Harvester. Repeat with
`-Map mp_rise` and a fresh label.

`-Mode delivery` uses an explicitly fully upgraded fixture for twenty-soldier
sequential delivery, 50/75 HP and old-health migration. `-Mode crash` adds ninety
seconds of Attack/Defend and native danger avoidance, real infantry hits and
no-cover checks, then Retry restoration. `-Mode combat` checks actual rifle hits
and a native frag projectile. `-Mode integration` covers the existing squad shop,
services, refund guards and disk checkpoints. See the
[crash record](../docs/verification/FD-Infantry-Crash-2026-11-10.md) and
[infantry upgrade record](../docs/verification/FD-Infantry-Upgrades-2026-11-10.md).
All modes use fresh copies, keep failure evidence and remove their test profiles,
stopping only their own verified game processes. Physical controls, full matches,
all-map navigation and LAN remain player checks. The broader `-Issues` fixture
accelerates casualty waits after checking their normal initial value; use
`-Mode progression` to observe a real timer.

`powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDProfilesNative.ps1 -GameRoot ROOT -Label FRESH_LABEL`
runs the actual game in a fresh temporary profile. It checks the first-choice
dialog, Normal/Fully Maxed creation, profile selection and deletion, recreation
after the last deletion, and visible FD controls. It then starts Master on
Homestead, leaves from Titan selection, checks that Resume still appears for the
saved run and deletes the active test profile. It also compares maxed XP with native APIs.
It keeps logs/status under
`.fd-preparation/test-results/fd-profiles-menu-2026-10-29`, removes its temporary
copy and stops only its own game process. The native process needs normal game
access outside a restricted sandbox. Add `-Pointer` to open a visible test window
and click through creation, cancellation, renaming, loading, deletion and
recreation. Use `-Width 1920 -Height 1080` for the full-HD layout. The runner only
sends clicks to its own window. Keyboard and controller input, full matches and
saved-run gameplay still need player checks.

`node tests/runners/test-fd-profiles.cjs` checks profile storage and dialog flow
without launching the game. It uses fresh copies and adapts selected production
Squirrel functions to JavaScript with native API mocks. It covers existing-save
adoption, fresh Normal/Maxed values, separate runs/finish markers, switch guards,
corrupt/failed writes, creation recovery, delete targets and reopening the
frontend after name entry. It hashes the
owner's live saves before/after and removes its temporary files. Evidence and
`menu-mock.html` are under `.fd-preparation/test-results/fd-profiles-2026-10-28`.
This is not a native compiler or gameplay check. Connected fresh-profile runners
now need a selected/created profile before they can export progression; do not
bypass the first-launch choice in production code to satisfy older fixtures.

`Test-FDNext.ps1 -Mode friendly-ride` uses normal disabled developer helpers and
a synthetic listen match. It checks client Pilot number/F-key routing and wheel
cycling through all three guns on foot, on a native friendly Titan ride and after
dismounting. It also checks native offhand locks, unrelated parenting, inventory,
ammo and attachment cleanup. Physical input, a moving ride and a second human's
Titan remain player checks.

`Test-FDNext.ps1 -Mode laser-jump` checks actual client jump input at fast,
normal and slow cadences, next-frame lift, fourth-jump rejection, landing reset,
horizontal momentum, fresh-press ordering and ownership. It also runs native and
borrowed Laser Shot checks with/without meter ranks and Core Conduit: gold adds
flat 50 points, normal borrowed remains multiplied, misses add nothing and
storage caps remain. Movement feel, wallrun transitions and audible jumpjet sound
remain player checks (the automated runner uses `-nosound`).

Release package: `Test-FDNext.ps1 -Mode normal-start -PackageZip PATH -GameRoot
ROOT -Label FRESH_LABEL` extracts the actual ZIP into a disposable profile,
injects component fixtures, then loads its mods through the native `packages/`
layout. Its final-wave convar is deliberately stale/enabled, while the new
compile-time gate stays false. It checks wave 1, normal cash, fresh ownership,
saving and shop components; it does not play a full match or test a mod manager.

The retired installer scripts and their fake-file regression tests were removed
on 2026-10-27. Player setup uses normal Northstar mod loading; historical results
remain under `.fd-preparation/test-results`.

Final-wave fixture modes explicitly enable `FDRL_FINAL_WAVE_TEST_ENABLED` only
inside their disposable copy. Live metadata defaults to 0 and the live gate is
false. Titan/Core test commands remain enabled at the owner's request.

Catalog checks now include every live blocked-purchase warning. A hidden,
unwrapped test label uses the actual footer font; the original long Borrowed
Flight warning is a negative control. `-MenuOnly -ComponentOnly` checks native glyph
widths. A non-component run requests a blocked-warning screenshot, which
must be produced and visually reviewed before claiming a rendered-frame pass.
The recent capture stalls are recorded in verification. A wrapped label's text
width only reports its box and is not a valid fit check.

The Afterburner augment was removed, along with its `-Mode afterburner` runner.
Old saves that own it still load; it has no effect. Use the existing
`-Mode ion-core` regression for Flight/Core ordering and independent dash locks.
Catalog model and component modes cover all 44 augments. Physical controls,
flight feel, natural retries/Resume, full matches and LAN remain player checks.

Tone/coins/Ready follow-up: use `Test-FDNext.ps1 -Mode combat-fixes
-EvolutionToneOnly` for failed held-Q presses, real primary/Reaper tagging,
normal expiry, six/eight rockets, new marks, target loss and simultaneous primary
fire. A longer volley moves and turns the Titan above 1,200 units/second while
checking native viewmodel position/rotation and the actual aiming direction. Capture normal
Tone, the gold pod and the moving pod. The fire animation follows actual server
launches instead of a separate estimated volley timer.

`-Mode economy` checks native payouts, client/shop balances at 5,001, 10,000,
65,536 and 16,777,217, actual bank commands above 5,000, retry rollback and verified
saving. `-Mode ready-waves` uses a controlled empty first wave to reach the real
next break. Both breaks wait 80 seconds, check no timer/duplicate rewards/free
wave-1 Titan and use actual native Ready commands to start combat. It captures
the native Ready HUD. This is a focused wave-flow test, not a full combat match.

Run `Test-FDResume.ps1 -ReadyGate` in the existing `write`, `read-combat` and
`read-intermission` order, with one shared synthetic `-Records` folder under
`.fd-preparation/testing`. It checks 10,001/70,101-coin saves in new processes,
80-second Resume pauses, stable claims/waves and waiting checkpoints. Keep the
records as local test evidence, then remove the temporary records folder.
Use `Test-FDPolish.ps1` for native victory and `-Defeat -PartialReport` for defeat,
save retry, Titan pages, holding results and Continue. Run these native game
checks sequentially; parallel report rechecks failed before entering a map.

The catalog presentation fixture now checks 38 normal and six gold reward
summaries, shorter equal-height cards, rerolls below the selection areas,
single-line metadata, removed Pilot/gold footers and the blank Pilot sidebar.
It checks Aegis fractional rounding, rank boundaries and max text, and captures
long normal/gold rewards plus the Pilot shop. Use `Test-FDCatalog.ps1 -MenuOnly
-DirectLaunch` at 1920x1080 and 1280x720 for actual frames and Aegis menu labels.
Review screenshots as well as assertions; physical selection remains a player check.
The connected menu-only path waits for the existing native Aegis summary suite
to acknowledge completion before quitting, so a UI pass cannot hide an unfinished
required server check. Its maximum-label fixture uses native max XP rather than
rank 20; all seven upgrades unlock before the maximum rank of 24.

`runners/Test-FDPolish.ps1` uses a fresh disposable profile. It checks native
PostGameMenu/FD panel assembly and all nine Titan selections, actual occupied Ion versus queued Tone XP, same-run Resume ledger,
post-summary extra Aegis payment, verified terminal save, report hold beyond the
native map timer, and Continue back to Solo setup. `-SeedSave PATH -Defeat`
also checks validated cached values during early sync and a test-only forced
verification failure before a successful Continue retry. It captures the report,
keeps save/log evidence, checks for native script errors, and removes its own
profile. `-Defeat` tests save-failure retry without needing a seed. `-UIOnly`
checks native menu/footer assembly only; it does not check a connected rank panel,
saving or gameplay. `-PartialReport` checks the older-save limitation footer.
It drives production functions; it is not a natural full five-wave run.

`Test-FDNext.ps1 -Mode combat-fixes` checks gold Tone's zero/partial-mark rejection,
first-rocket mark removal, fresh marks during missiles, committed target-loss
volleys and primary input after rockets begin. It counts valid missile entities
at creation because a rocket can collide before the next polling frame. The
Reaper check uses real native 40mm projectiles and normal 15-second mark expiry.
Legion checks 35-round blasts, low-ammo rejection, native damage/knockback and free
close-range Smart Core ammo from a 30-round magazine. Two real Cores start from
shotgun/long range, clear shotgun state and long-range icons, reject shotgun
toggles, and unlock the toggle and numbered borrowed powers after expiry.
It also checks the maximum fire-rate rank and
all normal/extended FD magazine ranks within the engine's 31-name mod limit.
`-EvolutionLegionOnly` focuses this mode on Legion. Pod asset probes
are separate from the actual cockpit/combat checks and do not prove gameplay.

`Test-FDNext.ps1 -Mode ion-core` keeps live development disabled in a fresh profile.
It transfers the player into Ion, uses actual client Core/dash/numbered Flight
input, checks ground/air dash charge use and burst speed,
Flight-before/after-Core order, blocked borrowed attacks, unchanged Core expiry,
Flight cancel/gravity/cooldown and post-Core dash. It also checks legacy Ion
reward migration, faster dash recharge, G and Tactical hover, and a single
toggle when G is also bound to Tactical. Bank
shots check one and two reflections, hits outside the original width, repeated full Core damage, shared range,
and cleanup from the Core button. It also checks windup cancellation and
Attack, Defend and a queued chassis change on a Titan restored from a checkpoint.
Review the brief hint and bounce screenshots separately. Physical controls,
aim feel, shields and LAN remain player checks.

`Test-FDNext.ps1 -Mode normal-start` uses the live disabled-development flag and
deliberately sets the old final-wave console setting to 1 in its disposable copy.
It checks wave 1, normal cash/fresh builds, ignored effect grants, enabled saving
and all seven native plus backgrounds matching their purchase hit areas. It
captures Upgrades and checks section hiding/return. Hover, physical controls and
natural matches remain player checks. Other modes enable developer helpers only
in their own disposable copies; final-wave/shop/click modes request wave skipping
explicitly. The live default remains 0.

`Test-FDNext.ps1 -Mode upgrade-clicks -Interactive` prepares a disposable match
with 5,000 coins and opens Upgrades. The fixture observes real pointer presses
and server state; it never calls the purchase callback or sends purchase commands.
Use actual Windows input to click each of the seven plus buttons once, then buy
four more fire-rate ranks and click its maxed area once. Test dragging a press
outside. F9 sets 199 coins after verifying exactly 3,000 were spent; click an
unaffordable plus. F10 checks exact ranks/cash, pointer coverage and squad ownership,
captures the final screen, then ends the test. Click screenshots and logs are kept.

```powershell
./tests/runners/Test-FDNext.ps1 -GameRoot 'D:\Games\Titanfall2' -Label upgrade-clicks -Mode upgrade-clicks -Interactive -Width 1280 -Height 720 -Port 37025
```

`-UpgradeClickBaseline` restores the old native click handlers, old hit rectangle
and old command forwarding only in the copy. One actual plus click should produce
a retained failed run with no payment/rank change. This is diagnostic evidence,
not a passing test. A startup/callback-only test cannot replace these pointer checks.

`Test-FDNext.ps1 -Mode shop-rework` checks final-two-wave gold bundles, exhausted
gold pools, low-pool rerolls, paired grants, category/key separation, purchase
guards, five fire-rate ranks on nine actual Titan guns, repeated stat updates,
old saves without the new rank, real menu navigation, fixed 4x3 bounds and
screenshots of all categories. It then uses the actual Save and Leave action
and verifies the disk record and manual Resume action in the frontend. Add
`-ReworkCombatExit` for a combat checkpoint; omit it for an intermission.

```powershell
./tests/runners/Test-FDNext.ps1 -GameRoot 'D:\Games\Titanfall2' -Label shop-720 -Mode shop-rework -Width 1280 -Height 720 -ReworkCombatExit -Port 37025
```

These are disposable profiles with synthetic records. Live saves are not copied
or changed. Screenshots require visual review; geometry assertions alone cannot
prove that text fits. The generator checks the engine's 31-name weapon-mod limit
and all reachable Legion/Monarch magazine increases after freeing modifier slots.

`Test-FDNext.ps1 -Mode evolutions` uses a fresh native match and test-only input
callbacks. It checks friendly/enemy NPC Legion firing and native null returns,
separate ownership, old records, checkpoint disk read/write,
Legion's real shotgun cadence/ammo and Power Shot return, all four base damage
values matching close-range Power Shot, native knockback on actual hits, Smart Core firing time,
native/borrowed Laser Shot grants, Scorch recovery limits, Tone primary input
during a complete rocket volley, missed-swing Arc Waves, real Phase Dash fire,
Flight Core collision clusters, nuclear ejection, Salvo settings and legacy
Ion reward and equipment migration. Child checks must finish;
script errors fail the runner even if a completion marker exists.

```powershell
./tests/runners/Test-FDNext.ps1 -GameRoot 'D:\Games\Titanfall2' -Label evolutions -Mode evolutions -Port 37024
```

`-EvolutionWorldOnly` runs ownership/checkpoint and world effects for focused
diagnosis. `-EvolutionLegionOnly` runs the NPC/ownership/checkpoint checks and
Legion's damage/knockback, firing, mode-return and Smart Core checks without
running the other Titan combat cases. Results stay under `.fd-preparation/test-results/fd-next-2026-10-18`.
The runner stops only its own process and removes its temporary source copy.
These controlled checks do not replace the evolution player checks in
[MANUAL_TEST.md](../docs/MANUAL_TEST.md#evolutions).
The Railgun case uses actual native bolts and critical-hit detection. A test-only
callback makes a real critical projectile lethal; it never inserts a critical flag.

`Test-FDNext.ps1 -Mode final-wave` enables the development flag and temporary
final-wave setting only in a fresh copied profile. It checks the selected map's
last wave, exactly 5,000 run coins, fresh ownership, the unused-retry XP bonus and saving,
the opening shop, a normal-price purchase, valid checkpoints and Resume keeping
spent coins while the test setting remains on. Other component modes use wave 1;
the normal-start mode also verifies that a stale enabled setting is ignored.

```powershell
./tests/runners/Test-FDNext.ps1 -GameRoot 'D:\Games\Titanfall2' -Label final-wave -Mode final-wave -Port 37027
```

`Test-FDNext.ps1 -Mode economy` checks the native between-wave payout in a fresh
Solo match. It verifies 1â€“4-human payout calculations and custom-base rounding,
NPC exclusion, real solo base/achievement payments, unchanged ordinary/combat cash
and prices, the 5,000 cap, failed-attempt bank rollback and verified checkpoint
cash without a second payment. It does not simulate real multi-human LAN joins.

```powershell
./tests/runners/Test-FDNext.ps1 -GameRoot 'D:\Games\Titanfall2' -Label wave-payout -Mode economy -Port 37027
```

The Arc Trap Resume regression uses three fresh native processes and synthetic
save records. It checks temporary launchers with empty/occupied equipment slots,
reuse of a carried Arc Trap with spent ammo, failure cleanup, matching carried/
deployed IDs, multiple deployed traps, repeated JSON restoration and mixed carried
inventory. Saving stays enabled and live saves are not copied into the fixture.
Read stages move the synthetic carried Arc Trap to the top of its saved inventory
before launch, so world restoration runs with that weapon already equipped.

```powershell
./tests/runners/Test-FDResume.ps1 -GameRoot 'D:\Games\Titanfall2' -Label arc-write -Stage write -Records '.fd-preparation/testing/arc-records' -ArcTrapCheckpoint -Port 37027
./tests/runners/Test-FDResume.ps1 -GameRoot 'D:\Games\Titanfall2' -Label arc-combat -Stage read-combat -Records '.fd-preparation/testing/arc-records' -ArcTrapCheckpoint -Port 37027
./tests/runners/Test-FDResume.ps1 -GameRoot 'D:\Games\Titanfall2' -Label arc-intermission -Stage read-intermission -Records '.fd-preparation/testing/arc-records' -ArcTrapCheckpoint -Port 37027
```

Add `-ArcTrapBaseline` to the write stage only to reproduce the old duplicate-slot
give in the disposable copy. It must fail with the reported native error; that is
diagnostic evidence, never a passing acceptance run. Remove the test Records
folder after collecting evidence. Physical input, natural retries and full matches
remain player checks.

The 2026-10-21 augment revision has 38 current IDs. Use fresh labels:

```powershell
./tests/runners/Test-FDCatalog.ps1 -GameRoot 'D:\Games\Titanfall2' -Label augments-model -ModelOnly -Port 37021
./tests/runners/Test-FDCatalog.ps1 -GameRoot 'D:\Games\Titanfall2' -Label augments-menu -MenuOnly -ComponentOnly -Port 37022
./tests/runners/Test-FDAugments.ps1 -GameRoot 'D:\Games\Titanfall2' -Label augments-native -NoUI
./tests/runners/Test-FDSharedUpgrades.ps1 -GameRoot 'D:\Games\Titanfall2' -Label augments-player -Listen -NextOnly -AugmentRevision -Port 37023
```

The catalog model checks removed-ID save/card compatibility, inactive builds,
Titanless migration to Pilot, acquisition in either order with a combo/Battery
Raider, duplicate combo rejection, old actual-price refunds and earlier ownership
surviving retry. It also checks 70% Combat Strafe on nine chassis at base/max Aegis
and with/without the mobility kit, retaining ammo and fire rate.
The native augment fixture checks Last Stand's first-doom shield refill,
deduplication, 30% ordinary shield/HP protection, multiplicative Defense and native
doom drain bypass. Native Archon/Brute4 NPCs auto-eject/die; those checks confirm no
resurrection, and their player doom behavior remains manual. The old direct Repair
helper probe is retained, but Field Repair no longer runs from wall creation.
Menu component checks cover all 38 cards/text/categories without graphics-frame
verification. `-AugmentRevision` runs the existing player mobility/Conduit/Core
fixture after the real Solo launch, separately from the legacy menu-navigation
fixture. It skips unrelated permanent-profile probes; live saving stays enabled.
Physical controls, balance, natural retry/Resume, full matches and LAN need players.

The 2026-10-19 revision extends `Test-FDCatalog.ps1`. `-ModelOnly` writes and
reads a checkpoint containing both old 750/300 and new 500/200 payments, then
checks actual-paid refunds, repeated-refund protection and unchanged source
records. Normal/testing modes must both report 500/200. The full native run also
checks real purchases across five rows, exact 199/200 and 499/500 affordability,
five-point caps, duplicate purchases and paid ledger amounts. The menu fixture
checks every 500-coin card, 200-coin point text/buttons and the unchanged 1,000-coin
squad boundary. Equipment setup waits for the real first-wave freeze after the
reward claim, then constructs its controlled retry case. A child failure must
block the server pass. The runner waits for the complete 38-card presentation,
including screenshots of the new missile card, before accepting the UI result.
Keep failures/timeouts as failures; a model pass does not prove physical input,
combat retries or full matches.

```powershell
./tests/runners/Test-FDCatalog.ps1 -GameRoot 'D:\Games\Titanfall2' -Label prices-model -ModelOnly -Port 37024
./tests/runners/Test-FDCatalog.ps1 -GameRoot 'D:\Games\Titanfall2' -Label prices-native -Interactive -Port 37024
```

`Test-FDNext.ps1` checks fresh copied profiles in `aegis`, `paused-exit`, `drone`,
`squad`, `legion`, `balance`, `missile-volley`, `monarch-missiles`, `monarch-rearm` or `ability-hud` mode.
Every mode except `normal-start` answers the fresh profile's first-launch choice. The `ability-hud` mode checks
native compact icon rows, text/icon bounds, nine acquisition-order keys without gaps,
Pilot/Titan/empty states, cooldowns, held shields, missile capacity and scoreboard
hiding. It captures the actual HUD. Run at 1920x1080 and 1280x720; physical combat
clarity and controls remain player checks. `missile-volley` checks the borrowed
Expedition missiles through the real power key on Tone with three guns: a tap
fires one rocket, twelve locks fire twelve, partial locks, a target destroyed
after the third shot (all rockets still launch), one lock on a Mortar Spectre or
rocket drone, two Titans sharing locks, a partly empty pool and primary fire while
painting. It checks guns, ammo, native ordnance and carrier cleanup.
`monarch-missiles` uses real client input on Monarch: ordnance press/release,
`+attack`, Siphon (`+offhand1`) and melee. At 12 and 18 rockets it checks a tap,
full and partial locks, a half-empty pool, a lost target, XO-16 fire and Siphon
while painting, and melee cancelling without spending rockets. At 12 it also
checks two Titans, one lock on infantry and the two-second refill delay. It counts
actual new projectiles and checks that the XO-16 stays in hand. While painting two
Titans it prints the pod's animations and muzzle position and saves a
`missile-paint` screenshot of the pod, rocket count and lock rings. Last, it drains
Energy Siphon with a cooldown rank and Energy Transfer and checks that it refills,
then adds Superior Chassis and saves `health-before`/`health-after` screenshots of the
cockpit health bar segments.
`monarch-rearm` also checks the six-Core path: no Monarch trial, card or Siphon mark,
a valid checkpoint, Core 4 Siphon area and Smoke with real Siphon input
(slow, ally shields, no Smoke charge spent), timed native Energy Thief executions
before and after Core 5, and all nine upgrades at Core 6. The runner checks the
client log for each Core 4-6 popup exactly once with its approved text. It adds a test-only
execution entry to the copied synced-melee script.
`monarch-rearm` checks the Expedition missile values (12/18 rockets, 30s + 2s,
0.25s locks, 2000 range, 120 radius) and the removed 80%
`fd_balance` cut, with Ion's FD boosts kept. It fires five real Upgrade Cores and a
real Encore, which does not count. It presses real Rearm before Core 5 (native refill
only) and after it: shields, Siphon and on-cooldown Arc Wave, Fire Wall, Flight and
Particle Wall are ready. A held shield, a flight in progress, a standing wall, Smoke
charges and Pilot powers stay unchanged. It also checks the Core counter in old
saves, Retry, Titan destruction and checkpoints.
The native model also checks nine-owned-power guards, compatible key compression,
retry gap closure and preservation of older over-cap ownership. The model also
checks the 12/18 missile pools, refill timing, the volley spread order, that an
Auto-Titan Monarch keeps the native weapon and that the borrowed carrier cannot
fire through input. Balance runs the `missile-volley` cases above. Its old Monarch
Core section was retired on 2026-12-06; use `monarch-rearm` for Monarch Cores. The disposable fixture
removes incidental friendly Titan attackers. Its targets stay damageable.
The later tier-3 grant starts with a partly recharged Rocket Salvo; its ammo fraction
must become the locking weapon's charge debt. Salvo's windup charge flag alone is
not its cooldown resource. `-Interactive` gives the disposable test a visible window for
inspection; default helper runs remain hidden. The Aegis mode calls the real private native match-summary
function across five difficulties, wins/losses, milestones, retries, boosts,
composition and 1/5/20-wave counts; `-DoubleXP` changes only the copied playlist.
It tests real effective health/shield damage, nine chassis, overkill, Auto-Titans,
fractions, unowned-friendly exclusion and loaded rank thresholds. The paused-exit
mode injects permanent-profile write failures, tests exit barriers and real
Abandon, checks disk XP/hidden Resume, and requires an existing-run sentinel to
remain byte-for-byte unchanged.

Drone mode tests actual rooftop flight, native rockets, buyer/source damage credit,
shield absorption/flanking and target changes. Squad mode checks the native
Upgrades row and production purchase callback/response, affordability, duplicates,
partial/wiped squads, health-only repairs, once-per-new-wave full restoration,
native use dispatch, retry refund/restoration and cleanup.
Callback tests do not prove physical E/mouse/controller input. Balance, other maps,
natural matches and LAN need players. Results stay under
`.fd-preparation/test-results/fd-next-2026-10-18`; only test-owned processes and
their copied profiles are removed.

Manual saving and Resume are enabled in the installed source from 2026-10-19.
`Test-FDResume.ps1 -AegisAudit -SquadCheckpoint -ReviewFixes` checks failed
permanent writes, newer fractional Aegis, old Monarch fields, native menu/exit
barriers and real Mortar Hunter bodies across `write`, `read-combat` and
`read-intermission`. Use one fresh testing Records folder for all three stages,
then remove it. Combat restores the wave-start squad; intermission preserves
partial count/health and ownership. Same-wave callbacks cannot add another
restoration; the next new wave restores four full-health drones once. The
`paused-exit` regression disables saving only inside its disposable copy.
Live run saves are never copied into these fixtures. Keep native instances serial
to avoid foreground/startup interference.

`legion` mode checks seven borrowed attacks/shields while idle, spinning and
firing the native minigun. `-LegionTransitions` uses the normal client number-key
command path during early spin/firing transitions and native Gun Shield. Shield
setup uses the real native callback after the prior effect ends, without forcing
ammo to race client recharge. Its actual active state must be verified. This does
not prove physical offhand-key input. Core rules stay intact.
These checks do not prove an intermittent player report fixed.

`Test-FDStatus.ps1 -DroneRepair` also captures the native screen repair hint for
a damaged partial squad and dispatches use input to restore it. Close temporary
reward popups while taking HUD captures; source checks alone do not establish
tooltip layering. Review the actual Pilot/Titan images.

```powershell
./tests/runners/Test-FDNext.ps1 -GameRoot 'D:\Games\Titanfall2' -Label next-check -Mode squad -Port 37024
```

`Test-FDStatus.ps1` uses a fresh copied profile including EntityStatus. It checks
fractional Aegis records for nine types, every native rank boundary/max rank,
native menu labels/live updates. Before launch it checks removal of the Aegis HUD
resource and HUD-only script work; Pilot/Titan screenshots support visual review.
It checks top-right placement, old-default migration, custom positions, scaling,
immediate On/Off and menu/scoreboard hiding in Pilot and real Titan views,
including the Titan default's offset from the native health bar/aiming reticle.
It checks three NPC-only rows against
damaged server resources, a destroyed slot and its real 30-second replacement.
Screenshots/logs stay under `.fd-preparation/test-results/fd-status-2026-10-17`;
temporary profiles and the test's own process are removed. Player combat and LAN
checks remain required.
Only the copied reward script exposes a test helper that uses the normal Back
handler before HUD inspection, so an unrelated free-reward popup does not obscure
the replacement check. Final Pilot/Titan frames show Teammates with space for
native notifications and active buffs. Physical input, remembered settings after
restart and natural combat overlap still need player checks.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDStatus.ps1 -GameRoot 'D:\Games\Titanfall2' -Label status-check -Port 37022 -Width 1920 -Height 1080
```

`Test-FDArmoryHeader.ps1` launches a fresh copied profile through the real Frontier Defense Expanded
frontend and Homestead intro. It checks the native Armory's Upgrades/Augments
visibility, hidden caption overlays, control bounds and zero/four-digit balances.
It checks native focus, calls the registered production click handlers, waits for
the actual server shop response and returns through ARMORY from both sections.
Custom headings and the coin number must fit without overlap. Screenshots cover
all three sections. The fixture acknowledges native first-visit tutorial bits
only in its disposable profile, so the tutorial cannot steal focus mid-check.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDArmoryHeader.ps1 -GameRoot 'D:\Games\Titanfall2' -Label armory-header-check -Width 1280 -Height 720
```

Use a fresh label for each run. Results stay under
`.fd-preparation/test-results/fd-armory-header-2026-10-17`. The runner removes its
own profile and process; it does not change the live profile. A native focus and
callback pass does not prove physical mouse/keyboard/controller input. Tutorial
dismissal, real purchases and Team Reserve transfers remain player checks.

Standard runs report `inputMode=callback-only`. They force focus and call handlers;
they do not verify mouse targeting. With `-PointerInput`, the user authorizes a
visible interactive copy. The fixture waits for real native click events in this
order: Upgrades, ARMORY, Augments, ARMORY. It does not force focus or call the
handlers in that mode. Actual mouse events, focus, lock state and native click
events are retained. Missing input is a failure, never a callback fallback.
Review the actual RUI captions in its screenshots; hidden guide Labels report
zero rendered glyph width. The checks also require the native 288x40 button
ratio and vertical centering, which prevent stretched captions. Keyboard/controller
and purchases remain player checks.

`Test-FDStandalonePackage.ps1 -GameRoot . -Package .fd-preparation\releases\FD-Expanded-0.1.1.zip -Label FRESH_LABEL`
checks a release ZIP from `tools/package_standalone.py`. It extracts the ZIP into a
fresh test folder, checks every file hash in `fd-package.json` and the `.bat` launcher,
then starts the package profile hidden. A test-only probe mod (added after the file
check) waits for the native main menu and flushes the buffered log. It passes when every
mod in `fd-package.json` loads once, key UI callbacks run, no script errors appear and the main menu opens.
Results stay under `.fd-preparation/test-results/fd-standalone-2026-11-25`; the runner
removes its copy and stops only its own process. Matches, LAN and joining remain player checks.

`Test-FDSoloShell.ps1` checks the standalone Frontier Defense Expanded menu without connecting to
a server. It copies the live mods into a fresh profile and captures the real UI
click callbacks only in that copy. It checks all native expandable rows, menu
bounds, 12 map/five difficulty selections and preview text, the three settings
menus and return, conditional Resume/focus and launch cancel.
The Resume presentation check uses temporary UI state and does not write a run
save. It captures the expanded rows and Resume state for rendered review.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloShell.ps1 -GameRoot 'D:\Games\Titanfall2' -Label shell-check -Width 1920 -Height 1080
```

Repeat at 1280x720 and 1280x800. Logs, screenshots and actual viewport sizes stay
under `.fd-preparation/test-results/fd-solo-shell-2026-10-16`; the runner removes
its disposable profile and stops only its own process. Physical input and
Start/Resume in a real match remain player checks. Customize and its experimental
local menu-scene route were removed on 2026-10-17. The obsolete `-NativeMenus`
scenario and fixture are removed. The shell now checks Match Setup and Settings
only. Existing native loadout-saving checks open the native menus directly in
their connected FD test, without Solo setup routing. Retained experiment logs
are historical evidence, not a passing Start transition.

`Test-FDLoadoutSaving.ps1` checks native loadout edits in a fresh copied profile.
It reads only permanent-profile seed records from the live profile, never run
saves. `write` changes all seven native Titan kits, Archon/Brute4 kits, ten Pilot
slot names, a weapon and both selected slots through the real UI/server paths.
It postpones the statistics timer and requires verified disk updates within 15
seconds. It also checks native acceptance and invalid-kit rejection. On success,
the runner stops only its own process without Save/Leave and keeps its records
under testing for `read`, which checks a fresh process, frontend menus, server
loadouts and an actual Titan. `-BeforeFix` disables only the new hooks/cache guard
in the copied scripts for comparison. `-FailFirstWrite` injects one failed profile
head write after import and allows 65 seconds for retry/full-record recovery.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDLoadoutSaving.ps1 -GameRoot 'D:\Games\Titanfall2' -Label loadout-write -Stage write -Records .fd-preparation/testing/fd-loadouts/new-records
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDLoadoutSaving.ps1 -GameRoot 'D:\Games\Titanfall2' -Label loadout-read -Stage read -Records .fd-preparation/testing/fd-loadouts/new-records
```

Keep result logs/status files, then remove the test-only records after all restart
stages. Failures/timeouts remain failures. Natural crash recovery and physical
menu input remain player checks.

`Test-FDCatalog.ps1 -MenuOnly` also checks the enlarged responsive shop and
three-card reward menu. It reveals all 38 entries inside the native pane, checks
wheel/drag limits and overflow visibility, category/tab/refresh position and
cancellation of a pending mouse purchase on scroll. Screenshots include the top,
middle and bottom of the shop and long reward descriptions. Rendered review must
confirm clipping: RUI art ignores its VGUI parent's clip rectangle, so the live
shop uses native ImagePanel fills/borders and gates the RUI icons at the edges.
Use 1920x1080, 1280x720 and 1280x800 when changing this layout. The status records
the actual native viewport too; the engine may clamp a requested window size.
Menu-only tests
quit their own process after flushing their completion marker.

`Test-FDCatalog.ps1 -MenuOnly -DirectLaunch` waits for a real native player to
finish the intro, then checks all 38 reward descriptions against shop text and
882 Aegis lock/rank/detail states across nine Titans. It captures shop, reward and
locked/earned Brute4 screenshots under the catalog results folder. Only the test
copy isolates synthetic UI packets from ordinary server repaint packets.
The same run calls the actual FD summary function for 60 combinations of difficulty,
win/failure, halfway progress, remaining retries and XP boost. It also checks
duplicate payouts, fractional contribution credit and retained failed-attempt XP.
Both UI and XP completion markers are required. The runner removes its own profile
and moves only its named screenshots into the results folder.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDCatalog.ps1 -GameRoot 'D:\Games\Titanfall2' -Label presentation-check -MenuOnly -DirectLaunch -Port 37024 -Width 1280 -Height 720
```

The Titan AI fixture checks three different names from the player's list,
stable slot names, JSON restoration, old nameless records, invalid names and native
`SetTitle`. Real replacements, natural retries and full matches remain player checks.

The normal `Test-FDResume.ps1` stages now check the native Resume row's visibility,
its position below Start, and menu bounds. Write invokes the row's
production click handler with no save; read stages invoke it with copied records,
require the confirmation dialog, then resume and verify the restored match.
Physical mouse/controller input remains a player check.

`Test-FDResume.ps1 -ReviewFixes` adds the six-finding review regression to all
three normal fresh-process stages. Write checks native profile field types,
integer Monarch snapshots/legacy acceptance, real Pilot passive replacement,
failed frontend writes/cache protection/retry and edits made during a write.
Every stage corrupts only its current test profile's XP field type and requires
backup recovery and verified repair. Read-combat rewrites only copied run records
to legacy float zero, then checks a real Monarch Auto-Titan, null death data and
normal death reset. Use fresh labels and the same new testing-only Records path.
The mortar runner now also exercises both production offset loops with five
actual squad members. Full player combat remains manual.

`tools/generate_profile_schema.py` regenerates native field-type patterns without
changing the saved field order. Check repeatability and run the native full-field
comparison after changing the persistence definition or profile path list.

`Test-FDTitanAI.ps1 -Map mp_angel_city -MortarWeapons` exercises the production
Mortar Spectre siege controller with occupied spare slots. Five swaps must keep
the primary-slot mortar, spare guns and original Mastiff/mods on interruption.
It also fires through the native Archer callback/mortar missile controller and
checks that the ordinary Archer remains Anti-Titan. Natural mortar combat and
damage remain player checks. The controller is exposed only in the fresh test
copy; the runner allows native quit to finish and retries brief DLL cleanup locks.

`Test-FDResume.ps1 -ProgressionMenus` adds native checks for immediate permanent
credits and the SMR Pilot menu correction. Use the normal write, read-combat and
read-intermission stages with a fresh shared `-Records` directory. It checks
first-boot edits, actual XP increments/custom Titan/caps/exclusions, duplicate
match-end suppression, verified credits, frontend refreshes, standalone swaps,
real Pilot slot callbacks and restart menu state. Temporary copies are removed.

`fixtures/` contains native Squirrel checks; `runners/` contains PowerShell runners
using `-GameRoot`. They copy the installed profile, disable plugins and stop only
test-owned processes. Use a new label and free ports for each run. Profiles/results
go under `.fd-preparation/testing` and `.fd-preparation/test-results`.

`Test-FDSharedUpgrades.ps1 -Listen -NextOnly -SlipstreamProbe` measures Brute4
sprint velocity after actual native dashes, refresh/expiry, all five paid sprint
ranks, combined sprint, walking and preservation of another native speed effect.
Only the temporary copy suppresses reward popup transfers and NPC collision during
velocity samples; long runs reset position inside a traced full-height corridor
while retaining velocity.

`-Listen -NextOnly -LoadoutProbe` independently traces frontend, connected and
second-run Pilot caches against native persistence without waiting for combat.
The loadout probe seeds only a read-only copy of the live permanent profile into
the test copy; it does not copy run saves or change live saves. The trace is
diagnostic, so a completed trace is not a claim that the Pilot menu bug is fixed.
`-SlipstreamBaseline` compares the working movement path at 20% only in the
temporary copy. It does not recreate the old inactive modifier bug.
`-PilotMenuFix` turns the two-run trace into automatic restoration/all-slot/open-
menu checks and a connected edit regression; no late refresh may rescue a failed
cache. No Save/Leave action is used.

`-Listen -NextOnly -BuffHUD` exercises real Pilot timers, Titan trigger state,
refresh/expiry, Core cancellation, death and native HUD visibility. It captures a
named JPEG from its own client for visual review. Borrowed Flight/Wall and Tab
visibility checks extend this fixture. Natural combat and other resolutions remain
player checks.

Startup/native checks do not prove physical controls, visible animations, real
executions, full matches, retries or LAN. Use [manual checks](../docs/MANUAL_TEST.md).
Require completion markers, reject SERVER/CLIENT errors and retain failed runs as
failures. Dedicated fixtures exit gracefully to flush logs. Use explicit failures;
release `Assert` may be omitted.

`Test-FDSharedUpgrades.ps1 -Listen -NextOnly -DashReserve -PilotControls` checks
the reported Brute4/Turbo Engine/Reserve crash in a fresh copy, then all nine
Titan settings with/without the mobility kit. It checks one extra capacity,
charged-amount preservation, refresh/removal, health/shields and null-damage
soul cleanup. The client invokes the production input handlers for Pilot 1â€“3,
F1â€“F3, both wheel directions/MGL, Pilot 4/5 and Titan 1â€“9 routing
and release order. It records and forwards real ability commands. It does not
exercise Save/Leave. Physical keyboard events and full combat remain manual.

## Source and packaging checks

No game needed. Pinned archives plus live overrides must reproduce normalized
installed source hashes.

```powershell
py -3 tools/verify_source.py
py -3 tools/build_profile.py --archives 'C:\Downloads\fd-dependencies'
```

## Shared-upgrade regression

Use a fresh label and free port. The dedicated mode checks shared state, all nine
native chassis assets, capacities, cooldown rates, Monarch upgrades and Titanless.
The listen mode uses the real Solo menu, live server purchases, meter/damage/Core
callbacks, native card/shop controls and native announcement completion/interruption.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSharedUpgrades.ps1 -GameRoot 'D:\Games\Titanfall2' -Label shared-assets-01
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSharedUpgrades.ps1 -GameRoot 'D:\Games\Titanfall2' -Label shared-hard-01 -Listen -Playlist fd_hard -Port 37018
```

Repeat listen mode with `fd_easy`, `fd_normal`, `fd_hard`, `fd_master` and
`fd_insane`. It rejects missing completion markers and native script/startup errors,
keeps status/log evidence and removes its test profile. Synthetic damage checks
cover the callback routes; actual attacks/animations still need player tests.
The native speed API does not expose stance speeds, so sprint/walk/dash measurement
stays manual. Three card rerolls use opening/revision/ID tokens and separate targets.

The listen fixture also checks failed-attempt cash removal, retained purchases/
cash rewards, repeated failures, native cash credit, bank bookkeeping,
disconnected state and permanent cleared-wave earnings. It uses the real Monarch
Upgrade Core attack callback at paid levels 1/4/10 and the cap, then checks Encore's
half-shield restoration, unchanged health/progression/seed, retained charge,
no chain and independent Second Wind. Both completion markers are required.
Natural wave failures, bank UI use and two-human reconnect remain player checks.

Current 2026-10-12 evidence is local under
`.fd-preparation/test-results/fd-shared-upgrades-2026-10-12`.

## Progression and checkpoint development checks

`Test-FDSharedUpgrades.ps1` also supports these isolated development options:

| Option | Coverage |
| --- | --- |
| `-NextOnly` | Seven additions and native reward/weapon control checks on a real player. |
| `-Listen -Progression` | Verify permanent profiles in the test copy; first-boot defaults, profile transport and nine-chassis Aegis thresholds. |
| `-ProfileRoundTrip write/read -ProfileRecords <path>` | Preserve verified profile records beneath `.fd-preparation/testing`, then copy them into a separate fresh test profile for restart restoration. Requires `-Listen -Progression`; write precedes read. |
| `-CheckpointProbe` | Snapshot validation, spent resources, friendly Titans, sentry shields, saved drone lifetimes (restore only; the fixture spawns the drones), walls/Field Repair, flight phase, Pilot cooldown keys, Stim, cloak and Phase Shift expiry. Requires `-Listen -NextOnly`. |

The runner checks explicit completion markers and script errors. Progression tests
take longer because profile transport is paced to the engine's reliable-message
limit. Use a fresh label for every attempt. These component checks do not prove full-wave resume. The checkpoint probe requires both snapshot and
effect completion markers. Deployed traps, decoys, other active controllers,
inventory and match-lifecycle reconstruction still need work.

The `barrage-player` fixture additionally checks no activation Aftershock and one
pulse at each natural normal, extended and Encore ending, with Core Guard expired.

## Native checks

Use a compatible installed FD profile:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-menu-01 -Menu
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-difficulty-01 -DifficultySweep
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-sweep-01 -Sweep
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-playing-01 -Playing
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-titan-switch-01 -TitanSwitch
```

| Solo runner option | Coverage |
| --- | --- |
| `-Menu` | Map artwork/names/bounds, reward Back/reopen and duplicate submissions. |
| `-DifficultySweep` | All five Homestead difficulties through production Start. |
| `-Sweep` | Map/difficulty initialization only. |
| `-Playing` | Living pilot/Harvester and three landed friendlies. |
| `-SpawnSweep` | Playing/landed-friendly checks on all 12 maps at Regular. |
| `-TitanSwitch` | Real loadout handlers in fresh Hard Homestead: seven actual drops, native/custom/rapid changes, focus-only preview, meter refresh, unchanged Auto-Titan kit and retained cash/shared upgrades. Test wrappers exist only in the copy. |

Other runners cover UI, Pilot rodeo, paused saving, selection and friendly AI.
Review live source before copying. Older specialized fixtures have been adapted
to shared ranks and 200%/400% storage. The paused-saving/selection test and full
three-gun Barrage test were rerun for this rework. Other specialized phases are
retained; they are not new gameplay passes. Use the shared runner above for the
current rework acceptance checks. The default augment checks also cover the legacy repair helper, Second Wind,
Shield Gate, retired Thrusters and Last Stand on native doom:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDAugments.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-augment-balance-01 -NoUI
```

`Test-FDAugments.ps1` no longer compiles the old SERVER-VM UI stub (reward-card claims and Tab/Item shop rows); the native UI and Catalog runners cover the real menus. `-NoUI` is still accepted and changes nothing. `-Phase expansion-attacks` checks Core storage, spending, duration, Encore, the Overdrive ramp and Extended Operation time on all nine Titans.

## Expansion phases

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDAugments.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-augment-attacks-01 -Phase expansion-attacks
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDAugments.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-augment-player-01 -Phase expansion-player -Client -DirectClientMap -NoUI
```

| Phase | Coverage |
| --- | --- |
| `expansion-attacks` | Native Siphon/Arc Wave/Fire Wall/Laser Shot/Cluster on all nine types; actual charge/caps, duration/spending, Encore and Core-only damage. |
| `expansion-player` | Private listen ports 37017/37019; Pilot actions, Tether/Tripwire, Heat/Vortex, Phase Dash, backups, execution battery deduplication and disembark inventory restoration. Requires its own player marker. |
| `barrage-stats` with `-NoUI` | Brute primary/Leadwall/active launcher survive periodic shared-magazine/curse modifiers. Does not activate/fire Core. `-ServerSource` overlays proposed source only in the disposable copy. |
| `barrage-player` with `-Client -DirectClientMap -NoUI` | Real Brute player: fire/end normal, scaled and Encore Barrage; borrowed-shield cleanup, interrupted Fire Wall, Core cast blocking, launcher mods, exact guns/offhands and three-gun disembark. Native callback counts firing; own completion marker required. |

`-BarrageGuns 1/2/3` covers native-only, one-backup and full inventories. After each
Core, require server/client main-gun readiness, actual gun/grenade callbacks and
working borrowed Heat Shield. Check offhand-disable stack/Core guard; wait for
native deployment/grenade animations. Wait for Playing and Pilot intro before
synthetic Brute transfer. Client phases allow extra map-loading time.

The player phase also checks borrowed models/sequences, shield spheres, primary
guards, charge-controller advancement, single Fire Wall cast/early release,
Siphon/Laser/Arc/Cluster fire controllers, Pulse Blade toss, original damage IDs
and exact weapon restoration. A separate client animation marker is required;
this does not prove visible playback.

`-PlayerTitan scorch` tests native/borrowed duplicates; default Tone. Seven native
types are supported (`vanguard` = Monarch). Keep existing XO-16/Leadwall without
expecting duplicate backups. `-ClientPort` selects another free private port.

## Single-map regression

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-wargames-regular-01 -Playing -Map mp_wargames -Playlist fd_normal
```

All runners pass PowerShell parsing. The 2026-10-12 shared regression evidence is
recorded separately from older repository preparation. Mouse/controller use, embarked switching, visible
animation and Barrage death/ejection/disembark remain player checks.

## Complete local save/leave/restart/resume

`Test-FDResume.ps1` uses the real Solo Start/Resume/Save-and-leave functions. Run
three fresh processes in order, sharing only verified records inside the testing
directory. Every stage requires explicit gameplay and frontend completion markers.
Failed stages retain logs and are never counted as passes.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDResume.ps1 -GameRoot 'D:\Games\Titanfall2' -Label resume-write-01 -Stage write -Records .fd-preparation/testing/fd-resume/records
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDResume.ps1 -GameRoot 'D:\Games\Titanfall2' -Label resume-combat-01 -Stage read-combat -Records .fd-preparation/testing/fd-resume/records
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDResume.ps1 -GameRoot 'D:\Games\Titanfall2' -Label resume-intermission-01 -Stage read-intermission -Records .fd-preparation/testing/fd-resume/records
```

The write stage enters real combat, captures its starting state, changes money,
upgrades and permanent XP, then injects a failed run-head commit. It requires the
player to stay connected with the previous valid checkpoint. It then saves/leaves
with a dead Pilot and living Auto-Titan. The saved run excludes both. A newer
selected Pilot weapon and earned XP remain in the permanent profile.
It also checks MGL weapon type, F1/F2/F3, wheel access to every Pilot gun in both
directions, exact borrowed-carrier gun/ammo return and verified profile-delta
reconstruction with stale-base rejection. Successful exits must stay on MainMenu.
The second process resumes and checks fresh Pilot/zero meter, retained permanent
XP, wave/retries/money/bank/upgrades/offers/rewards/purchased equipment/world,
including deployed sentry ownership, spent health/shields and kill count.
It calls the cleared-wave handler to prepare and save an intermission checkpoint.
The third process resumes that checkpoint and checks finished/abandoned safeguards
and the native replacement-confirmation/Cancel callbacks.
Full natural wave completion, actual lost-wave retries and LAN remain player tests.

Add `-ProfileBatching` to a fresh `write` stage to check the real 30-second manager
with continuously changing native statistics, paced capture, unchanged-save
suppression, combined urgent failed-wave requests and a failed profile-head commit
followed by a verified retry. A boundary arriving during a routine transfer must
recapture and verify the newer statistics. The fixture then runs the existing
combat Save/leave check.
Use its records for both restart stages. The AI runner also accepts `mp_grave`
for the hostile CScriptProp regression and search-budget/backoff checks. Relic
generic-offset coverage is recorded separately from established Canal/Homestead
route thresholds; neither establishes full combat routes or FPS improvement.
## Queued Titan selection regression

Use a fresh isolated listen profile to check the Ronin-to-Monarch menu crash:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSharedUpgrades.ps1 -GameRoot 'D:\Games\Titanfall2' -Label titan-selection-check -Listen -NextOnly -TitanSelection -Map mp_forwardbase_kodai -Port 37023
```

The fixture calls the native selection and menu-close handlers while inside
Ronin during a grace/crate refresh. It checks the exact current body, soul,
weapons, spent ammo, health, shields and execution, including a direct reapply
attempt. It completes Ronin's native finisher, makes the next actual Titanfall,
embarks Monarch, queues all seven native and both custom choices, then completes
Monarch's native finisher. Earlier switch coverage selected while a Pilot with an
Auto-Titan; it did not cover the occupied Titan's grace-period reapply path.

Copies, logs, cleanup and process checks use the shared-upgrade runner's existing
rules. `-Map` defaults to Homestead. Only `-TitanSelection` changes this focused
fixture; it requires `-Listen -NextOnly` without other optional probes. Physical
menu input, shop breaks, doom, retries, full matches and LAN remain player checks.

Add `-TitanSelectionAll` to run each of the nine occupied chassis against all
nine next-Titan choices in ordinary and grace/crate contexts (162 cases). This
also checks complete soul loadouts, passives, settings/weapon mods, reserve ammo,
Core charge and shared purchases; completes a native finisher on every chassis;
checks disembarked Auto-Titans; and makes/embarks nine real replacement drops.
Health/shields start damaged and Core starts partly charged. Magazine weapons
start with spent ammo; charge weapons retain their measured charge state.
The isolated runner allows up to ten minutes for this matrix. The normal focused
case keeps its existing timeout and checks. Both require a fresh label.

## Catalog and retry components

`Test-FDCatalog.ps1` creates fresh copies under
`.fd-preparation/testing/fd-catalog`, retains logs/status under
`.fd-preparation/test-results/fd-catalog-2026-10-14`, and stops only its own
verified process. No live saves are imported.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDCatalog.ps1 -GameRoot 'D:\Games\Titanfall2' -Label catalog-model-check -ModelOnly -Port 37021
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDCatalog.ps1 -GameRoot 'D:\Games\Titanfall2' -Label catalog-menu-check -MenuOnly -Port 37022 -Width 1920 -Height 1080
```

Model checks call the live purchase/reward guards, real failure hook and native
weapons/storage. Pilot ordnance checks cover all six types at ranks 0-5 with
Ordnance Expert on/off, repeated refresh, rank removal, spent ammo, native cost
and recharge (96 cases). The asset validator also checks each required capacity
modifier; Arc Grenades need bit 8 at Pilot ranks 4/5.
Model checks also cover refunds, spent earnings, bank transfers and large balances, old reward
tokens, ownership, prerequisites, nine chassis, normal/test prices, checkpoint
records, semantic backup recovery and legacy cleanup. Menu-only checks run
during native UI initialization and cover all 38 card controls, bounds, scroll,
bonus text and frontend availability. Neither proves physical input or a match.

Without either switch, the retained live fixture starts through Frontier Defense Expanded and
checks purchases, earlier destroyed equipment, charges, sentry counts, Arc Trap
reconstruction and repeated restore. It did not advance beyond the hidden
frontend here. Its timeouts and compile failures are not passes.
`-DirectLaunch` is an isolated listen diagnostic, also incomplete here.
Real purchases/reconstruction, natural retry/Resume, Core movement and LAN
remain player checks.

## Native Armory/style checks (2026-10-16)

`py -3 tests/verify_native_armory.py` reads the installed frontend VPK without
changing it. It requires `.fd-preparation/tools/tf2-vpk2tar.exe`. The comparison
allows only the two added heading buttons and their labels; every original
Armory control/property must match the game.

`Test-FDCatalog.ps1 -MenuOnly -ComponentOnly` runs synchronous native glyph,
all-38 text, relative layout, style and scrolling checks without waiting on a
graphics frame or taking screenshots. It must not be combined with DirectLaunch.
Its PASS COMPONENT marker and status distinguish it from a rendered UI pass.
ModelOnly checks normal 750/300 prices even when the legacy test switch is 1.
`-TraceText` adds diagnostics only in the copied profile. `-PlainTextProbe`
compares old labels without the styled panels; it is a diagnostic, not a style
verification pass. The full rendered run and plain-label comparison currently
stall at their first UI frame; physical navigation/gameplay remain player checks.

## Grapple, Melee Repair and friendly names (2026-10-17)

`Test-FDSharedUpgrades.ps1 -Listen -NextOnly -CombatNotes` uses a fresh copy to
check real Grapple hooks/pulling/release, native tactical duplication and exact
inventory retention, temporary-carrier removal and a blocked Phase Shift cast
without cooldown/charge loss. Native meter checks allow one recharge tick after
restoration. Hooks persist after release, so entity existence is not a cast test.
It checks native melee healing, shield-only/crossing hits,
lethal infantry hits, Auto-Titans, actual doom entry and retaining doomed HP caps
when buying/applying augments. It checks the three
native player-style nameplate data and scoreboard visibility. Review the captured
frame for the integrated name, health and shield bars; replication alone does not
prove rendering. It requires Pilot, Titan and
client completion markers and rejects script errors. Its own screenshot/logs
stay under `.fd-preparation/test-results/fd-combat-notes-2026-10-16`. Physical
keys, natural transitions, visible names during combat and full matches/LAN still
need players. Use a fresh label and free port; temporary profiles are removed.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSharedUpgrades.ps1 -GameRoot 'D:\Games\Titanfall2' -Label combat-notes-check -Listen -NextOnly -CombatNotes -Port 37024
```

The complete focused native pass is `combat-notes-final20`, with Pilot, Titan and
client markers and a reviewed 1280x800 nameplate frame. Its temporary profile is
removed. Earlier failed/incomplete diagnostics remain failed evidence.

The 40-card rendered catalog run is `melee-repair-catalog01` in the catalog results
folder. It passes at actual 1280x720; older stalled runs remain failed evidence.

## Friendly Titan and infantry AI (2026-11-03)

Use `Test-FDArmy.ps1 -Mode infantry` for actual role gunfire, Archer switching
and Titan anti-infantry hits. `-Mode infantry-weapons` runs the same rifle-role,
real Archer hit and return-to-rifle checks without the separate Titan shooting
and melee checks. `-Mode titan-core` checks 5x native damage credit,
infantry/Reaper earning and actual seven-chassis Core use/cleanup. `-Types`
selects a chassis subset. Use a fresh label and an unused loopback port.

`Test-FDInfantry.ps1 -Mode titan-core -Types @("ion","vanguard","legion")`
uses the real personal Auto-Titan spawn path without Enhanced AI. Archon and
Brute are accepted types for this listen-server mode. `-Mode integration`
covers the original squad shop, delivery, service, retry and checkpoint rules.

See [evidence and limits](../docs/verification/FD-Friendly-AI.md). Temporary
copies and logs remain under `.fd-preparation`; failed checks report failure.

## Command, Pilot and Kit checks (2026-11-05)

`Test-FDCommand.ps1 -Trials -Label <fresh-label>` checks trial targets for all
five difficulties, trial assignment and native damage/shield/overkill counting,
wrong-source/friendly/AI exclusions, disembark/death/checkpoint state, verified
disk storage and the native Resume path. It checks that Monarch gets Core
progress instead of a trial and that Siphon no longer marks enemies. Source
routing includes Thermite Launcher only for Scorch. It captures setup and Tab
screenshots. Threshold balance, natural full matches
and LAN still need player tests. Other Command fixtures explicitly use Cards On
so their existing card and price assertions keep their original scope.

`Test-FDCommand.ps1 -Nuclear -Label <fresh-label>` checks the four-second Nuclear
Supershot using native aim/fire/reload input and real Railgun projectiles. It
checks cancellation, curved charge/ready HUD visibility, all remaining magazine
rounds consumed, damaging splash, nuclear doom bypass and ordinary shots retaining
normal doom rules. It also checks two real Pilot dashes, jump-jet sound events,
full/partial dash HUD, 349/350 augment and 499/500 infantry price boundaries, old
infantry saves and actual-paid refunds. The B handler is called through its
normal client function; physical keyboard input remains a player check. Use
`-Audio` for native sound. `-UIOnly` also checks displayed prices and affordability.
`-Nuclear -HUDProbe` stops after the first mid-charge HUD capture for quick visual
diagnosis; its result does not claim the later combat, doom or dash checks.

`Test-FDCommand.ps1 -Label <fresh-label> -Port <free-port>` starts a fresh normal
wave-1 run. `-Fast` uses the existing wave-5 test start and its 5,000 coins.
The fixture checks the native command menu, slot authority, Attack/Defend state,
Backup gun pool and persistence, Dash input/recharge and sound events, Air
Control, sprint/wallrun rank installation, Wingman and save validation. It also
uses native Flight Core input and checks real server rocket creation on first
use, repeat use, during VTOL Flight and with Core augments. Firing waits for the
server's weapon deployment timer. `-Audio` enables native game audio in the test.
The Core test first lets an uncharged Auto-Titan's AI run before embark, then
charges its transferred Core. It also tests Monarch after that handoff. `-CoreKey`
opens a visible test window and waits for physical V input for the first ground
Flight Core and Monarch Core; other contexts still use native ability commands.
Mixed Backup categories go through native focus/preview and unlocked equip
handlers. Copied-profile instrumentation records actual native assault calls to
check that live Attack/Defend orders replace the current goal without a respawn.
`-OwnRodeo` checks the owner's Ronin through its stock scripted climb, armed ride,
shield regeneration and jump-off, then actual personal Guard/Follow combat.
Without that switch it checks an ordinary shared-friendly mount.

`-UIOnly` uses the wave-5 test start to check the centered popup, reserve/deployed
status visibility, native support icons, both required selections, the four-column
upgrade grid and a purchase at its normal price. A test-only client helper checks
that the health HUD receives zero reserve rows and one called-in row. The runner
captures Command and shop frames for visual review; physical controls remain a
player check. All helpers are injected into the fresh test copy only.
`-UIOnly -Pointer` waits for real mouse clicks on Attack/Defend, chassis, Kit,
Call In and the three shop tabs. Its result requires their native click events.

`Test-FDArmy.ps1 -Mode command-kits` checks Kit health/Core, actual Arc damage and
native tether inventory/limits/cleanup. `-Mode ronin-combat` checks actual normal
sword/Leadwall hits; `-Mode titan-core -Types ronin` checks Sword Core separately.
The command fixture bypasses the reward gate only inside its copied profile.
It does not claim reward-menu coverage. See the
[evidence and limits](../docs/verification/FD-Command-Pilot.md).

`Test-FDCommand.ps1 -Issues -Label <fresh-label> -Port <free-port>` checks the
five/four infantry threshold, pending save data, native borrowed client callbacks,
real first-person shield particle handles and server spheres, exact gun/offhand
return, missile tracking, combat-state delivery, wave-boundary continuation and
automatic same-wave replacements. Instrumentation exists only in the copied
profile. Screenshots/logs stay with Command test results. Physical controls,
visual alignment, practical combat, full matches and LAN remain player checks.

`Test-FDCommand.ps1 -Slide -Label <fresh-label> -Port <free-port>` sends native
sprint/crouch input on a traced flat lane. It checks slide entry and coasting
speed after releasing forward/sprint, first from native sprint and then from
one 900-unit entry impulse. It never rewrites velocity during the measured slide.
`-SlideDecay 0` restores the reported bad value only inside the copied profile
as a negative control; that run must fail at slide entry. Player input feel,
slopes, collisions and LAN remain separate checks.

`Test-FDCommand.ps1 -Friendly -Map mp_homestead` (or `mp_rise`) checks the
follow-up friendly repairs. Use a fresh lowercase `-Label` and free `-Port`.
It includes real directional dome bullets/rockets with unshielded controls,
patient-independent battery production and saved pickup lifecycle, paid Titan
slot guards and a real free 30-second replacement, failed-goal/stall probes,
native recovery and infantry movement, persistent menu descriptions/order state,
and 399/400-coin purchase availability. The reserve screenshot preview is UI-only.
See [evidence and player limits](../docs/verification/FD-Friendly-Repairs.md).

`-Trials` checks the twelve Evolution trial targets on every difficulty, plus
damage sources, saved progress and completion when existing damage
meets a lowered target. It tests the optional one-damage override in the
temporary profile.

`Test-FDCommand.ps1 -RetryFire -Label <fresh-label>` forces three native Harvester
losses on Easy. Add `-RetryPlaylist fd_insane` to check the first loss on Insane.
The fixture checks same-wave retries, cash and bank rollback, the retry XP bonus,
and checkpoint read-back. It also reads the native weapon settings at all five
Fire Rate ranks for Legion and Northstar. Physical timing and LAN still need
player testing.
