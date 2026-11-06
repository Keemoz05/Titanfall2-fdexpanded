param(
    [string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37024,
    [ValidateSet('main-menu','fd-menu')][string]$Entry='main-menu'
)
$ErrorActionPreference='Stop'
if(-not $GameRoot){$GameRoot=Join-Path $PSScriptRoot '../..'}
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTesting=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation/testing'))
$fdProfileName='.fd-preparation\testing\fd-test-run\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
$fdReport=Join-Path $fdRoot '.fd-preparation/test-results/fd-test-run-2026-10-30'
if(-not $fdProfile.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test path escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh test label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw "Test port $Port is occupied"}
$fdProcess=$null
$fdText=''
$fdLog=$null
$fdPass=$false
try {
    New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/Northstar.dll') -Destination $fdProfile
    foreach($fdSource in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/mods') -Directory){
        Copy-Item -LiteralPath $fdSource.FullName -Destination (Join-Path $fdProfile 'mods') -Recurse
    }
    $fdMod=Join-Path $fdProfile 'mods/Local.FDRoguelike'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_test_run_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts')
    $fdMetaPath=Join-Path $fdMod 'mod.json'
    $fdMeta=Get-Content -LiteralPath $fdMetaPath -Raw|ConvertFrom-Json
    $fdMeta.Scripts+=@{Path='fd_test_run_verify.nut';RunOn='UI || MP';UICallback=@{After='FDTestRun_Init'};ServerCallback=@{After='FDTestRun_ServerInit'};ClientCallback=@{After='FDTestRun_ClientInit'}}
    $fdMeta.ConVars+=@{Name='fd_test_run_stage';DefaultValue='0'}
    $fdMeta.ConVars+=@{Name='fd_test_run_entry';DefaultValue=$Entry}
    $fdServer=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_server.nut'
    [IO.File]::WriteAllText($fdServer,[IO.File]::ReadAllText($fdServer).Replace('untyped',"untyped`nglobal function FDRL_Command"),[Text.UTF8Encoding]::new($false))
    $fdAppendTargets=@(
        @('mods/Local.FDRoguelike/mod/scripts/vscripts/ui/fd_rl_menu.nut','fd_test_run_ui_verify.nut'),
        @('mods/Northstar.Custom/mod/scripts/vscripts/gamemodes/cl_gamemode_fd.nut','fd_test_run_ready_verify.nut'),
        @('mods/peepee.Titanframework/mod/scripts/vscripts/mp/cl_classic_mp.gnut','fd_test_run_intro_verify.nut')
    )
    foreach($fdAppend in $fdAppendTargets){
        $fdTarget=Join-Path $fdProfile $fdAppend[0]
        $fdHelper=[IO.File]::ReadAllText((Join-Path $PSScriptRoot ('../fixtures/'+$fdAppend[1])))
        $fdGlobals=($fdHelper -split "\r?\n" | Where-Object {$_ -match '^global function '}) -join "`n"
        $fdBody=$fdHelper -replace '(?m)^global function [^\r\n]+\r?\n',''
        $fdTargetSource=[IO.File]::ReadAllText($fdTarget)
        $fdDeclaration=$fdTargetSource.IndexOf('global function ')
        if($fdDeclaration -lt 0){throw 'Test append target has no declaration block'}
        $fdTargetSource=$fdTargetSource.Insert($fdDeclaration,$fdGlobals+"`n")
        [IO.File]::WriteAllText($fdTarget,$fdTargetSource+"`n"+$fdBody,[Text.UTF8Encoding]::new($false))
    }
    $fdVoice=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_army.nut'
    $fdVoiceSource=[IO.File]::ReadAllText($fdVoice).Replace(
        '    if(IsValidPlayer(listener)) EmitSoundOnEntityOnlyToPlayer(titan,listener,alias)',
        '    if(event=="allyRodeoAttach" && IsValidPlayer(listener)) listener.s.fdTestWelcome <- alias'+"`n"+'    if(IsValidPlayer(listener)) EmitSoundOnEntityOnlyToPlayer(titan,listener,alias)')
    [IO.File]::WriteAllText($fdVoice,$fdVoiceSource,[Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($fdMetaPath,($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-windowed','-w','1280','-h','720','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0','+ns_print_played_sounds','1')
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds(240)
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt'|Sort-Object CreationTime|Select-Object -First 1
            if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
            if($fdText -match '\[FD-TEST-RUN\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){break}
        }
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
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
    if($fdLog){
        $fdText=Get-Content -LiteralPath $fdLog -Raw
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))
        $fdPass=$fdText -match '\[FD-TEST-RUN\] PASS UI' -and $fdText -match '\[FD-TEST-RUN\] PASS finished' -and $fdText -match '\[FD-TEST-RUN\] PASS CLIENT' -and $fdText -notmatch '\[FD-TEST-RUN\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'
        $fdTestPhase=($fdText -split '\[FD-TEST-RUN\] PASS UI',2)[0]
        if($fdTestPhase -match 'menu_TeamTitanSelectMenu menu opened|Starting Dropship Intro!'){
            Write-Output 'FAIL the test launch used the stock selection menu or dropship intro.'
            $fdPass=$false
        }
    }
    if(Test-Path -LiteralPath $fdProfile){
        $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
        if(-not $fdResolved.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
        for($fdCleanupAttempt=0;$fdCleanupAttempt -lt 10;$fdCleanupAttempt++){
            try { Remove-Item -LiteralPath $fdResolved -Recurse -Force; break }
            catch { if($fdCleanupAttempt -eq 9){Write-Output ('FAIL temporary profile cleanup: '+$_);$fdPass=$false}else{Start-Sleep -Milliseconds 500} }
        }
    }
    @{label=$Label;pass=$fdPass;profileRemoved=(-not(Test-Path -LiteralPath $fdProfile));pid=if($fdProcess){$fdProcess.Id}else{$null}}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n"|Where-Object {$_ -match '\[FD-TEST-RUN\]|COMPILE ERROR|SCRIPT ERROR|\[error\]'}
if(-not $fdPass){throw 'Native test-run verification failed. Inspect the retained log.'}
