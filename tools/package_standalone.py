"""Create the standalone R2FDExpanded ZIP from a clean build_profile.py build. Never upload.

Players extract the ZIP into their Titanfall 2 folder and start "Play FD Expanded.bat",
which runs NorthstarLauncher.exe -profile=R2FDExpanded. Saves stay in that folder.
Build first:  python tools/build_profile.py --download
"""
from pathlib import Path
import argparse
import hashlib
import json
import re
import sys
import zipfile

from verify_source import ROOT, verify, source_layout, dependency_overrides

PROFILE = 'R2FDExpanded'
LAUNCHER = ROOT / 'launchers/Play FD Expanded.bat'
CORE_MODS = ['Northstar.Client', 'Northstar.Custom', 'Northstar.CustomServers']
SKIP_NAMES = {'.gitattributes', '.gitignore', 'thumbs.db', 'desktop.ini'}
SKIP_SUFFIXES = {'.code-workspace', '.bak', '.tmp', '.log', '.pyc', '.pdb', '.dmp', '.orig'}
SKIP_FOLDERS = {'.git', '__pycache__', '.vs', '.vscode'}
BLOCKED_SUFFIXES = {'.exe', '.dll'}
DOCS = ['README.md', 'CHANGELOG.md', 'LICENSE', 'THIRD_PARTY_NOTICES.md']


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def read_json(path):
    return json.loads(path.read_text(encoding='utf-8-sig'))


def check_clean_build(profile):
    receipt = read_json(profile / 'fd-source-build.json')
    if not receipt.get('dependency_archives_verified') or not receipt.get('live_dependency_overrides_verified'):
        raise RuntimeError('Use a clean build from tools/build_profile.py.')
    for name, expected in receipt.get('source_manifests', {}).items():
        if sha256((ROOT / name).read_bytes()) != expected:
            raise RuntimeError('Clean build is older than the current source; build again: ' + name)
    if len(receipt.get('source_manifests', {})) != 3:
        raise RuntimeError('Clean build has no source hashes; build again.')
    # Every tracked local file must be byte-identical to the current source.
    for row in read_json(ROOT / 'manifests/local-source.json'):
        relative = Path(row['path']).relative_to('R2NorthstarSoloFD')
        if (profile / relative).read_bytes() != (ROOT / row['path']).read_bytes():
            raise RuntimeError('Built file differs from current source: ' + relative.as_posix())
    return receipt


def check_release_settings(mods):
    meta = read_json(mods / 'Local.FDRoguelike/mod.json')
    defaults = {item['Name']: item['DefaultValue'] for item in meta.get('ConVars', [])}
    shared = (mods / 'Local.FDRoguelike/mod/scripts/vscripts/fd_rl_shared.nut').read_text(encoding='utf-8-sig')
    if defaults.get('fd_rl_test_final_wave') != '0' or 'FDRL_FINAL_WAVE_TEST_ENABLED = false' not in shared:
        raise RuntimeError('Final-wave testing must be disabled.')
    if defaults.get('fd_rl_saving') != '1' or defaults.get('fd_rl_local_progression') != '1':
        raise RuntimeError('Saving and progression must stay enabled.')
    readme = (ROOT / 'README.md').read_text(encoding='utf-8-sig')
    if re.search(r'file:///|[A-Za-z]:[/\\]Users[/\\]', readme):
        raise RuntimeError('README contains local-only paths.')


def collect_mod_files(mods, names):
    entries = {}
    for name in names:
        folder = mods / name
        if folder.is_symlink() or not (folder / 'mod.json').is_file():
            raise RuntimeError('Mod folder missing or linked: ' + name)
        for path in sorted(folder.rglob('*')):
            if not path.is_file():
                continue
            relative = path.relative_to(mods)
            if path.is_symlink():
                raise RuntimeError('Linked file in mod: ' + relative.as_posix())
            if any(part.lower() in SKIP_FOLDERS for part in relative.parts):
                continue
            if path.name.lower() in SKIP_NAMES or path.suffix.lower() in SKIP_SUFFIXES:
                continue
            if path.suffix.lower() in BLOCKED_SUFFIXES:
                raise RuntimeError('Program file inside a mod: ' + relative.as_posix())
            entries[f'{PROFILE}/mods/{relative.as_posix()}'] = path.read_bytes()
    return entries


