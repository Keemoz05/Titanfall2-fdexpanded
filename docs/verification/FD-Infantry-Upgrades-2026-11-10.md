# Infantry upgrade verification

See [infantry rules](../design/FD-Infantry-Rules.md). Run `tests/runners/Test-FDInfantry.ps1 -Mode progression -Label FRESH_LABEL -Port 37024`.

`infantry-upgrades11` passed real 500+250+250 payments, rejection at 249 coins, stale requests, Archers, both capacities and saved waits. It checked one six-seat ship, refill above five survivors, route backoff, Retry and old saves. It kept upgrades bought after combat start. The first upgraded wait ran in real time. The fixture shortened the second wait. Both UI screenshots were reviewed.

`infantry-upgrades10` timed out on the last route. `infantry-upgrades08` found a numeric conversion error before the fix. `infantry-resupply-crash02` stopped before stress. Earlier `combat34` checked native rifle fire and a frag projectile. `integration32` checked refunds and cleanup for the old squad.

See `.fd-preparation/test-results` under `fd-infantry-2026-10-29` and `fd-infantry-upgrades-2026-11-10`.

The serial resupply tests `serial-resupply-home-f` and `serial-resupply-rise-g` passed the live countdown, 40-second wipeout wait, 30-second max-rank wait, ground fallback and queue restoration after an interrupted flight. On Rise, one of two specialists landed on the first attempt and the other arrived on retry. `serial-resupply-progression-h` passed both paid upgrades, a partial casualty delivery, disk checkpoint storage and Retry with paid upgrades retained.

**Player check.** Test waves 1 to 5 on the remaining maps. Check 50/40/30-second waits plus flight time, upgrades during flight, a crowded Harvester, natural Retry, manual Resume and second-player authority.

## Ten-person drops and paid Retry

`infantry-retry-ten06` bought the base squad through Command Centre from inside a Titan during combat. A single ship carried ten riflemen. A forced Harvester loss removed the old flight and preserved the paid squad. The next ship delivered nine on its first pass, then the last slot retried. A second forced loss kept both paid upgrades and restored a wounded rifleman to his wave-start health. The test checked the original fees and removal of failed-attempt earnings.

`infantry-ten-progression01` passed ten-soldier resupply after the 40-second wait, ground fallback, both upgrades, and checkpoint storage and restoration.

The native landing fallback logged solid corrections on Homestead. Check landing visuals and crowded routes on other maps, along with manual Resume and LAN.

`first-casualty02` checked that one death starts the normal 50-second timer. The fixture advanced that timer and confirmed the dropship filled the single empty slot. The remaining refill and Retry checks passed.
