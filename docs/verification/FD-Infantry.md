# Militia Support Squad verification

## 20-soldier squad: 2026-11-04

`paired04` deployed all 20 soldiers on Homestead using native paired zipline
deliveries. Every soldier had an Archer and the expected role health. The
fixture passed old nine-slot checkpoint loading, repeated restore, once-only
upkeep, one-time purchase and refund, interrupted flight cleanup, dome
lifetime and technician service. The test ran without sound and did not
verify the yellow tint on screen. Other maps and visible arrival timing need
player checks.

Harvester clearance and separate defense posts are checked in the script.
The reported bump and jump loop still needs a player reproduction. Repeated
stalls inside the clearance area log the slot, current and previous schedules,
position and post.

## Original nine-soldier squad

Updated 2026-10-30. The live purchase and gameplay modules are installed in
`R2NorthstarSoloFD/mods/Local.FDRoguelike`. The native class registry remains in
`Local.FDNativeTitans`. No upstream mod files or game binaries were changed for
this feature. Existing unrelated working changes were preserved.

## Reusable native checks

Run from the game root, with a new label each time:

```powershell
./tests/runners/Test-FDInfantry.ps1 -GameRoot ROOT -Label FRESH_LABEL -Mode delivery
./tests/runners/Test-FDInfantry.ps1 -GameRoot ROOT -Label FRESH_LABEL -Mode combat
./tests/runners/Test-FDInfantry.ps1 -GameRoot ROOT -Label FRESH_LABEL -Mode integration
```

Use a free private port from 37017 to 37029 with `-Port` if needed. The runner
copies the live mod set into a fresh isolated profile, starts its own launcher,
retains logs/status under `.fd-preparation/test-results/fd-infantry-2026-10-29`,
then removes its copy. It verifies process identity before stopping that process.
The owner's saves, progression and game/server processes are not test inputs.

All modes exercise fixed role slots, manifests from one to nine, six-seat bounds,
5+4 batching, duplicate reservations, partial-delivery refund exclusion,
exactly-once refund state, new-wave upkeep, retry/repeated-wave exclusion, wiped
roster eligibility, JSON validation and native human model/drop animation lookup.

Delivery uses actual native ships and dismount callbacks, then checks nine living
roles and effective HP. Combat restores a prepared squad, observes real NPC rifle
damage and an actual frag projectile through the native NPC toss callback. Only
the combat test copy disables the existing friendly-Titan manager to isolate
firing evidence; production keeps the normal three friendly Titans. Its grenade
range probe uses a small positive test movement scale, never zero.

Integration checks the actual eighth shop tile and command, repeated purchases,
queued combat orders, retained fees, native restored bodies, combat-start retry,
once-only upkeep, disk checkpoints and old optional-field compatibility. It also
checks native dome creation, independent engineer loss, remaining-duration
restore, battery input callbacks, no proximity heal, held-input rejection,
completion healing/shields, cooldown and unchanged Core. These callback checks
are not proof of physical keyboard/controller behavior.

## Recorded evidence

| Label | Result and limits |
| --- | --- |
| `state05` | Earlier foundation pass: native compilation, state and baseline grunt. Superseded for gameplay by the checks below. |
| `combat24` | Passed UI/client/server, real rifle hits and a native frag projectile. Does not establish combat balance or all specialist weapons. |
| `combat34` | Final current-source regression passed native gunfire hits, reload activity and a native frag projectile, after the restore/squad-grouping changes. The protected test target uses a small positive movement scale and caps individual damage events at 1,000 to avoid an incidental instant kill. |
| `delivery25` | Passed actual 5+4 native delivery of all nine roles, specialist model/drop idle compatibility and post-deployment HP. Homestead only. |
| `integration32` | Passed actual delivery and shop purchase, repeated-click/charge guard, queued combat order, retained fee, terminal exactly-once refund, repeated restore, combat-start retry, once-only upkeep and disk checkpoint. Passed native dome creation/engineer loss/remaining-duration restore; battery acceptance, hold rejection, exact health/full shields, recharge and no Core. Also passed active transport cancellation at combat start and stale callback cleanup. |

The `integration32` status records `pass: true` and `profileRemoved: true`. Its
native shop screenshot was inspected: the squad occupies the existing eighth
tile, shows 1,500 coins and fits the native layout. The earlier `integration31`
patient walked out of service range; no completed heal was counted. The final
fixture keeps its Titan at a small positive test movement scale for completion.

The source audit checked all five local mods, 289 local source files and 45
registered scripts. All 73 recorded upstream overrides retained their hashes.
The source allowlist matched. The full source verifier has a pre-existing
`CONTRIBUTING.md` missing-file failure; no replacement document was fabricated.
The broader documentation scan also found three existing plan links to missing
`FD-Text-Review.md` and `FD-Barrage-Control-Workaround.md`. Those links are present
in HEAD and were not introduced by this feature. New squad documentation targets
exist; the unrelated missing documents remain for the documentation review.

Early test failures remain in the local logs. These included native API/type
errors, a weapon callback incorrectly registered in the client, and an invalid
zero-speed test probe. They were corrected; none is counted as passing evidence.
An unsafe landing sample retained a pending order as intended; the bounded
production search now also checks nearby Harvester areas.
The earlier `combat33` range target moved behind cover and died before completion;
it is retained as a failed test, not counted as a combat pass.

## Player checks

- Physical Use tap, held Use/disembark, embark and drone repair priority; controller
  focus and purchase controls.
- Visible green minimap dots for every deployed soldier and no corpse/passenger
  dots; ready battery icon, approach hint and cancellation on every client.
- Automatic support targeting/approach, blocked routes, external healing,
  interrupted service, doomed health limits and native dome firing/contact rules.
- Archer selection against Titans/Reapers, all role combat animations, Militia
  chatter, grenade pacing, friendly splash and practical survivability.
- Individual casualties, full wipe, partial/no-route deliveries during play,
  first-arrival retry, repeated manual Resume and terminal cleanup. The isolated
  active-transport cancellation pass does not cover every wave/menu transition.
- Buyer death, Titan changes, disconnect/reconnect, second-human shared purchase
  races and LAN credit/visibility. Full matches and routes on every advertised map.

See the [current rules](../design/FD-Roguelike-Plan.md#purchasable-infantry-squad-and-dropship-delivery-2026-10-29)
and [remaining work](../design/FD-Roguelike-TODO.md). No commit, package or upload
was requested or created.
