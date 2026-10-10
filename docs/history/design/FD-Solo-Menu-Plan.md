> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Design record. The root README describes the current installed behavior; older entries below may describe superseded or paused work.

# Solo Frontier Defense menu plan

Updated: 2026-10-10 (Asia/Kuala_Lumpur). Implemented in Local.FDSolo 0.1.0 / Local.FDRoguelike 0.5.9. This file keeps the accepted design; the [implementation report](../reports/fd-solo-menu-2026-10-10/README.md) records current checks and limits. All 60 native listen initializations, three-start lifecycle, retry preparation, normal Playing with three friendly NPCs and Archon/Brute4 hotdrops passed. Complete gameplay and second-PC LAN checks remain manual.

## Selected experience

- Add **Solo Frontier Defense** beside **Launch Northstar** on the title screen, using native combo buttons and navigation. Source supports adding another button; visible spacing/focus still needs checking.
- Open a focused native screen: Map, Difficulty, Start and Back, with existing map artwork and Titanfall fonts. Keep the ordinary Launch Northstar path available.
- Offer all **12 currently installed FD wave maps**, each with honest test status, and five difficulties: Easy, Regular, Hard, Master and Insane. Use installed native display names, not internal map IDs, in the UI.
- Solo play must work without Northstar masterserver authentication. This does not change the game's Steam/EA requirements.
- Allow optional friends through **direct address/LAN joining**, selected by the user. Proposed initial limit is the normal four humans including the host; the existing three friendly NPC Titans remain. Use Northstar's existing direct-connect route with matching FD client mods; host and guests do not require Northstar masterserver authentication for this local path. Show the host's LAN address and actual port when the match is ready. Keep public server listing disabled.
- **NorthstarLauncher.exe** is the normal FD launch, with no shortcut required. R2Northstar points to R2NorthstarFDBots; R2NorthstarStock preserves the original stock profile for the baseline launcher. Direct launch verified the FD title screen, UDP 37016 and no retired plugins. The optional shortcut retains its port/existing-game preflight; direct launch bypasses it. Startup port flags live in ns_startup_args.txt. Existing dedicated launchers remain fallback tools.
- Remember the last valid map/difficulty independently of run saving. Initial defaults: Black Water Canal / Hard. Invalid or removed choices fall back to a supported pair. The old batch launchers remain fallback tools during validation.

## Hosting target and first gate

Target solution 2 from the user's comparison: a dedicated solo menu backed by Northstar's existing listen server. Solution 3, the hidden dedicated-server helper, is a fallback for a demonstrated compatibility blocker.

The production menu uses native `setplaylist`, `mp_gamemode fd` and `map` commands. SERVER/CLIENT/UI compile and initialize in the game process. Both fixture maps reached normal Playing with a living pilot/Harvester, three friendly NPC Titans and the selected custom Titan hotdrop. No helper-backend compatibility blocker was found. The [original command audit](../reports/fd-solo-menu-plan-2026-10-10/README.md) is historical; its valid empty/pending/duplicate return failures and duplicate sender were repaired and actual server delivery passed.

Native host checks passed on Homestead Easy and Black Water Canal Hard. Complete player combat, actual lost-wave retries and a second human's LAN lifecycle still need the [manual guide](../reports/fd-solo-menu-2026-10-10/manual-test.md).

Player pass conditions: normal meter/cards/shop/powers, full combat, a real retry with retained state and one-time Titan refill, complete victory/final defeat, and direct second-human join/reconnect/exit. Current Local.FDRoguelike is 0.5.9/schema 6; checkpoint I/O remains paused. Native fixtures are evidence for initialization/state handling, not completed player gameplay.

## Start and run boundaries

