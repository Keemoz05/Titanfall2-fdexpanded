# Current run plan

Updated 2026-10-11. [README](../../README.md) describes installed behavior;
[remaining work](FD-Roguelike-TODO.md) separates future work and manual checks.
Older implementation history is [preserved separately](../history/design/FD-Roguelike-Plan.md).

## Run lifecycle

- In-game Solo menu: 12 installed FD maps, five difficulties and remembered selection.
  The main screen uses blue section labels, visible button backgrounds and a larger
  Start New Run button with initial focus. A four-line summary covers three friendly
  Titans, 33 augments, per-type builds and Armory upgrades, followed by Developed by
  Keemoz0. Development check text and the old Start/retry sentence are removed.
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

Heat/Vortex and Fire Wall use dedicated augment weapon definitions based on the
native data, models and callbacks. They present the native shield charge or Fire
Wall attack sequence without replacing a native offhand. The carrier blocks
primary input, keeps native first-person shield effects and restores the exact
active primary and any displaced backup. Native kit weapon definitions retain
their original presentation settings. After the model arrives, the owning client
uses the native charge/fire controller with a separate input source. Switching
carriers cancels the previous source before starting the next one. Native damage
and cooldowns stay on the server. No new animation assets are created.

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
