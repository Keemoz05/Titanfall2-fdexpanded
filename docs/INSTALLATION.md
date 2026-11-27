# Install Frontier Defense Expanded

Use Windows, Titanfall 2 and Northstar (1.31.13 or newer). The package brings its
own Northstar 1.31.13 files, so only `NorthstarLauncher.exe` comes from your install.

1. Close Titanfall 2 and Northstar.
2. Extract the release ZIP into the Titanfall 2 folder (the one with `Titanfall2.exe`).
   You get an `R2FDExpanded` folder and `Play FD Expanded.bat`.
3. Start `Play FD Expanded.bat`. It runs `NorthstarLauncher.exe -profile=R2FDExpanded`.
4. Select **Frontier Defense Expanded** in the main menu.

On first launch, choose **Normal Progression** or **Fully Maxed**, then enter a profile name.
Use **Resume Previous Run** to continue a saved run. Saves stay in `R2FDExpanded/save_data`.

Your normal `R2Northstar` folder is not used or changed. To update, delete
`R2FDExpanded/mods` and extract the new ZIP; keep `save_data`. To remove the mod, delete
`R2FDExpanded` and the `.bat` file.

To play together, everyone needs the same release. `R2FDExpanded/fd-package.json` shows
the version and build fingerprint to compare. See the package README for controls.
