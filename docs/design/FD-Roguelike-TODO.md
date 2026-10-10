# Remaining work

Updated 2026-10-10. Follow the [current plan](FD-Roguelike-Plan.md),
[catalog](FD-Augment-Catalog.md) and [roadmap](../ROADMAP.md).
The [older detailed checklist](../history/design/FD-Roguelike-TODO.md) is historical.

## Player checks before a wider release

- [ ] Ordinary mouse/controller use: Solo selection, cards, shop, native Titan menus,
  Aegis descriptions and Tab; confirm the reported missed-card-click issue.
- [ ] Full Homestead Easy and Black Water Canal Hard matches: combat, victory/final
  defeat, exit/new Start and natural lost-wave retry.
- [ ] Retry health refill happens once; ownership/cash/builds/Monarch state remain;
  no duplicate rewards or unwanted offer refresh.
- [ ] Friendly guard return, rooftop/air target behavior, routes and 60-second replacements.
- [ ] Battery Raider timing/capacity/damage and animation reset after interruption;
  augment effects across death, Titan changes, retry and reconnect.
- [ ] Archon/Brute4 selection, kits, combat and Aegis presentation.
- [ ] A second-human LAN join/reconnect/host exit with separate player ownership.
- [ ] Fresh installation from a source checkout on another folder/PC.

## Feature implementation

- [ ] Full 20-wave schedule with wave-15/20 difficulty/pacing; validate full matches.
- [ ] Remaining borrowed abilities, including supported duplicates and add-on cooldown/HUD behavior.
- [ ] Execution Cover, both Backup Gun augments and functional Battery Thief.
- [ ] Four-Core 500% charge, proportional duration and instant/Monarch spending rules;
  Core Reserve and Emergency Activation interactions.
- [ ] One-per-run pilot tactical combos: keys 4/5, retained native tactical,
  independent cooldowns, HUD/Tab, duplicate rejection and lifecycle checks.
- [ ] Grunt reinforcement first, then Side Objectives on even waves after 30 seconds;
  wider maps/recruits after appropriate pacing and AI checks.
- [ ] Re-enable saving/resume only after explicit authorization and durable restart/corrupt-file checks.

## Project preparation

- [x] One authoritative source in the game profile, with strict Git allowlist.
- [x] Consolidated guides/current decisions and separate historical evidence.
- [x] Reusable test runners separated from disposable profiles/results.
- [ ] Choose the project license before an open-source release.
- [ ] Owner reviews tracked files and creates the first commit/upload.

Native/model/UI checks have passed for implemented portions; they do not establish
the player checks above. Use [manual testing](../MANUAL_TEST.md) to record results.
