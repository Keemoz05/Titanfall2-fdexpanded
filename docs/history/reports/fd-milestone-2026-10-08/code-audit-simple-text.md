> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Code audit and simple text — 2026-10-08

Checked the active `R2NorthstarFDBots` sources against the user's four TODO groups. This request changes text/settings and audits code; it does not implement the missing expansion groups.

| Requested group | Code status |
| --- | --- |
| Monarch progression | **Missing.** Native first-three upgrade logic remains. No ten-use progression, random unowned upgrades, exhaustion fallback, scaling or real-death/reset versus retry/resume restoration. |
| Augments and controls | **Partial.** Eleven augment IDs, per-type ownership, category counts and +5% at 2 / +10% total at 4 exist. Wider named entries, Titanless effects, Battery Thief compatibility work, Back to Basics conflicts and ability pages are missing. |
| Archon / Brute4 | **Research only.** TitanFramework and both packages exist in a separate test profile, not the active mods. Active rewards, stat application and save validation support seven native Titan types only. |
| Twenty waves | **Missing.** Homestead and Black Water Canal each append five waves. Basic native victory/failure, retries and path-failure cleanup exist; no twenty-wave content or wave-15/20 tuning/validation. |

## Source evidence

- Run fields, allowed types and reward pool (local evidence archive): `monarch` is only an initialized placeholder. `titanless` defaults false and is read by offer/purchase filtering, but no reward sets it or implements self-destruction, blocked calls, 0× gain or pilot buffs.
- Core-use callback (local evidence archive) only implements Second Wind. Native Monarch override (local evidence archive) branches on native counts 0/1/2 and then increments the native count; it does not implement the requested later steps. Its shield-refill/current-health preservation is separate from progression.
- Category arithmetic (local evidence archive) already returns 0.05/0.10. Defense raises shield capacity; Mobility raises dash recharge; Firepower raises reload rate; Core raises charge gain. The current eligible pool reaches two but no category reaches four. Four-bonus code is therefore unreachable in normal play.
- Client input (local evidence archive) registers only `KEY_1` for Ion flight. Flight HUD (local evidence archive) uses text. No page input, page indicator, generic power-slot mapping or more-than-ten-power handling exists.
- Active mod directories contain the three Northstar mods and four Local FD mods. Earlier [Archon/Brute4 research](../fd-expansion-2026-10-07/README.md) passed isolated server compilation/registration/weapon fixtures. It does not establish player selection, client assets, controls, cores, combat, Aegis or replacement.
- Homestead definitions (local evidence archive) append wave1–wave5. The match loop (local evidence archive) uses the actual wave array length. NPCStuckTracker (local evidence archive) counts repeated path-failure signals and kills affected NPCs; its comment is not proof of a general ten-second stuck-enemy timeout.

Uses 3/4/9/10, duplicate prevention, Monarch death/resume, the listed power lifecycle/conflict checks, community Titan gameplay and a full twenty-wave run remain unverified. Missing features cannot pass those checks yet. Side Objectives, broader recruits/maps and radio remain deferred.

## Changes made

- Shortened all augment descriptions and shop/curse explanations. Kept percentages, requirements, caps and no-heal/no-refill meanings. Displayed Firepower replaces the longer Firepower/Arsenal label; internal category IDs stay the same. Existing layout and purchase behavior are retained.
- Set launcher settings (local fallback file) to **Black Water Canal / Hard**, port 37016. Separate manual/fallback launchers retain their fixed settings.
- Save loading (local evidence archive) starts a fresh custom run on map/playlist mismatch. Backed up the existing run file and changed sources/settings under `.fd-preparation/backups/fd-simple-text-hard-20261008`. Existing saves were not rewritten.
- Recorded the requested future controls: digit keys within the current ability page, one reusable page-change input and a visible page number.

## Verification

Launcher `-CheckOnly` passed for the new settings; no active profile server/client was running at that check. The isolated runner now accepts map/playlist parameters while preserving its default Homestead Easy checks.

`simple-text-hard02` passed on Black Water Canal Hard, port 37017, plugins disabled: MODEL PASS, native ASSETS PASS, typed menu/client logic with UI stubs PASS, FINISHED, no detected script/compile errors. Exact task-owned PID 21284 was stopped. Log (local evidence archive), status (local evidence archive). The earlier sandbox attempt stalled before map initialization; the successful normal-access run supersedes it. The existing Arc Cannon KeyValues warning remains.

Native rendering, connected gameplay, Hard balance and durable save/retry behavior were not tested. Restart the server and game, then use the combined launcher to load the new text/map/difficulty.
