# FD interface layouts

Updated 2026-10-18. Reuse native fonts, icons, menus and input. Category Sidebar is
selected for the shop rework. Layout approval does not authorize implementation.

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
and [checklist](FD-Roguelike-TODO.md#next-work-hud-aegis-review-and-mortar-hunter-squad-2026-10-18).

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

## Solo Frontier Defense: installed menu (2026-10-10)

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

Show active Titan label, all shared owned augments, icons, short effects and stable
keys. Mark incompatible entries inactive. Pilot ownership is separate; Titanless
marks Titan effects inactive. Preserve the approved
three-column/three-row area and Up/Down scrolling. Do not cap ownership. Check long/
empty lists, Pilot/Titan/Titanless states and screen sizes. Tab live cooldowns and
native HUD icon polish remain future work; the gameplay text HUD shows state/keys.

## Resume and checks

Saving/loading and auto-resume are paused; retries retain live state. Save design
is historical. Added Titan powers use 1–9 then Shift+1–9, independent cooldowns and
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
