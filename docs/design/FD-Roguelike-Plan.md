# Current run plan

Updated 2026-10-11. [README](../../README.md) describes installed behavior;
[remaining work](FD-Roguelike-TODO.md) separates future work and manual checks.
Older implementation history is [preserved separately](../history/design/FD-Roguelike-Plan.md).

## Final implementation plan: shared upgrades and augments

Confirmed 2026-10-11 (Asia/Kuala_Lumpur). This is the final specification for the
shop, shared ownership, categories, meter gain, Core rules and reward UI discussed
in this chat. It supersedes the earlier drafts and per-Titan ownership design.
**Status: approved plan, not implemented.** This request authorizes documentation;
gameplay/UI coding remains for a later request. Installed behavior is recorded
separately below. Source-audit evidence is in
`.fd-preparation/test-results/fd-shop-category-audit-2026-10-11/README.md`.

### 1. One collection per player and run

- Store one shared collection of Titan augment IDs, all five shop ranks, assigned
  added-ability keys and added-ability cooldowns. All nine Titan types use it,
  including Archon and Brute4. Each human has separate state; sharing is across
  that player's Titans, not across the team.
- Switching type never clears or duplicates purchases/ownership, reassigns keys,
  resets an added cooldown or makes an owned augment eligible to buy again.
- Keep Pilot augment ownership/context separate, including the one-active-combo
  limit and passive Battery Raider. The Pilot package rank is shared for the run.
- Separate global ownership from compatibility. Only usable owned Titan augments
  apply/count for the current chassis. Acquisition checks also exclude globally
  owned IDs and enforce prerequisites. Do not reuse an ownership-rejecting offer
  predicate to calculate active effects, or all owned augments would disappear.
- Borrowed Flight and Afterburner stay inactive on Northstar. XO-16 backup stays
  inactive on Monarch, and Leadwall backup on Ronin; do not add duplicate native
  guns. Borrowed native ability copies otherwise remain allowed and independent.
- Preserve incompatible augment ownership and key assignments for later use on
  a compatible type. Northstar currently has only Phase Dash and Emergency
  Thrusters as usable Mobility augments, so its four-augment tier is unavailable.
  This limitation is accepted; more Mobility augments are future work.
- Titan effects use the actual attacking/equipped chassis. Pilot Firepower uses
  the selected next Titan's compatible category tier from the shared collection.
  Changing the next selection must not rewrite a living Titan's kit or effects.
- Keep health, ammo, shields, Last Stand consumption, Core charge/Encore readiness
  and Monarch progression in their normal life/lifecycle state. Sharing purchases
  must not clone resources, heal on refresh, rearm life-limited effects or transfer
  Monarch's native progression to another chassis. Preserve retry restoration.
- New Start initializes empty shared ownership/ranks. Retries/reconnect reuse
  live state. Saving/resume stays paused; no old-save migration or file deletion.

### 2. Shop points and exact progression

Keep the existing shop tabs, native controls and point purchase flow. Replace only
its existing upgrade sections with these five rows. Keep Armory, paid augments,
paid offer rerolls and curses with their existing rules/prices. Remove the old
shop health, shield, dash speed, dash recharge and Titan reload purchases; native
kit/Aegis/Monarch/augment effects remain.

Each row has five points maximum, costs **400 coins per point**, and stops taking
payment when full. One click buys one point. Do not let the old test-price switch
turn these purchases into 1-coin points. Validate cash/rank/row on the server and
apply the change immediately under the existing purchase restrictions.

The user chose the earlier final targets at point five. Steps are therefore
adapted to those targets: +10% sprint, +20% magazine/meter gain and 8 percentage
points of time reduction per point. Values are measured from baseline, rather
than compounded on the preceding point.

| Upgrade | Point 1 | Point 2 | Point 3 | Point 4 | Point 5 |
| --- | --- | --- | --- | --- | --- |
| Titan magazine capacity | 1.2x | 1.4x | 1.6x | 1.8x | 2x |
| Pilot and Titan sprint speed | +10% | +20% | +30% | +40% | +50% |
| Titan ability cooldown time | -8% | -16% | -24% | -32% | -40% |
| Core and Titan meter gain | 1.2x | 1.4x | 1.6x | 1.8x | 2x |
| Pilot reload/tactical time | -8% | -16% | -24% | -32% | -40% |

