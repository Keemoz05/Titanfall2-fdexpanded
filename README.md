# Titanfall 2: Solo Frontier Defense

A Northstar mod with three friendly NPC Titans, wave rewards, an Armory and an
in-game map/difficulty menu.

Gameplay fixes installed 2026-10-13: Pilot wheel/F1-F3 now select every carried
gun, with native Anti-Titan classification kept in the weapon overrides. Save and
Abandon show waiting/failure dialogs and return to the main menu after verified
writes. Repeated progress writes transfer changed fields to reduce exit delays.
Real ground pickups, physical inputs and combat exits still need player testing.

**Development alpha: 2026-10-12.** There are 39 coded augments and one
upgrade/augment collection per player across all nine Titan types. The
[shared-upgrade rework](docs/design/FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments)
is installed; focused checks and player testing are tracked in the TODO. Twenty waves are planned; Homestead and Black
Water Canal have five. Use **Save and leave game**, then **Resume previous run**
to keep the solo wave checkpoint. Same-session retries keep earlier cash and purchases, but
remove money earned during the failed attempt. Monarch Encore restores half the
maximum shield amount without health healing or upgrade progression.

The [agreed next plan](docs/design/FD-Roguelike-Plan.md#next-development-plan-local-progression-resume-and-controls)
covers local progression/resume, weapon-wheel and Space-input fixes, and seven
new augments. The controls and seven augments are coded. Fresh native checks pass
for profile restart restoration, Aegis accounting, Titan resource snapshots,
friendly Titan and sentry reconstruction, and normal/extended/Encore Aftershock.
Checkpoint checks also pass for spent sentry shields, salvage drone lifetimes,
walls, flight phase, Pilot cooldown keys and remaining Stim/cloak/Phase Shift.
Local permanent progression and explicit solo saving are enabled. Resume spawns
a fresh Pilot with the current selected loadout, skips the intro and sets Titan
meter to zero. A combat save restarts the wave from its starting checkpoint; an
intermission save keeps current choices. Traps, decoys, other active effects and
LAN resume work are deferred. Native combat/intermission save, restart/resume,
failed-write, abandon/finish and replacement-confirmation checks pass. Full matches
and natural retries still need player testing.

## Play

Open **NorthstarLauncher.exe → Solo Frontier Defense**, choose a map and
difficulty, then **Start New Run**. Titan selection changes the next drop;
a living Titan keeps its kit.

- Added Titan powers: **1–9**, then **Shift+1–9**.
- Added Pilot powers: **4/5**, alongside the normal tactical.
- Weapons: mouse wheel or **F1/F2/F3**. F1 replaces the loadout shortcut.
- Owned augments: **Tab**, with **Up/Down** scrolling.

Native checks passed for menu startup, friendly drops, borrowed powers and Barrage
recovery. Controls, visible animations, combat, retries, full matches and LAN still
need player testing. See [controls](docs/CONTROLS.md), the
[augment catalog](docs/design/FD-Augment-Catalog.md) and [manual checks](docs/MANUAL_TEST.md).

## Install and develop

Requires Windows, your Titanfall 2 installation and Northstar 1.31.13. Tested game:
2.0.11.0. Source builds require Python 3.10+.

Read [installation](docs/INSTALLATION.md), [contributing](CONTRIBUTING.md) and the
[documentation index](docs/README.md). Edit the live source in
`R2NorthstarSoloFD/mods`; `R2Northstar` links to that profile.
