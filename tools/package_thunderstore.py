"""Create a local Thunderstore-format candidate from a fresh verified build. Never upload."""
from pathlib import Path
import argparse
import hashlib
import json
import re
import sys
import zipfile
from PIL import Image
from verify_source import ROOT, verify


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def package(profile, output):
    if not verify():
        raise RuntimeError('Source checks failed.')
    profile = profile.resolve()
    output = output.resolve()
    if output.suffix != '.zip' or output.exists():
        raise RuntimeError('Choose a fresh .zip output path.')
    receipt = json.loads((profile / 'fd-source-build.json').read_text())
    if not receipt.get('dependency_archives_verified') or not receipt.get('live_dependency_overrides_verified'):
        raise RuntimeError('Use a verified clean profile build.')
    for name, expected in receipt.get('source_manifests', {}).items():
        if digest(ROOT / name) != expected:
            raise RuntimeError('Profile build is stale: ' + name)
    if len(receipt.get('source_manifests', {})) != 3:
        raise RuntimeError('Rebuild with source-manifest hashes.')
    # Byte-for-byte check all authoritative local files against the built copy.
    for row in json.loads((ROOT / 'manifests/local-source.json').read_text()):
        relative = Path(row['path']).relative_to('R2NorthstarSoloFD')
        built = profile / relative
        if built.read_bytes() != (ROOT / row['path']).read_bytes():
            raise RuntimeError('Built local file differs from current source: ' + str(relative))
    manifest = json.loads((ROOT / 'manifest.json').read_text())
    if not re.fullmatch(r'[A-Za-z0-9_]{1,128}', manifest['name']):
        raise RuntimeError('Invalid package name.')
    if not re.fullmatch(r'\d+\.\d+\.\d+', manifest['version_number']) or len(manifest['description']) > 250:
        raise RuntimeError('Invalid version or description.')
    if manifest['dependencies'] != ['northstar-Northstar-1.31.13']:
        raise RuntimeError('Review changes to the pinned runtime dependency.')
    with Image.open(ROOT / 'icon.png') as icon:
        if icon.format != 'PNG' or icon.size != (256, 256):
            raise RuntimeError('icon.png must be a 256x256 PNG.')
    readme = (ROOT / 'README.md').read_text(encoding='utf-8-sig')
    if re.search(r'file:///|[A-Za-z]:[/\\]Users[/\\]', readme):
        raise RuntimeError('README contains local-only media paths.')
    meta = json.loads((profile / 'mods/Local.FDRoguelike/mod.json').read_text())
    defaults = {item['Name']: item['DefaultValue'] for item in meta['ConVars']}
    shared = (profile / 'mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_shared.nut').read_text()
    if defaults['fd_rl_test_final_wave'] != '0' or 'FDRL_FINAL_WAVE_TEST_ENABLED = false' not in shared:
        raise RuntimeError('Final-wave testing must be disabled.')
    if defaults['fd_rl_saving'] != '1' or defaults['fd_rl_local_progression'] != '1':
        raise RuntimeError('Saving/progression must stay enabled.')
    entries = {}
    for directory in ['mods', 'licenses']:
        for path in sorted((profile / directory).rglob('*')):
            if path.is_file():
                name = path.relative_to(profile).as_posix()
                if path.name in {'.gitattributes', '.gitignore'}:
                    continue
                if path.is_symlink() or path.suffix.lower() in {'.exe', '.dll', '.pdb', '.log', '.dmp', '.bak', '.tmp', '.pyc'}:
                    raise RuntimeError('Non-release file: ' + name)
                if any(part.lower() in {'save_data', 'logs', 'runtime', 'plugins', '__pycache__', '.git'} for part in path.parts):
                    raise RuntimeError('Personal/runtime path: ' + name)
                entries[name] = path.read_bytes()
    for name in ['README.md', 'manifest.json', 'icon.png', 'CHANGELOG.md', 'LICENSE', 'THIRD_PARTY_NOTICES.md']:
        entries[name] = (ROOT / name).read_bytes()
    for name in ['fd-source-build.json', 'enabledmods.json']:
        entries[name] = (profile / name).read_bytes()
    entries['distribution-status.json'] = (ROOT / 'manifests/distribution-status.json').read_bytes()
    receipt['runtime_sha256'] = digest(profile / 'Northstar.dll')
    entries['fd-source-build.json'] = (json.dumps(receipt, indent=2) + '\n').encode()
    entries['INSTALLATION.md'] = (ROOT / 'docs/INSTALLATION.md').read_bytes()
    inventory = [{'path': name, 'bytes': len(data), 'sha256': hashlib.sha256(data).hexdigest()}
                 for name, data in sorted(entries.items())]
    entries['package-manifest.json'] = (json.dumps({'format': 1, 'public_release_ready': False, 'files': inventory}, indent=2) + '\n').encode()
    output.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output, 'x', compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for name, data in sorted(entries.items()):
            archive.writestr(name, data)
    with zipfile.ZipFile(output) as archive:
        if archive.testzip() is not None:
            raise RuntimeError('ZIP integrity failed.')
        for row in inventory:
            data = archive.read(row['path'])
            if len(data) != row['bytes'] or hashlib.sha256(data).hexdigest() != row['sha256']:
                raise RuntimeError('ZIP inventory mismatch: ' + row['path'])
    # Catch concurrent edits rather than claiming the artifact is current.
    if not verify():
        raise RuntimeError('Source changed during packaging; candidate must be rebuilt.')
    summary = {'archive': str(output), 'files': len(entries), 'bytes': output.stat().st_size,
               'sha256': digest(output), 'technical_package_checks_passed': True,
               'public_release_ready': False, 'game_binaries_included': False,
               'version': manifest['version_number'], 'runtime_dependency': manifest['dependencies'][0]}
    print(json.dumps(summary, indent=2))
    return summary


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--profile', required=True, type=Path)
    parser.add_argument('--output', required=True, type=Path)
    args = parser.parse_args()
    try:
        package(args.profile, args.output)
    except (RuntimeError, OSError, ValueError, KeyError, zipfile.BadZipFile) as error:
        print('FAIL:', error, file=sys.stderr)
        raise SystemExit(1)
