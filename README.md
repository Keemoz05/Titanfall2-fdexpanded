# Titanfall 2: Solo Frontier Defense

A Northstar mod with three friendly NPC Titans, run-based augment rewards,
an Armory and an in-game map/difficulty menu. 

**Status: development alpha, 2026-10-11.** The 20-wave expansion is planned.
Homestead and Black Water Canal currently have five waves. Checkpoint saving and
automatic run resume are paused; closing the server loses the custom run.

## Play

Open **NorthstarLauncher.exe**, choose **Solo Frontier Defense**, select a map and
difficulty, then press **Start**.

The Solo menu shows a feature summary and Developed by Keemoz0 credit, with
clearer button backgrounds and a larger Start New Run button. The map picker
shows native map images and names. The selected difficulty sets
the FD game mode as well as its playlist. Augment cards have a full-card click
target above the artwork. Mouse/controller use still needs player confirmation.

Selecting a Titan in either loadout menu changes the next Titanfall, including
Archon and Brute4. The current Titan keeps its kit. Each type keeps its owned
build when you switch away and back. Focusing a setup-menu row only previews it.


Field Repair now restores 50% maximum shield when deploying an owned Particle Wall;
Second Wind refills shields fully on core use. Emergency Reserve is removed.
The reward pool now has 33 coded augments, including Last Stand, borrowed powers,
backup guns, execution rewards, Salvage Drones, Core effects and three Pilot choices.
Last Stand refills shields once on native doomed entry per Titan life.

War Games friendly drops now search a wider area and the floor below raised
Harvester positions. Borrowed Heat Shield and Fire Wall reuse Scorch's native
viewmodels and animation sequences; borrowed Vortex also uses its native model.
The original weapon and native abilities return after each cast. Player checks
are still needed for visible animations, combat and friendly routes.

Added Titan powers use 1–9, then Shift+1–9. Pilot additions use 4/5 and keep the
normal tactical. The gameplay HUD shows keys/cooldowns; Tab uses the existing
owned list with Up/Down scrolling. See the [catalog](docs/design/FD-Augment-Catalog.md)
for timings and rules. Controls, combat, full matches, retries and LAN still need
player testing.

## Download and install

You need Windows, your own Titanfall 2 installation and Northstar 1.31.13.
The tested game version is 2.0.11.0. For a source build, use Python 3.10+.


sss
