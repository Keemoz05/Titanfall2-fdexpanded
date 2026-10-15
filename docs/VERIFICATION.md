# Verification status

[Historical reports](history/README.md) retain implementation evidence;
raw logs/backups/profiles stay local. Use [README](../README.md) for current status.

## Arc Grenade capacity crash: 2026-10-15

The player's Angel City log (`nslog2026-10-15 11-44-13.txt`, 11:53:23) reports
`FDRL_ApplyCapacity` failing to apply `fdrl_clip_4`, `fdrl_clip_7` and
`fdrl_clip_8` to `mp_weapon_grenade_emp`. The definition lacked bit 8, needed
for three Arc Grenades at Pilot ranks 4/5. This is a server script match abort.

Fresh `Test-FDCatalog.ps1 -ModelOnly` runs retained under
`.fd-preparation/test-results/fd-catalog-2026-10-14`:

- `arc-grenade-repro-01`: fails with the same weapon and modifier list before the fix.
- `arc-grenade-fixed-01`: passes 96 native cases across all six Pilot ordnance
  types, ranks 0-5, Ordnance Expert on/off, refresh and rank removal. Capacity,
  spent ammo, reserves, ammo cost, recharge rate and kit retention are checked.
  The existing model/assets, nine-chassis Strafe and checkpoint checks also pass.

The static asset validator failed at Arc ranks 4/5 before the fix and now passes,
including native modifier-count limits. Earlier native asset coverage checked only
Frag Grenades. The expanded reusable fixture covers all six types. Temporary
profiles were removed; only test-owned processes were stopped. The player log
and report remain in `.fd-preparation/test-results/fd-arc-grenade-crash-2026-10-15`.
Natural loadout edits, grenade throws/recharge, respawn and retries still need
player testing. No charge-limit, Aegis-rate or save behavior was changed.

## Menu readability, Aegis and friendly names: 2026-10-15

Fresh native presentation runs check all 39 shop/reward descriptions and 882
Aegis rank/lock/detail states across all nine Titans. The test waits for the
native intro to finish. Its synthetic UI snapshots are isolated only in the
temporary copy, so a normal server response cannot replace the card being checked.
Shop category names draw once. Card focus no longer covers descriptions. The
reward header contains category counts only; description, extra details and
progress have separate text areas. Paging labels fit without truncation.

Brute4's existing upgrade icons require Titanframework's custom-image renderer.
Its metadata now enables that renderer. Locked entries use the existing native
button and padlock overlay; earned entries use Brute4's real images. Screenshots
cover both states and focused icons. The tooltip has separate, wrapped title,
description and plain unlock text, with no Placeholder prefix or raw colour tokens.

The same test calls the real `RegisterPostSummaryScreenForMatch` function in 60
cases covering all five difficulties, victory/failure, before/after half-wave,
remaining retries and the player XP boost. The total matches the installed FD
formula after subtracting XP already paid during waves. Repeated summaries cannot
pay twice. Contribution fractions accumulate and failed-attempt XP remains earned.
No Aegis rate or rank-table change was needed. These are controlled native calls,
not completed natural matches or a comparison against online servers.

`friendly-names-04` passes native name selection, distinct names, slot stability,
JSON restoration, old nameless records, invalid-name rejection and actual
`SetTitle`. The existing Homestead AI and respawn-rule checks finish with zero
failures. Natural deaths/replacements/retries remain player checks.

Local evidence is under `.fd-preparation/test-results/fd-catalog-2026-10-14`
(`presentation-final-1080`, `presentation-final-720`, `presentation-model-02` and
`presentation-source-overrides.json`) and `fd-ai-2026-10-13` (`friendly-names-04`).
Earlier failed fixture runs and startup failures are retained as failures.
Earlier blank/incorrect screenshots are diagnostic evidence, not visual passes.
Temporary profiles are removed. Source hashes, the Git allowlist, documentation
links and runner parsing pass. All 61 dependency source overrides reconstruct from
their retained pinned originals with matching before/after hashes; this was not
a fresh archive download or full package build.

Player checks remain: the player's own resolution/scaling, physical mouse and
controller navigation, all natural unlocks/progression, friendly replacements,
combat, retries, full matches and LAN. See [manual checks](MANUAL_TEST.md).

## Visible Resume button: 2026-10-14

`resume-button-write01` and `resume-button-read01` passed in fresh native profiles
at 1280x900. Resume is visible and enabled between Start and Back; the controls
and message fit the screen without overlapping. The production row handler
reported an absent save, then opened confirmation from copied test records in a
fresh process. Confirming restored the match, fresh Pilot, zero initial meter,
permanent XP and combat state. Verified save/leave returned to the frontend.
Neither stage reported compile/script errors. Physical mouse/controller input
and the player's display still need the [manual check](MANUAL_TEST.md).

