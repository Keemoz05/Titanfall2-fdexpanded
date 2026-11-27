# Earlier design decisions

Use the [current plan](../design/FD-Roguelike-Plan.md) for active rules.

## Shared build decision

The approved rework replaced per-chassis ownership with one Titan collection per player. Keep compatibility separate from ownership. The chosen next chassis must leave a living Titan unchanged. Preserve paid records, restore the same inventory after borrowed casts, and keep older over-cap saves readable. Keep Pilot augments separate with one combo.

## Other decisions

- Preserve manual Save and Leave and Resume. Keep normal Retry limits and roll back failed-attempt earnings only.
- Keep the native shop, Command Centre and Tab layouts. Use the current [interface rules](../design/FD-UI-Proposals.md).
- Keep twenty waves and new commander features deferred. Older prices, proposals and installer directions are historical.
- The ten-to-twenty infantry upgrade plan replaced the old twenty-soldier purchase. Preserve older purchased squads through the [current migration rules](../design/FD-Infantry-Support.md).

The local cleanup backup contains the full November 10 snapshot.
