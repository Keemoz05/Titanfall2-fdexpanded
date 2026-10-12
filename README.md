# Titanfall 2: Solo Frontier Defense

A Northstar mod with three friendly NPC Titans, wave rewards, an Armory and an
in-game map/difficulty menu.

**Development alpha: 2026-10-12.** There are 39 coded augments and one
upgrade/augment collection per player across all nine Titan types. The
[shared-upgrade rework](docs/design/FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments)
is installed; focused checks and player testing are tracked in the TODO. Twenty waves are planned; Homestead and Black
Water Canal have five. Saving and automatic resume are paused. Closing the server
loses the custom run; same-session retries keep earlier cash and purchases, but
remove money earned during the failed attempt. Monarch Encore restores half the
maximum shield amount without health healing or upgrade progression.

The [agreed next plan](docs/design/FD-Roguelike-Plan.md#next-development-plan-local-progression-resume-and-controls)
covers local progression/resume, weapon-wheel and Space-input fixes, and seven
new augments. The controls and seven augments are coded. Fresh native checks pass
for profile restart restoration, Aegis accounting, Titan resource snapshots,
friendly Titan and sentry reconstruction, and normal/extended/Encore Aftershock.
Checkpoint checks also pass for spent sentry shields, salvage drone lifetimes,
walls, flight phase, Pilot cooldown keys and remaining Stim/cloak/Phase Shift.
Permanent profiles remain disabled in the live profile. Complete run
reconstruction and verified exit/resume remain in progress; saving is still paused.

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
