# Controls and launch

Open **NorthstarLauncher.exe** → **Solo Frontier Defense** → Map → Difficulty → Start.
Starts are fresh; native wave retries keep live run state. Exit/Postmatch return
reopens selection. Old dedicated/manual/baseline launchers and fallback profiles
have been removed.

- Added Titan powers: assigned number keys **1–9**, shown in augment UI.
- Native abilities: normal controls, retained separately from add-ons.
- **Tab:** native scoreboard plus the equipped-augment strip.
- **Armory:** reopen pending cards, then buy upgrades once the reward is chosen.
- **Pause → LAN address:** host connection information. A guest with matching
  mods enters `connect ADDRESS:PORT` in the console. Second-PC play remains manual.

The default port is 37016. Close an old dedicated server normally before direct
launch. Edit both `-port` and `+hostport` in `ns_startup_args.txt` and restart to
change the normal port. Direct launch bypasses the optional shortcut's preflight.
Public listing is disabled, but the UDP socket is not restricted to loopback.

Console diagnostics: `cmd fd_titan_status`, `cmd fd_test_status`, `cmd fd_rl_status`,
`cmd fd_power_status`. `cmd fd_test_titan` is a test helper, not needed for normal play.
Old player-bot commands are retired. Restart after source/config changes.

See [optional launch preflight](../launchers/README.md) for the shortcut helper.
