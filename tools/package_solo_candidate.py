"""Package a verified, clean profile for local review; never publish it."""
from pathlib import Path
import argparse, hashlib, json, shutil, zipfile
parser=argparse.ArgumentParser()
parser.add_argument('--root',type=Path,required=True)
parser.add_argument('--profile',type=Path,required=True)
parser.add_argument('--output',type=Path,required=True)
args=parser.parse_args()
root=args.root.resolve(); profile=args.profile.resolve(); output=args.output.resolve()
receipt=json.loads((profile/'fd-source-build.json').read_text())
if not receipt.get('dependency_archives_verified') or not receipt.get('live_dependency_overrides_verified'):
    raise SystemExit('A verified clean source build is required')
for forbidden in ['save_data','logs','runtime','plugins','packages']:
    if (profile/forbidden).exists(): raise SystemExit('Personal/runtime folder in release profile: '+forbidden)
for path in profile.rglob('*'):
    if path.is_file() and (path.suffix.lower() in {'.pdb','.log','.dmp','.bak','.tmp','.pyc'} or path.is_symlink()):
        raise SystemExit('Non-release file in profile: '+str(path))
if output.exists(): raise SystemExit('Choose a fresh output package folder')
output.mkdir(parents=True)
shutil.copytree(profile,output/'R2NorthstarSoloFD')
shutil.copy2(root/'tools/Install-Profile.ps1',output/'Install-Profile.ps1')
(output/'Install.ps1').write_text('''$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms
$fdPicker=New-Object System.Windows.Forms.FolderBrowserDialog
$fdPicker.Description='Choose your Titanfall 2 folder with Northstar installed'
if($fdPicker.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK){return}
$fdGameRoot=$fdPicker.SelectedPath
$fdUpdate=Test-Path -LiteralPath (Join-Path $fdGameRoot 'R2NorthstarSoloFD')
try {
    & (Join-Path $PSScriptRoot 'Install-Profile.ps1') -GameRoot $fdGameRoot -BuiltProfile (Join-Path $PSScriptRoot 'R2NorthstarSoloFD') -Update:$fdUpdate
    [System.Windows.Forms.MessageBox]::Show('Installed. Open Solo Frontier Defense.lnk in your game folder.','Solo Frontier Defense')|Out-Null
} catch {
    [System.Windows.Forms.MessageBox]::Show($_.Exception.Message,'Solo Frontier Defense installation failed')|Out-Null
    throw
}
''',encoding='utf-8',newline='\r\n')
(output/'Install.cmd').write_text('@echo off\r\npowershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install.ps1"\r\nif errorlevel 1 pause\r\n',encoding='ascii',newline='')
(output/'README.txt').write_text('''SOLO FRONTIER DEFENSE - LOCAL REVIEW CANDIDATE

Requires Windows, your own Titanfall 2 installation (tested 2.0.11.0),
and Northstar 1.31.13 already installed. Python and Git are not needed.

1. Extract this ZIP outside the game folder.
2. Close the game and local dedicated server normally.
3. Double-click Install.cmd and select the Titanfall 2 folder.
4. Open Solo Frontier Defense.lnk in the game folder.
5. Choose Solo Frontier Defense, map/difficulty, and Start New Run.

An existing Solo FD installation is backed up before updating. Saves,
profile preferences and the original default Northstar profile are preserved.
Backups are FD-install-backup-* folders inside the game folder.
Do not delete backups until you have confirmed the update and your saves.
Restore an old Solo FD version only while the game/server are closed: keep the
new profile under another name, then restore the backed-up R2NorthstarSoloFD
folder to its original name. Preserve your newest save_data separately first.

The final report covers the entire run, including Resume sessions, and remains
open until Continue returns directly to Solo setup. Extra Aegis XP is retained.
Older saves without a whole-run report show a clear earlier-session limitation.

This candidate is NOT cleared for public redistribution. See
R2NorthstarSoloFD/distribution-status.json and THIRD_PARTY_NOTICES.md.
Natural full-match player acceptance and dependency permissions remain pending.
''',encoding='utf-8',newline='\r\n')
rows=[]
for path in sorted(output.rglob('*')):
    if path.is_file(): rows.append({'path':path.relative_to(output).as_posix(),'bytes':path.stat().st_size,'sha256':hashlib.sha256(path.read_bytes()).hexdigest()})
(output/'package-manifest.json').write_text(json.dumps({'format':1,'public_release_ready':False,'files':rows},indent=2)+'\n',encoding='utf-8')
archive=output.with_suffix('.zip')
if archive.exists(): raise SystemExit('Archive already exists')
with zipfile.ZipFile(archive,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as z:
    for path in sorted(output.rglob('*')):
        if path.is_file(): z.write(path,path.relative_to(output).as_posix())
with zipfile.ZipFile(archive) as z:
    if z.testzip() is not None: raise SystemExit('ZIP integrity verification failed')
print(json.dumps({'archive':str(archive),'bytes':archive.stat().st_size,'sha256':hashlib.sha256(archive.read_bytes()).hexdigest(),'files':len(rows)+1,'public_release_ready':False}))
