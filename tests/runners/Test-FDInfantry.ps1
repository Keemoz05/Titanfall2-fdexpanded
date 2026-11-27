param(
    [string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37024,
    [ValidateSet('delivery','combat','integration','titan-core','crash','progression','reinforcements','upgrade-access','retry-purchases')][string]$Mode='delivery',
    [ValidateSet('mp_angel_city','mp_black_water_canal','mp_colony02','mp_drydock','mp_forwardbase_kodai','mp_glitch','mp_grave','mp_homestead','mp_relic02','mp_rise','mp_thaw','mp_wargames')][string]$Map='mp_homestead',
    [switch]$InspectError,
    [ValidateSet('ion','scorch','northstar','ronin','tone','legion','vanguard','archon','brute4')][string[]]$Types=@('ion','scorch','northstar','ronin','tone','legion','vanguard'),
    [switch]$Guard
)
$ErrorActionPreference='Stop'
if(-not $GameRoot){$GameRoot=Join-Path $PSScriptRoot '../..'}
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTesting=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation/testing'))
$fdProfileName='.fd-preparation\testing\fd-infantry\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
$fdReport=Join-Path $fdRoot '.fd-preparation/test-results/fd-infantry-2026-10-29'
if(-not $fdProfile.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test path escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh test label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw "Test port $Port is occupied"}
$fdProcess=$null
$fdText=''
$fdLog=$null
$fdPass=$false
$fdEngineDialog=$false
try {
    New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/Northstar.dll') -Destination $fdProfile
    foreach($fdSource in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/mods') -Directory){
        Copy-Item -LiteralPath $fdSource.FullName -Destination (Join-Path $fdProfile 'mods') -Recurse
    }
    $fdMod=Join-Path $fdProfile 'mods/Local.FDRoguelike'
    if($Mode -in @('combat','crash','progression','reinforcements')){
        # Isolate infantry firing from the existing three Titans' attacks/crush.
        $fdTitanPath=Join-Path $fdProfile 'mods/Local.FDNativeTitans/mod/scripts/vscripts/fd_native_titans.nut'
        $fdTitanSource=[IO.File]::ReadAllText($fdTitanPath).Replace('if ( file.managerRunning )','if ( true )')
        [IO.File]::WriteAllText($fdTitanPath,$fdTitanSource,[Text.UTF8Encoding]::new($false))
    }
    $fdFixture=Join-Path $PSScriptRoot 'fd_infantry_verify.nut'
    if(-not(Test-Path -LiteralPath $fdFixture)){$fdFixture=Join-Path $PSScriptRoot '../fixtures/fd_infantry_verify.nut'}
    Copy-Item -LiteralPath $fdFixture -Destination (Join-Path $fdMod 'mod/scripts/vscripts')
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_titan_ai_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts')
    $fdMetaPath=Join-Path $fdMod 'mod.json'
    $fdMeta=Get-Content -LiteralPath $fdMetaPath -Raw|ConvertFrom-Json
    $fdMeta.Scripts+=@{Path='fd_titan_ai_verify.nut';RunOn='SERVER && MP'}
    # Both fixtures compile together in every mode; the mode selects execution.
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_infantry_progression_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts')
    $fdMeta.Scripts+=@{Path='fd_infantry_progression_verify.nut';RunOn='UI || MP'}
    $fdTabPath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_tab.nut'
    $fdTabFixture=(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_native_tab_verify.nut') -Raw) -replace '(?m)^global function .*\r?\n',''
    $fdTabSource=[IO.File]::ReadAllText($fdTabPath).Replace('global function FDRL_TabInit',"global function FDRL_TabInit`nglobal function FDRL_TestNativeTabDelayed")
    [IO.File]::WriteAllText($fdTabPath,$fdTabSource+"`n"+$fdTabFixture,[Text.UTF8Encoding]::new($false))
    $fdCommandPath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_command.nut'
    [IO.File]::AppendAllText($fdCommandPath,"`n#if UI`ntable function FDInfantry_CommandState() { return fdCommandUI.state }`n#endif`n",[Text.UTF8Encoding]::new($false))
    $fdState=Join-Path $PSScriptRoot 'fd_rl_infantry_state.nut'
    if(Test-Path -LiteralPath $fdState){Copy-Item -LiteralPath $fdState -Destination (Join-Path $fdMod 'mod/scripts/vscripts')}
    if(-not($fdMeta.Scripts|Where-Object Path -eq 'fd_rl_infantry_state.nut')){$fdMeta.Scripts+=@{Path='fd_rl_infantry_state.nut';RunOn='SERVER && MP'}}
    $fdMeta.ConVars+=@{Name='fd_infantry_port';DefaultValue=[string]$Port}
    $fdMeta.ConVars+=@{Name='fd_infantry_mode';DefaultValue=$Mode}
    $fdMeta.ConVars+=@{Name='fd_infantry_map';DefaultValue=$Map}
    $fdMeta.ConVars+=@{Name='fd_army_types';DefaultValue=($Types -join ',')}
    $fdMeta.ConVars+=@{Name='fd_army_guard';DefaultValue=if($Guard){'1'}else{'0'}}
    $fdMeta.ConVars+=@{Name='fd_infantry_stage';DefaultValue='0'}
    $fdMeta.ConVars+=@{Name='fd_infantry_label';DefaultValue=$Label}
    $fdMeta.Scripts+=@{Path='fd_infantry_verify.nut';RunOn='UI || MP';UICallback=@{After='FDInfantry_UIInit'};ServerCallback=@{After='FDInfantry_ServerInit'};ClientCallback=@{After='FDInfantry_ClientInit'}}
    [IO.File]::WriteAllText($fdMetaPath,($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w','1280','-h','720','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds($(if($Mode -in @('progression','reinforcements','retry-purchases')){600}elseif($Mode -eq 'crash'){360}else{240}))
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if($fdProcess.MainWindowTitle -eq 'Engine Error'){$fdEngineDialog=$true;Write-Output 'Native test opened an Engine Error dialog.';if($InspectError){Start-Sleep -Seconds 30};break}
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt'|Sort-Object CreationTime|Select-Object -First 1
            if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
            if($fdText -match '\[FD-INFANTRY\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){break}
            if($fdText -match '\[FD-INFANTRY\] PASS SERVER finished' -or ($Mode -eq 'titan-core' -and $fdText -match '\[FD-ARMY\] PASS finished|\[FD-ARMY\] FAIL')){break}
        }
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
} finally {
    if($fdProcess){
        $fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            $fdIdentity=Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
            if($null -eq $fdIdentity -or $fdIdentity.ExecutablePath -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or -not $fdIdentity.CommandLine.Contains('-profile='+$fdProfileName)){throw 'Refusing to stop a process with changed identity'}
            try{Stop-Process -Id $fdProcess.Id}
            catch{$fdProcess.Refresh();if(-not $fdProcess.HasExited){throw}}
            $fdProcess.WaitForExit(5000)|Out-Null
        }
    }
    if($fdLog){
        $fdText=Get-Content -LiteralPath $fdLog -Raw
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))
        $fdPass= -not $fdEngineDialog -and $fdText -match '\[FD-INFANTRY\] PASS UI' -and $fdText -match '\[FD-INFANTRY\] PASS SERVER finished' -and $fdText -match '\[FD-INFANTRY\] PASS CLIENT' -and $fdText -notmatch '\[FD-INFANTRY\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'
        if($Mode -eq 'combat' -and $fdText -notmatch '\[FD-INFANTRY\] PASS native rifle combat'){$fdPass=$false}
        if($Mode -eq 'integration' -and ($fdText -notmatch '\[FD-INFANTRY\] PASS support and lifecycle' -or $fdText -notmatch '\[FD-INFANTRY\] PASS UI squad purchase')){$fdPass=$false}
        if($Mode -eq 'crash' -and $fdText -notmatch '\[FD-INFANTRY\] PASS cover crash stress'){$fdPass=$false}
        if($Mode -eq 'progression' -and ($fdText -notmatch '\[FD-INFANTRY\] PASS progression' -or $fdText -notmatch '\[FD-INFANTRY\] PASS UI infantry upgrades' -or $fdText -match '\[FD-COMMAND\] Rejected order:')){$fdPass=$false}
        if($Mode -eq 'reinforcements' -and ($fdText -notmatch '\[FD-INFANTRY\] PASS full wipeout' -or $fdText -notmatch '\[FD-INFANTRY\] PASS wiped save' -or $fdText -notmatch '\[FD-INFANTRY\] PASS UI live infantry countdown' -or $fdText -notmatch '\[FD-INFANTRY\] PASS wave transition')){$fdPass=$false}
        if($Mode -eq 'upgrade-access' -and ($fdText -notmatch '\[FD-INFANTRY\] PASS early upgrades' -or $fdText -notmatch '\[FDUI-VERIFY\] PASS native CLIENT Tab')){$fdPass=$false}
        if($Mode -eq 'retry-purchases' -and ($fdText -notmatch '\[FD-INFANTRY\] PASS UI squad purchase' -or $fdText -notmatch '\[FD-INFANTRY\] PASS two native retries')){$fdPass=$false}
        if($Mode -eq 'titan-core'){$fdPass=$fdText -match '\[FD-INFANTRY\] PASS CLIENT' -and $fdText -match '\[FD-ARMY\] PASS finished' -and $fdText -notmatch '\[FD-ARMY\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'}
    }
    foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2/screenshots') -Filter ('fd_infantry_'+$Label+'-*.jpg') -File -ErrorAction SilentlyContinue){Move-Item -LiteralPath $fdImage.FullName -Destination (Join-Path $fdReport $fdImage.Name)}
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
$fdText -split "`n"|Where-Object {($_ -match '\[FD-INFANTRY\]|\[FD-ARMY\]|COMPILE ERROR|SCRIPT ERROR|Northstar has crashed|EXCEPTION_|Attempted to read|At: server') -and $_ -notmatch 'flush'}
if(-not $fdPass){throw 'Native infantry state/baseline verification failed. Inspect the retained log.'}
