# Contributing

Read [README](README.md), the [current plan](docs/design/FD-Roguelike-Plan.md) and
[remaining work](docs/design/FD-Roguelike-TODO.md). Use your own commit name/email.
Do not add automated assistants as named contributors or commit co-authors.
Keep in-game descriptions simple and on one line. Never disable saving without
the user's permission first; preserve existing saves and permanent progression.

## Development

1. Use the pinned dependency versions in `dependencies.lock.json`. The repository
   root is the game folder; install the required dependencies before running it.
2. Edit the live files in `R2NorthstarSoloFD/mods/Local.*`. Modified dependency
   scripts/resources are also tracked directly in that profile, as listed in
   `manifests/dependency-overrides.json`. Do not edit the ignored junction alias.
3. After deliberate changes, refresh the source hashes and verify them:

   ```powershell
   py -3 tools/verify_source.py --refresh-manifest
   py -3 tools/verify_source.py
   ```

4. Restart for script changes. Use a [native runner](tests/README.md) in a fresh
   copied profile, then the appropriate [manual checks](docs/MANUAL_TEST.md).
5. Describe the changed behavior, meaningful checks and remaining player checks.

Git branch changes affect the installed source. Close the game/server normally
before switching branches or updating dependencies. Do not stop player-owned
processes through test tools. Passing compilation/stubs does not prove gameplay.

## New dependency overrides

Add a file entry under its mod in `manifests/dependency-overrides.json`. Record the
normalized SHA-256 from the pinned original package in `before_sha256_lf`; use
null if the file is new. Record the live source hash in `after_sha256_lf`; use null
only for a deliberate removal. Run `--refresh-manifest` to update current hashes
and regenerate `.gitignore`. Review the metadata and Git file list before commit.
Keep the original baseline hashes; do not refresh them from modified installed code.

Ordinary changes to already tracked source need no copying or patch regeneration.
Do not refresh hashes to hide an unexplained mismatch. The source manifest is
validation metadata, not another copy of the code.

## Release builds and exclusions

`py -3 tools/build_profile.py --download` downloads/validates dependencies and
builds a clean distributable profile from the live tracked source. Use a fresh
`--output` path for another build. Built profiles and extracted caches stay local.

Keep game files, binaries, community asset bundles, saves, preferences, logs,
copied test environments, backups and credentials out of Git. Use explicit failures
in engine tests because release `Assert` calls can be omitted.

The 2026-10-19 plan approves restoring Save and Leave and manual Resume, replacing
the old pause instruction. Implementation was requested on 2026-10-19. Run saving
is enabled with supported equipment, including Mortar Hunter squads; the complete
revision is installed. Preserve existing saves; do not auto-launch a saved match.
Follow the
[current plan](docs/design/FD-Roguelike-Plan.md#save-monarch-and-build-balance-plan-2026-10-19)
for new prices, Monarch and missiles. The 20-wave schedule and other roadmap entries
are planned; do not present them as implemented. Use the native visual
style and keep settled gameplay choices unless the user requests a change.
