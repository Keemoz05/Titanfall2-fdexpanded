> Design record. The root README describes the current installed behavior; older entries below may describe superseded or paused work.

# FD interface layouts

Click-response correction (2026-10-10, installed 0.5.8): hover updates reward borders only. Unchanged reward state does not repaint cards; button enabled state changes only when needed. State updates draw the visible custom menu only. Layout, native click activation and server grant validation are unchanged. Native checks passed; real mouse missed-click behavior remains a user check. See the [report](../history/reports/fd-augment-click-2026-10-10/README.md).

## Solo Frontier Defense: installed menu (2026-10-10)

Local.FDSolo 0.1.0 adds the title-screen entry beside Launch Northstar. Native map artwork, Map/Difficulty selectors, Start and Back offer all 12 installed maps and five difficulties. All 60 listen starts passed. The user-requested polish on 2026-10-11 removes development check text and the old Start/retry sentence. Blue section labels, native button backgrounds and a larger Start New Run button improve clarity. A short feature summary sits under the artwork, with Developed by Keemoz0 below it. Start receives initial focus; Back becomes Cancel Start during launch. Start creates a new run; retries retain it; host exit/Postmatch return reopen selection. Preferences remain separate from run saving. Solo and direct LAN connections allow insecure Northstar auth; normal online consent stays on Launch Northstar. Pause → LAN address shows host address/port. Native control bounds passed at 1920×1080 before this polish; actual mouse/controller appearance remains a player check. See the [implementation report](../history/reports/fd-solo-menu-2026-10-10/README.md).

Updated: 2026-10-09. Earlier card/shop changes are installed; the native Tab strip and direct community Titan entries are installed in Local.FDRoguelike 0.5.3 / the local TitanFramework extension. Wider augment controls remain planned. Reuse native fonts, icons and input. The user screenshot confirms the transparent colored shop. New choice/animation behavior still needs gameplay checks.

## Augment cards

Battery Raider uses the Pilot category, a native pilot icon and passive-effect text, without adding a Titan category count. Tab lists it alongside the equipped Titan augments. Titanless rewards/purchases can offer it until owned. Active Pilot augment display remains planned.

- Three tall cards over a dim live-game backdrop, gold frames and native category icons.
- Blue Defense, green Mobility, orange Firepower, purple Core and gold Cash accents. Highlight focus.
- The next wave waits for a choice. Cards wait until native Titan selection/editors/dialogs close and then open over gameplay on their own menu stack. Back closes without granting; ordinary updates respect dismissal. Opening Armory restores the same pending cards. This escape was added in 0.5.4 after the user's stuck-menu report. No confirmation or shop shortcut.
- Click the whole card once to claim and close. The server validates wave/type/eligibility; repeated or stale clicks cannot grant again.
- Offers stay stable through retry/reopening. Ordinary updates restore pending cards when native menus are closed, unless the user dismissed this wave/type's cards or a submitted choice is waiting for the server.
- After a successful free pick or shop purchase, play the native animated FD item overlay with the selected name/category icon. Paid success closes the shop. Failed purchases and updates do not animate.

## Shop

**2026-10-09 scope:** keep the existing shop and three-section layout. The native Armory style draft is accepted as a flexible direction, not a detailed final specification. Reuse existing controls; no menu overhaul or new compiled artwork. Further shop styling is deferred.

Three tabs: **Armory**, **Upgrades**, **Augments & curses**, in blue, green and purple.

Armory shows only **Open Armory**. No explanation, Free Reward button or footer notice. Other tabs use short costs/effects. Purchase restrictions stay in code.

Titan upgrades: reload, dash speed, health/shield capacity, ability cooldown and dash recharge. Pilot: reload and tactical recharge. All ranks cap at 10. Ability cooldown: -5% per rank, max -50%. Other stats/recharge rates: +20% baseline per rank; recharge rank 10 gives one-third cooldown. Native active Sword/Shift core overrides stay intact.

Stat points, paid augments and offer rerolls cost 1 coin for testing. Curse rerolls cost 200 between waves on Medium+. Cash/purchases stay in memory during the testing save pause; the future persistence design saves them together at wave end.

## Owned augments and scoreboard: selected Tab overlay

