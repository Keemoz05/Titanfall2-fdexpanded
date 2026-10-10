> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Design record. The root README describes the current installed behavior; older entries below may describe superseded or paused work.

# Frontier Defense roguelike plan

**Solo menu installed (2026-10-10):** Local.FDSolo 0.1.0 adds the direct native title-screen entry, all 12 FD maps with status and five difficulties. Start creates a fresh listen-server run without Northstar masterserver consent; retries keep live ownership. Exit/Postmatch return reopen selection; remembered choices remain separate from paused run saving. Open NorthstarLauncher.exe normally, then use the in-game menu. The default profile points to the existing FD setup; no shortcut is required. Pause → LAN address supports direct console joining with matching mods. Local.FDRoguelike 0.5.9 separates offline personal identities and shares the team defender roll. Framework command returns/single-sender delivery are repaired. All 60 initializations, repeated starts/return, retry preparation and normal Playing/custom Titan hotdrops on the two fixture maps passed; complete player gameplay and a second-human LAN join remain manual. See the [implementation report](../reports/fd-solo-menu-2026-10-10/README.md) and [menu plan](FD-Solo-Menu-Plan.md).

**Pilot Battery Raider installed (2026-10-10):** Local.FDRoguelike 0.5.6 adds the accepted 2× battery stealing animation speed, +2 carrying capacity and +100% battery-removal/rodeo-grenade damage. Shared passive pilot ownership is separate from Titan builds and the planned tactical-combo limit. Titanless can receive it; cards/shop/Tab show it. Same-session death/type changes/retry retain ownership; new sessions clear it. Schema 6 adds the pilot field; checkpoint I/O stays paused. See the [report](../reports/fd-pilot-rodeo-2026-10-10/README.md); player gameplay remains manual.

Updated: 2026-10-09 (Asia/Kuala_Lumpur). Defender randomization and player Archon/Brute4 integration are now authorized and installed; see the [selection report](../reports/fd-selection-2026-10-09/README.md). The user authorized the first playable milestone (steps 2–7), Monarch progression and the first augment/control batch. Friendly Titan patrols and elevated-target recovery were also authorized and installed in Local.FDNativeTitans 0.3.0. Gameplay success is pending the user's checks. Wider content remains planned.

Start with AGENTS.md (local evidence archive), then this file and [FD-Roguelike-TODO.md](FD-Roguelike-TODO.md). Details live in the [augment catalog](../../design/FD-Augment-Catalog.md), [approved layouts](../../design/FD-UI-Proposals.md) and [unit catalog](../../design/FD-Unit-Catalog.md). Keep these documents short; avoid repeating the full plan in each file.

**Augment batch 1 installed:** Local.FDRoguelike / Local.FDPowers **0.5.0**, schema **5**. Nine catalog IDs replace the starter pool. Lifetime Reserve, 80%/3s Gate, +50%/3s doomed-entry Thrusters, wider Flight/Afterburner and added Wall/Repair are coded. Flight/Wall use next-free saved keys, independent per-type session cooldowns and intact native kits. Retired saved augments are removed; retired cards/sale become cash without a new roll or reward reset. The [batch report](../reports/fd-augments-2026-10-09/README.md) supersedes older installed-version/pool descriptions below. Gameplay remains pending. Native Titan ability duplicates are allowed with independent add-on cooldowns: Tone can receive added Particle Wall while retaining its native Wall. Northstar remains excluded from Borrowed Flight; pilot duplicates remain allowed.

**Accepted Core test rules (not installed):** Core Reserve stores up to **25%** overflow before the four-Core milestone and adds no capacity above its **500%** cap. Emergency Activation starts at **50%** for duration cores, scaling duration with charge spent; instant/Monarch cores still require **100%**. Normal Monarch progression remains once per successful use.

