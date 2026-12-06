param([Parameter(Mandatory=$true)][string]$GameRoot, [string]$Label='rodeo01', [string]$Map='mp_homestead', [string]$Playlist='fd_easy')
$ErrorActionPreference='Stop'
$fdRoot = (Resolve-Path -LiteralPath $GameRoot).Path
$fdPort=37017
$fdProfileName='.fd-preparation\testing\fd-pilot-rodeo\'+$Label
$fdProfile=Join-Path $fdRoot $fdProfileName
if (Test-Path -LiteralPath $fdProfile) { throw 'Test profile already exists; choose a fresh -Label.' }
$fdReport=Join-Path $fdRoot '.fd-preparation\test-results\fd-pilot-rodeo-2026-10-10'
if (Get-NetUDPEndpoint -LocalPort $fdPort -ErrorAction SilentlyContinue) {throw 'Verification port occupied'}
New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD\Northstar.dll') -Destination (Join-Path $fdProfile 'Northstar.dll') -Force
foreach($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDBetterKits','Local.FDRoguelike','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4','Raintrap341.EntityStatus')) {
    Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD\mods\'+$fdName)) -Destination (Join-Path $fdProfile 'mods') -Recurse -Force
}
$fdMod=Join-Path $fdProfile 'mods\Local.FDRoguelike'
$fdMeta=Get-Content (Join-Path $fdMod 'mod.json') -Raw | ConvertFrom-Json
Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_pilot_rodeo_verify.nut') -Destination (Join-Path $fdMod 'mod\scripts\vscripts\fd_pilot_rodeo_verify.nut') -Force
$fdMeta.Scripts += @{Path='fd_pilot_rodeo_verify.nut';RunOn='SERVER && MP';ServerCallback=@{After='FDPilotRodeoVerify_Init'}}
$fdStub=((Get-Content (Join-Path $PSScriptRoot '../fixtures/fd_rl_ui_stub.nut') | Select-Object -First 56) -join "`n")+"`n"+(Get-Content (Join-Path $PSScriptRoot '../fixtures/fd_pilot_rodeo_ui_verify.nut') -Raw)
[IO.File]::WriteAllText((Join-Path $fdMod 'mod\scripts\vscripts\fd_pilot_rodeo_ui_stub.nut'),$fdStub,[Text.UTF8Encoding]::new($false))
$fdMenu=(Get-Content (Join-Path $fdMod 'mod\scripts\vscripts\ui\fd_rl_menu.nut') -Raw).Replace('ClientCommand(', 'FDRLStub_ClientCommand(')
[IO.File]::WriteAllText((Join-Path $fdMod 'mod\scripts\vscripts\fd_pilot_rodeo_menu_verify.nut'),$fdMenu,[Text.UTF8Encoding]::new($false))
$fdMeta.Scripts += @{Path='fd_pilot_rodeo_ui_stub.nut';RunOn='SERVER && MP'}
$fdMeta.Scripts += @{Path='fd_pilot_rodeo_menu_verify.nut';RunOn='SERVER && MP'}
[IO.File]::WriteAllText((Join-Path $fdMod 'mod.json'),($fdMeta | ConvertTo-Json -Depth 8),[Text.UTF8Encoding]::new($false))
$fdSource=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_server.nut'
[IO.File]::WriteAllText($fdSource,((Get-Content $fdSource -Raw).Replace('untyped',"untyped`nglobal function FDRL_TestPilotRodeo")+"`n"+(Get-Content (Join-Path $PSScriptRoot '../fixtures/fd_pilot_rodeo_model.nut') -Raw)),[Text.UTF8Encoding]::new($false))
$fdCode=(Get-Content $fdSource -Raw).Replace('    if ( GAMETYPE != FD || !IsValid( player ) || !player.IsPlayer() ) return false','    if ( IsValid( player ) && "fdrlFixtureRaider" in player.s ) return expect bool( player.s.fdrlFixtureRaider )' + "`n" + '    if ( GAMETYPE != FD || !IsValid( player ) || !player.IsPlayer() ) return false')
[IO.File]::WriteAllText($fdSource,$fdCode,[Text.UTF8Encoding]::new($false))
$fdRodeo=Join-Path $fdProfile 'mods\Northstar.Custom\mod\scripts\vscripts\rodeo\_rodeo_titan.gnut'
$fdCode=(Get-Content $fdRodeo -Raw).Replace('global function RodeoTitan_Init','global function FDRODEOFixture_Damage'+"`n"+'global function RodeoTitan_Init').Replace('PlayerHasBattery( attacker )','FDRODEOFixture_HasBattery( attacker )').Replace('PlayerHasMaxBatteryCount( attacker )','FDRODEOFixture_MaxBattery( attacker )')+"`n"+(Get-Content (Join-Path $PSScriptRoot '../fixtures/fd_pilot_rodeo_native_fixture.nut') -Raw).Replace('global function FDRODEOFixture_Damage','')
[IO.File]::WriteAllText($fdRodeo,$fdCode,[Text.UTF8Encoding]::new($false))
$fdProcess=$null
$fdStarted=Get-Date
$fdText=''
try {
    $fdArgs=@('-dedicated','-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-ip','127.0.0.1','-port',"$fdPort",'+hostport',"$fdPort",'+sv_hibernate_when_empty','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0','+setplaylist',$Playlist,'+mp_gamemode','fd','+map',$Map)
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    Write-Output "Started exact verification PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds(50)
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if(Test-Path (Join-Path $fdProfile 'logs')) {
            $fdLog=Get-ChildItem (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' | Where-Object {$_.CreationTime -ge $fdStarted.AddSeconds(-1)} | Sort-Object CreationTime | Select-Object -First 1
            if($fdLog) {$fdText=Get-Content $fdLog.FullName -Raw}
        }
        if($fdText -match '\[FDRODEO-VERIFY\] FINISHED|COMPILE ERROR|SCRIPT ERROR') {break}
    } while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
    if($fdLog) {Copy-Item -LiteralPath $fdLog.FullName -Destination (Join-Path $fdReport ($Label+'-startup.log')) -Force}
    ($fdText -split "`n" | Select-String 'FDRODEO|COMPILE ERROR|SCRIPT ERROR|ERROR:|fd_rl_server.nut|_anim.gnut|_rodeo_titan.gnut') | Select-Object -Last 22 | ForEach-Object {$_.Line}
} finally {
    if($fdProcess) {
        $fdProcess.Refresh()
        if(-not $fdProcess.HasExited) {
            $fdIdentity=Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
            if($fdIdentity.ExecutablePath -eq (Join-Path $fdRoot 'NorthstarLauncher.exe') -and $fdIdentity.CommandLine.Contains('-profile='+$fdProfileName) -and $fdIdentity.CommandLine -match '-dedicated' -and $fdIdentity.CommandLine -match '-port 37017(?:\s|$)') {Stop-Process -Id $fdProcess.Id; $fdProcess.WaitForExit(5000) | Out-Null}
            else {throw 'Refusing to stop changed process identity'}
        }
    }
    @{label=$Label;map=$Map;playlist=$Playlist;finished=($fdText -match '\[FDRODEO-VERIFY\] FINISHED');scriptError=($fdText -match 'COMPILE ERROR|SCRIPT ERROR');profile=$fdProfileName;stopped=$true} | ConvertTo-Json | Set-Content (Join-Path $fdReport ($Label+'-status.json')) -Encoding utf8
}
if($fdText -notmatch '\[FDRODEO-VERIFY\] FINISHED' -or $fdText -match 'COMPILE ERROR|SCRIPT ERROR') {throw 'Pilot rodeo verification failed; inspect saved log'}
