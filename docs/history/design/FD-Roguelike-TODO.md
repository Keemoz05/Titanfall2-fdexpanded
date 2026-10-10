> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Design record. The root README describes the current installed behavior; older entries below may describe superseded or paused work.

# Frontier Defense roguelike To-Do

- [x] Reduce redundant augment picker redraws during hover/unchanged updates; native input stability and immediate-close checks passed in 0.5.8.
- [ ] User confirms one-click augment selection after restarting game/server; the reported physical missed click was not reproduced by automated handlers.

## Solo menu: installed (2026-10-10)

- [x] Native title entry, all 12 maps/five difficulties, independent archived choices and no masterserver consent for Start. All 60 listen initializations passed.
- [x] Fresh new-run Start, duplicate/invalid-port/cancel guards, production retry preparation retention, three-start lifecycle and host exit/Postmatch return.
- [x] Actual custom kit transfer and Archon/Brute4 hotdrops; normal Playing with living pilot/Harvester and three friendly NPC Titans on Homestead Easy/BWC Hard. Framework empty/pending/duplicate command handling repaired.
- [x] Native offline identity/reconnect-slot allocation and shared defender checks; normal bare NorthstarLauncher.exe launch through the FD profile alias/plugins disabled (verified); optional shortcut launch; pause-menu LAN address. Launch preflight rejects a busy dual-stack port, allows a free-port retry and reuses an existing FD game; actual default UDP binding at 37016 passed.
- [ ] Player checks: mouse/controller fit, full combat, real lost-wave retry, victory/final defeat, remembered choices after normal close and second-PC LAN join/reconnect/host leave with independent ownership. See [implementation report and test guide](../reports/fd-solo-menu-2026-10-10/README.md).

- [x] Add passive pilot Battery Raider: accepted 2× battery stealing speed, +2 capacity and +100% battery-removal/rodeo-grenade damage. Shared ownership, Titanless eligibility, stale-offer handling and cards/shop/Tab; Local.FDRoguelike 0.5.6, schema 6. Checkpoints remain paused.
- [ ] User gameplay check: half-length battery steal, carry three batteries, double removal/grenade damage, ownership after death/Titan changes/retry, ordinary animation speed after interruptions and normal inventory use/drops. See the [test guide](../reports/fd-pilot-rodeo-2026-10-10/manual-test.md).

Updated: 2026-10-09 (Asia/Kuala_Lumpur). Defender and playable community Titan integration are installed in Local.FDRoguelike / Local.FDNativeTitans 0.4.0. First playable steps 2–7, Monarch and the first augment/control batch are coded in Local.FDRoguelike 0.3.0 and Local.FDPowers 0.4.0. The [plan](FD-Roguelike-Plan.md) holds settled rules. Checked code items do not mean gameplay is confirmed.

Native UI update (2026-10-09): Local.FDRoguelike 0.5.3 retains the equipped-build Tab strip and fixes readability, Titan hover, row labels, body overlap and placeholder icons in the full marked upper-left area. Local TitanFramework extends the normal selection/edit/initial FD controls with Archon/Brute4 and Aegis descriptions/placeholders. Current shop stays unchanged. Visual fit, controller navigation and real selection/combat need gameplay checks. Pilot combo display and live cooldown indicators remain future work.

## Selected augment revision: pending implementation (2026-10-09)

Labels/Aegis fix 0.5.5 (2026-10-10): player-independent native row labels, wrapped Aegis hover text clear of the footer, stale-description clearing and 1920x1080 configuration. User must confirm visible row names and complete text; see the [report](../reports/fd-label-aegis-2026-10-10/README.md).

Menu input fix 0.5.4: defer rewards during native setup, standalone cards with Back/dismissal/reopen, hidden rename and removed delete actions, Titan names in place of Wraith aliases, exclusive actual editor bodies. User must confirm clicking cards and leaving menus in game; see the [menu input report](../reports/fd-menu-input-fix-2026-10-09/README.md).

Batch 1 is installed in Local.FDRoguelike / Local.FDPowers **0.5.0** (schema **5**). Checked revision items below mean code is installed; gameplay still needs the [batch test guide](../reports/fd-augments-2026-10-09/manual-test.md).

