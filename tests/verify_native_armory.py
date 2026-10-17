"""Compare the live Armory resource against the installed game, read-only."""
from pathlib import Path
import io
import subprocess
import tarfile
import re

from verify_augment_assets import parse, find

ROOT = Path(__file__).resolve().parents[1]
RESOURCE = 'resource/ui/menus/booststore.menu'
ADDITIONS = {'FDRLUpgrades', 'FDRLAugments', 'FDRLUpgradesLabel', 'FDRLAugmentsLabel'}


def main():
    result = subprocess.run([
        str(ROOT / '.fd-preparation/tools/tf2-vpk2tar.exe'),
        '--exclude', '*', '--include', '/' + RESOURCE,
        '--include', '/resource/basemodui_scheme.res',
        str(ROOT / 'vpk/englishclient_frontend.bsp.pak000_dir.vpk'),
    ], check=True, capture_output=True)
    with tarfile.open(fileobj=io.BytesIO(result.stdout)) as archive:
        sources = {item.name: archive.extractfile(item).read().decode('utf-8-sig') for item in archive if item.isfile()}
        native = sources[RESOURCE]
    live = (ROOT / 'R2NorthstarSoloFD/mods/Local.FDRoguelike/mod' / RESOURCE).read_text(encoding='utf-8-sig')
    native_menu = find(find(parse(native), RESOURCE), 'menu')
    live_menu = find(find(parse(live), RESOURCE), 'menu')
    if {key for key, value in live_menu if key in ADDITIONS} != ADDITIONS:
        raise AssertionError('The native heading must have exactly the four navigation controls')
    if [(key, value) for key, value in live_menu if key not in ADDITIONS] != native_menu:
        raise AssertionError('Native Armory equipment, artwork, layout or reserve controls changed')
    for name in ADDITIONS:
        control = find(live_menu, name)
        if find(control, 'pin_to_sibling') is not None:
            raise AssertionError('Added controls must use their measured menu bounds: ' + name)
        if name.endswith('Label'):
            font = find(control, 'font')
            if not re.search(r'\b' + re.escape(font) + r'\s*\{', sources['resource/basemodui_scheme.res']):
                raise AssertionError('Heading font missing from the native scheme: ' + font)
            if find(control, 'mouseInputEnabled') != '0':
                raise AssertionError('Heading label must pass mouse input through: ' + name)
        elif find(control, 'mouseInputEnabled') != '1':
            raise AssertionError('Heading button must accept mouse input: ' + name)
    shop_resource = 'resource/ui/menus/fd_rl_shop.menu'
    shop = (ROOT / 'R2NorthstarSoloFD/mods/Local.FDRoguelike/mod' / shop_resource).read_text(encoding='utf-8-sig')
    shop_menu = find(find(parse(shop), shop_resource), 'menu')
    for name in ['Summary', 'TabLabel0', 'TabLabel1', 'TabLabel2']:
        font = find(find(shop_menu, name), 'font')
        if not re.search(r'\b' + re.escape(font) + r'\s*\{', sources['resource/basemodui_scheme.res']):
            raise AssertionError('Section heading font missing from the native scheme: ' + font)
    print('PASS: native Armory resource matches the installed VPK; only Upgrades/Augments heading controls added')


if __name__ == '__main__':
    main()
