# FD reinforcement candidates

Updated 2026-10-11. Archon/Brute4 direct player selection is installed; controls,
combat and Aegis effects need player checks. Defender randomization/patrol changes
are installed: one seven-native-type defender roll retained after death, two
six-type hunter rerolls, 60s replacements, immediate initial/retry drops.
See the [current plan](FD-Roguelike-Plan.md) and [UI record](FD-UI-Proposals.md).

**No grunt purchase is installed.** Start with one rifle grunt in the normal shop,
using native AI, no custom orders or automatic replacement. Price/count tuning and
other rows are later options, not approved purchases. Cloak drones, named story
recruits and Pilotable Reaper are excluded; ordinary NPC Reapers remain candidates.

The local inventory has 144 AI settings files, including bases/cosmetic/behavior
variants and excluded content—not 144 ready purchases. Props, targets and behavior
variants are not automatically useful units.

## Existing unit options

"Creation passed" means a representative friendly team-3 NPC was alive after spawn in an empty Homestead FD server. It does not establish movement, combat, ability use, shop buying, safety of repeated purchases or long-term cleanup. Infantry fixtures received a rifle after spawn; their weapons are undecided.

| Family | Possible shop options using existing content | Evidence / remaining work |
| --- | --- | --- |
| Grunts | First reinforcement test: one simple friendly rifle grunt. Other squad/weapon variants later. | Standard grunt creation passed. Friendly combat, purchase and cleanup remain user checks. |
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

[Test report](../history/reports/fd-expansion-2026-10-07/README.md) links the logs and status files. Tests used separate research profiles, Homestead Easy and port 37017 with plugins disabled. Only test-owned processes were stopped; no user-launched process or default launch setting was changed. Checks used empty servers; the user remains the gameplay tester.