- **Installed placement:** use the whole marked upper-left area, including the background minimap. A native scoreboard resource adds a read-only horizontal list, wrapping into three columns and up to three rows, above the Black Water Canal map/wave bar. The native scoreboard stays on the right. Native Tab show/hide callbacks control visibility; no fullscreen menu or pause.
- Show only the equipped Titan's active build, a small Titan label. Each entry has an existing icon, short name and short effect. Added powers include the assigned key; current entries show their effect and static cooldown; live cooldown status is a future addition. Titanless shows its pilot exception rather than inactive Titan augments.
- Include the separately owned active Pilot augment, keys 4/5 and its automatic perk, if any. Clearly separate it from the Titan build/category counts.
- Use small category accents and native fonts/icons. Keep the native map/wave bar, enemy summary and right scoreboard clear. Use the marked area over the background minimap; verify full lists at the user's resolution. After Emergency Reserve removal, current Titan builds have at most seven compatible IDs; Titanless is a separate pilot case. Future larger pools need a reviewed overflow layout without an ownership cap. Do not change scoreboard data, scoring or sorting.
- Reuse the native scoreboard lifecycle so both panels appear and disappear together. The overlay is read-only; do not intercept aiming/movement or replace the required three-card choice.
- This replaces the suggested shop-based Owned Augments inspection screen. Keep the existing three shop tabs; no extra fullscreen owned-augment menu.
- Verify populated/empty builds, long augment lists, pilot/Titan/Titanless states, different screen sizes and reliable opening/closing. The design is selected; rendering and gameplay checks remain pending.

## Resume and checks

**Testing pause (2026-10-09):** local checkpoint reads/writes and automatic previous-wave resume are disabled in 0.5.1. Same-session retries preserve live state. The persistence description below is the future design only.

Automatically resume unfinished checkpoints without a choice screen. Current schema 7 retains per-type/custom builds, Monarch progression and active key assignments; removed Emergency Reserve ownership/markers and other retired IDs are stripped without refreshing valid offers/reward markers. Durable restart remains manual.

Selected Titan controls: added active abilities receive the **next free key 1–9** on acquisition and retain assignments per type through replacement/retry/resume. No pages and no native ability replacements. Native Titan duplicates are allowed with separate add-on cooldowns; keep the native input/icon and label the added copy with its assigned key. Flight still excludes Northstar. Added powers use independent cooldowns; held shields have limited active time and proper release handling. Supported flight/shield/attack combinations are allowed, with one held defensive shield active at a time and native attack restrictions retained. Backup guns use normal weapon switching, not added ability slots.

## Pilot HUD: planned

- Keep the normal pilot tactical icon/input. Add **two gameplay HUD ability icons**, labelled **4** and **5**, with ready/active/cooldown state and native icons. This HUD is visible while on foot, independently of the Tab overlay.
- Fixed mapping: Movement Demon = 4 Stim / 5 Grapple; Cloak + Phase Shift = 4 Cloak / 5 Phase Shift; Pulse Blade + Holo Pilot + Phase Embark = 4 Pulse Blade / 5 Holo Pilot. Phase Embark is an automatic perk, not a fourth ability button.
- A matching normal tactical is allowed; show the native and added copies with separate cooldowns. Distinguish the added copy with its key label.
- One active Pilot augment per run. Hide every combo card/paid offer after acquisition; no replacement/swap UI is selected. Show the owned combo in Tab inspection.
- Pilot keys 4/5 apply on foot; the Titan's bindings apply while embarked. Hide/deactivate pilot skill controls while embarked and restore them on disembark/ejection. Preserve native weapon inputs and check held Grapple/release behavior.

Installed 0.5.0 assigns Flight/Wall the next-free saved key and displays ready/active/cooldown text. Shield Gate sends a separate native FD shield HUD animation for its 3-second active window; a new activation replaces the old indicator. Typed CLIENT/UI logic compiles with stubs, while native rendering/player timing remain manual. Titanless disables Titan upgrade/augment purchases and keeps pilot upgrades available. Descriptions stay short; no unrelated layout change.

`armory-acquisition02` passed server/model/native stat and menu/client-stub checks. Check card input, mandatory choice and both acquisition animations in game; durable save/retry and cooldown/core behavior remain manual. See the [test guide](../history/reports/fd-milestone-2026-10-08/manual-test.md).

