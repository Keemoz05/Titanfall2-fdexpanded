"""Check live tracked mod source without starting the game or changing Git state."""
from pathlib import Path, PurePosixPath
import argparse
import hashlib
import json
import re
import sys
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[1]
SOURCE_EXTENSIONS = {'.nut', '.gnut', '.txt', '.json', '.cfg', '.rson', '.csv', '.set', '.menu', '.res', '.md', '.png', '.jpg', '.jpeg', '.svg', '.vmt', '.vtf'}

def digest(data):
    return hashlib.sha256(data).hexdigest()

def normalized(data):
    return data.decode('utf-8-sig').replace('\r\n', '\n').encode('utf-8')

def read_json(path):
    return json.loads(path.read_text(encoding='utf-8-sig'))

def write_json(path, value):
    path.write_text(json.dumps(value, indent=2) + '\n', encoding='utf-8', newline='\n')

def source_layout():
    layout = read_json(ROOT / 'manifests/source-layout.json')
    mods = ROOT / layout['mods_root']
    if mods.is_symlink() or not mods.resolve().is_relative_to(ROOT) or layout['mods_root'] != 'R2NorthstarSoloFD/mods':
        raise RuntimeError('Source must be the real FD mods folder, not an alias.')
    return layout, mods

def dependency_overrides():
    groups = read_json(ROOT / 'manifests/dependency-overrides.json')
    seen = set()
    for group in groups:
        if group['mod'] not in {'Northstar.Client', 'Northstar.Custom', 'Northstar.CustomServers', 'peepee.Titanframework', 'Moblin.Archon', 'Dinorush.Brute4', 'Raintrap341.EntityStatus'}:
            raise RuntimeError('Unknown dependency override mod: ' + group['mod'])
        for item in group['files']:
            relative = PurePosixPath(item['path'])
            key = (group['mod'], item['path'])
            if relative.is_absolute() or '..' in relative.parts or ':' in item['path'] or key in seen:
                raise RuntimeError('Invalid/duplicate override: ' + str(key))
            if relative.suffix.lower() not in SOURCE_EXTENSIONS:
                raise RuntimeError('Only source/resource overrides may be tracked: ' + str(relative))
            seen.add(key)
    return groups

def collect_local():
    layout, mods = source_layout()
    rows = []
    for name in layout['local_mods']:
        for path in sorted((mods / name).rglob('*')):
            if not path.is_file() or path.suffix.lower() not in SOURCE_EXTENSIONS:
                continue
            if path.is_symlink() or not path.resolve().is_relative_to(mods.resolve()):
                raise RuntimeError('Linked/escaped local source: ' + str(path))
            data = path.read_bytes()
            row = {'path': path.relative_to(ROOT).as_posix(), 'sha256': digest(data), 'bytes': len(data)}
            try:
                row['sha256_lf'] = digest(normalized(data))
            except UnicodeDecodeError:
                pass
            rows.append(row)
    return rows

def ignore_text():
    layout, _ = source_layout()
    lines = [
        '# Game-folder repository: ignore root entries unless explicitly included.',
        '# Generated from source-layout.json and dependency-overrides.json.',
        '# After adding an override, run tools/verify_source.py --refresh-manifest.',
        '/*', '!/.gitignore', '!/.gitattributes', '!/AGENTS.md', '!/README.md',
        '!/THIRD_PARTY_NOTICES.md', '!/LICENSE',
        '!/manifest.json', '!/icon.png', '!/CHANGELOG.md',
        '!/dependencies.lock.json', '!/ns_startup_args.txt',
        '!/docs/', '!/tools/', '!/tests/', '!/manifests/', '!/licenses/', '!/launchers/',
        '!/R2NorthstarSoloFD/', '/R2NorthstarSoloFD/*',
        '!/R2NorthstarSoloFD/mods/', '/R2NorthstarSoloFD/mods/*',
    ]
    for name in layout['local_mods']:
        lines.append('!/R2NorthstarSoloFD/mods/' + name + '/')
    for group in dependency_overrides():
        prefix = 'R2NorthstarSoloFD/mods/' + group['mod']
        lines.extend(['', '# Modified source only: ' + group['mod'], '!/' + prefix + '/', '/' + prefix + '/**'])
        directories, files = set(), []
        for item in group['files']:
            if item['after_sha256_lf'] is None:
                continue
            relative = PurePosixPath(prefix) / item['path']
            for parent in relative.parents:
                if len(parent.parts) > 3:
                    directories.add(parent.as_posix())
            files.append(relative.as_posix())
        lines.extend('!/' + d + '/' for d in sorted(directories, key=lambda p: (p.count('/'), p)))
        lines.extend('!/' + f for f in sorted(files))
    lines.extend([
        '', '# Runtime, generated output and credentials stay local.',
        '__pycache__/', '*.py[cod]', '*.log', '*.tmp', '*.bak', '*.dmp', '*.exe', '*.dll',
        '*.pdb', '*.zip', '*.tar', '*.7z', '*.vpk', '*.rpak', '*.starpak',
        '.env', '.env.*', '!.env.example', '*.user', '.venv/', '.vs/', '.idea/',
        '*.code-workspace', 'Thumbs.db', 'Desktop.ini', '.DS_Store', ''
    ])
    return '\n'.join(lines)

