# Verification status

Historical record. The owner later reported successful player testing on
2026-10-27. Use the current verification page and TODO for current status.

## Release preparation and normal starts: 2026-10-27

Root README replaced with the owner's listing; the previous dated record is
preserved under `docs/history` with corrected links. Seven screenshots, a
256x256 screenshot icon, 0.1.0 manifest/changelog and a local ZIP are prepared.
The [readiness report](../release/Thunderstore-Readiness.md) records its checksum,
completed checks and remaining release tasks. No commit or upload was made.

Passing checks: 275 local files/73 overrides, six pinned archives, clean build,
ZIP integrity and every file hash/size, icon/name/version, complete old README
preservation, local-only image path removal, Python/PowerShell syntax and
fake-file package installation/update/save/config/runtime-rejection checks.
All 1,313 packaged runtime mod files match the live source (text BOM/line endings
normalized; binary files exact). Git metadata is excluded from the ZIP.

Native `Test-FDNext.ps1 -Mode normal-start -Label rel04` passes at 1280x720 in
a disposable separate profile. It deliberately sets `fd_rl_test_final_wave` to
1 while the new compile-time gate stays false. The actual run begins at wave 1
with normal cash, empty augments/upgrades/evolutions, saving enabled and no
disabled effect grant. All seven upgrade hit areas and section visibility pass.
The log has no native script/compile errors; the test process and profile are gone.
The owner explicitly kept the independent free Titan/Core commands enabled.

Native package discovery recognized all 12 folders after correcting the test
folder to `AUTHOR-MOD-VERSION`. The corrected package-path run still stalled
before map entry while building custom scripts; it is **not** a connected or
gameplay pass. Earlier restricted/CIM and rejected-folder failures are retained.
Only verified test processes were stopped; disposable copies were removed.

Evidence: `.fd-preparation/test-results/release-preparation-2026-10-27/` and
`fd-next-2026-10-18/{release-package-normal02,release-package-normal03,rel04}-*`.
Thunderstore Markdown Preview renders the text; screenshots await the owner's
GitHub push. Its online manifest validator requires a logged-in team.
Permission evidence and required notices are still to be supplied by the owner.
Native package-path/manager compatibility, real installation, physical controls,
combat, natural retries/Save/Resume, full matches and LAN remain open.

## Titan spawn test enabled: 2026-10-26

`cmd fd_test_titan` now registers independently of the shared developer flag.
The existing FD, Militia, active-play, living Pilot, parent and existing-Titan
checks remain, with the native selected-Titan hotdrop path. The other quick-test
commands remain behind the disabled flag, including direct handler guards.

Seven source checks passed on fresh copies, which were then removed. Evidence:
`.fd-preparation/test-results/fd-test-titan-2026-10-26/source-check.json`.
`tools/verify_source.py` passed for 275 local files and 73 upstream overrides.
No game process was started or stopped. The actual hotdrop, embark and repeated
console input still need player testing after restarting the game.

## Core test command enabled: 2026-10-26

`cmd fd_power_test_core` is registered without the shared developer flag. Its
existing Monarch/Ion, living-player, Titanless, context-action and active-Core
guards remain. Other developer grants stay disabled.

Source checks passed on a fresh copy; the temporary copy was removed. Evidence:
`.fd-preparation/test-results/fd-core-command-2026-10-26/source-check.json`.
`tools/verify_source.py` passed for 275 local files and 73 upstream overrides.
The default Windows Python alias could not run; the bundled Python runtime
completed these checks. No game process was started or stopped. Native command
use and normal Core activation still need player testing after restarting.

## Shop warning clipping: 2026-10-26

The supplied screenshot shows Afterburner's blocked-purchase warning wrapping
below its card. The live warning is now `Requires Flight.`. The Pilot-combo
warning is `Pilot combo owned.`; its old text also exceeded the 720p footer.
The Titanless warning is `Titanless active.`; the old text was 289 pixels in a
287-pixel footer at 1080p.
Purchase rules, card layout and native fonts stay the same.

The fixture reads the actual server warning strings and measures them with a
hidden unwrapped copy of the footer font, only in its disposable test profile.
The original long Afterburner warning must exceed the available width as a
negative control. Initial `shop-footer-720-01` used an invalid wrapped-label
measurement and is invalidated. `shop-footer-1080-01` caught that measurement
problem; `shop-footer-720-02` correctly found the old Pilot warning at 202 pixels
in a 191-pixel footer. `shop-footer-1080-05` found the Titanless warning.
Their logs/status remain in
`.fd-preparation/test-results/fd-catalog-2026-10-14`.

`shop-footer-720-04` and `shop-footer-1080-06` pass all seven live warning strings,
45 cards and 51 normal/gold summaries. Afterburner's new warning is 107/169 pixels
in 191/287-pixel footers at 720p/1080p. Its old warning is 288/449 pixels, so the
negative control reproduces the overflow. Both temporary profiles were removed.

Rendered capture remains unverified: `shop-footer-1080-02` timed out before its
UI checks; `shop-footer-1080-03/04` stalled after opening the shop and were stopped
by their verified test-owned PIDs. No screenshot or physical-click pass is claimed.
The user still needs to check the actual shop after loading the updated scripts.

## Afterburner restored: 2026-10-26

The live pool now has 45 augments (10/7/11/7/10). Afterburner is a 500-coin
Mobility passive, compatible with native Northstar VTOL and owned Borrowed
Flight. Flight acceleration is 1,080 instead of 540; normal cruise speed,
duration, cooldown and dash costs remain. Old ownership becomes active again.

`Test-FDNext.ps1 -Mode afterburner` verifies native VTOL and Borrowed Flight
through client input with/without the augment, dash charge use and burst speed,
steering settings, flight cancellation and movement cleanup, shared passive keys,
prerequisites and a checkpoint disk round trip. `afterburner14` passes, including
three consecutive borrowed dashes and fresh native event markers, normal landing
and a later ground dash. Northstar peaks at 800 units/s and Ion at 700 units/s;
normal native charge costs remain. `afterburner-ion-core02` also passes the existing
Laser Core/Flight ordering, charge, cooldown, blocked-attack and cleanup regression.
Their native logs/status files are under
`.fd-preparation/test-results/fd-next-2026-10-18`; both temporary profiles were
removed. These are controlled native checks, not full matches.

`Test-FDCatalog.ps1 -MenuOnly -ComponentOnly` passes at 1280x720 and 1920x1080
(`afterburner-720` / `afterburner-1080`). All 45 cards, prices, category/grid bounds
and 51 normal/gold descriptions pass. Evidence is under
`.fd-preparation/test-results/fd-catalog-2026-10-14`; both profiles were removed.
These UI checks do not verify rendered frames, real clicks or physical controls.
`tests/verify_augment_assets.py`, repeatable native-hook generation and source
inventory/hash verification pass. No upstream files are added or changed for
this restoration; the new native hover override is in Local.FDRoguelike.

Failed attempts and their fixes are retained in
`.fd-preparation/test-results/fd-next-2026-10-18/afterburner-2026-10-26.md`,
with each native log/status. They include fixture errors and a real borrowed
flight controller bug fixed by sustaining accepted native bursts from their
current movement settings.

Physical controls, direction changes, wall/landing feel, combat balance, natural
retries/Resume, full matches and LAN remain player checks. Existing saves,
permanent progress, normal retries and the final-wave test setting stay enabled.

## Final-wave test setup restored: 2026-10-26

`Test-FDNext.ps1 -Mode final-wave -Label final-wave-restore01` passes in a fresh
isolated profile, using the live final-wave setting with development grants
disabled. Evidence is
`.fd-preparation/test-results/fd-next-2026-10-18/final-wave-restore01-status.json`
and its `-native.log`; the temporary profile was removed.

Native checks confirm Homestead wave 5, exactly 5,000 coins, no inherited build
or skipped-wave earnings/bank, normal Easy retries, valid checkpoints, opening
reward and Ready gate. A normal-price 200-coin magazine upgrade leaves 4,800;
disk save/load and manual Resume restoration keep that cash and upgrade while
the test setting remains enabled. Saving stays enabled. Full-wave combat,
natural retries/results, other maps and physical menu controls need player tests.
Source manifests, documentation links and `git diff --check` also pass.

## Augment rework, Ronin and ground respawn: 2026-10-26

Installed in the live mods. Final connected native acceptance:
`.fd-preparation/test-results/fd-next-2026-10-18/augment-revision07-status.json`
and its `-native.log`. The reusable fixture is
`tests/fixtures/fd_augment_revision_verify.nut`, run with
`tests/runners/Test-FDNext.ps1 -Mode augment-revision` in fresh test profiles.

Passing native checks cover:

- All 44 IDs, totals 10/6/11/7/10, compatible offers across all nine chassis,
  distinct Pilot passives beside one combo, fresh-run ownership, retained retired
  ownership/cards/keys and once-only refunds at actual older prices.
- MGL/Archer/Thunderbolt doubled magazines, Extended Ammo MGL 8 -> 16,
  unchanged reserve-fed Charge Rifle and ordinary primary capacity, and no
  compounding, free clip refill or reserve-ammo change on refresh/removal.
- Five immediate actual Pilot kills returning one ordnance charge with no
  cooldown; Hit and Run refresh/expiry; native jump input reaching the third
  jump, no fourth impulse, and reset on actual ground contact.
- Soft Landing's native callback restoring 90% horizontal momentum in clear
  space without vertical boost or reducing existing faster movement. The
  controlled velocity setup tests the callback; natural movement feel is open.
- Actual incoming explosions at 100% / 70% / 49% damage for no augment,
  Blast Plating and Blast Plating plus Core Guard; five-second shield-recovery
  delay and capped recovery; shield return from an actual Reaper kill.
- Real zero/full-charge Railgun weak-point projectiles at +25% damage on Titans
  (825 -> 1031.25; 3075 -> 3843.75) and Reapers (750 -> 937.5;
  2625 -> 3281.25). These are controlled native comparisons, not balance claims.
- Gold Ronin's native cut event releasing one damaging wave on a missed swing,
  cancellation at Core ending, unchanged inventory and Q ammo for automatic
  waves, actual native Q firing and returning to the sword with XO-16 retained.
- An ordinary non-execution Titan kill producing one smoke cloud that damages
  another enemy. A real Pilot death, the normal respawn wait, ground spawn with
  no ship/pod parent or context sequence, and protection cleanup afterward.
- Native checkpoint disk write/read retaining new passives and retired ownership.
  This is not a fresh-process Resume or full-match retry pass.

`augment-44-ui01` (1280x720) and `augment-44-ui02` (1920x1080), under
`.fd-preparation/test-results/fd-catalog-2026-10-14`, pass all 44 card/category
bounds, the fixed 4x3 grid, prices, affordability and 50 normal/gold reward
summaries. These are UI component checks; `renderedFramesVerified` is false.
Native asset modifier limits and source/manifests checks also pass.

Retained failures: 01's sandbox launch produced no usable native log and could
not inspect its test process; cleanup then verified its exact test identity.
02/03 caught a shared-function type error and negative-vector token syntax.
04 caught an obsolete 38-ID reachability assertion. 05 passed the first component
set. 06 passed damage/movement/Ronin checks but missed a freshly spawned Reaper
in a weak-point comparison; 07 waits for settled targets and verifies real critical
hits rather than treating a miss as a damage comparison. Only final passing
checks support the results above. Every copy created for this revision was removed;
failures and final evidence remain under test-results. User saves/processes stay.