Magazine baseline is the normal kit/Aegis-adjusted capacity before this shop
modifier. Round to the nearest whole round, with halves rounded up; respect the
2x cap. Apply to genuine Titan primary/backup guns, not temporary borrowed
carriers or dedicated Core weapons. Reapplying/changing weapons must not compound
capacity or refill ammo repeatedly. Display actual current/next capacity.

Scorch is the confirmed exception: add one round at point 2 and another at point
4 to its normal kit/Aegis-adjusted baseline. From a one-round baseline the five
points give **1/2/2/3/3 rounds**, even above the ordinary 2x cap. Some points do not
change capacity immediately; show this honestly without adding another buff.

One Pilot package point improves ordnance capacity, reload and tactical together.
Round capacity smoothly toward three usable charges, using nearest-whole rounding:

| Native usable charges | Point 1 | Point 2 | Point 3 | Point 4 | Point 5 |
| --- | --- | --- | --- | --- | --- |
| 1 | 1 | 2 | 2 | 3 | 3 |
| 2 | 2 | 2 | 3 | 3 | 3 |
| 3 | 3 | 3 | 3 | 3 | 3 |

Convert usable charges to the native ammo cost per throw. Three charges means
three throws, not three raw ammo units. Preserve current ammo on ordinary refresh;
reload/tactical still improve at every point when capacity has not changed.

Sprint affects sprint only. Do not change walk speed, dash distance or dash burst
speed. Cooldown reductions affect native and added timed Titan abilities, including
Flight/Particle Wall, and native/added Pilot tacticals/combos. Keep resource/energy
costs, active duration, native cooldown-start timing and independent ability timers.
40% shorter time means 10 seconds becomes 6; if a native API takes a recharge rate,
convert the time target to its reciprocal rate. Respect temporary native Core
ability/recharge overrides and restore the correct upgrade effect afterwards.

### 3. Category counts and bonuses

Count distinct usable owned Titan augments in the shared collection for the
current chassis. Shop ranks and Pilot augments do not count. Four replaces two;
there is no six-augment tier or extra mixed-category set bonus.

| Category | 2 usable augments | 4 usable augments |
| --- | --- | --- |
| Defense | 15% less incoming damage | 30% less incoming damage |
| Firepower | +15% outgoing damage | +30% outgoing damage |
| Mobility | 25% shorter dash recharge | 50% shorter dash recharge |
| Core | Store up to 200% charge | Store up to 400% charge |

Defense covers ordinary Titan damage across shields/health, including ordinary
self/environment damage. Apply once per hit, not once to shields and again to
health. Executions, forced destruction, kill volumes and native doomed health loss
keep their rules. Reductions multiply: 30% category reduction with 80% Shield Gate
leaves **14% incoming damage**. No reduction totals above 100% are added together.

Firepower covers player-owned Titan/Pilot guns, all melee, native/borrowed abilities,
all Cores including Sword Core, Electric Smoke, traps, explosions and damage over
time. Include owned summoned attacks such as Salvage Drones. Resolve the owner and
source chassis/Pilot context; do not boost unrelated friendly NPCs, the Harvester
or another player's damage. Preserve appropriate source ownership for projectiles,
smoke/traps and drones after disembark, switching or Titan death.

Apply Firepower once per damage event/pellet/tick alongside other legitimate native
and augment modifiers. A 100-damage attack becomes 115 or 130 before other bonuses.
Normal executions/forced deaths remain native; healing/shield restoration is not
outgoing damage. All-source damage does not mean team-wide damage amplification.

Mobility changes dash recharge time, not dash speed or number of dash charges.
Recalculate compatibility/tier on acquisition and real chassis changes without
losing the shared collection. Preserve the accepted Northstar limitation.

### 4. Meter baseline and all-source multipliers

Use fixed four-human FD score/damage baselines regardless of actual human count.
Join/leave updates must not reintroduce solo scaling. Friendly NPCs never count as
humans. The explicitly confirmed normal grunt reward is **2.5% to both Pilot Titan
meter and Titan Core charge before player bonuses**, replacing the old installed
2.52%/1.8% four-human results. Normalize native playlist factors so they do not
multiply this final baseline a second time. This exact grunt target applies across
the selected difficulties; preserve other difficulty behavior.

