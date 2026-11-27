param(
    [string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37024,
    [switch]$InspectError,
    [switch]$Fast,
    [switch]$OwnRodeo,
    [switch]$UIOnly,
    [switch]$Pointer,
    [switch]$CoreKey,
    [switch]$Audio,
    [switch]$Nuclear,
    [switch]$HUDProbe,
    [switch]$Trials,
    [switch]$Issues,
    [switch]$Slide,
    [switch]$Friendly,
    [switch]$Balance,
    [switch]$RetryFire,
    [ValidateSet('fd_easy','fd_insane')][string]$RetryPlaylist='fd_easy',
    [ValidateSet('mp_homestead','mp_rise')][string]$Map='mp_homestead',
    [ValidateSet('live','0')][string]$SlideDecay='live'
)
$ErrorActionPreference='Stop'
if($HUDProbe -and -not $Nuclear){throw 'Use -HUDProbe with -Nuclear.'}
if($RetryFire -and ($UIOnly -or $Nuclear -or $Trials -or $Issues -or $Slide -or $Friendly -or $Balance)){throw 'Use -RetryFire by itself.'}
if(-not $GameRoot){$GameRoot=Join-Path $PSScriptRoot '../..'}
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTesting=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation/testing'))
$fdProfileName='.fd-preparation\testing\fd-command\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
$fdReport=Join-Path $fdRoot '.fd-preparation/test-results/fd-command-2026-11-05'
if(-not $fdProfile.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test path escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh test label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw "Test port $Port is occupied"}
$fdProcess=$null
$fdText=''
$fdLog=$null
$fdOwnedStart=$null
$fdPass=$false
$fdEngineDialog=$false
try {
    New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/Northstar.dll') -Destination $fdProfile
    foreach($fdSource in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/mods') -Directory){
        Copy-Item -LiteralPath $fdSource.FullName -Destination (Join-Path $fdProfile 'mods') -Recurse
    }
    $fdMod=Join-Path $fdProfile 'mods/Local.FDRoguelike'
    if($Nuclear){
        $fdSniperPath=Join-Path $fdMod 'mod/scripts/vscripts/weapons/mp_titanweapon_sniper.nut'
        $fdSniperText=[IO.File]::ReadAllText($fdSniperPath).Replace('    int ammoCost=nuclear>0?weapon.GetWeaponPrimaryClipCount():1','    int ammoCost=nuclear>0?weapon.GetWeaponPrimaryClipCount():1'+[Environment]::NewLine+'    if(IsServer()) print("[FD-COMMAND] SHOT nuclear="+nuclear+" position="+attackParams.pos+" direction="+attackParams.dir)')
        [IO.File]::WriteAllText($fdSniperPath,$fdSniperText,[Text.UTF8Encoding]::new($false))
    }
    if(-not $UIOnly -and -not $Nuclear -and -not $Trials -and -not $Issues -and -not $Slide -and -not $Friendly -and -not $Balance -and -not $RetryFire){
        $fdTeamScript=Join-Path $fdProfile 'mods/Local.FDNativeTitans/mod/scripts/vscripts/fd_native_titans.nut'
        [IO.File]::WriteAllText($fdTeamScript,([IO.File]::ReadAllText($fdTeamScript).Replace('titan.AssaultPointClamped(', 'FDCommand_Assault(titan,')),[Text.UTF8Encoding]::new($false))

    }
    $fdServerScript=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_server.nut'
    [IO.File]::WriteAllText($fdServerScript,([IO.File]::ReadAllText($fdServerScript).Replace('untyped',"untyped
global function FDRL_Command
global function FDRL_Prepare
global function FDRL_PendingChoice
global function FDRL_InitialCoins")),[Text.UTF8Encoding]::new($false))
    if($Friendly){
        [IO.File]::WriteAllText($fdServerScript,([IO.File]::ReadAllText($fdServerScript).Replace('untyped',"untyped`nglobal function FDRL_ApplyCapacity`nglobal function FDRL_HandleCommand")),[Text.UTF8Encoding]::new($false))
        $fdFriendlyTeam=Join-Path $fdProfile 'mods/Local.FDNativeTitans/mod/scripts/vscripts/fd_native_titans.nut'
        $fdFriendlyTeamText=[IO.File]::ReadAllText($fdFriendlyTeam).Replace('untyped',"untyped`nglobal function FDFriendly_RecoveryProbe")
        $fdFriendlyTeamText += @'

table function FDFriendly_RecoveryProbe(entity titan)
{
    titan.Signal("FDTitanTeam_OrderChanged")
    FDTitanMotion motion
    file.movement[titan] <- motion
    motion.goal=titan.GetOrigin()+<900,0,0>
    motion.progressOrigin=titan.GetOrigin()
    motion.movementAt=Time()-7.0
    FDTitanTeam_Order(titan,motion,titan.GetOrigin()+<1000,0,0>,"attack")
    bool watchdog=FDTitanTeam_Stalled(titan,motion)
    FDTitanTeam_RejectGoal(motion)
    vector first=motion.goal
    motion.goal=titan.GetOrigin()+<0,1000,0>
    FDTitanTeam_RejectGoal(motion)
    bool remembered=motion.failedGoals.len()==2 && !FDTitanTeam_PointSafe(titan,first,false) && !FDTitanTeam_PointSafe(titan,motion.goal,false)
    FDTitanTeam_Recover(titan,motion,1)
    return {mode=motion.mode,goal=motion.goal,watchdog=watchdog,remembered=remembered}
}
'@
        [IO.File]::WriteAllText($fdFriendlyTeam,$fdFriendlyTeamText,[Text.UTF8Encoding]::new($false))
    }
    if($Trials){
        $fdCheckpointScript=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_checkpoints.nut'
        [IO.File]::AppendAllText($fdCheckpointScript,"`n#if SERVER`nvoid function FDRL_TrialsResume(entity player,table data) { fdrlCheckpoint.resume=data; waitthread FDRL_ResumePlayerState(player) }`n#endif`n",[Text.UTF8Encoding]::new($false))
    }
    if($Pointer){
        foreach($fdInputScript in @('fd_rl_command.nut','ui/fd_rl_menu.nut')){
            $fdInputPath=Join-Path $fdMod ('mod/scripts/vscripts/'+$fdInputScript)
            [IO.File]::WriteAllText($fdInputPath,([IO.File]::ReadAllText($fdInputPath).Replace('AddButtonEventHandler(','FDCommand_Register(')),[Text.UTF8Encoding]::new($false))
        }
    }
    $fdDashScript=Join-Path $fdMod "mod/scripts/vscripts/fd_rl_pilot_dash.nut"
    $fdDashText=[IO.File]::ReadAllText($fdDashScript)
    $fdDashText=$fdDashText.Replace('    EmitSoundOnEntityOnlyToPlayer(player,player,"Jumpjet_Jet_Start_1P")','    player.s.fdrlTestDashSounds <- ("fdrlTestDashSounds" in player.s?expect int(player.s.fdrlTestDashSounds):0)+1'+[Environment]::NewLine+'    EmitSoundOnEntityOnlyToPlayer(player,player,"Jumpjet_Jet_Start_1P")')
    [IO.File]::WriteAllText($fdDashScript,$fdDashText,[Text.UTF8Encoding]::new($false))
    $fdRocketScript=Join-Path $fdMod "mod/scripts/vscripts/weapons/mp_titanweapon_flightcore_rockets.nut"
    $fdRocketText=[IO.File]::ReadAllText($fdRocketScript).Replace('FDRL_EvolutionFlightLaunched(missile,owner)','owner.s.fdrlTestFlightRockets <- ("fdrlTestFlightRockets" in owner.s?expect int(owner.s.fdrlTestFlightRockets):0)+1'+[Environment]::NewLine+'        FDRL_EvolutionFlightLaunched(missile,owner)')
    [IO.File]::WriteAllText($fdRocketScript,$fdRocketText,[Text.UTF8Encoding]::new($false))
    $fdFixtureName=if($RetryFire){'fd_retry_fire_verify.nut'}elseif($Balance){'fd_balance_pass_verify.nut'}elseif($Friendly){'fd_friendly_fixes_verify.nut'}elseif($Slide){'fd_slide_verify.nut'}elseif($Issues){'fd_issues_verify.nut'}elseif($Trials){'fd_trials_verify.nut'}elseif($Nuclear){'fd_nuclear_verify.nut'}elseif($UIOnly){'fd_command_ui_verify.nut'}else{'fd_command_verify.nut'}
    if($Slide -and $SlideDecay -eq '0'){
        $fdSlidePath=Join-Path $fdMod 'mod/scripts/players/mp/pilot_mp.set'
        $fdSlideText=[IO.File]::ReadAllText($fdSlidePath).Replace('slidevelocitydecay         1','slidevelocitydecay         0')
        [IO.File]::WriteAllText($fdSlidePath,$fdSlideText,[Text.UTF8Encoding]::new($false))
    }
    if($Issues){
        $fdPresentationPath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_presentation.nut'
        $fdPresentationText=[IO.File]::ReadAllText($fdPresentationPath).Replace('        weapon.s.fdrlPresentationFired <- true','        weapon.s.fdrlPresentationFired <- true'+[Environment]::NewLine+'        FDIssues_PresentationEvent(weapon)')
        [IO.File]::WriteAllText($fdPresentationPath,$fdPresentationText,[Text.UTF8Encoding]::new($false))
        $fdVortexPath=Join-Path $fdProfile 'mods/Northstar.CustomServers/mod/scripts/vscripts/weapons/_vortex.nut'
        $fdVortexText=[IO.File]::ReadAllText($fdVortexPath).Replace('thread VortexSphereColorUpdate( vortexWeapon, sphereClientFXHandle )','FDIssues_ShieldEvent(vortexWeapon,sphereClientFXHandle)'+[Environment]::NewLine+'            thread VortexSphereColorUpdate( vortexWeapon, sphereClientFXHandle )')
        [IO.File]::WriteAllText($fdVortexPath,$fdVortexText,[Text.UTF8Encoding]::new($false))
    }
    $fdFixture=Join-Path $PSScriptRoot ('../fixtures/'+$fdFixtureName)
    if($UIOnly -or $Friendly){
        $fdCommandScript=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_command.nut'
        [IO.File]::AppendAllText($fdCommandScript,"`n#if UI`ntable function FDRL_CommandTestState() { return fdCommandUI.state }`n#endif`n",[Text.UTF8Encoding]::new($false))
        $fdStatusScript=Join-Path $fdProfile 'mods/Raintrap341.EntityStatus/mod/scripts/vscripts/mp_entity_status.gnut'
        $fdStatusText=[IO.File]::ReadAllText($fdStatusScript)
        [IO.File]::WriteAllText($fdStatusScript,$fdStatusText.Replace('untyped',"untyped`n#if CLIENT`nglobal function EntityStatus_TestFriendlyCount`n#endif")+"`n#if CLIENT`nint function EntityStatus_TestFriendlyCount() { int count=0; foreach(var row in file.friendlyRows) if(row!=null) count++; return count }`n#endif`n",[Text.UTF8Encoding]::new($false))
    }
    Copy-Item -LiteralPath $fdFixture -Destination (Join-Path $fdMod 'mod/scripts/vscripts')
    $fdMetaPath=Join-Path $fdMod 'mod.json'
    $fdMeta=Get-Content -LiteralPath $fdMetaPath -Raw|ConvertFrom-Json
    if(-not $Trials -and -not $Balance -and -not $RetryFire){foreach($fdVar in $fdMeta.ConVars){if($fdVar.Name -eq 'fd_rl_reward_cards'){$fdVar.DefaultValue='1'}}}
    if($RetryFire){$fdMeta.ConVars+=@{Name='fd_command_retry_playlist';DefaultValue=$RetryPlaylist}}
    $fdMeta.ConVars+=@{Name='fd_command_port';DefaultValue=[string]$Port}
    $fdMeta.ConVars+=@{Name='fd_command_map';DefaultValue=$Map}
    $fdMeta.ConVars+=@{Name='fd_command_stage';DefaultValue='0'}
    $fdMeta.ConVars+=@{Name='fd_command_hud_probe';DefaultValue=if($HUDProbe){'1'}else{'0'}}
    $fdMeta.ConVars+=@{Name='fd_command_pointer';DefaultValue=if($Pointer){'1'}else{'0'}}
    $fdMeta.ConVars+=@{Name='fd_command_core_key';DefaultValue=if($CoreKey){'1'}else{'0'}}
    $fdMeta.ConVars+=@{Name='fd_command_label';DefaultValue=$Label}
    $fdMeta.ConVars+=@{Name='fd_command_fast';DefaultValue=if($Fast){'1'}else{'0'}}
    $fdMeta.ConVars+=@{Name='fd_command_own_rodeo';DefaultValue=if($OwnRodeo){'1'}else{'0'}}
    $fdMeta.Scripts+=@{Path=$fdFixtureName;RunOn='UI || MP';UICallback=@{After='FDCommand_UIInit'};ServerCallback=@{After='FDCommand_ServerInit'};ClientCallback=@{After='FDCommand_ClientInit'}}
    [IO.File]::WriteAllText($fdMetaPath,($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w','1280','-h','720','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    if($Audio){$fdArgs=@($fdArgs | Where-Object {$_ -ne "-nosound"})}
    $fdWindowStyle=if($Pointer -or $CoreKey){'Normal'}else{'Hidden'}
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle $fdWindowStyle -PassThru
    $fdOwnedStart=$fdProcess.StartTime
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds($(if($Pointer -or $CoreKey){900}else{240}))
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if($fdProcess.MainWindowTitle -eq 'Engine Error'){$fdEngineDialog=$true;Write-Output 'Native test opened an Engine Error dialog.';if($InspectError){Start-Sleep -Seconds 30};break}
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt'|Sort-Object CreationTime|Select-Object -First 1
            if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
            if($fdText -match '\[FD-COMMAND\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){break}
            if($fdText -match '\[FD-COMMAND\] PASS SERVER finished' ){break}
        }
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
} finally {
    if($fdProcess){
        $fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            $fdIdentity=Get-Process -Id $fdProcess.Id -ErrorAction SilentlyContinue
            if($fdIdentity -and ($fdIdentity.Path -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or $fdIdentity.StartTime -ne $fdOwnedStart)){throw 'Refusing to stop a process with changed identity'}
            try{Stop-Process -Id $fdProcess.Id}
            catch{$fdProcess.Refresh();if(-not $fdProcess.HasExited){throw}}
            $fdProcess.WaitForExit(5000)|Out-Null
        }
    }
    if($fdLog){
        $fdText=Get-Content -LiteralPath $fdLog -Raw
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))
        $fdPass= -not $fdEngineDialog -and $fdText -match '\[FD-COMMAND\] PASS UI' -and $fdText -match '\[FD-COMMAND\] PASS SERVER finished' -and $fdText -match '\[FD-COMMAND\] PASS CLIENT' -and $fdText -notmatch '\[FD-COMMAND\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'
    }
    foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2/screenshots') -Filter ('fd_command_'+$Label+'-*.jpg') -File -ErrorAction SilentlyContinue){Move-Item -LiteralPath $fdImage.FullName -Destination (Join-Path $fdReport $fdImage.Name)}
    if(Test-Path -LiteralPath $fdProfile){
        $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
        if(-not $fdResolved.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
        for($fdAttempt=0;$fdAttempt -lt 10;$fdAttempt++){
            try{Remove-Item -LiteralPath $fdResolved -Recurse -Force;break}
            catch{if($fdAttempt -eq 9){throw};Start-Sleep -Milliseconds 500}
        }
    }
    @{label=$Label;pass=$fdPass;profileRemoved=(-not(Test-Path -LiteralPath $fdProfile));pid=if($fdProcess){$fdProcess.Id}else{$null}}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n"|Where-Object {($_ -match '\[FD-COMMAND\]|\[FD-ARMY\]|COMPILE ERROR|SCRIPT ERROR|Northstar has crashed|EXCEPTION_|Attempted to read|At: server') -and $_ -notmatch 'flush'}
if(-not $fdPass){throw 'Native command/Pilot verification failed. Inspect the retained log.'}
