param([Parameter(Mandatory=$true)][string]$Installer,[Parameter(Mandatory=$true)][string]$Scratch)
$ErrorActionPreference='Stop'
if(Test-Path -LiteralPath $Scratch){throw 'Choose a fresh installer test directory.'}
New-Item -ItemType Directory -Path $Scratch | Out-Null
$fdGame=Join-Path $Scratch 'game'
$fdBuild=Join-Path $Scratch 'build'
New-Item -ItemType Directory -Path $fdGame,$fdBuild,(Join-Path $fdGame 'R2Northstar') | Out-Null
foreach($fdName in @('Titanfall2.exe','NorthstarLauncher.exe')){[IO.File]::WriteAllText((Join-Path $fdGame $fdName),'test-only placeholder')}
[IO.File]::WriteAllText((Join-Path $fdBuild 'Northstar.dll'),'test-only placeholder')
[IO.File]::WriteAllText((Join-Path $fdBuild 'fd-source-build.json'),'{}')
[IO.File]::WriteAllText((Join-Path $fdBuild 'new-source.txt'),'version one')
[IO.File]::WriteAllText((Join-Path $fdGame 'R2Northstar/keep.txt'),'normal profile sentinel')
[IO.File]::WriteAllText((Join-Path $fdGame 'ns_startup_args.txt'),'startup sentinel')
& $Installer -GameRoot $fdGame -BuiltProfile $fdBuild -WhatIf
if(Test-Path -LiteralPath (Join-Path $fdGame 'R2NorthstarSoloFD')){throw 'WhatIf installed a profile'}
& $Installer -GameRoot $fdGame -BuiltProfile $fdBuild
$fdInstalled=Join-Path $fdGame 'R2NorthstarSoloFD'
New-Item -ItemType Directory -Path (Join-Path $fdInstalled 'save_data') | Out-Null
[IO.File]::WriteAllText((Join-Path $fdInstalled 'save_data/player.json'),'save sentinel')
[IO.File]::WriteAllText((Join-Path $fdInstalled 'preferences.cfg'),'preference sentinel')
New-Item -ItemType Directory -Path (Join-Path $fdInstalled 'runtime') | Out-Null
[IO.File]::WriteAllText((Join-Path $fdInstalled 'runtime/stale-code.txt'),'old generated code')
$fdRefused=$false
try { & $Installer -GameRoot $fdGame -BuiltProfile $fdBuild } catch {$fdRefused=$true}
if(-not $fdRefused){throw 'Fresh install silently overwrote an existing profile'}
[IO.File]::WriteAllText((Join-Path $fdBuild 'new-source.txt'),'version two')
& $Installer -GameRoot $fdGame -BuiltProfile $fdBuild -Update
if([IO.File]::ReadAllText((Join-Path $fdInstalled 'new-source.txt')) -ne 'version two'){throw 'Update did not deploy new source'}
if([IO.File]::ReadAllText((Join-Path $fdInstalled 'save_data/player.json')) -ne 'save sentinel'){throw 'Update lost saves'}
if([IO.File]::ReadAllText((Join-Path $fdInstalled 'preferences.cfg')) -ne 'preference sentinel'){throw 'Update lost preferences'}
if(Test-Path -LiteralPath (Join-Path $fdInstalled 'runtime/stale-code.txt')){throw 'Update restored stale generated code'}
if([IO.File]::ReadAllText((Join-Path $fdGame 'R2Northstar/keep.txt')) -ne 'normal profile sentinel'){throw 'Default Northstar profile changed'}
if([IO.File]::ReadAllText((Join-Path $fdGame 'ns_startup_args.txt')) -ne 'startup sentinel'){throw 'Shared startup arguments changed'}
$fdShell=New-Object -ComObject WScript.Shell
$fdLink=$fdShell.CreateShortcut((Join-Path $fdGame 'Solo Frontier Defense.lnk'))
if($fdLink.Arguments -notmatch '-profile=R2NorthstarSoloFD' -or $fdLink.Arguments -match '-w | -h '){throw 'Shortcut does not isolate the profile or forces a display resolution'}
$fdBackups=@(Get-ChildItem -LiteralPath $fdGame -Directory -Filter 'FD-install-backup-*')
if($fdBackups.Count -ne 2){throw 'Installation/update backup count differs'}
Write-Output 'PASS: WhatIf, first install, existing-profile refusal, update/save/config preservation, untouched default profile/startup and isolated shortcut.'
