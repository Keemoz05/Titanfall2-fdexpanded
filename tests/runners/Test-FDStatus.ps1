param(
    [Parameter(Mandatory=$true)][string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37022,
    [ValidateRange(1024,2560)][int]$Width=1920,
    [ValidateRange(720,1440)][int]$Height=1080,
    [switch]$DroneRepair
)
$ErrorActionPreference='Stop'
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTesting=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation/testing'))
$fdProfileName='.fd-preparation\testing\fd-status\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
if(-not $fdProfile.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Profile escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw 'Test port occupied'}
$fdReport=Join-Path $fdRoot '.fd-preparation/test-results/fd-status-2026-10-17'
$fdProcess=$null;$fdLog=$null;$fdText='';$fdPass=$false;$fdStarted=Get-Date
try {
    New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/Northstar.dll') -Destination $fdProfile
    foreach($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDBetterKits','Local.FDRoguelike','Local.FDSolo','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4','Raintrap341.EntityStatus')){
        Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD/mods/'+$fdName)) -Destination (Join-Path $fdProfile 'mods') -Recurse
    }
    $fdMod=Join-Path $fdProfile 'mods/Local.FDRoguelike'
    if(Test-Path -LiteralPath (Join-Path $fdMod 'mod/resource/ui/fd_aegis_status.res')){throw 'Removed Aegis HUD resource is still installed'}
    $fdStatusSource=Get-Content -LiteralPath (Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_status.nut') -Raw
    if($fdStatusSource -match 'fd_rl_aegis_hud|fdrlAegisHUD|FDRL_AegisHUD'){throw 'Unused Aegis HUD work is still installed'}
    $fdRewardPath=Join-Path $fdMod 'mod/scripts/vscripts/ui/fd_rl_menu.nut'
    $fdRewardSource=(Get-Content -LiteralPath $fdRewardPath -Raw).Replace('untyped',"untyped`nglobal function FDStatus_CloseMenus")+"`nvoid function FDStatus_CloseMenus() { if(GetTopNonDialogMenu()==GetMenu(""FDRLRewardMenu"")) FDRL_RewardBack(); CloseAllInGameMenus() }`n"
    [IO.File]::WriteAllText($fdRewardPath,$fdRewardSource,[Text.UTF8Encoding]::new($false))
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_status_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_status_verify.nut')
    foreach($fdPair in @(@('fd_rl_profile.nut','fd_status_profile_verify.nut'),@('fd_rl_status.nut','fd_status_client_verify.nut'))){
        $fdPath=Join-Path $fdMod ('mod/scripts/vscripts/'+$fdPair[0])
        $fdSource=(Get-Content -LiteralPath $fdPath -Raw)+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot ('../fixtures/'+$fdPair[1])) -Raw)
        if($fdPair[0] -eq 'fd_rl_status.nut'){$fdSource=$fdSource.Replace('AddServerToClientStringCommandCallback("fd_rl_aegis_xp", FDRL_AegisXPCommand)','FDStatus_ClientInit(); AddServerToClientStringCommandCallback("fd_rl_aegis_xp", FDRL_AegisXPCommand)')}
        [IO.File]::WriteAllText($fdPath,$fdSource,[Text.UTF8Encoding]::new($false))
    }
    $fdEntityPath=Join-Path $fdProfile 'mods/Raintrap341.EntityStatus/mod/scripts/vscripts/mp_entity_status.gnut'
    [IO.File]::WriteAllText($fdEntityPath,(Get-Content -LiteralPath $fdEntityPath -Raw).Replace('untyped',"untyped`nglobal function FDStatus_EntityVerify")+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_status_entity_verify.nut') -Raw).Replace('global function FDStatus_EntityVerify',''),[Text.UTF8Encoding]::new($false))
    $fdMetaPath=Join-Path $fdMod 'mod.json'
    $fdMeta=Get-Content -LiteralPath $fdMetaPath -Raw|ConvertFrom-Json
    $fdMeta.Scripts+=@{Path='fd_status_verify.nut';RunOn='UI || MP';UICallback=@{After='FDStatus_UIInit'};ServerCallback=@{After='FDStatus_ServerInit'}}
    $fdMeta.ConVars+=@{Name='fd_status_port';DefaultValue=[string]$Port},@{Name='fd_status_label';DefaultValue=$Label},@{Name='fd_status_client_stage';DefaultValue='0'},@{Name='fd_status_menu_done';DefaultValue='0'}
    $fdMeta.ConVars+=@{Name='fd_status_mortar';DefaultValue=[string][int][bool]$DroneRepair}
    ($fdMeta.ConVars|Where-Object Name -eq 'fd_rl_local_progression').DefaultValue='1'
    [IO.File]::WriteAllText($fdMetaPath,($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w',"$Width",'-h',"$Height",'-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    $fdWindowStyle='Hidden'
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle $fdWindowStyle -PassThru
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds(270)
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' -ErrorAction SilentlyContinue|Where-Object {$_.CreationTime -ge $fdStarted.AddSeconds(-1)}|Sort-Object CreationTime|Select-Object -First 1
        if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
        if($fdText -match '\[FD-STATUS-VERIFY\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){break}
        if($fdText -match '\[FD-STATUS-VERIFY\] PASS native Aegis'){$fdPass=$true;break}
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
} finally {
    if($fdProcess){
        $fdProcess.WaitForExit(2000)|Out-Null;$fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            $fdIdentity=Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
            if($null -eq $fdIdentity -or $fdIdentity.ExecutablePath -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or -not $fdIdentity.CommandLine.Contains('-profile='+$fdProfileName)){throw 'Refusing to stop changed process identity'}
            Stop-Process -Id $fdProcess.Id;$fdProcess.WaitForExit(5000)|Out-Null
        }
    }
    if($fdLog){$fdText=Get-Content -LiteralPath $fdLog -Raw;Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))}
    if($fdText -match '\[FD-STATUS-VERIFY\] FAIL|\[FD-STATUS-VERIFY\] DIAGNOSTIC|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){$fdPass=$false}
    foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2/screenshots') -Filter ('fd_status_'+$Label+'-*.jpg') -File -ErrorAction SilentlyContinue){Move-Item -LiteralPath $fdImage.FullName -Destination (Join-Path $fdReport $fdImage.Name)}
    if(Test-Path -LiteralPath $fdProfile){
        $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
        if(-not $fdResolved.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
        Remove-Item -LiteralPath $fdResolved -Recurse -Force
    }
    @{label=$Label;pass=$fdPass;scope='Native Aegis menus/absent HUD; Teammates positions/toggle/scale and Pilot/Titan lifecycle; gameplay and LAN remain player checks';width=$Width;height=$Height;profileRemoved=(-not(Test-Path -LiteralPath $fdProfile));pid=if($fdProcess){$fdProcess.Id}else{$null}}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n"|Where-Object {$_ -match '\[FD-STATUS-VERIFY\]|COMPILE ERROR|SCRIPT ERROR' -and $_ -notmatch '\] flush'}|Select-Object -Last 25
if(-not $fdPass){throw 'Native Aegis/friendly HUD checks failed; see retained diagnostics'}
