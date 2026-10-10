> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Player checks

1. Open `NorthstarLauncher.exe` normally. Confirm Solo Frontier Defense sits beside Launch Northstar. Open it with mouse, keyboard and controller. Check map artwork/text and all 12 map buttons and five difficulties at 1920×1080. Back returns to the title screen.
2. Select Black Water Canal / Hard and Start. Confirm one click starts a match without a Northstar token-consent dialog. Choose your normal Titan, Archon or Brute4. Confirm a living pilot, Harvester, three friendly Titans, cards, Armory, Titan meter/call and powers work normally. Repeat on Homestead / Easy.
3. Take an augment and buy an upgrade. Lose a wave and use a normal retry. Confirm the same cash, purchases, augment offers/ownership and Monarch state remain. Confirm the first retry Titan receives the existing one-time full upgraded health/shield refill; later damage does not refill on ordinary refresh.
4. Leave through the pause menu. Confirm selection reopens with the same map/difficulty and enabled Start. Start again: custom augments, purchased ranks, cash, pilot rewards and Monarch progression must be fresh. Repeat after changing map/difficulty. Close/reopen normally and confirm the last map/difficulty remain remembered.
5. Check victory and final defeat: preserve the native result screen, then return to selection without lobby authentication or an automatic new match. Use ordinary gameplay for these checks; the automated test exercised the shared Postmatch handler directly.
6. On the host, open pause → LAN address. On a second PC with the same mods, launch the FD profile and enter `connect ADDRESS:PORT` in the console. Confirm the guest joins Militia, has separate cash/builds/cards and sees the existing team/Harvester/wave. No Northstar masterserver authentication should be required.
7. Guest leaves/reconnects: host keeps playing, guest state remains with a stable UID, and no second team defender roll occurs. Host leaves: guest returns to selection too. A new host Start clears the new match's personal state for everyone.
8. Keep the old dedicated server closed before direct launch. To choose another direct-launch port, edit both `-port` and `+hostport` in `ns_startup_args.txt` and restart. Invalid console port changes must leave selection usable. The optional shortcut still checks occupied ports and reuses the existing game; direct executable launch bypasses that check. Back can cancel before engine loading starts; the loading screen itself has no promised cancellation button.

Other maps have installed waves and initialization evidence only. Full friendly-AI routing and gameplay on them remain unverified. The menu does not add 20-wave content. Local run saving/resume remains paused.
