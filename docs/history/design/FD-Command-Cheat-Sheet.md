> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Design record. The root README describes the current installed behavior; older entries below may describe superseded or paused work.

# Frontier Defense command cheat sheet

Updated: 2026-10-09. Local.FDRoguelike / Local.FDPowers 0.5.0 install augment revision batch 1 and schema-5 saves. See the [batch test guide](../reports/fd-augments-2026-10-09/manual-test.md); gameplay remains pending.

Default: R2NorthstarFDBots, Black Water Canal Hard, port 37016. Local.FDNativeTitans 0.4.0 uses a saved seven-type defender and two independently random six-type attackers. Team combat was user-confirmed; current patrol/selection/lifecycle checks remain pending. No AI pilots.

Planning decisions and remaining implementation are in [FD-Roguelike-Plan.md](FD-Roguelike-Plan.md) and [FD-Roguelike-TODO.md](FD-Roguelike-TODO.md). First reward/shop/curse/save code is installed. Server/stat/cooldown/menu-logic checks passed. Mandatory cards, acquisition animation, real retries and automatic save resume need manual checks. Homestead still has five waves. Saved defender randomization is installed. Use the [milestone test guide](../reports/fd-milestone-2026-10-08/manual-test.md).

## Start and connect

Normal play: open NorthstarLauncher.exe (local evidence archive) normally, choose **Solo Frontier Defense**, then map/difficulty → Start. Every Start is a fresh listen-server run; wave retries keep current ownership. All 12 installed maps and five difficulties are available. No Northstar masterserver consent is required. The default profile now loads the FD setup. The baseline launcher selects the preserved R2NorthstarStock profile.

Friends use the same mods and `connect ADDRESS:PORT` in the console. The host's pause-menu **LAN address** shows the current address and port. Host leave/Postmatch ends the local match and returns to selection. Guest leave keeps the host running. See the [menu report/test guide](../reports/fd-solo-menu-2026-10-10/README.md). Run checkpoint I/O remains paused.

**Dedicated fallback:** the older batch flow below remains available; its settings are separate from menu preferences.

Close your existing server and game normally once to apply cleanup. Double-click Launch Frontier Defense.bat (local fallback file). It starts the server in the background, waits for map loading, then opens the game. It reuses an existing matching server/game instead of opening duplicates. If stuck at the menu, enter in the in-game console:

```text
connect 127.0.0.1:37016
```

All three drop automatically at match start and are replaced after destruction. Attackers reroll among Ion, Scorch, Northstar, Ronin, Tone and Legion and can hunt across the map. No spawn command is needed. The defender retains its nearby guard goal and return orders. Team gameplay is user-confirmed; guard return, replacement and retries still need specific checks. The old fd_test_bot and fd_test_mode commands are retired.

Close the game normally. The background server stays running for the next session. Use Stop Local FD Titan Server.bat (local fallback file) when finished; it stops only the Titan-team dedicated server on the configured port. Stop it before changing the port.

Extra launchers are grouped under FD Tools (local fallback file). Manual Titan Team contains the separate server/game launchers at fixed Homestead Easy / port 37016; use its server launcher for a visible server console. Fallback contains the earlier FD launchers on port 37015. Baseline contains the stock Northstar launcher.

## Startup settings

Edit Local FD Settings.json (local fallback file) before starting the combined launcher. Stop and restart the server to apply changes. Existing gameplay settings and AI behavior are unchanged.

| Key | Default | Choices |
| --- | --- | --- |
| Map | `mp_black_water_canal` | Installed maps with an FD wave script; full route/combat checks remain map-specific. |
| Playlist | `fd_hard` | `fd_easy`, `fd_normal`, `fd_hard`, `fd_master`, `fd_insane`. |
| Port | `37016` | 1024-65535, except fallback port 37015. Use the chosen port in the manual connect command. |

The launcher reports invalid settings or port conflicts before launching. Logs are in R2NorthstarFDBots/logs. Automatic client connection and the combined cold-start flow still need your check.

