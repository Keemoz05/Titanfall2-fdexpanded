> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Armory and augment acquisition — 2026-10-08

Installed: Local.FDRoguelike **0.2.1**. User authorized concise shop text, Armory naming, mandatory cards and acquisition animation.

- Armory contains only **Open Armory**. Removed Free Reward, card-to-shop shortcut, footer notices and long explanations. Shortened augment descriptions.
- Pending cards block Back/Escape and custom shop/purchase commands. Periodic state updates restore dismissed pending cards, but do not reopen them while a click awaits server validation. A claimed reward cannot reopen disabled cards.
- One card click submits the choice and closes. Successful free/paid grants call the same acquisition helper after the claim/purchase marker is set. Paid success closes the shop.
- The helper reuses Northstar's announcement queue and native `ANNOUNCEMENT_STYLE_FD_ITEM` animation (`ui/harvester_shield_use.rpak`), showing the selected name and category icon. Updates, rejected purchases and stale claims do not trigger acquisition. Consecutive acquisitions use the native queue.
- Test price remains 1 coin. Existing save schema, rewards, ranks and game logic remain in place.

## Verification

`armory-acquisition02` passed on isolated port 37017, plugins disabled:

- Server/model: prepared/unclaimed choice gate, release after claim, stable retry offers, per-type ownership/ranks, eligibility and schema migration.
- Native stat fixtures: reload, damaged health/shield preservation, Titan cooldown rank/removal and Power Shot data.
- Menu/client stubs: Back blocking, pending choice over shop, update recovery, in-flight/duplicate-click guard, Armory-only labels/blank description, removed controls, purchase routes, affordability, acquired-shop close and chunked state delivery.
- No script/compile errors; verification finished and exact task-owned PID 3040 was stopped. The existing Arc Cannon KeyValues warning remained. User-launched processes were left alone. Safe I/O was skipped in this UI check; earlier readback limitation remains.

Evidence: log (local evidence archive), status (local evidence archive). Backup: `.fd-preparation/backups/fd-armory-acquisition-20261008-110720`.

The user's latest screenshot confirms the prior transparent colored shop displayed. The new mandatory cards and acquisition animation still need a native gameplay check after restarting both server and game. Follow the [manual guide](manual-test.md). Save/retry durability remains a separate manual check.