Other score/damage grants retain their four-human FD baseline and legitimate
native passive/kit factors. Apply the shared shop multiplier once to every actual
positive gain, including kills/assists/shared credit, direct damage, batteries and
applicable native grant paths. Do not multiply restored stored charge, retry/admin
refills, resource transfers or Core spending. Preserve normal Core-in-use earning
restrictions, caps and Titanless meter restrictions.

Independent bonuses multiply: **2.5% -> 5% with one 2x -> 10% with another independent
2x**. The shop itself supplies at most one 2x multiplier; this example adds no new
augment or modifier. Remove the old +5%/+10% Core category gain bonus because that
category now provides storage only.

Use one authoritative application point per meter: a score route must not multiply
before forwarding into another route that applies it again. Review/correct the
existing repeated `coreMeterScalar` application in `_score.nut`, keeping HUD score,
actual gain and shared credit consistent. Legitimate separate modifiers remain.

More damage can legitimately earn more damage-based charge: +30% Firepower with
2x shop gain can produce **2.6x charge per otherwise identical shot**. This is not
duplicate application. Clamp after legitimate gain multiplication at the actual
Titan meter/Core storage limit.

### 5. Core storage, Encore and Core Reserve removal

Storage cap is 100% normally, 200% at two usable Core augments and 400% at four.
Remove Core Reserve from free/paid pools, metadata, ownership effects, category
counts and its 125% storage path. No replacement is requested. Future pool size is
**32**. Emergency Activation remains 50% activation for duration Cores only.

Duration Cores spend all stored charge and scale normal duration proportionally.
At 400%, normal duration is 4x. Instant Cores/Monarch spend 100% and retain the rest:
at 400% they leave 300%. Keep current Overdrive/Extended Operation modifications.

Encore is free: half normal duration for duration Cores or half normal strength
for instant Cores, before other existing modifiers. It does not use half the
preceding stored-charge extension and consumes no charge. After a 400% duration
Core, Encore is 0.5x normal duration; after an instant Core, it still leaves 300%.
Encore cannot generate Encore; a later paid activation can earn a new Encore.
Keep Monarch's existing successful-activation progression, including Encore,
its cap/healing rules, actual-death reset and retry preservation.

### 6. Category acquisition animation

Apply the new effect immediately, then serialize the native augment acquisition
and category-tier messages. Use native fonts/icons/FD presentation. No overlapping
acquisition/category animations. Do not rely on a fixed queue delay alone; verify
actual completion and native announcement interruption.

A tier notification happens only on acquisition reaching that tier, once per
player/run/category/tier. Shared ownership must not create one announcement per
Titan type. Switching, embark, retry and reconnect update effects/UI without
replaying acquisition. Never delay or duplicate the reward grant while animating.

### 7. One reroll under each reward card

Keep the three cards/art/whole-card claim layout. Add an icon-only circular reroll
button directly below each card, outside its claim target. Use native art/control
assets and separate mouse/controller focus; tooltips can explain availability.

Each selection UI opening gives each of the three displayed cards one free reroll.
A used button stays used for that opening; its replacement does not acquire a new
use within the same opening. Closing/reopening supplies fresh allowances, as
confirmed. Normal state repaints are not new openings. There is no shared Titan
quota or player-wide three-per-wave cap. Keep the paid shop offer reroll separate.

Reroll changes only that card, never the other two or the paid offer. Choose an
eligible, globally unowned alternative, excluding the outgoing ID and the other
two card IDs where possible. If none exists, disable without consumption. Existing
cash fallback remains. Reroll does not acquire an augment or increment categories.

Server commands must validate player/run/wave, selection-opening ID, card position,
offer revision/ID and current chassis compatibility. Consume once atomically;
reject repeated clicks, stale openings and old claims against a replacement. Once
a reward is claimed, close all three and forbid further rerolls/reward grants.
Keep a once-only wave claim marker across all types, menu openings and retries.
A pending card made incompatible by a type/ownership change must not grant an
unusable augment; refresh only invalid entries or use the cash fallback with a
new revision, preserving other cards and the already-used buttons for that opening.

### 8. Availability audit and acceptance rules

