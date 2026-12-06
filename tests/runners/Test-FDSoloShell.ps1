param(
    [Parameter(Mandatory=$true)][string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37023,
    [ValidateRange(1024,2560)][int]$Width=1920,
    [ValidateRange(720,1440)][int]$Height=1080
)
$ErrorActionPreference='Stop'
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTestRoot=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation\testing'))
$fdProfileName='.fd-preparation\testing\fd-solo-shell\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
if(-not $fdProfile.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test profile escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh label'}
$fdReport=Join-Path $fdRoot '.fd-preparation\test-results\fd-solo-shell-2026-10-16'
$fdProcess=$null
$fdLog=$null
$fdText=''
$fdPass=$false
$fdFailure=$null
$fdStarted=Get-Date
try {
    New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD\Northstar.dll') -Destination $fdProfile
    foreach($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDBetterKits','Local.FDRoguelike','Local.FDSolo','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4','Raintrap341.EntityStatus')){
        Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD\mods\'+$fdName)) -Destination (Join-Path $fdProfile 'mods') -Recurse
    }
    $fdMod=Join-Path $fdProfile 'mods\Local.FDSolo'
    $fdScript=Join-Path $fdMod 'mod\scripts\vscripts\fd_solo.nut'
    $fdSource=(Get-Content -LiteralPath $fdScript -Raw).Replace('Hud_AddEventHandler(', 'FDShell_Register(').Replace('AddButtonEventHandler(', 'FDShell_Register(')
    $fdFixture=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_solo_shell_verify.nut') -Raw
    $fdSource+="`n"+$fdFixture
    [IO.File]::WriteAllText($fdScript,$fdSource,[Text.UTF8Encoding]::new($false))
    $fdMeta=Get-Content -LiteralPath (Join-Path $fdMod 'mod.json') -Raw|ConvertFrom-Json
    ($fdMeta.Scripts|Where-Object Path -eq 'fd_solo.nut')|Add-Member -NotePropertyName UICallback -NotePropertyValue @{After='FDShell_Init'}
    $fdMeta.ConVars+=@{Name='fd_shell_label';DefaultValue=$Label}
    [IO.File]::WriteAllText((Join-Path $fdMod 'mod.json'),($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w',"$Width",'-h',"$Height",'-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds(120)
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt'|Where-Object {$_.CreationTime -ge $fdStarted.AddSeconds(-1)}|Sort-Object CreationTime|Select-Object -First 1
            if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
            if($fdText -match '\[FD-SHELL\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){break}
            if($fdText -match '\[FD-SHELL\] PASS UI'){$fdPass=$true;break}
        }
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
} finally {
    if($fdProcess){
        $fdProcess.WaitForExit(3000)|Out-Null
        $fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            $fdIdentity=Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
            if($null -eq $fdIdentity){$fdProcess.Refresh();if(-not $fdProcess.HasExited){throw 'Test process identity unavailable'}}
            else {
                if($fdIdentity.ExecutablePath -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or -not $fdIdentity.CommandLine.Contains('-profile='+$fdProfileName)){throw 'Refusing to stop a process with changed identity'}
                Stop-Process -Id $fdProcess.Id
            }
            $fdProcess.WaitForExit(5000)|Out-Null
        }
    }
    if($fdLog){
        $fdText=Get-Content -LiteralPath $fdLog -Raw
        if($fdText -match '\[FD-SHELL\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){$fdPass=$false}
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))
    }
    foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2\screenshots') -Filter ('fd_solo_shell_'+$Label+'-*.jpg') -File -ErrorAction SilentlyContinue){
        Copy-Item -LiteralPath $fdImage.FullName -Destination (Join-Path $fdReport $fdImage.Name)
        Remove-Item -LiteralPath $fdImage.FullName
    }
    if(Test-Path -LiteralPath $fdProfile){
        $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
        if(-not $fdResolved.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
        for($fdAttempt=0;$fdAttempt -lt 5;$fdAttempt++){
            try {Remove-Item -LiteralPath $fdResolved -Recurse -Force;break}
            catch {if($fdAttempt -eq 4){throw};Start-Sleep -Milliseconds 400}
        }
    }
    $fdViewport=[regex]::Match($fdText,'\[FD-SHELL\] VIEWPORT (\d+)x(\d+)')
    if(-not $fdPass){
        $fdFailure=if(-not $fdLog){'No Northstar startup log was produced; the native UI fixture did not run.'}
        elseif($fdText -match '\[FD-SHELL\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){'Native UI check or script failed; inspect the retained log.'}
        else{'Native UI fixture did not reach its completion marker before exit or timeout.'}
    }
    @{label=$Label;scenario='shell';pass=$fdPass;failure=$fdFailure;width=$Width;height=$Height;actualWidth=if($fdViewport.Success){[int]$fdViewport.Groups[1].Value}else{$null};actualHeight=if($fdViewport.Success){[int]$fdViewport.Groups[2].Value}else{$null};profileRemoved=(-not(Test-Path -LiteralPath $fdProfile));pid=if($fdProcess){$fdProcess.Id}else{$null}}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n"|Where-Object {$_ -match '\[FD-SHELL\]|COMPILE ERROR|SCRIPT ERROR' -and $_ -notmatch '\] flush'}
if(-not $fdPass){throw $fdFailure}