The [catalog](../../design/FD-Augment-Catalog.md) and [plan](FD-Roguelike-Plan.md) now record the revised design. This documentation update does not change installed gameplay; checked items below describe the older installed behavior.

- [x] Use implemented compatible catalog entries for rewards; remove retired stat starter rewards from runtime offers/effects and saved IDs while preserving valid builds, ranks and reward markers. Retired cards/sale become cash in place, without new rolls. Rename the category to Firepower throughout runtime/UI/save handling.
- [x] Change Emergency Reserve to intercept entry into doomed state, once per actual Titan lifetime; preserve consumed state through retry/load cleanup and type switching. Keep the 10% health result. Real soul death rearms; duplicate old lifetime callbacks are rejected.
- [x] Change Shield Gate to 80% damage reduction for 3 seconds. Add a separate native FD shield HUD animation for the active window; keep full-shield recharge rearming. Animation appearance remains manual.
- [ ] Add Execution Cover: native Electric Smoke at the spot of a successfully completed execution.
- [x] Expand Borrowed Flight/VTOL Hover and Afterburner to all Titans except Northstar, including custom identities; retain the Flight prerequisite and normal dash costs. Flight movement/community controls remain manual.
- [x] Trigger Emergency Thrusters on entering doomed state: +50% movement speed for 3 seconds, as confirmed. Reserve preventing doom does not trigger it.
- [ ] Add two separate Backup Gun augments: Monarch XO-16 and Ronin Leadwall. Retain the original primary, normal weapon switching and normal ammo/reload; exclude incompatible/already-carried weapons. Check coexistence of both augments.
- [x] Convert Particle Wall to a key-1–9 add-on that retains Gun Shield/native kit; extend Field Repair to the add-on. Native 6-second wall / independent 10-second cooldown test values. Tone may own the added copy alongside its native Wall. No ability replacements.
- [ ] Add the catalog's borrowed abilities in their logical categories: Mobility (Phase Dash/VTOL Hover), Firepower (Arc Wave/Fire Wall/Laser Shot/Cluster Missile/Tripwire), Defense (Energy Siphon/Heat Shield/Vortex Shield/Particle Wall/Tether Trap).
- [x] Assign implemented Flight/Wall powers the next free key 1–9; validate/save assignments per type. Preserve independent per-type session cooldowns through type switching/retry. Flight/Wall coexist without replacing native abilities.
- [ ] Extend saved-key/cooldown dispatch to the remaining add-ons; limited held-shield times, one held defensive shield at a time and native attack restrictions. Verify player flight/shield/attack combinations.
- [ ] Implement Battery Thief by applying the native battery benefit directly to the executing Titan, once per completed execution; no collectible battery drop. Use normal chassis execution if Monarch's animation is incompatible.
- [ ] At 4 active Core augments, unlock up to 500% stored charge, activatable from 100%. Duration cores spend all stored charge for proportional duration (500% = 5×); instant/Monarch cores spend 100% and keep the remainder. Preserve normal Monarch progression per use and per-type run state. Accepted test interactions: Core Reserve stores 25% overflow before the milestone, no added capacity above 500%; Emergency Activation starts at 50% for duration cores, instant/Monarch still require 100%.
- [x] Add the native equipped-augment Tab strip in the full marked upper-left area, over the background minimap and above the map/wave bar. Show icons, short effects and assigned keys; use native open/close callbacks. Real fit/visibility remains manual; live cooldown indicators and pilot combos remain future work. See FD-UI-Proposals.md.
- [ ] Add three pilot combo augments: Movement Demon (4 Stim / 5 Grapple), Cloak + Phase Shift (4 Cloak / 5 Phase Shift), Pulse Blade + Holo Pilot + automatic Phase Embark (4 Pulse Blade / 5 Holo Pilot). Keep the normal tactical: three active slots total.
- [ ] Enforce one pilot active-skill combo per run; hide all combo offers after acquisition in free/paid/reroll paths and reject stale second claims. Store pilot ownership separately, preserve through death/Titan switching/retry/resume, and clear on a new run. Keep combos eligible for Titanless without enabling Titan rewards.
- [ ] Allow a combo skill matching the normal tactical, with independent cooldowns. Reuse native tactical/Phase Embark behavior; check duplicate-effect cancellation, Grapple input/release, Phase Shift restrictions and embark/eject cleanup. Fixed pilot keys 4/5 must not trigger Titan powers or unwanted weapon actions.
- [ ] Add two pilot HUD ability icons with keys 4/5 and ready/active/cooldown states; include the combo/automatic perk in Tab inspection. Check native plus two added tacticals, pilot death/resume, Titan transitions and Titanless. Do not add a fourth active slot for Phase Embark.

