"""Refresh native movement/weapon modifiers for the seven added augments."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1] / 'R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts'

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

for path in (ROOT / 'players/mp').glob('titan*.set'):
    text = path.read_text()
    # Remove only this generator's definitions, allowing repeatable refreshes.
    text = re.sub(r'\n// FD added movement BEGIN.*?// FD added movement END\n', '\n', text, flags=re.S)
    definitions = []
    definitions.append('fdrl_vector\n{\ndodgeSpeed "*1.2"\ndodgeStopSpeed "*1.2"\n}')
    global_ranges = list(blocks(text, '"global"')) or list(blocks(text, 'global'))
    global_mods = []
    if global_ranges:
        a, b = global_ranges[0]
        global_mods = [(a + c, a + d) for c, d in blocks(text[a:b], 'ClassMods')]
        original = text[a:global_mods[0][0]] if global_mods else text[a:b]
        drain = re.search(r'(?m)^\s*dodgePowerDrain\s+"?([0-9.]+)', original)
        if drain:
            capacity = round(100 / float(drain.group(1)))
            normal, kit = [0, 50, 33, 25, 20][capacity], [0, 50, 33, 25, 20][min(4, capacity + 1)]
            definitions.extend([f'fdrl_reserve\n{{\ndodgePowerDrain {normal}\n}}', f'fdrl_reserve_kit\n{{\ndodgePowerDrain {kit}\n}}'])
    # Some child files have only stance ClassMods. They inherit global definitions.
    if global_mods:
        text = insert(text, global_mods[:1], '\n// FD added movement BEGIN\n' + '\n'.join(definitions) + '\nfdrl_slipstream\n{\n}\n// FD added movement END\n')
    # Native multiplication combines Slipstream with the paid sprint modifier once.
    definitions = ['fdrl_slipstream\n{\nsprintspeed "*1.2"\n}']
    stand = list(blocks(text, '"stand"'))
    if stand:
        start, end = stand[0]
        stance_mods = list(blocks(text[start:end], 'ClassMods'))
        if stance_mods:
            text = insert(text, [(start + a, start + b) for a, b in stance_mods], '\n// FD added movement BEGIN\n' + '\n'.join(definitions) + '\n// FD added movement END\n')
    path.write_text(text, newline='\n')

for path in (ROOT / 'weapons').glob('mp_titanweapon*.txt'):
    text = path.read_text()
    text = re.sub(r'\n// FD strafe BEGIN.*?// FD strafe END\n', '\n', text, flags=re.S)
    if path.stem not in ['mp_titanweapon_xo16', 'mp_titanweapon_xo16_vanguard', 'mp_titanweapon_particle_accelerator', 'mp_titanweapon_leadwall', 'mp_titanweapon_predator_cannon', 'mp_titanweapon_sniper', 'mp_titanweapon_meteor', 'mp_titanweapon_sticky_40mm', 'mp_titanweapon_brute4_quad_rocket', 'mp_titanweapon_archon_arc_cannon', 'mp_titanweapon_rocketeer_rocketstream']:
        path.write_text(text, newline='\n')
        continue
    mods = list(blocks(text, 'Mods'))
    if not mods: continue
    scales = {50} | {round(float(value) * 100) for value in re.findall(r'"?ads_move_speed_scale"?\s+"([0-9.]+)"', text)}
    definitions = [f'fdrl_strafe_{percent}\n{{\nads_move_speed_scale "{.25 + .75 * percent / 100:.9f}"\n}}' for percent in sorted(scales)]
    text = insert(text, mods[:1], '\n// FD strafe BEGIN\n' + '\n'.join(definitions) + '\n// FD strafe END\n')
    path.write_text(text, newline='\n')
print('Refreshed native dash, sprint and weapon strafe modifiers')
