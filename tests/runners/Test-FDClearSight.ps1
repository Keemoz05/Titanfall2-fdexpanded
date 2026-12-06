# Clear Sight native check: wave sky smoke wall, dash clearing and cloaked-enemy outline (Homestead, solo).
param(
    [string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37027
)
$ErrorActionPreference='Stop'
if(-not $GameRoot){$GameRoot=Join-Path $PSScriptRoot '../..'}
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTesting=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation/testing'))
$fdProfileName='.fd-preparation\testing\fd-clear-sight\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
$fdReport=Join-Path $fdRoot '.fd-preparation/test-results/fd-clear-sight-2026-12-02'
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
    # Test-only helpers in this disposable copy: call the wave smoke spawner and list sky walls.
    $fdWavePath=Join-Path $fdProfile 'mods/Northstar.Custom/mod/scripts/vscripts/mp/spawn_wave.gnut'
    $fdWave=[IO.File]::ReadAllText($fdWavePath)
    $fdWaveNew=$fdWave.Replace("global function WaveSpawn_SmokeWall`n","global function WaveSpawn_SmokeWall`nglobal function SpawnSmoke`n")
    if($fdWaveNew -eq $fdWave){throw 'SpawnSmoke helper anchor missing'}
    [IO.File]::WriteAllText($fdWavePath,$fdWaveNew,[Text.UTF8Encoding]::new($false))
    $fdSmokePath=Join-Path $fdProfile 'mods/Northstar.CustomServers/mod/scripts/vscripts/superbar/smokescreen.nut'
    $fdSmoke=[IO.File]::ReadAllText($fdSmokePath)
    $fdSmokeNew=$fdSmoke.Replace("global function Smokescreen_ClearSky`n","global function Smokescreen_ClearSky`nglobal function Smokescreen_TestSkyCenters`n")
    if($fdSmokeNew -eq $fdSmoke){throw 'Sky smoke helper anchor missing'}
    $fdSmokeNew+="`n#if SERVER`narray<vector> function Smokescreen_TestSkyCenters()`n{`n`tarray<vector> centers`n`tforeach ( SmokescreenFXStruct fxInfo in file.allSmokescreenFX ) if ( fxInfo.skySmoke ) centers.append( fxInfo.center )`n`treturn centers`n}`n#endif`n"
    [IO.File]::WriteAllText($fdSmokePath,$fdSmokeNew,[Text.UTF8Encoding]::new($false))
    $fdMod=Join-Path $fdProfile 'mods/Local.FDRoguelike'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_clear_sight_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts')
    $fdMetaPath=Join-Path $fdMod 'mod.json'
    $fdMeta=Get-Content -LiteralPath $fdMetaPath -Raw|ConvertFrom-Json
    $fdMeta.ConVars+=@{Name='fd_clear_port';DefaultValue=[string]$Port}
    $fdMeta.ConVars+=@{Name='fd_clear_label';DefaultValue=$Label}
    $fdMeta.Scripts+=@{Path='fd_clear_sight_verify.nut';RunOn='UI || MP';UICallback=@{After='FDClear_UIInit'};ServerCallback=@{After='FDClear_ServerInit'};ClientCallback=@{After='FDClear_ClientInit'}}
    [IO.File]::WriteAllText($fdMetaPath,($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w','1280','-h','720','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    $fdOwnedStart=$fdProcess.StartTime
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds(360)
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if($fdProcess.MainWindowTitle -eq 'Engine Error'){$fdEngineDialog=$true;Write-Output 'Native test opened an Engine Error dialog.';break}
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt'|Sort-Object CreationTime|Select-Object -First 1
            if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
            if($fdText -match '\[FD-CLEAR\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){Start-Sleep -Seconds 2;break}
            if($fdText -match '\[FD-CLEAR\] PASS SERVER finished'){Start-Sleep -Seconds 2;break}
        }
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
} finally {
    if($fdProcess){
        $fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            $fdIdentity=Get-Process -Id $fdProcess.Id -ErrorAction SilentlyContinue
            if($fdIdentity -and ($fdIdentity.Path -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or $fdIdentity.StartTime -ne $fdOwnedStart)){throw 'Refusing to stop a process with changed identity'}
            try{Stop-Process -Id $fdProcess.Id}catch{$fdProcess.Refresh();if(-not $fdProcess.HasExited){throw}}
            $fdProcess.WaitForExit(5000)|Out-Null
        }
    }
    if($fdLog){
        $fdText=Get-Content -LiteralPath $fdLog -Raw
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))
        $fdPass= -not $fdEngineDialog -and $fdText -match '\[FD-CLEAR\] PASS UI' -and $fdText -match '\[FD-CLEAR\] PASS CLIENT' -and $fdText -match '\[FD-CLEAR\] PASS SERVER finished' -and $fdText -notmatch '\[FD-CLEAR\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'
    }
    foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2/screenshots') -Filter ('fd_clear_'+$Label+'-*.jpg') -File -ErrorAction SilentlyContinue){Move-Item -LiteralPath $fdImage.FullName -Destination (Join-Path $fdReport $fdImage.Name)}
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
$fdText -split "`n"|Where-Object {($_ -match '\[FD-CLEAR\]|COMPILE ERROR|SCRIPT ERROR|Northstar has crashed|EXCEPTION_|At: ') -and $_ -notmatch 'flush'}
if(-not $fdPass){throw 'Clear Sight verification failed. Inspect the retained log.'}
