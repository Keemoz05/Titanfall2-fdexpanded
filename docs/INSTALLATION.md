# Installation and recovery

The solo build is a private review candidate. Public redistribution is not yet
cleared; read `THIRD_PARTY_NOTICES.md` and `distribution-status.json` in the build.
Original code is MIT. That does not license third-party or adapted game material.

## Quick player installation

Requires Windows, your own Titanfall 2 installation (tested 2.0.11.0), and
Northstar 1.31.13 already installed. The candidate contains its matched mod
profile. Players do not need Python or Git.

1. Extract the candidate ZIP outside the game folder.
2. Close the game and local dedicated server normally.
3. Double-click `Install.cmd` and choose the Titanfall 2 folder.
4. Open `Solo Frontier Defense.lnk` in that game folder.
5. Choose Solo Frontier Defense, map/difficulty and Start New Run. To continue a
   saved run, choose Resume Previous Run manually.

The shortcut passes `-nostartupargs -profile=R2NorthstarSoloFD -noplugins -novid
-port 37016 +hostport 37016`. It does not force a display resolution. The
installer leaves normal `R2Northstar` and shared startup arguments alone. It does
not change antivirus, firewall, router or Steam/EA settings.

## Updates and recovery

The folder picker detects an existing Solo FD profile and requests a backed-up
update. The lower-level installer requires explicit `-Update`; a fresh install
refuses to overwrite an existing profile. Saves, profile-root CFG files and
plugins are copied from the backup; generated runtime code is rebuilt. Plugins
remain disabled by the shortcut. The full old profile is retained in a dated
`FD-install-backup-*` folder. Do not delete it before checking your saves.

If installation fails, the installer keeps the incomplete copy in the backup
and restores the old profile. To roll back later, close the game/server, preserve
your newest `save_data` separately, rename the current Solo profile to keep it,
then restore the backed-up `R2NorthstarSoloFD` folder to its original name.
Do not replace or recursively delete a linked folder.

## Source build

Source builders also need Python 3.10+. Use a checkout outside the game folder:

```powershell
py -3 tools/build_profile.py --download
powershell -NoProfile -ExecutionPolicy Bypass -File tools/Install-Profile.ps1 -GameRoot 'D:\Games\Titanfall2' -WhatIf
```

Review the preview, then run the installer without `-WhatIf`. For an existing
Solo profile add `-Update`. The builder validates six pinned archives, verifies
all recorded upstream overrides and creates `.local/build/R2NorthstarSoloFD`.
Use `--output PATH` for another fresh build; existing output is refused. Cached
archives can be supplied through `--archives PATH`; no download occurs unless
`--download` is requested. The build omits personal saves/logs/runtime cache and
three unused EntityStatus bitmaps, and includes upstream license/credit files.

`tools/package_solo_candidate.py --root ROOT --profile BUILT_PROFILE --output
FRESH_FOLDER` adds the folder picker, installer, checksums and ZIP integrity
check. It creates a private candidate only and never uploads or publishes it.

## Current owner's development installation

The owner's game folder is already installed. Edit live tracked source once in
`R2NorthstarSoloFD/mods`; `R2Northstar` remains its existing local alias. Do not
run the player installer against this checkout as part of source editing.
Close game/server normally before branch or dependency changes. Tests use fresh
copies and stop only their own verified processes. Keep the matched dependency
versions and review updates that could overwrite local upstream overrides.
