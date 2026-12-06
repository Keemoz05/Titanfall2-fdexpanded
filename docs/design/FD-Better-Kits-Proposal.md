# Better Titan Kits proposal

Approved for coding on 2026-12-06. Parts 1 and 2 are coded and need a player test.
This records the decisions from the 2026-12-06 review.
The ideas come from R3eech's video "Fixing the Worst Titan Kits" (TF Thursday #67).

## Scope

- Ship as a sixth local mod, `Local.FDBetterKits`. FD Expanded requires it and always turns it on. There is no setting to turn it off.
- Works only in Frontier Defense for now. Keep the code ready to open to every mode later.
- Only a player's own Titans use the reworked kits, whether the player pilots the Titan or it runs as their Auto-Titan. Enemy IMC Titans and Command Centre Titans keep stock kits.
- Kits not listed below stay stock.
- Reworked kits keep their stock names. Only their descriptions change, in one or two short sentences. This is an exception to the rule that stock Kit text stays unchanged; AGENTS.md records it. The new text shows in every mode, even though the effects work only in FD.
- The first version uses the video's numbers, with the changes below. Tune them after the player test.
- Kits change only the chassis's own weapons and abilities. Borrowed powers (Fire Wall, Phase Dash and others) and Backup guns stay stock.

## Kits

| Kit | Agreed effect |
| --- | --- |
| Assault Chip | Embarking stays allowed. The Titan gets an extra half health bar and keeps it when you embark. While it is an Auto-Titan, it gets the Shield Recovery effect; owning Shield Recovery adds nothing more. It uses only its native abilities and Core, not borrowed powers. FD Expanded Auto-Titans already use their Core. Batteries still work. There is no mark-target order. |
| Lightweight Alloys | Keep the move speed while spun up. Add 50% faster spin-up, 30% faster reload and 30% faster Power Shot. The spin-up bonus adds to the fire-rate rank's: at most twice as fast. |
| Bulwark | Keep double Gun Shield health. You can melee with the shield up. The shield uses a resource bar, as Vortex does, and covers down to the feet. When it breaks, wait for a full recharge. If it breaks while your dash is on cooldown, you get the dash back. Gun Shield counts toward the one-held-shield limit. |
| Burst Loader | Remove the hidden fire rate cut of about 24%. Add 25% fire rate. Each trigger pull fires a 3-round burst, with no charge-up while aiming. The magazine gets 6 more rounds: 18, or 30 with the Aegis rank, before magazine ranks. |
| Pulse Echo | Sonar Pulse gets 2 charges, 50% more range, and sticks to moving targets. Remove the second ping. The first ping starts about 2 s later. Stacks with Tone's Aegis sonar upgrades. |
| Enhanced Tracker Rounds | New effect (video name: Enhanced Splasher Rounds). The 40mm gets the larger Splasher blast and 20% more direct-hit damage. Crits still place two tracker marks. If Tone also has the Splasher Aegis rank, that rank adds 25% more blast radius instead. |
| Ricochet Rounds | Remove the hidden 50% slowdown on bounced pellets. Pellets bounce twice and pierce enemies. No back-shot crits. |
| Phase Reflex | New effect (video name: Phase Engage). Doomed Ronin no longer phases on its own. Each phase reloads the Leadwall and resets Dash, Arc Wave and Sword Block. Borrowed powers keep their cooldowns. Sword Core does not phase. Ronin's Aegis 2 phase charges stack. |
| Fuel for the Fire | 2 Firewall charges with the stock shorter cooldown, plus 1 extra Incendiary Trap. The wall does not block sight. |
| Scorched Earth | No Core gain meter. Flame Core ground fire lasts 5 s instead of 1 s, or 10 s with the Scorch Evolution. Thermite Launcher direct hits cut 1 s from Firewall, Incendiary Trap, Thermal Shield and dash cooldowns. |
| Refraction Lens | New effect (video name: Energized Capacitors). Keep the 5-way split. Split shots cost no energy. The magazine drops from 40 to 30. If Ion also has the cheaper split-shot Aegis rank, that rank restores the 10 rounds instead. |

## Overlaps with current systems

- **Aegis.** Aegis upgrades and kits stack. Two exceptions: the Tone Splasher rank and the Ion split-shot rank change as the table says. Legion's top Aegis rank keeps giving every stock Legion kit. Only the equipped kit is reworked.
- **Stat ranks.** Magazine ranks apply after the kit's change. Fire-rate ranks also shorten the Burst Loader pause and add to Lightweight Alloys' spin-up bonus.
- **Augments.** Shield Recovery is part of Assault Chip, as the table says. Combat Strafe and Lightweight Alloys stack. No kit changes Core gain, so Core Conduit and the Core category bonus are unaffected.
- **Evolutions.** The Scorch Evolution's extra 5 s of fire applies to Scorched Earth ground fire. Burst Loader, Enhanced Tracker Rounds and Refraction Lens raise damage, so Tone's 40mm trial and Ion's Splitter Rifle trial finish sooner. Trials still count only damage a player deals while piloting.

## Assault Chip AI (optional)

Add better Legion and Monarch Auto-Titan AI only if it is easy. The current Auto-Titan loop in `fd_rl_titan_ai.nut` already forces Core use every 0.5 s, so a small, low-risk addition is possible in the same place. Candidates, each needing approval:

- **Legion.** Fire Power Shot when the enemy is a Titan in range. Raise Gun Shield while taking Titan fire.
- **Monarch.** Use Rearm when two or more of its abilities are on cooldown. Use Energy Siphon on an enemy Titan when its own shields are low.

These apply only to the player's own Auto-Titan with Assault Chip. Drop any item that needs new pathing or behavior files.

## Build status

Part 1 (coded 2026-12-06, not yet player-tested):

- `Local.FDBetterKits` holds the script `fd_better_kits.nut` and the English kit text. Every 0.25 s it adds `bk_*` weapon mods to each player's Titan and Auto-Titan.
- The `bk_*` mods live in the FDRoguelike weapon files, because FDRoguelike already overrides those weapons: Predator Cannon, 40mm, Splitter Rifle, Leadwall, Firewall and Incendiary Trap.
- Assault Chip: +50% health that stays when you embark, and Shield Recovery as an Auto-Titan.
- Lightweight Alloys, Burst Loader, Enhanced Tracker Rounds, Refraction Lens, Fuel for the Fire charges, and Ricochet Rounds bounces and speed.
- Phase Reflex: no doomed phase; a phase reloads the Leadwall and resets dash, Arc Wave and Sword Block.
- Scorched Earth: 5 s ground fire (plus 5 s with the Evolution) and the 1 s cooldown cut on Thermite Launcher direct hits.
- Order fixes: Tone's Aegis 24-round magazine and the stock Firewall kit refill now come before the FD stat ranks, so magazine and cooldown ranks are no longer lost.

Part 2 (coded 2026-12-06, not yet player-tested):

- Bulwark: the Gun Shield bar is the shield's health. Raise it from 10% of the bar; press again to lower it. A full bar lasts 8 s if nothing hits it, and damage drains it faster. The bar refills at the stock rate (8 s), and cooldown ranks speed it up. If the shield breaks or runs empty, wait for a full bar; if your dash was on cooldown, you get it back. Melee works with the shield up. The shield radius grows from 105 to 150 so it reaches the feet; the shield effect keeps its stock size. While it is up, borrowed Particle Wall, Vortex and Thermal Shield are blocked.
- Pulse Echo: 2 charges (the second is ready at once; each refills at the stock rate). No instant ping: one ping 2 s after the shell lands, 50% wider (1,875 units), on the enemy it hit if that enemy is still alive. The HUD shows only one charge. Aegis duration and damage ranks still apply.
- Ricochet Rounds pierce: each pellet also hits the nearest enemy up to 600 units behind its target, for the same damage.
- Assault Chip AI (your own Auto-Titan only, at most one forced ability per second): Legion raises Gun Shield when an enemy Titan hits it and fires Power Shot at a visible enemy Titan within 3,000 units. Monarch uses Rearm when both its ordnance and defensive abilities are on cooldown, and Energy Siphon on a visible enemy Titan within 1,500 units when its own shield is below 30%.
- Gun Shield and Sonar Pulse use copies of the stock MP scripts in `Local.FDBetterKits/mod/scripts/vscripts/weapons`, with the changes marked "Better Kits".

Not done:

- Fuel for the Fire "no sight block": the wall's look comes from its particle effect, not from script, so this needs new art. Dropped for now.
- Scorched Earth Core meter: the stock kit has no meter code, so there is nothing to remove.

End-to-end test (2026-12-06): `tests/runners/Test-FDBetterKits.ps1` passed all 132 checks in one hidden Homestead match. It covers every kit above, the Assault Chip AI and a check that enemy Titans keep stock kits. Bugs it found and that are now fixed:

- A weapon can use at most 31 mods. The Alloys mods were past that limit and never applied, and they pushed Tone's Fire Rate ranks 4 and 5 past it too. Alloys now lives in the stock `pas_legion_spinup` mod, and Tone's unused magazine bits 6 to 8 are gone (`generate_shop_rework_assets.py` skips them).
- The Burst Loader mods were inside the generated "FD strafe" block, so the generator would have deleted them. They now sit just before it.
- Two mods that set the same value to fixed numbers cannot be used together. Ricochet Rounds now adds one bounce (`++1`) on top of the stock kit. Refraction Lens and the Bulwark broken state use `*0`, `--10` and `++180` in the same way.
- Bulwark: this ability's bar ignores the normal ammo setter, so it stayed full. It now uses the absolute setter. A half bar gives a half-health shield, and a break empties the bar.
- Scorched Earth: the cooldown cut never happened, because every Thermite hit is flagged as an explosion. It now triggers from the shell's first contact with an enemy.
- Legion Assault Chip AI no longer tries Power Shot while the cannon reloads.
- FD Expanded (outside this mod): Resume left the old Auto-Titan body in the world after you got in, and friendly Titan AI could hit a script error on it. Resume now removes the body, as stock does.

Changes from the plan:

- Lightweight Alloys changes the stock kit mod. With Fire Rate rank 5, spin-up is 0.44× stock (2.25× faster), a bit past the planned "at most twice as fast". The bonus applies wherever this mod's weapon files load, not only in FD; NPC Titans have no kits.

Still needs player testing: how each kit feels, Bulwark melee with the shield up (the test cannot read melee state), the Pulse Echo HUD, Assault Chip AI in real waves, Resume with a Titan, and LAN.

Known issue outside this mod: Legion's stock `pas_legion_weapon` magazine (140) comes after the FD magazine ranks in the Predator Cannon file, so Enhanced Ammo may lose those ranks.