Current milestone: Local.FDRoguelike 0.4.0 and Local.FDPowers 0.4.0 in R2NorthstarFDBots. Fifteen offered IDs include seven shared stat prototypes and the new Emergency Reserve, Shield Gate, Afterburner and Titanless rewards. Monarch progression and direct keys 1–9 are installed; gameplay checks remain pending. Exhausted/short eligible pools use 100-coin cash fallback. Paid augment testing price is 1. Titan ranks/builds remain separate per type; pilot ranks are shared. Homestead retains five waves; full 20-wave content comes later. User screenshots confirm the shop. Mandatory cards, acquisition animation and durable save recovery still need manual checks. See the [new test guide](../reports/fd-monarch-augments-2026-10-08/manual-test.md).

Augment/shop wording is shorter. Normal launch selects **Black Water Canal / Hard** on port 37016; it still has five waves. A different map/difficulty starts a fresh custom run; the earlier save is backed up. Category bonuses are +5% at 2 and +10% total at 4. Defense and Ion Mobility can now reach four. Wider augment content and 20 waves remain incomplete. Archon/Brute4 selection and saved seven-type defender randomization are now coded; gameplay checks remain pending.

**Augment design revision (2026-10-09, documentation only):** the [catalog](../../design/FD-Augment-Catalog.md) removes shared stat starter entries, Battery Shell and Execution Lottery; renames Firepower; adds Execution Cover/Backup Gun; and assigns each borrowed ability to its logical category. All borrowed abilities are add-ons on keys 1–9, with no native ability replacements. Installed code still follows the older pool and behavior until this revision is implemented.

**Implementation decisions (2026-10-09, not installed):** Reserve keeps its 10% health result. Active add-ons receive the next free key and use independent cooldowns; flight/shield/attack combinations are allowed where supported, with one held defensive shield at a time. Backup Gun is two distinct augments: Monarch XO-16 and Ronin Leadwall, each with normal ammo/reload and excluded where already carried or incompatible. Battery Thief applies the native benefit directly to the executing Titan. Use this catalog's compatible augments, not starter placeholders. Owned augments appear on the left of a live Tab overlay, with the scoreboard on the right; see FD-UI-Proposals.md.

## Confirmed run rules

