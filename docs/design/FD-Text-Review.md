# Player text review

Current status: the owner reports successful player testing on 2026-10-27.
See [verification](../VERIFICATION.md); dated review notes below are reference.

## Installed text cleanup: 2026-10-24

The user approved implementation after the audit below, with corrections that
take priority over those draft tables. Flight now says `Use VTOL Flight` in the
main and owned summaries. Encore says `Repeat your Core once for free at half
power.` The Pilot sidebar is blank, with no combo wording or counter. Pilot
control notes show only keys and abilities. The gameplay one-combo limit stays;
its blocked state says `Pilot abilities already chosen.`

The added Aegis line now shows only rounded-up remaining XP and the next rank,
or `Max Aegis rank`. Fractional saved XP and native progression stay unchanged.
Three equal reward cards are 550 rather than 770 units tall at 1080p. They keep
the existing fonts, icons, gold styling and three-choice layout. The long second
paragraph is gone. Controls/cooldowns use one short row; Flight says its cooldown
starts after landing. Pilot and gold reward footers are removed completely,
including `No category bonus` and `Two Titan effects`.

The selected Melee Repair, Core Aftershock, Execution Cover, Battery Raider,
backup-gun, missile and owned Shield Gate descriptions use the requested simple
wording. Titanless says `Give up Titans for double Pilot health and tactical
recharge, Amped Weapons and 50% faster reloads. Hard and above give unlimited
reserve ammo.` Its full mechanics and Encore's exact behavior remain in the
[catalog](FD-Augment-Catalog.md). Custom save/menu messages use plain wording
while keeping failures visible. Stock descriptions and gameplay values stay.

See [verification](../VERIFICATION.md) for results and [manual checks](../MANUAL_TEST.md)
for player testing. The original audit below is a historical comparison; its
proposed combo counter, Ion Flight note and gold footer were not adopted.

## Text clutter audit: 2026-10-24 (proposal only)

The user requested planning and a list of unclear or crowded text, using the
Aegis menu and three reward cards as examples. No game code, strings or layouts
were changed for this audit. The replacements below are drafts, not approved
implementation. Review the live source rather than the older comparison tables
later in this file.

Use one or two simple sentences for each custom description. Keep the main
benefit, useful values and important costs or limits. Remove repeated explanation.
Full mechanics belong in documentation. Stock weapon, kit and Aegis upgrade
descriptions stay unchanged; the added Aegis XP line is custom text and is in scope.

### The four reported items