Pinned dependency rebuild and source/whitespace checks pass. Logs, status files,
test records and build evidence are preserved locally under
`.fd-preparation/test-results/fd-resume-button-2026-10-14`. Temporary profiles and
records were removed; only the test-owned processes were stopped. Live saves
were not edited.

## First code review fixes: 2026-10-14

The six approved fixes are installed. `review-write04` passed all native
persistence field types against the generated schema, wrong-type full/first-boot
profile rejection, integer Monarch checkpoint capture and supported legacy-zero
validation. Real `GivePilotLoadout` removed Pulse/Holo's Fast Embark, and the
augment restored it. Frontend checks injected three failed profile-head writes:
dirty slots/cached edits survived, reopening retried successfully, and an edit
made during a write reached its own verified snapshot. The native failure dialog
uses the current menu system; no layout was changed.

`review-combat01` restarted from copied records changed to the old Monarch
float-zero format. Resume normalized the live life state, applied it to a real
Monarch Auto-Titan, tolerated a null death record without resetting progression,
and reset progression on an actual damage death. Combat rollback, fresh Pilot,
zero initial meter, newer permanent XP and world/equipment checks also passed.
Both stages deliberately corrupted only the newest test profile's XP field type
after verified exit; storage recovered the valid previous head and verified a
repair before the next restart. Live saves were not converted or changed.

`review-intermission01` completed the third fresh-process stage: intermission
choices, once-only rewards, retry count, terminal saving, actual Abandon,
replacement confirmation/Cancel and another wrong-type profile backup recovery
all passed. All three final stages completed without compile/script errors.

`review-mortar01` passed five-member squads through both production offset loops,
alongside the existing occupied-slot swap/restoration/native missile checks.
Current ordinary spawning still creates four-member squads.

Earlier `review-write01` failed the generated script's global-declaration order;
`review-write02/03` failed test-only table/array casts. They remain failed evidence,
even where their frontend subchecks had passed. Final native logs/status files
remain in the resume/AI result directories under these labels, with a collected
summary under `.fd-preparation/test-results/fd-review-2026-10-14`.
Source manifests, pinned archive rebuild, generator repeatability and whitespace
checks pass. Temporary test/build profiles and shared test records were removed
after preserving their evidence. Only their own processes were stopped. Natural player Monarch
embark/death/retries, Pilot loadout changes/respawns, frontend edits between runs,
full matches and LAN still need player testing.

## Mortar Spectre inventory crash: 2026-10-14

The live Angel City Regular log `nslog2026-10-14 09-39-51.txt` reports the fatal
09:42:53 `MortarSpectreHarvesterSiege` Archer inventory error. `mortar-before06`
reproduced that same error with occupied spare slots. The ordinary Anti-Titan
Archer could move into another slot, leaving the controller to swap the wrong
first gun until no inventory room remained.

`mortar-final01` passed five production-controller swaps with occupied spare
slots, unchanged spare gun entities, the primary-slot mortar variant and exact
Mastiff/mod restoration on `OnLeeched` interruption. It also passed native Archer
missile creation and the mortar callback/controller, plus ordinary Archer
Anti-Titan classification. No compile/script errors occurred. `mortar-fixed02`
passed the swaps before the firing check was added. These tests do not prove
natural nearby-enemy switching, Harvester damage, hacking/death or full matches.

Evidence remains under `.fd-preparation/test-results/fd-ai-2026-10-13` with the
labels above; these mortar runs were performed on October 14. Retain all earlier
failures: `mortar-before01/02` had test registration/invalid mod errors;
`before03/04/05` exposed proxy timing and slot differences; `mortar-fixed01`
confirmed the engine rejects `weaponType` in a modifier; `mortar-fire01` had a
test-only typed field access error. `mortar-fire02` passed behavior but its runner
hit a natural-exit identity race during cleanup. The runner now waits briefly for
native quit and retries transient DLL locks. All copies created for these checks
were removed, and only their own processes were stopped. Live saves were untouched.

The upstream siege override is listed in the dependency manifest. Source/package
checks pass and are recorded with the final local evidence. The first package
build exposed two existing Pilot-menu baseline hashes that did not match the
pinned combined dependencies. Those metadata hashes were corrected from the
verified archives; the second build reproduced all installed source successfully.
Both temporary build profiles were removed. Player-test Angel City Regular
mortar combat, nearby-enemy switching, damage and a full match after restarting.

## Pilot cache fix and temporary buff HUD: 2026-10-14

