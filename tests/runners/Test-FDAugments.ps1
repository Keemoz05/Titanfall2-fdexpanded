param([Parameter(Mandatory=$true)][string]$GameRoot, [string]$Label = 'compile', [switch]$Refresh, [string]$Phase = 'write', [switch]$Client, [switch]$DirectClientMap, [switch]$NoUI, [string]$ServerSource = '', [ValidatePattern('^mp_[a-z0-9_]+$')][string]$Map = 'mp_homestead', [ValidateSet('fd_easy','fd_normal','fd_hard','fd_master','fd_insane')][string]$Playlist = 'fd_easy', [ValidateRange(37019,37029)][int]$ClientPort = 37019, [ValidateSet('tone','scorch','ion','ronin','northstar','legion','vanguard')][string]$PlayerTitan = 'tone', [ValidateRange(1,3)][int]$BarrageGuns = 3)
$ErrorActionPreference = 'Stop'
$fdRoot = (Resolve-Path -LiteralPath $GameRoot).Path
$fdPort = 37017
$fdProfileName = '.fd-preparation\testing\fd-augment-test\' + $Label
$fdProfile = Join-Path $fdRoot $fdProfileName
if (Test-Path -LiteralPath $fdProfile) { throw 'Test profile already exists; choose a fresh -Label.' }
$fdReport = Join-Path $fdRoot '.fd-preparation\test-results\fd-augments-2026-10-09'
if (Get-NetUDPEndpoint -LocalPort $fdPort -ErrorAction SilentlyContinue) { throw 'Verification port occupied' }
if ($DirectClientMap -and (Get-NetUDPEndpoint -LocalPort $ClientPort -ErrorAction SilentlyContinue)) { throw 'Private listen-client port occupied' }
New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD\Northstar.dll') -Destination (Join-Path $fdProfile 'Northstar.dll') -Force
foreach ($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDRoguelike','Local.FDSolo','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4','Raintrap341.EntityStatus')) {
    $fdDestination = Join-Path $fdProfile ('mods\' + $fdName)
    if (-not (Test-Path -LiteralPath $fdDestination)) {
        Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD\mods\' + $fdName)) -Destination (Join-Path $fdProfile 'mods') -Recurse
    } elseif ($Refresh) {
        Copy-Item -Path (Join-Path $fdRoot ('R2NorthstarSoloFD\mods\' + $fdName + '\*')) -Destination $fdDestination -Recurse -Force
    }
}
$fdLocalMod = Join-Path $fdProfile 'mods\Local.FDRoguelike'
if ($ServerSource) { Copy-Item -LiteralPath $ServerSource -Destination (Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_server.nut') -Force }
Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_augment_verify.nut') -Destination (Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_augment_verify.nut') -Force
$fdMeta = Get-Content -LiteralPath (Join-Path $fdLocalMod 'mod.json') -Raw | ConvertFrom-Json
$fdMeta.Scripts += @{Path='fd_augment_verify.nut';RunOn='SERVER && MP';ServerCallback=@{After='FDSelectionVerify_Init'}}
Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_barrage_player_verify.nut') -Destination (Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_barrage_player_verify.nut')
$fdMeta.Scripts += @{Path='fd_barrage_player_verify.nut';RunOn='SERVER && MP'}
if ($Phase -eq 'barrage-player') {
    foreach ($fdFixture in @('fd_barrage_client_verify.nut')) {
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot ('../fixtures/' + $fdFixture)) -Destination (Join-Path $fdLocalMod ('mod\scripts\vscripts\' + $fdFixture))
    }
    $fdMeta.Scripts += @{Path='fd_barrage_client_verify.nut';RunOn='CLIENT && MP';ClientCallback=@{After='FDBarrageClientVerify_Init'}}
    $fdLauncherSource = Get-Content -LiteralPath (Join-Path $fdProfile 'mods\Dinorush.Brute4\mod\scripts\vscripts\weapons\mp_titanweapon_barrage_core_launcher.nut') -Raw
    $fdLauncherNeedle = 'weapon.EmitWeaponNpcSound( LOUD_WEAPON_AI_SOUND_RADIUS_MP, 0.2 )'
    $fdLauncherOffset = $fdLauncherSource.IndexOf($fdLauncherNeedle)
    if ($fdLauncherOffset -lt 0) { throw 'Barrage firing verification injection failed' }
    $fdShotCounter = @'
    #if SERVER
    entity owner = weapon.GetWeaponOwner()
    if ( IsValid( owner ) && owner.IsPlayer() ) owner.s.fdBarrageShots <- ( "fdBarrageShots" in owner.s ? owner.s.fdBarrageShots : 0 ) + 1
    #endif
'@
    $fdLauncherSource = $fdLauncherSource.Insert($fdLauncherOffset,$fdShotCounter + "`n")
    [IO.File]::WriteAllText((Join-Path $fdLocalMod 'mod\scripts\vscripts\weapons\mp_titanweapon_barrage_core_launcher.nut'),$fdLauncherSource,[Text.UTF8Encoding]::new($false))
    $fdPrimarySource = Get-Content -LiteralPath (Join-Path $fdProfile 'mods\Dinorush.Brute4\mod\scripts\vscripts\weapons\mp_titanweapon_brute4_quad_rocket.nut') -Raw
    $fdPrimaryOffset = $fdPrimarySource.IndexOf($fdLauncherNeedle)
    if ($fdPrimaryOffset -lt 0) { throw 'Brute primary firing verification injection failed' }
    $fdPrimaryCounter = $fdShotCounter.Replace('fdBarrageShots','fdBruteShots')
    $fdPrimarySource = 'untyped' + "`n" + $fdPrimarySource.Insert($fdPrimaryOffset,$fdPrimaryCounter + "`n")
    [IO.File]::WriteAllText((Join-Path $fdLocalMod 'mod\scripts\vscripts\weapons\mp_titanweapon_brute4_quad_rocket.nut'),$fdPrimarySource,[Text.UTF8Encoding]::new($false))
    $fdOrdnanceSource = Get-Content -LiteralPath (Join-Path $fdProfile 'mods\Dinorush.Brute4\mod\scripts\vscripts\weapons\mp_titanweapon_grenade_volley.nut') -Raw
    $fdOrdnanceOffset = $fdOrdnanceSource.IndexOf($fdLauncherNeedle)
    if ($fdOrdnanceOffset -lt 0) { throw 'Native ordnance firing verification injection failed' }
    [IO.File]::WriteAllText((Join-Path $fdLocalMod 'mod\scripts\vscripts\weapons\mp_titanweapon_grenade_volley.nut'),$fdOrdnanceSource.Insert($fdOrdnanceOffset,$fdShotCounter.Replace('fdBarrageShots','fdBruteGrenades') + "`n"),[Text.UTF8Encoding]::new($false))
}
if ($Phase -eq 'expansion-player') {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_borrowed_animation_client_verify.nut') -Destination (Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_borrowed_animation_client_verify.nut')
    $fdMeta.Scripts += @{Path='fd_borrowed_animation_client_verify.nut';RunOn='CLIENT && MP';ClientCallback=@{After='FDBorrowedAnimationVerify_Init'}}
    $fdAnimationPath = Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_client.nut'
    $fdAnimationSource = Get-Content -LiteralPath $fdAnimationPath -Raw
    if ($fdAnimationSource -notmatch 'player.ClientCommand\( "\+attack -2" \)') { throw 'Native animation verification injection failed' }
    $fdAnimationNeedle = 'player.ClientCommand( "+attack -2" )'
    $fdAnimationOffset = $fdAnimationSource.IndexOf($fdAnimationNeedle) + $fdAnimationNeedle.Length
    $fdAnimationSource = $fdAnimationSource.Insert($fdAnimationOffset,"`n" + '            FDBorrowedAnimationVerify_Played( player, viewModel, name, sequence )')
    [IO.File]::WriteAllText($fdAnimationPath,$fdAnimationSource,[Text.UTF8Encoding]::new($false))
}
if ($NoUI) {
    $fdVerifyPath = Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_augment_verify.nut'
    [IO.File]::WriteAllText($fdVerifyPath,((Get-Content -LiteralPath $fdVerifyPath -Raw).Replace('    FDRL_UIVerify()','')),[Text.UTF8Encoding]::new($false))
} else {
Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_augment_ui_stub.nut') -Destination (Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_augment_ui_stub.nut') -Force
$fdMeta.Scripts += @{Path='fd_augment_ui_stub.nut';RunOn='SERVER && MP'}
$fdUIVerify = (Get-Content -LiteralPath (Join-Path $fdLocalMod 'mod\scripts\vscripts\ui\fd_rl_menu.nut') -Raw).Replace('ClientCommand(', 'FDRLStub_ClientCommand(')
[IO.File]::WriteAllText((Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_menu_verify.nut'),$fdUIVerify,[Text.UTF8Encoding]::new($false))
$fdMeta.Scripts += @{Path='fd_rl_menu_verify.nut';RunOn='SERVER && MP'}
$fdClientSource = Get-Content -LiteralPath (Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_client.nut') -Raw
# The global ClientCommand is UI-only. Do not let the SERVER-VM stub hide its use in CLIENT code.
if ($fdClientSource -match '(?<![\w.])ClientCommand\s*\(') { throw 'CLIENT script must call player.ClientCommand, not the UI-only global ClientCommand' }
$fdClientVerify = $fdClientSource.Replace('player.ClientCommand(', 'FDRLStub_ClientCommand(')
$fdClientVerify = $fdClientVerify.Replace("`r`n", "`n").Replace('#if CLIENT' + "`n" + '    RegisterSignal( "FDRL_StopGateHUD" )', '#if SERVER' + "`n" + '    RegisterSignal( "FDRL_StopGateHUD" )').Replace('#if CLIENT' + "`n" + 'void function FDRL_GateCommand', '#if SERVER' + "`n" + 'void function FDRL_GateCommand').Replace('GetLocalClientPlayer()', 'FDRLStub_LocalClientPlayer()').Replace('RuiCreate(', 'FDRLStub_CreateRui(').Replace('clGlobal.topoFullScreen', 'null').Replace('RUI_DRAW_HUD', '0')
[IO.File]::WriteAllText((Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_client_verify.nut'),$fdClientVerify,[Text.UTF8Encoding]::new($false))
$fdMeta.Scripts += @{Path='fd_rl_client_verify.nut';RunOn='SERVER && MP'}
}
$fdMeta.ConVars += @{Name='fd_rl_verify_phase';DefaultValue=$Phase}
$fdMeta.ConVars += @{Name='fd_rl_verify_titan';DefaultValue=$PlayerTitan}
$fdMeta.ConVars += @{Name='fd_rl_verify_barrage_guns';DefaultValue=[string]$BarrageGuns}
[IO.File]::WriteAllText((Join-Path $fdLocalMod 'mod.json'),($fdMeta | ConvertTo-Json -Depth 8),[Text.UTF8Encoding]::new($false))
$fdPrivateSource = Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_server.nut'
[IO.File]::WriteAllText($fdPrivateSource, (((Get-Content -LiteralPath $fdPrivateSource -Raw).Replace('untyped', "untyped`nglobal function FDRL_TestSelectionModel`nglobal function FDRL_TestSelectionStats`nglobal function FDRL_TestSecondWind")) + "`n" + ((Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_augment_model.nut') -Raw).Replace('global function FDRL_TestSelectionModel', '').Replace('global function FDRL_TestSelectionStats', '').Replace('global function FDRL_TestSecondWind', ''))), [Text.UTF8Encoding]::new($false))
$fdAugmentPath = Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_augments.nut'
$fdAugmentText = (Get-Content -LiteralPath $fdAugmentPath -Raw).Replace("`r`n", "`n")
$fdAugmentText = $fdAugmentText.Replace('function FDRL_DamageBuild( entity titan )' + "`n" + '{', 'function FDRL_DamageBuild( entity titan )' + "`n" + '{' + "`n" + '    if ( "fdrlFixtureRun" in titan.s ) return { run = titan.s.fdrlFixtureRun, build = titan.s.fdrlFixtureRun.builds[FDRL_TitanType( titan )] }')
if ($fdAugmentText -notmatch 'if \( "fdrlFixtureRun" in titan.s \)') { throw 'Fixture ownership injection failed' }
[IO.File]::WriteAllText($fdAugmentPath,$fdAugmentText,[Text.UTF8Encoding]::new($false))
$fdProcess = $null
$fdClient = $null
$fdStartedAt = Get-Date
$fdLog = $null
$fdText = ''
$fdNativeClientText = ''
try {
    $fdArgs = @('-dedicated','-multiple','-nostartupargs',('-profile=' + $fdProfileName),'-noplugins','-novid','-nosound','-ip','127.0.0.1','-port',"$fdPort",'+hostport',"$fdPort",'+sv_hibernate_when_empty','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0','+setplaylist',$Playlist,'+mp_gamemode','fd','+map',$Map)
    $fdProcess = Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    Write-Output "Started exact task-owned verification PID $($fdProcess.Id)"
    if ($Client) {
        Start-Sleep -Seconds 12
        $fdClientArgs = @('-multiple','-nostartupargs',('-profile=' + $fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w','1280','-h','720')
        if ($DirectClientMap) { $fdClientArgs += @('-ip','127.0.0.1','-port',[string]$ClientPort,'+hostport',[string]$ClientPort,'+ns_report_server_to_masterserver','0','+setplaylist',$Playlist,'+mp_gamemode','fd','+map',$Map) }
        else { $fdClientArgs += @('+connect','127.0.0.1:37017') }
        $fdClient = Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdClientArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
        Write-Output "Started exact task-owned client PID $($fdClient.Id)"
        Start-Sleep -Seconds 25
    }
    $fdDeadline = (Get-Date).AddSeconds($(if ($Phase -in @('expansion-player','barrage-player')) { 150 } else { 60 }))
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if (Test-Path -LiteralPath (Join-Path $fdProfile 'logs')) {
            $fdCandidate = Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' | Where-Object { $_.CreationTime -ge $fdStartedAt.AddSeconds(-1) } | Sort-Object CreationTime | Select-Object -First 1
            if ($fdCandidate) {
                $fdLog = $fdCandidate.FullName
                $fdText = Get-Content -LiteralPath $fdLog -Raw
                if ($Phase -in @('expansion-player','barrage-player')) {
                    $fdNativeClientText = ''
                    foreach ($fdCheckLog in Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' | Where-Object { $_.CreationTime -ge $fdStartedAt.AddSeconds(-1) -and $_.FullName -ne $fdLog }) { $fdNativeClientText += Get-Content -LiteralPath $fdCheckLog.FullName -Raw }
                    if (($fdText + $fdNativeClientText) -match '\[(?:FDEXP|FDBARRAGE)-PLAYER\] FINISHED|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError') { break }
                } elseif ($fdText -match '\[FDSELECT-VERIFY\] FINISHED|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError') { break }
            }
        }
    } while (-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
    if ($fdLog) {
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport "$Label-startup.log") -Force
        Select-String -LiteralPath $fdLog -Pattern 'FDAUG|FDSELECT|FDEXP|FDBARRAGE|FDRL|FDTITAN|SCRIPT ERROR|COMPILE ERROR|ERROR:|loading took|fd_rl_' | Select-Object -Last 30 | ForEach-Object { $_.Line }
    }
    if ($Client) {
        foreach ($fdExtraLog in Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' | Where-Object { $_.CreationTime -ge $fdStartedAt.AddSeconds(-1) -and $_.FullName -ne $fdLog }) {
            Copy-Item -LiteralPath $fdExtraLog.FullName -Destination (Join-Path $fdReport ($Label + '-client.log')) -Force
            $fdNativeClientText += Get-Content -LiteralPath $fdExtraLog.FullName -Raw
            Get-Content -LiteralPath $fdExtraLog.FullName -Tail 12
        }
    }
} finally {
    if ($fdClient) {
        $fdClient.Refresh()
        if (-not $fdClient.HasExited) {
            $fdIdentity = Get-CimInstance Win32_Process -Filter "ProcessId = $($fdClient.Id)"
            if ($null -eq $fdIdentity) { $fdClient.Refresh(); if (-not $fdClient.HasExited) { throw 'Client identity unavailable while still running' } }
            elseif ($fdIdentity.ExecutablePath -eq (Join-Path $fdRoot 'NorthstarLauncher.exe') -and $fdIdentity.CommandLine.Contains('-profile=' + $fdProfileName) -and ($fdIdentity.CommandLine -match '127.0.0.1:37017' -or ($DirectClientMap -and $fdIdentity.CommandLine -match ('-port ' + $ClientPort + '(?:\s|$)')))) { Stop-Process -Id $fdClient.Id; $fdClient.WaitForExit(5000) | Out-Null }
            else { throw 'Refusing to stop changed client identity' }
        }
    }
    if ($fdProcess) {
        # Dedicated fixtures quit themselves after flushing their completion marker.
        if (-not $Client -and $fdText -match '\[FDSELECT-VERIFY\] FINISHED') { $fdProcess.WaitForExit(5000) | Out-Null }
        $fdProcess.Refresh()
        if (-not $fdProcess.HasExited) {
            $fdIdentity = Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
            if ($null -eq $fdIdentity) { $fdProcess.Refresh(); if (-not $fdProcess.HasExited) { throw 'Server identity unavailable while still running' } }
            elseif ($fdIdentity.ExecutablePath -eq (Join-Path $fdRoot 'NorthstarLauncher.exe') -and $fdIdentity.CommandLine.Contains('-profile=' + $fdProfileName) -and $fdIdentity.CommandLine -match '-dedicated' -and $fdIdentity.CommandLine -match '-port 37017(?:\s|$)') {
                Stop-Process -Id $fdProcess.Id
                $fdProcess.WaitForExit(5000) | Out-Null
                Write-Output "Stopped exact verification PID $($fdProcess.Id)"
            } else { throw 'Refusing to stop changed process identity' }
        }
    }
    $fdAnimationFinished = $fdNativeClientText -match '\[FDANIM-CLIENT\] FINISHED'
    $fdFinished = $fdText -match '\[FDSELECT-VERIFY\] FINISHED' -and ($Phase -ne 'expansion-player' -or (($fdText + $fdNativeClientText) -match '\[FDEXP-PLAYER\] FINISHED' -and $fdAnimationFinished))
    if ($Phase -eq 'barrage-player') { $fdFinished = $fdFinished -and (($fdText + $fdNativeClientText) -match '\[FDBARRAGE-PLAYER\] FINISHED') }
    @{label=$Label;phase=$Phase;playerTitan=if($Phase -eq 'barrage-player'){'brute4'}else{$PlayerTitan};map=$Map;playlist=$Playlist;barrageGuns=$BarrageGuns;pid=if($fdProcess){$fdProcess.Id}else{$null};stopped=$true;finished=$fdFinished;animationFinished=$fdAnimationFinished;scriptError=(($fdText + $fdNativeClientText) -match 'COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError');profile=$fdProfileName;log=$fdLog} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $fdReport "$Label-status.json") -Encoding utf8
}
if ($fdText -notmatch '\[FDSELECT-VERIFY\] FINISHED' -or $fdText -match 'COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError') { throw 'Milestone verification failed; inspect saved log' }
if ($Client -and $fdNativeClientText -match 'COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError') { throw 'Native listen-client SERVER/CLIENT runtime or startup failed; inspect saved client log' }
if ($Phase -eq 'expansion-player' -and ($fdText + $fdNativeClientText) -notmatch '\[FDEXP-PLAYER\] FINISHED') { throw 'Connected-player augment fixture did not complete; inspect saved logs' }
if ($Phase -eq 'expansion-player' -and $fdNativeClientText -notmatch '\[FDANIM-CLIENT\] FINISHED') { throw 'Native borrowed animations did not complete on the client; inspect saved logs' }
if ($Phase -eq 'barrage-player' -and -not $fdFinished) { throw 'Connected-player Barrage fixture did not complete; inspect saved logs' }
