# Frontier Defense Expanded



## What It Is

A modded solo-friendly run for Titanfall 2's Frontier Defense gamemode , with new gameplay mechanics and features. 

Your own Titans use **Better Titan Kits**: 11 weak kits are reworked, based on R3eech's video "Fixing the Worst Titan Kits". The kit menu shows the new text.

## Install

You need **Windows**, **Titanfall 2** and **[Northstar](https://github.com/R2Northstar/Northstar/releases)** installed.

1. Download `FD-Expanded-0.1.1.zip` from [Releases](https://github.com/Keemoz05/Titanfall2-fdexpanded/releases).
2. Open your Titanfall 2 folder. It is the folder with `Titanfall2.exe`.
   - Steam: right-click Titanfall 2 → **Manage** → **Browse local files**.
   - EA app: open Titanfall 2's options and use **View properties** to find the install folder.
3. Extract the ZIP into that folder. You should now see an `R2FDExpanded` folder and
   **Play FD Expanded.bat** next to `Titanfall2.exe`.
4. Double-click **Play FD Expanded.bat**.
5. In the main menu, pick **Frontier Defense Expanded**.

The mod runs from its own `R2FDExpanded` folder. Your normal Northstar mods and saves are not used or affected. 

## Play with friends (local only)

- Everyone needs the **same release**. To check, open `R2FDExpanded/fd-package.json`
  and compare the `build_fingerprint`.
- The host starts a match from the Frontier Defense Expanded menu. The game shows the address.
- Friends open the console with **~** and type `connect <address>`.
- *Over the internet:** everyone joins a virtual LAN app (Tailscale, ZeroTier or
  Radmin VPN), and friends connect to the host's address in that app. Or the host
  forwards the game port shown in game (UDP) on their router.



## FAQ

- **"NorthstarLauncher.exe was not found":** install Northstar first.
- **The window says to put the file in your Titanfall 2 folder:** the ZIP was
  extracted into the wrong folder. Move both items next to `Titanfall2.exe`.
- **Windows warns about the .bat file:** click **More info** → **Run anyway**. It only
  starts `NorthstarLauncher.exe -profile=R2FDExpanded`. You can open it in Notepad to check.



## Credits

Built on these community projects. Their original code, assets and credits remain
with their authors:

| Dependency                     | Author/project                                   | Source                                             |
| ------------------------------ | ------------------------------------------------ | -------------------------------------------------- |
| Northstar runtime              | R2Northstar contributors                         | https://github.com/R2Northstar/Northstar           |
| Frontier Defense NorthstarMods | R2Northstar contributors and Zanieon's FD branch | https://github.com/Zanieon/NorthstarMods           |
| TitanFramework                 | The_Peepeepoopoo_man / JMM889901                 | https://github.com/JMM889901/peepee.TitanFramework |
| Archon                         | GalacticMoblin                                   | https://github.com/GalacticMoblin/Moblin.Archon    |
| Brute4                         | Dinorush                                         | https://github.com/Dinorush/Brute4                 |
| EntityStatus                   | Team036 / RainTrap341                            | https://github.com/RainTrap341/EntityStatus        |

This project is not endorsed by or affiliated with EA or Respawn Entertainment.
