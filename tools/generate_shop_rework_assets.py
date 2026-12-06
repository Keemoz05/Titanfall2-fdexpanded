"""Generate native sword/fire-rate modifiers and fixed shop tile resources."""
from pathlib import Path
import re
from generate_evolution_assets import native_sources, write_source
def blocks(text, name):
    for match in re.finditer(r'(?<!\w)' + re.escape(name) + r'\s*\{', text):
        start = match.end()
        depth, end = 1, start
        while depth:
            if text[end] == '{': depth += 1
            elif text[end] == '}': depth -= 1
            end += 1
        yield start, end - 1


def insert(text, spans, payload):
    for start, end in sorted(spans, reverse=True):
        text = text[:end] + payload + text[end:]
    return text


def mod_names(text):
    """Read direct children of the native Mods block, ignoring nested settings."""
    start, end = next(blocks(text, 'Mods'))
    tokens = re.findall(r'"[^"\n]*"|[A-Za-z0-9_]+|[{}]', re.sub(r'//[^\n]*', '', text[start:end]))
    depth, names = 0, []
    for index, token in enumerate(tokens):
        if token == '{':
            if depth == 0:
                names.append(tokens[index - 1].strip('"'))
            depth += 1
        elif token == '}':
            depth -= 1
    return names


ROOT = Path(__file__).resolve().parents[1]
MOD = ROOT / 'R2NorthstarSoloFD/mods/Local.FDRoguelike/mod'


def panel(name, control, body=''):
    return f'{name}\n{{\nControlName {control}\nxpos 0\nypos 0\nwide 100\ntall 40\nvisible 0\nenabled 1\n{body}\n}}\n'


def label(name, font='Default_24', color='226 229 230 255', wrap=1):
    return panel(name, 'Label', f'font {font}\nlabelText ""\ntextAlignment north-west\nwrap {wrap}\nfgcolor "{color}"\nmouseInputEnabled 0\nzpos 5')


def image(name, z=0):
    return panel(name, 'ImagePanel', f'image "vgui/white"\nscaleImage 1\ndrawColor "255 255 255 255"\nmouseInputEnabled 0\nzpos {z}')


def icon(name):
    return panel(name, 'RuiPanel', 'rui "ui/basic_image.rpak"\nmouseInputEnabled 0\nzpos 3')


def button(name):
    return panel(name, 'RuiButton', 'InheritProperties RuiSmallButton\nclassname ModButton\nzpos 7')


