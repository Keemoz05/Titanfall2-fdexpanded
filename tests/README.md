# Tests

fixtures/ contains the native Squirrel checks used by the selected runners.
runners/ contains copied-profile PowerShell runners adapted to take `-GameRoot`.
They read fixtures from this repository and write profiles/results into the game
folder's `.fd-preparation/testing` and `.fd-preparation/test-results` directories.
Old copied profiles and logs are not bundled.

## Source and packaging checks

```powershell
py -3 tools/verify_source.py
py -3 tools/build_profile.py --archives 'C:\Downloads\fd-dependencies'
```

These checks need no running game. The build checks that pinned dependencies plus live overrides recreate
the normalized source hashes from the installed snapshot.

## Native checks

Run these only with a compatible installed FD profile and free verification ports:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-menu-01 -Menu
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-difficulty-01 -DifficultySweep
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-sweep-01 -Sweep
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-playing-01 -Playing
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-titan-switch-01 -TitanSwitch
```

Other runners cover native UI, augments, pilot rodeo, paused saving, selection and
friendly AI. Use a new label for every run. Runners copy the installed profile;
edit/review the tracked live source first; that is also the installed source.
They disable plugins and stop only processes that they create.

The augment runner checks 50% Field Repair/capping, full Second Wind shields and
duplicate callback protection, native doom with a stale removed Reserve ID,
Shield Gate/Thrusters, and schema retirement without changing valid offers or cash:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDAugments.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-augment-balance-01
```

The expansion has separate native phases:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDAugments.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-augment-attacks-01 -Phase expansion-attacks
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDAugments.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-augment-drones-01 -Phase expansion-salvage
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDAugments.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-augment-player-01 -Phase expansion-player -Client -DirectClientMap -NoUI
```

Attacks checks native Siphon/Arc Wave/Fire Wall/Laser Shot/Cluster Missile on all
nine Titan types, real charge earning/caps, duration/spending, Encore and core-only
damage changes. Salvage checks two friendly native drones and their 30-second
expiry. The private listen-client phase uses ports 37017 and 37019. It exercises
Pilot actions, Tether/Tripwire, held Heat/Vortex, Phase Dash, both backups, execution
battery deduplication and disembark inventory restoration. It requires its own
player completion marker and rejects SERVER or CLIENT script errors. Dedicated
fixtures exit gracefully to flush their final log records. Failed iterations
are retained as failures, even when some checks passed before the failure.

These native fixture checks do not prove ordinary player controls, real executions,
shield catches/refire, complete matches, retries or LAN play. Follow MANUAL_TEST.md.

`-Phase barrage-stats -NoUI` checks periodic stat refresh with Brute4's primary,
Leadwall and an active Barrage launcher. It requires the launcher to survive
reload ranks and a reload curse without unsupported mods. `-ServerSource` can
supply a proposed source file to the disposable copy for comparison; it does not
replace the live mod. This fixture does not activate/fire the core or test input.

`-Phase barrage-player -Client -DirectClientMap -NoUI` transfers a real player
into Brute4 with both backups. It activates, fires and ends native Barrage three
times: normal, scaled by core upgrades, then Encore. It checks borrowed shield
cleanup, interrupted Fire Wall deployment, blocked borrowed casts during the
core, native launcher mods, exact gun restoration and retained offhands. It also
checks normal disembark after core use retains the three-gun build. A
test-only launcher callback counts real native firing. Completion requires its
own player marker; startup alone cannot pass. The client phases allow extra time
for map loading. Ordinary F1/F2/F3, wheel and number-key presses, visible playback,
death, ejection and disembark during Barrage still need player checks.

Use `-BarrageGuns 1`, `2` or `3` to cover the native-only, one-backup and full
backup inventories. The expanded phase requires the normal main gun to be ready
on both server and client, then counts actual Brute gun and native grenade
callbacks after every core. Borrowed Heat Shield must work again too. It checks
the offhand-disable stack and core guard, and waits for native deployment and
grenade animations before issuing the next input. This private synthetic-Titan
fixture waits for actual Playing and the normal pilot intro to finish before
transferring the player into Brute4.

The player fixture also checks native borrowed shield/Fire Wall models and active
animation sequences, shield spheres, guarded primary callbacks and exact weapon restoration.
It requires a separate client animation completion marker, confirms native
charge-controller advancement, Fire Wall's single shot and early key release
during deployment. These checks do not prove visible animation playback.
It also checks Siphon/Laser Shot/Arc Wave/Cluster native fire controllers, Pulse
Blade's native toss event, original damage source IDs and exact gun restoration.
Use `-PlayerTitan scorch` to check native and borrowed duplicate powers on Scorch;
the default is Tone. The seven native types are supported; `vanguard` means Monarch.
The fixture keeps an existing XO-16 or Leadwall instead of expecting a duplicate
backup gun. `-ClientPort` selects another free private listen test port.

The Playing fixture accepts an explicit map/difficulty for a single-map regression:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-wargames-regular-01 -Playing -Map mp_wargames -Playlist fd_normal
```

Use `-SpawnSweep` to enter Playing on all 12 installed maps at Regular and require
three landed ownerless friendly Titans plus a living pilot and Harvester. This
is stronger than `-Sweep`, which checks map/difficulty initialization only.

`-DifficultySweep` checks all five selected difficulty levels on Homestead using
the production Start path. `-Menu` also checks map thumbnail/name controls and
bounds, native reward state, Back/reopen and duplicate-submission guards. These
script checks do not simulate an ordinary mouse click or prove combat behavior.

`-TitanSwitch` calls the real loadout-menu handlers in a fresh Hard Homestead run.
It checks seven actual Titan drops, native/custom switching, rapid changes, setup
focus preserving selection, Titan meter updates, existing Auto-Titan kits and
retained cash/per-type ownership. Test-only wrappers expose private handlers in
the disposable copy. Ordinary clicks and switching while embarked need player checks.

The relocated runners passed PowerShell parsing during repository preparation;
native gameplay was not rerun for this organizational task. Some older fixtures
use release `Assert`, which may be omitted by the engine. New verification should
fail explicitly. See docs/MANUAL_TEST.md for ordinary player checks.
