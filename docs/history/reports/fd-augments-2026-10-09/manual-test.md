> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Augment batch 1: short gameplay check

Restart both your server and game normally, then use the usual Frontier Defense launcher. Current settings remain Black Water Canal Hard / port 37016. The agent did not restart your existing game/server. If the client stays at the menu, use `connect 127.0.0.1:37016`.

1. Check the three cards/shop for catalog rewards and **Firepower** text. Retired stat starters must not appear. On an older checkpoint, valid cards/purchases should remain; retired cards become cash without another reward on retry.
2. Choose Flight and Particle Wall when offered; their order decides the keys. `cmd fd_power_status` shows both keys/cooldowns. Use the HUD keys or `cmd fd_ability N`. Confirm Wall keeps the normal Gun Shield/other defensive input, lasts about 6 seconds and recharges in 10 seconds. Field Repair should add 10% shield per wall, capped. Tone can also receive the added Wall: use its native Wall and numbered added copy, and check that spending either leaves the other cooldown separate.
3. Test Flight on a standard Titan other than Ion, then Archon/Brute4 if available. Northstar should not receive it. Flight lasts 6 seconds, or ends when pressed again, followed by 18 seconds cooldown. Check Wall/normal attacks during flight and normal dash costs with Afterburner. Check ejection, death and type switching restore movement and each type's keys.
4. With Reserve, let damage nearly doom the Titan. It should leave 10% health without doom. A later hit can doom it. A new wave, retry, type switch away/back or checkpoint resume must not restore the consumed use; actual Titan death/new replacement must restore it.
5. With Gate, break shields. Check the separate **SHIELD GATE: 80% REDUCTION** animation stays visible for the 3-second window and clears correctly after death/ejection. Damage should be much lower during that window, then normal. Partial recharge does not rearm; full recharge does.
6. With Thrusters, enter doom. Check a +50% movement burst for about 3 seconds; later doomed damage must not start another burst. Reserve preventing doom should not activate Thrusters.
7. Finish a wave, close and restart normally. Check keys, builds, paid ranks, valid offers, Reserve consumption and custom selection survive together. Closing before the next wave end should roll cash/purchases back together. Saved ability cooldown timestamps are not part of this batch.

Free rewards stay stable. `cmd fd_rl reward` reopens a pending choice; it does not grant another pick. Paid random augments/stat points/rerolls still cost 1 coin in testing. There are no installed commands to force-grant these new builds or reset unfinished runs.

Report the augment/Titan type, assigned key and what happened. Startup/model/native NPC tests do not prove these player results. Core, other borrowed powers, pilot combos and Tab inspection remain pending.