| Item | Current text or problem | Proposed change |
| --- | --- | --- |
| Added Aegis progress line | `6.265 / 14 XP | 44.8% | 7.735 XP to rank 4` reports the same progress three ways, with unnecessary decimal places. | Keep the existing rank and bar. Show only `8 XP to rank 4`; at the cap, show `Max Aegis rank`. Round remaining XP up for display only, so a small positive remainder never displays as zero. Keep exact stored XP and rank thresholds. |
| Reward-card second paragraph and height | The separate details area repeats information or adds a long mechanics note. The three reward cards are 770 units tall at 1080p, with large fixed gaps. | Remove the second paragraph and its reserved space. Use shorter equal-height cards containing the existing icon, category, title, main description and short footer, with reroll below. Keep three choices and native styling. Size the cards around the longest revised description, including gold rewards, without shrinking fonts. |
| Northstar's Flight | `Use Northstar's Flight as an additional ability. Ion can fly and dash during Laser Core.` repeats the title and adds an Ion-only rule for every chassis. | Main description: `Fly for 6 seconds.` If the Ion exception needs an in-game reminder, show `Usable during Laser Core.` only for Ion; keep the full dash/Afterburner rule in documentation. |
| Pilot sidebar | `Choose one Pilot combo.` / `Pilot combo chosen.` explains only three of the five Pilot augments. | Replace the sentence with `Combo: 0/1` or `Combo: 1/1`. Count only the three combos; Titanless and Battery Raider do not use that slot. Keep all five Pilot augments and the existing one-combo rule. |

Removing the second paragraph must not hide the terms of a choice. Encore's
half-strength rule and Titanless's benefits need to move into their main
descriptions first. If ability controls or cooldowns remain on reward cards,
use one short metadata row, not another explanatory paragraph. For example:
`Cooldown: 12s` or `Hold to block`. Flight's cooldown starts after landing;
do not make it look like a cooldown from activation. Metadata must clearly use
base or current values rather than presenting base values as upgraded values.

The shop already hides its separate details area in the fixed 4x3 grid. This
height proposal applies to the three-choice reward screen, not a new shop layout.

### Other descriptions and labels to revise

Some entries below are already simple but are included because removing the
details paragraph would hide important information. Others have repeated words,
unclear shorthand or dense clauses. These are text changes only, not balance changes.

| Location / item | Current wording or problem | Draft replacement or action |
| --- | --- | --- |
| Melee Repair details | `Works with sword attacks and Auto-Titan melee, including while doomed. Healing keeps doom active.` adds two sentences to the main description. | Main text: `Titan melee hits restore 5% of maximum Titan health, even while doomed.` Keep sword/Auto-Titan coverage and doom behavior in the catalog. |
| Core Guard details | `Timed Core: while active. Instant Core: 3 seconds.` repeats the main sentence. | Delete this details text. The existing main description already explains both timings clearly. |
| Ronin's Phase Dash details | `12-second recharge.` occupies a full paragraph. Other borrowed powers have the same problem with 10- or 12-second recharge text. | Remove the paragraph; if retained on the card, use a short `Cooldown: 12s` field. Do the same for Siphon, Tether Trap, Cluster Missile, Tripwire, Arc Wave, Fire Wall and Laser Shot with their actual timings. |
| Encore | Main text promises a free repeat; the half-duration/damage and Monarch exception are buried in `Half duration/damage. Monarch: half shields, no heal or upgrade. No chain.` | `Repeat your Core once for free at half duration or damage. Monarch restores half its shields instead.` Keep the precise no-chain/no-upgrade/no-heal rules in documentation. |
| Titanless | `Play as a Pilot for the rest of the run.` hides the benefits, while the details use a dense semicolon list. | `Give up your Titan and Titan calls for double Pilot health, twice as fast tactical recharge, Amped Weapons and 50% faster reloads. Hard and above also give unlimited reserve ammo.` Keep this full summary before selection; verify that both sentences fit. |
| Core Aftershock | The main sentence lists damage; the second paragraph adds `400-unit radius; 2-second slow. Encore: half damage.` Engine units and the Encore note crowd the card. | `After your Core, hit nearby Titans for 500 damage and other enemies for 50. Slow them for 2 seconds.` Keep radius, exact triggers, obstruction and Encore scaling in the catalog. |
| Pilot combo details | `4: Stim (6s/25s). 5: Grapple (15s recharge). One Pilot combo.` and the Cloak/Phase and Pulse/Holo versions mix controls, ambiguous slash timings and the repeated limit. | If controls remain on the card, use `4: Stim | 5: Grapple`, `4: Cloak | 5: Phase Shift` or `4: Pulse Blade | 5: Holo Pilot`. Keep separate active/cooldown information in the existing HUD and full timings in the catalog. |
| Pilot reward footer | `Pilot augment. Kept when changing Titans.` repeats the category and a shared-ownership rule. | Remove this footer sentence. The Pilot sidebar can show the combo-slot state. |
| Gold reward footer | `Two Titan effects. No category bonus.` repeats the bundle description. | Shorten to `No category bonus`. Keep this limit visible. |
| Battery Thief | `Completing a Titan execution gives your Titan the benefits of one battery.` is indirect. | `Titan executions give your Titan one battery's benefits.` |
| Execution Cover | `Completing a Titan execution releases Electric Smoke where the execution ends.` repeats execution. | `Titan executions leave Electric Smoke.` |
| Battery Raider | One long sentence lists three effects. The owned-list version omits the rodeo damage bonus. | `Steal batteries twice as fast and carry two more. Deal twice as much rodeo damage.` Reuse a clear summary in the owned list. |
| Last Stand | `Refill shields when first doomed; take 30% less damage while doomed.` compresses a lifetime trigger into a semicolon. | `Refill shields the first time your Titan is doomed. Take 30% less damage while doomed.` |
| Backup Gun: XO-16 / Leadwall | `Add an ... as a second weapon.` is misleading when both backup guns are owned. | `Add an extra XO-16.` / `Add an extra Leadwall shotgun.` Keep native-duplicate restrictions in the locked state. |
| Monarch's Multi-Target Missiles details | `Hold/release; 9s recharge + 1s delay.` does not say what hold/release does. | Main text: `Hold to lock on, then release to fire up to 10 missiles.` Keep recharge in a short labeled field if needed, and partial-lock rules in the catalog. |
| Owned-list Flight / Wall | `Fly 6s. Base cooldown 18s.` / `Wall 6s. Base cooldown 10s.` use clipped fragments and repeat cooldown information available in the HUD. | `Fly for 6 seconds.` / `Deploy a wall for 6 seconds.` Preserve cooldown information in the ability HUD. |
| Owned-list Shield Gate | `Shield break: -80% damage, 3s.` can look like an outgoing-damage penalty. | `Take 80% less damage for 3 seconds after shields break.` |
| Owned-list Second Wind | `Core use: 100% shield.` uses clipped shorthand. | `Using your Core refills shields.` |
| Pilot upgrade | `Carry up to three grenades and shorten Pilot reload and ability recharge times by 8% per point.` combines a final capacity with a per-rank effect. | `Each point cuts Pilot reload and tactical recharge times by 8%. Higher ranks let you carry up to three grenades.` Verify the final text against the existing rank rules; do not imply three throws at rank one. |

### Optional shortening, not writing-rule failures

The generic `Use [Titan]'s [ability] as an additional ability.` descriptions are
already simple and follow an earlier approved pattern. They repeat the title,
but do not need a full rewrite for this pass. `Add [ability].` is an optional
shorter pattern if the player wants it. Keep useful differences such as Laser
Shot's Core-charge reward.

The gold descriptions already meet the two-sentence limit. Legion and Northstar
are the densest and should be included in the smaller-card fit checks. Keep both
bundled effects, Legion's 35-round cost, Northstar's 30% weak-point bonus against
Titans/Reapers, and Titan-only nuclear ejection. Do not shorten them by hiding a
cost or changing a target restriction.

The other normal descriptions and category-bonus sentences are already short
and direct. In particular, live Core Conduit says `Gain 50% more Core charge.`;
the older `Gain a 1.5x core multiplier .` wording in earlier design notes is not
the live description and should not be reported as a current UI problem.

### Menu and save-message follow-up

These messages are outside the reward screen, but still use technical or repeated
wording. Keep failures visible and retain the distinction between existing saved
data and new changes that have not been saved.