1. Only the local host may select settings and Start. Validate a supported map/playlist pair, block duplicate clicks and show **Starting match...**.
2. Apply the existing solo FD configuration automatically: minimum one human to start, Militia team, existing prices/pacing/overrides, no public listing, plugins disabled at launch. Preserve the complete playlist override set. Check port conflicts without stopping unrelated or user-launched servers.
3. Every accepted Start has a fresh run/session identifier. On new match initialization, reset custom per-player builds/ranks, Battery Raider/pilot ownership, Titanless, Monarch state, reward/offer markers, curses, cash and team run outcomes. Begin at wave 1 with normal retries and starting Harvester state. Keep normal loadout preferences and available base-game progression; paused local profile/checkpoint saving is not re-enabled.
4. Native retry is inside that same run: retain current builds, purchases, cash, offers, curse, pilot ownership and progression. Preserve 0.5.7's one-time retry Titan refill. Reconnect to an active host retains that player's live state; a newly joining friend does not start a new team run.
5. For friends, verify unique player identity. The existing offline `solo` UID fallback must not merge two players' builds. Team wave/retries/Harvester/defender outcome are shared; personal ownership stays per player. A new Start resets everyone in the new match; joining/reconnecting never consumes a global new-run marker again.
6. Victory, final defeat and intentional match leave return the host to selection after native result screens. Keep the selected map/difficulty, clear stale cards/loading state and end the hosted match. Test that the normal lobby return does not force Northstar reauthentication for this local-play path. Guest disconnect/return should not reopen host-only controls or end the host's run.

On failure or cancellation, restore usable selection controls and show the cause. Do not reuse a previous live run as a successful new Start or enter a loop of automatic restarts. Validate safe cancellation points; do not promise cancellation during an engine-controlled loading screen.

## Map status

Map availability is based on installed FD registration/wave content. All maps below now passed native listen initialization at all five difficulties. Labels show **Listen start checked / Gameplay pending**; Homestead/BWC also note prior AI script checks. A wave file/startup is not proof of full solo routing. The original per-map gameplay evidence is:

| Internal map | Evidence for this mod |
| --- | --- |
| `mp_homestead` | Existing native FD/UI/AI fixtures; new menu/full listen-run lifecycle pending |
| `mp_black_water_canal` | Existing native FD/AI/0.5.7 retry-stat fixtures; new menu/full listen-run lifecycle pending |
| `mp_angel_city` | Installed FD waves; local friendly-AI/listen gameplay not checked |
| `mp_colony02` | Installed FD waves; local friendly-AI/listen gameplay not checked |
| `mp_drydock` | Installed FD waves; local friendly-AI/listen gameplay not checked |
| `mp_forwardbase_kodai` | Installed FD waves; local friendly-AI/listen gameplay not checked |
| `mp_glitch` | Installed FD waves; local friendly-AI/listen gameplay not checked |
| `mp_grave` | Installed FD waves; local friendly-AI/listen gameplay not checked |
| `mp_relic02` | Installed FD waves; local friendly-AI/listen gameplay not checked |
| `mp_rise` | Installed FD waves; local friendly-AI/listen gameplay not checked |
| `mp_thaw` | Installed FD waves; local friendly-AI/listen gameplay not checked |
| `mp_wargames` | Installed FD waves; local friendly-AI/listen gameplay not checked |

Use short labels such as **Script checked / Gameplay pending** and **Not checked**. Track evidence per map/difficulty/hosting mode; checking Easy does not mark Insane as checked. The new menu does not add the planned 20-wave content; Homestead and Black Water Canal currently have five waves.

## Delivery order

1. Focused listen-host and actual loadout-transfer verification; repair demonstrated command handling issues before judging compatibility.
2. New native menu, valid map/difficulty registry and independent remembered selection.
3. Fresh-run Start, host/guest identity, exit routing, startup failures and repeated starts.
4. Usual-launch integration after identifying the user's actual launch path; keep fallback launchers. Verify direct address/LAN joins with matching client mods, a visible host address/port and separate per-player ownership.
5. All 12 maps/five difficulty combinations load/initialize; gameplay starts with the two existing fixture maps. Check a real retry, victory/final defeat, manual leave, same-map restart, changed-map restart, double-click Start, offline authentication independence and a second human. Check mouse/keyboard/controller and native 1920x1080 fit.

If listen hosting has a real unresolved blocker, document it and use the same menu with the helper backend. The separate bridge must handle settings, readiness, connection, repeat starts and shutdown; a `.nut` script is not assumed to launch an external process directly.
