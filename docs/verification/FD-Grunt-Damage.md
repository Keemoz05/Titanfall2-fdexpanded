# Early Master grunt damage verification

Updated 2026-11-02. The owner approved reducing enemy grunt damage on Master
waves 1-3. See the [current plan](../design/FD-Roguelike-Plan.md).

## Installed change

`Northstar.Custom/mod/scripts/vscripts/gamemodes/_gamemode_fd.nut` is the active
FD override: its LoadPriority 1 takes precedence over the same path in
`Northstar.CustomServers` at priority 0. Only the active source was changed.
The lower-priority file was restored to its pre-task contents.

An enemy grunt attack qualifies only on Master and wave indices 0-2. Against a
friendly NPC Titan it bypasses the ordinary playlist damage multiplier. Against
the Harvester it halves the calculated damage after all weapon-specific rules,
including fixed Arc Grenade shield damage. Player-controlled Titans and Pilots,
other attackers, other difficulties and wave indices 3 onward retain their
existing rules. Retry/Resume read the current wave without new saved state.

## Native component check

Run `tests/runners/Test-FDGruntDamage.ps1 -Label FRESH_LABEL -Port 37028`.
The runner copies the current mods into `.fd-preparation/testing`, appends the
fixture to the active FD source and starts a dedicated Homestead server. The
fixture uses real NPCs, the native Harvester setup and native damage callbacks.

The `grunt07` pass completed **101 assertions** plus its final completion marker:

- Waves 1-5 with each of the five difficulty branches.
- Grunt damage against an ownerless friendly NPC Titan.
- Grunt damage against Harvester shields and health.
- Master-only early-wave reductions after fixed Arc Grenade/SMR calculations.
- Spectre damage controls, negative wave index, invalid attacker and friendly grunt.

Empty dedicated startup exposed a fallback playlist scalar of 1. The successful
fixture therefore injects a controlled **2.5** scalar only into its temporary
production copy. It changes `difficultyLevel` inside the fixture to exercise the
five branches; this is not five separate configured matches. With that scalar,
100-point grunt hits dealt 100 to the NPC Titan on Master waves 1-3 and 250 on
waves 4-5. The Harvester probe dealt 50 shield/health damage on waves 1-3 and 100
on waves 4-5. These values are test inputs/results, not measured live-match DPS.

Evidence is under `.fd-preparation/test-results/fd-grunt-damage-2026-11-02`:
`grunt07-native.log`, `grunt07-status.json` and `source-validation.json`.
The status records success and removal of the temporary profile. Only the
runner's verified process was stopped. All temporary attempt directories were
removed. No live saves, game settings or player processes were changed.

The focused integrity check passed 289 local-source hashes and 73 dependency
override records. The FD override manifest hash was updated. PowerShell parsing
and changed-file whitespace checks passed. The full Python source validator was
not run because this environment has no installed Python interpreter.

## Failed attempts and limits

`grunt01` did not reach the fixture under restricted startup; CIM process
inspection was unavailable. `grunt02` used the shadowed server script and never
reached the fixture. `grunt03` exposed the same load-order issue as an undefined
fixture callback. `grunt04` caught a test-only declaration before `untyped`.
`grunt05` caught a fixture API error (`TakeAllWeapons` is a global function).
`grunt06` rejected the fallback playlist scalar instead of silently passing a
test with no multiplier. Some failed attempts also encountered a temporary DLL
cleanup lock; their remaining copies were removed after process exit. Their
logs remain failed evidence, not passing gameplay checks.

Player testing still needs to establish Harvester and Auto-Titan survival on
Master waves 1-3, multi-lane pressure and the transition to wave 4. Full matches,
live playlist scalar values, physical controls, natural retries, manual Resume
and LAN play were not established by this component fixture.