| Current text | Draft replacement |
| --- | --- |
| `Saved run could not be read. Existing files were preserved.` | `Could not read your saved run. Your saved files were kept.` This wording already exists in another path; use it consistently. |
| `Unknown saved run format. Existing files were preserved.` | `This saved run uses an unsupported format. Your saved files were kept.` |
| `Replacement could not be verified. The previous run was kept.` | `Could not replace your saved run. Your previous run was kept.` |
| `Saved run changed or could not be validated. Select Resume again.` | `Your saved run changed or could not be checked. Select Resume again.` |
| `Wave-end checkpoint saved.` | `Run saved.` Consider suppressing routine success text only in a later approved UI change; keep failures visible. |
| `Checkpoint write not verified. Check server log.` | `Could not confirm the run was saved. Check the server log.` Do not claim that new progress was saved. |
| `Local profile could not load. Existing files were preserved.` / `Local profile was rejected. Existing files were preserved.` | `Could not load your saved progress. Your saved files were kept.` |
| `Your edits are still pending. Use Retry Save or edit again to retry. Existing saved files were kept.` | `Your changes are not saved yet. Choose Retry Save; your previous save was kept.` |

### Source locations and later checks

- `fd_rl_shared.nut`: main descriptions, details and sidebar bonus text.
- `ui/fd_rl_menu.nut`: reward details and footers.
- `ui/fd_rl_catalog.nut`: reward-card height/spacing and the existing shop grid.
- `fd_rl_status.nut`: the custom Aegis XP line.
- `fd_rl_tab.nut`: owned-list descriptions.
- `ui/fd_rl_upgrades.nut`: Pilot upgrade summary.
- `fd_rl_evolution_shared.nut`: gold bundle descriptions.
- `Local.FDSolo/.../fd_solo.nut`, `fd_rl_profile.nut` and `fd_rl_server.nut`:
  menu and save messages.

After a coding request, check 720p and 1080p with the longest Pilot and gold
descriptions, equal reward-card heights, reroll placement and matching click
areas. Check Aegis fractional XP near rank boundaries and max rank without
changing stored XP. Check Pilot combo state with Titanless/Battery Raider and
both empty/filled combo slots. The player still needs to confirm readability,
physical mouse/controller selection and clear choices during normal play.

## New text request: 2026-10-23

Applied in the 2026-10-23 rework. The user confirmed one or two simple sentences per custom in-game
description, without jargon, and allows wrapping in the supplied layout. This
supersedes earlier one-sentence/one-display-line wording for the rework. Keep keys,
cooldowns, prices, ownership and requirements in separate short fields. Keep
actual gameplay values and put full mechanics in the design documents.

The scope is custom Frontier Defense Expanded descriptions and messages. Stock weapon, kit and
Aegis descriptions are explicitly excluded. Prefer short wording over unreadable
small fonts. A gold Titan card describes both stronger effects together within
the same one-or-two-sentence limit; it does not represent only one effect.

The review covers shop, rewards, owned augments, HUD/tooltips, Frontier Defense Expanded
menus, save/error messages and stronger-augment text together. Updated balance
descriptions must reflect the confirmed answers: normal borrowed Laser Shot grants
25% Core on an enemy hit, stronger Laser Shot grants 50%; Ronin gets 25% faster
sword swings; Nuclear Railgun gets 30% more weak-point damage against Titans and
Reapers; fire-rate ranks affect Titan primaries only. Overdrive keeps its
damage bonus without a duration
penalty; Extended Operation keeps its duration bonus without a damage penalty.
These changes are applied to live text and effects. The older tables below are
historical comparisons, including superseded counts, penalties and wording.