`pilot-menu-fix11` passed the seeded two-run check without a manual late refresh
rescuing the cache. MyLadout/SMR/MGL/RE-45 survived early connected refreshes,
normal profile import, an already open Pilot menu, disconnect/frontend refresh
and the second connection. Every saved slot/field matched independently populated
native loadouts after validation. A connected name edit and restoration survived
native refreshes. Both CLIENT and UI reached replication readiness. Native
validation normalized an unused child mod slot; matching every raw saved child
field had incorrectly blocked the earlier readiness check.

`buff-hud04` passed real Pilot Stim/Cloak/Phase timers, Titan Slipstream/Gate/
Thrusters trigger state, packet delivery, refresh, expiry, Core cancellation and
death cleanup. The captured native JPEG was inspected after correcting the HUD
anchor; rows are on the right with legible labels/icons and shrinking bars.
`buff-hud05` also passed actual borrowed Flight/Wall collection, Flight cancellation,
Wall expiry and hiding/restoring rows under the scoreboard. Core states were set
through the same live soul fields in this focused fixture; it does not prove a
full natural Core combat cycle. Held-shield release and other chassis/resolutions
remain player checks. Instant heals/permanent ownership have no fake countdown.

The named screenshots remain in `.fd-preparation/test-results/fd-buffs-menu-2026-10-14`.
Raw logs/status files remain in the shared-upgrade result directory under those
labels. Early `pilot-buffs-compile01/02`, `pilot-menu-fix01` through `10`, and
`buff-hud01/02` are retained failures: native VM casts/method availability, a
file-private fixture reference, UI entity signals/identity, and the raw child-mod
readiness gate were repaired before the final checks. `buff-hud03` passed behavior
but its first image exposed the incorrect HUD anchor; `04/05` use the corrected
anchor. Startup alone was not accepted as gameplay proof. All copies created for
these checks were removed; only their own verified processes were stopped.

Source hashes/allowlist and dependency overrides were refreshed. Documentation
links, runner parsing and whitespace checks passed. No live save files were
modified by the tests. Native physical input, natural edits between runs/restart,
combat, held shields, other resolutions/chassis and full matches remain player
checks; see [manual checks](MANUAL_TEST.md).

## Slipstream and Pilot cache investigation: 2026-10-13

Movement probes `before08` and `after04` measured roughly 400 units/second despite
an active Slipstream global flag. Global flags never applied the standing pose
mask. Native pose storage has four entries; larger sets crashed startup at
`server.dll+0x5549e0`. Three additive pose bits now cover the five paid sprint
ranks without exceeding that limit. The generator checks capacity and repeatability.

`slipstream-fixed50-04` measured about 393 -> 600 with native dash refresh and
expiry. The pose-only approach then failed paid stacking: `slipstream-bits50-02`
measured paid ranks near 440/480/520/560/600, but combined rank five reached 800,
because native pose math multiplies before adding. The installed approach uses
an independent native speed effect while sprinting. Native Titan movement doubles
severity, so 0.25 supplies 50%; `slipstream-status50-01` exposed the earlier 0.5
value giving about 800 from 400. `slipstream-status50-02` measured about 397 -> 595,
but a later paid-rank sample failed. The next fixture suppresses reward popups and
NPC collision only in its temporary copy, allows acceleration time and keeps
high-speed samples in a full-height clear corridor. `slipstream-status50-03` measured about 395 -> 595 and paid rank five about
599 -> 894, with walking unchanged. Its cleanup assertion used an exact decimal
rather than the quantized existing effect; it remains a failed check. The final
fixture compares the actual existing effect before and after cleanup. Final
completion results: `slipstream-final50-01` passed. Measured Brute4 sprint was
about 396 -> 598, refreshed about 595 without stacking, and rank-five sprint
about 599 -> 890. Walking was 270. Real dash callbacks, natural expiry, all five
paid ranks, sprint stop/resume and preservation of an unrelated native speed
handle passed. Native status severity is quantized; these speeds match the 50%
configuration within the probe tolerance. No script/compile errors occurred.
Both final test copies were removed and only their own processes were stopped.
Source hashes/allowlist, documentation links, runner parsing, generator capacity/
repeatability and whitespace checks passed. Physical inputs, natural embark,
other chassis/effects, combat and full matches still need player testing.

