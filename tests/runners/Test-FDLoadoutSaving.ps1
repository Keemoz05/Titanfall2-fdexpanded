param(
 [Parameter(Mandatory=$true)][string]$GameRoot,
 [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
 [ValidateSet('inspect','write','read')][string]$Stage='inspect',
 [string]$Records='.fd-preparation/testing/fd-loadouts/records',
 [switch]$BeforeFix,
 [switch]$FailFirstWrite,
 [ValidateRange(37017,37029)][int]$Port=37025
)
$ErrorActionPreference='Stop'
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTesting=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation/testing'))
$fdName='.fd-preparation\testing\fd-loadouts\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdName))
$fdRecords=[IO.Path]::GetFullPath((Join-Path $fdRoot $Records))
foreach($fdPath in @($fdProfile,$fdRecords)) {
 if(-not $fdPath.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test path escaped testing root'}
}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh label'}
if($Stage -eq 'write' -and (Test-Path -LiteralPath $fdRecords)){throw 'Choose a fresh records path'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw 'Test port occupied'}
$fdReport=Join-Path $fdRoot '.fd-preparation/test-results/fd-loadouts-2026-10-15'
New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/Northstar.dll') -Destination $fdProfile
foreach($fdModName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDBetterKits','Local.FDRoguelike','Local.FDSolo','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4','Raintrap341.EntityStatus')){
 Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD/mods/'+$fdModName)) -Destination (Join-Path $fdProfile 'mods') -Recurse
}
$fdSave=Join-Path $fdProfile 'save_data/Local.FDRoguelike'
New-Item -ItemType Directory -Path $fdSave -Force|Out-Null
$fdSeed=if($Stage -eq 'read'){$fdRecords}else{Join-Path $fdRoot 'R2NorthstarSoloFD/save_data/Local.FDRoguelike'}
foreach($fdRecord in Get-ChildItem -LiteralPath $fdSeed -Filter 'fd_profile_v1*.json' -File){Copy-Item -LiteralPath $fdRecord.FullName -Destination $fdSave}
$fdMod=Join-Path $fdProfile 'mods/Local.FDRoguelike'
$fdScript=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_profile.nut'
if($BeforeFix){
 # Disable only this change in the disposable copy; retain earlier gameplay fixes.
 foreach($fdFile in @('mods/peepee.Titanframework/mod/scripts/vscripts/sh_loadouts.nut','mods/Northstar.CustomServers/mod/scripts/vscripts/_loadouts_mp.gnut','mods/peepee.Titanframework/mod/scripts/vscripts/titanframework/io_persistence/server/io_persistence_server.gnut')){
  $fdPath=Join-Path $fdProfile $fdFile
  $fdOld=Get-Content -LiteralPath $fdPath -Raw
  $fdOld=[regex]::Replace($fdOld,'(?m)^\s*FDRL_ProfileLoadoutChanged\(player\)\r?\n','')
  $fdOld=$fdOld.Replace('if (FDRL_RestoreTitanMenuCache(loadoutIndex)) return','').Replace('FDRL_TitanMenuIndex(player)','GetPersistentSpawnLoadoutIndex( player, "titan" )')
  [IO.File]::WriteAllText($fdPath,$fdOld,[Text.UTF8Encoding]::new($false))
 }
}
$fdFixture=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_loadout_saving_verify.nut') -Raw
[IO.File]::WriteAllText($fdScript,(Get-Content -LiteralPath $fdScript -Raw)+"`n"+$fdFixture,[Text.UTF8Encoding]::new($false))
$fdMetaPath=Join-Path $fdMod 'mod.json'
$fdMeta=Get-Content -LiteralPath $fdMetaPath -Raw|ConvertFrom-Json
($fdMeta.Scripts|Where-Object Path -eq 'fd_rl_profile.nut').UICallback.After='FDLoadout_TestUIInit'
# Keep the real profile startup; the test callback only adds its own observer.
Add-Content -LiteralPath $fdScript -Value "`n#if UI`nvoid function FDLoadout_TestUIInit() { FDRL_ProfileUIInit(); FDLoadout_UIInit() }`n#endif"
($fdMeta.Scripts|Where-Object Path -eq 'fd_rl_profile.nut')|ForEach-Object {$_|Add-Member -NotePropertyName ServerCallback -NotePropertyValue @{After='FDLoadout_ServerInit'}}
$fdMeta.ConVars+=@{Name='fd_loadout_stage';DefaultValue=$Stage},@{Name='fd_loadout_phase';DefaultValue='0'},@{Name='fd_loadout_port';DefaultValue=[string]$Port}
$fdMeta.ConVars+=@{Name='fd_loadout_label';DefaultValue=$Label}
$fdMeta.ConVars+=@{Name='fd_loadout_inject_failure';DefaultValue=$(if($FailFirstWrite){'1'}else{'0'})}
if($FailFirstWrite){
 $fdStorage=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_storage.nut'
 $fdStorageText=Get-Content -LiteralPath $fdStorage -Raw
 $fdStorageText=$fdStorageText.Replace('    try { NSSaveJSONFile( path, data ) }',@'
    #if CLIENT
    if(path=="fd_profile_v1.head.json" && GetConVarInt("fd_loadout_phase")>=1 && GetConVarBool("fd_loadout_inject_failure"))
    { SetConVarBool("fd_loadout_inject_failure",false); print("[FD-LOADOUT] INJECTED first edit head-write failure"); return false }
    #endif
    try { NSSaveJSONFile( path, data ) }
'@)
 [IO.File]::WriteAllText($fdStorage,$fdStorageText,[Text.UTF8Encoding]::new($false))
}
[IO.File]::WriteAllText($fdMetaPath,($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
$fdProcess=$null; $fdLog=$null; $fdText=''; $fdPass=$false; $fdStarted=Get-Date
try {
 $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdName),'-noplugins','-novid','-nosound','-windowed','-w','1280','-h','900','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+ns_report_server_to_masterserver','0')
 $fdArgs+=@('+fd_solo_active','1','+setplaylist','fd_easy','+mp_gamemode','fd','+map','mp_homestead')
 $fdArgs+=@('+not_focus_sleep','0','+sp_not_focus_pause','0','+host_sleep','0')
 $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
 Write-Output "Started test-owned PID $($fdProcess.Id)"
 $fdDeadline=(Get-Date).AddSeconds(210)
 do {
  Start-Sleep -Seconds 1
  $fdProcess.Refresh()
  $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' -ErrorAction SilentlyContinue|Sort-Object CreationTime|Select-Object -First 1
  if($fdCandidate){$fdLog=$fdCandidate.FullName; $fdText=Get-Content -LiteralPath $fdLog -Raw}
  if($fdText -match '\[FD-LOADOUT\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError'){break}
  $fdPass=if($Stage -eq 'inspect'){$fdText -match '\[FD-LOADOUT\] PASS inspected'}elseif($Stage -eq 'write'){$fdText -match '\[FD-LOADOUT\] PASS save-on-change' -and $fdText -match '\[FD-LOADOUT\] PASS server accepted'}else{$fdText -match '\[FD-LOADOUT\] PASS fresh-process' -and $fdText -match '\[FD-LOADOUT\] PASS restarted server'}
  if($fdPass){break}
 }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
} finally {
 if($fdProcess){
  $fdProcess.Refresh()
  if(-not $fdProcess.HasExited){
   $fdIdentity=Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
   if($null -eq $fdIdentity -or $fdIdentity.ExecutablePath -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or -not $fdIdentity.CommandLine.Contains('-profile='+$fdName)){throw 'Refusing to stop a process with changed identity'}
   # Deliberately stop this test process without Save/Leave, like an interrupted session.
   Stop-Process -Id $fdProcess.Id
   $fdProcess.WaitForExit(5000)|Out-Null
  }
 }
 if($fdLog){Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))}
 foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2/screenshots') -Filter ('fd_native_loadouts_'+$Label+'-*.jpg') -File -ErrorAction SilentlyContinue){
  Copy-Item -LiteralPath $fdImage.FullName -Destination $fdReport
  Remove-Item -LiteralPath $fdImage.FullName
 }
 $fdPass=$fdPass -and $fdText -notmatch '\[FD-LOADOUT\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'
 if($FailFirstWrite){$fdPass=$fdPass -and $fdText -match '\[FD-LOADOUT\] INJECTED first edit'}
 if($Stage -eq 'write' -and $fdPass){
  New-Item -ItemType Directory -Path $fdRecords -Force|Out-Null
  Get-ChildItem -LiteralPath $fdSave -File|ForEach-Object {Copy-Item -LiteralPath $_.FullName -Destination $fdRecords}
 }
 $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
 if(-not $fdResolved.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Cleanup escaped testing root'}
 for($fdAttempt=0;$fdAttempt -lt 5;$fdAttempt++){
  try{Remove-Item -LiteralPath $fdResolved -Recurse -Force;break}catch{if($fdAttempt -eq 4){throw};Start-Sleep -Milliseconds 500}
 }
 @{label=$Label;stage=$Stage;pass=$fdPass;profileRemoved=$true;pid=if($fdProcess){$fdProcess.Id}else{$null}}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n"|Where-Object {$_ -match '\[FD-LOADOUT\]|COMPILE ERROR|SCRIPT ERROR' -and $_ -notmatch 'test log flush'}|Select-Object -Last 25
if(-not $fdPass){throw 'Native loadout check failed; see retained results'}
