param(
    [string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37024,
    [switch]$InspectError,
    [switch]$Fast,
    [switch]$OwnRodeo,
    [switch]$UIOnly,
    [switch]$Pointer
)
$ErrorActionPreference='Stop'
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
$fdPass=$false
$fdEngineDialog=$false
try {
    New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/Northstar.dll') -Destination $fdProfile
    foreach($fdSource in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/mods') -Directory){
        Copy-Item -LiteralPath $fdSource.FullName -Destination (Join-Path $fdProfile 'mods') -Recurse
    }
    $fdMod=Join-Path $fdProfile 'mods/Local.FDRoguelike'
    $fdServerScript=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_server.nut'
    [IO.File]::WriteAllText($fdServerScript,([IO.File]::ReadAllText($fdServerScript).Replace('untyped',"untyped
global function FDRL_Command
global function FDRL_InitialCoins")),[Text.UTF8Encoding]::new($false))
    if($Pointer){
        foreach($fdInputScript in @('fd_rl_command.nut','ui/fd_rl_menu.nut')){
            $fdInputPath=Join-Path $fdMod ('mod/scripts/vscripts/'+$fdInputScript)
            [IO.File]::WriteAllText($fdInputPath,([IO.File]::ReadAllText($fdInputPath).Replace('AddButtonEventHandler(','FDCommand_Register(')),[Text.UTF8Encoding]::new($false))
        }
    }
    $fdFixtureName=if($UIOnly){'fd_command_ui_verify.nut'}else{'fd_command_verify.nut'}
    $fdFixture=Join-Path $PSScriptRoot ('../fixtures/'+$fdFixtureName)
    if($UIOnly){
        $fdCommandScript=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_command.nut'
        [IO.File]::AppendAllText($fdCommandScript,"`n#if UI`ntable function FDRL_CommandTestState() { return fdCommandUI.state }`n#endif`n",[Text.UTF8Encoding]::new($false))
        $fdStatusScript=Join-Path $fdProfile 'mods/Raintrap341.EntityStatus/mod/scripts/vscripts/mp_entity_status.gnut'
        $fdStatusText=[IO.File]::ReadAllText($fdStatusScript)
        [IO.File]::WriteAllText($fdStatusScript,$fdStatusText.Replace('untyped',"untyped`n#if CLIENT`nglobal function EntityStatus_TestFriendlyCount`n#endif")+"`n#if CLIENT`nint function EntityStatus_TestFriendlyCount() { int count=0; foreach(var row in file.friendlyRows) if(row!=null) count++; return count }`n#endif`n",[Text.UTF8Encoding]::new($false))
    }
    Copy-Item -LiteralPath $fdFixture -Destination (Join-Path $fdMod 'mod/scripts/vscripts')
    $fdMetaPath=Join-Path $fdMod 'mod.json'
    $fdMeta=Get-Content -LiteralPath $fdMetaPath -Raw|ConvertFrom-Json
    $fdMeta.ConVars+=@{Name='fd_command_port';DefaultValue=[string]$Port}
    $fdMeta.ConVars+=@{Name='fd_command_stage';DefaultValue='0'}
    $fdMeta.ConVars+=@{Name='fd_command_pointer';DefaultValue=if($Pointer){'1'}else{'0'}}
    $fdMeta.ConVars+=@{Name='fd_command_label';DefaultValue=$Label}
    $fdMeta.ConVars+=@{Name='fd_command_fast';DefaultValue=if($Fast){'1'}else{'0'}}
    $fdMeta.ConVars+=@{Name='fd_command_own_rodeo';DefaultValue=if($OwnRodeo){'1'}else{'0'}}
    $fdMeta.Scripts+=@{Path=$fdFixtureName;RunOn='UI || MP';UICallback=@{After='FDCommand_UIInit'};ServerCallback=@{After='FDCommand_ServerInit'};ClientCallback=@{After='FDCommand_ClientInit'}}
    [IO.File]::WriteAllText($fdMetaPath,($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w','1280','-h','720','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    $fdWindowStyle=if($Pointer){'Normal'}else{'Hidden'}
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle $fdWindowStyle -PassThru
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds($(if($Pointer){900}else{240}))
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
