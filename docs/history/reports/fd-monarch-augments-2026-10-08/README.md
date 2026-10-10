> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Monarch and first augment batch — 2026-10-08

Installed in R2NorthstarFDBots: **Local.FDRoguelike 0.3.0 / Local.FDPowers 0.4.0**. The user authorized this batch after choosing normal Monarch health/shield, an 8% core-upgrade heal, direct keys 1–9, Titanless reload/tactical buffs and unlimited Hard+ reserves with normal reloads. Back to Basics is removed. Gameplay success remains for the user to confirm.

## Installed

| Change | Behavior |
| --- | --- |
| Monarch | Normal starting health/shield. First three uses retain selected native upgrades. Uses 4–10 add an unowned native upgrade plus +10% baseline health/shield/reload/dash per step and native movement boost. All nine IDs are tracked, including native/Aegis upgrades. Stats only after exhaustion; cap 10. |
| Healing and lifetime | Steps 1–10 heal 8% max health and refill shields. Later cores refill shields only. Earning charge and restoring stats never heal. Actual soul death resets Monarch; retry/load cleanup preserves it. Ordinary builds and paid ranks stay separate. |
| Emergency Reserve | One lethal-hit prevention per wave/type, leaves 10% max health. Same-wave replacement/retry does not refresh it. Executions/forced deaths bypass protection. |
| Shield Gate | Shield break gives 30% reduction for three seconds; full shield recharge rearms it. Forced deaths bypass protection. |
| Afterburner | Requires Ion Borrowed Flight. Keeps native dash bursts during flight; spends normal dash charges. |
| Titanless | Eject/self-destruct existing Titan; block calls, earning, Titan purchases and unusable offers. Double pilot health, native Amped Weapons, +50% reload rate and 2× tactical recharge. Hard/Master/Insane refill reserves without changing the magazine. Pilot upgrades still work. |
| Controls | Direct keys 1–9, no pages. Flight occupies 1 and shows ready/active/cooldown text. Other slots are vacant; replacement abilities keep native buttons. No ownership cap. More than nine added active powers remains future work. |
| Rewards/save | 15 IDs. Defense and Ion Mobility can reach the four-augment +10% total bonus; two gives +5%. Schema 3 migrates older saves and stores Reserve consumption with Monarch/Titanless state. Saving remains at wave end. |

Native core combinations use the existing Arc Rounds/Battle Rifle, Missile Racks/Multi-target Missiles and Energy Transfer/Energy Field combo mods. Maelstrom uses **Electric Smoke**, not the ordinary NPC smoke ability. Native/Aegis mods are retained. Movement boost uses native Stim's documented 2.0 scale assumption; actual walking/sprint/dash timing remains manual.

The existing `cmd fd_power_test_core` now charges Monarch Upgrade Core too. It does not advance progression; use the normal core button afterward. Ion still requires owned Flight for this diagnostic.

## Verification

Final evidence: monarch-augments10 log (local evidence archive) and status (local evidence archive). Plugin-free isolated Black Water Canal Hard server, port 37017; only the exact test process was stopped. User processes were left alone.

- Model: uses 3/4/9/10, unique IDs, pool exhaustion/cap, real-death reset function versus cleanup preservation and serialized state; stable offers, schema-1/2 migration, per-type ownership, Reserve wave marker, Gate duration/rearm and reachable category milestones.
- Native fixtures: all nine upgrade mods and their combinations, Superior Chassis health, shield/reload scaling and repeated restore without extra scaling/healing; Titanless reload/tactical values, native amped mods and reserve-only refill with unchanged clip.
- Typed menu/client logic through SERVER stubs: nine keys registered, mandatory card behavior, existing purchase routes and Titanless Titan-rank blocking while pilot ranks remain enabled.
- Asset scan: largest weapon modifier entry count 161, largest merged player ClassMods count 21; below the existing 200/32 limits.

Early checks caught and fixed a typed cross-module call, a typed-array expression, an NPC fixture's one-tactical limit, a client-only movement ConVar and the wrong smoke class. Final checks report no script/compile errors. The pre-existing Arc Cannon KeyValues warning remains; this pass does not validate that disabled optional weapon.

**Limits:** native CLIENT rendering/input, real player damage, flight/dash timing, ejection/embark, actual death/retry, Aegis stacking and durable restart/save recovery are still manual. Serialization and reset-function checks do not prove a successful disk resume. Safe I/O was skipped in this check because the earlier empty-server callback test timed out.

## Remaining content

Battery Shell, Emergency Thrusters, Long Stride, Execution Lottery, Salvage Drones, Battery Thief, wider borrowed abilities/cores, Core Reserve, Overdrive, Extended Operation, Emergency Activation and Encore remain unimplemented. Battery Thief is not offered until native execution/chassis checks pass. Back to Basics is removed.

Archon/Brute4 integration, 20-wave definitions, wave-15/20 tuning, defender randomization, recruits, Side Objectives, wider maps and radio remain separate later work. Black Water Canal Hard remains the launcher setting and still has five waves.

## Files and recovery

Core logic: `Local.FDRoguelike/mod/scripts/vscripts/fd_rl_monarch.nut`, `fd_rl_augments.nut`, `fd_rl_server.nut`, `fd_rl_client.nut`, shared/menu scripts and the native Upgrade Core override. Existing native Titan damage/call/earn-meter hooks enforce protection and Titanless restrictions. Generated weapon/player settings hold reload/tactical/dash modifiers. Local.FDPowers handles flight/dash and the charge diagnostic.

Backup: `.fd-preparation/backups/fd-monarch-augments-20261008`. It includes both previous local mods, affected native scripts, current docs, enabled-mod metadata and a separate save copy. User saves were not edited. Generated assets come from `.fd-preparation/staging/build_fd_progression_assets.py`; `.fd-preparation/staging/update_fd_monarch.py` records the one-time patch and must not be rerun over current source. Build manifest (local evidence archive) lists hashes for installed source/assets.

Start with the [manual guide](manual-test.md). Current content status is also in [FD-Augment-Catalog.md](../../../design/FD-Augment-Catalog.md).