Seeded traces, including `slipstream-fixed50-03`, show frontend MyLadout/SMR/heavy,
then an early connected cache refresh reads empty native persistence. Later the
UI player has MyLadout/SMR but its cache remains default R-201/grapple; an explicit
late UI refresh restores MyLadout/SMR/heavy. `FDRL_RestorePilotMenuCache` declines
restoration while connected; import refresh targets CLIENT rather than the separate
UI cache, and menu-open does not refresh it. `loadout-lifecycle01` completed the independent two-run diagnostic. Both runs
reproduced the default cache beside correct native MyLadout/SMR persistence;
frontend refreshes remained correct, and a late UI refresh repaired each run.
This is a reproduced bug, not a fixed-menu acceptance pass. The probe never
invoked Save/Leave or copied run saves. No Pilot menu/profile fix was coded.
That combined probe also suffered a later native client access violation; its
movement/lifecycle check did not complete and remains a failure. Cleanup initially
hit a log lock; after its process exited, the verified temporary path was removed.
Earlier syntax, corridor, dash-input and startup failures remain retained failures.
Logs/results stay under `.fd-preparation/test-results/fd-shared-upgrades-2026-10-12`.

## Pilot number keys and Dash Reserve crash: 2026-10-13

The Colony log (`nslog2026-10-13 18-33-27.txt`, 18:45:30) failed in
`FDRL_ApplyEntityStats` on Brute4 embark, with Turbo Engine and Dash Reserve.
`dash-repro03` reproduced the same native settings error on a fresh player.
Changing Reserve's dash cost from an absolute assignment to a multiplier removed
the conflict. `dash-fix01` passed the exact Brute4/kit combination;
`dash-all-nine01` passed all nine settings with/without the native mobility kit.
Scorch/Legion's kit changes recharge rather than capacity; Reserve still adds one.

`pilot-controls01` and the final `pilot-dash-final02` passed native Pilot 1–3,
Shift+1–3, F1–F3, both wheel directions/MGL, exact carrier guns/spent ammo, and
Pilot 4/5 dispatch. Titan 1–9 and both Shift keys kept their ability slots and
released the original slot after Shift release. The final run also checked null
soul-death damage without resetting Last Stand/Core/Encore state, plus all 18
Titan/kit cases: one extra capacity, retained charged amount, no health/shield
refill, stable refresh and correct removal. No native script/compile errors or
unknown weapon-selection commands occurred. Source/manifests, documentation links,
runner parsing and whitespace checks passed.

Results remain in `.fd-preparation/test-results/fd-shared-upgrades-2026-10-12`
under those labels; the crash extract/summary is in
`.fd-preparation/test-results/fd-controls-crash-2026-10-13`. `dash-repro01` failed
because sandbox access blocked launch/process inspection; `dash-repro02` had an
unapplied kit in its fixture; `pilot-dash-final01` had a fixture type annotation
error. These remain failures. All eight copies were removed and only test-owned
processes were stopped. A combined Save/Leave test was rejected by automatic
approval review; the completed controls/crash checks do not exercise that action.
Physical key events, natural embark/disembark/replacement, combat and full matches
remain player checks. This is not a new saving/resume acceptance pass.

## Immediate coins and Pilot menu: 2026-10-13

The fresh native `coins-menu11` check passed the complete write stage, including
first-boot SMR edits, the spawned SMR and connected menu, immediate Pilot/weapon/
native and custom Titan credits, capped XP, Aegis/faction exclusions and repeated
match-end calls without another payment. It verified the permanent coin record,
MGL classification/controls, carrier ammunition, profile deltas, failed run writes,
combat rollback and Save/Leave returning to MainMenu in 2.74 seconds.
Frontend checks then passed saved SMR refreshes, standalone side-weapon swaps,
the real Pilot slot callback and ordinary R-201/SMR edits. Pending edits survived
native refreshes while the asynchronous profile read yielded.

Evidence and early failed attempts are grouped under
`.fd-preparation/test-results/fd-coins-menu-2026-10-13`. Earlier attempts remain
failed overall, including compile/API/default-data problems and a fixture that
checked before the verified lobby write finished. These checks use copied test
profiles and do not modify player saves.

Fresh-process `coins-resume01` and `coins-abandon01` passed with the combined
live source. Both restored the saved SMR, selected slot and exact coin balance
without another XP payment; lobby edits kept that balance. Combat resume kept
the checkpoint and permanent XP, then a living Pilot saved and returned to
MainMenu in 1.76 seconds without the former shutdown network-variable error.
Intermission resume preserved retries and once-only rewards; Abandon returned
in 0.66 seconds, kept permanent progress and made the old run non-resumable.
Replacement confirmation/cancellation safeguards also passed. These times are
fixture results, not guaranteed gameplay timings. Physical menu inputs, natural
XP earning, retries and full matches still need player testing.

## Friendly Titan crash and save batching: 2026-10-13