Installed meter findings explain the original report: a solo grunt gives 14%
Pilot Titan meter on Easy through Master, while the four-human baseline gives
2.52% Titan meter and 1.8% Core charge before bonuses. Native credited Titan
damage gives about 3.5% Core per 1,000 damage, so a 4,000-damage event can give 14%.
A solo Pilot's 500 credited Titan damage can also give 14% Titan meter. These are
source findings, not measurements of the user's live session. The final 2.5%
grunt targets above deliberately replace both old four-human grunt results.

The old Core category rate affects score grants but skips direct damage/batteries.
The score function also applies non-unit Core scalars twice. Neither proves an
extra hidden grunt multiplier: grunts use scalar 1. Implement the all-source
once-only rule and verify HUD versus actual meter in gameplay.

The read-only audit found 33 unique installed IDs with display/category metadata;
source-derived sampling found no globally unreachable ID. That sampled model is
not a gameplay pass or a guarantee of random offers. Existing native fixtures
include both backup guns; player combat/switching still needs checks.

Keep shared duplicate exclusion, current-type compatibility, Field Repair's owned
Particle Wall prerequisite, Afterburner's owned Flight prerequisite and the Pilot
one-combo limit. Owned compatible abilities are enabled on every compatible Titan.
Borrowed Energy Siphon may still be offered on Monarch as an independent copy.
Do not guarantee ideal offers, and do not add Mobility augments in this change.

Recheck both free and paid pools after Core Reserve removal/shared ownership.
Test that prerequisites acquired in the shared collection enable later offers
and card rerolls; a prepared unchanged offer does not magically grant the new ID.
Audit reachability for eligible IDs on each chassis, prerequisite state and Pilot
context. Report intentionally incompatible IDs separately from missing pool entries.

### 9. Implementation order and affected files

All future edits target the live `R2NorthstarSoloFD/mods` source. Keep the five
local mods, pinned upstream dependencies and current Barrage/control fixes.

| Step | Work | Main files/areas |
| --- | --- | --- |
| 1 | Shared ownership/ranks, active compatibility, keys/cooldowns, once-only wave rewards | `Local.FDRoguelike/.../fd_rl_server.nut`, `fd_rl_shared.nut`, `fd_rl_augments.nut`, all callers of per-type builds |
| 2 | Five 400-coin point rows, rounding, sprint and timed cooldowns | `fd_rl_server.nut`, `fd_rl_powers.nut`, `Local.FDPowers/.../fd_powers.nut`, native weapon/settings modifiers |
| 3 | Fixed meter baseline and one gain multiplier per path | `Northstar.Custom/.../gamemodes/_gamemode_fd.nut`, `Northstar.CustomServers/.../earn_meter/sv_earn_meter.gnut`, `mp/_codecallbacks.gnut`, `mp/_score.nut`, `titan/_titan_health.gnut`, battery/rodeo grant paths |
| 4 | Defense/Firepower/Mobility tiers and ownership of spawned damage | `fd_rl_augments.nut`, `fd_rl_cores.nut`, `fd_rl_lifelines.nut`, native damage callbacks |
| 5 | 200%/400% storage, Core Reserve retirement, retained Encore/Monarch behavior | `fd_rl_cores.nut`, `fd_rl_monarch.nut`, `fd_rl_server.nut`, `fd_rl_shared.nut`, client Core HUD/readiness |
| 6 | Serial tier notifications and independent card rerolls | `fd_rl_presentation.nut`, `fd_rl_client.nut`, `ui/fd_rl_menu.nut`, `resource/ui/menus/fd_rl_reward.menu`, native announcement queue integration |
| 7 | Focused regression checks and final installed documentation | existing reusable `tests/fixtures`/`tests/runners`, this plan, TODO, catalog/UI notes and changed-source manifests |

Search all per-type ownership/rank/UI references before refactoring. Preserve
normal abilities, native animation controllers, backup switching and dedicated
Core weapon exclusions from generic magazine/reload modifications. Register changed
upstream files in `manifests/dependency-overrides.json` and update local source
manifests when actual source edits occur. No commits/PRs/uploads are requested.

### 10. Required checks and completion criteria

Use fresh copies under `.fd-preparation/testing`; retain reusable tests and record
results under `.fd-preparation/test-results`, then remove temporary copies. Do not
launch the user's game for documentation work or stop their processes.