## In-game console helpers

| Command | Purpose |
| --- | --- |
| `cmd fd_titan_status` | Shows defender health and attacker count on the HUD; all three Titans have detailed status in the SERVER console. |
| `cmd fd_test_titan` | Drops your selected Titan, including in Wave 1. No duplicate if you already own one. |
| `cmd fd_test_status` | Prints the player roster in the SERVER console. NPC Titans use no player slots. |

SERVER log prefix [FDTITAN] identifies the NPC helper. Expected NPC Titans: NPC=true, team=3, owner=false. First gameplay checks: shoots FD enemies, stays near the Harvester, returns after fighting, and drops a replacement when destroyed.

Current AI guide: [patrols and rooftop targets](../reports/fd-ai-2026-10-08/manual-test.md). `cmd fd_titan_status` also prints movement mode, goal and deferred-target count. Earlier team checks remain in native-team-manual-test.md (local evidence archive).

## Reward/shop commands

| Command | Purpose |
| --- | --- |
| `cmd fd_shop` | Open the three-section shop. Custom purchases require a living pilot. |
| `cmd fd_rl reward` | Diagnostic recovery for a pending card overlay. Choice is mandatory; Back/shop cannot bypass it. |
| `cmd fd_rl_status` | Print run state in the server log and a short HUD summary. |
| `cmd fd_flight` | Start/stop owned Flight on any Titan except Northstar. Its saved key appears on the HUD. |
| `cmd fd_ability N` | Keys **1–9** use saved per-type slots. Flight/Wall receive the next free key on acquisition, with independent cooldowns. No pages. |
| `cmd fd_power_test_core` | Charge Monarch Upgrade Core, or Ion Laser Core after flight is owned. Then use the normal core button. Charging does not advance Monarch. |
| `cmd fd_power_status` | Show active effects, flight cooldown and defensive weapon. |

Old `fd_power_ion`, `fd_power_legion` and `fd_power_reset` commands now explain the run ownership; unfinished runs resume automatically. Particle Wall and Field Repair are separate reward IDs. Wall is an add-on and retains native abilities, including Gun Shield. Earlier prototype gameplay was user-confirmed; this run integration needs new checks. Paid augment, stat point and offer reroll cost **1 coin** in testing. Curse reroll remains **200** between waves on Medium+; first curse starts at wave 5.

## Server console: faster enemy spawning

```text
ns_fd_constant_ai_spawn 1
```

Reduces positive spawn-event waits to 0.5 seconds and skips pauses that wait for enemies to die, subject to the engine AI cap. **Enemy count stays the same.** More enemies can arrive together; this does not guarantee a faster wave clear.

Restore normal pacing:

```text
ns_fd_constant_ai_spawn 0
```

There is no installed enemy-count command. For fewer enemies, trim spawn entries in Homestead's wave script (local evidence archive), then restart the server/match. Enemy wave contents have not been shortened yet.

## Current test settings

Already set in the bot profile:

| Setting | Purpose |
| --- | --- |
| `idleKick_enable 0` | Disables inactivity kicks for local play. |
| `ns_fd_disable_respawn_dropship 1` | Uses ground respawns. |
| `ns_fd_min_numplayers_to_start 1` | Allows FD to start with one player. |
| `fd_wave_buy_time 5` | Shortens the shop timer; existing transition time still applies. Does not shorten enemy waves. |

Persistent configuration: bot server config (local evidence archive). `fd_wave_buy_time` is a playlist override, not a standalone console command. `setplaylistvaroverrides` replaces the whole override string, so preserve all existing pairs when editing it.

Restart after source/config edits. Console changes may be reset by a restart. The NPC team is the default FD launcher; official launch settings and the **R2NorthstarFD** fallback remain unchanged. BotExtras is archived and old bot plugins are disabled by the launchers. Cleanup backup: .fd-preparation/backups/fd-default-2026-10-04. Local XP/Aegis save code exists; restart/resume durability is unverified.