Battery Shell and Execution Lottery are removed from the selected catalog. The shared starter entries are also removed; no other brainstorm ideas were automatically selected.

## Current milestone: code installed

- [x] Preserve the actual retry flag and refill the first retry Titan to full restored health/shields once; Local.FDRoguelike 0.5.7. All nine types passed native entity checks on Black Water Canal Hard.
- [ ] User checks a damaged Titan after retry: full upgraded health/shields, retained augments/Monarch progression, and no repeated healing after taking new damage or embarking/disembarking.

- [x] Enable normal Titan meter charging from wave 1, including respawns; native server compilation passed (2026-10-10).
- [ ] User checks wave-1 kill/passive meter gain, respawn gain and normal Titan call at full charge.

**Testing override (2026-10-09):** Local.FDRoguelike 0.5.1 disables local checkpoint saving/loading and previous-wave resume. Same-session retry/reconnect keeps live state. All durable-save/restart checks below are deferred; checked save code describes the inactive future path. Local.FDNativeTitans 0.4.1 adds separate 60-second replacement timers, with immediate initial/retry drops. See the [current report](../reports/fd-testing-ui-2026-10-09/README.md).

- [x] Disable all local checkpoint reads/writes, recovery and wave restore during testing; ignore old files without deleting them.
- [x] Add independent one-minute friendly Titan replacement delays and countdown diagnostics; preserve clear-point/drop logic.
- [ ] User checks fresh wave-1 server start with an old save, retry retention and actual one-minute replacements.
- [x] Extend existing Titan menus with direct Archon/Brute4 choices and Aegis explanations/placeholders; add the native Tab strip. Keep the current shop layout; further native Armory styling is deferred and flexible.

- [x] Store augment builds and purchased Titan ranks separately per type; keep pilot ranks separate within the run.
- [x] Add stable per-wave offers/claim markers and retain current custom state/cash through native retry cleanup.
- [x] Add three-card selection before each new wave; filter the 15-ID pool by type, prerequisites and ownership; whole-card single-click claim/close. Use cash for missing cards (100-coin test default).
- [x] Connect Borrowed Flight, Particle Wall and its separate Field Repair; add Second Wind on actual core use. Key 1 and text cooldown support owned Ion flight.
- [x] Add category counts and +5% at 2 / +10% total at 4. Defense and Ion Mobility now reach four; usable Firepower/Core sets still need more content.
- [x] Add the three-section shop, pilot-only custom purchases and immediate stat changes. Titan: reload/dash speed/health/shield/ability cooldown/dash recharge. Pilot: reload/tactical recharge. Cap 10; Titan ability cooldown caps at -50%, other rates/stats gain +20% baseline per rank. Pilot-only buying text removed.
- [x] Set test stat points, paid augments and offer rerolls to 1 coin; preserve offers on reopening/retry. Final stat-point price is 400; final augment/reroll balance remains later.
- [x] Add three simple curses, one on Medium+, scheduled at 5/10/15/20. Reroll costs 200 between waves; pending effects activate at wave start.
- [x] Add versioned wave-end run/profile saves, coherent cash/purchases, validation and previous-file recovery code.
- [x] Automatically resume unfinished runs without a choice screen; restore saved loadout/Harvester/retries, full-health pilot/no-Titan resume, normal Titanfall build restoration and fresh-run custom resets.
- [x] Capture available local base-game XP/Aegis/unlocks/records. Final defeat finishes the durable run without saving purchases from its failed wave.

The defender now rolls once from seven native Titans and stores that roll for replacement/retry/resume. Monarch and Titanless now use their saved fields. Homestead still uses its native five waves; the full 20-wave schedule is not coded. The combined launcher selects Black Water Canal Hard (also five waves). Its new map/difficulty starts a fresh custom run; the prior save was backed up.