| Area | Decision |
| --- | --- |
| Length and difficulty | Maximum 20 waves. Wave 15 becomes really hard; wave 20 should be borderline impossible. Exact pacing and difficulty settings will be expanded after harder-difficulty playtests. |
| Retries | Keep the normal three-retry FD system and its existing world restart flow. A retry does not clear roguelike augments, upgrade ranks, cash, curse, offers or progression. Do not grant another free reward or refresh the shop merely because a wave retries. |
| Free rewards | Before every wave, including 1 and 20: three random compatible augments, choose one. Use the approved three-card layout with visible category labels. Click anywhere on a card to claim it and close the overlay immediately. No separate confirmation button. Require a choice immediately: no Back/shop escape. Successful free/paid acquisition plays the selected augment’s native animated name/icon overlay; paid success closes the shop. |
| Ownership | Keep an independent augment build for each player Titan type within the run. Apply only the equipped type's build. A type with no stored build starts without augments; switching back restores its old build and category counts. No transfer between types and no NPC/Harvester effects. Titanless and the separately stored pilot tactical combo are explicit pilot exceptions. |
| Same-type replacement | Keep the current type's augment build for same-type replacement and resume. Switching types deactivates the old build without deleting it. Purchased Titan stat ranks are also stored separately per Titan type. Pilot ranks are separate and shared within the run. |
| New run | Only base-game upgrades/progression, including Aegis, carry into a new run. Custom augment builds, purchased stat points, Titanless state and Monarch's core progression/scaling are run-only. Keep records/unlock data; do not add custom permanent stat upgrades. |
| Categories | Defense, Mobility, Firepower and Core. One primary category per augment; count distinct active IDs. Milestones at 2/4 only. Ranks/stat purchases do not add counts. Natural effect combinations are welcome; no extra cross-category set bonuses. Installed simple testing bonuses remain separate from removed starter rewards. Luck, including bad luck, remains intended. |
| Added Titan abilities | Add-ons only, direct keys 1–9; assign the next free key on acquisition and retain assignments per type through replacement/retry/resume. No ability pages or native ability replacements. Native ability duplicates are allowed with independent add-on cooldowns; Borrowed Flight still excludes Northstar. Use independent cooldowns; held shields have limited active time. Supported flight/shield/attack combinations are allowed; one held defensive shield at a time, native attack restrictions retained. Installed key 1 currently controls Ion flight. No Titan ownership cap; handling more than nine added Titan active powers remains a future decision. |
| Pilot tactical combo | One combo per player per run, containing two added tacticals fixed to keys 4/5, plus the normal tactical on its native input: three active slots. Movement Demon = Stim/Grapple; Cloak/Phase Shift; Pulse Blade/Holo Pilot plus automatic Phase Embark. Native duplicates are allowed with independent cooldowns. Hide all pilot combo offers once one is owned; validate on the server. Show both added skills on the gameplay HUD and the combo in Tab inspection. Preserve separate pilot ownership across deaths/type switches/retry/resume; clear on a new run. Pilot/Titan key contexts remain separate. See the catalog. |
| Four-Core storage | At 4 distinct active Core augments, unlock storage up to 500% core charge, activatable from 100%. Duration cores spend all stored charge and multiply duration by spent charge / 100%; 500% gives 5× duration. Instant cores and Monarch spend 100% per activation, retaining the remainder and normal progression per use. Planned, not installed. Keep charge run-owned and per Titan type; Titanless restrictions still apply. |
| Owned augment inspection | Tab shows a live overlay: a horizontal icon/text list in the marked upper-left area over the background minimap, above the native map/wave header; scoreboard on the right. No fullscreen inspection menu. Reuse native scoreboard behavior, fonts/icons and existing category colors. See FD-UI-Proposals.md. |
| Reuse | Always use existing functionality where available. Three cards and the previously proposed shop layout are approved. The user approved a League-style overlay with colored accents and single-click cards on 2026-10-08. Reuse native fonts/icons and input handling. |
| Player Titans | Community Archon and Brute4 are the first new playable Titans, through existing TitanFramework selection. Raw campaign/cut player loadouts are deferred. This does not add community Titans to the NPC team. |
| Excluded content | Cloak drones, story Titan characters, named human characters and Pilotable Reaper are removed. Ordinary NPC Reapers remain possible later recruits. |

The retry rule preserves added roguelike state; it does not replace normal FD wave/world recovery. Cleanup during a retry or loading must not be mistaken for a real Titan death that clears persistent build state.

## Shop and upgrades

Retry recovery (0.5.7, 2026-10-10): the first player Titan in a retried wave starts at 100% of its restored maximum health and shields. Apply the refill once after retained build/rank/Monarch capacity restoration, whether piloted or an Auto-Titan. Ordinary purchases, stat refresh, embark/disembark and later damage do not trigger another refill.

Titan meter charges normally from wave 1 (local FD patch, 2026-10-10). No free starting Titan or charge-rate change; Titanless remains excluded.

Menu correction (2026-10-09, 0.5.4): reward cards wait for native loadout setup/dialogs to close. Back exits cards without a grant; periodic updates do not reopen the same dismissed wave/type. Opening Armory returns the pending cards, and the next wave remains blocked until a valid choice. This supersedes the earlier no-Back UI rule after the user's stuck-menu report.

The approved layout has three sections: **Armory**, **Upgrades**, and **Augments & curses**. Armory shows only **Open Armory**. Remove Free Reward and explanatory notices. Shop access stays active after the required card choice, including combat; buying is pilot-only. Purchases apply immediately. The curse-reroll action is the exception: intermission only.

Use existing FD cash/coins. There is no separate Ability Point wallet or per-wave point grant.

