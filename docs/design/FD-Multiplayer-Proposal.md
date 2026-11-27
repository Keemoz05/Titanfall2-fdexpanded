# Multiplayer proposal

This page plans co-op for up to four players over LAN and the internet. The
user's decisions are recorded below. The numbers are starting values for the user
to judge, duo first.

**Status.** Steps 1 to 6 are built and wait for a player test. In game,
multiplayer is marked **W.I.P** and only local network (LAN) play is supported
for now. The FD menu has one **Multiplayer (W.I.P)** button that opens **Host
Match** (one Host Game button) and **Join Match** (host address and port). The
share address box was removed; Tab shows this PC's local address. The Tailscale
guide below is kept for later. What is built:

1. Solo and Multiplayer start, Join Multiplayer Game, the share address, the Tab
   join line, refused solo joins, the four-player cap and no run saves.
2. Command Centre for everyone: Titans, Kits, orders, Self Destruct, infantry
   orders and upgrades. "Bought by" on Titan rows. One Mortar Hunter squad per
   team that anyone can repair.
3. Normal retries in multiplayer, start coins, the larger team wave bonus,
   late-join coins and a Retry baseline for mid-wave joiners.
4. Enemy health, shields and damage scaling, new Harvester values, enemy Titans
   always walk in multiplayer, and smaller trial goals.
5. Friends who press Continue on the end report see "Waiting for the host".
6. Player guide in the README and the Tailscale guide below.

While the Mortar Hunter buyer is away, another player directs the drones, and
Retry and new waves still rebuild them. Untested: all values, scaling feel, more
than one friend at once, and the end report on friends' screens.

## Decisions so far

- The host picks **Solo** or **Multiplayer** before starting.
- Players can join from anywhere on the internet, not only LAN.
- Multiplayer runs are not saved. Players finish the run or quit.
- Enemy stats scale with player count. Enemy numbers do not.
- Anyone can buy, change and order Command Centre units, including Self Destruct.
- Command Centre purchases belong to the match, not the buyer. They stay when the
  buyer leaves.
- One Mortar Hunter squad (four drones) and one infantry squad per team.
- Fully Maxed profiles may join any match for now.
- No match password.
- Multiplayer uses the normal difficulty retries, not unlimited retries.

## What already works

- Local hosting. The server sends each player the address, and a dialog shows
  `connect IP:port`. Friends type it in the console.
- Each player has their own coins, augments, stat ranks, borrowed powers,
  Evolutions, Aegis and profile. Each client's permanent progress is written to
  its own PC.
- A player who leaves and rejoins the same live match keeps their run.
- The three Command Centre Titan slots are team-wide. Prices step 400 → 800 →
  1,200 by team count.

Host-only or solo-only today:

| Area | Now | Where |
| --- | --- | --- |
| Command Centre Titans, infantry, Mortar Hunters | Everyone (step 2) | [fd_rl_command.nut](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_command.nut), [fd_native_titans.nut](../../R2NorthstarSoloFD/mods/Local.FDNativeTitans/mod/scripts/vscripts/fd_native_titans.nut), [fd_rl_mortar.nut](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_mortar.nut) |
| Save and leave | Solo only | [fd_rl_checkpoints.nut](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_checkpoints.nut) |
| End-of-run report Continue | Host only; friends see a waiting message | [fd_rl_report.nut](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_report.nut) |
| Enemy scaling | Multiplayer only | [fd_rl_multiplayer.nut](../../R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_multiplayer.nut) |

The player-count table below describes the game before steps 2 to 4.

## Player-count effects in the game today

These are live today, read from the code. The active FD script is
[Northstar.Custom `_gamemode_fd.nut`](../../R2NorthstarSoloFD/mods/Northstar.Custom/mod/scripts/vscripts/gamemodes/_gamemode_fd.nut).

