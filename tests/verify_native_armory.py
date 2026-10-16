"""Compare the live Armory resource against the installed game, read-only."""
from pathlib import Path
import io
import subprocess
import tarfile

from verify_augment_assets import parse, find

ROOT = Path(__file__).resolve().parents[1]
RESOURCE = 'resource/ui/menus/booststore.menu'
ADDITIONS = {'FDRLUpgrades', 'FDRLAugments', 'FDRLUpgradesLabel', 'FDRLAugmentsLabel'}


def main():
    result = subprocess.run([
        str(ROOT / '.fd-preparation/tools/tf2-vpk2tar.exe'),
        '--exclude', '*', '--include', '/' + RESOURCE,
        str(ROOT / 'vpk/englishclient_frontend.bsp.pak000_dir.vpk'),
    ], check=True, capture_output=True)
    with tarfile.open(fileobj=io.BytesIO(result.stdout)) as archive:
        entry = next(item for item in archive if item.isfile() and item.name == RESOURCE)
        native = archive.extractfile(entry).read().decode('utf-8-sig')
    live = (ROOT / 'R2NorthstarSoloFD/mods/Local.FDRoguelike/mod' / RESOURCE).read_text(encoding='utf-8-sig')
    native_menu = find(find(parse(native), RESOURCE), 'menu')
    live_menu = find(find(parse(live), RESOURCE), 'menu')
    if {key for key, value in live_menu if key in ADDITIONS} != ADDITIONS:
        raise AssertionError('The native heading must have exactly the four navigation controls')
    if [(key, value) for key, value in live_menu if key not in ADDITIONS] != native_menu:
        raise AssertionError('Native Armory equipment, artwork, layout or reserve controls changed')
    for name in ADDITIONS:
        if find(find(live_menu, name), 'pin_to_sibling') != 'MenuTitle':
            raise AssertionError('Navigation must follow the native heading: ' + name)
    print('PASS: native Armory resource matches the installed VPK; only Upgrades/Augments heading controls added')


if __name__ == '__main__':
    main()
