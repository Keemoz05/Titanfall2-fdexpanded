# Showcase draft

Pictures and video do the talking. Each image gets one short caption. Downloads stay on
[GitHub Releases](https://github.com/Keemoz05/Titanfall2FDModding/releases); Nexus and
Thunderstore pages point there.

Image links below use
`https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/<file>`.
They work only after you push the images. Replace `VIDEO_ID` with your YouTube video ID.

## 1. Record

**Settings:** 1920×1080, 60 fps, Hard or Master for action. Hide FPS counters, chat and
overlays. Save screenshots as JPG and keep each under 1 MB. Put them in `docs/release/images`.

### Screenshots (in page order)

| # | File | What to show | Caption |
| --- | --- | --- | --- |
| 1 | `hero.jpg` | Your Titan and three friendly Titans fighting near the Harvester, a Core firing | Fight beside three friendly Titans. |
| 2 | `command-centre.jpg` | Command Centre (**H**) open, picking a chassis and Kit | Command your squad with H. |
| 3 | `augment-shop.png` (have) | Augment shop | 45 augments to shape your run. |
| 4 | `upgrade-shop.png` (have) | Upgrade shop | Upgrades shared across nine Titans. |
| 5 | `borrowed-powers.jpg` | Ability HUD with several borrowed powers, one in use | Borrow up to nine Titan powers. |
| 6 | `titan-evolutions.png` (have) | Evolution reward cards | Evolve your Titan in late waves. |
| 7 | `support-squad.jpg` | Militia squad landing from a dropship | Call in a Militia squad. |
| 8 | `drones.jpg` | Mortar Hunter drones attacking | Drones hunt mortar teams. |
| 9 | `resume-run.png` (have) | Resume Previous Run | Save, retry and resume. |
| 10 | `coop.jpg` | Two or more players in one match | Play with friends. |

### Videos

**Trailer (60–90 s, YouTube).** Fast cuts, music, no voice needed.

| Time | Show |
| --- | --- |
| 0–5 s | Title card over the hero shot |
| 5–20 s | Friendly Titans fighting, a Core going off |
| 20–35 s | Buying an augment and an upgrade (quick cuts) |
| 35–50 s | Chaining borrowed powers 1-2-3 |
| 50–60 s | A Titan Evolution moment |
| 60–70 s | Squad dropship landing, drones attacking |
| 70–80 s | Co-op with a friend |
| 80–90 s | End card: name, "Alpha 0.1.0", GitHub link |

**Short clips (5–10 s, MP4 or GIF):** borrowed-power combo, squad landing, Evolution moment.
Use them on GitHub (drag an MP4 into the README editor) and as GIFs on Thunderstore.

**Optional:** a 3–5 minute plain gameplay video of waves 1–3 for players who want detail.

For the friends test, upload the trailer as **Unlisted**. Switch it to **Public** at launch.

## 2. Nexus Mods page

- **Gallery:** upload the screenshots in the order above. Set `hero.jpg` as the main image.
- **Videos tab:** add the YouTube trailer.
- **Requirements:** Northstar (link to its GitHub releases).
- **Files:** check Nexus's current file rules first. If they need the file hosted on Nexus,
  upload the same ZIP as the main file. Otherwise link to GitHub Releases.

**Summary:**

```
Roguelike Frontier Defense: friendly Titans, 45 augments, borrowed Titan powers, Titan Evolutions, save and resume. Solo or co-op. Alpha.
```

**Description (BBCode):**

```
[center][size=6][b]Frontier Defense Expanded[/b][/size]
Roguelike Frontier Defense. Solo or with friends.

[url=https://youtu.be/VIDEO_ID][img]https://img.youtube.com/vi/VIDEO_ID/maxresdefault.jpg[/img][/url]

[img]https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/hero.jpg[/img]
[b]Fight beside three friendly Titans.[/b]

[img]https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/borrowed-powers.jpg[/img]
[b]Borrow up to nine Titan powers.[/b]

[img]https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/augment-shop.png[/img]
[b]45 augments to shape your run.[/b]

[img]https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/titan-evolutions.png[/img]
[b]Evolve your Titan in late waves.[/b]

[img]https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/support-squad.jpg[/img]
[b]Call in a Militia squad.[/b]

[img]https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/coop.jpg[/img]
[b]Play with friends.[/b][/center]

[size=4][b]Install[/b][/size]
Needs Titanfall 2 and Northstar.
1. Download the ZIP from [url=https://github.com/Keemoz05/Titanfall2FDModding/releases]GitHub Releases[/url].
2. Extract it into your Titanfall 2 folder.
3. Run [b]Play FD Expanded.bat[/b].
Full guide and help: [url=https://github.com/Keemoz05/Titanfall2FDModding]GitHub page[/url].

[size=2]Alpha. Built on Northstar, Zanieon's FD, TitanFramework, Archon, Brute4 and EntityStatus. Not affiliated with EA or Respawn.[/size]
```

## 3. Thunderstore page

**Check first.** A Thunderstore page exists only for an uploaded package, and the page
text is that package's README. Mod managers can't install this mod's standalone folder.
A package that only points to GitHub may break Thunderstore's rules, so read their
package rules before uploading. If it isn't allowed, skip Thunderstore and post the
trailer in the Northstar community Discord instead.

If allowed, use this as the package README (Markdown, hosted images only, no embedded video):

```markdown
# Frontier Defense Expanded

Roguelike Frontier Defense. Solo or with friends.

> **Not installed by mod managers.** Download from
> [GitHub Releases](https://github.com/Keemoz05/Titanfall2FDModding/releases) and run *Play FD Expanded.bat*.

[![Trailer](https://img.youtube.com/vi/VIDEO_ID/maxresdefault.jpg)](https://youtu.be/VIDEO_ID)

![Fight beside three friendly Titans.](https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/hero.jpg)
**Fight beside three friendly Titans.**

![Borrow up to nine Titan powers.](https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/borrowed-powers.jpg)
**Borrow up to nine Titan powers.**

![45 augments.](https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/augment-shop.png)
**45 augments to shape your run.**

![Titan Evolutions.](https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/titan-evolutions.png)
**Evolve your Titan in late waves.**

![Play with friends.](https://raw.githubusercontent.com/Keemoz05/Titanfall2FDModding/main/docs/release/images/coop.jpg)
**Play with friends.**

[Install guide and help](https://github.com/Keemoz05/Titanfall2FDModding)
```

## 4. GitHub release notes (0.1.0 pre-release)

```markdown
Friends test build. Expect bugs.

[![Trailer](https://img.youtube.com/vi/VIDEO_ID/maxresdefault.jpg)](https://youtu.be/VIDEO_ID)

**Needs:** Windows, Titanfall 2, Northstar.

**Install:** extract the ZIP into your Titanfall 2 folder, then run **Play FD Expanded.bat**.
Full steps: see the [README](https://github.com/Keemoz05/Titanfall2FDModding#install).

**Co-op:** everyone needs this build. Compare `build_fingerprint` in `R2FDExpanded/fd-package.json`.

**Bugs:** [open an issue](https://github.com/Keemoz05/Titanfall2FDModding/issues) with the newest file from `R2FDExpanded/logs`.

SHA-256: see the attached `.sha256.txt`.
```