- Model/server: one collection shared across nine types but separate humans; fresh
  New Starts; cash/ranks/ownership retained on retry/reconnect; no duplicate grants.
  Buying through another type must not buy the same augment twice or reset keys.
- Shop/native: all five points and 400-coin costs, caps, kit/Aegis baselines,
  nearest-whole rounding, Scorch milestones, ordnance ammo-per-throw, no free refill
  on refresh, sprint-only behavior and native/borrowed/Pilot cooldowns.
- Compatibility/categories: usable IDs/counts on all chassis, inactive ownership
  retained, backup duplicate suppression, Pilot selected-type Firepower, one combo,
  Northstar's two-only Mobility limit and 32-ID free/paid pool reachability.
- Damage/native: Defense across shields/health with Shield Gate gives 14% incoming
  damage at the specified combination; native doom/executions preserved. Firepower
  gives 15%/30% once for guns/pellets/melee/all Cores/Pilot/smoke/traps/drones/ticks,
  with correct owner attribution after switching/disembark/death.
- Meter/native: both grunt meters give 2.5% unbuffed, 5% at shop 2x, 10% with a
  separate fixture-supplied 2x modifier; no join/leave scaling. Check damage,
  batteries, assists/shared credit, HUD/bar agreement, caps, no restored-charge
  multiplication and no duplicate score scalar. Test each difficulty.
- Core/native: 200%/400% caps, no 125% Reserve path, duration/instant spending,
  free Encore/no chain, Emergency Activation, Overdrive/Extended Operation,
  Monarch progression and post-Core native/borrowed weapon recovery.
- UI/native: distinct claim/reroll targets, controller navigation, only one changed
  card, exhaustion, repeated/stale/racing clicks, new opening vs repaint, fresh
  allowances on reopen and exactly one wave reward regardless of openings/types.
- Presentation: queued acquisition/category animations, multiple events, native
  interruption and no duplicate notifications on switch/retry/reconnect.
- Player: ordinary controls/combat, all nine chassis, full matches, natural retries,
  Titan/Pilot/type changes, visible animations and a second-human LAN session.
  Startup/model/native fixtures alone do not prove these gameplay results.

The rework is complete only after implementation and focused checks, with player
checks and any remaining limits reported clearly. This documentation turn completes
only the final plan. Prices, rounding, stacking, shared ownership and grunt targets
above are confirmed design choices; native integration/visual timing/balance still
need implementation and player testing. Wider 20-wave/Mobility expansion remains
separate work. Saving remains paused; three friendly Titans, normal three retries
and the first retry Titan's one-time health/shield refill remain unchanged.

## Installed behavior before this rework

The sections below describe current code and its existing player checks. Their
per-type builds, rank-10/test-price shop, old category values and 500% Core cap
remain installed until the final plan above is implemented; they are not the new
specification. The latest user-approved shared ownership replaces the old per-type
working rule for this future rework.

## Run lifecycle

- In-game Solo menu: 12 installed FD maps, five difficulties and remembered selection.
  The main screen uses blue section labels, visible button backgrounds and a larger
  Start New Run button with initial focus. The feature-summary and credit sections
  are removed at the user's request, leaving their space empty. Development check
  text and the old Start/retry sentence are removed.
  Launch errors stay below the buttons; Back says Cancel Start while launching.
  The existing native menu/lifecycle check passed after this polish at 1920x1080;
  visual spacing, contrast and ordinary mouse/controller use need player testing.
  Map cards show native thumbnails and names, without development-status text.
  Start sets the matching inherited mode (`fd_easy` through `fd_insane`), so native
  difficulty and its gameplay values match the menu choice.
- New Start creates a fresh listen-server run. Normal three retries retain current
  cash, purchases, augment ownership, reward markers and team defender roll.
- Free three-card reward before each new wave. Retry does not refresh the offer
  or grant it again. Back may dismiss the cards; Armory reopens them, and the wave
  still waits for a valid choice.
  Card hit targets sit above the artwork; hover and periodic updates keep input
  stable. Choices explicitly forward to the server, which grants the reward once.
- Planned target: 20 waves, hard wave 15 and extreme wave 20. Homestead and Black
  Water Canal still have five waves; map/difficulty initialization is not a complete match check.
- Checkpoint reads/writes and auto-resume remain paused. Existing saves are ignored.
  Same-session reconnect/retry retains live state; a new session clears custom state.