## Direct Archon / Brute4 selection: requested proposal

- Add **Archon** and **Brute4** as direct entries after the seven native Titans in normal loadout selection, initial FD selection and in-game selection. Keep the existing model/name/kit presentation and controller focus. No Custom Loadouts button or extra selection submenu for these choices. Use the framework's validated kit/selection commands beneath the normal buttons; native selection must still clear custom selection.
- Keep native persistent loadout slots separate from the two custom entries; changing the global native count would affect pdata and unrelated menus. Add menu resource controls and explicit custom handlers instead. Use existing seeded kits and retained per-type build/rank identity. Check native-to-custom switching, selection during a living Titan, and the next actual Titanfall.
- Archon already supplies seven names/descriptions and custom icon references. Reuse its text: Critical Overload, Chassis Upgrade, Eye of the Storm, Terminator, Shield Upgrade, Extra Capacitor and Rolling Thunder. Use a clear placeholder if an icon, rank lookup or description cannot be rendered. Descriptions do not establish gameplay verification.
- Brute4 already supplies seven descriptions. Show native placeholder icons and short text for Agile Frame, Chassis Upgrade, Rocket Stream, Barrage Core Gliders, Shield Upgrade, Grenade Swarm and Pyrotechnics. Keep actual locked/unlocked state if available; otherwise label **Rank unavailable**. Never show a fake earned rank.
- Focus/hover on an Aegis icon shows its name and short effect in the normal detail area. Initial/in-game screens need the same custom Aegis dispatch, rather than reading Ion/Northstar data by native slot index.
- Native `.menu`/HUD controls and existing RUI inputs can be adapted. New compiled RUI layouts/artwork are not supplied by this proposal; existing icons and ordinary text controls are the first implementation path. Nine buttons need spacing/focus checks at 16:9 and smaller resolutions; native rendering, icons and rank display require in-game validation.

Earlier proposal/source evidence is in the [testing pause report](../history/reports/fd-testing-ui-2026-10-09/README.md). The later user clarification selects existing game controls and the marked Tab area. Native Titan/Tab extensions are installed; the shop keeps its current layout. See the [native UI report](../history/reports/fd-native-ui-2026-10-09/README.md).

## Native Titan selection extension (2026-10-09)

2026-10-10: 0.5.5 labels all native rows at initialization/open, before a UI player is required. Aegis hover text uses an ordinary wrapped native panel on the right above the footer, while the existing rank bar/icons remain in place. This works around the compiled FD description layout drawing below the visible area. Clear previous descriptions when changing Titan; use the active editor type. The normal launcher and saved video resolution request 1920x1080. See the [labels/Aegis report](../history/reports/fd-label-aegis-2026-10-10/README.md).

0.5.4 fixes menu input overlap: rewards wait for native setup to close; Back is available on rewards. The actual Titan kit editor uses exclusive FD/standard bodies too. Rename/delete actions are removed, and direct community Titan names replace saved kit aliases such as Wraith. Existing game controls/layouts are retained. See the [menu input report](../history/reports/fd-menu-input-fix-2026-10-09/README.md).

Archon and Brute4 are two rows below Monarch in the normal selection/edit lists, plus two buttons in the normal initial FD row. No separate custom selection button is required. TitanFramework 2.4.5 already supplies custom kit storage, model previews, kit editors, validation and server selection. The local bridge connects those functions to the existing game controls. Native persistent Titan slots remain seven. The first numbered saved kit for each custom type is used; user kits are retained.

Reuse Archon's seven registered Aegis descriptions/icons. Brute4 uses native Northstar placeholder icons and text marked Placeholder. This does not prove the effects work. Native rank/lock behavior remains framework behavior. New icon art, independent custom Aegis progression and wider menu population are separate work.

2026-10-09 fixes: native Titan row labels use their RUI text field; custom hover clears the RUI unlock notice safely. FD and standard property/XP bodies are mutually exclusive. Initial custom selection buttons use native Ion/Northstar placeholder images. Tab uses larger plain fonts, white text and a darker panel; no shop redesign. See the [fix report](../history/reports/fd-native-ui-fixes-2026-10-09/README.md).