The gameplay log `nslog2026-10-13 01-27-57.txt` showed the wave-2 Relic exit:
a friendly Northstar called `GetAISettingsName()` on a Laser Tripwire Base
(`prop_script`). The server logic error preceded the return to the main menu.
The later disconnected-player and damage-info errors came during shutdown.
The same session logged 44 failed firing/approach searches and seven permanent
profile saves from 01:37:15 to 01:37:47. Damage-stat changes triggered the old
five-second profile scans. The logs contain no frame timings, so they identify
work to reduce but do not establish its share of the FPS stutter.

Fresh native AI checks `crash-path04` (Relic) and `crash-canal01` (Black Water
Canal) passed with zero failures. Evidence is under
`.fd-preparation/test-results/fd-ai-2026-10-13`. Checks cover a live hostile prop,
NPC/player class guards, the shared search allowance yielding across frames,
20/40/60-second deferral backoff, movement invalidation, native controller
cleanup and generic navigation offsets. Relic has one reachable generic offset
at the first tested hunter spawn; this is limited route evidence. Earlier
attempts retained clear failure records for startup failure, an invalid fixture
API and the original two-offset assumption on this newly tested map.

`profile-batch07` passed the complete native batching and combat Save/Leave
fixture. Continuous damage-stat changes stayed unsaved before the 30-second
interval and verified at 34.6 seconds including collection and transport.
The 4,317-field paced capture yielded, unchanged profiles skipped another
generation, duplicate boundary requests shared one worker, and a boundary during
transfer recaptured newer statistics. An injected profile-head write failure
preserved the last verified payload, released the write lock and allowed a full
verified retry. Existing delta validation, Pilot controls, combat rollback,
failed run-head writes and backup checks also passed. The verified exit returned
to MainMenu in 1.20 seconds in this fixture. Evidence is under
`.fd-preparation/test-results/fd-resume-2026-10-12`.

Earlier profile attempts are retained as failed overall runs: startup failure,
fixture declaration errors, a compile error from concurrent menu work (corrected
in that chat), and an expired older fixture deadline after adding the timed
batching checks. The final runner resets that deadline after the batching checks.
The menu's later first-boot empty-default guard does not change the batching path;
restart checks use the combined live source. Full failed-attempt notes are in
`.fd-preparation/test-results/fd-stutter-2026-10-13`.

`profile-resume02` passed fresh-process combat Resume with those batched records:
fresh Pilot, zero starting Titan meter, retained permanent XP, run cash/bank,
retries, upgrades/rewards, purchased equipment, sentry resources and three
friendly Titan slots. It saved the next intermission and returned a living Pilot
to MainMenu in 2.42 seconds. The earlier `profile-resume01` restored the state
but failed during living-Pilot shutdown. The exit chat added resource-thread
cleanup before disconnect; the repeated run passed with that combined source.
`profile-abandon01` then passed intermission Resume, once-only rewards, retry
counts, finished-run safeguards, Abandon and replacement/Cancel checks. Abandon
returned to MainMenu in 0.66 seconds. All three successful stages used separate
processes; their temporary profiles were removed. The final verified test records
are kept under `.fd-preparation/test-results/fd-stutter-2026-10-13`.

Natural Relic wave-2 combat, roof enemies, repeated retries, full matches and
FPS improvement remain player checks. Dialogue logging is unchanged.

## MGL and exit actions: 2026-10-13

Fresh native checks passed: `exit-mgl07`, `exit-resume01` and `exit-abandon01` under
`.fd-preparation/test-results/fd-resume-2026-10-12`. The grouped evidence and failed
attempt notes are in `.fd-preparation/test-results/fd-gameplay-fixes-2026-10-13`.
All four Anti-Titan overrides retain their native type. The MGL remains selectable
through all three direct slots and wheel cycling in both directions. A temporary
Pilot carrier returns the exact guns and spent ammo. Profile deltas rebuild the
complete record and reject stale bases; injected run-write failure preserves the
old checkpoint and keeps the player connected.

Save returned to MainMenu in 2.24 seconds in the combat fixture. Fresh-process
Resume restored the approved checkpoint and saved the next intermission. Abandon
returned in 0.64 seconds, kept permanent progress and blocked Resume. Finished-run,
replacement-confirmation and Cancel checks passed. Both successful exits stayed
on MainMenu, without the Titan shutdown network-variable error. These timings are
fixture observations. Physical input, ground pickups and real combat exits remain
player checks.

`mgl-titan-controls01` also passed the existing native shared-upgrade suite with
new direct-slot checks: all three Titan guns, both wheel directions and rapid
steps, plus Core and borrowed-carrier locks for wheel and F1-F3. Native reward/shop
controls, shared-state models and nine-chassis assets passed in the same run.

Established native/model evidence includes:

- Matched Frontier Defense source initialization and five local mod metadata.
- All 60 installed map/difficulty initializations.
- Native title/selection/editor/reward menu paths and custom Titan kit transfer.
- Normal Playing on Homestead Easy and Black Water Canal Hard with a pilot,
  Harvester, three friendly NPC Titans and selected custom Titan hotdrops.
- Repeated fresh starts, return handlers, retry preparation, separated offline
  identities and one shared defender roll.
- Native retry health/shield refill for all nine Titan types.
- Reward hover/unchanged-render guards, immediate close and duplicate-click checks.

Not established by those fixtures:

- Physical missed mouse clicks/controller appearance.
- Complete player combat, real lost-wave retry or full victory/final defeat.
- Every friendly AI route, rooftop recovery and class-specific combat.
- Two-human LAN play/reconnect.
- Full natural matches, including saved/resumed victory or final defeat.

Repository checks cover source hashes, reproducible builds, script syntax,
doc/fixture paths and Git exclusions. They do not prove gameplay.

Shop prices were restored to 1 coin for testing on 2026-10-12. The earlier
native evidence below used 400-coin points. Current source checks cover the
price switch and matching UI costs; physical shop use still needs player testing.

## Local save/leave/restart/resume: 2026-10-12

Local permanent progression and `fd_rl_saving` default to 1. The old per-player
writer remains disabled. The versioned checkpoint payload uses schema 2 with an
explicit `fresh_pilot` spawn rule. Resume is explicit; New Start remains fresh.

Native evidence is retained under
`.fd-preparation/test-results/fd-resume-2026-10-12`:

- `save-flow07` (also `save-flow05`/`06`): real wave-start freeze; combat money/upgrades roll back while
  earned XP is saved separately. Injected run-head write failure keeps the player
  connected and retains the previous valid checkpoint. The successful retry
  returns through the production Solo save/leave callbacks. The final writer saves
  while the Pilot is dead with a living Auto-Titan, and retains newer selected
  Pilot weapons and XP independently from the frozen run. Exit rechecks permanent
  progress after the run write, including XP earned while transport was pending.
- `resume-combat03` (also `resume-combat02`): separate fresh process, explicit Solo Resume, skipped
  dropship intro, fresh living Pilot/current selected loadout/full primary ammo,
  zero meter at the spawn boundary, retained newer XP, correct wave/retries,
  money/bank/upgrades/offers/reward claim/purchased inventory and world state.
  The meter probe runs before combat's normal passive gain. A deployed sentry
  restores its owner, spent health/shields and kill count with the run state.
- `resume-intermission03` (also `resume-intermission01`): another fresh process restores the next wave and its
  pending reward, purchases, bank and two remaining retries. Victory-handler
  completion and real abandon exit prevent resume. Native replacement callbacks
  wait for confirmation, keep the save on Cancel and finish it on confirmation.
  The final New Start request is checked before launching another map.
- `save-storage03` in the shared-upgrade evidence folder: interrupted first-head
  recovery from its sole valid generation-one slot, corrupt-profile refusal,
  backup/history recovery and immutable per-run finish markers. A corrupt finish
  marker blocks resume; retrying completion can repair it without reviving a run.
  Existing native shared-state, asset and Monarch model checks pass too.

Early `save-flow01` through `04` failed compilation, including fixture linkage
errors and a checkpoint-expression error. `resume-combat01` checked meter after
combat had already started; it remains a failed test. Corrected runs require both
server and frontend completion markers and reject native compile/script errors.
`resume-intermission02` failed in native Titan health regeneration during friendly
reconstruction. Replacement now yields a frame after destroying the old Titan so
its native soul cleanup finishes. The same saved state passes in `03`.

The intermission/victory fixtures call production wave handlers; they do not prove
natural full-match completion, Harvester loss or final defeat. Player testing must
cover those, physical menu/controls and long combat. Traps, decoys, other active
controllers and LAN ownership/join/reconnect work remain deferred. Player combat
body reconstruction is intentionally excluded, as requested.

Pinned-source rebuild passed: 1,231 installed and rebuilt files match, with no
differences after normal line-ending normalization. Source verification covers
219 local source files and 51 registered upstream overrides. Disposable game
profiles are removed after each test; logs and status files remain local.

## Next development checks: 2026-10-12

The controls, seven additions, permanent progression and explicit solo saving are
installed and enabled. Earlier component checks are listed below.
Evidence is local under `.fd-preparation/test-results/fd-shared-upgrades-2026-10-12`
and `.fd-preparation/test-results/fd-augments-2026-10-09`.

- `next-focused-final01` and `next-full-regression01`: 39-ID compatibility pools,
  native reward controls, fresh profile defaults, seven augment callbacks, cash/
  retry accounting and existing Monarch/Core/Defense behavior.
