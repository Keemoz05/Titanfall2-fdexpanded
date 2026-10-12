"""Keep upstream Titan packages pinned; generate local earned-rank overrides."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1] / "R2NorthstarSoloFD/mods"
for mod, filename, chassis in [
    ("Moblin.Archon", "archon_loadout_util.nut", "archon"),
    ("Dinorush.Brute4", "sh_brute4util.nut", "brute4"),
]:
    relative = Path("mod/scripts/vscripts") / filename
    text = (ROOT / mod / relative).read_text(encoding="utf-8-sig")
    match = re.search(r"if\s*\(GetCurrentPlaylistVarInt\(\"aegis_upgrades\", 0\) == 1\)|if\s*\( GetCurrentPlaylistVarInt\( \"aegis_upgrades\", 0 \) == 1 \)", text)
    assert match, filename
    text = text[:match.start()] + f'int rank = FDRL_CustomAegisRank( titan, "{chassis}" )\n\t\tif ( rank >= 2 )' + text[match.end():]
    comments = list(re.finditer(r"//\s*Rank\s*(\d):", text))
    assert len(comments) == 7, filename
    # First upgrade is already inside rank >= 2. Wrap each later upgrade.
    for index in range(6, 0, -1):
        start = comments[index].start()
        if index == 6:
            end = text.find("//FD Balance", start) if chassis == "archon" else text.find("\n\t}", start)
        else:
            end = comments[index + 1].start()
        assert end > start
        threshold = [2, 5, 8, 11, 14, 17, 20][index]
        text = text[:start] + f'if ( rank >= {threshold} )\n\t\t\t{{\n\t\t\t' + text[start:end] + '\n\t\t\t}\n\t\t\t' + text[end:]
    target = ROOT / "Local.FDRoguelike" / relative
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(text, encoding="utf-8", newline="\n")
    print(f"Generated {filename}: ranks 2/5/8/11/14/17/20")
