# Roadmap

Updated 2026-10-18. [Plan](design/FD-Roguelike-Plan.md) gives the specification;
[TODO](design/FD-Roguelike-TODO.md) tracks implementation and player checks.

## Next planned work

1. Player-test the installed top-right Teammates panel and remembered HUD toggle.
2. Player-test menu-only Aegis progress after removal of its live HUD.
3. Audit Aegis calculation, failure/retry, abandon and Save and Leave paths.
4. Add a 1,000-coin four-drone Mortar Hunter squad in Upgrades, with free full-wipe
   rebuilding at the Harvester during combat/breaks and player-owned Aegis credit.

Implementation started; see the [four-part checklist](design/FD-Roguelike-TODO.md#next-work-hud-aegis-review-and-mortar-hunter-squad-2026-10-18).
Live run saving and automatic resume remain paused.

## Before a player-ready alpha

- Test installation in another folder/PC; choose the license/maintainer identity.
- Check Solo/Titan/Aegis/card/shop/Tab mouse/controller use and common resolutions.
- Finish Homestead Easy and Black Water Canal Hard matches, real retries, one-time
  refill, retained state, victory/final defeat, exit and fresh Start.
- Check friendly routes/rooftop/air targets and 60s replacements.
- Check two-human LAN, separate player state, reconnect and host leave.
- Player-test all coded augments, borrowed controls/animations and Barrage recovery.

## Shared rework: installed, player checks pending

Shared upgrades/augments across Titan types; five-point shop rows at 300 coins per
point and augments at 750 coins in both normal/testing mode; new
category tiers; fixed four-human meter baseline and 2.5% grunt gains; Core Reserve
removal, 200%/400% storage; per-card rerolls and queued category animations.
See the [final plan](design/FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments).

## Later features

- Twenty waves with wave-15/20 pacing.
- Ordinary grunt reinforcement, Side Objectives and wider maps/recruits after the
  planned mortar hunter squad.
- Native added-skill HUD icons; the text fallback is installed.
- Further run save/resume work after a request to resume it. Preserve existing
  saves; permanent profile progression is separate from the paused run checkpoint.

Further Armory-style shop styling is deferred. Keep the approved layout.
