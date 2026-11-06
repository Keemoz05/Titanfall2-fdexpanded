# FD interface layouts

Current status: the owner reports successful player testing on 2026-10-27.
See [verification](../VERIFICATION.md); dated review notes below are reference.

Current augment values and descriptions are in the [augment catalog](FD-Augment-Catalog.md)
and [2026-10-21 revision](FD-Roguelike-Plan.md#augment-revision-2026-10-21).
Older review/proposal tables below are retained comparisons. They do not restore
removed augments or override the 38-augment pool, 70% Combat Strafe, Pilot Titanless
or 1.5x Core Conduit.

Updated 2026-10-24. Reuse native fonts, icons, menus and input. Category Sidebar is
selected for the shop rework; implementation was requested after clarification.

## Command and shop polish: 2026-11-05

The owner requested implementation using the supplied R2Roguelike style reference.
This revision replaces the older upgrade description/totals sidebar and two-column
layout below. Command is a centered translucent popup with three Titan rows,
Chassis/Kit selectors, Call In buttons and two support cards. Remove standing
description/instruction sections. Show called-in unit status only, using native
FD grunt/drone icons for Infantry and Mortar Hunters. Use dark neutral panels,
white text, amber focus and flat buttons. Shop upgrades use four columns and two
rows; retain prices, rank dots and short effect labels. Preserve the augment
category sidebar, card grid and all acquisition rules.
The later owner request keeps only six stat tiles in Upgrades. Infantry and
Mortar Hunter purchases are available through Command only; their old shop
slots and input/navigation targets are disabled and hidden.

## Shorter reward cards: 2026-10-24

The user approved removing the second description paragraph and reducing the
three equal reward cards. Their height is now 550 units instead of 770 at 1080p,
with the same native fonts, three choices and gold styling. Main text uses one
or two simple sentences; useful controls/cooldowns use one short row. Rerolls
remain below each card and the whole visible card stays the selection target.
Remove the Pilot footer and both gold footer sentences. The Pilot sidebar has
no combo sentence or counter. Keep the shop's category sidebar and 4x3 grid.
The final text rules (retired report) supersede
the earlier audit proposals. See verification for checks and player-test limits.

## Shop mockups: 2026-10-23

The user supplied these layouts and explicitly requested planning and questions
before code, then requested implementation. These layouts are now installed;
the older scrolling layout notes below are retained for comparison.

![Upgrade layout supplied by the user](images/2026-10-23-upgrades-mockup.png)

Upgrades uses the shared navigation/coin header, a left description panel above
owned upgrade totals, and two columns of purchase tiles. Tiles contain a native
icon, price, upgrade label, plus button and five rank dots. The Mortar Hunter
squad has one dot. Include all existing upgrades and the new fire-rate upgrade;
mockup examples do not change existing effects or prices. The user confirmed the
tile label shows the current total. Use the game's thematic colors with this
layout. The plus button buys one point and hover/controller focus
updates the selected description; keep readable native focus feedback.

![Augment layout supplied by the user](images/2026-10-23-augments-mockup.png)

Augments uses a five-category sidebar and equal-size cards in a fixed four-column,
three-row grid, without scrolling. Use real icons/names/descriptions, with owned
and locked cards gray and payment blocked. The user confirmed keeping category
bonus counts and text in the sidebar. Use the game's thematic colors instead of
literal blue/gray mockup fills; reserve gold backgrounds for stronger rewards.
Keep readable native focus/selection feedback. Keep the shared
native Armory navigation and coin display. The current normal pool fits within
twelve entries per category; stronger augments do not occupy shop slots. Keep
unused slots empty and do not silently add scrolling for future catalog growth.

Stronger reward cards have a distinct gold background, cannot be bought and stay
out of the shop entirely, as confirmed by the user. Use the existing reward timing
on the last two installed waves of each map. One gold card grants both stronger
effects for its named Titan together; choices may include another Titan. Fill up
to three slots with distinct unowned bundles and fill remaining slots with normal
augments. Keep the separate three-card reward menu and its normal single-card
selection. Gold-card descriptions explain both effects together.
Gold bundles and their effects do not contribute to category counts or bonuses;
the sidebar continues to show normal augment progress only.
Use one or two simple sentences without jargon for custom descriptions, allowing
wrapping. Fit the four-column cards at 1280x720 as well as 1080p. State and price
must remain readable without relying on color alone.

The [new plan](FD-Roguelike-Plan.md#planning-shop-layouts-stronger-rewards-and-balance-2026-10-23)
records the reward, text and balance rules. Native checks and player checks are
listed in [verification](../VERIFICATION.md).

## Borrowed-ability HUD proposal: 2026-10-20

The user selected the compact list and requested implementation on 2026-10-20,
including ascending key order and appropriately sized native ability images.
The original screenshot shows large cyan rows in key order 4, 5, 1, 3. The old
text HUD read an unordered table and repeated donor Titan names on every row.

Selected: a narrow vertical list at the left HUD edge, clear of the minimap,
wave bar, aiming area and native controls. Use the game's fonts and existing
ability icons. Each row has a fixed key badge, icon, short name and small state:
`[1] Cluster Missile  Ready`. Show cooldown seconds and a small refill indicator;
show Active while held. A ready icon stays bright; cooldown stays dim with a
readable number. Keep text as well as color. Avoid a large panel or title.
Use square 24x24 native HUD units for the ability image, 28-unit row spacing,
native 20-unit names and 18-unit key/status fonts, scaled by the game HUD.
Hide the list during native menus, dialogs and the scoreboard; show it again in
normal play. Preserve Encore/Core charge in a short footer beneath the list.

The final user clarification replaces the first stable/gapped-key proposal:
cap new ownership at nine borrowed Titan powers and use **1, 2, 3... in acquisition
order without gaps**. Native abilities, passives, backup guns and Pilot powers do
not count. Rebuild the compatible list's numbering after chassis changes or retry
removals; remove Shift-number controls. Preserve older over-cap ownership, with
only its first nine acquired borrowed powers active. Keep donor names and full effects
in Tab/shop details. Missiles must show available count separately from lock state
and recharge, for example `7/10`, so a lock is not mistaken for a full charge.
Include Flight/Wall and Pilot 4/5 without duplicating their existing displays;
preserve native ability controls and separate cooldowns. Avoid teammate/buff HUD
overlap and test at the player's resolution before selecting a final position.

Alternative: a compact horizontal strip above the native ability HUD, using icons,
key badges and cooldown numbers. It saves vertical space, but many owned powers
need a second row. The vertical list keeps short labels visible and handles the
full key range more clearly. The conversation mockup uses placeholder symbols;
implementation must use the actual native ability icons.

## Planned HUD and drone controls, 2026-10-18

HUD implementation requested and installed on 2026-10-18. Move the three-Titan Teammates panel to the top right, clear of
native messages/buffs, with a remembered On/Off setting in Entity Status settings.
Default On; retain native nameplates. Remove the live Aegis block, keeping the
existing menu bar and compact XP line. Preserve native styling and HUD scaling.

The planned Mortar Hunter Drone purchase belongs in Upgrades at 1,000 run coins,
without replacing the five upgrade rows. One purchase supplies four drones.
After all four die, use the Harvester's sentry-style E interaction to rebuild free
during combat or between waves. Keep other Harvester actions usable. Native icons
and brief text are enough; no detailed drone panel or extra Teammates rows.
See the [plan](FD-Roguelike-Plan.md#next-work-hud-aegis-review-and-mortar-hunter-squad-2026-10-18)
and [checklist](../history/TODO-Before-Player-Report-2026-10-27.md#next-work-hud-aegis-review-and-mortar-hunter-squad-2026-10-18).

## Approved native Armory style, 2026-10-16

The player approved coding and required the real game Armory. Keep native
equipment art, costs, purchase behavior and Team Reserve. Add only Upgrades and
Augments navigation beside its heading. The custom sections keep their approved
large layout and scrolling pane. Use native regular/bold fonts, charcoal panels,
white/gray structure and gold buff/price emphasis. Keep ability names bold,
drawbacks neutral, and all useful bindings/cooldowns/restrictions. Remove only
generic added-Titan-key wording. Both testing and normal play use 750/300 prices.
Earlier dated proposals below are historical where they differ from this change.

## New augment catalog proposals, 2026-10-14

The player selected **Category Sidebar** and requested implementation on
2026-10-14. It is installed with the existing three shop tabs, game fonts and
game icons. Native card/bounds checks pass; visual clarity and physical input
still need player testing.

1. **Card Grid:** all augments in a scrolling grid, with collection bonuses below.
2. **Category Sidebar:** categories and their bonuses on the left, with the selected
   category's cards on the right.
3. **Category Rows:** one section per category, with its current/next bonus above
   the cards. Scroll through the full catalog.

The chosen sidebar shows category names, counts/progress markers and one sentence
for each current bonus. Remove "Bonuses apply to Ion. Pilot augments are separate."
and all next-milestone prompts such as "1 more" and "2 more". No extra highest-bonus
sentence is shown. The other two designs remain earlier alternatives.

Each card displays its name, one-sentence description, price and ownership or
requirement. Clicking the card purchases it immediately, without a detail or
confirmation popup. The shop remains open; coin balance, owned state and collection
progress update in place. Errors remain inline. Owned or blocked cards cannot
take payment. Preview purchases are simulated and do not affect the game.

The interactive drafts use all 39 proposed descriptions, Titan-named added powers,
1-coin test prices and the planned Combat Strafe 50%/Vector Thrusters 40% values.
Native font/icon assets will replace preview approximations in an approved menu.
Local preview checks cover purchases, prerequisites, no popup and responsive
widths; these are browser mockup checks, not native game or player verification.

## Installed card/shop rework, 2026-10-12

The [final plan](FD-Roguelike-Plan.md#final-implementation-plan-shared-upgrades-and-augments)
defines values and server checks. Keep the three tabs and point purchase flow.
Replace only upgrade sections with five shared rows, five points each,
**300 coins per point**, including testing mode. The Pilot row bundles ordnance, reload and tactical.
Keep Armory. The new sidebar above replaces paid offers/rerolls and removes
curses. Core Reserve remains removed.

All types share purchases, augments and ability keys/cooldowns. Show compatible
active-chassis effects/counts; Pilot Firepower uses the selected next type.
Globally owned augments cannot be offered again.

- Put a circular, **icon-only reroll button below each card**, outside its claim
  target. Use native assets, separate mouse/controller focus and disabled/focus feedback.
- Each UI opening gives one free reroll per card. Only that card changes.
  Replacements get no extra use during that opening; closing/reopening resets
  allowances. Repaints do not. Paid shop rerolls stay separate.
- Validate opening/card/offer revisions on the server. Reject stale/repeated actions;
  disable without consumption if no alternative exists. Keep one reward per wave
  across openings, types and retries.
- Queue acquisition/category animations without overlap. Notify once per
  run/category/tier; switches, embark, retries and reconnect do not replay them.
  Check actual completion and native announcement interruption.

## Frontier Defense Expanded: installed menu (2026-10-10)

The title entry beside Launch Northstar offers 12 maps with native artwork and five
difficulties. Blue labels, native button backgrounds and a larger **Start New Run**
button are installed. The former summary/credit area stays empty. Start has initial
focus; Back becomes **Cancel Start** during launch, with errors below the buttons.

Start creates a fresh run. Exit/Postmatch return reopen selection; retries retain
it. Preferences are separate from paused saving. Solo/direct LAN allow insecure
Northstar auth; Launch Northstar retains normal online consent. Pause → LAN address
shows host address/port. All 60 listen initializations and native bounds/lifecycle
checks passed. Appearance and mouse/controller use need player checks.
The old report was removed in the 2026-10-18 cleanup; use [current verification](../VERIFICATION.md).

## Augment cards

Three tall cards use gold frames, a dim live-game backdrop, native icons and focus
feedback. Colors: blue Defense, green Mobility, orange Firepower, purple Core and
gold Cash. Battery Raider uses the Pilot label/icon and adds no Titan count.

Cards wait for native setup/dialogs to close. Back dismisses without granting;
Armory reopens the same offers. The next wave waits for a choice. Whole-card clicks
claim once and close; the server rejects stale/repeated claims. Retry/reopening
preserves offers. Hover and unchanged updates do not repaint content. Successful
acquisitions show the native FD overlay; paid success updates the open shop. Failures do
not animate. The old click-fix report was removed; current checks are in
[verification](../VERIFICATION.md).

## Shop

Installed sections: **Armory**, **Upgrades** and **Augments**. Opening Armory
displays the native equipment store directly, with Upgrades and Augments beside
its heading. Armory returns to that real menu; there is no Open Armory gate.
Augments keeps the Category Sidebar and enlarged two-column pane with mouse-wheel
scrolling and a draggable native scrollbar. Owned cards
remain readable and focusable; input guards prevent another purchase.
Restrictions remain server-side.

Installed shared rows: Titan magazine, Pilot/Titan sprint, Titan cooldown, both
meters, and Pilot ordnance/reload/tactical. Each has five points at 300 coins, including testing mode.
Show actual current/next magazine capacity, including Scorch plateaus. Native
Sword/Shift Core overrides remain. Augments cost 750 coins, including testing mode. Paid offers/rerolls and curse controls are removed. Free reward
cards keep their separate rerolls.

## Owned augments and scoreboard: selected Tab overlay

The read-only list occupies the marked upper-left area over the background minimap,
above the map/wave bar; native scoreboard stays right. Native Tab callbacks show/hide
both. Do not pause, intercept movement/aiming or change scoreboard data/sorting.

Show active Titan label, all shared owned augments, icons, short effects and current
keys. Mark incompatible entries inactive. Pilot ownership is separate; Titanless
marks Titan effects inactive. Preserve the approved
three-column/three-row area and Up/Down scrolling. Apply the nine borrowed-power
ownership cap above; passive augments remain uncapped. Check long/
empty lists, Pilot/Titan/Titanless states and screen sizes. Tab live cooldowns
remain future work; the compact gameplay ability list now uses
native icons, short names, ascending assigned keys and state/cooldown indicators.

## Resume and checks

The 2026-10-19 plan replaces the saving/resume pause: restore Save and Leave and
manual Resume Previous Run in the existing layout. Do not auto-launch saved runs.
The live code is still paused until implementation; preserve existing saves.
See the [current plan](FD-Roguelike-Plan.md#save-monarch-and-build-balance-plan-2026-10-19).
Added Titan powers use 1–9 in acquisition order without gaps, independent cooldowns and
native inputs. Native ability duplicates are allowed; Flight excludes Northstar.
One held shield at a time. Backups use normal weapon switching.

## Pilot HUD: planned

Replace the text fallback with native ready/active/cooldown icons for **4/5**,
retaining the normal tactical:

| Combo | 4 | 5 | Automatic perk |
| --- | --- | --- | --- |
| Movement Demon | Stim | Grapple | — |
| Cloak + Phase Shift | Cloak | Phase Shift | — |
| Pulse Blade + Holo Pilot + Phase Embark | Pulse Blade | Holo Pilot | Phase Embark |

One combo per run; hide other combo offers once owned. Native duplicates keep
independent cooldowns. Deactivate Pilot controls while embarked; restore on
disembark/eject. List combo/perk in Tab. Check held Grapple/release and weapon inputs.

## Native Titan selection extension (2026-10-09)

Archon/Brute4 have direct rows below Monarch in selection/edit lists and two initial
FD buttons. TitanFramework supplies storage, previews, editors and validation; the
bridge uses the first numbered custom kit. Keep user kits and seven native slots.
No extra custom menu or rename/delete controls. Hover previews; clicks select the
next drop without changing a living Titan.

Reuse Archon's and Brute4's seven real Aegis names/descriptions/icons. Brute4's
Placeholder prefix and unlocked Northstar icon substitutions were removed on
2026-10-15. Its icons now use the existing custom-image renderer. Locked upgrades
use native locked art, with earned thresholds at 2/5/8/11/14/17/20. Initial custom buttons use
Ion/Northstar placeholder images. Keep native rank/lock behavior; unavailable lookup
shows **Rank unavailable**, never fake rank. Local earned Aegis progression is
independent for all nine Titans. New selection art remains later work.

| Type | Aegis labels |
| --- | --- |
| Archon | Critical Overload, Chassis Upgrade, Eye of the Storm, Terminator, Shield Upgrade, Extra Capacitor, Rolling Thunder |
| Brute4 | Agile Frame, Chassis Upgrade, Rocket Stream, Barrage Core Gliders, Shield Upgrade, Grenade Swarm, Pyrotechnics |

Aegis hover text uses a wrapped panel above the right footer; clear it on type
changes. FD and standard editor/XP bodies are exclusive. Native checks passed;
player selection, spacing, icons and effects remain unconfirmed. Check all nine
types at 16:9 and smaller resolutions.

The earlier native-extension/input/labels reports were removed in the 2026-10-18
cleanup. Use [verification](../VERIFICATION.md) and the reusable tests for current
checks; earlier results do not prove the planned changes above.
