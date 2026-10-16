# Retired offline editor checks

The player rejected this replacement UI on 2026-10-16. These checks cover the removed editor, not the requested native menus.

The offline editor uses safe game datatables and generated weapon UI metadata;
it does not initialize the connected item services. Existing in-match editors
remain available. `fd_framework_bridge.gnut` has a scoped UI fallback for offline
default/snapshot restoration, listed in the dependency override manifest.

The runner's `write`, `read` and `failure` scenarios use
`tests/fixtures/fd_offline_loadouts_verify.nut`. Real registered callbacks open
both editors and change equipment. They compare all cached loadout fields,
the complete custom library and selected slots against verified disk records.
`offline-write02` reaches 1920x1080. `offline-failure01` uses a disposable copy
of the existing profile, passes three injected head-write failures/retry and
confirms progression, Aegis and custom XP stay unchanged. `offline-interrupt01`
reaches 1280x800, injects a newer edit during a write, selects a custom Titan and
stops only the test-owned process after verified saving. The selected library
survives a fresh process. `offline-finalwrite01` repeats the existing-profile
comparison with native mod-slot locks and camo/skin pairing.

Optional `-LaunchMatch` uses `fd_offline_match_verify.nut`. Both
`offline-match01` (native Titan) and `offline-custom-match01` (custom Titan)
pass a fresh-process reload, full connected import, custom library comparison
and an actual spawned Titan kit. `offline-fullkit01` uses a test-only copy with
raised XP to exercise every Pilot weapon mod slot, remove a saved optic, change
warpaint/camo pairs and edit Monarch core upgrades. It also passes concurrent
edit, failed-save/retry, progression-preservation and interrupted-process checks.
`tests/helpers/seed_offline_unlocks.py` creates this disposable seed without
changing the original profile. Checkpoint saving is disabled only in match test
copies. These checks do not establish physical input or full-match behavior.

The expanded `offline-fullkit-match01` exposed an invalid two-pistol combination.
The offline catalog now respects native side-weapon categories and provides an
explicit swap that carries the complete weapon build. `offline-fullkit02`
passes the expanded save/failure/interruption checks with that correction.
`offline-fullkit-match03` passes a fresh-process reload and connected validation
of the complete edited record, including swapped side weapons, all mod slots,
the cleared optic, paired appearance fields and an actual custom Titan spawn.
The earlier `offline-fullkit-match02` fixture compared native unset strings as
raw nulls; it now uses the profile's existing empty-string normalization.
`offline-finalui03` passes the final editor/reload check at actual 1280x800,
including navigation links to visible controls on short pages.

Source verification passes for 235 local files and 61 dependency overrides;
`git diff --check` passes. Logs and renders remain in the local test-results
folder; temporary profiles and record copies are removed after testing.

Earlier logs retain compile errors, test-label case mismatches and an early
fixture that opened Solo before the main menu. The first partial UI passes
`shell11`/`shell12` checked only editor-list entry, and rendered review later
found placeholders. They do not prove usable offline editors. The deeper
offline-editor failures are retained under `shell13` through `shell19`.

Physical mouse/keyboard/controller navigation, Start/Resume and real matches
remain player checks. These frontend component checks do not prove gameplay or
a complete save/resume cycle.