| Purchase | Rules |
| --- | --- |
| Stat upgrade point | Maximum 10 points per upgrade. Titan ability cooldown reduces baseline time by 5% per point, maximum 50%. Other stats/recharge rates gain 20% baseline per point. Final cost 400 coins per point; testing cost 1. This replaces the earlier 200-point-price proposal. |
| Current stats | Titan: reload, dash speed, maximum health/shield, ability cooldown and dash recharge. Pilot: reload and tactical recharge. Pilot health is replaced; old paid health ranks migrate to tactical ranks. |
| Random Titan augment | Testing price **1 coin**, confirmed by the user; final balance price remains later. Random compatible augment, separate from the free pre-wave reward. |
| Augment offer reroll | Testing cost 1 coin. Final reroll price remains a later balance detail. |
| Offer refresh | Use waves: simplest testing default is one refresh when entering each new wave's pre-wave phase, never on menu reopening or retry. |
| Reinforcement test | Start with a simple friendly grunt purchase in the Armory. Proposed minimum fixture: one rifle grunt, native spawn/AI, no custom orders or automatic replacement. Price/count tuning can follow the combat test. |

Pilot/dash recharge uses native rate controls; active Sword/Shift core recharge overrides remain native. Titan cooldown upgrades target ordnance/tactical/defensive recharge, excluding core charge and energy costs. The shop omits pilot-only buying text; the existing purchase restriction remains.

Testing arithmetic: apply points additively to the unmodified baseline: multiplier = 1 + 0.20 × points (10 points = 3× baseline). Speed improvements use rates; a 3× reload rate means one-third reload time, not a negative duration. Recalculate from baseline instead of multiplying already-upgraded values. Exact stacking with augments and Aegis needs verification.

## Curses

- One active curse, eligible at Medium and above; none on Easy.
- First curse at wave 5; scheduled random changes at 5/10/15/20.
- Applicable effects activate at each affected wave start.
- Shop curse reroll costs **200 coins**, chooses a random curse and is allowed **only between waves**. The upgrade/augment-reroll testing price does not override this price.
- A successful intermission change updates the displayed curse immediately; its gameplay effects start with the next wave. No paid changes during combat.
- Keep the same active curse and paid reroll state on retry. Simple testing default: pick a different eligible curse when alternatives exist; no special reroll limit beyond cash and intermission access.
- Do not offer a paid curse change before curses become eligible/active.

## Local saves and resume

**Paused for testing (2026-10-09):** Local.FDRoguelike 0.5.1 reads/writes no local checkpoint or bundled profile snapshot. Ignore existing files without deleting them. Start each new server session fresh; preserve live custom state through same-session retry/reconnect. No previous-wave restore, save notices or background checkpoint writer. The rules below remain the future persistence design and are inactive until saving is restored explicitly.

Save unfinished runs, each Titan type's augment build, purchased run upgrades, unlocks, records and local base-game XP/Aegis in a local file at **wave end**. Unfinished-run resume retains custom run power; a new run retains only base-game upgrades such as Aegis. Do not create custom permanent upgrades. No mid-combat snapshot is required. Local saving code is installed but full runtime durability/resume checks remain pending; online/masterserver persistence is separate.

Resume rules:

- Always resume an unfinished checkpoint automatically. No resume/new-run choice screen or fresh-run command. A new run begins after the previous run finishes or all retries are lost.

- Spawn a full-health pilot with no living player Titan. The player calls a Titan through normal Titanfall.
- Retain the saved equipped Titan type, all stored per-type augment builds, purchased upgrades and pilot/Titanless state. Apply the equipped type's build when the Titan arrives; switching back to another saved type restores that type's old build.
- Retain Harvester health. Simple checkpoint default: store its shield too.
- Retain wave position, remaining retries, cash, active curse, offers/reroll state, reward-grant markers, saved progression and generated outcomes/seed.
- Save Monarch core count, all owned core-upgrade IDs and scaling state. Restore them on the resumed same-type Titan; loading alone is not a real Titan death.
- Recreate the normal friendly team through existing spawn logic. Do not save AI positions/projectiles; the simple grunt fixture need not survive resume.