def main():
    sword = 'scripts/weapons/melee_titan_sword.txt'
    text = native_sources([sword])[sword]
    # Sword Evolution: swings, lunges and recovery are 50% faster (FD-Evolution-Effects.md).
    payload = '\nfd_evo_sword_speed\n{\n"melee_attack_animtime" "*0.6667"\n"melee_lunge_time" "*0.6667"\n"melee_raise_recovery_animtime_normal" "*0.6667"\n"melee_raise_recovery_animtime_quick" "*0.6667"\n}\n'
    write_source(MOD / sword, insert(text, list(blocks(text, 'Mods'))[:1], payload))
    guns = ['xo16', 'xo16_vanguard', 'particle_accelerator', 'leadwall', 'predator_cannon', 'sniper', 'meteor', 'sticky_40mm', 'brute4_quad_rocket', 'archon_arc_cannon', 'rocketeer_rocketstream']
    for gun in guns:
        path = MOD / f'scripts/weapons/mp_titanweapon_{gun}.txt'
        text = path.read_text(encoding='utf-8-sig')
        # The engine reserves a bit: only 31 named weapon mods are usable.
        # FD Legion capacities (100/140) give increments divisible by four;
        # the one-, two- and 256-round bits are unnecessary. The 150-round
        # SP_BASE is not used in multiplayer FD. Monarch needs
        # at most 127 added rounds. Preserve all reachable kit/Aegis capacities.
        # Tone's largest base magazine is 30 (Aegis 24 + Burst Loader 6), so the
        # 64/128/256-round bits are unreachable; Better Kits uses those slots.
        remove_bits = [0, 1, 8] if gun == 'predator_cannon' else [7, 8] if gun == 'xo16_vanguard' else [6, 7, 8] if gun == 'sticky_40mm' else []
        for bit in remove_bits:
            text = re.sub(r'\nfdrl_clip_' + str(bit) + r'\s*\{[^{}]*\}', '', text)
        text = re.sub(r'\n// FD primary fire rate BEGIN.*?// FD primary fire rate END\n', '', text, flags=re.S)
        # Tone's Burst Loader waits burst_fire_delay after each shot, so that pause shortens too.
        timing = {'predator_cannon': 'zoom_time_in', 'sniper': 'charge_time', 'sticky_40mm': 'burst_fire_delay'}.get(gun)
        ranks = ''
        for rank in range(1, 6):
            speed = 1 + rank * .1
            ranks += f'fdrl_fire_rate_{rank}\n{{\n"fire_rate" "*{speed:.1f}"\n'
            if timing:
                ranks += f'"{timing}" "*{1 / speed:.6f}"\n'
            ranks += '}\n'
        text = insert(text, list(blocks(text, 'Mods'))[:1], '\n// FD primary fire rate BEGIN\n' + ranks + '// FD primary fire rate END\n')
        names = mod_names(text)
        if len(names) > 31 or len(names) != len(set(names)):
            raise RuntimeError(f'{gun}: weapon mod budget or duplicate name: {names}')
        # Every reachable magazine increase must still be representable after
        # freeing slots for the five ranks. Kit and Aegis capacities are included.
        capacities = [100, 140] if gun == 'predator_cannon' else [40, 50] if gun == 'xo16_vanguard' else []
        for capacity in capacities:
            for rank in range(6):
                extra = int(capacity * (1 + .2 * rank) + .5) - capacity
                for bit in range(extra.bit_length()):
                    if extra & (1 << bit) and f'fdrl_clip_{bit}' not in names:
                        raise RuntimeError(f'{gun}: missing magazine bit for {capacity=} {rank=}')
        write_source(path, text)

    resources = MOD / 'resource/ui/menus'
    cards = ''
    for i in range(12):
        cards += image(f'CatalogBorder{i}') + image(f'CatalogFill{i}', 1) + icon(f'CatalogIcon{i}')
        cards += label(f'CatalogTitle{i}', 'DefaultBold_24') + label(f'CatalogDescription{i}', 'Default_22')
        cards += label(f'CatalogDetails{i}', 'Default_20') + label(f'CatalogState{i}', 'Default_20') + button(f'Catalog{i}')
    write_source(resources / 'fd_rl_catalog_content.res', '"resource/ui/menus/fd_rl_catalog_content.res"\n{\n' + cards + '}\n')
    # Keep existing native tabs, currencies and sidebar resources.
    path = resources / 'fd_rl_shop.menu'
    text = path.read_text(encoding='utf-8-sig')
    text = re.sub(r'\n// FD upgrade tiles BEGIN.*?// FD upgrade tiles END\n', '', text, flags=re.S)
    tiles = image('UpgradeInfoFill') + image('UpgradeOwnedFill')
    tiles += label('UpgradeInfoTitle', 'DefaultBold_28') + label('UpgradeDescription', 'Default_28')
    tiles += label('UpgradeOwnedTitle', 'DefaultBold_28') + label('UpgradeOwned', 'Default_24')
    # fd_rl_upgrades.nut looks up eight tiles (0-7) and shows the first six.
    for i in range(8):
        tiles += image(f'UpgradeBorder{i}') + image(f'UpgradeFill{i}', 1) + icon(f'UpgradeIcon{i}')
        tiles += label(f'UpgradeTitle{i}', 'DefaultBold_24') + label(f'UpgradePrice{i}', 'Default_24')
        tiles += image(f'UpgradePlusBorder{i}', 8) + image(f'UpgradePlusFill{i}', 9)
        tiles += label(f'UpgradePlus{i}', 'DefaultBold_53', wrap=0).replace('zpos 5', 'zpos 11').replace('textAlignment north-west', 'textAlignment center') + button(f'UpgradeSelect{i}')
        if i < 7:  # Item7 is always hidden and keeps its native zpos.
            text = re.sub(r'(\bItem' + str(i) + r'\s*\{[^{}]*zpos )4', r'\g<1>10', text)
        # Use a native circle image; font glyph coverage differs by game language.
        for j in range(5):
            tiles += icon(f'UpgradeDot{i}_{j}')
    where = text.rfind('\n}')
    where = text.rfind('\n}', 0, where)
    text = text[:where] + '\n// FD upgrade tiles BEGIN\n' + tiles + '// FD upgrade tiles END\n' + text[where:]
    write_source(path, text)
    print('Generated sword speed, five fire-rate ranks and fixed native shop resources')


if __name__ == '__main__':
    main()
