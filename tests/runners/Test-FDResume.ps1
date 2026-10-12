param(
 [Parameter(Mandatory=$true)][string]$GameRoot,
 [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
 [Parameter(Mandatory=$true)][ValidateSet('write','read-combat','read-intermission')][string]$Stage,
 [Parameter(Mandatory=$true)][string]$Records,
 [ValidateRange(37017,37029)][int]$Port=37018
)
$ErrorActionPreference='Stop'
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTestRoot=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation\testing'))
$fdProfileName='.fd-preparation\testing\fd-resume\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
$fdRecords=[IO.Path]::GetFullPath((Join-Path $fdRoot $Records))
foreach($fdPath in @($fdProfile,$fdRecords)){if(-not $fdPath.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test path escaped testing directory'}}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw 'Test port occupied'}
$fdReport=Join-Path $fdRoot '.fd-preparation\test-results\fd-resume-2026-10-12'
New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD\Northstar.dll') -Destination $fdProfile
foreach($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDRoguelike','Local.FDSolo','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4')){
 Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD\mods\'+$fdName)) -Destination (Join-Path $fdProfile 'mods') -Recurse
}
$fdSaveFolder=Join-Path $fdProfile 'save_data\Local.FDRoguelike'
if($Stage -ne 'write'){
 New-Item -ItemType Directory -Path $fdSaveFolder -Force|Out-Null
 foreach($fdRecord in Get-ChildItem -LiteralPath $fdRecords -File){Copy-Item -LiteralPath $fdRecord.FullName -Destination $fdSaveFolder}
}
$fdMod=Join-Path $fdProfile 'mods\Local.FDRoguelike'
$fdFixture=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_resume_verify.nut') -Raw
Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_resume_verify.nut') -Destination (Join-Path $fdMod 'mod\scripts\vscripts\fd_resume_verify.nut')
$fdCheckpoint=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_checkpoints.nut'
[IO.File]::WriteAllText($fdCheckpoint,(Get-Content -LiteralPath $fdCheckpoint -Raw)+"`n"+$fdFixture.Replace('untyped','').Replace('globalize_all_functions',''),[Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText($fdCheckpoint,(Get-Content -LiteralPath $fdCheckpoint -Raw).Replace('    FDRL_Message( player, "Resumed wave', '    player.s.fdResumeInitialMeter <- PlayerEarnMeter_GetOwnedFrac(player)'+"`n"+'    FDRL_Message( player, "Resumed wave'),[Text.UTF8Encoding]::new($false))
$fdServer=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_server.nut'
[IO.File]::WriteAllText($fdServer,(Get-Content -LiteralPath $fdServer -Raw).Replace('untyped',"untyped`nglobal function FDRL_HandleCommand"),[Text.UTF8Encoding]::new($false))
$fdStorage=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_storage.nut'
$fdText=(Get-Content -LiteralPath $fdStorage -Raw).Replace('    try { NSSaveJSONFile( path, data ) }','    if (GetConVarBool("fd_resume_fail_write") && path=="fd_run_v1.head.json") { print("[FD-RESUME] INJECTED commit write failure"); return false }'+"`n"+'    try { NSSaveJSONFile( path, data ) }')
[IO.File]::WriteAllText($fdStorage,$fdText,[Text.UTF8Encoding]::new($false))
$fdMeta=Get-Content -LiteralPath (Join-Path $fdMod 'mod.json') -Raw|ConvertFrom-Json
$fdMeta.Scripts+=@{Path='fd_resume_verify.nut';RunOn='UI || CLIENT';UICallback=@{After='FDResume_UIInit'};ClientCallback=@{After='FDResume_ClientInit'}}
($fdMeta.Scripts|Where-Object Path -eq 'fd_rl_checkpoints.nut')|ForEach-Object {$_|Add-Member -NotePropertyName ServerCallback -NotePropertyValue @{After='FDResume_ServerInit'}}
$fdMeta.ConVars+=@{Name='fd_resume_stage';DefaultValue=$Stage},@{Name='fd_resume_port';DefaultValue=[string]$Port},@{Name='fd_resume_done';DefaultValue='0'},@{Name='fd_resume_fail_write';DefaultValue='0'}
$fdMeta.ConVars+=@{Name='fd_resume_abandon';DefaultValue='0'},@{Name='fd_resume_no_launch';DefaultValue='0'},@{Name='fd_resume_new_start';DefaultValue='0'}
$fdMeta.ConVars+=@{Name='fd_resume_weapons';DefaultValue='0'}
$fdSolo=Join-Path $fdProfile 'mods\Local.FDSolo\mod\scripts\vscripts\fd_solo.nut'
[IO.File]::WriteAllText($fdSolo,(Get-Content -LiteralPath $fdSolo -Raw).Replace('    thread FDSolo_Launch( mapName, playlist, port, attempt )','    if(GetConVarBool("fd_resume_no_launch")) { SetConVarInt("fd_resume_new_start",1); return }'+"`n"+'    thread FDSolo_Launch( mapName, playlist, port, attempt )'),[Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText((Join-Path $fdMod 'mod.json'),($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
$fdProcess=$null; $fdLog=$null; $fdText=''; $fdPass=$false; $fdStarted=Get-Date
try {
 $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w','1280','-h','900','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port")
 $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
 Write-Output "Started test-owned PID $($fdProcess.Id)"
 $fdDeadline=(Get-Date).AddSeconds(260)
 do {
  Start-Sleep -Seconds 1
  $fdProcess.Refresh()
  if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')) {
   $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt'|Where-Object {$_.CreationTime -ge $fdStarted.AddSeconds(-1)}|Sort-Object CreationTime|Select-Object -First 1
   if($fdCandidate){$fdLog=$fdCandidate.FullName; $fdText=Get-Content -LiteralPath $fdLog -Raw}
   if($fdText -match '\[FD-RESUME\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|\[FD-RESUME\] PASS UI save/leave'){break}
  }
 }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
 $fdPass=$fdText -match '\[FD-RESUME\] PASS UI save/leave' -and $fdText -notmatch '\[FD-RESUME\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError'
 if($Stage -eq 'read-intermission'){$fdPass=$fdPass -and $fdText -match '\[FD-RESUME\] PASS abandonment, replacement'}
} finally {
 if($fdProcess){
  $fdProcess.Refresh()
  if(-not $fdProcess.HasExited){
   $fdIdentity=Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
   if($null -eq $fdIdentity -or $fdIdentity.ExecutablePath -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or -not $fdIdentity.CommandLine.Contains('-profile='+$fdProfileName)){throw 'Refusing to stop a process with changed identity'}
   Stop-Process -Id $fdProcess.Id
   $fdProcess.WaitForExit(5000)|Out-Null
  }
 }
 if($fdLog){Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))}
 if($fdPass){
  New-Item -ItemType Directory -Path $fdRecords -Force|Out-Null
  foreach($fdRecord in Get-ChildItem -LiteralPath $fdSaveFolder -Filter 'fd_*.json' -File){Copy-Item -LiteralPath $fdRecord.FullName -Destination $fdRecords -Force}
 }
 $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
 if(-not $fdResolved.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Cleanup escaped testing directory'}
 Remove-Item -LiteralPath $fdResolved -Recurse -Force
 @{label=$Label;stage=$Stage;pass=$fdPass;profileRemoved=$true;pid=if($fdProcess){$fdProcess.Id}else{$null}}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n"|Where-Object {$_ -match '\[FD-RESUME\]|\[FDRL-CHECKPOINT\]|COMPILE ERROR|SCRIPT ERROR' -and $_ -notmatch 'flush'}|Select-Object -Last 25
if(-not $fdPass){throw 'Native save/resume check failed; see retained logs'}
