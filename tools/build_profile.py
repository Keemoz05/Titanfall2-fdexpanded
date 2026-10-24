"""Build a pinned FD profile in a fresh staging folder; never modify the game."""
from pathlib import Path, PurePosixPath
import argparse
import hashlib
import json
import shutil
import stat
import sys
import urllib.request
import zipfile

from verify_source import ROOT, digest, normalized, verify, source_layout, dependency_overrides

def contained(path, parent):
    path = path.resolve()
    parent = parent.resolve()
    if not path.is_relative_to(parent):
        raise RuntimeError('Path escapes the intended folder: ' + str(path))
    return path

def extract_archive(archive, directory, archive_digest):
    marker = directory / '.archive-sha256'
    if marker.is_file() and marker.read_text().strip() == archive_digest:
        return directory
    if directory.exists():
        raise RuntimeError('Incomplete extraction cache exists; choose another --cache: ' + str(directory))
    directory.mkdir(parents=True)
    with zipfile.ZipFile(archive) as package:
        for item in package.infolist():
            name = item.filename.replace('\\', '/')
            if PurePosixPath(name).is_absolute() or '..' in PurePosixPath(name).parts or ':' in name:
                raise RuntimeError('Unsafe archive path: ' + name)
            if stat.S_ISLNK(item.external_attr >> 16):
                raise RuntimeError('Archive symlinks are not supported: ' + name)
            contained(directory / name, directory)
        package.extractall(directory)
    marker.write_text(archive_digest + '\n', encoding='ascii')
    return directory

def find_mod(directory, folder_name):
    candidates = [p.parent for p in directory.rglob('mod.json') if p.parent.name.lower() == folder_name.lower()]
    if len(candidates) != 1:
        raise RuntimeError(f'Expected one {folder_name} in {directory}; found {len(candidates)}')
    return candidates[0]

def check_patched_files(mod_directory, records, phase):
    for item in records:
        path = contained(mod_directory / item['path'], mod_directory)
        expected = item[phase + '_sha256_lf']
        if expected is None:
            if path.exists():
                raise RuntimeError(f'Unexpected {phase} file: {path}')
        elif not path.is_file() or digest(normalized(path.read_bytes())) != expected:
            raise RuntimeError(f'Dependency {phase} hash mismatch: {path}')