- `profile-roundtrip-write01` and `profile-checkpoint20`: verified profile write
  and restoration after restarting the game, including native kit names, XP,
  the full custom library, selected kits and independent Aegis values. All nine
  Aegis thresholds and custom health/weapon packages passed. Failed-attempt XP
  retention and final-summary subtraction passed without duplicate grants.
- `storage-history03`: backup recovery, corrupt/unknown record refusal and
  finished-run history safeguards. This does not establish a complete exit flow.
- `checkpoint-sentry21`: JSON snapshot validation, native resource/weapon/timer
  restoration, three friendly Titan reconstruction and exact deployed sentry
  reconstruction. Oversized health and malformed data are rejected. The sentry
  restore keeps native refund handling and does not count another placement.
- `next-core-duration03`: real Brute4 Barrage activation, firing and recovery in
  normal, 2.25x duration and Encore cycles, with exactly one Aftershock per cycle,
  expired Core Guard, exact inventory, main-gun/ordnance/borrowed-shield use and
  disembark recovery. Native Arc slow refresh uses the soul and the engine's
  quantized status value; multiplicative Guard/Defense/Gate also passed.
- `checkpoint-effects06`: fresh Homestead Easy native listen test. Spent sentry
  shields, drone health/ammo/chassis context and independent remaining lifetimes,
  walls without another Field Repair, and flight without replayed lift-off passed.
  JSON Pilot cooldown keys, short remaining Stim, cloak cleanup and Phase Shift
  expiry passed. Complete snapshot/friendly reconstruction and existing 39-ID
  asset/control/augment checks also passed. Both checkpoint markers and the final
  player marker are present; no native compile/script errors. The test profile
  was removed and only the exact test-owned process was stopped.
  `packaging-checkpoint-effects.json` matches all 1,231 installed mod files;
  219 local source files and 50 upstream overrides verify.

Failed runs remain failures. Early profile/checkpoint runs exposed native UI/cache,
script typing, engine health bounds and test assumptions. Barrage duration runs
`01` and `02` failed; `03` fixes the target setup and passes all required markers.
These were isolated test profiles, not the user's saves or running game.

The revised wave resume uses a fresh Pilot, current selected loadout, skipped
dropship intro and zero Titan meter. Player bodies/ammo, Titans/Auto-Titans and
active player effects are excluded. Traps/decoys/other active controllers and LAN
checkpoint ownership are deferred. Physical controls, balance, full matches and
natural retries remain player tests.

## Monarch Encore and retry cash: 2026-10-12

Approved changes are installed in the live profile. Fresh Homestead Easy listen
fixture `encore-retry-04` passed, with native UI/queue and explicit cash/Monarch
completion markers and no native script errors. Logs/status are local under
`.fd-preparation/test-results/fd-shared-upgrades-2026-10-12`.

- Cash bookkeeping: only actual credited combat earnings are removed on failure;
  earlier cash, purchases, cash rewards and once-only wave claims remain. Repeated
  failures, the 5000-coin cap, spending beyond earlier funds, bank transfers,
  disconnected run state, cleared-wave earnings and late combat rejection passed.
  These calls exercise the production bookkeeping; natural Harvester loss, bank
  buttons and real two-human disconnect/reconnect remain player checks.
- Real Monarch player and native Upgrade Core attack callback: paid levels 1/4/10
  and capped use keep their progression/healing/full shields. Encore adds 50% max
  shields without health healing, upgrade/stat steps or random rolls; stored 300%
  charge remains and no new Encore is granted. Shield cap/Second Wind also passed.
  Leadwall backup accepts the missing Monarch reload modifiers added in this fix.
- Source manifests/44 upstream overrides, Git diff whitespace and all PowerShell
  runner parsing passed. Native fixtures do not confirm physical inputs, balance
  during real combat, full matches or natural retries.

Earlier attempts remain failures: `encore-retry-01` produced no native completion
evidence; `02` exposed a missing spawn step in the new transfer fixture; `03`
exposed missing Monarch reload modifiers on the Leadwall backup. All four temporary
profiles were removed; only test-owned processes were used. Saving was paused during that earlier milestone.

## Shared-upgrade rework: 2026-10-12

Local.FDRoguelike/Local.FDPowers 0.7.0, schema 9, is installed. Raw logs/status
files are retained locally in
`.fd-preparation/test-results/fd-shared-upgrades-2026-10-12`.

Focused native checks passed:

- Shared state, keys/timers, five 400-coin ranks, half-up capacity rounding,
  Scorch steps, Pilot ammo cost/three throws, invalid/full/insufficient purchases,
  card revisions/openings/repeated claims and once-only wave markers.
