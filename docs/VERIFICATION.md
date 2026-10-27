# Verification status

Updated **2026-10-28**.

The Ion/Triple Jump fix passed the focused native `laser-jump05` run on
2026-10-28. Native and borrowed gold Laser Shot add a flat 50-point bonus with
meter ranks 0/5 and Core Conduit off/on. Normal borrowed grants, misses, storage
caps and existing charge were checked. Actual client jump input passed at
16/80/220 ms gaps, with gravity-adjusted lift, fourth-jump rejection and landing
reset. Direct checks also cover horizontal momentum, fresh-press ordering,
wall-jump budget and ownership. Native sound calls ran, but the runner uses
`-nosound`: boost sound, movement feel and natural wallrun transitions still
need player testing.

Evidence is under `.fd-preparation/test-results/fd-next-2026-10-18/laser-jump05-*`
and `.fd-preparation/test-results/fd-ion-jump-20261028/`. The test profile was
removed. Source hashes, 73 upstream override hashes, the Git allowlist, runner
syntax and diff whitespace passed. The full repository verifier still stops at
the pre-existing missing `CONTRIBUTING.md`.

The owner has performed player testing and reports that the game works
successfully so far. This replaces the earlier general gameplay-testing warnings.
Specific maps, full-match outcomes, LAN and fresh-install coverage were not listed.

- Source hash checks passed: 275 local files and 73 upstream overrides.
- Earlier native checks and failures remain in the [evidence record](history/Verification-Evidence-2026-10-27.md).
- The earlier native `packages/` startup stall is not marked fixed by this report.
- Documentation links pass. The full repository verifier still expects the
  already-missing `CONTRIBUTING.md`.

Use the [regression checklist](MANUAL_TEST.md) after future changes. It is a
reference, not a list of newly reported failures.

Packaging and upload remain on hold. The existing ZIP is an outdated review
snapshot. See [release readiness](release/Thunderstore-Readiness.md) and
[remaining work](design/FD-Roguelike-TODO.md).
