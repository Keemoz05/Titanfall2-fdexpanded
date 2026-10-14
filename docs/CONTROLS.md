# Controls and launch

Open **NorthstarLauncher.exe → Solo Frontier Defense → Map → Difficulty → Start**.
Starts are fresh; retries keep live state. Verified host exits return to the main menu.

- Titan add-ons: **1–9**, then **Shift+1–9**; native abilities keep their controls.
- Pilot add-ons: **4/5**, alongside the normal tactical.
- Pilot weapons: **1/2/3**, wheel or **F1/F2/F3**. Shift does not change Pilot slots.
- Titan weapons: wheel or **F1/F2/F3**. Titan **1–9** remain added powers.
  F1 replaces the loadout shortcut.
- Pilot and Titan wheel steps visit every regular gun in both directions and wrap,
  including the Pilot Anti-Titan gun and rapid steps. Native Core locks and borrowed
  carriers block switching. Gun selection uses native input and retains inventory.
- **Save and leave game / Leave and abandon:** show a waiting dialog while records
  are verified, then return to the main menu. Failures show a dialog and keep the
  match open. Save keeps a checkpoint; Abandon ends the run and keeps permanent progress.
- **Tab**, **Up/Down:** scoreboard and scrolling owned-augment list.
- **Armory:** reopen pending cards; each card has one free icon reroll per opening.
  Claiming any card uses the wave reward. Buy after choosing it.
- Reward selection ignores **Space**. Use a fresh mouse click, **Enter** or
  controller confirm after opening; held input cannot claim or reroll.
- Shared purchases/keys/cooldowns persist across types; Tab marks incompatible
  ownership inactive. Each upgrade point currently costs 1 coin for testing, with five points per row
  (normal price: 400).
- **Pause → LAN address:** guests with matching mods use `connect ADDRESS:PORT`.
  Second-PC play needs player testing.

Default port: 37016. Close old servers normally. To change it, edit both `-port`
and `+hostport` in `ns_startup_args.txt`, then restart. Public listing is disabled;
the UDP socket is not loopback-only. Direct launch bypasses optional preflight.

Diagnostics: `cmd fd_titan_status`, `cmd fd_test_status`, `cmd fd_rl_status`,
`cmd fd_power_status`. `cmd fd_test_titan` is an optional test helper. Restart after
source/config changes. Retired bots, fallback profiles and old launchers stay removed.
See [optional preflight](../launchers/README.md).
