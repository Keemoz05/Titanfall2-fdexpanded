# Frontier Defense Expanded working rules

Use simple English. Explain what changed and what still needs player testing.
Keep custom in-game descriptions simple, using one or two sentences; wrapping is
allowed. Leave stock weapon, kit and Aegis descriptions unchanged. Exception: the
kits reworked by `Local.FDBetterKits` keep their stock names with new text.

Read the [README](README.md), [current plan](docs/design/FD-Roguelike-Plan.md)
and [remaining work](docs/design/FD-Roguelike-TODO.md). Keep feature details there.
Old reports are in `docs/history`; local test evidence is in `.fd-preparation`.

## Files and launch

- Edit the live files in `R2NorthstarSoloFD/mods`. Keep one source copy.
- Open `NorthstarLauncher.exe` and use the in-game Frontier Defense Expanded menu.
  `R2Northstar` is a folder link to `R2NorthstarSoloFD`.
- Keep all six local mods. Keep the three upstream FD mods together, using the
  versions in `dependencies.lock.json`. List changed upstream files in
  `manifests/dependency-overrides.json`.
- Old fallback profiles and retired bot plugins were removed. Do not restore them.
- Keep current documentation under `docs`. Git must exclude game binaries,
  saves, settings, logs, caches, backups and temporary test copies.
- Only the user receives author credit. Do not name assistants as contributors
  or commit co-authors. The user always commits manually. Do not create commits.
  Do not upload or open a pull request without a request.

## Game rules to preserve

- New Starts create fresh runs. Retries remove failed-attempt earnings, including
  bank transfers, but keep earlier cash, purchases, rewards and Titan builds.
  Never grant the same wave reward twice. Allow unlimited retries on all
  difficulties. Keep the original unused-retry Aegis bonus.
- Saving and manual run continuation are enabled. Never disable saving without
  the user's permission first. Preserve existing saves and permanent progression.
  Use manual Resume Previous Run; do not auto-launch a saved run.
- The approved rework uses one upgrade/augment collection per player across all
  Titan types, with chassis compatibility controlling active effects and counts.
  Follow the final plan; installed per-type builds remain until it is implemented.
  Keep Pilot augments separate and retain the one-combo limit.
- Keep normal abilities. Cap new ownership at nine borrowed Titan powers, using
  keys 1–9 and separate cooldowns; Pilot powers and passives do not count.
- Keep the ability HUD compact, with matching native icons. Number usable powers
  1, 2, 3... in acquisition order without gaps. No Shift-number controls.
- Preserve older over-cap ownership; only its first nine acquired borrowed powers
  are active. Never remove those saved powers to enforce the new cap.
- Keep three friendly NPC Titans: one guards the Harvester and two hunt enemies.
  Destroyed friendlies return after 30 seconds; initial and retry drops have no
  added delay. Keep the first retry Titan's one-time health/shield refill.
- Follow the current plan for rewards, Monarch and upgrades. Twenty waves remain
  planned. Reuse game fonts, icons and menus; do not redesign an approved layout
  without approval. A layout proposal alone does not authorize coding.

## Testing and limits

- Test with fresh copies under `.fd-preparation/testing`. Keep results under
  `.fd-preparation/test-results`, then remove temporary copies. Keep reusable tests.
- Leave the user's game/server processes alone. Stop only processes started by
  your own test. Do not launch the game just to organize files.
- Make failed checks report clearly. Startup checks do not prove gameplay works.
  The user confirms controls, combat, retries, full matches and LAN play.
- Do not change antivirus, firewall, router or Steam/EA settings.
