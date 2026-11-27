# Friendly AI verification

Native `earning02` passed 5x damage-based Core charge from Titan, infantry and Reaper hits. `allcores15` covered all seven native Titan Cores. `customcore02` covered Archon and Brute Cores without Enhanced Auto-Titan. `controls06` covered the friendly rodeo sound path. The separate Titan-melee probe timed out.

The AI repairs keep movement progress through target changes. They remember failed exits, choose reachable routes and separate guard posts. Reject enemy Ticks. Clear the target and enemy memory when changing orders. Keep normal collision and native voice lines. Skip personal target-order announcements on shared Titans.

Logs stay in `.fd-preparation/test-results` under `fd-army-2026-11-02`, `fd-friendly-ai-2026-11-03` and `fd-test-run-2026-10-30`.

Run `Test-FDArmy.ps1 -Mode titan-ledge -Map mp_homestead -Label FRESH_LABEL` to check for a real ledge and a grounded landing. The `ledge-homestead01` probe found a clear ledge on Homestead. It timed out before confirming the descent.

The `command-nuclear-smoke08` server check confirmed native friendly nuclear ejection, duplicate-order rejection and the 30-second replacement deadline. It also confirmed Recharging Smoke damage and shield recovery. The Predator Cannon's shotgun callback spent two seconds of Smart Core and kept its magazine. The deployed Self Destruct button, actual replacement and Legion controls remain player checks.

The `friendly-nuke-safe05` test confirmed that all Self Destruct pulses spared allied infantry, an allied Titan and the Harvester. The enemy Titan took damage. Check the blast near a player in a live wave.

The latest November 14 player log recorded Legion's missing dash ClassMod during a stat refresh and invalid squad lookups when infantry died during disconnect. The stat refresh now uses native recharge scaling for that Legion passive. Support infantry use their own roster and no longer pass a shared name to the native squad system.

**Player check.** Test Follow and Guard, 5x Core charge, Ronin sword and Leadwall, real melee hits, Tick rejection, elevated routes on Homestead and Rise, native rodeo, voice lines and late waves. On Master, check Harvester and Titan survival through the wave-4 damage transition.