Still needed: blade/wave visual sync in first and third person, physical input,
natural falls/terrain, prolonged combat and balance, other-map respawn placement,
fresh-process Resume, natural retries, full matches and LAN. Startup alone does
not prove these work. See the [manual checklist](Manual-Checks-2026-10-27.md#augment-rework-ronin-and-ground-respawn-2026-10-26).

## Tone, coins and manual Ready: 2026-10-24/25

Installed in the live mods. Final Tone acceptance is `tone-input-movement13`.
A fresh native ordnance press with a full living enemy lock is required. Holding
a failed Q press while actual primary hits finish a lock does not launch rockets.
Normal Reaper marking/expiry, six/eight rockets, first-missile mark consumption,
fresh marks during the volley, primary overlap and target-loss completion pass.

The pod uses the native model/sequences and is parented to the native aiming
viewmodel. CAMERA_BASE did not follow the live aim frame; camera-parent position
checks alone missed that visual failure. Each sequence changes while detached,
then reattaches in the same frame with explicit local position/rotation. Actual
server launches drive the firing animation. The missile offset is matched to
the measured firing muzzle, rounded to world units; every rocket uses current
position, aim/pitch and wall clearance. A four-target kit volley launches all
32 rockets. Position, rotation and aim checks record 121 samples at 1,601.76
units/second. Reviewed aimed and moving hip-fire captures keep the pod at the
right shoulder, clear of the centre. Velocity/turning are scripted in the real
engine; physical dash/jump/Flight feel remains a player check.

Earlier Tone attempts remain failures or component-only evidence. A kit modifier
conflict was removed, moving fixtures now commit targets before leaving the
lock cone and wait for the actual volley to finish, and the client no longer
uses a separate estimated firing timer. Captures 06-08 failed visual review;
09's stronger eye-frame check caught the attachment mismatch; 10 caught a
reserved field-name compile error. Run 11 tracked correctly but cropped the pod
above the screen. Run 12 passed visual review; 13 also uses the measured muzzle.
Automatic pass flags from rejected visual runs are qualified in their records.

`uncapped-coins03` passes native client/shop transport at 5,001, 10,000, 65,536
and 16,777,217 coins, actual bank commands above 5,000, unchanged payouts/prices,
retry/bank rollback, repeat-failure guards and verified save/read. Money now
uses four bytes; HUD, shop and friendly status use the full balance. Arena keeps
its unrelated native limit. `uncapped-refund-model01` passes actual-price/mixed-
price refunds, large cash rollback, snapshot/card/reward rules, semantic backup
recovery and the existing native model suite. This model run does not test UI.

`ready-coins-write01`, `ready-coins-combat01` and `ready-coins-break01` pass in
separate processes with synthetic 10,001/70,101-coin saves. Both Resume phases
wait 80 seconds without enemies, a countdown, changed claims or repeated cash.
Waiting checkpoints retain the same wave and balance. Fresh Pilot/zero meter,
inventory, friendly/world state, retained XP, failed-write preservation, verified
leave and finished-run safeguards also pass.

`manual-ready02` passes the first two real native wave gates. Each waits 80
seconds, then starts only after a client Ready command. Fresh wave 1 gets no
free Titan; normal between-wave meter stays. Combat rejects Ready for the next
break. Reviewed captures show the native Ready prompt and no countdown. The
first run's temporary log-lock cleanup failure has a separate recovery record;
all temporary profiles and the synthetic records folder were removed.

Native results pass in `ready-summary-victory02` at 1080p and
`ready-summary-defeat02` at 720p. Reviewed captures show the native FD panel,
rank/unlock bars, Titan pages and Continue. Defeat also checks the older-save
footer and failed-save retry. Both keep the whole-run ledger/extra Aegis payment,
hold past the native transition time, return directly to Solo setup and block
Resume of a finished run. Initial parallel rechecks opened the frontend smoke
menu but never entered a map; those remain failures. Sequential checks using
the report runner's original launch settings pass.

Evidence is indexed under `.fd-preparation/test-results/fd-tone-coins-ready-2026-10-24`.
Original logs/screenshots remain in the existing FD Next, Resume, Catalog and
Polish result folders. Source/override hashes, the new override's pinned base,
asset/mod limits and whitespace checks pass. Physical controls, natural combat,
high-speed movement feel, retries, Save/Resume, full matches and LAN still need
player testing. Focused checks do not prove a natural full match.

## Less in-game text: 2026-10-24

The final native catalog runs are `text-1080-05` and `text-720-04`, using fresh
copies under `.fd-preparation/testing`. They check the actual 1920x1080 and
1280x720 menus, all 38 normal and six gold reward descriptions, styled text
bounds, equal shorter cards, matching selection rectangles, rerolls below cards,
short metadata, removed Pilot/gold footers and the blank Pilot sidebar with
different Pilot ownership states. Main descriptions, card art and existing
native fonts remain readable in the reviewed screenshots, including Titanless
and gold Legion/Northstar. The shop remains a fixed 4x3 grid; Titanless's full
benefits fit its existing card.

Native Aegis checks cover the exact `8 XP to rank 4` example, a small positive
fraction showing 1 XP, rank transitions, max-rank/stored-cap text, and 882 native
upgrade lock/tooltip checks across nine Titans. Rank 20 is not the native maximum:
it unlocks all upgrades, while rank 24 is the maximum. Saved fractional XP,
native thresholds and award rules are unchanged. The harness also waits for its
existing 60 native summary cases before quitting, retaining duplicate-award,
fractional contribution and permanent retry-XP checks.

Earlier attempts remain failures. `text-1080-01` produced no startup log inside
the sandbox; only that test-owned process was stopped after identity checks.
`text-1080-02` used rank 20 incorrectly for its max-rank test. `text-720-01` tried
reading native XP tables before a client had loaded them. `text-1080-03` and
`text-720-02` exposed a typo in the new test assertion. `text-1080-04` and
`text-720-03` passed the relevant UI/Aegis components but quit before the runner's
required native summary checks; the fixture now acknowledges those checks before
teardown. None of those failed attempts is counted as a full pass.

Logs, status files and screenshots are under
`.fd-preparation/test-results/fd-catalog-2026-10-14`; the text-cleanup evidence
index is under `.fd-preparation/test-results/fd-text-cleanup-2026-10-24`.
Source hashes/document links, native asset limits and whitespace checks pass.
Only custom strings/layout changed; no saving, progression or combat behavior
was changed. Player checks remain for physical selection, readability in normal
combat, the owned-augment list, natural saving/Resume, full matches and LAN.

## Tone, Legion and native results: 2026-10-24

Gold Tone's native combat checks in `combat-fixes31` passed zero/partial-lock
rejection, actual missile creation, clearing marks at the first launch, keeping
new marks during the volley, simultaneous primary fire, six-rocket completion
after target death and cleanup. The captured cockpit shows the native rocket
pod firing beside the primary. A real 40mm projectile damaged and tagged a
Reaper, and those marks expired after 15 seconds. This does not reproduce or
close the reported intermittent Reaper failure.

`combat-fixes32` is a complete passing Legion run. It checked 35-round normal
blasts and low-ammo rejection, normal Power Shot with its one-round requirement,
mode return, full native damage/knockback, free Core firing from 30 rounds, the
five-second firing ramp and 2x damage. Two actual Smart Cores blocked borrowed
powers during Core, cleared the tracked lock at expiry, and allowed the actual
numbered client input to activate Phase Dash afterward. All six normal and
extended-magazine ranks and the maximum fire-rate rank passed.

Earlier combat runs remain failures. They exposed conflicting ammo replacements,
an incorrect refill assumption and cooldown-table assertion in the fixture, and
the engine's 31-name weapon-mod limit. The final ammo modifier replaces an unused
two-round capacity bit; FD's 100/140-round bases only need multiples of four.
Static checks now enforce 31 names and every reachable FD magazine rank.
`combat-fixes31` passed Tone and both Core/key cycles, then failed the modifier
limit check; it is component evidence for Tone, not a complete passing suite.

Native FD results checks passed in fresh profiles: `native-summary10` at 720p
(defeat and forced failed-save retry), `native-summary11` at 1080p (victory), and
`native-summary12` at 720p (victory with native next-rank unlocks). They checked
occupied-Titan XP attribution, resumed ledger totals, extra/retained Aegis,
all nine Titan pages without duplicate awards, holding beyond the native map
timer, verified Continue directly to Solo setup and matching saved totals.
`native-summary13` passed the final 720p defeat rendering, difficulty/waves/credits,
older-save limitation footer, all nine pages, failed-save retry and direct return.
Screenshots were reviewed at 720p and 1080p. The final logs for `combat-fixes32`
and `native-summary13` contain no native script or compile errors. Source hashes,
72 dependency overrides, asset limits and changed runner syntax checks pass.

`native-summary-menu01` is only menu/footer assembly evidence; it does not prove
connected progression, rendering or saving. Earlier failed UI attempts exposed
typed callbacks, packet entry environments, early render timing and old custom
menu references; those issues were corrected before the connected passes.
Launch timeouts are retained as failures, not gameplay evidence.

Evidence: `.fd-preparation/test-results/fd-next-2026-10-18/` and
`.fd-preparation/test-results/fd-polish-2026-10-24/`. Runners stop only their own
verified processes and remove their disposable profiles. They do not play full
matches naturally. Physical controls, natural multi-target/Reaper combat, Core
interruptions and extended use, high ranks/caps, full matches and LAN still need
player testing. The older packaged ZIP below predates these changes.

## Solo distribution polish: 2026-10-24

Passing native checks in fresh disposable profiles:

- `report-native14` (1920x1080): report packet validation/assembly/rendering,
  normal XP to occupied Ion while Tone is queued, same-identity Resume ledger,
  retained extra Aegis payment, duplicate completion protection, verified final
  profile, report hold past the native map timer, Continue directly to Solo
  setup, matching report XP on disk and a finished run that cannot be resumed.
- `report-native16` (1280x720, seeded profile, defeat): all of the above, plus
  validated saved Aegis/credits/player level before server replication and a
  test-only failed terminal verification. Failure kept the report open and
  re-enabled Continue; retry verified the save and returned to Solo setup.
- Both final logs contain no native script/compile errors. Report screenshots
  were reviewed at both sizes. Each runner stopped only its verified owned
  process, retained log/save evidence and removed its disposable profile.

These fixtures call production progression/report functions. They do not play
five waves naturally or perform a full process-restart Resume. Native wave
retry rules are preserved by source inspection; natural acceptance remains open.

Earlier failed checks remain in the same evidence folder. They found profile
delta handling of a new optional report field, early menu registration and
unavailable UI progression tables, now corrected. `report-native11` exposed
late Titan HUD weapon-data lookups during disconnect: the earn-meter override
now stops those updates while the client leaves. `12` exposed the final return
destination, corrected before `14`. `13` stalled during map launch with an early
test observer and was stopped by verified PID. `15` replaced rather than wrapped
the native menu-open handler; that test-only mistake was corrected before `16`.

Installer checks pass with fake game files: WhatIf, fresh installation, refusal
to overwrite without Update, complete backup, preserved saves/root CFG files,
discarded stale generated runtime, untouched default profile/startup arguments
and a separate shortcut without forced display resolution. This does not prove
installation on another person's game setup.

The clean build validates six pinned archives and 70 upstream overrides. It
includes runtime legal text, the three upstream MIT notices, package credits,
original MIT and a permission-pending distribution flag. The private ZIP has
1,330 files, 121,699,529 compressed bytes and SHA-256
`2aa549b3a35540c1fa68cddee6c06a76385dead285210552d385034284c60b58`.
Every listed file hash was independently rechecked. Personal/runtime folders
are absent. Three unused EntityStatus bitmaps (~22.4 MiB) are excluded.

Evidence: `.fd-preparation/test-results/fd-polish-2026-10-24/` (native logs,
screenshots, saved test profiles and status JSON). The installer fixture and
clean-build/package verification are retained in the current chat's workspace.
No commit, upload, public release, hosted service or networking-setting change.

Remaining: natural five-wave victory, exhausted retries/defeat, full Save/Resume
across sessions, all nine Titans/high ranks/caps, physical controls and another
Windows installation. No FPS/CPU improvement is claimed without combat profiling.
Public redistribution needs TitanFramework/EntityStatus permission and review
of adapted native game material. Multiplayer/private-code hosting is deferred.

## Ion Laser Core dash and Borrowed Flight: 2026-10-23

`ion-core-03` passes with live development disabled in a fresh native profile.
The fixture uses real client Core, dash and numbered borrowed-ability input.
During the sustained Laser Core, Ion spends normal dash charges on the ground
and during Borrowed Flight without Afterburner. Both dash bursts reached about
700 units/second; Flight's cruise clamp did not suppress them. A different
borrowed attack remains blocked. Core expiry and primary ammo stay unchanged.

Flight starts and cancels through its assigned number while Core fires. Cancel
restores gravity and starts the normal 18-second cooldown. The fixture waits
through that actual cooldown, then starts Flight before Laser Core and confirms
both remain active. Canceling Flight keeps Core active; Core ends normally and
post-Core dash works. Saving remains enabled. Its own process ended and its
temporary profile was removed; user saves and processes were left alone.

Source/manifest/link and whitespace checks pass. The new Laser Core override's
base hash matches the pinned Frontier Defense archive. Its offhand lock and
other chassis/mode behavior remain native; cleanup releases only an acquired
dash lock. Evidence is in `.fd-preparation/test-results/fd-next-2026-10-18/`
as `ion-core-03-native.log` and `ion-core-03-status.json`. Earlier failures remain:
`01` found strict native-script table typing, now fixed; `02` confirmed the real
dashes and Flight but had a fixture-only string/float gravity readout error.

Physical controls, beam damage/aiming while moving, longer/extra-charge/Encore
Cores, death/ejection/execution, natural retries/Resume, full matches and LAN
still need player testing. Native input checks do not prove full gameplay.

## Normal starts and upgrade button backgrounds: 2026-10-23

`normal-start-04` passes in a fresh 1920x1080 native profile. Development stays
disabled while the fixture deliberately sets the old final-wave setting to 1.
The real connected match starts at wave 1 with fresh ownership/ranks and no
5,000-coin grant. Calling the disabled evolution helper grants nothing. Saving
remains enabled. The log contains no QuickTest startup or final-wave test message.

After those checks, only the disposable fixture gives cash for UI inspection.
All seven affordable plus buttons have visible backgrounds matching their click
areas. They hide on Augments and return on Upgrades. The native screenshot was
visually checked for background/border clarity, centered plus glyphs and fit.
The test's own process ended and its temporary profile was removed. Source
inventory/links and the unchanged native Armory comparison also pass.

Evidence: `.fd-preparation/test-results/fd-next-2026-10-18/normal-start-04-*`
and `fd_next_normal-start-04-upgrades.jpg`. Failed attempts remain there:
`01` stalled before logging in the sandbox; `02` found a UI bool-conversion
compile error, now fixed; `03` used an incorrect fixture assertion that treated
the normal empty saved-effect array as a grant. `04` checks the array length.

Hover/pressed feedback uses the same cursor bounds as purchases, with normal,
gold hover, pressed and dim unavailable colors. Mouse/controller feel, keyboard
navigation, 720p appearance, natural retries, manual Resume, full matches and LAN
remain player checks. This component pass does not replace those checks.

## Upgrade plus click repair: 2026-10-23

The supplied screenshot shows Upgrades. An actual Windows mouse click on its
magazine plus reproduced the failure in `upgrade-click-baseline03`: the observer
recorded the pointer inside plus 0, while native focus was `UpgradeSelect2`.
Cash stayed at 5,000 and the magazine rank stayed zero. The baseline restores the
old native click path only in a disposable copy and is retained as a failed run.
Earlier `baseline01/02` attempts failed while compiling the new observer fixture;
they do not prove the game bug.

The live input handler now checks the visible plus area on press and release,
validates its menu/run/type/rank before sending one purchase, and ignores canceled,
unaffordable or maxed clicks. Keyboard/controller share the single input path;
old duplicate native click handlers were removed. The click area covers the drawn
glyph, clicking selects the matching description, and commands explicitly use
`cmd fd_rl` to reach the server. Layout, prices, saves and normal purchase rules stay.

`upgrade-click-fixed01` passes at 1280x720 with real mouse input through the
rendered game. Each of the six upgrade plus buttons buys one 200-coin rank;
the squad plus buys once for 1,000. Four more fire-rate clicks reach rank 5 and
leave exactly 2,000 coins. Clicking its maxed area and releasing a magazine press
outside make no purchase. After the test sets 199 coins, a gray plus also makes
no purchase. Server records confirm the exact ranks, squad ownership and cash.
The fixture prepares/observes only: it does not invoke purchase callbacks or send
purchase commands. The test's own process ended and its profile was removed.

`upgrade-click-fixed02` also passes at 1920x1080 using actual Windows mouse
clicks. All seven buttons select the matching description and make exactly one
purchase each. The repeated fire-rate clicks, maximum-rank guard and 199-coin
guard pass again. Native screenshots record every clicked button and rank step;
`fd_next_upgrade-click-fixed02-plus6-1.jpg` shows all seven first purchases and
the correct 2,800-coin balance. Its status confirms a pass and profile removal.

Evidence is under `.fd-preparation/test-results/fd-next-2026-10-18/`.
Keyboard/controller navigation and full-match/LAN player checks remain separate from this
actual mouse purchase test.

## Legion full Power Shot damage and knockback: 2026-10-23

The user explicitly requested full close-range Power Shot base damage and its
knockback for the stronger shotgun mode. The live generated modifier now uses
200/50 ordinary near/far damage and 2,000/2,000 Titan near/far damage, matching
the native close-range Power Shot modifiers. Its actual blast uses the native
`DF_KNOCK_BACK` flag. The 16 pellets, spread/range, animation, ten-round cost,
0.2-second charge, repeat timing and Smart Core behavior stay the same.
The asset generator retains these changes when rebuilding the live source.

The reusable native comparison checks all four settings against a normal
close-range Power Shot, then fires each attack at a real enemy and checks damage
and the knockback flag. It also retains the existing firing/ammo/mode-return and
Smart Core checks. The first comparison attempt failed because its direct call
did not wait for Legion's required aiming/spin-up state; that fixture was fixed.
Its failed evidence remains under `legion-full-powershot01` in
`.fd-preparation/test-results/fd-next-2026-10-18/`.

`legion-full-powershot02` passes the direct comparison: normal close-range Power
Shot and the stronger shotgun each deal 2,000 damage to the controlled Titan,
and both hits carry native knockback. All four base damage settings match. The
existing native ten-round firing, normal Power Shot/mode return and Smart Core
free-ammo/five-second ramp/2x damage checks also pass.
The complete `02` run is retained as failed: a later Railgun comparison hit only
body parts and could not obtain a native weak-point hit. It is not a passing
full-suite run. The focused Legion rerun uses `-EvolutionLegionOnly`; no live
Railgun behavior was changed for this follow-up.

`legion-full-powershot03` passes the focused native Legion suite. Both actual
attacks again deal 2,000 damage with knockback; base settings, approximately
0.5-second repeat firing, ten-round ammo use, normal Power Shot/long-mode return,
Smart Core free ammo/ramp/cleanup and the NPC/save checks pass. Its own process
ended and its temporary profile was removed. Source/manifests and whitespace
checks pass; upstream overrides are unchanged.

Visible knockback, combat feel and balance still need player testing.

## Shop, gold Titan rewards and balance: 2026-10-23

Installed in the live local mods after the user approved implementation. The
supplied Upgrades layout uses a left description/owned-total panel and two
columns of purchase tiles. Augments uses five categories and a fixed 4x3 grid.
Gold rewards grant two effects for one Titan, stay out of the shop and normal
category counts, and use normal fallback cards when the gold pool is small.

Fresh-copy native evidence is under
`.fd-preparation/test-results/fd-next-2026-10-18/`:

- `rework-evolutions14`: full twelve-effect suite passes, including real Legion
  shotgun/Power Shot input, free Smart Core ammo and firing-time ramp, native and
  borrowed Laser Shot hit/miss grants with gain modifiers, Scorch recovery,
  simultaneous Tone attacks, faster Ronin sword swings, delayed missed-swing
  Arc Waves and cancellation, both Core bonuses without penalties, actual Phase
  Dash fire, Flight/Salvo impacts, persistent Tripwire lifecycle and nuclear
  ejection/kill credit. The later charged Railgun bonus correction is checked
  separately below.
- `rework-native07`: gold timing/grants/fallback, nine actual Titan primary gun
  rates, old-save compatibility and real intermission Save and Leave pass. Its
  hidden-menu captures did not prove rendered layout; later runs opened the shop
  through actual navigation.
- `rework-combat08` and `rework-720-15`: real shop navigation, all seven upgrade
  tiles, current totals/focus descriptions, all five fixed-grid categories and
  real combat Save and Leave pass. Saved records retain all twelve effect flags,
  rank 5, spent cash and the claimed reward; manual Resume remains available.
  The 720p captures were visually reviewed. Long names and descriptions fit;
  owned/locked cards are gray. Final rank markers use a native circle image.
- `rework-weakpoints18`: corrected Railgun hook runs after native charged damage.
  Actual native weak-point bolts deal 825 -> 1,072.5 to a Titan and 750 -> 975 to
  a Reaper, exactly 1.3x. Infantry is excluded by the target check. The world
  suite, delayed Arc Wave/cancellation, Tripwire lifecycle and Titan-only nuclear
  ejection/kill-credit checks pass again. Fresh targets and a fixed charge level
  avoid comparing different charge or moving weak-point poses.
- `rework-final19`: 720p native circle rank markers are visible and were visually
  reviewed. A partial older Titan bundle gains only its missing effect; replaying
  its reward claim grants nothing twice. The final intermission Save and Leave
  path returns to the frontend with the same saved ownership/cash/rank and manual
  Resume available.
- `rework-final20`: final 1080p layout and gold-card captures were visually
  reviewed. All fixed-grid, partial ownership, repeated-claim and save checks
  pass, including duplicate pending gold cards becoming normal fallback cards
  rather than cash. Real combat Save and Leave again returns with verified
  records and manual Resume available. The temporary profile was removed.
- `rework-catalog21` (catalog runner): reusable 720p component checks pass for all
  38 card names/descriptions, the fixed grid, exact price/affordability boundaries
  for six upgrades and the squad, owned-card input, current bonus text and all
  normal reward descriptions. This component run does not prove rendered frames;
  the actual in-match captures above provide the separate visual review.

The shop asset generator checks the engine's 31-name weapon-mod budget and that
every reachable Legion/Monarch magazine increase still has its required bits.
Repeated generation produces identical source. The live source manifest and
documentation links are checked with `tools/verify_source.py`. Upstream override
files were not changed by this rework.

### Reported Save and Leave crash

The user confirmed `nslog2026-10-22 21-53-47.txt` and
`nsdump2026-10-22 22-04-27.dmp` in the live profile's logs, and recalled Save and
Leave. The first failure is `server.dll + 0x30312`, reading address `0x38` after
pause/dialog activity. The dump points to a null structure access in the script
VM. It does not contain enough function data to identify the script that caused
it. This is separate from the earlier NPC Legion null-return script error.
`tools/inspect_minidump.py` retains a read-only module/exception/stack reader.

The original failure has not been reproduced or confirmed fixed. Real Save and
Leave tests pass from intermission and combat checkpoints with evolved world
equipment present. The leave path now logs capture/progress/run/cleanup stages,
ends when its player is destroyed, and clears active custom effects only after
the records verify, before native disconnect. Saving and manual Resume remain
enabled, and live saves/permanent progression were not changed by tests.
The crash task remains open for natural player reproduction and a new log/dump.

Failed checks remain retained as failures. Earlier compile, native modifier-limit,
shotgun timing and weak-point fixture failures led to corrections; a failed
weak-point test also caused a secondary `client.dll + 0x3cba7` shutdown crash.
That does not reproduce the original server fault. Disposable profiles and their
own processes are removed after collecting evidence; user processes stay alone.

Physical inputs, animation feel, natural rewards/rerolls, full matches, retries,
manual Resume and LAN still need the [player checks](Manual-Checks-2026-10-27.md#shop-and-stronger-rewards-2026-10-23).

## NPC Legion firing crash: 2026-10-22

The live Homestead Easy wave-5 failure at 19:00:19 starts with a server script
error in `OnWeaponNpcPrimaryAttack_titanweapon_predator_cannon`, line 332.
The evolution wrapper compares the native NPC callback's `null` result with
zero. Native NPC firing already calls the shared primary callback and does not
return its shot count. This affects friendly and enemy Legion NPCs even when
the player has not enabled evolutions. The later access violation at 19:00:20
is in `client.dll + 0x3cba7`, during shutdown after that script error.

The live script and asset generator now keep the original NPC callback intact.
Player shotgun and Smart Core firing tracking stay in the shared primary hook,
without a second NPC wrapper. The reusable evolution fixture now checks friendly
and enemy NPC firing, its native return value, repeated bullet damage and absence
of player evolution ownership. `evolution-npc-baseline01` reproduces the exact
null comparison in an isolated copy of the old code and remains a failed run.
`evolution-npc-fixed01` passes friendly/enemy NPC firing and the complete twelve
effect suite without script errors or a crash. Both disposable profiles were
removed, and their own processes ended. Source/manifests, generated weapon limits
and whitespace checks pass. Evidence is under
`.fd-preparation/test-results/fd-next-2026-10-18/`; the original live log is
`R2NorthstarSoloFD/logs/nslog2026-10-22 18-55-16.txt`.

Natural final-wave combat still needs player testing. No live saves were changed.

## Titan evolutions: 2026-10-22

Twelve effects are installed behind separate run flags and development commands.
Acquisition, normal-augment parents, prices and shop offers remain deferred.
New Starts have no flags. Old records without flags remain valid. Normal offers,
category counts, borrowed keys, saving and manual Resume remain in place.

`evolution-full04` passes the combined connected native suite in a fresh
Homestead Easy profile, without script errors or a crash:

- Ownership, old-record validation, fresh Starts, duplicate guards, and a real
  checkpoint JSON write/read with trap health, order and rearm time retained.
- Legion's native primary input fires repeating ten-round shotgun blasts,
  restores the remembered long mode and returns from ordinary Power Shot.
  Controlled Smart Core timers/native free-ammo mods verify the five-second
  firing ramp, pauses, 2x damage and reset.
- Native and borrowed Laser Shot callbacks verify hits, misses, base +50 points,
  once-only Conduit/meter multipliers and Core storage. Scorch's real thermite
  verifies immunity and 10% shields/sec with Tempered Plating. The native damage
  pipeline verifies Heat Shield healing and its shared per-second cap.
- Tone's native offhand input allows simultaneous primary firing and completes
  all six faster Tracker Rockets after target loss. A missed Sword Core swing
  creates one damaging Arc Wave. Real Phase Dash creates ground fire that expires.
- Actual Flight Core missile collision creates repeated cluster damage. Actual
  Salvo Core input/impacts verify effect execution, 1.5x model scale,
  unchanged projectile bounds and 1.5x explosion damage/radii.
- Tripwire crosses twice with a ten-second inactive period and exactly 1,500
  unmodified Titan damage per activation across all three pylons. Fourth-set
  replacement, friendly immunity, enemy destruction, Titan replacement and
  combat-start retry reconstruction pass.
- A real Railgun bolt hits native weak-point hitbox 33 and causes native nuclear
  ejection, death and exactly one Titan kill credit. The fixture makes only a
  native critical projectile lethal by increasing its damage; it does not forge
  the critical flag. Ordinary body kills and doom-only hits do not trigger it.

The accepted run uses the live evolution code. Test-only input callbacks,
projectile observations, controlled targets and Core timers are confined to the
copy. Earlier `evolution-full01`ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Å“`03` and compile/combat/world attempts retain
failure results; they are not acceptance runs. The passing profile was removed.

`evolution-regression01` passes the existing native catalog model, including 38
augments, retired-record compatibility, nine chassis, Pilot ordnance, ammo,
prices, once-only actual-price refunds and checkpoint records.
`evolution-regression03` passes the native augment/damage checks on all nine
chassis, normal cooldown slots, defensive effects and the one-time retry refill.
The earlier regression found a legacy build context without `shared`; evolution
queries now treat that context as having no evolutions.

Evidence stays under `.fd-preparation/test-results/fd-next-2026-10-18/`,
`fd-catalog-2026-10-14/` and `fd-augments-2026-10-09/`. Failed compile, combat and
world attempts remain failures. Disposable copies are removed after each run.
The asset generator reproduces the same live files; weapon mod/entry limits pass.

Player testing still covers physical B/custom controls, natural weak-point kills,
visible intensity, balance, all native kit/Aegis/Core combinations, deaths,
natural retries, frontend Save and Leave / Resume, other maps, crowded volleys,
full matches and LAN. Controlled source/input checks do not prove those cases.

## Permanent friendly Titan buff: 2026-10-21

The live friendly replacement delay is now 30 seconds in all runs. Initial and
retry deadlines remain immediate. Resume accepts older saves with waits up to
60 seconds, then caps each restored wait at 30 seconds. Shorter waits remain.
The legacy timer model and HUD fixture now expect 30 seconds. Source/manifests
were checked; no native game check was run for this small balance change.
Earlier 60-second results below describe the previous version. Natural combat,
replacement timing, retries and old-save Resume still need player testing.

## Temporary final-wave testing: 2026-10-21

`final-wave05` passes native connected checks in a fresh copied profile: Homestead
starts at wave 5/5 with exactly 5,000 run coins, fresh ownership, no skipped-wave
rewards, two Easy retries and saving enabled. The normal reward command claims
one choice, the opening shop starts, and a 200-coin upgrade leaves 4,800 coins.
Intermission checkpoints validate and save/read verification passes. Calling the
manual Resume setup with the test setting still on retains the 4,800 coins and
upgrade rather than creating another test balance. The test copy was removed.

Evidence stays under `.fd-preparation/test-results/fd-next-2026-10-18/` as
`final-wave05-native.log` and `final-wave05-status.json`. Failed earlier checks
are retained: `01` could not initialize under restricted process access; `02`
found a missing shared test function; `03` omitted the native reward-open command;
`04` checked the shop state before the game entered it. The repaired fixture waits
for that state, and failures remain failures. Source/manifests also pass validation.

This checks connected components on Homestead Easy. Physical shop input, natural
final-wave combat, failed-wave retries, actual Save and Leave / frontend Resume,
other maps/difficulties, normal-start switching and LAN remain player checks.

## Wave payout balance: 2026-10-21

The base between-wave payout now uses `floor(playlist base * 4 / human defenders)`
with the divisor clamped to 1ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œ4. The count includes dead Militia humans and excludes
NPCs and player bots. Count and payment use one roster at payout time. Other cash,
bonuses, shop prices, refunds, transfers, native late-join catch-up, final-wave
finish behavior and the 5,000-coin wallet cap are unchanged. No save migration or
retroactive payment is added.

`wave-payout04` passes native connected component checks in a fresh copied profile:

- Exact 1/2/3/4-human calculations, custom-base rounding and count limits; actual
  solo roster counting with NPC Titans excluded.
- Easy supplies a 700-coin base, overriding the script's 600 fallback. The real
  native bonus sequence pays 2,800 base plus 100 MVP, or 3,100 with all three native
  100-coin bonuses. The multiplier preserves each playlist's configured base.
- Ordinary cash and 250 combat coins stay unscaled; Armory and custom shop prices
  stay unchanged. Retry removes failed-attempt cash and its bank transfer, keeps
  the completed payout and does not grant more money on repeated failure.
- A full valid checkpoint writes and reads back with the same cash balance;
  save/read does not pay again. The wallet still clamps to 5,000.
- Source/runner syntax checks and a fresh pinned dependency build pass. All 32
  live save/permanent-profile files have unchanged hashes. Test-owned processes,
  profiles and build output are removed.

Evidence: `.fd-preparation/test-results/fd-wave-payout-2026-10-21`. Failed runs are
retained: `01` exposed missing test-only private-helper exports; `02` incorrectly
assumed the fallback 600 was the native playlist base; `03` passed native payments
and rollback but used a mismatched simulated wave number in its checkpoint check.
These failures are not acceptance passes.

Real multi-human LAN counting/join/leave, natural retries/Resume, cap pressure and
full-match purchasing balance remain player checks. This does not add LAN saving.

## Arc Trap Resume fix: 2026-10-21

The live Homestead wave-5 log failed twice while `FDRL_CreateArcTrap` tried to
give `mp_weapon_arc_trap` in equipment slot 3 with that class already in the
carried inventory slot. Reconstruction now reuses the existing offhand weapon;
its entity, ammo, mods and inventory metadata remain. The temporary-launcher
path stays for owners without an equipped Arc Trap. Existing saves, including
matching carried/deployed IDs, are preserved rather than deleting either record.

Evidence: `.fd-preparation/test-results/fd-arc-trap-2026-10-21`.

- `arc-baseline02` reproduces the exact native duplicate-slot error with the old
  give behavior restored only in its disposable copy. This is a failed diagnostic
  run, not an acceptance pass. `arc-baseline01` failed sandbox startup without a
  game log; its own process was identified and stopped, and its copy was removed.
- `arc-write01` passes temporary launchers with empty/occupied equipment slots,
  reused carried launchers with spent ammo, failure cleanup for both paths,
  exact carried entity/mods/metadata, unchanged main guns/selection and idempotent
  multi-trap restoration. Verified Save and Leave, injected write failure and the
  valid backup also pass.
- `arc-combat01` passes fresh-process combat Resume, two deployed traps plus a
  sentry and mixed carried inventory, matching carried/deployed IDs, repeated
  JSON world restoration, wave-start cash/retries/claims, retained permanent XP
  and verified exit.
- `arc-intermission01` passes fresh-process Resume with the carried Arc Trap
  selected before world restoration, matching the reported slot conflict. Trap
  IDs, pose, owner, reward, round and cooldown checks pass, along with mixed
  inventory order/metadata, repeated restoration, intermission state, finish,
  Abandon and replacement confirmation.
- Source verification, PowerShell syntax, diff whitespace and a fresh pinned
  dependency build pass. All 31 live run/permanent-profile files have unchanged
  SHA-256 hashes. Test-owned processes/copies and synthetic Records are removed;
  evidence and reusable tests remain.

The actual player save was not loaded by a test. Player checks remain for the
reported Homestead wave-5 Resume, physical trap use/pickup/deployment, natural
retries, full matches and LAN. No LAN saving support is added.

**Augment revision, 2026-10-21:** the live pool has 38 IDs: Defense 9, Mobility 7,
Firepower 10, Core 7 and Pilot 5. Removed augments stay valid in old save records
but have no active effects. Titanless migrates from shared to Pilot ownership.

- `augment-revision-model06`: final catalog/save/refund checks, including old
  actual-price paid records for all three retired augments and Titanless. Also
  checks stale cards, acquisition order with a combo/Battery Raider, duplicate
  limits, earlier ownership, cash rollback, mixed-price checkpoint recovery,
  nine-chassis 70% Combat Strafe and 96 Pilot ordnance cases.
- `augment-revision-native05`: first-doom shield refill/deduplication, 30% ordinary
  doomed shield/HP protection, multiplicative four-Defense reduction and unchanged
  native doom drain on seven native Titans. Archon/Brute4 NPCs immediately destroy
  themselves through native auto-eject; no resurrection occurs. Their player doom
  timing is still manual. Second Wind, Shield Gate and normal retry refill pass.
  The retained direct Repair helper probe is not an active Field Repair effect.
- `augment-revision-menu01`: all 38 native menu cards, reward/shop text agreement,
  categories, prices, glyphs and relative bounds. This is a component pass without
  rendered frames or physical mouse/controller input.
- `augment-revision-player02`: real Solo launch and player Titan; 1.5x positive
  Core gain once, unchanged restored charge, Combat Strafe/ammo, movement/wheel
  checks, Core Guard stacking and instant/Encore Aftershock pass. The focused
  `-AugmentRevision` switch separates this from old menu/profile probes.
- Native asset limits and source checks pass; a profile built from pinned archives
  reproduces live overrides. No upstream files changed for this augment revision;
  the existing 67 dependency overrides remain. Five local mods are retained.

Failed attempts remain failures: sandbox runs `model01`/`native01` stopped before
map/script checks and hit process-inspection limits; `model02`/`native02` and
`model03`/`native03` found and fixed two typed-script compile errors. `model04`
needed a pending reward in the stale-card fixture. `native04` needed to test HP
damage after native post-doom invulnerability. `player01` failed an older synthetic
Armory-return assertion before its player checks; focused `player02` passed, and
that old navigation test is not claimed as a pass. Evidence and the local report
are under `.fd-preparation/test-results/fd-augment-revision-2026-10-21`; original
catalog/native/shared logs stay in their runner result folders.

Player checks remain: Last Stand balance with Defense, Shield Gate and Melee
Repair; actual executions/destruction/life resets, custom player Titans, natural
movement/Core earning, old-run Resume, failed-wave refunds, controls, full matches
and LAN. No startup/component check proves those gameplay results.

**Monarch native missile volleys, 2026-10-21:** native input reproduced six completed
locks but only five actual missiles against a surviving target, with shots still
pending. Burst-total protection alone was insufficient. The player Monarch offhand
now preserves the starting budget and uses a bounded continuation through the
original native firing callback for only missing committed shot indexes. It keeps
native six/twelve capacities, partial locks/charge, damage, charge and entry checks.
Duplicate indexes cannot add missiles; recovered volleys clear their pending state.
Other owners and modes use the original callback. The borrowed power remains ten.

`monarch-missiles-native10` passes fourteen actual native-input/projectile cases:
six/twelve capacities, alive/repeated/turn-away/lost targets, partial locks, partial
charge and unguided volleys. Partial cases fired two lock shots and three/six shots
from partial charge. Empty pending state, recharge, unchanged primary ammo/native
offhand and saving enabled also pass. Its disposable profile was removed.
`monarch-borrowed-regression01` also passes: ten-shot full and target-loss casts,
partial locks/charge, infantry/drone/multiple locks, exact guns/ammo and recharge.
All follow-up copies were removed. Source checks pass 253 local files and 67
dependency overrides. Traces and failed diagnostic attempts are retained under
`.fd-preparation/test-results/fd-next-2026-10-18`; the report is under
`.fd-preparation/test-results/fd-monarch-missiles-2026-10-21`.

Player checks remain: physical controls, natural combat, recovered-shot timing and
presentation, Rearm, Core/body/death interruptions, retries, Save/Resume, full
matches and LAN. The component tests do not prove those gameplay results.

**Nine borrowed powers and missile fix, 2026-10-20:** new ownership is capped at
nine borrowed Titan powers. Native abilities, passives, backup guns and Pilot
powers remain separate. Usable powers use keys 1, 2, 3... in acquisition order
without gaps; Shift-number bindings are removed. Older over-cap ownership is
preserved, with only the first nine acquired borrowed powers active.

`powers-nine-model02` passes native cap, paid/free eligibility, gap-free compatible
keys, retry gap closure, legacy ownership preservation and the existing native
missile assets, prices, refund and combat/intermission checkpoint record checks.
`nine-missile02` passes connected missile use: ten actual new projectiles after
destroying a fully locked target after shot three; full single/multiple targets,
infantry/drone targets, partial locks and three shots from partial charge; exact
three-gun ammo/ordnance return and independent recharge. The committed volley is
latched at firing start and protected from native fallback burst shortening.
These checks use copied profiles and do not modify the user's live saves.
`nine-hud03` (1920x1080) and `nine-hud04` (1280x720) pass the native HUD check, including all nine rows,
full text bounds, square native icons, ready/active/cooldown/missile/Core states,
scoreboard hiding, tenth-power rejection and Pilot/Titan/removal transitions.
Reviewed captures at both sizes clear the minimap and native ability controls.
The copied profiles are removed, including the earlier interrupted `ability-hud15`
copy. `nine-hud01` failed on a test-only missing export; `nine-hud02` failed because
its test wrongly expected Pilot powers to start at key 1 instead of 4. Both were
corrected in the disposable test harness; their failed results remain recorded.
Logs, status and captures are under `.fd-preparation/test-results/fd-next-2026-10-18`;
the combined report is under `.fd-preparation/test-results/fd-nine-powers-2026-10-20`.
Physical input, combat readability, natural
target deaths, interruptions, retries, full matches and LAN remain player checks.
Source verification passes 253 local files and 67 dependency overrides.

**Salvage Drones follow-up, 2026-10-20:** `salvage-five-20261020-03` passes
native five-unit friendly spawning and 30-second expiry in a fresh copied profile.
The existing shared-state model checks also pass and startup reports saving=true.
Source verification passes 251 local files and 67 dependency overrides after the
two deliberate source changes. That earlier check covered the drone change only.
All three disposable profiles were removed. Logs, status and cleanup records are
under `.fd-preparation/test-results/fd-salvage-2026-10-20`. The first two sandbox
attempts did not complete startup; their process identity checks were unavailable.
They are failures, not gameplay evidence. The successful run used the normal
isolated runner outside the sandbox. Actual Titan-death triggers, drone combat,
balance, retries and Save/Resume with survivors remain player checks. The updated
five-drone checkpoint fixture has not been rerun in this follow-up.

**Installed revision; verification completed 2026-10-20:** the complete
[save/Monarch/balance revision](../design/FD-Roguelike-Plan.md#save-monarch-and-build-balance-plan-2026-10-19)
installs 500-coin augments, 200-coin points, fixed Monarch stats without Core health
healing, buffed tier-3 missiles, the compatible ten-missile Firepower augment, and
manual Save and Leave/Resume with Mortar Hunter checkpoints. Existing saves,
permanent XP, actual-paid refunds and normal retries remain supported. Manual
controls, crowded combat, balance, full matches and LAN combat remain player checks.
LAN saving and the twenty-wave schedule remain deferred.

`balance-complete-model12` passes native model, disk and asset checks: 41 IDs,
compatibility for nine chassis, exact timing/radius and six/twelve native capacities,
ten/partial borrowed projectile budgets, legacy Monarch cleanup, native upgrades,
fixed capacities, and original-price refunds.

`balance-catalog-native03` passes the full connected suite at 1920x1080: both
price modes, all five rows/ranks, exact affordability boundaries, duplicate/capped
purchases, paid-price ledgers, cash/bank rollback and earlier sentry/Arc Trap/carried
inventory/charge restoration without duplicate refunds or equipment. All 41 native
shop/reward cards, 500/200/1,000 price displays, category/scroll behavior and 882
native Aegis button/threshold/tooltip checks across nine Titans pass. Reviewed
captures show the missile shop/reward text and the expanded Firepower list without
clipping. The approved layout is retained. Physical input and further resolutions
remain player checks.

`balance-player14` passes the full connected combat-component suite on 2026-10-20:
real client-command missile input, ten actual no-lock projectiles, ten single-target
locks/projectiles against a Titan, Mortar Spectre and rocket drone, ten total shots
shared across two locked targets, partial locks and three shots from partial charge.
Three guns return with exact ammo; native ordnance and independent recharge remain.
Twelve normal native Monarch Cores cover selected and later ID-7 grants, nine unique
upgrades, exhaustion without custom stat growth or health healing, full normal
shields, correct charge spending, free half-shield Encore and independent Second Wind.
The later grant retains Missile Racks and exactly 0.6 charge debt from a Salvo with
48/120 ammo. Salvo reports a charge windup but its recharge uses ammo; conversion
now reads the ammo fraction. Charge restoration follows ammo restoration.
The disposable fixture removes incidental friendly Titan attackers; targets remain
damageable and the moving drone is tracked. Invulnerable targets are rejected by
native targeting. Physical held-key/mouse input is a player check.

Three serial fresh-process continuation stages pass: `balance-resume-write03`,
`balance-resume-combat01` and `balance-resume-intermission01`. They cover verified
Save and Leave, frontend/manual Resume, failed run/permanent writes, valid backups,
old Monarch normalization, fresh Pilot/loadout rules, newer permanent XP, purchased
equipment, combat-start versus intermission state, and once-only cleanup/exit.
Mortar squad tests restore four at combat start or two damaged units between waves,
preserve owner/HP/positions and the wave marker, avoid duplicates on repeated
restoration, and refill only at the next new wave. Live saving was enabled after
these stages passed; there is no automatic saved-match entry.

Failed iterations retain their logs/status and are not counted as passes.
`balance-catalog-native01` used an invalid synthetic sentry health value;
`native02` raced the real first-wave freeze during controlled equipment setup.
The corrected fixture waits for wave startup, requires its child to complete and
the runner waits for the final card-presentation marker, not the earlier price
marker. Earlier player checks exposed unlocked-burst counting, partial-release
latency, moving targets, incidental executions and invulnerable-target rejection.
`balance-player11` passed but its zero-charge fixture did not prove partial Salvo
conversion; `player14` requires the genuine 0.6 debt described above. Test
copies and their owned processes are removed. Results are under
`.fd-preparation/test-results/fd-catalog-2026-10-14`, `fd-next-2026-10-18` and
`fd-resume-2026-10-12`. The final summary and build receipt are in
`.fd-preparation/test-results/fd-balance-complete-2026-10-19`.
Source checks pass for 251 local files and 67 unchanged upstream overrides; native
Armory and weapon-mod limits pass. No upstream source changed.

## Earlier price-only slice: 2026-10-19

This section records the earlier partial implementation. The complete revision
and later evidence above replace its open implementation status.

The augment default is 500 and all five point rows use 200. Server affordability,
UI payloads and retry records read the same current prices. A point payment and
its ledger now use one captured cost. Existing original-price refunds stay in
place; no old payment is repriced or refunded just because the price changed.
Mortar Hunter squads remain 1,000 and native Armory prices/effects stay unchanged.

`balance-prices-model02` passes in a fresh native dedicated profile. It verifies
normal/testing prices, a real disk/JSON checkpoint containing both 750/300 and
500/200 payments, exact 1,750-coin refund once, unchanged source records, retained
free claim, semantic backup recovery and finish markers. The wider catalog model
also passes its pool, category, ordnance, native asset and earlier refund checks.
The sandboxed `balance-prices-model01` failed during startup with
`EXCEPTION_INVALID_HANDLE`; its cleanup needed unsandboxed CIM access. That failure
and the passing retry are retained under
`.fd-preparation/test-results/fd-catalog-2026-10-14`. Their test copies are removed.

The reusable connected fixture now covers both modes, all five rows/ranks,
199/200 and 499/500 affordability, duplicate/capped payments, actual-paid ledgers,
all 40 card price labels, point text/buttons and the unchanged squad boundary.
`balance-prices-native01` timed out at the hidden frontend before reaching
connected purchase/menu checks. It is a failed integration run, not a payment or
UI pass. Its log/status are retained beside the model results; its process and
temporary profile are removed. Physical purchases, natural retry/bank rollback,
five-wave balance, full matches and LAN remain player checks.

Source verification passes 249 local files and 67 existing upstream overrides;
Git allowlist, documentation links, runner fixtures and diff whitespace checks
pass. The local-source manifest is refreshed. No upstream source changed.

[Recent history](README.md) retains newer implementation records.
On 2026-10-18, archived history documents and raw test/game logs dated through
2026-10-11 were removed. Older results below are historical summaries; deleted
logs are no longer retained evidence. Test summaries, status files, screenshots,
crash dumps, newer logs and reusable tests remain.
Use [README](../../README.md) for current status.

## Farther-right stat rows: 2026-10-19

The player requested another rightward adjustment. Default friendly Titan rows
now have a scaled 30-unit right margin, keeping their height, custom positions
and native information-card priority. `stats-right-1080-06` passes the existing
native Pilot/Titan, screen bounds, scaling, migration, toggle and lifecycle checks.
Reviewed 1080p captures show the farther-right rows without clipping, the card
covering them in both views, and the stats returning after it closes. The repair
hint/use check also passes. The owned process and test copy are removed. Source
verification passes 249 local files and 67 upstream overrides; diff whitespace
checks pass. Combat readability and further resolutions remain player checks.

## Stats-only HUD, free drone repair and Legion investigation: 2026-10-19

The friendly Titan HUD now has no heading or background. Its invisible layout
anchor places the first row at the native information-card origin in both views.
The native card keeps its own renderer and style. A small visibility bridge hides
only rows intersecting that card while it is displayed; they return after it
closes. This avoids VGUI text drawing through cockpit RUI. Custom coordinates,
the saved toggle, names/roles, numeric resources and overhead Titan plates remain.

`stats-priority-1080-05` passes the native Pilot/Titan, bounds/scaling, old-default,
custom-position, toggle, damaged/destroyed/replacement and Aegis menu checks.
Reviewed captures show the native card without stat text through it, then returning
stats and the native **Press E to repair Mortar Hunter Drones** hint. Native use
dispatch repairs a damaged partial squad to four full-health drones. The separate
drone variant suppresses its floating name/owner plate. There is no repair prop or
world repair label. Physical use input and further resolutions remain player checks.

`squad-repair-wave01` passes the actual shop callback/payment, affordability,
duplicate guards, free partial/health-only/full-wipe repairs, once-per-new-wave
restoration, existing-body preservation, paid refund/removal, earlier count/HP/
position retry restoration and repeated-request/cleanup guards. A retry remains
the same wave and does not add another automatic refill. New-wave restoration
runs before the combat-start snapshot. Review also caught the need to reuse the
missing flight sector when repairing a middle drone; survivors must not share a
sector with a replacement. `squad-repair-final02` passes the full lifecycle again
with a middle drone removed, distinct replacement flight sectors and native use
dispatch. Its reviewed 720p capture shows the high stat rows, native E repair hint
and no drone world labels. Reconnected owners also receive the use binding;
actual reconnect and LAN play remain player checks.

Legion's intermittent player failure is **not reproduced or marked fixed**.
`legion-spin-baseline06` passes 21 native casts: seven borrowed attacks/shields
while idle, fully spun up and firing. Native zoom and ammunition consumption
confirm those minigun states. `legion-transition-final04` passes 21 more casts
through the normal client number-key command path during early spin/firing and
an active native Gun Shield. Shield setup uses the actual native callback after
the previous effect ends; this is not physical offhand-key proof. The original
minigun body is retained. An empty slot 18 correctly rejects without a cooldown,
and the new trace records that reason with native/tracked Core state. This is a
possible mechanism to distinguish, not a diagnosis of the player's failure.

The player confirmed failed presses have no cooldown and occur outside Smart
Core, and asked to retain the Core restriction. It is unchanged. Recent installed
logs have no script or borrowed-model deployment errors. `[FDRL-POWER]` now logs
Legion client key slots and server rejection reasons, including busy contexts,
shields, leftover carriers, native offhands, cooldowns, Core locks and unassigned
slots. A natural failing press is still needed to identify the cause. No cast
timing, Core rules or ability effects were changed on an unconfirmed hypothesis.

Earlier failed results remain failed: `legion-spin-baseline01` through `05`
caught compile/fixture errors; `legion-transition01` caught a fixture type error;
`legion-transition02` and `final03` failed Gun Shield setup, not borrowed casts.
The first three stats-only visual trials did not establish tooltip priority;
their script checks are separate from their failed visual review. The resource
overlay trial `stats-overlay-1080-04` failed native HUD creation and was removed.
Only each runner's verified process and copied profile are removed. Results stay
under `.fd-preparation/test-results`; physical controls, combat, full matches and
LAN remain player checks. Run saving/resume stays paused and normal game retries
are unchanged.

Final source verification passes 249 local files and 67 upstream overrides. A
fresh profile build verifies all six pinned dependency archives and all twelve
mods. Its disposable copy is removed; the receipt is retained under
`.fd-preparation/test-results/fd-followup-2026-10-19`. Diff whitespace checks pass.

## Right-edge Teammates adjustment and retry decision: 2026-10-19

The player reported that the previous Teammates default was too central. The
shared live/preview helper now anchors the wider of the native title and panel
background near the right edge, with a small scaled margin. Both Pilot and Titan
defaults sit below the large native notification card. Custom coordinates and
the On/Off setting remain supported.

`right-edge-720-01` failed because the first adjustment treated the background
width as scaled; native settings use pixels. That failed result is retained.
After correcting the width calculation, `right-edge-720-02` passes at 1280x720:
Pilot/Titan placement, title/background screen bounds, scaling, old-default
migration, custom coordinates, toggle, three NPC rows and the 60-second named
replacement. The native menu/Aegis checks also pass. Pilot and Titan captures
were reviewed. The test-owned process and copied profile are removed. Other
resolutions, physical controls, combat readability and LAN remain player checks.
Source verification passes 249 local files and 66 overrides; diff whitespace
checks pass. This position adjustment did not rerun the pinned archive build.

The user corrected the earlier retry requirement: keep normal game retries,
two on Easy-Master and none on Insane. The three-retry mismatch is therefore
resolved by that decision. Retry settings and XP rates were not changed.

## Aegis audit, exit pause repair and Mortar Hunter squad: 2026-10-18

The audit found a real pause gap: only the retired checkpoint writer had been
disabled. The newer run store still followed its default-on convar. An explicit
false constant now gates that store in UI and server. Paused Save and Leave is
hidden/rejected; Abandon and final exit still require verified permanent XP.
Failed verification prevents exit. Paused paths preserve existing run records.
The permanent profile store remains separate and active.

`aegis-audit07` passes the native double-XP matrix: 60 real win/loss summaries
across five difficulties, halfway/retry/boost combinations, then 60 more actual
summaries for 1/5/20 waves and composition on/off. Repeated summaries do not pay
twice. Native real hits verify effective shields plus health, all nine captured
chassis, overkill clamping, fractional splits, real Auto-Titan ownership,
unowned-friendly exclusion and the selected-next fallback. Halfway, completion,
failed-attempt retention, retry deduction reset and final unpaid balance pass.
Loaded thresholds are rank 20 at 340 XP, rank 24 at 420 XP and stored cap at 440.
Reaching max rank and filling that cap are different events.

The no-boost five-wave native totals are Easy/Regular 14, Hard 21, Master 28 and
Insane 33. The loaded Easy playlist uses roundscorelimit 3, giving two retries;
the pinned Insane settings give none. This confirms the documented mismatch with
the three-retry working rule. Retry settings and XP rates were not changed.
Double XP and boost bonuses follow the native difficulty branches; they do not
multiply every XP component. The 20-wave matrix tests the real summary formula
with those counters, not a complete 20-wave match.

`paused-abandon03` passes real Abandon, failed permanent-write barriers for
Abandon/final exit, verified XP on disk, return to the native frontend and hidden
Resume. Its deliberately invalid existing-run sentinel stays byte-for-byte
unchanged, with no added run files. `aegis-exit-write02` and
`aegis-exit-combat03` pass failed permanent/run writes, retained valid records,
combat Save and Leave, fresh-process resume and newer fractional permanent XP
surviving older checkpoint rollback. Saving is enabled only in those disposable
copies, with the user's explicit approval; the installed profile stays paused.
`aegis-exit-intermission04` also passes a fresh intermission resume, once-only
reward/retry state, Abandon, replacement confirmation/cancel and fresh-start
request. Archon 13.625 XP and Brute4 7 XP survive both fresh-process resumes.

The squad uses its own AI settings and weapon. The prototype first proved actual
native rooftop attacks and player-owned hit/Aegis credit (`drone-rooftop09`).
The stock rocket-drone director was clearing distant targets; the new variant
keeps native combat and uses its own director. Ordinary traces do not see vortex
walls, so a cached shield-front-arc check guides collision-tested flight goals.
`drone-shield14` then passes rooftop flight, actual particle-wall absorption,
flanking while the shield remains alive, and a real switch to a Mortar Titan,
before shop integration. No scripted hits, warps or collision bypass are used.

`squad-lifecycle04` passes the actual Upgrades purchase callback/response,
999-coin rejection, 1,000-coin payment, stale-wave/duplicate guards, four units,
the native rebuild prop, partial-squad denial, free full-wipe rebuilding,
new-purchase refund/removal once, earlier three-drone count/87-HP/position
restoration, wiped-squad retry and cleanup. This is callback coverage, not
physical input proof. The five upgrade rows and three-Titan HUD stay intact.
The native menu capture is readable at 720p.
`squad-final05` repeats the final lifecycle checks at 1080p and adds actual
successful-wave persistence, the stale-terminal rebuild guard, 250-HP native
settings and an unobstructed view of the rebuild prop from a nearby use position.
Its rendered six-row Upgrades layout is readable without clipping or overlap.
`drone-final16` verifies real native rocket Firepower scaling exactly once:
40 damage becomes 46 at the 15% tier, with buyer/source attribution preserved.
Its slower cadence missed the squad clear-time target and was adjusted before
the final balance check; it is not evidence that the old tuning met the target.
The earlier fast-cadence trials `drone-final17` and `drone-final18` clear four real
100-HP rooftop Spectres 6.03 and 6.12 seconds after the first hit, respectively,
with all recorded hits owned, while shields still absorb rockets normally.
Those runs remain failed overall: their separate controlled-shot fixture mixed
variable splash with direct impacts or missed a shot. The fixture now measures
the larger direct hit from a clear position above a reset target, after older
AI rockets have cleared. This changes only the disposable test, not live combat.
Repeated runs also exposed two drones choosing high positions without firing.
The installed director now starts with lower positions, checks usable firing
angles/range and keeps a clear firing position instead of cycling heights while
stationary. The slower native cadence is retained. `drone-director22` passes
the complete test: four rooftop Spectres clear 5.95 seconds after the first hit
(9.3 seconds including launch/travel), with all four drones firing 6/4/5/5 shots.
All recorded hits have buyer/source credit and enter the normal Aegis ledger.
The native shield survives, absorbs damage and is flanked; the squad switches to
a Mortar Titan. Controlled native direct hits confirm 40-to-46 Firepower scaling
once. Shield-test starts now use a bounded search for four clear world positions;
setup-only actor positioning is confined to the disposable fixture. The live
director uses native flight orders, never combat teleports.

Earlier compile/fixture failures, stalled starts and failed prototype combat
checks remain failed evidence. Child tests require explicit completion markers;
native script errors always fail the runner. Results are retained under
`.fd-preparation/test-results/fd-next-2026-10-18` and
`.fd-preparation/test-results/fd-resume-2026-10-12`. Only each test's verified PID
and copied profile are removed. Natural final defeat, physical controls,
all-map rooftop routes, practical 6-10-second balance, survival, full matches and
LAN remain player checks. Drone run checkpoints remain unsupported and paused.

The final source check passes 249 local files and 66 dependency overrides.
`clean-build-final.json` records a fresh twelve-mod build from all six verified
pinned archives, including all five local mods. Temporary build and audit-record
copies are removed after retaining their results. No live saving was enabled.

## HUD rework native checks: 2026-10-18

Teammates now uses the upper right, leaving the outer right column for native
notifications and buffs. A shared position helper handles both live HUD and
settings preview, recognizes the old 50/400 and 50/520 defaults, and preserves
custom coordinates. The archived On/Off setting defaults to On and is read each
frame. Titan view moves only the default below the native health bar; Pilot view
and deliberate custom positions keep their placement. Friendly snapshots, AI,
overhead nameplates and replacement rules remain.

The Aegis HUD resource, rendering thread, selected-body lookup and HUD-only
network packets are removed. All-nine-type XP packets and existing menu progress
remain. No XP awards, retry settings, run saves or live save controls were changed.

`hud-rework-720-final03` and `hud-rework-1080-final03` pass at actual 1280x720 and
1920x1080: native fractional records/rank boundaries, nine menu types/live
updates/max rank, immediate HUD toggle, old/custom positions, position scaling,
menu/scoreboard hiding, three damaged NPC rows, destroyed state, real 60-second
replacement and real Pilot/Titan views. Pre-launch checks require removal of
the Aegis HUD resource and HUD-only script work. Rendered review confirms clear
row spacing and room for the native Harvester tutorial card, wave messages,
Titan health bar and aiming reticle. Default Pilot/Titan offsets differ; deliberate
custom coordinates stay fixed in both views.
Native world nameplates and rank/unlock notifications remain native; only the
added permanent Aegis progress block is removed.
Results are retained under `.fd-preparation/test-results/fd-status-2026-10-17`.
The initial restricted launch was stopped by its verified test identity; it is a
failed run. Two compile failures and the expanded fixture's invalid HUD-parent
lookup remain as failed evidence. The latter is now a pre-launch source check;
the HUD itself is reviewed in captured frames. `hud-rework-720-final02` passed
native assertions but failed visual review due to tutorial-card overlap; the
default was moved left and below native wave text before the final passing runs.
The `clear`/`health` Titan captures exposed health-bar/reticle overlap despite
passing native assertions. These visual checks failed; the final Titan default
moves farther right and below the tutorial card, with a reticle-clearance assertion.
Superseded runs stopped by verified test identity remain failures, not passes.
All test-owned processes and temporary profiles/builds were removed.

Source verification passes 246 local source files and 66 dependency overrides.
A fresh clean build verifies all six pinned archives and all twelve mods,
including the new EntityStatus helper with a null upstream baseline.

The later accounting/exit audit and squad results are recorded above. The
[checklist](TODO-Before-Player-Report-2026-10-27.md#next-work-hud-aegis-review-and-mortar-hunter-squad-2026-10-18)
keeps remaining natural gameplay checks separate from native test coverage.

## Aegis numbers and friendly EntityStatus: 2026-10-17

The live source adds a display-only fractional Aegis path and pins EntityStatus
1.5.6. The XP award/ledger rules and native integer progression APIs stay intact.
Only three ownerless friendly NPC slots appear in EntityStatus. Their numeric
health/shields come from server snapshots; no human/score/Core inventory APIs
are used for these rows. Keep native overhead nameplates and replacement rules.

`inline-1080-b` and `inline-720-final` pass fresh native rank-boundary/max-rank,
nine-type fractional records, actual menu update paths, client text/visibility,
NPC resource/destroyed states and a real 60-second named replacement. The native
FD Titan picker and both Titan lists also contain the compact XP line. Rendered
review confirms the line below the existing bar and beneath the picker rank.
The first picker capture caught a transition; the 720p capture waits for it.

Normal Pilot rendering exposed the initial Aegis/minimap overlap, after the
intro view had looked clear. The player approved moving Aegis below the minimap
and placing the AI panel underneath. `grouped-1080-final` and `grouped-720-final`
pass the full native suite at actual 1920x1080 and 1280x720. Normal Pilot frames
confirm clear minimap/Aegis/AI spacing, no overlapping shield/name lines, and
space above the native bottom HUD. Native assertions also cover these bounds.
Earlier failed compilations, test-hook/menu-dismissal
failures and overlapping previews stay as failed evidence.

The source verifier passes 247 local source files and 65 dependency overrides.
The clean builder verifies all six pinned archives, produces all twelve mods,
checks the EntityStatus override baselines and excludes its bundled `.git` folder.
The build record/log are retained locally; the temporary build and test profiles
are removed. Python tool syntax and Git whitespace checks also pass.

Evidence: `.fd-preparation/test-results/fd-status-2026-10-17`. The reusable runner
is `tests/runners/Test-FDStatus.ps1`. It copies all twelve mods, closes a pending
free-reward menu through its normal Back handler only in the fixture, checks
one real human and three actual NPCs, and removes only its own process/profile.
Startup assertions do not prove natural gameplay, full matches or LAN; see the
[player checks](Manual-Checks-2026-10-27.md#aegis-numbers-and-friendly-entitystatus).

## Native button caption proportions: 2026-10-17

The native store button is authored at 288x40. Assigning the full 97-pixel title
row height stretched its caption vertically. Both Armory section buttons and all
three custom tabs now keep the native ratio at their existing widths and are
centered vertically in their rows. Captions remain inside the clickable native
RUI; the separate Label guides stay hidden.

`button-aspect01` passes at actual 1280x720. Native header bounds are 200x27,
centered in the 64-pixel title row. The checks cover rounding tolerance, native
ratio, row centering, hidden overlays, zero/5000 cash and return bounds. Rendered
review confirms normal letter proportions in the native Armory and custom tabs.
After a window-focus change, the menu was reopened and both native section
buttons, all three custom tabs and both ARMORY returns were exercised with real
mouse clicks, including the right side of each target. The native event log and
server transitions pass; no callback invocation substitutes for pointer input.

Logs, screenshots and status stay beside the earlier Armory results. The runner
removed its profile and test-owned process. Native VPK/resource comparison,
source verification and whitespace checks pass. Human keyboard/controller and
normal-match checks remain in the manual checklist.

## Armory heading repair: 2026-10-17

The first fixes aligned the headings but did not fix mouse activation. Real
input in `actual-pointer02` reproduced the failure: a click at client position
481,183 was inside UPGRADES (406,150,200,64), but focus stayed on GridButton0x0
and no native click event arrived. The separate caption Labels were above the
buttons. Merely making their RUI visible did not solve the problem.

The final repair hides those sibling Labels and draws captions through the
buttons themselves. It uses the installed StoreMenuButtonSmall template and its
native text/focus feedback. Hidden Labels remain layout guides. Header bounds
follow the real ARMORY title and refresh when the cash label changes width.
Every original native resource property and control still matches the installed
VPK; only the four added controls differ. Equipment, prices and Team Reserve
remain native.

`actual-pointer06` passes real mouse activation at 1280x720 after removing the
caption overlays, including Upgrades, ARMORY, Augments and ARMORY. Its temporary
test-button caption was too small, so the final version uses the native store
template instead.

`actual-pointer08` passes the final source at an actual 1920x1080 viewport. Real
mouse clicks near the right edges of both native section buttons open the right
server-backed section. All three custom tabs receive native click events:
Augments and Upgrades switch content, and ARMORY returns to the original store
from both routes. The fixture waits for events and never forces focus or invokes
handlers in input mode. Rendered review confirms complete readable captions,
native focus fills, the unchanged equipment store and separate currency text.
Zero/5000 balance bounds also pass. No script/compile errors appear in this run.

Earlier header/callback tests remain layout/component evidence only. Failed or
interrupted input attempts remain failed: they include diagnostic fixture type
and unsupported-convar errors, an obsolete hidden-glyph assertion, Escape
interruption, and a test-button-only RUI argument rejected by the store template.
The final code removes that argument. Ordinary runs still report callback-only;
they are not mouse passes.

Logs, screenshots and statuses stay under
`.fd-preparation/test-results/fd-armory-header-2026-10-17`. Disposable profiles
and test-owned processes are removed. Tutorial bits, diagnostics and keyboard
bindings change only in those copies. Human keyboard/controller navigation,
first-visit tutorial dismissal, real purchases, Team Reserve transfers, full
matches and LAN still need player testing.

## Grapple, Melee Repair and native nameplates: 2026-10-17

`combat-notes-final20` passes the full focused native suite in a fresh listen
profile. Its log has Pilot, Titan and client completion markers, with no script
or compile errors. The temporary profile and test-owned process were removed.

- Added Grapple launches and pulls with Cloak equipped, releases through the native
  toggle, works again beside the normal Grapple tactical, and preserves the exact
  tactical, grenade, gun and offhand entities. The temporary Grapple weapon is
  removed. Native charge is restored; its test allows one normal recharge tick.
  A blocked Phase Shift cast consumes no added cooldown or native charge. A valid
  hook launch starts the separate cooldown even if that hook later misses.
- Melee Repair passes punches/swords, shield-only and crossing hits, the full-health
  cap, gun/blocked/friendly exclusions, lethal infantry hits, shared ownership and
  owned Auto-Titans. Actual native doom entry is tested for player and Auto-Titan.
  Healing retains doom and uses the current native maximum HP.
- Buying/applying Melee Repair while doomed, removing/reapplying augments and
  refreshing a doomed Auto-Titan retain the native doomed HP cap. Stat refreshes
  no longer replace that cap with the healthy Titan maximum.
- Friendly names use the complete native `ui/targetinfo_titan` asset in its
  player-name position above the health/shield bar. There are no separate Label
  widgets or fake player owners. All seven friendly AI variants retain their
  original combat settings. Client checks pass three replicated slot names and
  scoreboard hide/restore. The rendered 1280x800 frame shows the integrated native
  plates; a friendly behind cover has no plate.

`melee-repair-catalog01` separately passes all 40 native catalog cards, text,
bounds and scrolling at actual 1280x720, with a rendered frame. The Defense pool
has ten cards, including Melee Repair, within the approved layout. Generated
weapon/player settings, PowerShell syntax and source manifests also pass.

Earlier failed tests and incomplete diagnostics remain failed evidence. They
include the idle-hook assumption, missing native Grapple weapon settings, native
cancellation, missing AI registration, fixture syntax and automatic rodeo during
a direct test body transfer. An attempted sky-shot rejection test was invalid:
the engine accepted and launched that hook. The final blocked-cast test uses
native Phase Shift instead. Nameplate fixtures move outside Grapple range after
their rendered check so they cannot trigger automatic rodeo during the later
injected body transfer.

Results stay under `.fd-preparation/test-results/fd-combat-notes-2026-10-16` and
`.fd-preparation/test-results/fd-catalog-2026-10-14`. These checks do not prove
physical controls, natural combat/embark, Sword Core use, respawn, replacements,
retries, full matches or LAN. Those remain player checks in the manual checklist.

## Native Armory, normal prices and text styling: 2026-10-16

The native BoostStoreMenu now opens directly. Upgrades and Augments are additional
heading controls, pinned to the real MenuTitle; Armory returns to that store.
`tests/verify_native_armory.py` compares the live menu with the installed VPK.
Every original native property/control is identical; only the four navigation
button/label controls are added. Equipment grid/art, details, cash and Team Reserve
remain native. Native purchase/transfer logic is retained.

Custom sections and reward cards keep the approved size, sidebar, two-column pane
and three reward choices. Native Default_24/DefaultBold_24 labels provide inline
ability/buff emphasis, with neutral drawbacks. Panels and icons use white/gray
rather than category rainbow tints. Useful Titan/Pilot bindings, cooldowns, hold
instructions and restrictions remain; generic added-key wording is removed.
Small shared pools per card and a text/bounds cache avoid the initial oversized
pool's native HUD limit. Heading pins avoid stale pre-frame absolute positions.

`native-armory-model-01 -ModelOnly` passes native shared-state, normal prices with
the legacy test switch both off/on, actual-paid refund records and ownership.
`native-armory-component-02` (1920x1080) and `-03` (1280x720) pass all 39 descriptions
and details, native glyph widths, emphasis rules, relative text/card bounds,
scroll clamps, retained state, hidden scrolling and stale-purchase guards. These
are synchronous native component checks, not rendered-frame or physical-input
passes. The 1280x800 `-04` check found a long-reward text-pool limit; the pool was
expanded, and `native-armory-component-05` passes at 1280x800. The final `-06`
run also checks every painted text run for overlap and clipping, with details
flowing below a wrapped description. `native-armory-component-07` checks the
final scripts at 1920x1080, including tab focus feedback and the final shared
text pool. Logs/status remain under
`.fd-preparation/test-results/fd-catalog-2026-10-14`.

Rendered runs stalled at the first UI frame, including the original-label
comparison with the styled panels removed. The cause is not established. Earlier
compile failures and the oversized-pool failure are retained; they were fixed.
No new rendered screenshot pass is claimed. Actual Armory opening, physical
section navigation, wheel/drag, readable highlights, purchases/Team Reserve,
retries, combat and LAN still need player checks. Test copies/processes are
isolated from the user's profile and cleaned up after each run.

## Native Frontier Defense Expanded menu: 2026-10-16

The Solo screen reuses the game's `combo_buttons.res`, expandable controls,
native Start button, map image panel, fonts and footer. Match Setup opens the
existing map/difficulty pickers; Settings opens Controls/Audio/Video. Start and
conditional Resume use the existing direct launch/storage paths. The screen has
no team panels or chat.

On 2026-10-17 the player requested removing Customize. Its heading and buttons,
local `mp_lobby` startup, scoped profile services and special exit/start handlers
are removed. Settings is now row 1, directly after Match Setup, with navigation
updated. Existing saved loadouts and in-match native editing/saving are kept.
The rejected separate editor remains removed.

The withdrawn native-menu experiment opened the real Pilot/Titan menus and
passed verified save/reload, custom-library/progression preservation and
failed-save blocking checks. Starting FD from that scene repeatedly failed
during native map teardown; retained logs include a client.dll access violation.
The exact cause is not established. Results remain under
`.fd-preparation/test-results/fd-solo-shell-2026-10-16`; these do not prove a safe
scene-to-match transition.

The shell runner is updated for two rows and the obsolete experimental
`-NativeMenus` scenario is removed. The loadout-saving fixture now opens native
menus directly in its connected FD test. Source/manifests, documentation links,
PowerShell syntax and removed-route checks are checked without launching the
game. These checks do not prove runtime stability. Restart, physical navigation,
direct Start/Back, in-match loadouts, full matches and LAN need player testing.

Earlier three-row shell and connected loadout checks are historical evidence
for those earlier versions. Retired editor evidence (historical document removed)
is kept separately. In-match `native-menu-fix02` and `native-menu-reload01`
results stay under `.fd-preparation/test-results/fd-loadouts-2026-10-15`.

## Shop price rebalance: 2026-10-16

Normal augment prices are 750 coins and each upgrade point costs 300 coins.
Both prices now stay normal even with `fd_rl_test_prices` enabled. Its default is
0 and the legacy setting no longer changes payment. The existing payment,
affordability, UI state and paid retry ledger all read the shared price functions.
Older paid records still refund their actual original payment.

The earlier `price-balance-01 -ModelOnly` run covered the former testing
override. The new `native-armory-model-01` run checks normal prices with both
switch values, shared state and retry/refund checks, including older paid records. Its log/status are in `.fd-preparation/test-results/fd-catalog-2026-10-14`;
the disposable copy was removed. Real shop use and match balance remain player
checks. No upstream files changed for this price update.

## Larger shop and augment text: 2026-10-16

The shop uses 88% of the native viewport width, with height-scaled spacing.
Descriptions/supporting labels use Default_24 instead of Default_16. The reward
menu retains three cards and the shop retains its tabs/sidebar and two columns.
All cards for the selected category live in a clipped nested pane; the wheel and
native mouse-capture thumb move that content. Native ImagePanel fills/borders
obey clipping. RUI icons are shown only inside the pane because the engine ignores
their parent's clip rectangle. Display colour conversion keeps the category palette.

The reusable catalog fixture checks all 39 card titles and reward descriptions,
revealed-card bounds, pixel-rounded visibility, wheel/drag clamps and overflow
visibility, category/tab/refresh position and pending-press cancellation on scroll.
An unchanged repaint must retain a pending press. Actual screenshots cover the
top, middle and end of the shop, Core Aftershock and long reward details.
Results are under `.fd-preparation/test-results/fd-catalog-2026-10-14`, using the
`larger-pane-*` labels. The status now records the actual native viewport; a
1280x960 request was clamped by the engine to 1280x800 and is not a 4:3 test.
Final installed-code runs `larger-pane-20`, `larger-pane-21` and `larger-pane-22`
pass at actual 1280x800, 1920x1080 and 1280x720. Their renders were inspected,
including scrolled card edges and long descriptions. Every disposable copy was
removed. Source/asset validation and `git diff --check` also pass.

Early failures are retained: compile/API checks, initial panel creation,
asynchronous bounds, RUI art escaping the pane and subpixel overflow. A normal
test-process exit also exposed an identity-query race; the runner now waits briefly
before checking a still-running process. The `larger-pane-15` copy was cleaned
after that runner failure, with its log and recovery status retained.

`larger-pane-17`, the older connected Playing/intro/Aegis harness, timed out before
running the UI checks. `larger-pane-18` was stopped after its renderer stalled
while another test game was active. A direct keyboard-activation assertion in
`larger-pane-19` could not establish focus in the hidden test window; it is not
counted as an input pass. Per-card reveal/bounds checks remain automated.
Physical wheel/drag/keyboard/controller input, real purchases and full-match use
still need the [player checks](../MANUAL_TEST.md).

## Save loadouts when changed: 2026-10-15

The reported path is an in-match Titan kit edit followed by a crash/restart and
Assault Chip in the menu. Live saves were inspected read-only and already held
several non-Assault-Chip kits. This required separate disk and menu checks.

`loadout-baseline-write03` reproduced the missing save-on-change trigger. With
only the new hooks disabled in the isolated copy and the statistics timer delayed,
accepted edits did not reach disk within 15 seconds. `loadout-fixed-write01`
passed the same path: all seven native Titan general kits, Archon/Brute4 kits,
ten Pilot names, a Pilot weapon and both selected slots were saved in about five
seconds. Real UI setters/server validation were used; an invalid kit was rejected.
No Save/Leave or explicit test flush saved the edits. The runner then stopped only
its own process and copied its verified records for a fresh-process read.

`loadout-baseline-read01` passed late frontend/server restoration and an actual
Titan, showing that completed saved kits can restore correctly. The stronger
`loadout-baseline-read02` reproduced the early cache fault: before import finished,
all seven native Titan kit cache fields became empty despite Turbo Engine on disk.
This does not claim to reproduce the exact displayed Assault Chip label.
`loadout-fixed-read01` passed both early and late menu checks, selected Pilot/Titan
slots, all nine restored server kits and an actual Ronin using the saved kit.
The actual Titan test uses the native creation/loadout functions, not physical input.

`loadout-retry-write01` injected one failed profile-head write after import. The
failure was reported and the save queue retried with a full record. All nine
Titan kits, ten Pilot names, weapon and selected slots reached verified disk state
about 23 seconds after the first edit, including edits made during the failed
write/retry. No Save/Leave or routine statistics batch completed the save. This
tests interrupted-commit retry, not a new corrupt-file recovery scenario.

Logs and status files remain under
`.fd-preparation/test-results/fd-loadouts-2026-10-15`. Initial `baseline-menu01/03/04`
and `baseline-write01/02` attempts stalled before their checks; `baseline-menu02`
failed a fixture type declaration. They remain failed evidence, not gameplay
passes. The test runner now starts directly, disables background pausing only in
its own process, starts its observers directly and flushes test log output.

Native components do not prove a natural crash, physical menu input, combat,
full-match or LAN behavior. Those remain player checks. Existing saves and
player-owned processes were not changed by the tests.

## Occupied Titan selection and Kodai execution crash: 2026-10-15

The player selected Monarch while inside Ronin, expecting it on the next
Titanfall. The Kodai log (`nslog2026-10-15 13-45-51.txt`, 13:53:41) shows the
Monarch model trying to play `lt_execution_attacker_sword_01`, Ronin's finisher.
The native grace-period reapply changed the body and weapons while the soul
retained Ronin's loadout and execution.

`Test-FDSharedUpgrades.ps1 -Listen -NextOnly -TitanSelection` reproduces the
mismatch through the native selection and menu-close handlers. Before the fix,
`titan-selection-repro-02` reports `actual=titan_atlas_vanguard soul=ronin
execution=execution_random_3`. Earlier switch coverage selected while a Pilot
with an Auto-Titan and did not exercise this occupied-Titan grace path.

The FD menu handler now queues the selection and uses the existing next-Titan
HUD message. The native permission function also rejects direct FD Titan
reapplication. Normal drop and transfer functions remain in use. No execution
animation was replaced. Physical input, shop breaks, doom, retries, full matches
and LAN remain player checks.

`titan-selection-fixed-04` passes on Forwardbase Kodai: current body/soul,
exact weapon entities, spent ammo, health/shields and execution survive queued
selections and direct refresh attempts. Ronin's native finisher completes after
queuing Monarch. The next real Titanfall delivers Monarch; normal embark
animations complete. All seven native and both custom choices then leave
Monarch intact, and Monarch's native finisher completes after queuing Ronin.
Existing native model/assets checks also pass. The temporary profile was removed
and only the test-owned process was stopped.

The expanded `titan-matrix-04` run also passes on Kodai. Each occupied Ronin,
Ion, Scorch, Northstar, Tone, Legion, Archon, Brute4 and Monarch selects every
next chassis in ordinary and grace/crate contexts: **162 cases**. It checks exact
body/soul/loadout, weapon entities/mods, clip/reserve ammo or weapon charge,
native passives, shared purchases, damaged health/shields and partial Core charge.
Each chassis completes its native finisher after queuing a different Titan.
All nine disembarked Auto-Titans retain their bodies and kits, and all nine real
replacement drops deliver the selected chassis and complete normal embark.
No further gameplay change was needed; both FD guards already cover every Titan.

`titan-matrix-01` and `-02` are fixture compile failures. `-03` passed the first
six chassis, then stopped because the fixture tried to set magazine ammo on
Archon's clipless weapon. The corrected `-04` run completes all nine with no
script/compile error. All four temporary profiles were removed and only their
test-owned processes were stopped. The reusable runner uses
`-TitanSelection -TitanSelectionAll -Listen -NextOnly`; source checks also pass.
Full-match inputs, usual/Prime kits, higher earned Aegis ranks, doom, retries and
LAN remain player checks.

Native logs/status are under
`.fd-preparation/test-results/fd-shared-upgrades-2026-10-12`; the copied player
log and investigation report are under
`.fd-preparation/test-results/fd-titan-selection-crash-2026-10-15`.
Failed fixture runs are retained separately and are not passes.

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
combat, retries, full matches and LAN. See [manual checks](../MANUAL_TEST.md).

## Visible Resume button: 2026-10-14

`resume-button-write01` and `resume-button-read01` passed in fresh native profiles
at 1280x900. Resume is visible and enabled between Start and Back; the controls
and message fit the screen without overlapping. The production row handler
reported an absent save, then opened confirmation from copied test records in a
fresh process. Confirming restored the match, fresh Pilot, zero initial meter,
permanent XP and combat state. Verified save/leave returned to the frontend.
Neither stage reported compile/script errors. Physical mouse/controller input
and the player's display still need the [manual check](../MANUAL_TEST.md).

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
checks; see [manual checks](../MANUAL_TEST.md).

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

`pilot-controls01` and the final `pilot-dash-final02` passed native Pilot 1ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œ3,
Shift+1ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œ3, F1ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œF3, both wheel directions/MGL, exact carrier guns/spent ammo, and
Pilot 4/5 dispatch. Titan 1ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œ9 and both Shift keys kept their ability slots and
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