- The accepted save/resume rules are preserved in history for later implementation;
  they are not active. Menu preferences remain separate from run persistence.

## Builds, rewards and shop

- Keep per-player builds and purchased Titan ranks separately for each Titan type,
  including Archon/Brute4. Only the equipped type's build applies. Switching back
  restores its owned build/category counts. Pilot ranks/augments are separate.
- Clicking a Titan in the selection or edit-loadout menu sets the next Titanfall
  during a run, including Archon/Brute4. Existing player/Auto-Titans keep their
  original kit. Team selection focus only previews; clicks select. Native slot
  requests and custom kit transfers share the client command queue, and accepted
  custom selections refresh the Titan meter. Custom indices cannot enter native slots.
  Server parsing validates and applies the transfer's selection field separately
  from kit properties; accepting Brute4's kit also selects it for the next drop.
- Use the selected [augment catalog](FD-Augment-Catalog.md), not retired starter
  placeholders. Four categories, distinct IDs, milestones at 2/4, current test
  bonuses +5%/+10% total; no extra cross-category set bonuses.
- Field Repair restores 50% maximum shield per new owned Particle Wall, capped at full;
  it remains a separate augment requiring Borrowed Particle Wall. Second Wind refills
  shields to 100% on successful core use, once per activation, without health healing.
- Emergency Reserve is removed from rewards and damage handling. Long Stride is
  removed from the plan. Last Stand is coded: one full shield refill on native
  doomed entry per actual Titan lifetime. It keeps native doom/health, cannot
  resurrect a destroyed Titan and preserves consumption through retry cleanup.
- Added Titan powers retain native abilities, get the next free key 1–9, then Shift+1–9 and have
  independent per-type cooldowns. Supported duplicates are allowed. One held
  defensive shield at a time. Flight excludes Northstar.
- Titan augments have no ownership cap. Pilot augments with added active skills have
  one ownership slot per player/run, fixed keys 4/5, separate pilot/Titan contexts
  and independent cooldowns. Battery Raider is passive and does not consume it.
- Armory opens after the required reward, including combat; pilot-only buying,
  immediate changes. Stat ranks cap at 10. Titan ability cooldown: -5% baseline
  per point, up to -50%; other accepted stat/recharge upgrades: +20% baseline per point.
- Testing: 1 coin for stat points, paid augments and offer rerolls. Final stat price
  400 coins; final augment/reroll prices remain a later decision. Offer refreshes
  with a new wave. Preserve the approved native acquisition overlay and shop layout.
- One curse on Regular/Medium and above, planned start wave 5 and scheduled changes
  5/10/15/20. Activate at wave start. Random shop curse reroll: 200 coins, between waves.

## Titans, pilot exceptions and Core rules

- Team: three ownerless friendly NPC Titans with no AI pilots/player slots. One
  defender rolls once from seven native types and retains that type on replacement.
  Two attackers independently reroll from six types excluding Monarch.
- Destroyed friendlies have independent 60-second replacement delays. Initial
  drops/retry preparation stay immediate. Native drop timing/landing points can delay arrival.
- Friendly landing search checks nearby rings up to 1440 units and clamps to
  Titan navigation within 768 units vertically. This handles the War Games
  Harvester area where the original eight probes all missed the mesh. Keep
  player/Titan clearance and reservations for drops still overhead.
  The 12-map Regular listen sweep passed three landed friendlies with a living
  pilot/Harvester in Playing. Replacement timing, retries and routes remain player checks.
- Retain current native guard/hunting behavior. User accepted the earlier combat;
  rooftop recovery/full routes and wider maps still need player checks.
- Monarch starts with normal health/shield and selected first three native upgrades.
  Successful uses 4–10 add unowned native upgrades and accepted baseline stat steps;
  exhaustion gives stats only. Progress caps at ten. Uses 1–10 heal 8% max health
  and refill shields; later uses only refill shields. Actual Titan death resets
  progression; retry cleanup preserves it. Earning charge/stat refresh must not heal.
- The first player/Auto-Titan on retry receives one full health/shield refill after
  its build/capacity is restored. Later damage and ordinary stat refresh are preserved.
