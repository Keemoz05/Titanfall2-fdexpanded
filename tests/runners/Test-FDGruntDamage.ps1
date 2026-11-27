param(
    [string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37028,
    [switch]$Insane
)
$ErrorActionPreference='Stop'
if(-not $GameRoot){$GameRoot=Join-Path $PSScriptRoot '../..'}
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTesting=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation/testing'))
$fdProfileName='.fd-preparation\testing\fd-grunt-damage\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
$fdReport=Join-Path $fdRoot '.fd-preparation/test-results/fd-grunt-damage-2026-11-13'
if(-not $fdProfile.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test path escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh test label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw "Test port $Port is occupied"}
$fdProcess=$null
$fdLog=$null
$fdText=''
$fdPass=$false
try {
    New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/Northstar.dll') -Destination $fdProfile
    foreach($fdSource in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/mods') -Directory){
        Copy-Item -LiteralPath $fdSource.FullName -Destination (Join-Path $fdProfile 'mods') -Recurse
    }
    $fdScript=Join-Path $fdProfile 'mods/Northstar.Custom/mod/scripts/vscripts/gamemodes/_gamemode_fd.nut'
    $fdSource=[IO.File]::ReadAllText($fdScript)
    $fdSource=$fdSource.Replace('untyped',"untyped`nglobal function FDGruntVerify_Loaded")
    # Empty dedicated startup can expose fallback playlist values. Use a known
    # multiplier only in this copy to control the damage baseline.
    $fdSource=$fdSource.Replace('GetCurrentPlaylistVarFloat( "fd_player_damage_scalar", 1.0 )','2.5')
    $fdFixture=[IO.File]::ReadAllText((Join-Path $PSScriptRoot '../fixtures/fd_grunt_damage_verify.nut'))
    $fdMode='fd_master'
    if($Insane){
        $fdMode='fd_insane'
        $fdFixture=$fdFixture.Replace('const bool FD_GRUNT_VERIFY_INSANE = false','const bool FD_GRUNT_VERIFY_INSANE = true')
    }
    $fdSource+="`n"+$fdFixture
    [IO.File]::WriteAllText($fdScript,$fdSource,[Text.UTF8Encoding]::new($false))
    # Register before entity-load dispatch, through the normal mod callback.
    $fdTitanMod=Join-Path $fdProfile 'mods/Local.FDNativeTitans'
    $fdTitanScript=Join-Path $fdTitanMod 'mod/scripts/vscripts/fd_native_titans.nut'
    $fdTitanSource=[IO.File]::ReadAllText($fdTitanScript).Replace('global function FDTitanGuard_Init',"global function FDTitanGuard_Init`nglobal function FDGruntVerify_Init")
    $fdTitanSource+="`nvoid function FDGruntVerify_Init() { FDTitanGuard_Init(); AddCallback_EntitiesDidLoad( FDGruntVerify_Loaded ) }`n"
    [IO.File]::WriteAllText($fdTitanScript,$fdTitanSource,[Text.UTF8Encoding]::new($false))
    $fdTitanMetaPath=Join-Path $fdTitanMod 'mod.json'
    $fdTitanMeta=Get-Content -LiteralPath $fdTitanMetaPath -Raw|ConvertFrom-Json
    $fdTitanMeta.Scripts[0].ServerCallback.After='FDGruntVerify_Init'
    [IO.File]::WriteAllText($fdTitanMetaPath,($fdTitanMeta|ConvertTo-Json -Depth 8),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-dedicated','-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+sv_hibernate_when_empty','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0','+setplaylist',$fdMode,'+mp_gamemode',$fdMode,'+map','mp_homestead')
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    Write-Output "Started test-owned grunt damage check PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds(55)
    do {
        Start-Sleep -Milliseconds 500
        $fdProcess.Refresh()
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt'|Sort-Object CreationTime -Descending|Select-Object -First 1
            if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
            if($fdText -match '\[FD-GRUNT\] PASS finished|\[FD-GRUNT\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){break}
        }
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
} finally {
    if($fdProcess){
        if(-not $fdProcess.WaitForExit(5000)){
            $fdIdentity=Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
            $fdProcess.Refresh()
            if(-not $fdProcess.HasExited){
                if($null -eq $fdIdentity -or $fdIdentity.ExecutablePath -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or -not $fdIdentity.CommandLine.Contains('-profile='+$fdProfileName)){throw 'Refusing to stop a process with changed identity'}
                $fdProcess.Kill()
                $fdProcess.WaitForExit(5000)|Out-Null
            }
        }
    }
    if($fdLog){
        $fdText=Get-Content -LiteralPath $fdLog -Raw
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))
        $fdPass=$fdText -match '\[FD-GRUNT\] PASS finished' -and $fdText -notmatch '\[FD-GRUNT\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'
    }
    if(Test-Path -LiteralPath $fdProfile){
        $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
        if(-not $fdResolved.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
        for($fdCleanupAttempt=0;$fdCleanupAttempt -lt 10;$fdCleanupAttempt++){
            try {Remove-Item -LiteralPath $fdResolved -Recurse -Force;break}
            catch {if($fdCleanupAttempt -eq 9){throw}else{Start-Sleep -Milliseconds 500}}
        }
    }
    if(Test-Path -LiteralPath $fdReport){
        @{label=$Label;pass=$fdPass;profileRemoved=(-not(Test-Path -LiteralPath $fdProfile));pid=if($fdProcess){$fdProcess.Id}else{$null};scope='Native server damage component checks; no full-match or player-control claim'}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
    }
}
$fdText -split "`n"|Where-Object {$_ -match '\[FD-GRUNT\]|COMPILE ERROR|SCRIPT ERROR'}|Select-Object -Last 14
if(-not $fdPass){throw 'Native grunt damage check failed. Inspect the retained log.'}
