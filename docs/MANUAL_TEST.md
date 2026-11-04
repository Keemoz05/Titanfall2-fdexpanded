# Regression checklist

At the main-menu console, enter `fd_test_run`. Check the selected map/difficulty,
wave 5, 5,000 coins and opening reward/shop. Cancel any saved-run replacement to
keep the previous run. Test a natural failed-wave retry and manual Save/Resume;
coins and purchases must follow normal rules without another 5,000-coin grant.
Ordinary Start New Run must still begin at wave 1.

For the new **Militia Support Squad**, use its [focused player checks](verification/FD-Infantry.md#player-checks).
Buy it once for the team in Upgrades; check 5+4 between-wave delivery, physical
Use tap versus held disembark, green minimap/battery indicators, automatic support,
casualties, retry/Resume, map routes and second-human LAN ownership.

For the new profiles, use the FD menu's **Profiles** button. Keep **Profile 1** (existing progress),
create a fresh Fully Maxed profile, and switch back: old XP, credits, loadouts and
Resume must remain separate. Check a fresh installation's Normal/Fully Maxed choice,
20 starting credits, all nine maxed Aegis values, and normal run purchases/rewards.
Save during wave 4, restart, select the same profile and manually Resume. Check
Continue returns to setup without stale launch text or a separate cancel button.
Drone purchase/spawn and successful repair should show no success popup; repair's
input hint, failures/refunds and actual repair should still work.

The owner reports successful player testing on **2026-10-27**. The game works
successfully so far. Use these checks after relevant changes; they are not an
outstanding general gameplay blocker.

- Start a fresh run at wave 1 with normal cash; check map and difficulty selection.
- Check movement, weapons, borrowed powers, shop/reward selection and Titan Evolutions.
- Check friendly Titans, drones, deaths and replacement Titans during combat.
- Retry a failed wave; confirm earlier purchases remain and earnings are not duplicated.
- Save, restart and manually Resume; check money, builds, equipment and progression.
- Finish a run; check victory/defeat results and one-time XP payments.
- For release setup, check normal Northstar mod installation on another setup.
- If advertising LAN or mod-manager support, verify those paths separately.

The report did not list individual scenarios. Do not treat each item as a
separately recorded pass or failure. Keep specific bug reports in the [TODO](design/FD-Roguelike-TODO.md).

Detailed earlier procedures remain in [the dated checklist](history/Manual-Checks-2026-10-27.md).
Old installer and final-wave test instructions there are historical.

For the 2026-10-28 fixes, check fast/slow Triple Jump presses, wallrun transitions
and the jumpjet boost sound. Check gold Ion with meter upgrades and Core Conduit:
the card bonus adds a flat 50 percentage points; ordinary damage/kill charge is
still earned separately.

While riding a moving friendly Titan, switch among all carried Pilot weapons
with the wheel, 1-3 and F1-F3, then jump off and switch again. If playing with
another human, also check riding their Titan. Climb and battery animations
should keep their normal weapon locks.

With Legion's evolution, start Smart Core from shotgun and from long range.
It should switch to close range with matching ability icons. B/`fd_shotgun`
must not enable shotgun during Core; normal free-ammo fire and the damage ramp
still work. After expiry or an interrupted Core, shotgun stays off until toggled
on again, then uses 35 rounds per blast. Check normal Power Shot and range switching.
