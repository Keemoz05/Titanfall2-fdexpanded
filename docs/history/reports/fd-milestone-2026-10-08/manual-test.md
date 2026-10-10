> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Current milestone gameplay check — 2026-10-08

Local.FDRoguelike 0.2.1 / Local.FDPowers 0.3.0. Restart both server and game to load source changes. Use Homestead Easy (five waves). The user judges gameplay success.

1. Close the game normally, use **Stop Local FD Titan Server.bat**, then **Launch Frontier Defense.bat**. Connect manually to `127.0.0.1:37016` if needed. A saved unfinished run must resume automatically; no resume/new-run prompt.
2. Before the next new wave, expect three colored cards over the game. Back/Escape and `cmd fd_shop` must not bypass the choice. Click a card once: it closes, grants one reward and plays the selected name/icon animation. Check focus/text wrapping; ordinary updates and retries must not replay the animation.
3. Monarch should have real augment offers rather than three cash cards. The pool has eight universally compatible IDs plus three type-specific IDs. Cash is expected only when eligible unowned content runs short; buying many 1-coin augments can exhaust it early.
4. Open `cmd fd_shop` as a pilot. Armory must show only Open Armory, with no Free Reward button or footer message. Buy an augment under Augments & curses: the shop closes and its name/icon animation plays once. A failed purchase must not animate. Check eight upgrade rows. Pilot tactical replaces pilot health. Buy ranks and compare tactical cooldown, Titan ability cooldown and dash recharge against rank 0. Titan ability rank 10 is -50% baseline time; tactical/dash rank 10 is +200% baseline recharge rate (one-third time). Dash speed is separate. Core charge/energy costs are separate; Sword/Shift core recharge overrides remain native.
5. Damage Monarch health/shields. Gain core charge without using the core: neither should refill. Select augments or change stat ranks while damaged: capacity may rise, current health/shield should not refill. Then **use** Upgrade Core: shields refill, current health stays unchanged. Superior Chassis can raise maximum health but must not heal current health. Report whether the problem happens at meter-full, core use, purchase, embark or type change.
6. Complete a wave and check **Wave-end checkpoint saved**. Restart both sides. Verify automatic next-wave resume, full-health pilot/no Titan, selected loadout, Harvester health, retries, cash and all per-type builds/ranks. Call the Titan normally. Old pilot health ranks should now appear as tactical recharge ranks.
7. Buy a rank after the saved wave, then close before finishing the next wave. Restart: both that purchase and its spent cash roll back. Check a real retry keeps current purchases/cash/curse/offers and does not grant another free card. Type switching restores each type's independent build/ranks.
8. Check Borrowed Flight (Ion/key 1, 6 seconds then 18 cooldown), Legion Particle Wall and separate Field Repair, and Second Wind (10% shield on actual core use). With the wider pool these powers are random offers, not guaranteed in the first wave.
9. Finish the run or lose all retries. The next match starts a fresh custom build and retains local XP/Aegis/unlocks/records. There is no manual discard-unfinished-run action.

For Medium+ separately, check wave-5 pending curse, wave-start activation, 200-coin intermission-only reroll and retry retention. Native purchases, readiness, turret repair, save corruption/recovery and complete power lifecycles remain manual checks.

Automated evidence: `armory-acquisition02` passed run/schema migration, native stat/cooldown and UI/client stub checks on isolated port 37017. These do not prove the mandatory cards or acquisition animation render correctly or that restart/resume is durable. Earlier empty-server Safe I/O readback timed out; unknown loads refuse overwrite. Saves are in `R2NorthstarFDBots/save_data/Local.FDRoguelike/player_<uid>.json` and `.previous.json`.