- All nine chassis weapon/cooldown modifiers, ammo/charge preservation and native
  Monarch upgrades/final reload step. Pool reachability is 32 on six types, 30 on
  Northstar and 31 on Ronin/Monarch; excluded IDs are intentional compatibility.
- Live Pilot/Titan grunt gains of 2.5%, 5% with the shop and 10% with an independent
  fixture 2x; direct gain multiplied once and restored charge untouched. All five
  selected difficulties passed through the production Solo Start path.
- Native damage callbacks: guns/melee and synthetic owned Core/smoke/trap events,
  ownerless friendly exclusion, Titanless suppression, and Defense/Gate leaving
  14% of each difficulty's native damage. Synthetic events do not prove actual
  projectile, trap, smoke or drone combat across every life/type change.
- Native duration/instant Core spending, 400% storage, free half-normal Encore,
  no chain and duration restoration. Real Brute4 Barrage firing/recovery passed
  with three guns, normal/scaled/Encore cycles, main-gun fire, native ordnance,
  borrowed shield use and exact disembark inventory.
- Native reward/shop controls and distinct reroll targets; native announcement
  completion/interruption and serial processing. Physical appearance/focus and
  all real category-acquisition playback remain player checks.
- Paused-saving/selection checks: ignored stale saves, disabled writer, retained
  retry state, independent 60s friendly deadlines and one-time retry refill on
  all nine Titans. Existing save files were preserved.

The native speed API did not expose stance speeds. The engine accepted the sprint
modifier, but physical sprint/walk/dash measurement remains manual. Full matches,
real lost-wave retries, all attacks/animations, reconnect and two-human LAN remain
unverified. Saving was disabled for those earlier rework checks; explicit solo
saving is now enabled.

Source hashes, 43 live dependency overrides, documentation links and PowerShell
parsing passed. A pinned build matched all 1,223 installed mod files after text
line-ending normalization. Failed attempts are retained as failures; temporary
profiles/caches were removed. No commits or uploads were made.

## Repository preparation: 2026-10-10

- Five local mods / 188 files verified against their source manifests.
- 34 live dependency overrides are tracked directly and assembled with pinned archives.
- All 1,200 built mod files matched the installed setup, normalizing text line endings.
- Ten PowerShell files passed parsing; all repository documentation links and runner fixture paths passed.
- The earlier source-snapshot installer passed in an isolated fake game folder,
  preserving the original profile/startup arguments and creating the default-profile
  junction. That installation test predates the game-folder conversion; the relocated
  helper was parsed and its startup-source path checked, not deployed to the real game.
- Git add dry-run included 323 project files, including 222 live mod-source files;
  it excluded caches, generated profiles, unmodified dependencies and runtime data.
- The existing installed game profile and its default junction were preserved.

The build used the original downloaded archives and their recorded SHA-256 hashes.
Live network downloads and a second-PC installation were not exercised. Native
gameplay runners were relocated and parsed, but not launched for that earlier task.

## Shop and equipment rework: 2026-10-14

Live coding is complete. Focused evidence is under
`.fd-preparation/test-results/fd-catalog-2026-10-14`.

- `catalog-model08`: native server compile, shared ownership/cards/assets,
  real failure-hook refunds, actual prices, bank/cash caps and repeated calls.
  Actual weapon settings pass Combat Strafe on nine chassis, base/max Aegis and
  mobility kits, with unchanged fire rate and ammunition.
- Native combat/intermission records pass complete validation and verified
  writes/read-back with paid-break records, Arc Trap recharge, item IDs and free
  reward claims. A readable wrong-type current record recovers its valid backup.
  A later save preserves that backup. Legacy curse fields/modifiers are removed
  from restored state, and finish markers block Resume.
- `catalog-menu06` (1280x900) and `catalog-menu07` (1920x1080): native card
  controls, all 39 IDs, bounds, current bonus text, owned purchase guards and
  retained scroll. Both check hidden unchecked Resume and frontend Titan/
  support-item availability. These are native UI/component checks, not screenshots
  or physical-input tests.
- `catalog-live01` through `catalog-live07` retain compile failures and hidden
  frontend timeouts. None is a gameplay pass. `catalog-compile05` passed the old
  shared native regression; earlier compile failures remain recorded.

Player testing remains for actual purchases, mouse/keyboard/controller focus,
dash distance/Core movement, sentry/trap/drone reconstruction, owner/count/repair/
pickup behavior, natural retries, fresh-process Resume, full matches and LAN.
Unexpected combat equipment loss is not reproduced. Do not count source inspection,
record round trips or menu bounds as proof that these gameplay paths work.

The pinned rebuild also passes with all five local mods and the locked archives.
Source manifests, override hashes, runner parsing and Git whitespace checks pass.
