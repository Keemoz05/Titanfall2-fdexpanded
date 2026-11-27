# October verification evidence

## Save and Leave crash

The owner reported a crash after Save and Leave on 2026-10-22. The live profile has `nslog2026-10-22 21-53-47.txt` and `nsdump2026-10-22 22-04-27.dmp`. The dump shows a null access in the script VM at `server.dll + 0x30312`, reading `0x38`. The responsible script is unknown.

Later tests passed Save and Leave from preparation and combat with evolved world equipment. The exact crash remains open. If it returns, collect the new log and dump. Use [the dump reader](../../tools/inspect_minidump.py). Treat the November infantry cover crash as a separate fault.

## October player and release checks

The owner reported successful play on October 27. The report gave no list of tested scenarios. Keep individual open checks in the [TODO](../design/FD-Roguelike-TODO.md).

Early isolated package checks passed. The native package-path startup stall remains open. See [release readiness](../release/Release-Readiness.md). Local evidence stays in `.fd-preparation/test-results`, including `release-preparation-2026-10-27`, `fd-resume-2026-10-12` and `fd-next-2026-10-18`.