def build(archive_directory, cache, output, download):
    if not verify():
        raise RuntimeError('Source verification failed.')
    layout, source_mods = source_layout()
    output = output.resolve()
    if output.exists():
        raise RuntimeError('Build output already exists; choose a fresh --output directory: ' + str(output))
    if output == ROOT or output in ROOT.parents or output.is_relative_to(source_mods.parent):
        raise RuntimeError('Build output must not replace the source repository or its parent folders.')
    lock = json.loads((ROOT / 'dependencies.lock.json').read_text(encoding='utf-8'))
    archive_directory.mkdir(parents=True, exist_ok=True)
    cache.mkdir(parents=True, exist_ok=True)
    dependencies = {}
    # Validate every archive before creating the output profile.
    for dependency in lock['dependencies']:
        archive = contained(archive_directory / dependency['archive'], archive_directory)
        if not archive.is_file():
            if not download:
                raise RuntimeError(f'Missing archive: {archive}\nDownload: {dependency["url"]}\nUse --download to fetch missing archives.')
            print('Downloading', dependency['id'], flush=True)
            request = urllib.request.Request(dependency['url'], headers={'User-Agent': 'Titanfall2-Solo-FD-Source-Build'})
            # A partial file is never accepted as an archive.
            partial = archive.with_suffix(archive.suffix + '.partial')
            with urllib.request.urlopen(request, timeout=60) as response, partial.open('wb') as destination:
                shutil.copyfileobj(response, destination)
            if digest(partial.read_bytes()) != dependency['sha256']:
                raise RuntimeError('Downloaded package hash mismatch; partial file retained for inspection: ' + str(partial))
            partial.replace(archive)
        if digest(archive.read_bytes()) != dependency['sha256']:
            raise RuntimeError('Package hash mismatch: ' + str(archive))
        print('Verified archive:', dependency['id'], flush=True)
        dependencies[dependency['id']] = extract_archive(archive, cache / dependency['id'] / dependency['sha256'][:16], dependency['sha256'])
    output.mkdir(parents=True)
    runtime_candidates = [p for p in dependencies['northstar-runtime'].rglob('Northstar.dll') if p.parent.name == 'R2Northstar']
    if len(runtime_candidates) != 1:
        raise RuntimeError('Expected one Northstar runtime profile in the archive.')
    runtime = runtime_candidates[0].parent
    for filename in ['Northstar.dll', 'LEGAL.txt']:
        source = runtime / filename
        if not source.is_file():
            raise RuntimeError('Runtime file missing: ' + filename)
        shutil.copy2(source, output / filename)
    upstream = dependencies['frontier-defense']
    for name in ['Northstar.Client', 'Northstar.Custom', 'Northstar.CustomServers']:
        shutil.copytree(find_mod(upstream, name), output / 'mods' / name)
    for key, name in [('titanframework', 'peepee.Titanframework'), ('archon', 'Moblin.Archon'), ('brute4', 'Dinorush.Brute4')]:
        shutil.copytree(find_mod(dependencies[key], name), output / 'mods' / name)
    shutil.copytree(find_mod(dependencies['entity-status'], 'Raintrap341.EntityStatus'),
                    output / 'mods/Raintrap341.EntityStatus', ignore=shutil.ignore_patterns('.git', 'bg.bmp', 'temp.bmp', 'PixPin_2024-10-23_17-39-30.bmp'))
    overrides = dependency_overrides()
    for group in overrides:
        mod = output / 'mods' / group['mod']
        check_patched_files(mod, group['files'], 'before')
        for item in group['files']:
            target = contained(mod / item['path'], mod)
            if item['after_sha256_lf'] is None:
                target.unlink()
            else:
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(source_mods / group['mod'] / item['path'], target)
        check_patched_files(mod, group['files'], 'after')
        print('Copied and verified live overrides:', group['mod'], flush=True)
    for name in layout['local_mods']:
        source = source_mods / name
        shutil.copytree(source, output / 'mods' / name,
                        ignore=shutil.ignore_patterns('__pycache__', '*.log', '*.tmp', '*.bak'))
    # Preserve package-root legal notices/credits when copying only mod folders.
    legal = output / 'licenses'
    legal.mkdir()
    for key in ['frontier-defense', 'archon', 'brute4']:
        matches = list(dependencies[key].rglob('LICENSE'))
        if len(matches) != 1:
            raise RuntimeError('Expected one pinned upstream license: ' + key)
        shutil.copy2(matches[0], legal / (key + '-MIT.txt'))
    for key in ['archon', 'brute4', 'titanframework', 'entity-status']:
        candidates = [p for p in dependencies[key].rglob('README.md') if len(p.relative_to(dependencies[key]).parts) <= 2]
        for index, source in enumerate(candidates):
            shutil.copy2(source, legal / (key + '-credits-' + str(index) + '.md'))
    for filename in ['LICENSE', 'THIRD_PARTY_NOTICES.md']:
        shutil.copy2(ROOT / filename, output / filename)
    (output / 'distribution-status.json').write_text(json.dumps({
        'public_release_ready': False,
        'pending': ['TitanFramework modification/redistribution permission', 'EntityStatus modification/redistribution permission', 'Adapted native game material distribution review', 'Natural full-match player acceptance'],
        'original_code_license': 'MIT', 'personal_data_included': False
    }, indent=2) + '\n', encoding='utf-8', newline='\n')
    # enabledmods is runtime state, generated from the actual current metadata.
    enabled = {'Version': 1}
    versions = {}
    for mod in sorted((output / 'mods').iterdir()):
        meta = json.loads((mod / 'mod.json').read_text(encoding='utf-8-sig'))
        enabled[meta['Name']] = {meta['Version']: True}
        versions[mod.name] = meta['Version']
    (output / 'enabledmods.json').write_text(json.dumps(enabled, indent=2) + '\n', encoding='utf-8', newline='\n')
    record = {'format': 2, 'game_version': lock['game_version'], 'mods': versions, 'dependency_archives_verified': True, 'live_dependency_overrides_verified': sum(len(g['files']) for g in overrides), 'game_started': False}
    (output / 'fd-source-build.json').write_text(json.dumps(record, indent=2) + '\n', encoding='utf-8', newline='\n')
    print('PASS: profile built at', output, flush=True)
    return record

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--archives', type=Path, default=ROOT / '.cache/packages')
    parser.add_argument('--cache', type=Path, default=ROOT / '.cache/extracted')
    parser.add_argument('--output', type=Path, default=ROOT / '.local/build/R2NorthstarSoloFD')
    parser.add_argument('--download', action='store_true', help='Fetch missing pinned archives from their original download sources.')
    args = parser.parse_args()
    try:
        build(args.archives.resolve(), args.cache.resolve(), args.output, args.download)
    except (RuntimeError, OSError, ValueError, zipfile.BadZipFile) as error:
        print('FAIL:', error, file=sys.stderr)
        raise SystemExit(1)
