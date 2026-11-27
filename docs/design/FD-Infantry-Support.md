# Infantry support and saves

## Specialists

The engineer's yellow dome stops incoming enemy fire. All friendly bullets and projectiles pass through it in both directions. It lasts eight seconds and recharges in 30 seconds. Its projector stays active until expiry if the engineer dies.

The technician drops a native battery on safe ground. Recharge and ground lifetime are 60 seconds. Pilots carry, install and throw it through native rules. End squad expiry tracking when a Pilot takes it.

Allow eligible friendly Titans to collect it at any health. Check range, height and sight. Consume it once. Restore native service health and full shields. Preserve doom state. Grant zero Core. Block enemy pickup. Service living Titans only.

## Checkpoints

Save ranks, pending slots, failed delivery counts, remaining cooldown and route backoff. An unlanded passenger stays pending in the snapshot. Manual Resume rebuilds that delivery without an extra full cooldown. Cap old waits at the new interval for that rank. Round cleanup cancels old flights and keeps the infantry Retry record. Retry restores combat-start bodies and waits, keeps paid upgrades and queues the added capacity. A squad bought during the failed attempt starts a fresh delivery with its paid ranks.

Read old nine- and twenty-soldier saves. Keep full rank and Archers for existing twenty-soldier squads. Cap old health at 50 or 75. Keep lower wounds and casualties. A blocked or empty flight keeps the paid squad queued for the next safe arrival.

Keep specialists already owned by older squads. Older rank-one squads receive two additional riflemen to reach the new capacity of twelve.
