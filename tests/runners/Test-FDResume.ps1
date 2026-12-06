param(
 [Parameter(Mandatory=$true)][string]$GameRoot,
 [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
 [Parameter(Mandatory=$true)][ValidateSet('write','read-combat','read-intermission')][string]$Stage,
 [Parameter(Mandatory=$true)][string]$Records,
 [ValidateRange(37017,37029)][int]$Port=37018,
 [switch]$ProfileBatching,
 [switch]$ProgressionMenus,
 [switch]$ReviewFixes,
 [switch]$AegisAudit,
 [switch]$SquadCheckpoint,
 [switch]$ArcTrapCheckpoint,
 [switch]$ArcTrapBaseline,
 [switch]$ReadyGate,
 [switch]$Interactive
)
$ErrorActionPreference='Stop'
if($ArcTrapBaseline -and (-not $ArcTrapCheckpoint -or $Stage -ne 'write')){throw 'ArcTrapBaseline requires ArcTrapCheckpoint and the write stage'}
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTestRoot=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation\testing'))
$fdProfileName='.fd-preparation\testing\fd-resume\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
$fdRecords=[IO.Path]::GetFullPath((Join-Path $fdRoot $Records))
foreach($fdPath in @($fdProfile,$fdRecords)){if(-not $fdPath.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test path escaped testing directory'}}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw 'Test port occupied'}
$fdReport=Join-Path $fdRoot $(if($ArcTrapCheckpoint){'.fd-preparation\test-results\fd-arc-trap-2026-10-21'}else{'.fd-preparation\test-results\fd-resume-2026-10-12'})
New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD\Northstar.dll') -Destination $fdProfile
foreach($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDBetterKits','Local.FDRoguelike','Local.FDSolo','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4','Raintrap341.EntityStatus')){
 Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD\mods\'+$fdName)) -Destination (Join-Path $fdProfile 'mods') -Recurse
}
$fdSaveFolder=Join-Path $fdProfile 'save_data\Local.FDRoguelike'
if($Stage -ne 'write'){
 New-Item -ItemType Directory -Path $fdSaveFolder -Force|Out-Null
 foreach($fdRecord in Get-ChildItem -LiteralPath $fdRecords -File){Copy-Item -LiteralPath $fdRecord.FullName -Destination $fdSaveFolder}
 if($ArcTrapCheckpoint){
  # Keep the synthetic carried Arc Trap on top, matching the reported Resume.
  foreach($fdRunFile in Get-ChildItem -LiteralPath $fdSaveFolder -Filter 'fd_run_v1.*.json' | Where-Object Name -In @('fd_run_v1.a.json','fd_run_v1.b.json')){
   $fdRunRecord=Get-Content -LiteralPath $fdRunFile.FullName -Raw | ConvertFrom-Json
   foreach($fdPlayer in $fdRunRecord.payload.players.PSObject.Properties.Value){
    $fdPlayer.inventoryState=@($fdPlayer.inventoryState | Where-Object ref -ne 'burnmeter_arc_trap')+@($fdPlayer.inventoryState | Where-Object ref -eq 'burnmeter_arc_trap')
    $fdPlayer.inventory=@($fdPlayer.inventoryState | ForEach-Object {$_.ref})
   }
   [IO.File]::WriteAllText($fdRunFile.FullName,($fdRunRecord | ConvertTo-Json -Depth 100),[Text.UTF8Encoding]::new($false))
  }
 }
 if($ReviewFixes -and $Stage -eq 'read-combat'){
  # Recreate the old zero-float checkpoint only in this fresh test profile.
  foreach($fdRun in Get-ChildItem -LiteralPath $fdSaveFolder -Filter 'fd_run_v1.*.json' | Where-Object Name -In @('fd_run_v1.a.json','fd_run_v1.b.json')){
   $fdLegacy=Get-Content -LiteralPath $fdRun.FullName -Raw
   $fdLegacy=[regex]::Replace($fdLegacy,'("monarch"\s*:\s*\{[^}]*"scaling"\s*:\s*)0(?![.\d])','${1}0.0')
   [IO.File]::WriteAllText($fdRun.FullName,$fdLegacy,[Text.UTF8Encoding]::new($false))
  }
 }
}
$fdMod=Join-Path $fdProfile 'mods\Local.FDRoguelike'
# Keep the save-enabled fixture explicit; current installed source also enables manual saving.
$fdSharedPath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_shared.nut'
[IO.File]::WriteAllText($fdSharedPath,(Get-Content -LiteralPath $fdSharedPath -Raw).Replace('const bool FDRL_RUN_SAVING_ENABLED = false','const bool FDRL_RUN_SAVING_ENABLED = true'),[Text.UTF8Encoding]::new($false))
$fdFixture=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_resume_verify.nut') -Raw
if($ArcTrapCheckpoint){
 $fdArcFixture=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_arc_trap_verify.nut') -Raw
 $fdFixture=$fdFixture.Replace('void function FDResume_ServerInit() { AddCallback_EntitiesDidLoad','void function FDResume_ServerInit() { ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength()); AddCallback_EntitiesDidLoad')
 $fdFixture=$fdFixture.Replace('            run.shared.ranks.magazine=2','            waitthread FDArc_Seed(player)'+"`n"+'            run.shared.ranks.magazine=2')
 $fdFixture=$fdFixture.Replace('            if(stage=="read-combat")','            waitthread FDArc_Resumed(player,expect table(saved.payload))'+"`n"+'            if(stage=="read-combat")')
 $fdFixture+="`n"+$fdArcFixture
 if($ArcTrapBaseline){
  $fdArcPath=Join-Path $fdMod 'mod/scripts/vscripts/weapons/mp_weapon_arc_trap.nut'
  $fdArcSource=(Get-Content -LiteralPath $fdArcPath -Raw).Replace('    bool temporary = !IsValid(weapon)','    weapon = null // Baseline only: reproduce the old second-slot give.'+"`n"+'    bool temporary = true')
  [IO.File]::WriteAllText($fdArcPath,$fdArcSource,[Text.UTF8Encoding]::new($false))
 }
}
if($SquadCheckpoint){
 $fdFixture=$fdFixture.Replace('            SetMoneyForPlayer(player,301)',@'
            run.mortarHunter <- true
            FDRL_MortarAttach(player,FDRL_MortarCreate(player,player.GetOrigin()))
            run.retry.mortarOwned <- true
            SetMoneyForPlayer(player,301)
'@)
 $fdFixture=$fdFixture.Replace('            SetMoneyForPlayer(player,9)',@'
            array<entity> liveSquad=FDRL_MortarLiving(expect table(FDRL_MortarSquad(run)))
            liveSquad[0].SetHealth(87)
            for(int i=1;i<liveSquad.len();i++) liveSquad[i].Destroy()
            FDResume_Check(FDRL_MortarCount(run)==1,"Combat squad damage seeded after starting checkpoint")
            print("[FD-RESUME-SQUAD] PASS write wave-start four drones; later damage rolls back")
            SetMoneyForPlayer(player,9)
'@)
 $fdFixture=$fdFixture.Replace('            if(stage=="read-combat")',@'
            FDResume_Check(FDRL_MortarOwned(run) && "mortar" in snapshot && FDRL_MortarCount(run)==snapshot.mortar.units.len(),"Owned squad restored with saved surviving count")
            array<entity> restoredSquad=FDRL_MortarLiving(expect table(FDRL_MortarSquad(run)))
            for(int i=0;i<restoredSquad.len();i++) FDResume_Check(restoredSquad[i].GetOwner()==player && restoredSquad[i].GetHealth()==snapshot.mortar.units[i].health,"Squad owner and saved health restored")
            FDResume_Check((expect table(FDRL_MortarSquad(run))).refreshedWave==snapshot.mortar.refreshedWave,"Squad wave restoration marker retained")
            if(stage=="read-combat")
'@)
 $fdFixture=$fdFixture.Replace('                FDRL_WaveEnd(0,false)',@'
                FDResume_Check(restoredSquad.len()==4,"Combat Resume rewinds drone losses to wave start")
                restoredSquad[0].SetHealth(87)
                restoredSquad[2].Destroy()
                restoredSquad[3].Destroy()
                FDRL_MortarStartWave(player,0)
                FDResume_Check(FDRL_MortarCount(run)==2 && restoredSquad[0].GetHealth()==87,"Same-wave Resume cannot add a full restoration")
                print("[FD-RESUME-SQUAD] PASS combat restore, owners, no same-wave refill and partial intermission seed")
                FDRL_WaveEnd(0,false)
'@)
 $fdFixture=$fdFixture.Replace('                FDRL_WaveEnd(WaveSpawnEvents.len()-1,true)',@'
                FDResume_Check(restoredSquad.len()==2 && restoredSquad[0].GetHealth()==87,"Intermission Resume keeps partial squad health/count")
                FDRL_MortarResume(player,expect table(snapshot.mortar))
                FDResume_Check(FDRL_MortarCount(run)==2 && !IsValid(restoredSquad[0]),"Repeated restoration replaces old drone bodies")
                FDRL_MortarStartWave(player,1)
                FDResume_Check(FDRL_MortarCount(run)==4,"Next new wave restores four drones")
                entity firstDrone=FDRL_MortarLiving(expect table(FDRL_MortarSquad(run)))[0]
                firstDrone.SetHealth(87)
                FDRL_MortarStartWave(player,1)
                FDResume_Check(firstDrone.GetHealth()==87,"Repeated new-wave callback cannot heal again")
                print("[FD-RESUME-SQUAD] PASS intermission partial restore, repeated replace and once-only new-wave refresh")
                FDRL_WaveEnd(WaveSpawnEvents.len()-1,true)
'@)
}
if($AegisAudit){
 $fdProfileScript=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_profile.nut'
 [IO.File]::AppendAllText($fdProfileScript,"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_aegis_exit_verify.nut') -Raw),[Text.UTF8Encoding]::new($false))
 $fdFixture=$fdFixture.Replace('            player.SetPersistentVar("xp",GetXPForLevel(5))','            player.SetPersistentVar("xp",GetXPForLevel(5))'+"`n"+'            waitthread FDAegisExit_Seed(player)')
 $fdFixture=$fdFixture.Replace('            FDResume_Check(FDRL_IsResumedMatch()', '            FDAegisExit_Check(player)'+"`n"+'            FDResume_Check(FDRL_IsResumedMatch()')
}
if($ReviewFixes){
 $fdReviewFixture=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_review_fixes_verify.nut') -Raw
 $fdProfileScript=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_profile.nut'
 [IO.File]::WriteAllText($fdProfileScript,(Get-Content -LiteralPath $fdProfileScript -Raw)+"`n"+$fdReviewFixture,[Text.UTF8Encoding]::new($false))
 $fdFixture=$fdFixture.Replace('    FDSolo_Open(null)',"    if(GetConVarString(`"fd_resume_stage`")==`"write`") waitthread FDReview_BeforeStart()`n    FDSolo_Open(null)")
 $fdFixture=$fdFixture.Replace('    print("[FD-RESUME] PASS UI save/leave returned to frontend")',"    waitthread FDReview_AfterExit()`n"+'    print("[FD-RESUME] PASS UI save/leave returned to frontend")')
 $fdFixture=$fdFixture.Replace('        string stage=GetConVarString("fd_resume_stage")','        string stage=GetConVarString("fd_resume_stage")'+"`n"+'        waitthread FDReview_Server(player,stage)')
}
if($ProgressionMenus){
 $fdFixture=$fdFixture.Replace('    float leaveStarted=Time()',"    waitthread FDProgression_ConnectedMenu()`n    float leaveStarted=Time()")
 $fdFixture=$fdFixture.Replace('    FDSolo_Open(null)',"    waitthread FDProgression_BeforeStart()`n    FDSolo_Open(null)").Replace('    print("[FD-RESUME] PASS UI save/leave returned to frontend")',"    waitthread FDProgression_AfterExit()`n"+'    print("[FD-RESUME] PASS UI save/leave returned to frontend")').Replace('        if(stage=="write")',"        if(stage==`"write`") { waitthread FDProgression_Server(player); deadline=Time()+100.0 }`n        else FDProgression_Resume(player)`n        if(stage==`"write`")").Replace('"mp_weapon_shotgun"','"mp_weapon_smr"')
 $fdProfileScript=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_profile.nut'
 [IO.File]::WriteAllText($fdProfileScript,(Get-Content -LiteralPath $fdProfileScript -Raw)+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_progression_menu_verify.nut') -Raw),[Text.UTF8Encoding]::new($false))
 $fdPilotMenu=Join-Path $fdProfile 'mods\Northstar.Client\mod\scripts\vscripts\ui\menu_edit_pilot_loadouts.nut'
 [IO.File]::WriteAllText($fdPilotMenu,(Get-Content -LiteralPath $fdPilotMenu -Raw).Replace('global function InitEditPilotLoadoutsMenu',"global function FDProgression_SelectPilot`nglobal function InitEditPilotLoadoutsMenu")+"`nvoid function FDProgression_SelectPilot(int index) { OnLoadoutButton_Activate(file.activateButtons[index]) }`n",[Text.UTF8Encoding]::new($false))
}
[IO.File]::WriteAllText((Join-Path $fdMod 'mod\scripts\vscripts\fd_resume_verify.nut'),$fdFixture,[Text.UTF8Encoding]::new($false))
$fdCheckpoint=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_checkpoints.nut'
[IO.File]::WriteAllText($fdCheckpoint,(Get-Content -LiteralPath $fdCheckpoint -Raw)+"`n"+$fdFixture.Replace('untyped','').Replace('globalize_all_functions',''),[Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText($fdCheckpoint,(Get-Content -LiteralPath $fdCheckpoint -Raw).Replace('    FDRL_Message( player, "Resumed wave', '    player.s.fdResumeInitialMeter <- PlayerEarnMeter_GetOwnedFrac(player)'+"`n"+'    FDRL_Message( player, "Resumed wave'),[Text.UTF8Encoding]::new($false))
$fdServer=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_server.nut'
[IO.File]::WriteAllText($fdServer,(Get-Content -LiteralPath $fdServer -Raw).Replace('untyped',"untyped`nglobal function FDRL_HandleCommand"),[Text.UTF8Encoding]::new($false))
$fdStorage=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_storage.nut'
$fdText=(Get-Content -LiteralPath $fdStorage -Raw).Replace('    try { NSSaveJSONFile( path, data ) }','    if (GetConVarBool("fd_resume_fail_write") && path=="fd_run_v1.head.json") { print("[FD-RESUME] INJECTED commit write failure"); return false }'+"`n"+'    try { NSSaveJSONFile( path, data ) }')
if($AegisAudit){$fdText=$fdText.Replace('    try { NSSaveJSONFile( path, data ) }','    if(GetConVarBool("fd_aegis_fail_profile") && path=="fd_profile_v1.head.json") return false'+"`n"+'    try { NSSaveJSONFile( path, data ) }')}
if($ReviewFixes){
 $fdText=$fdText.Replace('    try { NSSaveJSONFile( path, data ) }',@'
    #if UI
    if(path=="fd_profile_v1.head.json" && GetConVarBool("fd_review_fail_lobby")) return false
    if(path=="fd_profile_v1.head.json" && GetConVarBool("fd_review_edit_during_write"))
    { SetConVarBool("fd_review_edit_during_write",false); FDReview_EditDuringWrite() }
    #endif
    try { NSSaveJSONFile( path, data ) }
'@)
}
[IO.File]::WriteAllText($fdStorage,$fdText,[Text.UTF8Encoding]::new($false))
if($ProfileBatching){
 if($Stage -ne 'write'){throw 'Profile batching fixture requires write stage'}
 $fdProfileScript=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_profile.nut'
 [IO.File]::WriteAllText($fdProfileScript,(Get-Content -LiteralPath $fdProfileScript -Raw)+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_profile_batch_verify.nut') -Raw),[Text.UTF8Encoding]::new($false))
 [IO.File]::WriteAllText($fdCheckpoint,(Get-Content -LiteralPath $fdCheckpoint -Raw).Replace('        if(stage=="write")','        if(stage=="write") { waitthread FDProfileBatch_Verify(player); deadline=Time()+160.0 }'+"`n"+'        if(stage=="write")'),[Text.UTF8Encoding]::new($false))
 [IO.File]::WriteAllText($fdStorage,(Get-Content -LiteralPath $fdStorage -Raw).Replace('    try { NSSaveJSONFile( path, data ) }','    if(GetConVarBool("fd_profile_fail_write") && path=="fd_profile_v1.head.json") { print("[FD-PROFILE-BATCH] INJECTED profile commit failure"); return false }'+"`n"+'    try { NSSaveJSONFile( path, data ) }'),[Text.UTF8Encoding]::new($false))
}
$fdMeta=Get-Content -LiteralPath (Join-Path $fdMod 'mod.json') -Raw|ConvertFrom-Json
$fdMeta.Scripts+=@{Path='fd_resume_verify.nut';RunOn='UI || CLIENT';UICallback=@{After='FDResume_UIInit'};ClientCallback=@{After='FDResume_ClientInit'}}
($fdMeta.Scripts|Where-Object Path -eq 'fd_rl_checkpoints.nut')|ForEach-Object {$_|Add-Member -NotePropertyName ServerCallback -NotePropertyValue @{After='FDResume_ServerInit'}}
$fdMeta.ConVars+=@{Name='fd_resume_stage';DefaultValue=$Stage},@{Name='fd_resume_port';DefaultValue=[string]$Port},@{Name='fd_resume_done';DefaultValue='0'},@{Name='fd_resume_fail_write';DefaultValue='0'}
$fdMeta.ConVars+=@{Name='fd_resume_abandon';DefaultValue='0'},@{Name='fd_resume_no_launch';DefaultValue='0'},@{Name='fd_resume_new_start';DefaultValue='0'}
$fdMeta.ConVars+=@{Name='fd_resume_weapons';DefaultValue='0'}
$fdMeta.ConVars+=@{Name='fd_resume_ready_gate';DefaultValue=[string][int][bool]$ReadyGate}
if($AegisAudit){$fdMeta.ConVars+=@{Name='fd_aegis_fail_profile';DefaultValue='0'}}
if($ProfileBatching){$fdMeta.ConVars+=@{Name='fd_profile_fail_write';DefaultValue='0'}}
if($ReviewFixes){$fdMeta.ConVars+=@{Name='fd_review_fail_lobby';DefaultValue='0'},@{Name='fd_review_edit_during_write';DefaultValue='0'}}
$fdSolo=Join-Path $fdProfile 'mods\Local.FDSolo\mod\scripts\vscripts\fd_solo.nut'
[IO.File]::WriteAllText($fdSolo,(Get-Content -LiteralPath $fdSolo -Raw).Replace('    thread FDSolo_Launch( mapName, playlist, port, attempt )','    if(GetConVarBool("fd_resume_no_launch")) { SetConVarInt("fd_resume_new_start",1); return }'+"`n"+'    thread FDSolo_Launch( mapName, playlist, port, attempt )'),[Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText((Join-Path $fdMod 'mod.json'),($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
$fdProcess=$null; $fdLog=$null; $fdText=''; $fdPass=$false; $fdStarted=Get-Date
try {
 $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w','1280','-h','900','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+fps_max','60','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
 $fdWindowStyle=if($Interactive){'Normal'}else{'Hidden'}
 $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle $fdWindowStyle -PassThru
 Write-Output "Started test-owned PID $($fdProcess.Id)"
 $fdDeadline=(Get-Date).AddSeconds($(if($ProfileBatching -or $ReadyGate){420}else{260}))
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
 if($SquadCheckpoint){$fdPass=$fdPass -and $fdText -match '\[FD-RESUME-SQUAD\] PASS'}
 if($ArcTrapCheckpoint){$fdPass=$fdPass -and $fdText -match '\[FD-ARC\] PASS'}
 if($AegisAudit){$fdPass=$fdPass -and $fdText -match '\[FD-AEGIS-EXIT\] PASS' -and $fdText -notmatch '\[FD-AEGIS-EXIT\] FAIL'}
 if($ProfileBatching){$fdPass=$fdPass -and $fdText -match '\[FD-PROFILE-BATCH\] PASS failed-write baseline' -and $fdText -notmatch '\[FD-PROFILE-BATCH\] FAIL'}
 if($ProgressionMenus){$fdPass=$fdPass -and $fdText -match '\[FD-PROGRESSION\] PASS exit SMR menu' -and $fdText -notmatch '\[FD-PROGRESSION\] FAIL'; if($Stage -eq 'write'){$fdPass=$fdPass -and $fdText -match '\[FD-PROGRESSION\] PASS immediate XP credits'}}
 if($ReviewFixes){$fdPass=$fdPass -and $fdText -match '\[FD-REVIEW\] PASS profile fallback' -and $fdText -match '\[FD-REVIEW\] PASS native field types' -and $fdText -notmatch '\[FD-REVIEW\] FAIL'; if($Stage -eq 'write'){$fdPass=$fdPass -and $fdText -match '\[FD-REVIEW\] PASS failed lobby writes' -and $fdText -match '\[FD-REVIEW\] PASS passive restoration'}; if($Stage -eq 'read-combat'){$fdPass=$fdPass -and $fdText -match '\[FD-REVIEW\] PASS legacy Monarch resume'}}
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
 for($fdCleanupAttempt=0;$fdCleanupAttempt -lt 4;$fdCleanupAttempt++){
  try{Remove-Item -LiteralPath $fdResolved -Recurse -Force;break}catch{if($fdCleanupAttempt -eq 3){throw};Start-Sleep -Milliseconds 500}
 }
 @{label=$Label;stage=$Stage;pass=$fdPass;profileRemoved=$true;pid=if($fdProcess){$fdProcess.Id}else{$null}}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n"|Where-Object {$_ -match '\[FD-ARC\]|\[FD-RESUME\]|\[FD-REVIEW\]|\[FD-PROFILE-BATCH\]|\[FDRL-CHECKPOINT\]|COMPILE ERROR|SCRIPT ERROR' -and $_ -notmatch 'flush'}|Select-Object -Last 35
if(-not $fdPass){throw 'Native save/resume check failed; see retained logs'}
