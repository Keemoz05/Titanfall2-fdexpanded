# Installation and recovery

Requirements: Windows, your own Titanfall 2 installation with Northstar 1.31.13,
and Python 3.10+ for source builds. Dependencies and exact hashes are in
`dependencies.lock.json`. Game/runtime binaries and asset bundles are not in Git.

## Fresh player installation

1. Download/clone this repository into a temporary folder outside your game folder.
   The checkout contains selected source under `R2NorthstarSoloFD/mods`; it is not
   a complete installed Northstar profile yet.
2. Open PowerShell in that checkout and build the complete profile:

   ```powershell
   py -3 tools/build_profile.py --download
   ```

   The builder validates five pinned archives, copies the matched dependencies,
   overlays the tracked source files and produces `.local/build/R2NorthstarSoloFD`.
   It does not change the game. Downloads/extractions stay in ignored `.cache`.
3. Close the game and local dedicated server normally. Review a fresh installation:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File tools/Install-Profile.ps1 -GameRoot 'D:\Games\Titanfall2' -WhatIf
   ```

4. Run the same command without `-WhatIf` when ready, then open
   **NorthstarLauncher.exe** → **Solo Frontier Defense**.

The installer refuses an existing FD destination or default-profile junction.
It preserves the original default profile/startup arguments in a dated local
backup and creates the `R2Northstar` junction. It does not configure antivirus,
firewall, router or official Steam/EA settings. No player release is published yet.

## Direct development in the game folder

The current owner's game folder is the repository root and is already installed.
Edit the tracked live files once; restart and test. Do not run the fresh installer
against this setup. The ignored `R2Northstar` alias points to the real FD profile.

For another developer, first complete a fresh installation, then place/attach the
Git checkout at the game-folder root. Preserve existing profiles and personal data;
compare any overlapping tracked files before replacing them. Git cloning into a
non-empty game directory is not a one-command fresh clone: use a temporary checkout
to review/copy tracked content and its Git metadata into the installed folder.

Branch changes alter installed source. Close the game/server normally first.
Native runners test fresh copies, not the player's running process. Updating
Northstar/TitanFramework can overwrite modified source; review against the pinned versions.

## Builds, updates and recovery

Use a fresh `--output PATH` for another release build; existing output is refused.
Previously downloaded archives can be supplied with `--archives PATH`, and no
network download occurs unless `--download` is requested.

To update an existing player installation, back up the current profile/personal
data, close the game/server, and deploy only reviewed mod/configuration files from
the clean build. This project supplies a fresh installer, not an in-place updater.

To undo a fresh install, close the game, remove only the `R2Northstar` junction,
restore the original default profile and its startup file from the recorded backup.
Never recursively delete a junction or its target. Keep saves/preferences/framework
loadouts when updating. Checkpoint files currently remain ignored, not deleted.
