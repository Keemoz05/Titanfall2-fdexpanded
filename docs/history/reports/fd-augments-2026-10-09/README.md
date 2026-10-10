> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Augment revision: batch 1

Installed source on 2026-10-09 (Asia/Kuala_Lumpur) in **R2NorthstarFDBots**. Local.FDRoguelike / Local.FDPowers are **0.5.0**. This begins the user-authorized catalog revision; wider content remains on the To-Do list. Restart the server and game normally to load it.

## Installed behavior

- Nine implemented catalog IDs: Flight, Particle Wall, Field Repair, Second Wind, Emergency Reserve, Shield Gate, Afterburner, Emergency Thrusters and Titanless. Seven retired stat starters no longer appear or apply. The category is **Firepower**; Particle Wall counts as **Defense**.
- Emergency Reserve intercepts the native doom threshold before `HandleKillshot`, leaving 10% maximum health once per Titan lifetime. Its consumed marker stays through waves, switching, retry cleanup and checkpoint restore. Real soul death clears it for the next lifetime; stale death callbacks cannot clear a later lifetime. Executions, forced destruction and doomed health loss bypass protection.
- Shield Gate reduces damage by **80% for 3 seconds**, including the shield-break hit's health overflow. Full shields rearm it. A separate timed native FD shield HUD animation is sent when Gate activates; repeated activation replaces the prior indicator. Rendering remains manual.
- Emergency Thrusters gives the confirmed **+50% speed for 3 seconds** on the native doom callback. Prevented doom does not trigger it. A soul follows actual undoom state to rearm for a later doomed transition; ordinary repeated damage cannot retrigger it.
- Flight and Afterburner use native/custom Titan identities and exclude Northstar. Existing six-second flight and 18-second cooldown after ending remain; Afterburner spends normal dash power. Player/community movement and airborne combat remain manual.
- Particle Wall calls the native wall helper directly: **6 seconds active / 10 seconds cooldown from deployment**. It consumes no native offhand slot and retains Gun Shield. Field Repair restores 10% maximum shield per created wall, capped.
- Flight/Wall receive the next free **key 1–9**, in acquisition order. Keys validate and save per Titan type. Session cooldowns are independent per type; switching/retry does not wipe their tables. HUD text displays assigned keys and ready/active/cooldown state. No ownership cap or overflow scheme was added.

Confirmed follow-up: native Titan ability duplicates are allowed with independent add-on cooldowns. Tone is now eligible for added Particle Wall while retaining its native Wall. Flight still explicitly excludes Northstar. This allows one owned added copy of an augment, not repeated grants of the same augment ID. Planned pilot duplicates remain allowed independently.

## Save migration

Schema **5** migrates schemas 1–4. Valid augments, paid ranks, cash, Monarch/custom loadouts, reward markers and valid card positions are retained. Retired owned IDs are removed; retired free cards and sale become cash in place without a reroll. A consumed legacy Reserve marker remains consumed until real death. Existing active IDs get keys in stored acquisition order. New runs start empty.

Only the normal wave-end writer makes live changes durable. Existing run files were not manually edited or reset. Key assignments and Reserve consumption are durable fields; session ability cooldown timestamps are not saved. Actual checkpoint write/restart recovery remains a gameplay check.

## Verification

Passed with explicit throwing checks in isolated plugin-free profiles on port **37017**:

- `batch1-ui02-startup.log` / status: Homestead Easy, server compilation, model checks, typed menu/CLIENT logic using stubs and native damage/equipment fixtures.
- `batch1-final-canal-startup.log` / status: same final checks on Black Water Canal Hard.
- Schemas 1–5, retired-ID/card migration, cash/rank/Monarch retention, prerequisites, category milestones, stable keys, invalid/duplicate key rejection and no retry offer refresh.
- All seven standard Titans plus Archon/Brute4: native wall creation and unchanged defensive weapon; repair/cap; Gate break-hit 80% reduction, following hit and expired window; real native damage reaching Reserve before doom; subsequent doom applying the Thrusters speed effect. Custom weapons, three cooldown slots and Aegis registries also retain the earlier selection checks.

Damage fixtures add an ownership resolver **only inside the copied test profile** so ownerless NPCs can use a supplied test build. The real native damage callbacks and production augment hooks run. This does not test the human owner lookup, player controls, elapsed movement duration, visual rendering or durable saves. Those are in [manual-test.md](manual-test.md).

Follow-up `native-duplicates-tone-startup.log` / status passed on Black Water Canal Hard after the user confirmed native Titan duplicates. Tone is eligible in model offers, and an added native wall creates while Tone's native Wall has no ready ammo, without refilling or replacing that native ability. The other nine-Titan, save/model and UI-stub regressions also passed. Player input/cooldown timing remains manual. `native-duplicates-changes.diff` records this follow-up.

An existing unused base Arc Cannon KeyValues warning remains. Early logs retain fixture typing/setup failures and sandbox Windows-handle/CIM limitations. Final task-owned servers were stopped by exact process identity. User-launched game/server processes were left alone.

## Remaining work and decisions

Execution Cover, Backup Guns, other borrowed abilities, Battery Thief, pilot combos/HUD, Core effects/500% storage and the Tab overlay remain planned. The new active-key infrastructure supports later add-ons; held shields still need their own safe lifecycle and timings.

The user accepted these **later Core test rules**, recorded in the main plan/catalog: Core Reserve stores up to 25% overflow before the four-Core milestone and adds no capacity above 500%; Emergency Activation starts at 50% for proportional duration cores, while instant/Monarch cores require 100%. They are not installed in this batch.

## Source and recovery

Backups: `.fd-preparation/backups/fd-augment-batch1-20261009`. Runtime source changes are limited to the two local mods. Docs and command guide were updated. `source-changes.diff` and `installed-files.json` record the batch.

Runner: `.fd-preparation/staging/Test-FDAugments.ps1`; fixtures: `fd_augment_verify.nut`, `fd_augment_model.nut` and `fd_augment_ui_stub.nut`. Test stubs/ownership injection are absent from the active profile. Historical runner labels/logs are retained and are not launch presets.
