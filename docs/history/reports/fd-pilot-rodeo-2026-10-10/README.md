> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Pilot Battery Raider — 2026-10-10

Installed in `R2NorthstarFDBots`: Local.FDRoguelike **0.5.6**, schema **6**. User accepted **2× stealing speed**, **+2 battery capacity** and **+100% rodeo damage**.

Battery Raider is a passive pilot reward in the existing free/paid/reroll pool. It uses shared run ownership, separate from Titan builds and the planned pilot tactical-combo slot. Ownership survives same-session death, type switching and retry; fresh sessions clear it. Titanless can acquire it. Owned copies disappear from every chassis's outstanding offers by replacing only that ID with cash, without rolling other cards again. Server eligibility rejects duplicate grants and paid stale offers before charging. Acquisition announcements retain the chosen name while those offers change.

The reward card uses the Pilot category and does not increment Titan milestones. The Tab strip lists pilot ownership alongside the equipped Titan build. Shop/reroll availability follows server eligibility, including the Titanless path. The existing layouts and native controls stay in use.

Native rodeo changes in both existing override files add two to the owner's battery limit (current FD baseline **1 → 3**), allow successful steals while carrying one or two batteries and double battery-removal/rodeo-grenade damage against enemy Titans. At full capacity, normal rodeo uses a grenade. Friendly battery insertion, ordinary weapon damage, the special nuke rodeo, battery-removal health-decay ticks and grenade animation speed are unchanged. Battery use and death drops use the native inventory.

`FirstPersonSequenceStruct` adds a default-1 playback rate. Battery removal sets 2 only for an owning pilot on an enemy Titan. Native sequence handling applies it to the first-person proxy and third-person actor and restores 1 on completion/interruption, before idle animations. Other sequences keep their default behavior.

Schema 5 migrates to schema 6 with an empty pilot-augment array while preserving builds/ranks/offers/markers. **Checkpoint reads/writes remain disabled**; this does not resume old files or save the current run.

## Validation

The task runner is Test-FDPilotRodeo.ps1 (local evidence archive). It creates an isolated plugin-free profile on port 37017, launches a hidden server and stops only the exact task-owned process. The test uses NPC ownership/inventory surrogates only in copied fixture scripts; none are installed in the active mods.

- Run model: nine chassis offer paths, Titanless pilot eligibility, duplicate rejection, shared stale-offer replacement, unchanged reward markers/seed, separation from Titan counts, type switching, fresh-run clearing, schema migration and checkpoint pause.
- Typed UI stubs: Pilot card rendering without indexing Titan counts, click command routing and Titanless shop/reroll enable/disable state. These do not prove native rendering.
- Native SERVER compilation, playback-rate setter/default rate and non-player isolation.
- Native removal damage on a live enemy Titan: normal steal/grenade and owned steals with 0/1/2 carried batteries versus the full-capacity grenade. Per-owner capacity is checked through the native helper. Actual human inventory interaction remains manual.

See `rodeo-final-status.json` and `rodeo-final-startup.log` for the final result. The existing unused Arc Cannon KeyValues warning remains unrelated to this change. Earlier attempts with a native battery panel and an independent panel prop did not finish the sequence in the empty-server fixture; no animation timing result is claimed. Visible 1P/3P speed, interruption cleanup, native carrying/use/drop behavior and Tab appearance require the [gameplay guide](manual-test.md).

Backup: `.fd-preparation/backups/fd-pilot-rodeo-20261010`. `changed-files.json` records changed installed sources/docs and their hashes. User-launched game/server processes and existing checkpoint files were left alone.