Latest batch: [Monarch/augments report](../reports/fd-monarch-augments-2026-10-08/README.md). Wider named content remains absent. Archon/Brute4 are now installed through TitanFramework; initial selection now uses the normal nine-button Titan row. Ability pages were rejected by the user; use direct keys 1–9. Existing victory/failure and path-failure cleanup code does not establish a validated 20-wave run.

- [x] Add transparent League-style card overlay resources, colored buttons/text and native icons.
- [x] Shorten UI text; rename normal shop to Armory with only Open Armory; remove Free Reward and card-to-shop shortcuts.
- [x] Further simplify augment/shop/curse wording; shorten displayed Firepower label. Keep the existing effects, layout and purchase rules.
- [x] Require a card choice; block Back/shop, restore dismissed pending cards and guard duplicate/stale claims.
- [x] Play the native FD item acquisition animation for successful free/paid grants; paid success closes the shop. Failed purchases and ordinary state updates do not trigger it.
- [x] Preserve damaged health/shields during stat refresh. Monarch progression steps explicitly heal 8% maximum health and refill shields; charge/restore does not heal. Beyond step 10, only native shield refill remains.
- [x] Migrate older checkpoints to schema 4; retain pilot tactical ranks, Monarch state and Emergency Reserve consumption.

## Monarch and first augment batch: code installed

- [x] Count successful Monarch core uses once; preserve first three selected native upgrades; normal starting health/shield.
- [x] Uses 4–10 grant random unowned native upgrades plus +10% baseline stats per step. Track nine IDs, combine compatible mods, use stats-only fallback and cap at 10.
- [x] Reset Monarch on real soul death; preserve on retry/load cleanup and save/restore owned upgrades/scaling.
- [x] Add Emergency Reserve, Shield Gate, Afterburner and Titanless. Back to Basics removed.
- [x] Titanless: eject/self-destruct, block calls/earning, double pilot health/tactical recharge, native Amped Weapons and +50% reload. Hard+ gives unlimited reserves with normal reloads.
- [x] Register direct keys 1–9, no pages. Flight uses 1 with text cooldown; other slots reserved. The installed Wall still uses a native slot; conversion to an add-on is pending above.
- [ ] User checks Monarch uses 3/4/9/10, 8% heal, duplicate prevention, real death, retry and durable resume.
- [ ] User checks Reserve/Gate damage effects, Afterburner dash charges, Titanless death/ejection/embark/ammo/cooldowns, Aegis and conflicting effects. See the new manual guide.

## Verification completed

- [x] Server/model checks: stable offers/retries, per-type ownership/ranks, prerequisites, duplicate rejection, schema and independent checkpoint copies.
- [x] Native stat/weapon fixtures: reload ranks, damaged health/shield preservation, maximum Titan cooldown rank/removal and Legion Power Shot data.
- [x] Typed menu/client logic with UI stubs: single-click card claim/close, duplicate-click guard, cooldown purchase routes, affordability/buying restrictions and chunked state delivery. User screenshots confirm the transparent colored shop; mandatory cards and acquisition animation still need visual checking.

Evidence: [milestone report](../reports/fd-milestone-2026-10-08/README.md), `armory-acquisition02-startup.log` and its status file; [Armory/acquisition report](../reports/fd-milestone-2026-10-08/armory-acquisition-update.md). The isolated client failed during Northstar hook setup before UI compilation. Safe I/O wrote test JSON files, but the empty-server load callback timed out. Save recovery has not passed.

## Defender and player Titans: installed 2026-10-09

- [x] Pass explicit model/native checks on Homestead Easy and Black Water Canal Hard: seven defender outcomes/retention, schemas 1–3 migration, full custom checkpoint round trips, server kit validation, native weapons, three cooldown slots and production rank application.
- [x] Compile and initialize native UI at the main menu with all three community packages.
- [ ] User checks initial **Modded Loadouts → Archon / Brute4**, selection back to native Titans, embark/inputs/cores/HUD, Aegis, death and replacement. The earlier startup +connect attempt failed; the native UI update now passes an isolated local CLIENT-map fixture. Real selection/combat remains manual.
- [ ] User checks defender guard/return, same type after death/retry and wave-end restart/resume; check custom builds and selected kits survive the same checkpoint.

