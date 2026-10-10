# Optional launch preflight

Normal play: open **NorthstarLauncher.exe** and use **Solo Frontier Defense**.
The `R2Northstar` alias points to the active `R2NorthstarSoloFD` profile.

`Launch-Solo-Northstar.ps1` is the optional helper used by the local Northstar
shortcut. It checks for an existing game and a busy UDP port before starting
the same Solo FD profile. The default port is 37016; use `-Port` to change it.
Map and difficulty selection stay in game.

The earlier dedicated/manual/baseline launchers, fallback profiles and retired
player-bot plugins were removed. See [controls](../docs/CONTROLS.md).
