> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# First playable milestone implementation — 2026-10-08

Latest revision: [Monarch and first augment batch](../fd-monarch-augments-2026-10-08/README.md), Local.FDRoguelike 0.3.0 / Local.FDPowers 0.4.0. It supersedes the shield-only core rule and 11-ID pool below. This page retains earlier milestone evidence. Wider content, community Titans and 20 waves remain incomplete.

Current revision: Local.FDRoguelike **0.2.1**. See [Armory/mandatory choice/acquisition update](armory-acquisition-update.md), [UI/cooldown/auto-resume update](ui-cooldowns-update.md) and [current test guide](manual-test.md). The 0.1.0 details below are retained as implementation history; resume choices, pilot health and the four-ID pool are superseded.

User authorized steps 2–7, cash fallback, separate purchased Titan ranks per type, and paid augment price **1 coin for testing**. No further clarification is needed for this scope. See [manual checks](manual-test.md).

Current status: code installed; automated server/model/native stat and menu-logic checks passed. User screenshots confirm the transparent colored shop. Mandatory cards, acquisition animation and full save/retry gameplay remain unverified. Next is the short user Homestead check, followed by Medium wave-5 curses; wider features remain later.

## Changes

- Local.FDRoguelike 0.1.0: run ownership, stable per-wave offers and reward markers, free three-card selection, three-section shop, six purchased stats, three simple curses, coherent versioned local checkpoints/profile saving and resume/fresh decisions.
- Local.FDPowers 0.3.0: existing Ion/Legion effects follow equipped run ownership; Particle Wall and Field Repair are separate. Key 1 activates owned Ion flight. Second Wind uses the native successful core-use callback.
- Narrow native FD hooks keep current cash/purchases across retries, keep Titan selection available between waves, keep shop access active, gate each new wave on the free choice and capture successful-wave/native post-match progression. Total defeat finishes the durable run without committing purchases from its failed wave.
- Generated native weapon/settings modifiers preserve other kit/Aegis mods. Rank modifiers scale from the native baseline, not the previous upgraded result. Identical native Close/Long Power Shot fields share one modifier to stay under the engine's weapon-data entry limit; the native ability script activates/removes it with either mode.
- Profile persistence uses an allowlist generated from the installed PDEF. Resume restores the saved selected loadout, pilot state, cash/retries/Harvester and per-type ownership. JSON is validated; a damaged main file tries the previous coherent checkpoint. Unknown load timeouts refuse overwriting.

## Evidence and limits

Connection fix (2026-10-08): the user reported CLIENT compilation failing at `fd_rl_client.nut:46` because global `ClientCommand` is UI-only. The flight key handler now uses `player.ClientCommand( "fd_flight" )`, following native `client/cl_player.gnut`. UI menu calls remain valid in their UI context. The verification runner now rejects bare `ClientCommand` in this client source before replacing the entity call for its SERVER-VM fixture; the earlier broad replacement hid this context error.

`client-command-fix-startup.log` and `client-command-fix-status.json`: MODEL PASS, ASSETS PASS, stub menu/client logic PASS, FINISHED, no script errors. Safe I/O was skipped for this targeted check. Exact task-owned port-37017 PID 18796 was stopped; user processes were left alone. This is not native CLIENT compilation or a successful connection test. Restart both server and game and reconnect to check the fix. Fixed client source SHA-256: `bb1da12758f4b9bbeb22625b12d7d76e8ba304922ffb4a4380e2b36ca4d82c11`; the original build manifest predates this fix.

The isolated profile is `.fd-preparation/staging/fd-milestone-test/profile`, port 37017, plugins disabled. Only exact task-owned verification PIDs were stopped. Active user processes were left alone.

- `assets01-startup.log`: MODEL PASS and ASSETS PASS for reload ranks, health/shield capacity, repeated-application protection, modifier removal and Legion Power Shot data.
- `final01-startup.log`: subsequent loadout/defeat/category hooks compiled; model/assets passed. Safe I/O wrote both test JSON files, but the asynchronous read callback did not return within the empty-server check. This is **not** a passing restart/recovery test.
- `client01` attempted a task-owned client. Northstar reported client/UI hook failures before the UI VM initialized. Native UI rendering and connected gameplay remain manual.
- `ui-stub08-startup.log`: final MODEL PASS, ASSETS PASS and UI logic/typed-script PASS. It checks selection/confirmation, insufficient cash, pilot-only buying, resume choices and chunked JSON delivery using explicit UI stubs in the SERVER VM. It does not prove native UI initialization or layout. Exact task-owned PID 7584 was stopped.
- Existing Arc Cannon KeyValues warning remains present in the native baseline; Arc Titans in this profile already use Leadwall. No claim is made that all native warnings are absent.

This milestone keeps the current five Homestead waves and small four-ID reward pool. Expanded content and full 20-wave difficulty work are later phases. Category thresholds cannot be reached with this pool. Interrupted reload milestones, type switching/embark, Aegis stacking, readiness/turret repair, real retries, XP durability and save recovery need the user's checks.

## Files and recovery

The build manifest (local evidence archive) lists active mod hashes. Generator: `.fd-preparation/staging/build_fd_milestone.py`. Runner: `.fd-preparation/staging/Test-FDRLMilestone.ps1`. Verification callbacks and UI stubs are enabled only in the isolated profile; active test helpers have no automatic trigger.

Original active files are backed up in `.fd-preparation/backups/fd-milestone-2026-10-07`. Restore with game/server closed; remove or disable the new Local.FDRoguelike mod as part of reverting its native integration hooks. Verification callbacks and UI stubs are enabled only in the isolated profile; active runtime test helpers have no automatic trigger or registered fixture command. No executable/DLL, antivirus, firewall, router or official launcher setting was changed.
