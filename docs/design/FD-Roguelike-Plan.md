# Current run plan

Updated 2026-10-10. [README](../../README.md) describes installed behavior;
[remaining work](FD-Roguelike-TODO.md) separates future work and manual checks.
Older implementation history is [preserved separately](../history/design/FD-Roguelike-Plan.md).

## Run lifecycle

- In-game Solo menu: 12 installed FD maps, five difficulties and remembered selection.
- New Start creates a fresh listen-server run. Normal three retries retain current
  cash, purchases, augment ownership, reward markers and team defender roll.
- Free three-card reward before each new wave. Retry does not refresh the offer
  or grant it again. Back may dismiss the cards; Armory reopens them, and the wave
  still waits for a valid choice.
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
- Use the selected [augment catalog](FD-Augment-Catalog.md), not retired starter
  placeholders. Four categories, distinct IDs, milestones at 2/4, current test
  bonuses +5%/+10% total; no extra cross-category set bonuses.
- Added Titan powers retain native abilities, get the next free key 1–9 and have
  independent per-type cooldowns. Supported duplicates are allowed. One held
  defensive shield at a time. Flight excludes Northstar.
- Titan augments have no ownership cap. The planned pilot active-skill combos have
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
- Planned four-Core milestone: up to 500% charge, activation from 100%. Duration
  cores spend all charge for proportional duration; instant/Monarch spend 100%
  and retain the remainder. Core Reserve stores 25% overflow before the milestone,
  nothing above 500%. Emergency Activation starts at 50% for duration cores only.

## Scope and presentation

Follow the [approved UI proposals](FD-UI-Proposals.md) and [unit catalog](FD-Unit-Catalog.md).
Reuse native fonts/icons/menus. Keep the present shop until another layout is approved.
Grunt reinforcement comes first; Side Objectives/pacing expansion come after playtests.
Radio, cloak drones, story/named characters and Pilotable Reaper remain excluded/deferred.
No custom permanent upgrades. Wider features require implementation and gameplay checks.
