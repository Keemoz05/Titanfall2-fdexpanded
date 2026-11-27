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

for path in [*(ROOT / 'players/mp').glob('titan*.set'), ROOT / 'players/mp/pilot_mp.set']:
    text = path.read_text(encoding="utf-8-sig")
    text = re.sub(r'\nfdrl_curse_dash\s*\{[^{}]*\}', '', text)
    # Remove only this generator's definitions, allowing repeatable refreshes.
    text = re.sub(r'\n// FD added movement BEGIN.*?// FD added movement END\n', '', text, flags=re.S)
    text = re.sub(r'\n// FD sprint pose BEGIN.*?// FD sprint pose END\n', '', text, flags=re.S)
    text = re.sub(r'\n// FD added grapple BEGIN.*?// FD added grapple END\n', '', text, flags=re.S)
    definitions = []
    definitions.append('fdrl_vector\n{\ndodgeSpeed "*1.4"\ndodgeStopSpeed "*1.4"\n}')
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
            # Native Turbo Engine/Aegis mods already assign the dash cost.
            # A second absolute assignment conflicts; multiply that native cost.
            native_kit = [0, 100, 50, 33, 25][min(4, capacity + 1)]
            definitions.extend([
                f'fdrl_reserve\n{{\ndodgePowerDrain "*{normal / float(drain.group(1)):.9g}"\n}}',
                f'fdrl_reserve_kit\n{{\ndodgePowerDrain "*{kit / native_kit:.9g}"\n}}',
            ])
    # Some child files have only stance ClassMods. They inherit global definitions.
    if global_mods and path.stem == 'pilot_mp':
        text = insert(text, global_mods[:1], '\n// FD added grapple BEGIN\nfdrl_grapple\n{\ngrappleEnabled 1\n}\n// FD added grapple END\n')
    if global_mods and path.stem.startswith('titan'):
        text = insert(text, global_mods[:1], '\n// FD added movement BEGIN\n' + '\n'.join(definitions) + '\nfdrl_slipstream\n{\n}\n// FD added movement END\n')
    # Native stance storage has only four PoseMods. Three additive bits encode
    # five paid sprint ranks, leaving room for the native Pilot Coliseum mod.
    stand = list(blocks(text, '"stand"'))
    if stand:
        start, end = stand[0]
        stance_mods = list(blocks(text[start:end], 'PoseMods'))
        original = text[start:end]
        for a, b in reversed(stance_mods): original = original[:a-1] + original[b+1:]
        sprint = re.search(r'(?m)^\s*sprintspeed\s+"?([0-9.]+)', original)
        if stance_mods and sprint:
            speed = float(sprint.group(1))
            definitions = [f'fdrl_pose_sprint_{bit}\n{{\nsprintspeed "{speed * .15 * bit:.9g}++"\n}}' for bit in [1, 2, 4]]
            text = insert(text, [(start + a, start + b) for a, b in stance_mods[:1]], '\n// FD sprint pose BEGIN\n' + '\n'.join(definitions) + '\n// FD sprint pose END\n')
    for a, b in blocks(text, 'PoseMods'):
        count = len(re.findall(r'(?m)^\s*\w+\s*\{', text[a:b]))
        if count > 4:
            raise RuntimeError(f'{path.name}: {count} pose modifiers exceed the native four-entry limit')
    path.write_text(text, encoding='utf-8', newline='\n')

for path in (ROOT / 'weapons').glob('mp_titanweapon*.txt'):
    text = path.read_text(encoding="utf-8-sig")
    text = re.sub(r'\n// FD strafe BEGIN.*?// FD strafe END\n', '', text, flags=re.S)
    if path.stem not in ['mp_titanweapon_xo16', 'mp_titanweapon_xo16_vanguard', 'mp_titanweapon_particle_accelerator', 'mp_titanweapon_leadwall', 'mp_titanweapon_predator_cannon', 'mp_titanweapon_sniper', 'mp_titanweapon_meteor', 'mp_titanweapon_sticky_40mm', 'mp_titanweapon_brute4_quad_rocket', 'mp_titanweapon_archon_arc_cannon', 'mp_titanweapon_rocketeer_rocketstream']:
        path.write_text(text, encoding='utf-8', newline='\n')
        continue
    mods = list(blocks(text, 'Mods'))
    if not mods: continue
    scales = {50} | {round(float(value) * 100) for value in re.findall(r'"?ads_move_speed_scale"?\s+"([0-9.]+)"', text)}
    # Legion explicitly defines both native scales; no inherited 0.5 fallback.
    if path.stem == 'mp_titanweapon_predator_cannon': scales.discard(50)
    definitions = [f'fdrl_strafe_{percent}\n{{\nads_move_speed_scale "{.7 + .3 * percent / 100:.9f}"\n}}' for percent in sorted(scales)]
    text = insert(text, mods[:1], '\n// FD strafe BEGIN\n' + '\n'.join(definitions) + '\n// FD strafe END\n')
    path.write_text(text, encoding='utf-8', newline='\n')
print('Refreshed native dash, sprint and weapon strafe modifiers')

for path in (ROOT / 'weapons').glob('*.txt'):
    text = path.read_text(encoding="utf-8-sig")
    text = re.sub(r'\n\s*fdrl_curse_reload\s*\{[^{}]*\}', '', text)
    path.write_text(text, encoding='utf-8', newline='\n')
