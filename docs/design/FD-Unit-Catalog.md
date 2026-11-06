# FD reinforcement candidates

Updated 2026-11-05. Archon/Brute4 direct player selection is installed; controls,
combat and Aegis effects need player checks. H opens Reinforcement Command. Three shared
Titans start in reserve. The host selects a chassis and Kit, then calls each one
to defend the Harvester. Repeated choices are allowed. Called slots replace
destroyed Titans after 30 seconds; retries restore their saved deployment state.
See the [current plan](FD-Roguelike-Plan.md) and [UI record](FD-UI-Proposals.md).

**Mortar Hunter Drones and Militia Support Squad are installed.** Other rows
remain later options. Cloak drones, named story recruits and Pilotable Reaper are
excluded; ordinary NPC Reapers remain candidates for later work.

Command provides the Infantry and Mortar Hunter purchases and
status/service details. Prices and physical Use repair/battery rules remain.
These unit cards are removed from Upgrades; use Command to buy them.
The four Titan Kits are Arc Field, Core Accelerator (+25% gain), Tether Layer
(20-second deployments, two active traps) and Reinforced Chassis (+25% health).
See the current plan for full starting values and verification limits.

## Shared infantry squad: 2026-11-04

Buy **Militia Support Squad** in Command for **1,500 run coins**, once for the
whole team. Eighteen riflemen, one shield engineer and one Titan technician
arrive between waves. Native zipline flights arrive in pairs when two routes
are available. A combat purchase queues its arrival. Riflemen have 500 HP and
support roles have 750 HP. Free upkeep heals survivors and replaces missing roles
once per genuinely new wave. Retries restore combat-start condition without
another upkeep grant. No role transfers, equipment recovery or player commands.

The squad autonomously defends near the Harvester with native grunt combat,
cover, paced frag grenades and existing Militia
dialogue hooks. Living deployed soldiers use green friendly minimap markers.
Every soldier carries a rifle and an Archer for Titans and Reapers.
The engineer has an automatic eight-second yellow dome with a 45-second cooldown.
The technician approaches friendly Titans below 60% health. A player must tap
Use to accept two-second battery health/shield service; successful service starts
a 60-second recharge. It gives no Core or undoom. A nearby friendly player accepts
for an unpiloted Titan. The ready technician has a native overhead battery icon.