def enabled_mods(mods, names):
    enabled = {'Version': 1}
    for name in names:
        meta = read_json(mods / name / 'mod.json')
        enabled.setdefault(meta['Name'], {})[meta['Version']] = True
    return (json.dumps(enabled, indent=4) + '\n').encode()


def package(profile, output):
    if not verify():
        raise RuntimeError('Source checks failed.')
    profile = profile.resolve()
    output = output.resolve()
    if output.suffix != '.zip' or output.exists():
        raise RuntimeError('Choose a new .zip output path.')
    receipt = check_clean_build(profile)
    layout, _ = source_layout()
    mods = profile / 'mods'
    names = CORE_MODS + sorted(layout['local_mods']) + sorted(g['mod'] for g in dependency_overrides()
                                                            if g['mod'] not in CORE_MODS)
    present = sorted(p.name for p in mods.iterdir() if p.is_dir())
    if sorted(names) != present:
        raise RuntimeError('Build has unexpected or missing mods: ' + ', '.join(sorted(set(present) ^ set(names))))
    check_release_settings(mods)
    version = read_json(ROOT / 'manifest.json')['version_number']

    entries = collect_mod_files(mods, names)
    for filename in ['Northstar.dll', 'LEGAL.txt']:
        entries[f'{PROFILE}/{filename}'] = (profile / filename).read_bytes()
    entries[f'{PROFILE}/enabledmods.json'] = enabled_mods(mods, names)
    for filename in DOCS:
        entries[f'{PROFILE}/docs/{filename}'] = (ROOT / filename).read_bytes()
    entries[f'{PROFILE}/docs/INSTALLATION.md'] = (ROOT / 'docs/INSTALLATION.md').read_bytes()
    for path in sorted((profile / 'licenses').glob('*')):
        entries[f'{PROFILE}/docs/licenses/{path.name}'] = path.read_bytes()
    # Windows batch files need CRLF line endings.
    entries[LAUNCHER.name] = LAUNCHER.read_bytes().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n')

    # Friends compare the fingerprint to confirm they have the same build before joining.
    inventory = [{'path': name, 'bytes': len(data), 'sha256': sha256(data)} for name, data in sorted(entries.items())]
    fingerprint = sha256(''.join(row['path'] + row['sha256'] for row in inventory).encode())[:12]
    entries[f'{PROFILE}/fd-package.json'] = (json.dumps({
        'format': 1, 'name': 'Frontier Defense Expanded', 'version': version, 'profile': PROFILE,
        'northstar': '1.31.13', 'build_fingerprint': fingerprint, 'mods': names,
        'dependency_archives_verified': True, 'source_manifests': receipt['source_manifests'],
        'files': inventory,
    }, indent=2) + '\n').encode()

    output.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output, 'x', compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for name, data in sorted(entries.items()):
            archive.writestr(name, data)
    with zipfile.ZipFile(output) as archive:
        if archive.testzip() is not None:
            raise RuntimeError('ZIP integrity check failed.')
        for row in inventory:
            data = archive.read(row['path'])
            if len(data) != row['bytes'] or sha256(data) != row['sha256']:
                raise RuntimeError('ZIP content mismatch: ' + row['path'])
    if not verify():
        raise RuntimeError('Source changed during packaging; build again.')
    digest = sha256(output.read_bytes())
    (output.parent / (output.name + '.sha256.txt')).write_text(f'{digest}  {output.name}\n', encoding='ascii')
    summary = {'archive': str(output), 'version': version, 'build_fingerprint': fingerprint,
               'files': len(entries), 'mods': len(names), 'bytes': output.stat().st_size, 'sha256': digest}
    print(json.dumps(summary, indent=2))
    return summary


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('--profile', type=Path, default=ROOT / '.local/build/R2NorthstarSoloFD', help='Clean build folder.')
    parser.add_argument('--output', type=Path, required=True, help='New .zip path, e.g. .fd-preparation/releases/FD-Expanded-0.1.0.zip')
    args = parser.parse_args()
    try:
        package(args.profile, args.output)
    except (RuntimeError, OSError, ValueError, KeyError, zipfile.BadZipFile) as error:
        print('FAIL:', error, file=sys.stderr)
        raise SystemExit(1)
