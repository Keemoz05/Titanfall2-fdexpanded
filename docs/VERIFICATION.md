# Verification

Native fixtures check specific functions. Player tests cover physical controls, normal combat, natural Retry, manual Resume, full matches and LAN. See the [player checklist](MANUAL_TEST.md) and [test runners](../tests/README.md).

- [Infantry upgrades](verification/FD-Infantry-Upgrades-2026-11-10.md) and [cover crash](verification/FD-Infantry-Crash-2026-11-10.md).
- [Friendly AI](verification/FD-Friendly-AI.md) and [support repairs](verification/FD-Friendly-Repairs.md).
- [Command, Pilot and Evolution checks](verification/FD-Command-Pilot.md).
- [Economy, shields and infantry health](verification/FD-Balance-2026-11-08.md).
- [Earlier crash and release evidence](history/Verification-Evidence-2026-10-27.md).

## Retired test checks

On 2026-12-06, `retire-testrun-03` (`Test-FDTestRun.ps1`) passed in a fresh test copy, through wave 5 with 5,000 coins, Ready, enemy spawns, saved Resume, cancellation and a normal wave-1 Start. Two stale checks were retired first (fresh-start builds and the old reward-card menu), and Air Control now expects 1.25x speed and 2.5x acceleration. `retire-balance-01` (`balance`) passed after its old Monarch Core section was retired.

## Evolution trials by difficulty

On 2026-11-22, `trials-difficulty-02` (Command `-Trials`) passed 156 checks in a fresh test copy. It checked all twelve trial targets on all five difficulties, Scorch counting only the Thermite Launcher, Monarch getting Core progress instead of a trial, and Energy Siphon no longer marking enemies. The first run, `trials-difficulty-01`, passed the same checks but missed the Railgun weak spot in its aim probe; the rerun hit it. `monarch-no-mark-01` (`monarch-rearm`) passed Cores 4–6 with the old Monarch path removed. Whether each goal can be finished in one hard-fought wave is a player check. Results are in `.fd-preparation/test-results`.

## Monarch six-Core path

On 2026-11-20, `monarch-cores-final` passed in a fresh test copy. It covers no Monarch trial or card and Core 4 with real Siphon input. Core 4 makes a 350 area (500 with Energy Field), Smoke at the impact, a 30% enemy slow and ally shield restore without spending a Smoke charge. Core 5 makes native Energy Thief executions faster: 4.7 seconds before and 3.3 seconds after, with the battery still given. Core 6 gives all nine upgrades with the 500 Siphon area. A later run, `monarch-core6-02`, checked Superior Chassis at Core 6: health went from 8,000/10,000 to 13,000/15,000 and stayed after the stat refresh. Maelstrom reached the held Smoke charge. `trials-core6-01` passed again after this fix. The old Monarch trial and Siphon mark were removed on 2026-11-22. Results are in `.fd-preparation/test-results`.

## Expedition Multi-Target Missiles

On 2026-11-21, `superior-health-2` (`monarch-missiles`) passed in a fresh test copy. Superior Chassis raised Monarch's maximum health from 10,000 to 15,000, and the cockpit health bar grew from 4 to 6 segments (before and after screenshots). The game only recounted the bar when Monarch's upgrade count changed, which happens before the mod adds the health. Now the server sends one `fd_rl_health_segments` command when it adds the health, and the client recounts the bar then (no constant polling). Results are in `.fd-preparation/test-results/fd-next-2026-10-18`.

On 2026-11-21, `expedition-monarch-5` (`monarch-missiles`) and `expedition-borrowed-3` (`missile-volley`) passed in fresh test copies after the pod, speed and Siphon changes. Rockets now fly at 2200 with 550 homing. The Expedition pod (`atpov_titan_bt_rocket_pod`) sits at the native viewmodel spot, with draw, charge, attack and holster animations; its muzzle measured at 56 forward, 16 left and 10 up. The `missile-paint` screenshot shows the pod, the native rocket icons and lock rings with lock counts on two Titans. Energy Siphon with ability rank 2 and Energy Transfer kept a stable mod order and refilled 25 ammo in 3 seconds; before the fix the half-second refresh reordered and rebuilt it, which restarted its refill delay. Feel, aim and LAN remain player checks. Results are in `.fd-preparation/test-results/fd-next-2026-10-18`.

