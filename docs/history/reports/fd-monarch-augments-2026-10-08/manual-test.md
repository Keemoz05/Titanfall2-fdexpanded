> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Monarch and augment gameplay checks

Restart both server and game normally to load Local.FDRoguelike 0.3.0 / Local.FDPowers 0.4.0. Launch Frontier Defense uses **Black Water Canal Hard**, port 37016. Existing user processes were left running during installation. Use `cmd fd_rl_status` for the full run state in the server log and `cmd fd_power_status` for Flight state. New effects are coded; this guide records the gameplay checks still needed.

## Monarch first

1. Select Monarch and drop it. Confirm normal starting health/shield, plus any native Aegis or purchased upgrades you already have. Damage it before testing cores.
2. Use `cmd fd_power_test_core`, then the normal core button. Charging alone must not heal or advance. Uses 1–3 should grant your three normal selected upgrades, heal 8% max health each and refill shields. Check `monarch.count`, `owned` and `scaling` in `cmd fd_rl_status`.
3. Repeat after each core ends. At use 3: count 3, scaling 0. At use 4: count 4, scaling 1 and one extra unowned native upgrade. At use 9: count 9, scaling 6; normally all nine upgrades are owned. Aegis may exhaust the pool earlier. At use 10: count 10, scaling 7; stats only if the pool is exhausted. IDs must never repeat.
4. Use one further core while damaged. Shields refill; count/stats stay capped and no extra 8% heal occurs. Check Arc Rounds/Battle Rifle, missile upgrades, Energy Siphon, Rearm, Maelstrom and Superior Chassis when obtained.
5. Disembark/embark and check unchanged upgrades/stats. Destroy the Titan during play, then call a new Monarch: core progress must reset, while purchased ranks and ordinary augment build remain.
6. Separately, retry a failed wave while Monarch is alive: cleanup must preserve progression and must not grant another reward. Complete a wave and look for `[FDRL] CHECKPOINT VERIFIED`. Restart; resume as a full-health pilot, call Monarch normally and check the saved count/IDs/scaling. An unverified write does not establish a saved checkpoint.

Native movement boost and dash/reload speed need timing checks with Aegis and paid ranks. There must be no free health/shield refill from shop purchases, menu refresh or earning charge.

## New augment batch

Acquire through free cards or the 1-coin testing shop/reroll. Offers remain random and type-specific.

| Augment | Check |
| --- | --- |
| Emergency Reserve | A lethal hit leaves 10% max health once. A second lethal hit can doom the Titan. Same-wave retry/replacement retains consumption; next wave refreshes it. Execution/forced death still works. |
| Shield Gate | Break full shields: 30% damage reduction for three seconds. Partial recharge must not rearm it; full recharge must. Check one large breaking hit and repeated hits, then Reserve together with Gate. |
| Afterburner | On Ion, obtain Flight first. Press 1 to fly, then dash: retain the burst and spend normal dash charges. Press 1 to descend; verify six seconds flight and 18 seconds cooldown, including interruptions. Native core restrictions still apply. |
| Titanless | Acquire with a living Titan: safe ejection/self-destruct, no new calls or Titan/core meter gain. Check double pilot health, amped damage, faster reload and tactical recharge. On Hard+, fire/reload several magazines: reserves return, magazines still empty and require reload. Pilot death/respawn and retry retain the state/buffs. Check pilot weapons/loadout changes too. |

Titanless must disable Titan upgrades/augments while leaving pilot upgrades usable. Later free cards use cash fallback. Existing Titan builds are stored but inactive. Check checkpoint/restart retention and that the next fresh run clears the flag and custom buffs. Ordinary FD anti-Titan ammo rules still apply independently on lower difficulties.

## Controls and categories

- Keys **1–9** are direct inputs. Only slot 1 has an added active ability so far: owned Flight. Slots 2–9 must not trigger Flight. No page input or indicator. Particle Wall uses the native defensive button.
- Check Flight's ready/active/cooldown text, death, ejection, embark/disembark, native core use and same-type replacement. Interrupted Flight must keep its cooldown.
- Two Defense augments give +5% shield; four give +10% total. On Ion, Flight/Dash Drive/Quick Thrusters/Afterburner reach four Mobility augments for +10% dash recharge. Type switching must deactivate and restore the correct build/counts.
- Check existing Wall, Field Repair and Second Wind alongside the new effects. Back to Basics must never appear; Battery Thief is still disabled.

The full [catalog](../../../design/FD-Augment-Catalog.md) lists implemented and remaining augments. Native UI, full lifecycle and disk recovery still need these user checks; isolated startup checks are not gameplay proof.