| Factor | Today |
| --- | --- |
| Enemy waves | Same number, health and shields for any player count. |
| Harvester damage taken | 0.25 × (players + 1), max 1.0: solo 0.5×, duo 0.75×, three or four 1.0× ([line 2349](../../R2NorthstarSoloFD/mods/Northstar.Custom/mod/scripts/vscripts/gamemodes/_gamemode_fd.nut#L2349)). |
| Enemy Titan speed | With fewer than four players, normal enemy Titans walk. With four they sprint ([spawn_wave.gnut:1259](../../R2NorthstarSoloFD/mods/Northstar.Custom/mod/scripts/vscripts/mp/spawn_wave.gnut#L1259)). |
| Wave bonus | A fixed team budget of 2,400 split between players: solo 2,400, duo 1,200 each, trio 800, four 600 ([line 1241](../../R2NorthstarSoloFD/mods/Northstar.Custom/mod/scripts/vscripts/gamemodes/_gamemode_fd.nut#L1241)). |
| Other wave bonuses | 100 each for no deaths and a flawless wave. 100 to one MVP. |
| Kill coins | Paid to the killer only. |
| Titan meter | Fixed at the four-player rate for any player count. |
| Start coins | 500 per player, only in wave 1 preparation. Late joiners get none. |
| Mortar Hunters | Four drones per player, so up to 16. |
| Evolution trials and Aegis XP | Goals per player. Shared kills make them slower. |
| Ready | The wave starts early only when every player is Ready. |
| Retries | Unlimited on all difficulties. |

## Tailscale guide

The group's chosen way to play over the internet. Tailscale makes a private
network between your PCs, so it works behind CGNAT and on public Wi-Fi.

1. **Everyone installs Tailscale** from tailscale.com and signs in. Each friend
   uses their own account.
2. **The host shares their PC.** In the Tailscale admin console, open
   **Machines**, choose the host PC, then **Share** and send the link to each
   friend. Friends accept it. (Or the host invites friends into their own
   network.)
3. **The host finds their Tailscale address.** It starts with `100.` and is shown
   in the Tailscale app.
4. **The host starts the match.** Choose **Start Multiplayer Run** and enter
   `100.x.y.z:37015` (the Tailscale address) as the address to share.
5. **Friends join.** Choose **Join Multiplayer Game** and enter the same address.
6. **If it fails:** check that Tailscale shows the host as connected, and allow
   Titanfall 2 in Windows Firewall if Windows asks. A link through Tailscale's
   relay works but adds delay.

## Join flow

1. **Host picks Solo or Multiplayer.** Replace Start with **Start Solo** and
   **Start Multiplayer**. Resume Previous Run stays solo only.
   - Solo turns away anyone who connects: "This is a solo run."
   - Multiplayer never reads, writes or replaces the host's solo save.
2. **Host shares the address.** In Tab, add one line to the title row:
   `JOIN 192.168.1.20:37015 · PLAYERS 2/4`. Add a **Share address** field to
   multiplayer setup, so the host can show a public, VPN or tunnel address
   instead. The Tab line changes an approved layout, so it needs approval.
3. **Client presses Join Game.** It sits below Resume and opens one text box for
   `address:port`. Reuse the Northstar password dialog's text box. Check the
   format, remember the last address, then connect. Show clear errors: no reply,
   wrong mods or versions, match full, solo run.
4. **Client joins like normal FD.** Profile upload, Titan selection and the
   respawn dropship work as they do now.
5. **Join at any time.** Mid-wave joiners wait for the respawn dropship. Shop
   joiners spawn at once. Late joiners get catch-up coins (below).

## Internet play

**Can Northstar's servers help?** Not with the connection. The Northstar master
server lists servers and checks logins. It does not relay game traffic or get
through a home router. The host's game port must be reachable, or players must
share a private network.

### Ways to connect, ranked

Ranked by how likely each is to work and how easy it is. None is tested with this
mod yet. Rank 1 to 6 need no mod code; the Join box already takes any address.

| Rank | Option | Setup | Cost | Behind CGNAT | Notes |
| --- | --- | --- | --- | --- | --- |
| 1 | **Radmin VPN** | Every player installs it and joins one network by name and password | Free | Works | Simplest VPN for gamers. Windows only. Acts like LAN. |
| 2 | **Tailscale** | Every player installs it. The host shares their PC to friends' accounts | Free for small groups | Works | Very reliable. Falls back to Tailscale's relays when a direct link fails, with some added delay. |
| 3 | **ZeroTier** | Every player installs it and joins the host's network ID | Free for small groups | Works | Like Tailscale. The host approves each friend once. |
| 4 | **Hamachi** | Every player installs it and joins one network | Free for small groups | Works | Older and less reliable than the three above. |
| 5 | **playit.gg tunnel** | Host only. Friends install nothing | Free plan, paid extras | Works | Gives an address like `name.playit.gg:port`. Check that the free plan includes UDP. Adds some delay. |
| 6 | **Port forwarding** | Host, on their router | Free | **Fails** | Lowest delay. Official Northstar way. Public address can change. |
| 7 | **Public IPv6** | Host opens the router's IPv6 firewall | Free | Usually works | Every player needs IPv6. The game's `connect` may not accept IPv6. |
| 8 | **Own relay on a cheap cloud server** (WireGuard) | One technical player sets it up once | A few dollars a month | Works | Friends join the server's public address; it forwards to the host. Good for a regular group with a technical member. |
| 9 | **Rented Northstar dedicated server** | Someone pays for one and runs Northstar on it | Monthly | Works | Needs a "room leader" instead of a host player. Medium rework; see "Using Northstar itself". |

Mod features that could help, ranked by ease. These change the mod, so each
needs approval first:

| Rank | Feature | Effort | What it does |
| --- | --- | --- | --- |
| A | **Player guide page** for ranks 1, 2, 5 and 6 | Small | Step-by-step setup in the README or a doc. |
| B | **Show the public address** in the address screen | Small to medium | Looks up the host's public IP with Northstar's HTTP functions (still to check) and fills it in. Sends one request to an outside IP service. |
| C | **Short join code** | Small | Turns `ip:port` into a short code to read out. Only makes sharing easier. |
| D | **Northstar server browser listing** | Medium | Friends find the match by name. Still needs rank 6 or 7. Needs online login. |
| E | **Automatic router port mapping (UPnP)** | Hard | Needs a native Northstar plugin or a helper program. Only works on routers with UPnP on, and never behind CGNAT. |
| F | **Built-in relay or hole punching** | Very hard | Needs a helper program and a server we pay for and run. |
| G | **Steam relay, as HellForge does** | Very hard | Needs a native plugin, and every player must own the game on Steam. |

Not suitable: **Steam Remote Play Together** and **Parsec** stream one player's
screen, so friends share one game instead of playing as separate players.

The mod must not change routers, firewalls or VPN apps. The guide should explain
each option. Windows may ask the host to allow the game the first time.

### Port forwarding in detail

1. **Check for CGNAT.** Compare the WAN address on the router's status page with
   the address a "what is my IP" site shows. If they differ, or the WAN address
   starts with 100.64 to 100.127, the internet provider shares one address
   between customers. Port forwarding cannot work. Ask the provider for a public
   IPv4 address, or use a VPN or tunnel.
2. **Give the host PC a fixed local address.** In the router, reserve the PC's
   current local address (DHCP reservation), so the forward keeps pointing at it.
3. **Forward the port.** Forward **UDP 37015** from outside to the host PC's local
   address, port 37015. TCP is not needed. Keep the same outside and inside port.
   If Northstar starts with another `-port`, forward that number instead.
4. **Allow the game in Windows.** Windows Firewall asks the first time the game
   hosts. Allow it on the network type the PC uses.
5. **Share the public address.** Start Multiplayer Run and enter
   `public-address:37015` as the address to share. Most home addresses change
   from time to time, so check it each session. A free dynamic DNS name (such as
   Duck DNS) can stand in for the address. Name support in `connect` is untested.
6. **Test with a friend.** Many routers cannot connect to their own public
   address from inside, so the host cannot test it alone. UDP port checker sites
   are also unreliable, because the game only answers real game packets.
7. **Close it after.** Anyone with the address can join a multiplayer match until
   it is full. There is no match password. Remove the forward when you stop
   hosting.

### Public IPv6 in detail

IPv6 has no shared home address, so there is no port forwarding. Each device has
its own public address. Instead, the router's IPv6 firewall usually blocks
incoming traffic, and the host must allow it.

1. **Check that both sides have IPv6.** Run `ipconfig` and look for an "IPv6
   Address" that starts with 2 or 3. A test site such as test-ipv6.com also works.
   The host **and** every friend need working IPv6.
2. **Use the stable address.** Windows also lists "Temporary IPv6 Address"
   entries that change daily. Share the plain "IPv6 Address".
3. **Open the router firewall.** Allow incoming UDP 37015 to the host PC's IPv6
   address. Router menus call this an IPv6 firewall rule or pinhole. Some routers
   cannot do this.
4. **Allow the game in Windows,** as with IPv4.
5. **Share the address in brackets:** `[2001:db8::25]:37015`. The Join box
   accepts IPv6 with or without brackets.

**Unconfirmed.** We have not checked that Titanfall 2's `connect` command accepts
IPv6 addresses. Test it on LAN first: the host shares its IPv6 address and a
friend on the same network joins with it. If that fails, IPv6 is not an option.

**Recommendation.** Test Radmin VPN or Tailscale first with one friend. Then
write the player guide (feature A). Add the public address (B) only if players
use port forwarding.

## Proposed values (duo first)

### Coins

| | Solo | Duo | Trio | Four |
| --- | --- | --- | --- | --- |
| Start coins per player | 500 | 500 | 450 | 400 |
| Team wave bonus | 2,400 | 3,200 | 4,000 | 4,800 |
| Wave bonus per player | 2,400 | 1,600 | 1,333 | 1,200 |

- Team wave bonus: 2,400 plus 800 per extra player, split evenly. Today duo
  players get only 1,200 each while each one pays for their own build. Solo stays
  the same.
- Kill coins stay with the killer. No-death, flawless and MVP bonuses stay.
- **Late joiners** get the start coins, plus half of the wave bonuses already paid
  per player. Example: a duo joiner after wave 4 gets 500 + 4 × 800 = 3,700.
- Shared Command Centre prices stay team-wide: Titans 400 → 800 → 1,200,
  infantry 500, Mortar Hunters 1,000. The buyer pays from their own coins.

### Enemy stats

Enemies get a health and shield bonus when they spawn. Count the players present
at that moment. A player leaving does not lower enemies already alive.

| | Solo | Duo | Trio | Four |
| --- | --- | --- | --- | --- |
| Enemy health and shields | 1.0× | 1.6× | 2.2× | 2.8× |
| Enemy damage to players | 1.0× | 1.1× | 1.2× | 1.3× |
| Harvester damage taken | 0.5× | 0.6× | 0.7× | 0.8× |

- Health rises by less than 1× per player because shared units (three Titans,
  one drone squad, one infantry squad) do not grow with players.
- Apply it to all enemies, including Elite Titans and bosses.
- The Harvester row replaces today's 0.5 / 0.75 / 1.0 / 1.0. Tougher enemies
  already reach the Harvester more often, so a smaller step avoids double scaling.
- Make enemy Titans walk for every player count, so the step from three to four
  players stays smooth.

### Evolution trials

Multiply each trial goal by enemy health ÷ players: duo 0.8×, trio 0.73×, four
0.7×. Each player then needs about the same share of enemy health as in solo.
Aegis XP stays as is until the user judges it.

### Retries

In multiplayer, use the difficulty's normal retries: two on Easy to Master and
none on Insane, read from the playlist. When the team runs out, the match ends in
defeat and the run is over. Solo keeps unlimited retries.

## Command Centre for everyone

- Remove the host check on Titan buy, chassis, Kit, orders and Self Destruct, and
  on infantry orders and upgrades.
- Keep three Titan slots, one infantry squad and one Mortar Hunter squad per team.
  The Mortar Hunter card shows "Owned by team" after the first purchase.
- Two players can click the same row at once. Rows carry a revision number, so the
  second click fails with "This Titan just changed." Keep that.
- Show who bought each unit on its row.
- Purchases stay when the buyer leaves. Retry keeps them, as in solo.
- Anyone can repair the Mortar Hunters. The buyer keeps the Aegis credit.

## Blind spots

1. **Solo save safety.** Multiplayer must never touch the host's solo save.
   Clients must never touch their own solo saves either.
2. **Leaving.** Hide Save and leave in multiplayer. The host leaving ends the match
   for everyone. Flush each client's permanent progress before they disconnect.
3. **Retry after a mid-wave join.** Remove the joiner's earnings for that wave once,
   like everyone else's. Set the joiner's baseline when they join.
4. **Leaving players.** Their own powers and held shield leave with them. Team
   units stay. Their run stays on the server in case they rejoin.
5. **No profile.** Built: a friend with no usable profile is disconnected with a
   message instead of stalling wave preparation. A host with no profile leaves.
6. **Player identity.** Local play allows insecure login. A player with no real
   UID is tracked by name. Two players with the same name, or friends with a
   copied profile, collide. Today a copied profile throws an error. Show a clear
   message instead.
7. **Mod mismatch.** Every player needs the same mod versions. Show the version in
   the Tab line and in the join error.
8. **Host PC load.** The host runs all AI. Test on the slowest PC in the group.
   Watch for entity limit errors.
9. **Join traffic.** Each profile upload sends many small commands. Northstar
   limits these per second. Test three clients joining at once.
10. **Stacked effects.** Check team-wide effects from several players at once:
   auras, shield gifts, ally effects from Tone and Monarch Evolutions, and Particle
   Walls.
11. **Ready and AFK.** One idle player holds the wave until the countdown ends.
12. **Messages.** Team events reach everyone. Private events (not enough coins)
    reach one player.
13. **End of run.** Only the host can press Continue on the report. Clients must
    return to the FD menu cleanly.
14. **Player cap.** Native FD caps the summary screen at four players. Keep four.

## Suggested order

1. Solo/Multiplayer start, Join Game and the share address. Block joins in solo.
   **Built; needs a player test.**
2. Command Centre for everyone, with team caps.
3. Multiplayer rules: no save, normal retries, coin values, late-join coins.
4. Enemy scaling, Harvester values and trial goals.
5. Client checks for the shop, Tab, HUD and Evolutions.
6. Internet guide for players.

## Compared with HellForge (Helldivers 2)

HellForge runs Helldivers 2 against a local backend and joins friends through
Steam: friends list, invites and Steam's relay network. Its docs say there is no
port forwarding and no central server. Its docs do not confirm 8 players; the
lobby limit is the game's own.

What we can and cannot copy:

- **Steam relay, no port forwarding.** Not practical here. Northstar and
  Titanfall 2 do not use Steam networking, and many players own the game on the EA
  app, not Steam. Copying it means a native Northstar plugin or helper program
  that tunnels game traffic over Steam. That is a large separate project. A VPN
  (Tailscale, ZeroTier) or playit.gg gives the same result today.
- **Join from a friends list or invite.** Needs Steam or a server of our own.
  Not planned.
- **Refuse mismatched mods.** Northstar already refuses a join when required
  mods differ. Its auto-download only covers mods on Northstar's verified list.
- **Host leaving closes the match.** Same as ours.

## Open-source tools for port forwarding and CGNAT

None is tested with this mod. All of them carry plain UDP, which is what the game
needs.

| Kind | Projects | Needs a server we run? | Works behind CGNAT | Fit |
| --- | --- | --- | --- | --- |
| Mesh VPN (virtual LAN) | Tailscale (`tailscale/tailscale`), Headscale (self-hosted Tailscale control), ZeroTier (`zerotier/ZeroTierOne`), NetBird (`netbirdio/netbird`), EasyTier (`EasyTier/EasyTier`), Nebula (`slackhq/nebula`), n2n (`ntop/n2n`) | No for Tailscale, ZeroTier and EasyTier's public nodes. Yes for Headscale, Nebula and n2n | Yes; peer to peer first, relay when that fails | Best for friend groups. Every player installs it. |
| Reverse tunnel (public address for the host) | playit.gg agent (`playit-cloud/playit-agent`), frp (`fatedier/frp`), rathole (`rapiz1/rathole`) | playit: no. frp and rathole: yes, a small cloud server | Yes; the host connects out to the relay | Only the host installs it. frp and rathole can keep the public port at 37015. |
| Port mapping helpers | miniupnp (UPnP), natmap (`heiher/natmap`) | No | natmap only when every NAT layer is "full cone"; UPnP never | Unreliable. Not recommended. |
| Hole-punching and relay building blocks | Valve GameNetworkingSockets, pion (ICE/TURN), coturn, Epic Online Services P2P | Yes, signalling and relay servers (EOS hosts these for free) | Yes, with relay | Only for a native plugin. Very large project. |

## Open internet matchmaking

Matchmaking needs two things: a list where strangers find matches, and a host
they can reach. Only the second part runs into port forwarding and CGNAT.

1. **Northstar server browser (recommended).** Northstar's master server (Atlas,
   `R2Northstar/Atlas`) already lists public servers for free. The mod would list
   multiplayer runs (with `ns_report_server_to_masterserver` on) under a clear
   name such as "FD Expanded / Hard / 2/4". Join Multiplayer Game would show only
   FD Expanded matches, using Northstar's server list functions. Limits: hosts must
   be reachable on the same port (port forwarding, public IPv6, or a frp/rathole
   relay that keeps port 37015), and every player needs Northstar's online login.
   Players behind CGNAT can still join; they just cannot host. Effort: medium.
2. **Our own match list.** A small web service stores open matches, and the mod
   reads and writes it with Northstar's HTTP functions (Northstar 1.12+). Same
   reachability limits as option 1, plus a service we must run and pay for. Only
   worth it if the Northstar browser falls short.
3. **Relay for everyone (Epic Online Services P2P or GameNetworkingSockets).**
   Solves CGNAT and gives lobbies, like HellForge. Needs a native plugin that
   carries the game's traffic. Very large project, and a risk for every update.

## Using Northstar itself

The mod already runs on Northstar: the host's game is a Northstar listen server.
Northstar gives us the server software, the master server (server list, login and
password check) and the mod check at join. It does **not** carry game traffic
past a home router. Titanfall 2 sends game traffic straight from each player to
the server; the master server only lists servers and hands out login tokens. Every
public Northstar server is either port-forwarded or on a rented machine.

So there are two Northstar-native ways to join privately with a password:

1. **Listen server + Northstar server list + password.** The host's match is
   listed with a server name and `ns_server_password`, and friends join from the
   list with the password (Northstar already has a password screen). Still needs a
   reachable host: port forwarding, public IPv6, or a relay that keeps port 37015.
   Needs Northstar's online login. Whether the password also stops direct `connect`
   with insecure login is unchecked.
2. **Northstar dedicated server on a rented machine.** The server runs on a
   cloud machine with a public address, so CGNAT stops mattering for everyone.
   Players join with a password. Since multiplayer runs are not saved, this is a
   medium rework, not a large one:
   - Replace the 13 host-only checks (`NSIsPlayerLocalPlayer`) with a "room
     leader" (for example the first player to join).
   - Start the run from the server's settings (map, difficulty,
     `fd_solo_multiplayer 1`), and decide what happens after a win or defeat:
     restart setup or close.
   - Profiles already travel from each player's PC and are written back there, so
     permanent progress still works.
   - Costs a monthly server with enough CPU for FD's AI. Needs a copy of the
     game's server files on it.

## Private rooms with a password, through a relay

The user wants private joining with a password, not public matchmaking. A relay
for everyone can do this without changing the game, by using a mesh VPN whose
network name and secret act as the room name and password. **EasyTier** fits best:

- Every player runs EasyTier with the same `--network-name` (room) and
  `--network-secret` (password). Without the secret, nobody can reach the host.
- Players connect directly when they can. When that fails, traffic goes through
  a relay node: the free community nodes, or our own node on a cheap cloud
  server (`easytier-core --network-name ... --network-secret ...` with no `-i`).
- The host sets a fixed address with `-i 10.144.144.1`, so friends always join
  `10.144.144.1:37015`. Other players get an address on their own.
- Works behind CGNAT and needs no port forwarding.
- Windows: run as administrator for the virtual adapter. GUI apps exist
  (EasyTier, EasyTier Game). A `--no-tun` mode with `--port-forward` avoids the
  adapter, but would need a local port other than 37015, because each game copy
  already uses 37015.
- Licence: LGPL-3.0. Do not bundle it in the mod package; players install it.

Untested points: the game over EasyTier's adapter, the host showing its LAN
address instead of 10.144.144.1 (the share address box covers this), Windows
Firewall treating the adapter as a Public network, and delay through a far-away
community relay.

Other relay options, ranked:

1. **EasyTier room** (above). Free. Little or no mod code.
2. **ZeroTier or Tailscale.** Free. Friends are invited or approved by account,
   not by password.
3. **frp secret UDP (`sudp`).** Needs our own relay server, and every player
   edits a config file. Its docs for `sudp` were not found, so details are
   unconfirmed.
4. **Native plugin with Epic Online Services or GameNetworkingSockets.** Built-in
   room codes and relay, but a very large project. Not recommended.

Mod support that could follow, each needing approval: a player guide for EasyTier
rooms, and an "EasyTier room" choice in the Join screen that fills in
`10.144.144.1:37015`.

**More than four players.** Not planned. Native FD is built for four: the
post-game summary is capped at four because more crashes it, the respawn dropship
holds four, and the Harvester and wave payout formulas stop at four. Titan
selection and the FD scoreboard were not checked for more than four players.

## Open questions

1. Do players keep **permanent** progress (Aegis XP, unlocks) from multiplayer
   runs? The build assumes yes. Only the run itself is not saved.
