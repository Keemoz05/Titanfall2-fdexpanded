# Roadmap

Updated 2026-10-22. [Plan](design/FD-Roguelike-Plan.md) gives the specification;
[TODO](design/FD-Roguelike-TODO.md) tracks implementation and player checks.

## Titan evolutions: effects installed, acquisition deferred

The [twelve evolution effects](design/FD-Roguelike-Plan.md#draft-super-power-ups-and-evolution-augments-2026-10-22)
are installed with development commands and saved run flags. The combined native
component suite passes. Unlock rules, prices, offers and player checks remain open;
see [verification](VERIFICATION.md#titan-evolutions-2026-10-22).

## Current augment revision: installed, player checks pending

The [2026-10-21 augment revision](design/FD-Roguelike-Plan.md#augment-revision-2026-10-21)
is installed. The [detailed catalog](design/FD-Augment-Catalog.md) lists all 38
augments: Defense 9, Mobility 7, Firepower 10, Core 7 and Pilot 5. Field Repair,
Emergency Thrusters and Emergency Activation are removed. Last Stand gains 30%
doomed protection, Combat Strafe removes 70% of movement penalties, Titanless is
Pilot ownership outside the combo limit, and Core Conduit gives 1.5x earned charge.
Older saves remain supported. Native/model/menu/player component checks pass;
combat balance, natural retries/Resume, full matches and LAN remain player checks.

## Installed revision; player checks pending

Implementation completed after the user's 2026-10-19 coding request for the
[new save/Monarch/balance revision](design/FD-Roguelike-Plan.md#save-monarch-and-build-balance-plan-2026-10-19):

- Restored Save and Leave and manual Resume, preserving existing saves. No automatic
  saved-match entry. Current-equipment checkpoints include the Mortar Hunter squad.
- Removed Monarch custom Core stat scaling and health heals. Keep native Superior
  Chassis and normal Core shield refills.
- Installed: augments/upgrade points at 500/200 in normal/testing modes; original
  paid amounts stay in retry records. Native Armory and drone prices stay unchanged.
- Buffed tier-3 Multi-Target Missile System with 1.5x radius, infantry/drone locks,
  half cooldown and lock time; borrow that version for a missile augment. Leave
  base Rocket Salvo unchanged. Keep Monarch's native tier-3 choice; offer the
  new augment only to other Titans, inactive and not counted on Monarch.
  Monarch can also earn missiles from later Core levels. The augment holds 10
  missiles per full charge; native Monarch counts and Missile Racks stay intact.

The complete revision is installed. Native verification and player checks are
tracked in the TODO and verification guide. Prior work and its open player checks
follow.

1. Player-test the installed top-right Teammates panel and remembered HUD toggle.
2. Player-test menu-only Aegis progress after removal of its live HUD.
3. Player-test audited Aegis calculation, failure/retry, abandon and continuation.
4. Player-test the installed 1,000-coin four-drone Mortar Hunter squad, free partial/
   full repairs at the Harvester, new-wave restoration and player-owned Aegis credit.

See the [four-part checklist](design/FD-Roguelike-TODO.md#next-work-hud-aegis-review-and-mortar-hunter-squad-2026-10-18).
The old save-pause instruction is superseded by the 2026-10-19 plan above.

## Before a player-ready alpha

- Test installation in another folder/PC; choose the license/maintainer identity.
- Check Solo/Titan/Aegis/card/shop/Tab mouse/controller use and common resolutions.
- Finish Homestead Easy and Black Water Canal Hard matches, real retries, one-time
  refill, retained state, victory/final defeat, exit and fresh Start.
- Check friendly routes/rooftop/air targets and 60s replacements.
- Check two-human LAN, separate player state, reconnect and host leave.
- Player-test all coded augments, borrowed controls/animations and Barrage recovery.

## Shared rework: installed, player checks pending

Shared upgrades/augments across Titan types; five-point shop rows at 200 coins per
point and augments at 500 coins in both normal/testing mode; new
category tiers; fixed four-human meter baseline and 2.5% grunt gains; Core Reserve
removal, 200%/400% storage; per-card rerolls and queued category animations.
See the [final plan](design/FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments).

## Later features

- Twenty waves with wave-15/20 pacing.
- Ordinary grunt reinforcement, Side Objectives and wider maps/recruits after the
  planned mortar hunter squad.
- Further native HUD polish; the compact ability list with native icons is installed.
- Further run save/resume features beyond the newly approved restoration work.
  Preserve existing saves; permanent profile progression remains separate.

Further Armory-style shop styling is deferred. Keep the approved layout.