Models use native Militia rifle grunts and a compatible engineer Pilot
appearance. See the [current rules](FD-Roguelike-Plan.md#fast-test-starts-and-militia-combat-changes-2026-11-04)
and [verification record](../verification/FD-Infantry.md) for test evidence.
Player checks cover visual markers, the dome color, all-map routes, full matches
and LAN play.

The [friendly AI repair](FD-Roguelike-Plan.md#friendly-combat-ai-2026-11-03)
adds anti-infantry aim/targeting, friendly weapon variants and repaired Archer
switching. Technician movement/fire now uses the owner-approved grunt model.
The three team Titans and personal Auto-Titan gain damage-based Core at 5x,
including infantry and Reapers. There are no paid army-training levels.

## Mortar Hunter Drone squad: 2026-10-18

See the [current specification](FD-Roguelike-Plan.md#next-work-hud-aegis-review-and-mortar-hunter-squad-2026-10-18)
and [checklist](../history/TODO-Before-Player-Report-2026-10-27.md#4-add-the-mortar-hunter-drone-squad).
Buy four rocket drones for 1,000 run coins in Command, one squad per player.
Prioritize Mortar Spectres, then Mortar Titans; otherwise return near the Harvester
and support nearby combat. Fly around roofs and shields to clear firing positions.
The squad target is 6-10 seconds per ordinary mortar Spectre squad after obtaining
a clear shot. Mortar Titans take longer. Native Homestead rooftop combat, shield
flanking and target changes pass; other maps and practical balance need players.

Each new wave restores four full-health drones, retaining living bodies. The
buyer can repair damaged/missing drones free with E near the Harvester, during
combat or between waves. Use player-owned Aegis credit and normal retry equipment
rules. Keep native icons/brief text and the existing three-Titan team/HUD rows.
Use a separate drone variant; existing Salvage Drones and enemy drones stay as-is.
Reaper rooftop traversal is not established, so it is not the first choice.

The earlier local asset inventory has 144 AI settings files, including bases/cosmetic/behavior
variants and excluded content—not 144 ready purchases. Props, targets and behavior
variants are not automatically useful units.

## Existing unit options

"Creation passed" means a representative friendly team-3 NPC was alive after spawn in an empty Homestead FD server. It does not establish movement, combat, ability use, shop buying, safety of repeated purchases or long-term cleanup. Infantry fixtures received a rifle after spawn; their weapons are undecided.

| Family | Possible shop options using existing content | Evidence / remaining work |
| --- | --- | --- |
| Grunts | Shared 20-person Militia Support Squad is installed. | See the squad verification record for deployment, combat and player checks. |
| Special soldiers | Shield Captain; shield/rocket-drone summoners; sidearm/training variants. | Shield Captain and a drone summoner created. Shield use, drone summoning and special variants are not confirmed. |
| Spectres | Rifle/anti-Titan robot squad; mortar Spectres. | Standard and mortar settings created. Proper mortar behavior and loadout need checks. |
| Stalkers | Standard/FD Stalkers, crawling Stalkers, zombie and mossy variants. | FD, crawling FD and zombie representatives created. Other variants and weapons are untested. |
| Reapers | Standard/FD Reaper; burnmeter, calmer and Attrition behavior variants. | FD Reaper created armed. This is an NPC unit, separate from the pilotable mod. |
| Ticks | Friendly explosive Tick; throwable/FD variants. | FD Tick created. Targeting, deployment and detonation untested. |
| Combat drones | Plasma and rocket drones, including fast/FD variants; beam drone. | Plasma FD and rocket representatives created armed. Beam and fast variants remain untested. |
| Support drones | Shield drone, worker drone/fast worker. | Shields and useful worker functions remain untested or require added behavior. |
| NPC pilots | Elite pilot, assassin/CQB/sniper variants and the S2S variant. | Elite pilot created. Native NPC pilots use NPC entities, separate from the retired player-bot approach; combat/orders untested. Optional shop hires would not change the starting three-Titan team automatically. |
| Wildlife | Prowler ally or pack. | Friendly Prowler created. Combat and navigation untested. |
| Utility robots | MRVN helper. | MRVN created. A repair/supply service would be new behavior; the model alone does not provide it. |
| Sentry turrets | Anti-personnel, anti-Titan/rocket, plasma, tactical/other native variants. | FD anti-personnel, FD anti-Titan and plasma representatives created armed. Placement, target selection and repair untested. |
| Heavy turrets | Mega/heavy gun emplacement, including FD and existing mode variants. | FD mega turret created armed. Most mode variants are not separate new units; setup and usability need checks. |
| Standard Titans | Ion, Scorch, Northstar, Ronin, Tone, Legion and Monarch/Vanguard; all seven are selected for the planned defender roll. | Native class/loadout creation has evidence. Current team combat is confirmed; randomized defender/Monarch combat needs checks. |
| Special FD Titans | Arc, mortar, nuclear Titans; FD boss/elite variants, bounty and Prime variants. | Seven boss variants created. Special Arc/mortar/nuclear variants and friendly ability rules need focused checks. Nuclear effects need deliberate ally/Harvester handling. |
| Generic campaign/cut loadouts | Campaign Brute/rocketeer and generic Expedition equipment; fighter/Bison and prototype stasis fragments for source research. | No named story recruit is proposed. Accessibility varies; see the comparison below. Campaign Brute is distinct from Dinorush's Brute4 mod. |
| Aircraft | Gunship support; dropship transport/reinforcement delivery; dogfighter/hero/scripted variants. | Standard gunship and dropship created; gunship has a weapon. Flight routes, combat, transport and variants remain untested. |
| Modded Titans | Community Archon and Brute4, selected as the first new playable Titans. | Registered and equipped their correct primary weapons in an FD NPC fixture. Human selection, controls, client assets and combat remain manual checks. NPC AI ability support is separate. |

Boosts such as Amped Weapons, batteries, Arc Traps, Harvester shields, Hard Cover, Smart Pistol, Map Hack, Radar Jammer, Phase Rewind and Holo Pilot are existing non-unit content that could also be considered for shop expansion. A registered boost is not automatically approved or functional in FD. See the installed `burn_meter_store.csv` and purchase callbacks when selecting purchases.

## Community Titan tests

Package metadata was fetched on 2026-10-07. Downloads and extracted packages remain in `.fd-preparation/staging/fd-expansion-2026-10-07`; these packages were installed in the active profile on 2026-10-09.

| Candidate | Tested version | Result | FD selection implication |
| --- | --- | --- | --- |
| [Moblin Archon](https://thunderstore.io/c/northstar/p/GalacticMoblin/MoblinArchon/) | 1.7.1 | Server compiled with TitanFramework 2.4.5; custom class registered; NPC fixture received `mp_titanweapon_archon_arc_cannon`. | Selected for the first playable Titan additions. Reuse the framework's existing custom-loadout/Titan-selection UI. Human selection, embark, inputs, HUD and FD/Aegis interactions are not proved. |
| [Dinorush Brute4](https://thunderstore.io/c/northstar/p/Dinorush/DinorushBrute4/) | 1.8.15 | Server compiled with TitanFramework 2.4.5; custom class registered; NPC fixture received `mp_titanweapon_brute4_quad_rocket`. | Selected alongside Archon, with the same checks. Includes its own FD upgrade definitions. |

Archon and Brute4 were tested together. The framework and both custom Titans require matching client content. Dependencies are now installed in the active profile; the installed Northstar version was not replaced.

Corrected custom fixtures used native AI for their base classes. Earlier fixture mistakes and raw attempt logs remain historical test details.

## Campaign/cut accessibility

The installed Titan properties table has nine configuration rows: seven normal multiplayer Titans plus campaign Brute/rocketeer and the generic Expedition loadout. The default multiplayer loadout table has only the seven standard Titans. Both extra rows have `mp_npcUseAllowed = 0`; this is a restriction in the table, not proof that adaptation is impossible. No raw campaign/cut player configuration was gameplay-tested here.

| Configuration | Accessible in reviewed files | Missing proof / adaptation |
| --- | --- | --- |
| Campaign Brute / rocketeer | Full equipment row, player-settings file, native NPC settings, rocket-stream weapon and ammo-swap scripts. Table kit: rocket-stream primary, shoulder rockets, Vortex Shield, hover and Flight Core. | Not in the default MP selection; NPC-use flag is 0. Needs explicit loadout integration, dependency checks and player testing. The original row uses internal reference `brute4`, but is a different kit from the community Brute4. |
| Generic Expedition loadout | Full equipment row and player-settings file: XO-16, shoulder rockets, Vortex Shield, electric smoke and Amp Core. Native buddy AI settings exist. | Hidden table row; NPC-use flag is 0. Campaign buddy behavior is not proved usable in FD. Reuse equipment without recruiting its named story character. This is distinct from Monarch's multiplayer Vanguard kit. |
| Fighter / Bison fragment | Ogre melee AI settings, a berserker-core AI variant and a fighter melee weapon file. | No complete class row or player-settings file in the reviewed table/extraction. A complete player kit would need reconstruction; do not treat an AI entry as a ready class. |
| Prototype stasis fragment | NPC settings and a campaign behavior selector. | No complete equipment row or player-settings file in the reviewed table/extraction; the settings do not supply a complete stasis kit. Availability of a usable power is unproved. |

Two concrete extra loadout definitions are available for research; the other two groups are fragments. This is not a percentage estimate of all campaign assets. Scripts and configurations can be read from the installed archives, but models, animations, precaching and multiplayer behavior must be checked for each selected feature. Some campaign systems require map state and callbacks absent from FD.

Archon/Brute4 are the selected first player additions, with no order between them.
Raw campaign/cut player loadouts are deferred; their weapons/powers may supply
future augments. The custom player kits do not prove NPC ability support, and
neither joins the friendly NPC pool. Selection is installed; gameplay remains
pending. Projects: [Archon](https://github.com/GalacticMoblin/MoblinArchon),
[Brute4](https://github.com/Dinorush/Brute4).

Reviewed local source:

- Titan properties (local evidence archive) and default MP loadouts (local evidence archive).
- Extracted player settings: `.fd-preparation/staging/power-originals/scripts/players/mp/titan_stryder_rocketeer.set` and `titan_buddy.set`.
- Extracted NPC settings: `.fd-preparation/staging/power-originals/scripts/aisettings/npc_titan_stryder_rocketeer.txt`, `npc_titan_buddy.txt`, `npc_titan_ogre_fighter.txt`, `npc_titan_ogre_fighter_berserker_core.txt` and `npc_titan_proto_stasisgun.txt`.
- Extracted weapon and script definitions under `.fd-preparation/staging/power-originals/scripts/weapons` and `scripts/vscripts/weapons`.

## Historical checks of excluded content

The original campaign API and removed Pilotable Reaper were probed before the user excluded them. Their results and the earlier complete unit inventory remain in the historical test report. They are evidence only, not active candidates or pending compatibility tasks.

## Evidence

The archived 2026-10-07 report and old raw logs were removed in the 2026-10-18 cleanup.
The creation-only findings above remain a record of those checks, not current
combat proof. Use [verification](../VERIFICATION.md) and reusable tests for current
evidence. The earlier checks used empty Homestead Easy servers and separate
profiles; the player still confirms real movement and combat.
