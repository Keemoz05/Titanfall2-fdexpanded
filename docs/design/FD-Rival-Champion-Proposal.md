# Rival Champion proposal

Status: **proposal only; not approved for coding.** It would replace the damage
trials in [Evolution trials](FD-Evolution-Trials.md). Monarch keeps its Core 6
path.

## Idea

When you pilot a supported Titan without its Evolution, an enemy Titan of the
**same chassis** drops in during a later wave. It has gold trim and already uses
that Titan's Evolution. Defeat it and it drops a purple **Evolution Core**. Bring
the Core to your Titan to fully restore its health and shields and unlock the
Evolution.

Supported chassis: Ronin, Legion, Ion, Northstar, Tone and Scorch. Brute4,
Archon and Monarch get no Rival.

## How a Rival works

- **When it appears.** One Rival per player who needs one, at most one per wave.
  It drops 30–60 seconds after the wave starts, never in the first wave. An
  announcement names it: "Rival Northstar inbound."
- **What it fights.** It hunts the player whose chassis it copies (Titan or
  Pilot) and ignores the Harvester. Other players can help kill it.
- **How it looks.** A gold outline only for its target player, the native
  Titan name plate with "Rival", and a minimap icon.
- **Its Evolution.** It uses the passive Evolution effects that work without
  player keys, for example faster sword swings, Flight Core clusters, faster
  Tone rockets and thermite shield regen. Key-driven effects (Nuclear Supershot,
  Legion shotgun mode, Ion hover) are left out unless an NPC version is built.
- **If it survives the wave.** It leaves with the wave's end and drops again
  next wave at full health. You lose nothing.

## Evolution Core

- Looks like a Titan battery with a purple glow and purple outline. Start from
  the native amped-battery effect, tinted purple.
- A Pilot carries it and installs it like a battery. Your own Titan can also
  collect it by walking over it, so you need not disembark mid-fight.
- On install: full health and full shields, and the Evolution unlocks if the
  Titan's chassis matches the Rival. Any other Titan only gets the full heal.
- It stays on the ground for 60 seconds with a minimap icon, then fades. If it
  fades unused, the Rival returns next wave.
- The Evolution still lasts until that Titan is destroyed, as now.

## Balance across difficulties

FD already lowers normal enemy Titan health on Easy (−5,000) and Regular
(−2,500) and sets AI aim by difficulty. Rival health is a multiple of that
difficulty's normal enemy Titan, so the native scaling carries over.

| Setting | Easy | Regular | Hard | Master | Insane |
| --- | --- | --- | --- | --- | --- |
| Health vs normal enemy Titan | 1.5x | 2x | 2.5x | 3x | 3.5x |
| Evolution effects | None | Passive | Passive | Passive | Passive |
| Starts with Core ready | No | No | No | Yes | Yes |
| Earliest wave | 2 | 2 | 2 | 3 | 3 |
| Coins on kill | 100 | 150 | 200 | 250 | 300 |

These are starting values. Main tuning knob: health. Second knob: Core ready on
drop. Aim stays native.

Things to watch in play:

- **Pressure stacking.** A Rival on Insane lands on top of a full wave. If that
  is too much, delay it until the wave's enemy count drops below half.
- **Weak finishers.** Scorch and Tone may need longer fights than Ronin. Tune
  per chassis only if testing shows a large gap.
- **Co-op.** Several players need several Rivals. Keep one per wave and queue
  the rest.

## Open decisions

1. If the Rival survives the wave: leave and return next wave (proposed), or
   count it as a wave enemy so the wave cannot end without killing it?
2. Retry: keep an Evolution earned in the failed attempt (matches current
   trials, proposed), or remove it like other failed-attempt earnings?
3. Should the Rival hunt only its matching player (proposed), or attack the
   Harvester like a normal enemy?
4. Purple Core: is a purple outline plus tinted amped glow enough, or is a
   custom effect wanted?

## Technical notes

- Spawn with the native NPC Titan path used for friendly Titans, on
  `TEAM_IMC`, with the chassis loadout and a `fdrl_rival` target name.
- FD ends a wave when its enemy count reaches zero. An uncounted Rival must be
  removed at wave end (decision 1).
- Evolution checks are tied to a player's run today. Add a Rival flag so the
  passive effects also apply to the Rival.
- The Core is a native `item_titan_battery` with its own flag, so native carry,
  install, throw and death rules still apply.
- Saves record whether a Rival is due, not the live Rival.
