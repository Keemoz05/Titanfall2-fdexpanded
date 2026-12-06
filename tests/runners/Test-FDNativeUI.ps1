param([Parameter(Mandatory=$true)][string]$GameRoot, [string]$Label = 'compile', [switch]$Refresh, [string]$Phase = 'write', [switch]$Client, [switch]$DirectClientMap, [switch]$NoUI, [string]$ServerSource = '', [ValidatePattern('^mp_[a-z0-9_]+$')][string]$Map = 'mp_homestead', [ValidateSet('fd_easy','fd_normal','fd_hard','fd_master','fd_insane')][string]$Playlist = 'fd_easy')
$ErrorActionPreference = 'Stop'
$fdRoot = (Resolve-Path -LiteralPath $GameRoot).Path
$fdPort = 37017
$fdProfileName = '.fd-preparation\testing\fd-testing-pause\' + $Label
$fdProfile = Join-Path $fdRoot $fdProfileName
if (Test-Path -LiteralPath $fdProfile) { throw 'Test profile already exists; choose a fresh -Label.' }
$fdReport = Join-Path $fdRoot '.fd-preparation\test-results\fd-testing-ui-2026-10-09'
if (Get-NetUDPEndpoint -LocalPort @($fdPort,37019) -ErrorAction SilentlyContinue) { throw 'Verification port occupied' }
New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD\Northstar.dll') -Destination (Join-Path $fdProfile 'Northstar.dll') -Force
foreach ($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDBetterKits','Local.FDRoguelike','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4','Raintrap341.EntityStatus')) {
    $fdDestination = Join-Path $fdProfile ('mods\' + $fdName)
    if (-not (Test-Path -LiteralPath $fdDestination)) {
        Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD\mods\' + $fdName)) -Destination (Join-Path $fdProfile 'mods') -Recurse
    } elseif ($Refresh) {
        Copy-Item -Path (Join-Path $fdRoot ('R2NorthstarSoloFD\mods\' + $fdName + '\*')) -Destination $fdDestination -Recurse -Force
    }
}
$fdLocalMod = Join-Path $fdProfile 'mods\Local.FDRoguelike'
if ($ServerSource) { Copy-Item -LiteralPath $ServerSource -Destination (Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_server.nut') -Force }
Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_selection_verify.nut') -Destination (Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_selection_verify.nut') -Force
$fdMeta = Get-Content -LiteralPath (Join-Path $fdLocalMod 'mod.json') -Raw | ConvertFrom-Json
$fdMeta.Scripts += @{Path='fd_selection_verify.nut';RunOn='SERVER && MP';ServerCallback=@{After='FDSelectionVerify_Init'}}
if ($NoUI) {
    $fdVerifyPath = Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_selection_verify.nut'
    [IO.File]::WriteAllText($fdVerifyPath,((Get-Content -LiteralPath $fdVerifyPath -Raw).Replace('    FDRL_UIVerify()','')),[Text.UTF8Encoding]::new($false))
} else {
Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_rl_ui_stub.nut') -Destination (Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_ui_stub.nut') -Force
$fdMeta.Scripts += @{Path='fd_rl_ui_stub.nut';RunOn='SERVER && MP'}
$fdUIVerify = (Get-Content -LiteralPath (Join-Path $fdLocalMod 'mod\scripts\vscripts\ui\fd_rl_menu.nut') -Raw).Replace('ClientCommand(', 'FDRLStub_ClientCommand(')
[IO.File]::WriteAllText((Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_menu_verify.nut'),$fdUIVerify,[Text.UTF8Encoding]::new($false))
$fdMeta.Scripts += @{Path='fd_rl_menu_verify.nut';RunOn='SERVER && MP'}
$fdClientSource = Get-Content -LiteralPath (Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_client.nut') -Raw
# The global ClientCommand is UI-only. Do not let the SERVER-VM stub hide its use in CLIENT code.
if ($fdClientSource -match '(?<![\w.])ClientCommand\s*\(') { throw 'CLIENT script must call player.ClientCommand, not the UI-only global ClientCommand' }
$fdClientVerify = $fdClientSource.Replace('player.ClientCommand(', 'FDRLStub_ClientCommand(')
[IO.File]::WriteAllText((Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_client_verify.nut'),$fdClientVerify,[Text.UTF8Encoding]::new($false))
$fdMeta.Scripts += @{Path='fd_rl_client_verify.nut';RunOn='SERVER && MP'}
}
$fdMeta.ConVars += @{Name='fd_rl_verify_phase';DefaultValue=$Phase}
[IO.File]::WriteAllText((Join-Path $fdLocalMod 'mod.json'),($fdMeta | ConvertTo-Json -Depth 8),[Text.UTF8Encoding]::new($false))
$fdPrivateSource = Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_server.nut'
[IO.File]::WriteAllText($fdPrivateSource, (((Get-Content -LiteralPath $fdPrivateSource -Raw).Replace('untyped', "untyped`nglobal function FDRL_TestSelectionModel`nglobal function FDRL_TestSelectionStats")) + "`n" + ((Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_selection_model.nut') -Raw).Replace('global function FDRL_TestSelectionModel', '').Replace('global function FDRL_TestSelectionStats', ''))), [Text.UTF8Encoding]::new($false))
$fdPauseSource = Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_server.nut'
[IO.File]::AppendAllText($fdPauseSource, "`n" + ((Get-Content (Join-Path $PSScriptRoot '../fixtures/fd_testing_pause_model.nut') -Raw).Replace('global function FDRL_TestTestingPause', '')), [Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText($fdPauseSource, (Get-Content $fdPauseSource -Raw).Replace('untyped', "untyped`nglobal function FDRL_TestTestingPause"), [Text.UTF8Encoding]::new($false))
$fdPauseVerify = Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_selection_verify.nut'
[IO.File]::WriteAllText($fdPauseVerify, (Get-Content $fdPauseVerify -Raw).Replace('    FDRL_TestSelectionModel()', "    FDRL_TestTestingPause()"), [Text.UTF8Encoding]::new($false))

$fdFrameworkMod = Join-Path $fdProfile 'mods\peepee.Titanframework'
$fdRewardSource = Join-Path $fdLocalMod 'mod\scripts\vscripts\ui\fd_rl_menu.nut'
[IO.File]::WriteAllText($fdRewardSource, (Get-Content $fdRewardSource -Raw).Replace('untyped', "untyped`nglobal function FDRL_TestNativeMenus") + "`n" + (Get-Content (Join-Path $PSScriptRoot '../fixtures/fd_reward_menu_verify.nut') -Raw).Replace('global function FDRL_TestNativeMenus',''), [Text.UTF8Encoding]::new($false))
Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_native_ui_verify.nut') -Destination (Join-Path $fdFrameworkMod 'mod\scripts\vscripts\fd_native_ui_verify.nut') -Force
$fdFrameworkMeta = Get-Content (Join-Path $fdFrameworkMod 'mod.json') -Raw | ConvertFrom-Json
$fdFrameworkMeta.Scripts += @{Path='fd_native_ui_verify.nut';RunOn='UI';UICallback=@{After='FDNativeUIVerify_Init'}}
[IO.File]::WriteAllText((Join-Path $fdFrameworkMod 'mod.json'),($fdFrameworkMeta | ConvertTo-Json -Depth 8),[Text.UTF8Encoding]::new($false))
$fdTabSource = Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_tab.nut'
[IO.File]::WriteAllText($fdTabSource,((Get-Content $fdTabSource -Raw).Replace('untyped',"untyped`nglobal function FDRL_TestNativeTab`nglobal function FDRL_TestNativeTabDelayed") + "`n" + (Get-Content (Join-Path $PSScriptRoot '../fixtures/fd_native_tab_verify.nut') -Raw).Replace('global function FDRL_TestNativeTabDelayed','').Replace('global function FDRL_TestNativeTab','')),[Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText($fdTabSource,(Get-Content $fdTabSource -Raw).Replace('    file.ready = true','    file.ready = true`n    FDRL_TestNativeTabDelayed()`n    RunUIScript("FDNativeUIVerify_Check")').Replace('`n',"`n"),[Text.UTF8Encoding]::new($false))
$fdClientSource = Join-Path $fdLocalMod 'mod\scripts\vscripts\fd_rl_client.nut'
[IO.File]::WriteAllText($fdClientSource,(Get-Content $fdClientSource -Raw).Replace('FDRL_TabInit()','FDRL_TabInit()`n    FDRL_TestNativeTab()').Replace('`n',"`n"),[Text.UTF8Encoding]::new($false))

$fdProcess = $null
$fdClient = $null
$fdStartedAt = Get-Date
$fdLog = $null
$fdText = ''
$fdNativeClientText = ''
try {
    $fdArgs = @('-dedicated','-multiple','-nostartupargs',('-profile=' + $fdProfileName),'-noplugins','-ip','127.0.0.1','-port',"$fdPort",'+hostport',"$fdPort",'+sv_hibernate_when_empty','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0','+setplaylist',$Playlist,'+mp_gamemode','fd','+map',$Map)
    $fdProcess = Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    Write-Output "Started exact task-owned verification PID $($fdProcess.Id)"
    if ($Client) {
        Start-Sleep -Seconds 12
        $fdClientArgs = @('-multiple','-nostartupargs',('-profile=' + $fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w','1920','-h','1080')
        if ($DirectClientMap) { $fdClientArgs += @('+hostport','37019','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0','+setplaylist',$Playlist,'+mp_gamemode','fd','+map',$Map) }
        $fdClient = Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdClientArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
        Write-Output "Started exact task-owned client PID $($fdClient.Id)"
        $fdClientDeadline = (Get-Date).AddSeconds(75)
        do {
            Start-Sleep -Seconds 1
            $fdClientSnapshot = (Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' | Where-Object { $_.CreationTime -ge $fdStartedAt.AddSeconds(-1) } | ForEach-Object { Get-Content -LiteralPath $_.FullName -Raw }) -join "`n"
            if ($fdClientSnapshot -match 'FDUI-VERIFY\] PASS native direct rows|FDUI-VERIFY\] FAIL|COMPILE ERROR|SCRIPT ERROR') { break }
            $fdClient.Refresh()
        } while (-not $fdClient.HasExited -and (Get-Date) -lt $fdClientDeadline)
    }
    $fdDeadline = (Get-Date).AddSeconds(40)
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if (Test-Path -LiteralPath (Join-Path $fdProfile 'logs')) {
            $fdCandidate = Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' | Where-Object { $_.CreationTime -ge $fdStartedAt.AddSeconds(-1) } | Sort-Object CreationTime | Select-Object -First 1
            if ($fdCandidate) {
                $fdLog = $fdCandidate.FullName
                $fdText = Get-Content -LiteralPath $fdLog -Raw
                if ($fdText -match '\[FDSELECT-VERIFY\] FINISHED|COMPILE ERROR|SCRIPT ERROR') { break }
            }
        }
    } while (-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
    if ($fdLog) {
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport "$Label-startup.log") -Force
        Select-String -LiteralPath $fdLog -Pattern 'FDSELECT|FDRL|FDTITAN|SCRIPT ERROR|COMPILE ERROR|ERROR:|loading took|fd_rl_' | Select-Object -Last 30 | ForEach-Object { $_.Line }
    }
    if ($Client) {
        foreach ($fdExtraLog in Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' | Where-Object { $_.CreationTime -ge $fdStartedAt.AddSeconds(-1) -and $_.FullName -ne $fdLog }) {
            Copy-Item -LiteralPath $fdExtraLog.FullName -Destination (Join-Path $fdReport ($Label + '-client.log')) -Force
            $fdNativeClientText = Get-Content -LiteralPath $fdExtraLog.FullName -Raw
            Get-Content -LiteralPath $fdExtraLog.FullName -Tail 12
        }
    }
} finally {
    if ($fdClient) {
        $fdClient.Refresh()
        if (-not $fdClient.HasExited) {
            $fdIdentity = Get-CimInstance Win32_Process -Filter "ProcessId = $($fdClient.Id)"
            if ($fdIdentity.ExecutablePath -eq (Join-Path $fdRoot 'NorthstarLauncher.exe') -and $fdIdentity.CommandLine.Contains('-profile=' + $fdProfileName) -and $fdIdentity.CommandLine -notmatch '-dedicated') { Stop-Process -Id $fdClient.Id; $fdClient.WaitForExit(5000) | Out-Null }
            else { throw 'Refusing to stop changed client identity' }
        }
    }
    if ($fdProcess) {
        $fdProcess.Refresh()
        if (-not $fdProcess.HasExited) {
            $fdIdentity = Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
            if ($fdIdentity.ExecutablePath -eq (Join-Path $fdRoot 'NorthstarLauncher.exe') -and $fdIdentity.CommandLine.Contains('-profile=' + $fdProfileName) -and $fdIdentity.CommandLine -match '-dedicated' -and $fdIdentity.CommandLine -match '-port 37017(?:\s|$)') {
                Stop-Process -Id $fdProcess.Id
                $fdProcess.WaitForExit(5000) | Out-Null
                Write-Output "Stopped exact verification PID $($fdProcess.Id)"
            } else { throw 'Refusing to stop changed process identity' }
        }
    }
    @{label=$Label;pid=if($fdProcess){$fdProcess.Id}else{$null};stopped=$true;finished=($fdText -match '\[FDSELECT-VERIFY\] FINISHED');scriptError=($fdText -match 'COMPILE ERROR|SCRIPT ERROR');profile=$fdProfileName;log=$fdLog} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $fdReport "$Label-status.json") -Encoding utf8
}
if ($fdText -notmatch '\[FDSELECT-VERIFY\] FINISHED' -or $fdText -match 'COMPILE ERROR|SCRIPT ERROR') { throw 'Milestone verification failed; inspect saved log' }

if ($Client -and ($fdNativeClientText -match 'COMPILE ERROR|SCRIPT ERROR|FDUI-VERIFY\] FAIL' -or $fdNativeClientText -notmatch 'FDUI-VERIFY\] PASS native CLIENT Tab' -or $fdNativeClientText -notmatch 'FDUI-VERIFY\] PASS native direct rows')) { throw 'Native UI/client checks failed; inspect saved client log' }