See the [selection report](../reports/fd-selection-2026-10-09/README.md) and [short guide](../reports/fd-selection-2026-10-09/manual-test.md).

## Next: user gameplay checks

Start with the short Homestead Easy [milestone test guide](../reports/fd-milestone-2026-10-08/manual-test.md); restart both server and game to load current code.

- [ ] Check mandatory cards/Back blocking, single-click claim and one acquisition animation for free picks and paid purchases. Check no duplicate animation/reward on retry or updates.
- [ ] Check pilot-only buying, prices/cap, immediate changes, normal native purchases, readiness and turret repair.
- [ ] Check pilot tactical/Titan ability/dash recharge timing, maximum reductions, and Monarch damaged health/shields when earning versus using a core.
- [ ] Check flight, separate Wall/Repair and Second Wind; test death, ejection, embark/disembark, replacement and type switching away/back.
- [ ] Check a verified wave-end checkpoint, restart/resume, full-health pilot/no Titan, saved Harvester/loadout/retries/cash and all per-type builds/ranks.
- [ ] Check closing before the next wave end rolls cash/purchases back together; check corrupt/interrupted main saves and previous-file recovery.
- [ ] Check victory/total defeat finish the run and the next match starts empty custom builds while retaining local XP/Aegis/unlocks/records. No unfinished-run choice screen.
- [ ] Check real native retries retain purchases/cash/curse/offers. Confirm Aegis stacking and interrupted reloads; reload milestone timings currently remain native.
- [ ] On Medium+, check wave-5 curse display, wave-start activation, 200-coin intermission reroll and retry retention.

## Friendly AI issues (reported 2026-10-08)

- [ ] Friendly attackers get stuck firing and walking into walls below Mortar Spectres on higher ground. Reachable firing positions and blocked-target recovery are coded in Local.FDNativeTitans 0.3.0; keep open until the user confirms the result in play.

## Friendly AI: code installed (2026-10-08)

- [x] Add separate attacker patrol lanes on Black Water Canal/Homestead and short defender rounds within its home radius. Intermissions use short patrols near interception points; native combat interrupts quiet movement.
- [x] Add Titan-reachable approach/firing points, wall/aim-angle checks, six-second no-progress recovery and temporary 20-second blocked-target deferral. Add movement diagnostics to `cmd fd_titan_status`.
- [x] Pass 26 isolated native/decision checks per map on Black Water Canal/Homestead. All six candidate checkpoints per map were reachable from the fixture; actual rooftop combat, air sensing and full traversal remain manual.
- [ ] User checks rooftop Mortar Spectres, ground/air combat priority, both attacker routes, defender patrol/return, intermissions, death/replacement and real retry cleanup. See the [AI test guide](../reports/fd-ai-2026-10-08/manual-test.md).

## Later implementation

- [ ] Add the full 20-wave schedule, wave-15/20 difficulty, ending/stuck-enemy handling and pacing after harder-difficulty tests.
- [ ] Add one friendly rifle grunt purchase first; choose price/count and check combat/cleanup before more recruits.
- [x] Roll the defender once among seven native types; retain its type after death/retry and checkpoint resume. Preserve guard behavior and six-type attacker rerolls.
- [ ] Implement remaining selected augments in small groups, following the revision above. Battery Thief needs functional execution/battery checks; animation matching is optional. The [catalog](../../design/FD-Augment-Catalog.md) lists selected effects and installed/revised status.
- [ ] Add more powers without an ownership cap; direct keys 1–9 and cooldown icons/text. Decide overflow only when more than nine added active powers exist; no pages in the current user-approved controls.
- [x] Install player Archon/Brute4 through TitanFramework; seed named kits for initial FD Modded Loadouts selection. Add separate builds/ranks, custom-weapon stat modifiers and schema-4 selected-kit checkpoints. Keep both outside NPC randomization.
- [ ] Add Side Objectives on even waves, 30 seconds after start, without duplicate retry picks; details remain later.
- [ ] Expand other recruits, maps, cut-loadout research and deferred radio.

No new design clarification is needed for the current milestone. The next evidence needed is the user's gameplay result.
