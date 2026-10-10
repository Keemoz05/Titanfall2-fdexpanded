> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# UI, automatic resume and cooldown revision — 2026-10-08

Installed Local.FDRoguelike 0.2.0. User screenshots established that the old gray menus displayed; they also exposed the unwanted resume choice and Monarch cash-only offers. The user requested the colored League-style overlay, single-click cards, automatic resume, cooldown rows and Monarch refill investigation.

Implemented: transparent native overlay resources, centered three-card frames/icons/category colors and focus highlight; whole-card click sends one authoritative server claim and closes immediately. Eight shop rows replace pilot health with tactical recharge and add Titan ability cooldown/dash recharge. Titan cooldown reaches -50% at rank 10; pilot tactical and dash use +20% baseline recharge rate per rank. Pilot-only buying text is removed while server restrictions remain. Native core/energy mechanics are separate.

Unfinished saves resume automatically. Schema 2 migrates paid pilot health ranks to tactical ranks, defaults the two new Titan ranks to zero, retains builds/cash/claims and replaces only legacy unclaimed all-cash offers. Eleven reward IDs include seven shared stat prototypes; paid purchases can still exhaust the pool. Category 2 bonuses are reachable; category 4 needs wider content.

Custom stat updates snapshot current health/shields **before** SetPlayerSettingsWithMods. Monarch Superior Chassis updates its baseline capacity once. The user clarified that Monarch core should refill shields only. The native Upgrade Core override snapshots health before the tier upgrade and restores that current value afterward in FD. Superior Chassis may raise maximum health but does not heal current health. Merely earning charge must not heal. The reported gameplay case needs a before/after user check.

`ui-cooldowns19-startup.log` / status: MODEL PASS, ASSETS PASS (native Titan maximum cooldown and modifier removal, damaged health/shield preservation, reload/Power Shot), UI/client-stub PASS (single-click close, repeat-click guard, all new purchase routes, affordability and chunk delivery), FINISHED without script errors. Exact task-owned PID 20488 on isolated port 37017 stopped; user processes untouched. Safe I/O skipped; its earlier empty-server timeout remains unresolved. Native UI rendering, pilot/dash timing, core interactions and durable auto-resume are manual checks.

Intermediate generated player-settings extensions crashed or made a default Titan setting unreadable. Removed recharge ClassMods and used native SetPowerRegenRateScale instead; leave active Sword/Shift recharge overrides alone. Dash ranks 7/9 compose existing modifiers to reduce asset entries. Final native initialization passes. Failed diagnostic logs remain evidence; they are not current results. Known baseline Arc Cannon KeyValues warning remains.

Backup: `.fd-preparation/backups/fd-ui-cooldowns-20261008-101353`. Generator: `.fd-preparation/staging/build_fd_milestone.py`. Test runner: `.fd-preparation/staging/Test-FDRLMilestone.ps1`. No original executable/DLL, antivirus, firewall or launcher setting changed. Restart both game and server to load this revision. See [current manual checks](manual-test.md).