**Simplest purchase persistence:** one coherent wave-end checkpoint contains both cash and purchases. Apply purchases immediately in memory; save them with the next completed wave. Closing/crashing before then returns both cash and purchases to the previous checkpoint. Do not add per-purchase writes or mid-combat snapshots. The same rollback boundary covers rewards and other run state acquired after that save.

Use one local, versioned save system with run and profile fields. Preserve base-game XP/Aegis, records and unlock data; clear custom run builds/purchased ranks when a completed/defeated run is replaced. Use normal starting cash, retries and wave state for the new run. Save the next reward as pending at wave end and keep reward/offer outcomes stable where recorded; loading and retry must not accumulate duplicate grants.

Implementation guidance: use existing Safe I/O, one server writer, a stable local identity, JSON validation and a recoverable previous file. [Safe I/O documentation](https://docs.northstar.tf/Modding/reference/northstar/safeio/). A save call may write asynchronously; restart and interrupted-write checks are necessary before claiming reliable saving.

## Friendly team

**Replacement change (2026-10-09):** Local.FDNativeTitans 0.4.1 waits 60 seconds after each friendly Titan's destruction before requesting its next drop. Each slot has its own timer. Initial team drops and native retry setup remain immediate; cleanup clears timers and never spawns replacements. Detection adds up to 0.25 seconds, while occupied landing points and the normal drop animation may delay arrival further. Defender keeps its run type; attackers reroll when their replacement is requested.

Starting team remains one human, one Harvester defender and two native NPC Titan attackers; no AI pilots.

**Defender change installed (2026-10-09):** always randomize once from the normal seven default Titans: Ion, Scorch, Northstar, Ronin, Tone, Legion and Monarch. Community Titans are excluded. No optional Ion-only mode and **no reroll after death**: replacements keep the rolled type. Save that roll for resumed runs. Reuse attacker spawn/drop/clear-point/replacement logic while preserving the defender's guard/return role.

Local.FDNativeTitans 0.4.0 waits for run loading, then spawns the stored native type through the shared team helper. Old Ion placeholders migrate to one new roll. Attackers independently reroll among the existing six-type pool on replacement, excluding Monarch. The new defender rule does not change attacker rerolls. Native Monarch creation has evidence; its defender combat needs testing.

**Friendly AI update authorized and installed (2026-10-08):** Local.FDNativeTitans 0.3.0 adds useful quiet movement and recovery from elevated-target wall-sticking, while retaining native NPC combat. Gameplay confirmation remains pending. Current behavior:

- Attackers use separate approach lanes on Black Water Canal and Homestead. Between waves, reposition to the first interception point and continue a short patrol nearby. Checkpoints are clamped to Titan navigation and must be reachable; short pauses last three seconds.
- Defender uses short rounds within 300 units of its existing home point. Keep its 600 fight radius and 900 return threshold; native combat interrupts patrol. The saved seven-type roll now uses this same guard role.
- Combat takes priority over patrol. A missing ground movement target alone does not mean quiet: a native combat target, including an air drone, must prevent patrol orders from pulling the Titan away from fighting. Resume the role's patrol after combat ends.
- Rooftop/Mortar Spectre targets use reachable firing positions with a clear shot and a conservative upward aiming angle. Search stand-off points around the target instead of using its feet as the destination. Six seconds without movement progress while lacking a shot, or an obstructed arrived firing point, defers that target for 20 seconds and tries a short lateral recovery. A visible usable deferred native target becomes eligible early.
- Skip blocked/occupied patrol destinations and hold safely if none is available. Destination checks avoid nearby players, Titans, reserved drop points and the known shops. Reuse native navigation/assault orders. Other maps have a local patrol fallback; full traversal and dynamic obstruction behavior remain unverified.

Manual checks: quiet movement during wave gaps and intermission, separate attacker coverage, defender staying near the Harvester, prompt return to combat (ground and air threats), and recovery from blocked patrol paths. No exact patrol position needs saving; rebuild patrol state when allies respawn/resume.

The user reported attackers firing/walking into walls below high-ground Mortar Spectres. This issue remains open for gameplay confirmation after the code change. Evidence and manual checks: [AI report](../reports/fd-ai-2026-10-08/README.md).

## Monarch and selected new augments

**Monarch progression is coded.** Start with normal health/shield. Successful core uses 1–3 keep the normal selected native upgrades. Uses 4–10 each add an unowned native upgrade from any tier and +10% baseline health, shield, reload rate and dash speed, plus native movement boost. All nine native IDs, including already-present/Aegis upgrades, are tracked without duplicates. After the pool is exhausted, grant stats only. Stop progression at 10.

Each progression step heals 8% maximum health, capped at full, and refills shields. Later core uses still refill shields but add no heal or progression. Earning charge and restoring stats do not heal; Superior Chassis changes capacity before the explicit 8% heal. Real Titan death clears core upgrades/scaling. Retry/load cleanup preserves them. Wave-end saves migrate to schema 4. Purchased ranks and per-type augment builds stay separate. Native movement timing, real death/retry and durable resume need user checks.

**Battery Thief:** selected augment. Reuse Monarch's native battery-stealing behavior where practical. Source anchors: `PAS_VANGUARD_COREMETER`, `execution_vanguard_kit`, `melee/_melee_synced_titan.gnut` and `datatable/titan_executions.csv`. Apply the native battery benefit directly to the executing Titan, once per successful execution; no collectible battery drop. Matching Monarch's animation is optional; keep the chassis's normal execution if incompatible. Verify battery handling and duplicate prevention before offering it.

**Installed older augment batch:** Emergency Reserve currently prevents one lethal hit per wave/type and leaves 10% health; Shield Gate currently gives 30% damage reduction for three seconds after shield break and requires full recharge to rearm; Afterburner currently preserves native dash bursts during Ion flight and requires Borrowed Flight. These installed rules are superseded in design by the following pending changes.

**Selected adjustments (2026-10-09):** Emergency Reserve activates before doomed state, once per actual Titan lifetime, retaining the confirmed 10% health result; retry/load cleanup does not rearm a surviving lifetime. Shield Gate becomes 80% damage reduction for 3 seconds with a UI animation visible while active; full recharge still rearms it. Execution Cover leaves native Electric Smoke at the execution spot after successful completion. Borrowed Flight (Northstar VTOL Hover) and Afterburner become available to any Titan except Northstar, with compatibility checks including community Titans; Afterburner still requires Flight. Emergency Thrusters triggers a short movement-speed burst when entering doomed state. Two distinct Backup Gun augments add Monarch XO-16 or Ronin Leadwall with normal switching/ammo/reload, only where compatible and not already carried. Defense/Mobility/Firepower borrowed-ability lists are in the catalog; no Gun Shield-to-Wall replacement remains selected.

The four-Core milestone uses the confirmed spending rules above: duration cores spend everything for proportional duration; instant/upgrade cores spend 100% and retain the remainder. Monarch progression advances normally per use. Core Reserve carryover and Emergency Activation still need compatible rules.

**Titanless pilot is coded:** eject/self-destruct the existing Titan, block calls and set Titan/core earning to **0×**. Pilot gains double baseline health, native Amped Weapons, +50% reload rate and 2× tactical recharge. Hard/Master/Insane refill reserve ammo only; reloads remain normal. Keep state through retry/save/resume, suppress Titan augment offers and disable Titan stat purchases. Stored Titan builds/ranks remain inactive. Back to Basics was removed at the user's request. All new gameplay effects still need user checks.

Details and category assignments are in FD-Augment-Catalog.md.

## Deferred work

- Side Objectives: one random selection on waves **2, 4, 6, ...**, **30 seconds after the wave starts**. Implement/expand later. Retry must not create extra objective picks. Duration, tasks and payouts can be settled then.
- Wave pacing/spawn settings and detailed difficulty scaling: expand after the user plays harder difficulties.
- Custom music radio remains requested but deferred; off behavior and playlist controls remain open.
- Extra maps, broader shop recruits and raw cut-Titan reconstruction remain later work.

## Remaining small decisions

- Final random-augment balance price; testing price is settled at 1 coin.
- Wider augment balance/eligibility and functional Battery Thief compatibility; animation matching is optional. Monarch/Titanless test values above remain settled.
- Four-Core/Core Reserve/Emergency Activation test interactions are settled above; implementation and gameplay checks remain pending.
- Controls for more than nine added Titan active powers, once enough powers exist; direct keys 1–9 are settled. Pilot combos separately use fixed keys 4/5 with a one-combo limit.
- Test cooldown values for added pilot tacticals and safe overlap/cancellation of duplicate native skills. Duplicate eligibility, independent cooldowns, keys 4/5 and the three selected combos are settled.
- Any detailed resume behavior not covered above; keep run-owned power separate from base-game progression and avoid expanding the first test scope.
- Grunt purchase price/count and cleanup; initial proposal is a single simple rifle grunt.

The agent can propose small test defaults for these details. Do not reopen settled timing, ownership, prices, retry or UI choices.

## Current evidence and source map

Earlier user-confirmed gameplay: Local.FDNativeTitans 0.2.0 team combat and Local.FDPowers 0.2.1 Legion/Ion effects. Current Local.FDPowers 0.4.0 follows Local.FDRoguelike 0.4.0 ownership. Use the [Monarch/augment report](../reports/fd-monarch-augments-2026-10-08/README.md) and its manual guide, then the earlier milestone card/shop/save checks. Installed code and isolated fixtures do not prove gameplay success.

Archon 1.7.1 + Brute4 1.8.15 + TitanFramework 2.4.5 are installed in the active profile. The initial FD Titan screen opens the existing **Modded Loadouts** submenu; named Archon/Brute4 kits are seeded without replacing existing kits. Custom builds/ranks are separate from Ion/Northstar; wave-end saves include the selected kit, and resume restores it on the server/client. Native selection clears custom ownership. Native spawn/stat refresh preserves custom weapons. Explicit model/native checks and native UI startup passed. Player controls, cores, combat and FD/Aegis behavior remain unverified. See the [expansion report](../reports/fd-expansion-2026-10-07/README.md) and power test guide (local evidence archive).

Relevant paths in the active profile:

- `Local.FDRoguelike/mod/scripts/vscripts/fd_rl_server.nut`, `fd_rl_shared.nut`, `fd_rl_progression.nut`, `fd_rl_client.nut` and `ui/fd_rl_menu.nut`: milestone ownership, persistence, menu state and controls.
- `Local.FDPowers/mod/scripts/vscripts/fd_powers.nut`: existing effects follow equipped run ownership.
- `Northstar.Custom/mod/scripts/vscripts/gamemodes/_gamemode_fd.nut`: active higher-priority wave/retry loop.
- `Northstar.Custom/mod/scripts/vscripts/mp/spawn_wave.gnut`: wave events and pacing.
- `Northstar.CustomServers/mod/scripts/vscripts/mp/levels/mp_homestead_fd.nut`: map routes/templates.
- `Northstar.Custom/mod/scripts/vscripts/burnmeter/sh_boost_store.gnut` and `Northstar.CustomServers/mod/scripts/datatable/burn_meter_store.csv`: shop.
- `Northstar.Custom/mod/scripts/vscripts/gamemodes/cl_gamemode_fd.nut`: HUD/music.
- Native `weapons/mp_titancore_upgrade.nut`: Monarch tier effects; extracted source in `.fd-preparation/staging/power-originals/scripts/vscripts`.

Original technical research and superseded proposals are preserved in the earlier plan (local evidence archive). Historical text is not current direction.