def verify(refresh=False):
    errors = []
    layout, mods = source_layout()
    groups = dependency_overrides()
    manifest_path = ROOT / 'manifests/local-source.json'
    if refresh:
        write_json(manifest_path, collect_local())
        for group in groups:
            for item in group['files']:
                path = mods / group['mod'] / item['path']
                if item['after_sha256_lf'] is not None:
                    item['after_sha256_lf'] = digest(normalized(path.read_bytes()))
        write_json(ROOT / 'manifests/dependency-overrides.json', groups)
        (ROOT / '.gitignore').write_text(ignore_text(), encoding='utf-8', newline='\n')
        print('Refreshed source hashes and Git allowlist; review changes before committing.')
    expected = read_json(manifest_path)
    actual = {row['path']: row for row in collect_local()}
    if set(actual) != {row['path'] for row in expected}:
        errors.append('Local source inventory differs from its manifest.')
    for row in expected:
        field = 'sha256_lf' if 'sha256_lf' in row else 'sha256'
        if actual.get(row['path'], {}).get(field) != row[field]:
            errors.append('Missing/changed source: ' + row['path'])
    for name in layout['local_mods']:
        folder = mods / name
        for script in read_json(folder / 'mod.json').get('Scripts', []):
            if not (folder / 'mod/scripts/vscripts' / script['Path']).is_file():
                errors.append('Registered script missing: ' + name + '/' + script['Path'])
    for group in groups:
        for item in group['files']:
            path = mods / group['mod'] / item['path']
            if item['after_sha256_lf'] is None:
                if path.exists():
                    errors.append('Removed override unexpectedly present: ' + str(path.relative_to(ROOT)))
            elif not path.is_file() or digest(normalized(path.read_bytes())) != item['after_sha256_lf']:
                errors.append('Dependency source changed: ' + str(path.relative_to(ROOT)))
    if not (ROOT / '.gitignore').is_file() or (ROOT / '.gitignore').read_text() != ignore_text():
        errors.append('Git allowlist differs from tracked source layout.')
    documents = [ROOT / n for n in ['README.md', 'THIRD_PARTY_NOTICES.md', 'AGENTS.md']]
    for folder in ['docs', 'tests', 'launchers']:
        documents.extend((ROOT / folder).rglob('*.md'))
    for path in documents:
        if not path.is_file():
            errors.append('Missing documentation: ' + str(path.relative_to(ROOT)))
            continue
        text = path.read_text(encoding='utf-8-sig')
        for destination in re.findall(r'(?<!!)\[[^\]]+\]\(([^)]+)\)', text):
            destination = destination.split('#', 1)[0].strip('<>')
            if not destination or re.match(r'^[a-zA-Z][a-zA-Z0-9+.-]*:', destination):
                continue
            if not (path.parent / unquote(destination)).exists():
                errors.append(f'Broken link in {path.relative_to(ROOT)}: {destination}')
    for path in sorted((ROOT / 'tests/runners').glob('*.ps1')):
        text = path.read_text(encoding='utf-8-sig')
        if 'D:\\Games\\Titanfall2' in text or '.fd-preparation\\staging' in text:
            errors.append('Non-portable runner: ' + path.name)
        for name in re.findall(r"\.\./fixtures/([^']+)'", text):
            if not (ROOT / 'tests/fixtures' / name).is_file():
                errors.append('Runner fixture missing: ' + name)
    if errors:
        for message in errors:
            print('FAIL:', message, file=sys.stderr)
        return False
    print(f'PASS: {len(expected)} local source files, {sum(len(g["files"]) for g in groups)} live dependency overrides, Git allowlist, documentation links and runner fixtures.')
    return True

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--refresh-manifest', action='store_true')
    args = parser.parse_args()
    raise SystemExit(0 if verify(args.refresh_manifest) else 1)
