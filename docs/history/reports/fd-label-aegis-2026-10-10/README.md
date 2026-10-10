> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Native labels, Aegis descriptions and resolution - 2026-10-10

Installed: Local.FDRoguelike 0.5.5 and local TitanFramework changes. The user still saw BUTTON on seven native rows and an Aegis description cut off near Back. The screenshot also paired Archon's header with Brute4's Barrage Core Gliders text.

- Label native slots explicitly: Ion, Scorch, Northstar, Ronin, Tone, Legion and Monarch. Initialize them alongside the custom rows and reapply on open/update. The old updater required a nonnull UI player before setting labels; that early return could leave the resource template's BUTTON text. Names no longer depend on that object or stale cached aliases. Existing Titan indices, focus, selection and kits remain intact.
- Keep the existing Aegis rank bar/icons. Work around the compiled RUI description position with a native wrapped title/description panel at logical x1020/y300, width780/height260. This places text to the right of kits and above the footer. Preserve full registered descriptions and real unlock requirements, including Brute4's Placeholder prefix.
- Keep the compiled rank display compact and clear its old description fields. Clear the wrapped text on loss of focus, Titan changes or switching away from FD mode. Both selection lists and actual kit editors route child icon hover to the same text helper. The editor reads the type being edited.
- Set `setting.defaultres=1920` and `setting.defaultresheight=1080` in the existing OneDrive Documents video config. Preserve window mode and other settings. Add `-w 1920 -h 1080` to the normal combined launcher's client arguments so an older running game writing its previous resolution on exit cannot override the next normal launch.

Native SERVER/UI/CLIENT fixture `labels-aegis05` passed at 1920x1080 with no compile/script errors. It checks real description controls, bounds above the footer, clearing, the exact registered editor child-icon hover handler and text content for all 14 custom upgrades, plus existing selection/Back/reward/Tab regressions. Final logs and status are beside this report. Launcher syntax and saved resolution values also passed inspection. Existing Arc Cannon KeyValues/listen-server framework command warnings remain.

The first bounds check passed. A later run reached the map too late for the old fixed delay; the runner now waits for an explicit fixture result within 75 seconds. Programmatic icon focus did not remain on the requested icon across frames, so the final check invokes the same registered hover handler directly. Real mouse/controller hover and rendered row names remain manual; startup/model checks cannot establish them. Restart both server and game through the normal launcher; confirm all nine names and all seven descriptions for each custom Titan in the user's game.

Backups: `.fd-preparation/backups/fd-label-aegis-20261010`, including the prior video config. Reproduce with `.fd-preparation/staging/Test-FDNativeUI.ps1 -Label <unique> -Refresh -Client -NoUI -Phase skip`. It uses isolated profiles/ports37017/37019 and stops only its exact task-owned processes. No diagnostic code is installed in active mods. Checkpoint saving/loading remains paused.
