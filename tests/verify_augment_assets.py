"""Check the native asset limits before starting isolated game tests."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
FOLDER = ROOT / 'R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts'

def parse(text):
    tokens = [m.group() for m in re.finditer(r'//[^\n]*|/\*.*?\*/|"(?:[^"\\]|\\.)*"|[^\s{}]+|[{}]', text, re.S) if not m.group().startswith(('//', '/*', '['))]
    pos = 0
    def block():
        nonlocal pos
        out = []
        while pos < len(tokens) and tokens[pos] != '}':
            key = tokens[pos].strip('"'); pos += 1
            value = tokens[pos]; pos += 1
            if value == '{': value = block(); pos += 1
            else: value = value.strip('"')
            out.append((key, value))
        return out
    return block()

def find(tree, name):
    for key, value in tree:
        if key == name: return value
        if isinstance(value, list):
            result = find(value, name)
            if result is not None: return result
    return None

def entries(tree):
    return sum(entries(value) if isinstance(value, list) else 1 for _, value in tree)

def inherited(path):
    text = path.read_text(encoding='utf-8-sig')
    mods = find(find(parse(text), 'global') or [], 'ClassMods') or []
    names = {key for key, _ in mods}
    for base in re.findall(r'#base\s+"([^"]+)"', text):
        parent = path.parent / base
        if parent.exists(): names.update(inherited(parent))
    return names

if __name__ == '__main__':
    failures = []
    for path in (FOLDER / 'weapons').glob('*.txt'):
        tree = parse(path.read_text(encoding='utf-8-sig'))
        mods = find(tree, 'Mods') or []
        if len(mods) > 31 or entries(mods) >= 200:
            failures.append(f'{path.name}: {len(mods)} mods, {entries(mods)} entries')
        if path.stem == 'mp_titanweapon_predator_cannon':
            base = find(tree, 'MP_BASE') or []
            capacities = {int(find(base, 'ammo_clip_size'))}
            for _, definition in mods:
                value = find(definition, 'ammo_clip_size')
                if value and value.isdigit(): capacities.add(int(value))
            names = {key for key, _ in mods}
            for capacity in capacities:
                for rank in range(6):
                    extra = int(capacity * (1 + .2 * rank) + .5) - capacity
                    for bit in range(extra.bit_length()):
                        if extra & (1 << bit) and f'fdrl_clip_{bit}' not in names:
                            failures.append(f'{path.name}: {capacity=} {rank=} needs fdrl_clip_{bit}')
        if path.stem in {'mp_weapon_grenade_emp', 'mp_weapon_frag_grenade',
                         'mp_weapon_thermite_grenade', 'mp_weapon_satchel',
                         'mp_weapon_grenade_gravity', 'mp_weapon_grenade_electric_smoke'}:
            base = find(tree, 'MP_BASE') or []
            capacity = int(find(base, 'ammo_clip_size'))
            cost = max(1, int(find(base, 'ammo_per_shot')))
            throws = max(1, capacity // cost)
            for rank in range(6):
                target = throws if throws >= 3 else (throws * 10 + (3 - throws) * rank * 2 + 5) // 10
                extra = max(0, target * cost - capacity)
                for bit in range(extra.bit_length()):
                    if extra & (1 << bit):
                        definition = find(mods, f'fdrl_clip_{bit}') or []
                        if find(definition, 'ammo_clip_size') != f'{1 << bit}++':
                            failures.append(f'{path.name}: rank {rank} needs fdrl_clip_{bit} = {1 << bit}++')
        at_capacities = {'mp_weapon_mgl': [6, 8], 'mp_weapon_rocket_launcher': [1],
                         'mp_weapon_arc_launcher': [1]}
        if path.stem in at_capacities:
            for baseline in at_capacities[path.stem]:
                for bit in range(baseline.bit_length()):
                    if baseline & (1 << bit):
                        definition = find(mods, f'fdrl_clip_{bit}') or []
                        if find(definition, 'ammo_clip_size') != f'{1 << bit}++':
                            failures.append(f'{path.name}: doubled {baseline=} needs fdrl_clip_{bit}')
    for path in (FOLDER / 'players/mp').glob('*.set'):
        names = inherited(path)
        # The installed engine crashed with 31 inherited names and accepted 29.
        if len(names) > 29: failures.append(f'{path.name}: {len(names)} inherited ClassMods; tested limit is 29')
    if failures: raise SystemExit('FAIL native asset checks\n' + '\n'.join(failures))
    print('PASS native weapon mods/entries, Pilot ordnance ranks 0-5 and inherited ClassMods limits')
