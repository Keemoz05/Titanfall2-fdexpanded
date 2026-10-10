> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Augment click response — 2026-10-10

User clarified that picking an augment sometimes requires more than one click. Installed Local.FDRoguelike **0.5.8**, schema 6 unchanged, in R2NorthstarFDBots.

The picker had no deliberate wait before sending a choice: its click handler submits the native client command and closes immediately. However, both focus gain and loss redrew all three cards, resetting text/RUI data and writing every button's enabled state. The server's two-second state refresh also repainted identical cards and the hidden shop. Those unnecessary writes during input are a plausible contributor to missed clicks; physical mouse timing has not been reproduced, so this is not a proven exclusive cause. Server grant validation and network confirmation can still take normal processing time; the native acquisition announcement may queue behind other announcements.

Changed `ui/fd_rl_menu.nut`: focus changes only old/new borders, with stale lose-focus events guarded. Reward content is cached by the displayed wave/type/offers/counts/claim state. Unchanged updates leave the controls alone, while changed content and menu reopening still refresh. Enabled state is written only when it changes. State updates draw only the visible reward/shop menu. Existing immediate-close, pending-choice, dismissal, duplicate-click and server-authority behavior remains intact. No layout or gameplay rule was changed.

Validation: isolated `augment-click02` passed native SERVER/UI/CLIENT checks. The native menu fixture placed a sentinel in card text and confirmed it survives hover and unchanged periodic state; changed counts refresh the real title. It checked enabled input, immediate closure, duplicate-click suppression, pending-claim updates, native setup isolation and Back/reopen. Existing Titan/Aegis/Tab, all-nine-type retry refill and model/save-pause checks also passed. No compile/script errors were detected. The first `augment-click01` client stayed at the title screen; the final run used a new optional test-runner direct-map flag. Only the exact task-owned verification processes were stopped; ports 37017/37019 were clear afterward. No user game/server process or production launch behavior changed.

Limits: native handlers and UI controls were exercised directly, without physical mouse press/release timing. Restart game and server normally, then hover between cards and select with one click, including near periodic refreshes. Check that rejected/stale choices still return their valid offer and accepted choices grant once.

Evidence: `augment-click02-startup.log`, `augment-click02-client.log`, `augment-click02-status.json` and `installed-files.json` beside this report. Original production files are in `.fd-preparation/backups/fd-augment-click-20261010`. Existing unused base Arc Cannon KeyValues and empty listen-host framework command warnings remain unrelated.
