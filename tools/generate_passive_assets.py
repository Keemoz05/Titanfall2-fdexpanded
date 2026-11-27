"""Refresh Pilot anti-Titan and Wingman ordnance capacity modifiers."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
WEAPONS = ROOT / 'R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/weapons'


def main():
    # MGL's normal/extended capacities are 6/8. Other clip-fed AT weapons use 1.
    # Charge Rifle feeds from reserves and does not need a capacity modifier.
    for name, bits in [('mp_weapon_mgl', range(4)),
                       ('mp_weapon_rocket_launcher', range(1)),
                       ('mp_weapon_arc_launcher', range(1))]:
        path = WEAPONS / (name + '.txt')
        text = path.read_text(encoding='utf-8-sig')
        text = re.sub(r'\n// FD anti-Titan magazines BEGIN.*?// FD anti-Titan magazines END\n', '', text, flags=re.S)
        match = re.search(r'(?m)^\s*Mods\s*\{', text)
        if not match:
            raise RuntimeError('No native Mods block: ' + name)
        depth, end = 1, match.end()
        while depth:
            if text[end] == '{':
                depth += 1
            elif text[end] == '}':
                depth -= 1
            end += 1
        definitions = '\n'.join(f'fdrl_clip_{bit}\n{{\nammo_clip_size "{1 << bit}++"\n}}' for bit in bits)
        payload = '\n// FD anti-Titan magazines BEGIN\n' + definitions + '\n// FD anti-Titan magazines END\n'
        path.write_text(text[:end-1] + payload + text[end-1:], encoding='utf-8', newline='\n')
    print('Refreshed MGL/Archer/Thunderbolt capacity modifiers; native data retained')
    # Wingman adds two usable throws on top of Pilot ranks. Arc grenades use
    # 200 ammo per throw; the other ordnance uses 100. The old eight-bit set
    # could not encode the extra 300/400/600/800 ammo required by these builds.
    for name, bit in [('mp_weapon_grenade_emp', 9),
                      ('mp_weapon_frag_grenade', 8), ('mp_weapon_thermite_grenade', 8),
                      ('mp_weapon_satchel', 8), ('mp_weapon_grenade_gravity', 8),
                      ('mp_weapon_grenade_electric_smoke', 8)]:
        path = WEAPONS / (name + '.txt')
        text = path.read_text(encoding='utf-8-sig')
        if re.search(r'\bfdrl_clip_' + str(bit) + r'\s*\{', text):
            continue
        match = re.search(r'(?m)^\s*Mods\s*\{', text)
        if not match:
            raise RuntimeError('No native Mods block: ' + name)
        payload = f'\nfdrl_clip_{bit}\n{{\n"ammo_clip_size" "{1 << bit}++"\n}}\n'
        text = text[:match.end()] + payload + text[match.end():]
        path.write_text(text, encoding='utf-8', newline='\n')
    print('Added missing capacity bits for all six Wingman grenade types')


if __name__ == '__main__':
    main()
