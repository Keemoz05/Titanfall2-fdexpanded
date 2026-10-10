> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Battery Raider gameplay check

Restart the local server and game normally to load Local.FDRoguelike 0.5.6. This starts a fresh custom run while checkpoint saving/loading is paused.

1. Select Battery Raider from a free card or buy it through the existing random augment shop. Testing purchases/rerolls cost 1 coin. Check that the acquisition animation names Battery Raider, and Tab shows it alongside your Titan build.
2. On foot, steal a battery from an enemy Titan. Compare the battery-removal sequence with an unowned run: both the visible pilot action and battery gain should finish in about half the usual time. Climbing onto a Titan and friendly insertion use normal timing.
3. Repeat on other enemy Titans while carrying one, then two batteries. Each successful steal should add one, up to three. At three, normal rodeo should use the grenade attack instead of granting a fourth. Ground pickups should also respect capacity three. Without the augment, capacity stays one.
4. Compare health loss on equivalent enemy Titans: a battery removal and a full-capacity rodeo grenade each deal twice their respective normal damage. Other weapon hits and friendly repairs stay normal.
5. Interrupt a steal by jumping off or dying. Check that subsequent movement, weapons, rodeo and friendly battery insertion run at their ordinary speed. Complete another steal and check the rate resets afterward too.
6. Use the batteries on a friendly Titan or embark into your own Titan. Check native inventory consumption and battery benefits. Death drops carried batteries normally; the augment remains owned after respawn, but batteries are not restored.
7. Change Titan type or use a normal retry. Tab should keep Battery Raider, with no new Titan category count and no second offer. Titanless should also be able to acquire/use it. A new server session should clear its ownership.

Startup/model/NPC checks do not establish these human gameplay results. Report any wrong battery count, missing battery gain, unchanged animation duration or lingering speed effect.