On 2026-11-20, `expedition-monarch-1` (`monarch-missiles`), `expedition-borrowed-2` (`missile-volley`), `expedition-rearm-1` (`monarch-rearm`), `expedition-issues-1` (Command `-Issues`) and `expedition-model-6` (catalog `-ModelOnly`) passed in fresh test copies. They used real ordnance, power-key, primary-fire, Siphon and melee input. `expedition-monarch-1` passed every case, but its runner reported a cleanup failure because an outside log reader held the log open; the copy was removed afterwards. The catalog model now expects Superior Chassis to add its health once per Titan life, Titanless runs to allow Titan purchases, and free cards to fall back to cash only when every Pilot augment is owned. Feel, lock markers, crowds and LAN remain player checks. Results are in `.fd-preparation/test-results/fd-next-2026-10-18`, `fd-catalog-2026-10-14` and `fd-command-2026-11-05`.

## Monarch Full Rearm and missile reset

On 2026-11-19, `monarch-rearm-final`, `monarch-missiles-final`, `missile-volley-final` and `ability-hud-reset-02` passed in fresh test copies. They used real Upgrade Core, Rearm, ordnance and borrowed-power input. `catalog-reset-model-03` passed all missile and Monarch model checks. It then stopped at an unrelated Titanless Shield Gate purchase check. Results are in `.fd-preparation/test-results/fd-next-2026-10-18` and `fd-catalog-2026-10-14`.

The `balance` mode passes its borrowed missile section. Its older Monarch check expected 11 normal Cores to grant all nine upgrades, but the current rule keeps three selected upgrades, so that check was retired on 2026-12-06.

The player still checks Full Rearm feel, a doomed Titan, Rapid Rearm, LAN and the damage balance without the 80% cut.

## Master Grunt damage

`master-all-targets06` passed 116 native assertions on 2026-11-13. It started in Master and checked Auto-Titan, damageable prop and Harvester health and shield damage across waves 1–5 and all five difficulty branches. It also checked preparation, Harvester weapon rules and non-Grunt damage. The fixture used a controlled 2.5× multiplier, which matches the value read from the installed Master playlist. The runner removed its temporary profile. See `.fd-preparation/test-results/fd-grunt-damage-2026-11-13`.

`master-only-master01` and `master-only-insane01` passed in separate server launches. The same test hits dealt 75 versus 250 damage to an Auto-Titan and 30 versus 100 to a prop and both Harvester layers. Both runs removed their test profiles.

Player testing still needs to cover Pilots, piloted Titans, support units and normal match balance. The earlier wave 1–3 rule was tested by `grunt07` under `.fd-preparation/test-results/fd-grunt-damage-2026-11-02`.

## Test run and profiles

`test-run07` passed the main-menu command and replacement checks. `controls06` covered normal wave-1 start and the wave-5 test path. Profile tests covered separate saves and legacy adoption. See `fd-test-run-2026-10-30`, `fd-profiles-2026-10-28` and `fd-profiles-menu-2026-10-29` under `.fd-preparation/test-results`.

On 2026-11-13, `profile-final-720-20261113` passed the native profile checks at 1280×720. `profile-pointer-1080-20261113` passed 40 mouse clicks at 1920×1080, including focus and selection, cancel, deleting active and inactive profiles, and creating a replacement after the last deletion. The profile disk/UI mock passed 18 checks, including write and activation failures. Native screenshots and logs are in the profile menu results folder above. Physical keyboard and controller navigation and text entry still need player testing.

The latest live crash report recorded heap corruption during the return from Titan selection through `mp_lobby`. The log ended before the Profiles menu opened. `profile-delete-after-setup03` passed the new exit path on Master Homestead. It used the Titan selection Back handler, returned directly to Main Menu, verified that Resume still appeared for the saved run, and deleted the active disposable profile. Check the same sequence with physical controls.
