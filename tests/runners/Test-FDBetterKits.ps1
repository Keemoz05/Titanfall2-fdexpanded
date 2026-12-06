# Better Titan Kits check: every reworked kit on a real Titan in a hidden solo Homestead match.
param(
    [string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37025,
    [ValidatePattern('^[a-z_,]*$')][string]$Only=''
)
$ErrorActionPreference='Stop'
if(-not $GameRoot){$GameRoot=Join-Path $PSScriptRoot '../..'}
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTesting=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation/testing'))
$fdProfileName='.fd-preparation\testing\fd-better-kits\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
$fdReport=Join-Path $fdRoot '.fd-preparation/test-results/fd-better-kits-2026-12-06'
if(-not $fdProfile.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test path escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh test label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw "Test port $Port is occupied"}
$fdProcess=$null;$fdText='';$fdLog=$null;$fdOwnedStart=$null;$fdPass=$false;$fdEngineDialog=$false
try {
    New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/Northstar.dll') -Destination $fdProfile
    foreach($fdSource in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/mods') -Directory){
        Copy-Item -LiteralPath $fdSource.FullName -Destination (Join-Path $fdProfile 'mods') -Recurse
    }
    $fdMod=Join-Path $fdProfile 'mods/Local.FDRoguelike'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_better_kits_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts')
    $fdMetaPath=Join-Path $fdMod 'mod.json'
    $fdMeta=Get-Content -LiteralPath $fdMetaPath -Raw|ConvertFrom-Json
    $fdMeta.ConVars+=@{Name='fd_bk_port';DefaultValue=[string]$Port}
    $fdMeta.ConVars+=@{Name='fd_bk_label';DefaultValue=$Label}
    $fdMeta.ConVars+=@{Name='fd_bk_only';DefaultValue=$Only}
    $fdMeta.Scripts+=@{Path='fd_better_kits_verify.nut';RunOn='UI || MP';UICallback=@{After='FDBK_UIInit'};ServerCallback=@{After='FDBK_ServerInit'};ClientCallback=@{After='FDBK_ClientInit'}}
    [IO.File]::WriteAllText($fdMetaPath,($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w','1280','-h','720','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    $fdOwnedStart=$fdProcess.StartTime
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds(720)
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if($fdProcess.MainWindowTitle -eq 'Engine Error'){$fdEngineDialog=$true;Write-Output 'Native test opened an Engine Error dialog.';break}
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt'|Sort-Object CreationTime|Select-Object -First 1
            if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
            if($fdText -match '\[FD-BK\] FAIL (UI|SERVER setup)|Received profile rejected|TRANSFER FAILED|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){Start-Sleep -Seconds 2;break}
            if($fdText -match '\[FD-BK\] DONE SERVER'){Start-Sleep -Seconds 2;break}
        }
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
} finally {
    if($fdProcess){
        $fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            $fdIdentity=Get-Process -Id $fdProcess.Id -ErrorAction SilentlyContinue
            if($fdIdentity -and ($fdIdentity.Path -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or $fdIdentity.StartTime -ne $fdOwnedStart)){throw 'Refusing to stop a process with changed identity'}
            try{Stop-Process -Id $fdProcess.Id}catch{$fdProcess.Refresh();if(-not $fdProcess.HasExited){throw}}
            $fdProcess.WaitForExit(30000)|Out-Null
        }
    }
    if($fdLog){
        $fdText=Get-Content -LiteralPath $fdLog -Raw
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))
        $fdPass= -not $fdEngineDialog -and $fdText -match '\[FD-BK\] PASS UI' -and $fdText -match '\[FD-BK\] PASS CLIENT compile' -and $fdText -match '\[FD-BK\] PASS SERVER finished' -and $fdText -notmatch '\[FD-BK\] FAIL|Received profile rejected|TRANSFER FAILED|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'
    }
    foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2/screenshots') -Filter ('fd_bk_'+$Label+'-*.jpg') -File -ErrorAction SilentlyContinue){Move-Item -LiteralPath $fdImage.FullName -Destination (Join-Path $fdReport $fdImage.Name)}
    if(Test-Path -LiteralPath $fdProfile){
        $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
        if(-not $fdResolved.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
        for($fdAttempt=0;$fdAttempt -lt 120;$fdAttempt++){
            try{Remove-Item -LiteralPath $fdResolved -Recurse -Force;break}
            catch{if($fdAttempt -eq 119){throw};Start-Sleep -Milliseconds 500}
        }
    }
    $fdParent=Split-Path -Parent $fdProfile
    if((Test-Path -LiteralPath $fdParent) -and -not (Get-ChildItem -LiteralPath $fdParent -Force)){Remove-Item -LiteralPath $fdParent -Force}
    @{label=$Label;pass=$fdPass;profileRemoved=(-not(Test-Path -LiteralPath $fdProfile));pid=if($fdProcess){$fdProcess.Id}else{$null}}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n"|Where-Object {($_ -match '\[FD-BK\]|COMPILE ERROR|SCRIPT ERROR|Northstar has crashed|EXCEPTION_|At: ') -and $_ -notmatch 'flush'}
if(-not $fdPass){throw 'Better Kits verification failed. Inspect the retained log.'}
