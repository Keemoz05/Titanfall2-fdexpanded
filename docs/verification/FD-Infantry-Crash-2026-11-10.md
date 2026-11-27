# Infantry shooting-cover crash

The November 8 and 10 dumps show the same native fault. A soldier reads address `0x9f4` at `server.dll + 0x318890`. Its `shootingCover` pointer at offset `0x1a60` is null. The exact earlier movement transition is unknown. See `R2NorthstarSoloFD/logs/nsdump2026-11-10 17-30-58.dmp` and `nsdump2026-11-08 11-39-46.dmp`.

The repair disables shooting cover for custom infantry through spawn, restore and orders. It keeps valid movement goals and checks human-hull clearance before dismount. Transport solid warnings still occur.

`cover-crash03` passed 90 seconds of pre-upgrade stress, 15 order changes, 6,000 no-cover checks and native Retry. `cover-weapons03` passed real rifle and Archer hits. `cover-roles01` timed out on Titan melee. The later `infantry-resupply-crash02` stopped at nineteen arrivals before stress.

See `.fd-preparation/test-results` under `fd-infantry-crash-2026-11-10`, `fd-infantry-2026-10-29` and `fd-army-2026-11-02`. See the [upgrade record](FD-Infantry-Upgrades-2026-11-10.md) for current save checks.

**Player check.** Test landings on all maps and repeated orders under fire. Record solid warnings and any new crash dump.
