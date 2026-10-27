# Existing package contents

Reviewed **2026-10-27**. **Final packaging and uploads are on hold.**
This document describes the local ZIP already created before the owner's final
README/setup/credits changes and the Frontier Defense Expanded menu/shortcut
rename. It is a review snapshot, not the final release.
No ZIP was created or modified for this contents review.

The owner now wants normal Northstar mod loading. Future packages will omit
`Install.cmd`, `Install.ps1`, `Install-Profile.ps1` and
`Install-ThunderstorePackage.ps1`. Players copy the bundled mod folders into
`R2Northstar/mods` and open Northstar normally. The inventory below describes the
unchanged older ZIP, which still contains those scripts.

## Snapshot

- File: `Frontier_Defense_Expanded_Roguelike-0.1.0-candidate.zip`.
- Location: `.fd-preparation/releases/` (ignored by Git).
- Size: **120,160,538 bytes** (114.6 MiB compressed).
- Contents: **1,335 files**: 1,313 mod files, 7 license/credit files and 15 root files.
- Dependency declared to Thunderstore: `northstar-Northstar-1.31.13`.
- Package version 0.1.0 is independent of the internal mod versions.

## What is inside `mods/`

The ZIP includes complete matched folders, including scripts, menus, weapon
settings and required mod assets. It does not contain only the files we changed.
The three Northstar FD folders belong together and include this project's
recorded overrides; replacing them with stock/latest copies can remove those changes.

| Folder | Purpose | Files | Uncompressed MiB |
| --- | --- | ---: | ---: |
| `Local.FDNativeTitans` | Friendly NPC Titan team, patrols and hunting. | 11 | 0.05 |
| `Local.FDPowers` | Borrowed Flight and Particle Wall support. | 3 | 0.03 |
| `Local.FDQuickTest` | Free Titan test helper, deliberately kept enabled. | 2 | 0.00 |
| `Local.FDRoguelike` | Rewards, upgrades, augments, Titan Evolutions, HUD, progression and saving. | 254 | 2.65 |
| `Local.FDSolo` | Solo map/difficulty menu and local hosting. | 5 | 0.04 |
| `Northstar.Client` | Matched client and UI scripts, including local overrides. | 86 | 2.29 |
| `Northstar.Custom` | Matched FD/custom content, weapons, scripts and asset bundles. | 168 | 133.52 |
| `Northstar.CustomServers` | Matched server/game-mode scripts, AI and configuration. | 608 | 57.54 |
| `peepee.Titanframework` | Titan/loadout/progression framework with local changes. | 79 | 1.88 |
| `Moblin.Archon` | Archon Titan scripts, UI and assets. | 47 | 42.00 |
| `Dinorush.Brute4` | Brute4 Titan scripts, UI and assets. | 26 | 22.22 |
| `Raintrap341.EntityStatus` | Friendly Titan status HUD and supporting resources. | 24 | 2.14 |

Most of the asset data comes from the RPak/StarPak bundles shipped with
Northstar.Custom, Archon and Brute4. The source builder uses the versions and
archive hashes in [dependencies.lock.json](../../dependencies.lock.json).

The free Titan and Core commands remain in the runtime scripts at the owner's
request. Automated test fixtures/runners are excluded. Final-wave/5,000-coin
starts are disabled, while saving and manual Resume remain enabled.

## Listing and player files

| File | Purpose |
| --- | --- |
| `README.md` | The player listing as it existed when this snapshot was made. It does not yet have the latest source README's setup and credits sections. |
| `manifest.json` | Package ID, version 0.1.0, short description, website and pinned Northstar dependency. |
| `icon.png` | 256x256 PNG made from all three supplied gold reward cards, with the heading cropped away and dark padding. |
| `CHANGELOG.md` | Initial local 0.1.0 candidate notes. |
| `INSTALLATION.md` | Longer installation, update and recovery instructions. |

**README screenshots are not bundled in the ZIP.** Seven screenshots are stored
in the repository under `docs/release/images`; the listing points to their
public GitHub URLs. They will load after the owner pushes those files. The
YouTube showcase will be a link; no video file is included.

## Installer files

| File | What it does |
| --- | --- |
| `Install.cmd` | Starts the PowerShell installer. |
| `Install.ps1` | Shows the game-folder picker. |
| `Install-ThunderstorePackage.ps1` | Checks the already installed Northstar runtime and prepares a temporary matched profile. |
| `Install-Profile.ps1` | Installs the separate Frontier Defense Expanded profile, backs up updates, preserves saves/settings and creates the shortcut. |

The player supplies an existing Northstar 1.31.13 installation. The installer
copies its verified DLL locally; that DLL is not distributed in this ZIP.
No installer has been run against the owner's real game folder during preparation.
Fake-file installation/update checks and a native separate-profile startup check
passed; installation on another player's setup still needs testing.

## Licenses and technical metadata

| File or folder | Purpose |
| --- | --- |
| `LICENSE` | MIT terms for Keemoz05's original contributions. |
| `THIRD_PARTY_NOTICES.md` | Dependency credits, rights and permission status at snapshot time. |
| `licenses/` | Seven upstream license and credit files. |
| `enabledmods.json` | A generated enabled-mod/version list, not the owner's personal settings. |
| `fd-source-build.json` | Verified source/dependency build receipt and expected runtime hash. |
| `distribution-status.json` | Open public-release items; `public_release_ready` is false. |
| `package-manifest.json` | Every other archive file's path, size and SHA-256 hash. |

`package-manifest.json` is the full file-by-file inventory if you want to inspect
all paths rather than the folder summary above. The required Thunderstore
metadata is the separate `manifest.json` file.

## Excluded

- Titanfall 2 executables and base-game archives.
- Northstar runtime DLLs/executables.
- Personal saves, preferences, loadouts and profile-root settings.
- Logs, crash dumps, caches, backups, temporary profiles and debug symbols.
- Automated test fixtures/runners and repository Git metadata.
- The development-history README, design documents and historical reports.
- The seven README screenshots and the future showcase video file.

Runtime-required configuration inside the mod folders is included. This is
different from copying the owner's personal game settings.

## Before any new archive

Finish reviewing setup instructions, credits, screenshots and the video. The
source README is the active document. Keep the existing ZIP unchanged and
outdated until the owner explicitly requests a new package. Public upload is
also a separate action and is not authorized now.

The native `packages/` startup stall, actual mod-manager installation and permission
evidence are tracked in the [readiness report](Thunderstore-Readiness.md)
and [TODO](../design/FD-Roguelike-TODO.md).

Snapshot SHA-256:

```text
df631157ce1652ac8319426e5d84ad15446b223f28b1567106771fd4cb3cbb9b
```
