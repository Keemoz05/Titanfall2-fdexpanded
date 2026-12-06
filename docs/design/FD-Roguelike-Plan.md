# Current run plan

Open `NorthstarLauncher.exe`. Use the Frontier Defense Expanded menu.

- [Runs and profiles](FD-Run-Rules.md) sets the start, Retry, save and economy rules.
- [Shared builds](FD-Build-Rules.md) sets ownership, rank and borrowed-power rules. See the [augment catalog](FD-Augment-Catalog.md) for effects.
- [Evolution trials](FD-Evolution-Trials.md) sets damage goals by difficulty. See [special Evolution rules](FD-Evolution-Effects.md) for Ion, Monarch, Northstar and Tone.
- [Rival Champion proposal](FD-Rival-Champion-Proposal.md) would replace damage trials with a Rival Titan that drops an Evolution Core. Not approved for coding.
- [Multiplayer proposal](FD-Multiplayer-Proposal.md) plans co-op for up to four players over LAN and the internet: join flow, scaling values and risks. Not approved for coding.
- [Monarch and Multi-Target Missiles proposal](FD-Monarch-Rework-Proposal.md) lists design options for review.
- [Better Titan Kits proposal](FD-Better-Kits-Proposal.md) reworks 11 Titan kits as a sixth local mod. Approved and coded; needs a player test.
- [Pilot equipment](FD-Pilot-Equipment.md) sets movement, Backup and Wingman rules.
- [Friendly units](FD-Unit-Catalog.md) covers Titans and drones. See [infantry rules](FD-Infantry-Rules.md) for purchases, resupply and saved squads.
- [Interface rules](FD-UI-Proposals.md) records the current layout.

Edit the live source in `R2NorthstarSoloFD/mods`. Keep all six local mods and the three locked upstream FD mods. Record upstream changes in the [override manifest](../../manifests/dependency-overrides.json).

Use fresh test copies under `.fd-preparation/testing`. Keep results under `.fd-preparation/test-results`. Remove each test copy. Stop only the processes the test starts.

See [remaining work](FD-Roguelike-TODO.md) for open checks. Follow the [working rules](../../AGENTS.md) for commits, packaging and uploads.
