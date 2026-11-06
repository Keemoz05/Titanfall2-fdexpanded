# Friendly combat AI verification

## Friendly rodeo sound repair: 2026-11-05

The native `controls06` test physically mounted an ownerless Ion. Its inherited
NPC voice was BT, which has no multiplayer friendly-rodeo alias. Team Titans now
choose the chassis voice. A native rodeo-start callback sends the welcome to
the mounted Pilot, with a short retry during urgent chatter. Sound validation
uses actual aliases rather than conversation IDs.

The successful test reached the rider-only emitter and the native audio log
recorded `diag_gs_titanIon_allyRodeoAttach` playing with audio enabled. Evidence is
in `.fd-preparation/test-results/fd-test-run-2026-10-30/controls06-native.log`.
`controls07` repeated the native Ion mount and verified that all seven stock
chassis friendly-rodeo aliases exist.
Player checks still cover audible volume, moving Titans and other chassis.

## Melee and Archer check: 2026-11-05

`melee-selector02` recorded a real native melee hit by a fresh ownerless Ion
against infantry at 120 units. The same fixture verified rifle hits from all
three soldier roles, an Archer hit on a Titan, and switching back to the rifle.
Earlier runs with a reused Titan and longer starting distance gave mixed melee
results. Audio, moving melee targets, other chassis and Archer use against
Reapers need player checks.

The full Core checks `teamcore01` and `teamcore02` stopped when Scorch missed
the fixture's activation window. The targeted `scorch-current01` and
`scorch-baseline01` checks both activated and cleaned up Flame Core. The
baseline loaded the previous Titan scripts in its own disposable profile.
The full seven-chassis check remains incomplete for this update.

## Previous friendly AI checks

Updated 2026-11-03. Rules are in the [current plan](../design/FD-Roguelike-Plan.md#friendly-combat-ai-2026-11-03).
Paid army training is removed. Existing saves were not edited or migrated.

## Native checks

The runners use fresh mod copies under `.fd-preparation/testing`, separate
loopback ports and their own processes. Logs/status are retained; copies are
removed afterward. The owner's saves and running game are not test inputs.
Startup alone does not count as a combat pass.

```powershell
./tests/runners/Test-FDArmy.ps1 -Label NEW_LABEL -Mode infantry -Port 37026
./tests/runners/Test-FDArmy.ps1 -Label NEW_LABEL -Mode titan-core -Port 37024
./tests/runners/Test-FDInfantry.ps1 -Label NEW_LABEL -Mode titan-core -Types @('ion','vanguard','legion') -Port 37023
./tests/runners/Test-FDInfantry.ps1 -Label NEW_LABEL -Mode integration -Port 37021
```

Army results stay in `.fd-preparation/test-results/fd-army-2026-11-02`;
listen-server results stay in `.fd-preparation/test-results/fd-infantry-2026-10-29`.
Those dates mark the original series, not every later run date.

| Evidence | Result and scope |
| --- | --- |
| `ai-rollback01` | Passed original one-time shop purchase, repeated-click guard, 5+4 delivery, role HP, retry/upkeep, disk checkpoint, dome/battery services and transport cancellation after paid-training removal. |
| `earning02` | Passed exact 5x Titan-damage credit, unchanged enemy multiplier, actual infantry/Reaper damage earning Core, and Monarch Core use/cleanup. |
| `infantry24` | Passed damage fields, friendly proficiency/direct aim, actual hits from every infantry role, native Archer switch against heavy armor, and friendly Titan hits/kills against infantry. |
| `combatcores14` | Passed actual Scorch and Tone Core use and cleanup at normal movement speed. |
| `legion02` | Passed native Smart Core use and cleanup, including NPC-safe sound calls. |
| `customcore02` | Passed UI/client/server and actual personal Archon Storm Core and Brute Barrage Core use/cleanup without Enhanced Auto-Titan. |
| `allcores15` | Passed the complete seven-native-chassis Core use/cleanup regression, exact 5x credit and actual infantry/Reaper damage credit. |
| `personalcore05` | Passed personal Northstar, Ronin, Tone and Scorch Core use/cleanup without Enhanced AI. |
| `personallegion01` | Passed personal Smart Core use/cleanup without Enhanced AI, using normal ready/target checks. |
| `infantry27` | Passed every role firing, actual Archer damage to a Titan, switching back to rifle for infantry, and actual friendly Titan anti-infantry hits. Range targets are held still; friendly movement, vision and projectiles remain native. |
| `ai-integration03` | Passed current squad shop/payment, 5+4 delivery and HP, dome/battery service, retry/upkeep, disk checkpoint and active transport cancellation/cleanup. |
| `personalguard02` | Passed personal Ion and Monarch Core use/cleanup in Guard mode without Enhanced AI. All three configured Monarch upgrades were recorded in the owner's run state. |

Earlier `core12` and `cores13` contain successful Ion, Northstar and Ronin
activation/cleanup assertions but failed later chassis checks. They are not
whole-run passes. The later complete regressions above supersede those failures.

## Repairs found

- The technician's light Pilot model did not move/fire. The same test body fired
  with a native Militia grunt model. The owner approved that model on 2026-11-03;
  the battery role and 750 HP stay the same.
- The native switch helper reads `holster_type`, which Archer does not define.
  The friendly specialist now uses the real anti-Titan inventory type.
- Native Upgrade Core and Smart Core sound calls assumed a player owner. NPCs
  now use the native spatial third-person sound.
- Zero-charge Smart Core is skipped by the native charged-Core selector. The
  friendly AI uses its native attack callback after ready/target checks. Upgrade
  Core uses its native NPC callback and needs no enemy.
- Personal Follow/Guard use flight schedules only for flight chassis.

Early diagnostics slowed friendlies, which also slowed native movement/turning
and gave misleading firing failures. Final fixtures keep normal friendly speed.
A zero-speed diagnostic crashed and is not used. Failed runs remain failed evidence.
The first integration retry stalled before loading; another exposed a test-only
fixture-linkage error. Both are failures, not gameplay evidence. `ai-integration03`
passed after correcting the fixture. The owner approved the friendly-only rifle
and Spitfire damage/burst changes on 2026-11-03.

## Remaining player checks

Check early/late waves and difficulties: ability timing, Core groups/range/clear
sight, visible effects, spoken dialogue, Follow/Guard, infantry crossfire and
technician battery service. Automated checks do not prove audible dialogue,
physical controls, all maps, full matches, natural retries/Resume or LAN play.
Core use/cleanup does not prove every projectile hit its target.

The one-guard/two-hunter jobs, 30-second replacements, immediate initial/retry
drops, first-retry refill and saved progression retain their existing rules.
