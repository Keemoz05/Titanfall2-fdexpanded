# Release readiness

The release is a standalone folder on GitHub Releases. Thunderstore or Nexus pages may
point to it. The root [player guide](../../README.md) is the listing text. Players use
the [installation steps](../INSTALLATION.md). The 0.1.0 build is the friends test; the
public alpha release is 0.1.1.

## Why standalone

The mod ships changed copies of the three Northstar mods and four community mods.
When two enabled mods share a name, Northstar turns both off. So the package can't go
into a normal mod-manager profile. It runs from its own `R2FDExpanded` folder instead,
started by `Play FD Expanded.bat` (`NorthstarLauncher.exe -profile=R2FDExpanded`).

## Build

1. `python tools/build_profile.py --download` builds a clean profile from the
   hash-checked archives in `dependencies.lock.json` plus the tracked changes.
2. `python tools/package_standalone.py --output .fd-preparation/releases/FD-Expanded-<version>.zip`
   checks the build against current source and writes the ZIP and a `.sha256.txt` file.
3. Run `tests/runners/Test-FDStandalonePackage.ps1` on the ZIP (see [tests](../../tests/README.md)).

The ZIP holds `Play FD Expanded.bat` and `R2FDExpanded/` (Northstar 1.31.13 `Northstar.dll`,
`LEGAL.txt`, 13 mods, `enabledmods.json`, `fd-package.json` and `docs/` with licenses).
Test helpers (`Local.FDQuickTest`, `fd_test_run`, free Titan and Core commands) are
included on purpose. They stay in the public 0.1.1 build (owner decision, 2026-12-06).

Other mods in your own `R2NorthstarSoloFD/mods` folder, such as the Freecam mod used to
record the trailer, never go into the release. The build copies only the mods in
`manifests/source-layout.json` and `dependencies.lock.json`, and packaging stops if the
build has any other mod. Never add a recording mod to those manifests.

## 0.1.0 friends test build (2026-11-25)

- `FD-Expanded-0.1.0.zip`: 1,370 files, 121,824,386 bytes, build fingerprint `36870b28e145`.
- SHA-256 `2c2cae652b458e4cc6446af70511b8f34475a28cd9814f526dbd7ca941b3544c`.
- Clean build matched the live mods exactly, except three unused EntityStatus draft images.
- Package test passed: all files matched, all 12 mods loaded once, no script errors,
  main menu reached. An earlier failed run was a log-buffering gap in the test, not a stall.

## 0.1.1 public alpha build (2026-12-07)

- `FD-Expanded-0.1.1.zip`: 1,376 files, 121,847,158 bytes, 13 mods (adds Better Titan Kits),
  build fingerprint `9d2648617f2e`.
- SHA-256 `f541d1580da2df901d1d55bba7d639d674acd228e607435c624296c1dc1d57a3`.
- Built from a fresh clean profile (`.local/build/R2NorthstarSoloFD-0.1.1`).
- Package test passed: all files matched, all 13 mods loaded once, no script errors,
  main menu reached. Matches, Retry, Save/Resume and LAN are still player checks.

## Before a public release

- Play the friends test: install from the ZIP, full match, Retry, Save/Resume, LAN and internet join.
  The 0.1.0 ZIP stays as the friends test build while that test runs.
- Play-test the 0.1.1 ZIP (install, full match, LAN) before upload.
- Record TitanFramework and EntityStatus permission evidence and notices. Review adapted game material.
- Add the release link and showcase video to the README. Upload only on request.

See the [distribution status](../../manifests/distribution-status.json) for release records.