- Titanless is a run-only pilot exception; stored Titan builds stay inactive.
  Passive Battery Raider gives 2× battery stealing animation speed, +2 capacity
  and +100% battery-removal/rodeo-grenade damage, with normal animation reset.
- Coded four-Core milestone: up to 500% charge, activation from 100%. Duration
  cores spend all charge for proportional duration; instant/Monarch spend 100%
  and retain the remainder. Core Reserve stores 25% overflow before the milestone,
  nothing above 500%. Emergency Activation starts at 50% for duration cores only.

## Scope and presentation

Follow the [approved UI proposals](FD-UI-Proposals.md) and [unit catalog](FD-Unit-Catalog.md).
Reuse native fonts/icons/menus. Keep the present shop until another layout is approved.
Grunt reinforcement comes first; Side Objectives/pacing expansion come after playtests.
Radio, cloak drones, story/named characters and Pilotable Reaper remain excluded/deferred.
No custom permanent upgrades. Wider features require implementation and gameplay checks.

## Augment expansion (0.6.0)

All 33 selected augments are in the reward pool. The catalog gives exact current
test values. Added attacks use native weapon callbacks and independent per-build
cooldowns; native offhands remain equipped. Held Heat/Vortex last at most 4 seconds,
stop normal primary fire and close when a native shield starts. A full main inventory
lends an inactive weapon slot to the temporary carrier; the same weapon is restored
after the cast, before native weapon transfers. Backup guns use normal weapon switching.

Heat/Vortex, Fire Wall, Siphon, Laser Shot, Arc Wave, Cluster Missile and Pilot
Pulse Blade use dedicated augment weapon definitions based on native data,
models and callbacks. They use the native charge, attack or toss controller
without replacing a native offhand. The carrier guards
primary input, keeps native first-person shield effects and restores the exact
active primary and any displaced backup. Native kit weapon definitions retain
their original presentation settings. After the model arrives, the owning client
uses the native charge/fire controller with a separate input source. Switching
carriers cancels the previous source before starting the next one. Native damage
and cooldowns stay on the server. No new animation assets are created.
Tone, Ion and Monarch passed all eight borrowed controller checks, native damage
IDs and weapon/disembark restoration. Visible playback and combat remain player checks.

Borrowed attack copies keep their original damage source IDs, preserving native
hit callbacks and shield gain. A one-round carrier and a server guard prevent
extra casts; Pulse Blade fires only at the native toss event. Instant Tether,
Tripwire and Particle Wall retain their native effects without an added arm
gesture. Flight, Phase, Grapple, Cloak, Stim, Holo and Core changes retain their
existing native movement, effects and animations; passive augments add no new gesture.

Execution Cover creates native Electric Smoke after a successful execution.
Battery Thief applies one native battery directly and detects Monarch's native
battery benefit to avoid doubling it. Real Titan death spawns two friendly rocket
drones for 30 seconds; retry cleanup and round-end destruction do not spawn them.

Overdrive gives +50% core damage and -25% duration. Extended Operation gives
+50% duration and -25% damage. Encore offers one free second core at half duration,
or half damage for instant cores, without consuming saved charge or generating
another Encore. Duration changes affect native core timers. Core readiness is
sent to the client for 50% Emergency Activation and the free Encore.

The existing Tab rows scroll with Up/Down while the scoreboard is open. Added
skills use a shared text HUD with key labels and ready/active/cooldown states.
Native controls, damage, shield catch/refire, placement, weapon switching, Pilot
movement, custom Titans and lifecycle behavior still need player confirmation.

The reported Brute4 Barrage crash was traced to generic reload modifiers on its
temporary launcher. Number-key weapon binds also overlap borrowed ability input.
The [installed fix](FD-Barrage-Control-Workaround.md) excludes the launcher from
reload mods, filters core duration tags, cancels borrowed input on core start and
restores a borrowed backup slot on core end. Wheel/F1/F2/F3 select weapons; 1-9
and Shift+1-9 remain added-ability keys. F1 replaces the loadout shortcut.

Post-Barrage recovery explicitly enables, selects and deploys a remaining main
gun. Recovery releases Barrage's own pending offhand-disable count even when a
context action delays deployment. Native gun and ability use after core end are
now covered by the regression fixture, beyond the earlier inventory-only checks.
The Solo menu's feature-summary and credit sections are removed; their space
stays empty for the user's later content.