Current augment values and descriptions are in the [augment catalog](FD-Augment-Catalog.md)
and [2026-10-21 revision](FD-Roguelike-Plan.md#augment-revision-2026-10-21).
Older review/proposal tables below are retained comparisons. They do not restore
removed augments or override the 38-augment pool, 70% Combat Strafe, Pilot Titanless
or 1.5x Core Conduit.

Approved text applied with the shop rework, 2026-10-14. Old strings below remain
as a comparison. Native display and physical-input checks remain separate.

This inventory covers the added augment/shop/reward/owned-list/HUD text and Frontier Defense Expanded menu, save and failure messages. Stock game localization and unrelated weapon/kit descriptions are not rewritten here. Existing wording is copied from live source; dynamic values are shown as [placeholders]. Uppercase display style can follow the existing menus.

The right-hand column is the review draft. The player approved one-sentence augment descriptions and Titan names in place of Borrowed on 2026-10-14. New catalog/board messages are marked separately. Curse/paid-reroll text is listed for removal. Current wording and values remain in the middle column for comparison. The approved planned buffs are Combat Strafe from 25% to 50% and Vector Thrusters from 20% to 40%; both gameplay values are now installed.

## All 39 augments

Use one sentence for each proposed augment description. Added Titan ability names identify the original Titan; the first column shows current → proposed names where renamed. Their descriptions follow: Use [Titan]'s [ability] as an additional ability. Keep Backup Gun names. Assigned keys, recharge times, requirements and compatibility can be shown in their separate fields rather than appended to the description. Pilot combos name both added abilities in one sentence; keys remain 4 and 5.

### Defense (9)

| Augment name (current → proposed) | Current description | Proposed description |
| --- | --- | --- |
| Particle Wall → Tone's Particle Wall | Added key: deploy Particle Wall for 6s. Cooldown: 10s. | Use Tone's Particle Wall as an additional ability. |
| Field Repair | Each new Wall restores 50% maximum shield. Needs Particle Wall. | Deploying Tone's Particle Wall restores shields equal to 50% of your maximum shields, up to full shields. |
| Last Stand | Enter doomed: refill shields once per Titan life. | When your Titan becomes doomed, refill its shields. |
| Shield Gate | Shield breaks: 80% less damage for 3s. Full recharge resets it. | When your shields break, take 80% less damage for 3 seconds. |
| Execution Cover | Complete an execution: leave native Electric Smoke. | Completing a Titan execution releases Electric Smoke where the execution ends. |
| Borrowed Energy Siphon → Monarch's Energy Siphon | Added key: Energy Siphon. Cooldown: 12s. | Use Monarch's Energy Siphon as an additional ability. |
| Borrowed Heat Shield → Scorch's Heat Shield | Hold added key: Heat Shield, up to 4s. Cooldown: 12s. | Use Scorch's Heat Shield as an additional ability. |
| Borrowed Vortex Shield → Ion's Vortex Shield | Hold added key: catch and release shots, up to 4s. Cooldown: 12s. | Use Ion's Vortex Shield as an additional ability. |
| Borrowed Tether Trap → Northstar's Tether Trap | Added key: Tether Trap. Cooldown: 12s. | Use Northstar's Tether Trap as an additional ability. |

### Mobility (8)

| Augment name (current → proposed) | Current description | Proposed description |
| --- | --- | --- |
| Borrowed Flight → Northstar's Flight | Added key: fly for 6s. Then wait 18s. | Use Northstar's Flight as an additional ability. |
| Afterburner | Dash during flight. Uses normal dash charges. Needs Borrowed Flight. | Dash while using Northstar's Flight. |
| Borrowed Phase Dash → Ronin's Phase Dash | Added key: Phase Dash. Cooldown: 12s. | Use Ronin's Phase Dash as an additional ability. |
| Emergency Thrusters | Enter doomed: +50% movement speed for 3s. | When your Titan becomes doomed, move 50% faster for 3 seconds. |
| Dash Reserve | +1 dash capacity. No free charged dash on acquisition. | Carry one extra dash charge. |
| Combat Strafe | 25% less movement penalty while aiming or firing. | Reduce movement penalties while aiming or firing by 50%. |
| Slipstream | Dash: +50% sprint speed for 3s. Refreshes; does not stack. | After a dash, sprint 50% faster for 3 seconds. |
| Vector Thrusters | +20% dash distance. Normal dash cost and recharge. | Dash 40% farther. |

### Firepower (10)

| Augment name (current → proposed) | Current description | Proposed description |
| --- | --- | --- |
| Backup Gun: XO-16 | Add a native XO-16. Switch with normal weapon controls. | Add an XO-16 as a second weapon. |
| Backup Gun: Leadwall | Add a native Leadwall. Switch with normal weapon controls. | Add a Leadwall as a second weapon. |
| Borrowed Arc Wave → Ronin's Arc Wave | Added key: Arc Wave. Cooldown: 10s. | Use Ronin's Arc Wave as an additional ability. |
| Borrowed Fire Wall → Scorch's Fire Wall | Added key: Fire Wall. Cooldown: 10s. | Use Scorch's Fire Wall as an additional ability. |
| Borrowed Laser Shot → Ion's Laser Shot | Added key: Laser Shot. Cooldown: 10s. | Use Ion's Laser Shot as an additional ability. |
| Borrowed Cluster Missile → Northstar's Cluster Missile | Added key: Cluster Missile. Cooldown: 12s. | Use Northstar's Cluster Missile as an additional ability. |
| Borrowed Tripwire → Ion's Tripwire | Added key: Tripwire. Cooldown: 12s. | Use Ion's Tripwire as an additional ability. |
| Salvage Drones | Real Titan death releases two rocket drones for 30s. | When your Titan is destroyed, two friendly rocket drones fight for you for 30 seconds. |
| Battery Thief | Complete an execution: apply one native battery directly. | Completing a Titan execution gives your Titan the benefits of one battery. |
| Titanless | No Titan. 2x health/tactical recharge, Amped Weapons, +50% reload. Hard+: unlimited reserves. | Play as a Pilot for the rest of the run. |

### Core (8)

| Augment name (current → proposed) | Current description | Proposed description |
| --- | --- | --- |
| Second Wind | Use a core: refill shields to 100%. | Using your Core refills your Titan's shields. |
| Overdrive | Core damage +50%; duration -25%. | Your Core deals 50% more damage and lasts 25% less time. |
| Extended Operation | Core duration +50%; damage -25%. | Your Core lasts 50% longer and deals 25% less damage. |
| Emergency Activation | Duration cores start at 50% with proportional duration. | Activate a timed Core with at least 50% charge. |
| Encore | One free second core: half duration/damage. Monarch: half shields, no upgrade/heal. No chain. | After using your Core, use it once more without spending charge. |
| Core Guard | 20% less damage during a duration Core, or 3s after an instant Core. | Take 20% less damage while your Core is active. |
| Core Conduit | +10% actual Titan Core gains. Does not affect Pilot build meter. | Gain 10% more Titan Core charge. |
| Core Aftershock | Core: 400-radius Arc pulse, 500 Titan / 50 other damage; 2s slow. Duration Cores pulse on natural end. Encore: half damage. | When your Core finishes, an Arc pulse hits nearby enemies for 500 damage to Titans and 50 damage to other enemies. |

### Pilot (4)

| Augment name (current → proposed) | Current description | Proposed description |
| --- | --- | --- |
| Battery Raider | Pilot: steal batteries 2x faster, carry +2 batteries, deal +100% rodeo damage. | Steal enemy Titan batteries twice as fast, carry two extra batteries, and deal twice as much rodeo damage. |
| Movement Demon | 4: Stim (6s/25s). 5: Grapple (15s cooldown). | Use Stim and Grapple as additional abilities. |
| Cloak + Phase Shift | 4: Cloak (8s/25s). 5: Phase Shift (2s/20s). | Use Cloak and Phase Shift as additional abilities. |
| Pulse Blade + Holo Pilot + Phase Embark | 4: Pulse Blade (25s). 5: Holo Pilot (20s). Native Phase Embark. | Use Pulse Blade and Holo Pilot as additional abilities, and enter your Titan faster. |

### Cash fallback (not an augment)

| Entry | Current description | Proposed description |
| --- | --- | --- |
| Cash Reserve | +100 coins. No augment available. | Gain 100 coins. |

## Collection bonuses and announcements

The information board is new. The current game announces milestones and shows category counts; it does not display the full proposed board.

| Category / owned count | Current milestone text | Proposed bonus text |
| --- | --- | --- |
| Defense / 2 | Defense tier 2 — Incoming damage -15% | Take 15% less damage. |
| Defense / 4 | Defense tier 4 — Incoming damage -30% | Take 30% less damage. |
| Mobility / 2 | Mobility tier 2 — Dash recharge time -25% | Dash recharge time is 25% shorter. |
| Mobility / 4 | Mobility tier 4 — Dash recharge time -50% | Dash recharge time is 50% shorter. |
| Firepower / 2 | Firepower tier 2 — Outgoing damage +15% | Deal 15% more damage. |
| Firepower / 4 | Firepower tier 4 — Outgoing damage +30% | Deal 30% more damage. |
| Core / 2 | Core tier 2 — Store 200% Core | Hold up to 200% Core charge. |
| Core / 4 | Core tier 4 — Store 400% Core | Hold up to 400% Core charge. |

Proposed announcement headings: **Defense Bonus**, **Mobility Bonus**, **Firepower Bonus**, **Core Bonus**. Keep the category name and show the earned effect below it.

### Selected sidebar bonus states

Category Sidebar is selected. Category names, owned counts and progress markers
are separate from the single sentence describing the current bonus. The selected
Titan remains in the shop header. No Titan/Pilot explanatory footer, “1 more” /
“2 more” prompts or highest-bonus sentence is displayed.

| Category | 0–1 active augments | 2–3 active augments | 4 or more active augments |
| --- | --- | --- | --- |
| Defense | No damage reduction yet. | Take 15% less damage. | Take 30% less damage. |
| Mobility | Normal dash recharge time. | Dash recharge time is 25% shorter. | Dash recharge time is 50% shorter. |
| Firepower | No extra damage yet. | Deal 15% more damage. | Deal 30% more damage. |
| Core | Hold up to 100% Core charge. | Hold up to 200% Core charge. | Hold up to 400% Core charge. |

Pilot shows one sentence: **Choose one Pilot combo.** or **Pilot combo chosen.**
The sidebar does not append the old sentence about Pilot augments being separate.

Gameplay counting is unchanged: count distinct Titan augments that work with the
displayed Titan, excluding Pilot augments and shop points. Four replaces two;
bonuses are not added together. Counts above four remain visible.

## Owned-augment list: all 10 shorter descriptions

The other 29 entries currently reuse the main descriptions above. Proposed owned-list descriptions also use one sentence. All added Titan abilities use the Titan-name pattern in both places. Layout fit still needs review.

| Augment name (current → proposed) | Current short description | Proposed short description |
| --- | --- | --- |
| Borrowed Flight → Northstar's Flight | Fly 6s. Base cooldown 18s. | Use Northstar's Flight as an additional ability. |
| Particle Wall → Tone's Particle Wall | Wall 6s. Base cooldown 10s. | Use Tone's Particle Wall as an additional ability. |
| Field Repair | New Wall: +50% max shield. | Deploying Wall restores 50% of maximum shields. |
| Second Wind | Core use: 100% shield. | Using your Core refills shields. |
| Emergency Thrusters | Doomed: +50% speed, 3s. | When doomed, move 50% faster for 3 seconds. |
| Shield Gate | Shield break: -80% damage, 3s. | After shields break, take 80% less damage for 3 seconds. |
| Afterburner | Normal dashes while flying. | Use normal dash charges while flying. |
| Titanless | 2x pilot health/tactical. Amped. | Pilot only. |
| Battery Raider | Pilot: 2x steal/damage. +2 batteries. | Steal batteries twice as fast. |
| Encore | Free half core. Monarch: half shield, no upgrade/heal. | One free Core use at half strength or duration. |

## Shop, reward and Frontier Defense Expanded menus: existing text

These rows include button labels, helper text, status text and error/confirmation messages. Some current text belongs to older fallback paths; consolidate it only when the implementation work is authorized.

| Where | Current wording/template | Proposed wording/template |
| --- | --- | --- |
| Shop title | FD SHOP | Frontier Defense Shop |
| Shop summary | Wave [wave] / [total] \| Coins: [coins] \| Titan: [type] | Wave [wave] of [total] · Coins: [coins] · Titan: [Titan name] |
| Tabs | Armory; Upgrades; Augments & curses | Armory; Upgrades; Augments |
| Armory button | OPEN ARMORY | Open Armory |
| Magazine row | TITAN MAGAZINE: [points]/5 | Titan magazine size: [points]/5 |
| Sprint row | PILOT / TITAN SPRINT: [points]/5 | Pilot and Titan sprint speed: [points]/5 |
| Titan cooldown row | TITAN ABILITY TIME: [points]/5 | Titan ability recharge: [points]/5 |
| Meter row | CORE / TITAN METER GAIN: [points]/5 | Core charge and Titan meter gain: [points]/5 |
| Pilot row | PILOT PACKAGE: [points]/5 | Pilot upgrades: [points]/5 |
| Upgrade price/limit | [price] coin(s) per point. Cap: 5. Shared across all Titans. | Each point costs [price] coin(s). Each upgrade has five points. Your purchases apply across all your Titans. |
| Magazine help | Magazine +20% per point (Scorch: +1 at 2/4). | Add 20% magazine capacity per point, up to double capacity. Scorch gains one round at point 2 and another at point 4. |
| Sprint help | Sprint +10% | Sprint 10% faster per point, up to 50% faster. |
| Titan cooldown help | ability time -8% | Titan abilities recharge in 8% less time per point, up to 40% less time. |
| Meter help | meter gain +20% | Gain 20% more Core charge and Titan meter per point, up to double the gain. |
| Pilot help | Pilot: up to 3 throws, reload/tactical time -8%. | Carry up to three ordnance charges. Each point reduces reload and tactical recharge time by 8%, up to 40%. |
| No magazine preview | Drop a Titan to inspect its kit/Aegis magazine. | Call your Titan to see its current and upgraded magazine size. |
| Magazine preview | [gun]: [current] -> [next] rounds | [gun]: [current] rounds now; [next] after this purchase. |
| Reward title | CHOOSE AN AUGMENT | Choose an Augment |
| Reward summary | Before wave [wave] / [total] \| [type] | Before wave [wave] of [total] · Titan: [Titan name] |
| Reward counts | Defense [n] \| Mobility [n] \| Firepower [n] \| Core [n] | Defense: [n] · Mobility: [n] · Firepower: [n] · Core: [n] |
| Pilot reward note | Passive pilot augment. Retained across Titan changes. | Pilot augment. You keep it when you change Titans. |
| Reward category change | [Category]: [count] -> [count+1] | [Category] augments: [count] now; [count+1] after choosing this. |
| Reward back footer | #B_BUTTON_BACK / #BACK | Back |
| Owned heading | OWNED AUGMENTS - [TYPE] | Owned Augments · [Titan name] |
| Empty ownership | OWNED AUGMENTS - NONE | You do not own any augments yet. |
| Owned-list scrolling | UP/DOWN: SCROLL | Up/Down: scroll |
| Inactive ownership | (inactive) | Inactive on this Titan |
| Assigned ability key | [name] [[key]] | [name] · Key: [key] |
| Solo title | FRONTIER DEFENSE EXPANDED | Frontier Defense Expanded |
| Map label | MAP | Map |
| Difficulty label | DIFFICULTY | Difficulty |
| Map selector title | CHOOSE MAP | Choose a Map |
| Difficulty selector title | CHOOSE DIFFICULTY | Choose a Difficulty |
| Difficulty options | Easy; Regular; Hard; Master; Insane | Easy; Regular; Hard; Master; Insane |
| Start button | Start New Run | Start New Run |
| Resume button | Resume previous run | Resume Previous Run |
| Back/cancel buttons | Back; Cancel Start; #CANCEL; #OK; #YES | Back; Cancel Start; Cancel; OK; Yes |
| Starting state | Starting match... | Starting match... |
| Checking state | Checking saved run... | Checking your saved run... |
| Start cancelled | Start cancelled. | Start cancelled. |
| Unreadable run | Saved run could not be read. Existing files were preserved. | Could not read your saved run. Your saved files were kept. |
| Unsupported run | Unknown saved run format. Existing files were preserved. | This saved run uses an unsupported format. Your saved files were kept. |
| Replace title | REPLACE SAVED RUN? | Replace Your Saved Run? |
| Replace message | Starting a new run replaces the previous run. Permanent progress is kept. | Starting a new run replaces your saved run. Your earned XP, credits, unlocks and loadouts are kept. |
| Replacement failure | Replacement could not be verified. The previous run was kept. | Could not replace your saved run. Your previous run was kept. |
| No resumable run | No valid unfinished run is available. Existing files were preserved. | There is no saved run you can resume. Your saved files were kept. |
| Resume summary | Resume wave [wave] on [map] | Resume wave [wave] on [map]. |
| Resume title | RESUME PREVIOUS RUN? | Resume Your Saved Run? |
| Save changed | Saved run changed or could not be validated. Select Resume again. | Your saved run changed or could not be checked. Select Resume again. |
| Invalid selection | Choose an installed FD map and difficulty. | Choose an available Frontier Defense map and difficulty. |
| Invalid port | Invalid local port. Set fd_solo_port to 1024-65535. | The local port must be between 1024 and 65535. |
| Port restart | Port changes need a restart. Update your launch port before restarting Northstar. | Restart Northstar to use the new local port. |
| Launch failure | Match did not start. Check the local port and Northstar logs, then try again. | The match could not start. Check the local port and Northstar log, then try again. |
| LAN title | FRONTIER DEFENSE / LAN | Frontier Defense · LAN |
| LAN join details | Direct connect: [address]<br>Friends need the same FD mods.<br>Console: connect [address] | Join address: [address]. Friends need the same Frontier Defense mods. In the console, enter: connect [address] |
| LAN address missing | LAN address could not be detected. Set fd_solo_lan_hint to this PC's LAN IPv4 address.<br>Port: [port] | Could not find this PC's LAN address. Set fd_solo_lan_hint to this PC's local IPv4 address. Port: [port]. |
| Host leave title | END LOCAL MATCH? | End This Match? |
| Guest leave title | LEAVE MATCH? | Leave This Match? |
| Host consequence | This ends the match for everyone. | This ends the match for everyone. |
| Guest consequence | The host's match continues. | The match continues for the host and other players. |
| Solo exit explanation | Save during combat restarts this wave. Resume gives you a fresh Pilot with zero Titan meter. Permanent progress is kept. | Save during a wave to restart that wave later from its beginning. Save between waves to keep your current choices. Resume starts you as a new Pilot with an empty Titan meter. Your earned XP, credits, unlocks and loadouts are kept. |
| Abandon button | Leave and abandon | Abandon Run and Leave |
| Save exit button | Save and leave game | Save Run and Leave |
| Save wait title | SAVING AND LEAVING... | Saving Your Run... |
| Abandon wait title | ABANDONING MATCH... | Abandoning Your Run... |
| Exit wait message | Verifying permanent progress and the run record. Please wait. | Saving your progress and checking the saved files. Please wait. |
| Leave failure title | COULD NOT LEAVE MATCH | Could Not Leave the Match |
| Saving unavailable | Local saving is unavailable. You are still in the match. | Saving is unavailable. You are still in the match. |
| Solo saving restriction | Save/resume currently supports a solo local match. | You can save and resume only a solo local match. |
| Match not ready | Wait for the match to finish loading before leaving. | Wait for the match to finish loading, then try leaving again. |
| Save failure | Save failed. You are still in the match; the last valid files were kept. | Could not save. You are still in the match. Your last saved files were kept. |
| Save exception | Save failed. You are still in the match; existing files were preserved. | Could not save. You are still in the match. Your saved files were kept. |
| Finished-run failure | Finished-run save failed. Automatic exit was stopped; use Leave to try again. | Could not save the end of your run. You are still in the match. Use Leave to try again. |
| Profile load failure | Local profile could not load. Existing files were preserved. | Could not load your saved progress. Your saved files were kept. |
| Profile rejected | Local profile was rejected. Existing files were preserved. | Your saved progress could not be read safely. Your saved files were kept. |
| Progress write failure | Permanent progress could not be saved. Stay in the match and retry saving. | Could not save your progress. Stay in the match and try saving again. |
| Loadout failure title | LOADOUT SAVE FAILED | Could Not Save Your Loadout |
| Loadout failure message | Your edits are still pending. Reopen a Pilot loadout menu or edit again to retry. Existing saved files were kept. | Your changes have not been saved yet. Reopen a Pilot loadout menu or make another edit to try again. Your previous saved files were kept. |
| Resume arrival | Resumed wave [wave]. Fresh Pilot; Titan meter starts at zero. | Resumed wave [wave]. You start as a new Pilot with an empty Titan meter. |
| Older resume arrival | Resumed after wave [completed]. Call your Titan normally. / Resumed after wave [completed]. Titanless. | Resume arrival should use the single message above. Do not promise an immediately available Titan. |
| Old checkpoint saved | Wave-end checkpoint saved. | Wave saved. |
| Old checkpoint failed | Checkpoint write not verified. Check server log. | Could not confirm the save. Check the server log. |
| Aegis gained | [type] earned Aegis rank [rank]. Applies to new drops. | [Titan name] reached Aegis rank [rank]. The upgrade applies to your next Titan. |
| Not enough money | Not enough coins. | You do not have enough coins. |
| Buying unavailable | Buying requires a living pilot. | You must be alive and on foot to buy. |
| Upgrade bought | shared [stat] rank [rank]/5 | [Upgrade name]: [points]/5 points. |

## New catalog and information-board text

These messages are drafts for the planned rework, not currently displayed. Category Sidebar is selected; purchases use the player's shared Titan augment collection across all nine types. Compatibility affects active effects/counts, not a separate per-Titan purchase. There is no separate buy button for collection bonuses. Use only one current-bonus sentence in the sidebar, without extra explanations or next-milestone prompts.

| Where | Proposed wording/template |
| --- | --- |
| Catalog help | Choose an augment to view its effect and price. |
| Price | Price: [price] coin(s). |
| Augment price | 750 coins, including testing mode. |
| Buy button | Buy Augment |
| Already owned | Owned |
| Missing prerequisite | Requires [augment name]. |
| Combo blocked | You already own a Pilot combo. You can choose only one per run. |
| Inactive item | Inactive on [Titan name]. |
| Shared ownership help | Your Titan augments stay with you when you change Titans. Each Titan uses the augments that work with it. |
| Added Titan controls | Use the assigned key: 1–9, then Shift+1–9. Your normal abilities stay available. |
| Pilot controls | Use keys 4 and 5 for your Pilot combo. Your normal tactical stays available. |
| Titanless restriction | Titan augments are inactive while you are Titanless. |
| Count label | [count] owned |
| Fresh availability help | All nine Titans are available from the start in Frontier Defense Expanded. |
| Support-item availability | Sentries and Harvester Shield Boost are available from the start. |
| No-save button behavior | No Resume button or empty-row text when there is no resumable run. |

## Ability and temporary-effect HUD

| Where | Current wording/template | Proposed wording/template |
| --- | --- | --- |
| Added ability ready | [key] [ability]: READY | [key] [ability]: Ready |
| Added ability in use | [key] [ability]: ACTIVE | [key] [ability]: Active |
| Added ability recharging | [key] [ability]: [seconds]s | [key] [ability]: Ready in [seconds] seconds |
| Encore ready | Core: ENCORE READY | Encore ready |
| Stored Core charge | Core charge: [percent]% | Core charge: [percent]% |
| Flight active | [key]: FLIGHT [seconds]s \| press again to descend | [key] Flight: [seconds] seconds left. Press again to descend. |
| Flight cooldown | [key]: FLIGHT [seconds]s cooldown | [key] Flight: Ready in [seconds] seconds. |
| Wall active | [key]: WALL [seconds]s active | [key] Particle Wall: [seconds] seconds left. |
| Wall cooldown | [key]: WALL [seconds]s cooldown | [key] Particle Wall: Ready in [seconds] seconds. |
| Flight/Wall ready | [key]: FLIGHT READY / [key]: WALL READY | [key] Flight: Ready / [key] Particle Wall: Ready |
| Temporary buff countdown | [BUFF NAME] [seconds]s | [Buff name] · [seconds] seconds left |
| Slipstream available but not sprinting | SLIPSTREAM [seconds]s SPRINT | Slipstream · [seconds] seconds left · Sprint to use |

Current temporary-effect labels use Slipstream, Shield Gate, Emergency Thrusters, Core Guard, Overdrive, Extended Operation, Borrowed Flight, Particle Wall, Borrowed Heat Shield and Borrowed Vortex Shield, plus **Stim**, **Cloak** and **Phase Shift**. Proposed labels use **Northstar's Flight**, **Tone's Particle Wall**, **Scorch's Heat Shield** and **Ion's Vortex Shield** for those renamed entries. They share the countdown pattern above and have no separate longer tooltip today.

## Text removed with curses and the paid random offer

| Current text/template | Planned treatment |
| --- | --- |
| REROLL CURSE: [price] | Remove. |
| REROLL OFFER: 1 | Remove. |
| BUY AUGMENT: [price] | Replace with each catalog item's price and Buy Augment. |
| Sold. Reroll for a new offer. | Replace with Owned. |
| Curse: [curse] | Remove. |
| Next wave: [curse] | Remove curse preview. |
| Curse reroll: between waves, Medium+. | Remove. |
| Heavy Magazines: reload speed -20% | Remove. |
| Heavy Chassis: Titan dash speed -20% | Remove. |
| Fragile Shields: max Titan shield -20% | Remove. |
| None | Remove when used as the curse label. |
| Curse changed. Effect starts with next wave. | Remove. |
| Status command suffix: \| curse [curse] | Remove curse suffix from the status command. |

## Review notes

- Current Pilot reward text incorrectly calls all four Pilot augments passive. Only Battery Raider is passive; the three combos add active abilities.
- The Pulse/Holo augment's current name says Phase Embark, but installed code grants Fast Embark. The proposed description says Enter your Titan faster. An optional name correction is **Pulse Blade + Holo Pilot + Fast Embark**; this is not approved.
- The player requested only the first descriptive sentence, without appended explanations. Important restrictions, timers and exceptional Core behavior still belong in the mechanics plan and any separate requirement/status fields; shortening text does not remove those gameplay rules.
- Combat Strafe's planned reduction is 50%, replacing the installed 25%. Vector Thrusters' planned dash-distance increase is 40%, replacing the installed 20%. These changes are recorded for later implementation; the current column remains unchanged.
- Core Aftershock's current 400-unit radius stays unchanged; the draft says nearby enemies. Its full current wording remains above for comparison.
- Timed-Core wording needs to fit both ordinary timed Cores and Monarch/instant Cores. Encore's gameplay still uses half normal duration, not half the previous extended duration. Monarch still adds 50% of maximum shields, capped at full; it does not set shields to 50%.
- The proposed Pilot upgrade sentence retains the three-charge limit, but the per-point charge display must follow the implemented charge calculation. Do not invent a charge at every point.
- Category Sidebar is selected, with counts/progress markers and one current-bonus sentence per category. The extra Titan/Pilot footer and next-milestone prompts are removed.
- New Resume/availability text reflects the agreed future rules; it is not evidence that those changes are installed.
- The legacy paid-acquisition path closes the shop. Keeping it open for repeated catalog purchases remains a UI implementation choice to review.
- Error messages retain the needed action. Only troubleshooting messages use technical names such as a console command, port or IPv4 address; ordinary augment/shop text does not.
- Do not promise deployed Arc Trap restoration or equipment retention through retries until those rules are agreed and implemented.

## Source references

- [Main augment names and descriptions](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_shared.nut)
- [Owned-list descriptions](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_tab.nut)
- [Shop and reward text](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/ui/fd_rl_menu.nut)
- [Milestone messages and purchase feedback](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_server.nut)
- [Solo menu and dialogs](../../R2NorthstarSoloFD/mods/Local.FDSolo/mod/scripts/vscripts/fd_solo.nut)
- [Save/Resume feedback](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_checkpoints.nut)
- [Profile and loadout feedback](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_profile.nut)
- [Added ability HUD](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_powers.nut)
- [Flight/Wall HUD](../../R2NorthstarSoloFD/mods/Local.FDPowers/mod/scripts/vscripts/fd_powers.nut)
- [Temporary-effect HUD](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_buffs.nut)

