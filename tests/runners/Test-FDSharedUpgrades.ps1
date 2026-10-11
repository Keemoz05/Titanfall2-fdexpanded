param(
    [Parameter(Mandatory=$true)][string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateSet('fd_easy','fd_normal','fd_hard','fd_master','fd_insane')][string]$Playlist='fd_easy',
    [ValidateRange(37017,37029)][int]$Port=37018,
    [switch]$Listen
)
$ErrorActionPreference='Stop'
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdProfileName='.fd-preparation\testing\fd-shared-upgrades\'+$Label
$fdProfile=Join-Path $fdRoot $fdProfileName
$fdTestRoot=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation\testing'))
if(-not [IO.Path]::GetFullPath($fdProfile).StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test profile escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw 'Test port occupied'}
$fdReport=Join-Path $fdRoot '.fd-preparation\test-results\fd-shared-upgrades-2026-10-12'
New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD\Northstar.dll') -Destination (Join-Path $fdProfile 'Northstar.dll')
foreach($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDRoguelike','Local.FDSolo','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4')){
    Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD\mods\'+$fdName)) -Destination (Join-Path $fdProfile 'mods') -Recurse
}
$fdMod=Join-Path $fdProfile 'mods\Local.FDRoguelike'
Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_shared_upgrade_verify.nut') -Destination (Join-Path $fdMod 'mod\scripts\vscripts\fd_shared_upgrade_verify.nut')
$fdMeta=Get-Content -LiteralPath (Join-Path $fdMod 'mod.json') -Raw | ConvertFrom-Json
if($Listen){
    foreach($fdFixture in @('fd_shared_listen_verify.nut','fd_shared_ui_launch.nut','fd_shared_announcement_launch.nut')){
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot ('../fixtures/'+$fdFixture)) -Destination (Join-Path $fdMod ('mod\scripts\vscripts\'+$fdFixture))
    }
    $fdMeta.Scripts+=@{Path='fd_shared_listen_verify.nut';RunOn='SERVER && MP';ServerCallback=@{After='FDSharedListen_Init'}}
    $fdMeta.Scripts+=@{Path='fd_shared_ui_launch.nut';RunOn='UI';UICallback=@{After='FDSharedUI_Init'}}
    $fdMeta.Scripts+=@{Path='fd_shared_announcement_launch.nut';RunOn='CLIENT && MP';ClientCallback=@{After='FDSharedAnnouncement_Init'}}
    $fdQueuePath=Join-Path $fdProfile 'mods\Northstar.Custom\mod\scripts\vscripts\sh_message_utils.gnut'
    $fdQueueText="#if CLIENT`nglobal function FDSharedAnnouncementTest`n#endif`n"+(Get-Content -LiteralPath $fdQueuePath -Raw)+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_shared_announcement_verify.nut') -Raw)
    [IO.File]::WriteAllText($fdQueuePath,$fdQueueText,[Text.UTF8Encoding]::new($false))
    $fdMeta.ConVars+=@{Name='fd_shared_verify_playlist';DefaultValue=$Playlist}
    $fdMeta.ConVars+=@{Name='fd_shared_player_done';DefaultValue='0'}
    $fdServerPath=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_server.nut'
    $fdServerText=(Get-Content -LiteralPath $fdServerPath -Raw).Replace('untyped',"untyped`nglobal function FDRL_VerifySharedPlayer")+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_shared_player_model.nut') -Raw).Replace('global function FDRL_VerifySharedPlayer','')
    [IO.File]::WriteAllText($fdServerPath,$fdServerText,[Text.UTF8Encoding]::new($false))
    $fdMenuPath=Join-Path $fdMod 'mod\scripts\vscripts\ui\fd_rl_menu.nut'
    $fdMenuText=(Get-Content -LiteralPath $fdMenuPath -Raw).Replace('untyped',"untyped`nglobal function FDRL_TestNativeMenus")+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_reward_menu_verify.nut') -Raw).Replace('global function FDRL_TestNativeMenus','')
    [IO.File]::WriteAllText($fdMenuPath,$fdMenuText,[Text.UTF8Encoding]::new($false))
    $fdLaunchPath=Join-Path $fdMod 'mod\scripts\vscripts\fd_shared_ui_launch.nut'
    [IO.File]::WriteAllText($fdLaunchPath,(Get-Content -LiteralPath $fdLaunchPath -Raw).Replace('37018',[string]$Port),[Text.UTF8Encoding]::new($false))
}else{
    $fdMeta.Scripts+=@{Path='fd_shared_upgrade_verify.nut';RunOn='SERVER && MP';ServerCallback=@{After='FDSharedVerify_Init'}}
}
[IO.File]::WriteAllText((Join-Path $fdMod 'mod.json'),($fdMeta|ConvertTo-Json -Depth 10),[Text.UTF8Encoding]::new($false))
$fdProcess=$null
$fdStarted=Get-Date
$fdText=''
$fdLog=$null
try{
    $fdArgs=@('-dedicated','-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+sv_hibernate_when_empty','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0','+setplaylist',$Playlist,'+mp_gamemode','fd','+map','mp_homestead')
    if($Listen){$fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w','1280','-h','900','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port")}
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds($(if($Listen){230}else{65}))
    do{
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' | Where-Object {$_.CreationTime -ge $fdStarted.AddSeconds(-1)} | Sort-Object CreationTime | Select-Object -First 1
            if($fdCandidate){
                $fdLog=$fdCandidate.FullName
                $fdText=Get-Content -LiteralPath $fdLog -Raw
                if($fdText -match '\[FDRL-REWORK\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError'){break}
                if($fdText -match '\[FDRL-REWORK\] FINISHED' -and (-not $Listen -or ($fdText -match '\[FDRL-REWORK\] UI PASS' -and $fdText -match '\[FDRL-REWORK\] QUEUE PASS'))){break}
            }
        }
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
    if(-not $Listen -and $fdText -match '\[FDRL-REWORK\] FINISHED'){$fdProcess.WaitForExit(5000)|Out-Null}
}finally{
    if($fdProcess){
        $fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            $fdIdentity=Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
            if($null -eq $fdIdentity -or $fdIdentity.ExecutablePath -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or -not $fdIdentity.CommandLine.Contains('-profile='+$fdProfileName)){throw 'Refusing to stop a process with changed identity'}
            Stop-Process -Id $fdProcess.Id
            $fdProcess.WaitForExit(5000)|Out-Null
        }
    }
    if($fdLog){Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))}
    $fdPass=$fdText -match '\[FDRL-REWORK\] FINISHED' -and $fdText -notmatch '\[FDRL-REWORK\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError'
    if($Listen){$fdPass=$fdPass -and $fdText -match '\[FDRL-REWORK\] UI PASS' -and $fdText -match '\[FDRL-REWORK\] QUEUE PASS'}
    $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
    if(-not $fdResolved.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
    Remove-Item -LiteralPath $fdResolved -Recurse -Force
    @{label=$Label;playlist=$Playlist;pass=$fdPass;listen=[bool]$Listen;pid=if($fdProcess){$fdProcess.Id}else{$null};profileRemoved=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n" | Where-Object {$_ -match 'FDRL-REWORK|COMPILE ERROR|SCRIPT ERROR|ERROR:|FAIL' -and $_ -notmatch 'log flush'} | Select-Object -Last 35
if(-not $fdPass){throw 'Native shared-upgrade checks failed; see retained result log'}
