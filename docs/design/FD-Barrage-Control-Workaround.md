# Barrage Core and weapon controls

Installed 2026-10-11 after the user approved the fix and selected the keys.

## Controls

- Mouse wheel up/down cycles main weapons.
- F1, F2 and F3 select main weapon slots 1, 2 and 3.
- Pilot 1, 2 and 3 also select weapon slots again as of 2026-10-13.
- 1-9 activate added Titan abilities; Shift+1-9 keeps the second bank.
- Pilot additions keep 4/5. Native tactical, core and controller buttons stay intact.

F1 replaces the previous Titan-loadout shortcut. Use the loadout menu to select
Titans. Titan number keys activate added powers. The user settings were updated,
and the live Frontier Defense Expanded control config reapplies these binds on entering FD.
The config is `Local.FDRoguelike/mod/cfg/fd_rl_controls.cfg`.

## Confirmed crash and installed protection

The player log `R2NorthstarSoloFD/logs/nslog2026-10-11 13-33-33.txt` reported an
unsupported-mod error in FDRL_ApplyEntityStats on the temporary Barrage launcher.
The client then crashed during level shutdown. An isolated native test reproduced
that error with Brute4's primary, Leadwall, an active launcher and reload rank one.

The launcher is now excluded from generic reload-rank, curse and category mods.
Normal main guns keep their upgrades. Core damage bonuses keep their native
launcher damage source. Core duration modifiers stay on the core weapon and are
filtered out before the native Barrage script gives the launcher.

Starting a core closes borrowed carriers and cancels their client input source.
Added powers cannot start while a core controls weapons. A full three-gun inventory
lends one exact gun to the Barrage launcher. The gun returns on normal core end or
native interruption. Periodic backup application cannot refill the reserved slot.
Native Barrage and Fire Wall models, sequences and callbacks are retained.

The modified Barrage script is a local priority override. The pinned Brute4
source stays intact. There are no new animation assets.

The follow-up missing-gun report exposed a separate recovery fault.
Removing the launcher without deleting it does not automatically select another
gun. Recovery now enables the guns before selecting the previous gun, or the
first remaining main gun when the previous selection is unavailable, and uses
native deployment. It also releases Barrage's pending offhand-disable count
even when a context action delays deployment; it waits for that action before
deploying the main gun. Other actions keep their own disable counts.

## Validation and player checks

The reusable tests include `barrage-stats` for the reported modifier failure and
`barrage-player` for actual native player activation/firing/end, full backup
inventory, borrowed shield/Fire Wall interruption, scaled duration and Encore.
Newer evidence remains under `.fd-preparation/test-results/fd-augments-2026-10-09`;
raw logs last written through 2026-10-11 were removed in the 2026-10-18 cleanup.

The installed modifier regression passed as `barrage-stat-fix-20261011-02`.
The earlier player regression passed as `barrage-player-fix-20261011-10`, with
normal/scaled/Encore durations of 5.5, 12.375 and 3.09375 seconds, actual native
firing, exact gun restoration and no SERVER/CLIENT script errors. Native
disembark after the core retained the three-gun build without a leftover launcher.
Earlier results remain summarized here; their week-old raw logs were removed.

That first regression checked inventory retention, but did not check ordinary
gun firing or ability use after core end. The expanded regression now checks
those states on the server and client, actual Brute gun and grenade callbacks,
borrowed Heat Shield after core use and one/two/three-gun inventories. Native
animation timing is allowed to finish before the next input. The 2026-10-11 raw
recovery logs were removed in the 2026-10-18 cleanup. Reusable regression
fixtures/runners remain under `tests`; these historical results are not new passes.

The expanded checks passed with one gun on Homestead Easy and with two and
three guns on War Games Regular. All nine core cycles restored a ready gun,
fired the normal Brute gun and native grenades, and allowed borrowed Heat
Shield again. Exact inventory and native disembark checks passed, with no
SERVER/CLIENT script errors. Labels are `barrage-recovery-fix-one-20261011-08`,
`barrage-recovery-fix-two-20261011-01` and `barrage-recovery-fix-three-20261011-01`.

Ordinary F1/F2/F3, wheel, number-key press/release and controller use still need
player confirmation. Also check visible playback, combat, death/ejection,
disembark, retries and full matches. Native fixture success does not establish
those player checks. Restart Northstar to load the live script changes.
