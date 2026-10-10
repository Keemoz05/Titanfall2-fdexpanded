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
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-sweep-01 -Sweep
powershell -NoProfile -ExecutionPolicy Bypass -File tests/runners/Test-FDSoloMenu.ps1 -GameRoot 'D:\Games\Titanfall2' -Label my-playing-01 -Playing
```

Other runners cover native UI, augments, pilot rodeo, paused saving, selection and
friendly AI. Use a new label for every run. Runners copy the installed profile;
edit/review the tracked live source first; that is also the installed source.
They disable plugins and stop only processes that they create.

The relocated runners passed PowerShell parsing during repository preparation;
native gameplay was not rerun for this organizational task. Some older fixtures
use release `Assert`, which may be omitted by the engine. New verification should
fail explicitly. See docs/MANUAL_TEST.md for ordinary player checks.
