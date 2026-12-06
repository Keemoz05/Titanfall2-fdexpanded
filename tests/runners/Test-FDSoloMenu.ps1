param([Parameter(Mandatory=$true)][string]$GameRoot, [ValidatePattern('^[a-z0-9-]+$')][string]$Label='transfer01',[string]$Map='mp_homestead',[string]$Playlist='fd_easy',[switch]$Menu,[switch]$Sweep,[switch]$DifficultySweep,[switch]$Playing,[switch]$SpawnSweep,[switch]$TitanSwitch,[switch]$BusyPort,[ValidateRange(37017,37019)][int]$Port=37019)
$ErrorActionPreference='Stop'
$fdRoot = (Resolve-Path -LiteralPath $GameRoot).Path
$fdProfileName='.fd-preparation\testing\fd-solo-menu\'+$Label
$fdProfile=Join-Path $fdRoot $fdProfileName
if (Test-Path -LiteralPath $fdProfile) { throw 'Test profile already exists; choose a fresh -Label.' }
$fdReport=Join-Path $fdRoot '.fd-preparation\test-results\fd-solo-menu-2026-10-10'
if($DifficultySweep){$Sweep=$true}
if($SpawnSweep){$Playing=$true}
if($Sweep -or $Playing -or $TitanSwitch){$Menu=$true}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw "Verification port $Port occupied"}
New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/Northstar.dll') -Destination (Join-Path $fdProfile 'Northstar.dll') -Force
foreach($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDBetterKits','Local.FDRoguelike','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4','Raintrap341.EntityStatus','Local.FDSolo')){
    $fdSource=Join-Path $fdRoot ('R2NorthstarSoloFD/mods/'+$fdName)
    if(Test-Path -LiteralPath $fdSource){Copy-Item -LiteralPath $fdSource -Destination (Join-Path $fdProfile 'mods') -Recurse -Force}
}
$fdMod=Join-Path $fdProfile 'mods/Local.FDRoguelike'
$fdMeta=Get-Content -LiteralPath (Join-Path $fdMod 'mod.json') -Raw | ConvertFrom-Json
Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_solo_transfer_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_solo_transfer_verify.nut')
if(!$TitanSwitch){$fdMeta.Scripts += @{Path='fd_solo_transfer_verify.nut';RunOn='SERVER && MP';ServerCallback=@{After='FDSoloTransferVerify_Init'}}}
if($Menu){
    $fdRoguelikeSource=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_server.nut'
    $fdRoguelikeText=(Get-Content -LiteralPath $fdRoguelikeSource -Raw).Replace('untyped',"untyped`nglobal function FDRL_VerifySoloIdentities")+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_solo_identity_verify.nut') -Raw)
    [IO.File]::WriteAllText($fdRoguelikeSource,$fdRoguelikeText,[Text.UTF8Encoding]::new($false))
    $fdMeta.ConVars += @{Name='fd_solo_verify_done';DefaultValue='0'}
    $fdMeta.ConVars += @{Name='fd_solo_verify_spawn_sweep';DefaultValue=$(if($SpawnSweep){'1'}else{'0'})}
    if($Playing -and $PSBoundParameters.ContainsKey('Map')){
        if($Map -notmatch '^mp_[a-z0-9_]+$' -or $Playlist -notin @('fd_easy','fd_normal','fd_hard','fd_master','fd_insane')){throw 'Invalid Playing map/difficulty.'}
        $fdMeta.ConVars += @{Name='fd_solo_verify_map';DefaultValue=$Map},@{Name='fd_solo_verify_playlist';DefaultValue=$Playlist}
    }else{
        $fdMeta.ConVars += @{Name='fd_solo_verify_map';DefaultValue=''},@{Name='fd_solo_verify_playlist';DefaultValue='fd_easy'}
    }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_solo_lifecycle_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_solo_lifecycle_verify.nut')
    if($Sweep){Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_solo_sweep_server_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_solo_lifecycle_verify.nut') -Force}
    if($Playing){Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_solo_playing_server_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_solo_lifecycle_verify.nut') -Force}
    if($TitanSwitch){
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_titan_switch_server_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_solo_lifecycle_verify.nut') -Force
        $fdMeta.ConVars += @{Name='fd_titan_verify_stage';DefaultValue='0'}
    }
    $fdMeta.Scripts += @{Path='fd_solo_lifecycle_verify.nut';RunOn='SERVER && MP';ServerCallback=@{After='FDSoloLifecycleVerify_Init'}}
}
[IO.File]::WriteAllText((Join-Path $fdMod 'mod.json'),($fdMeta|ConvertTo-Json -Depth 8),[Text.UTF8Encoding]::new($false))
$fdFramework=Join-Path $fdProfile 'mods/peepee.Titanframework'
$fdMeta=Get-Content -LiteralPath (Join-Path $fdFramework 'mod.json') -Raw | ConvertFrom-Json
$fdVerify=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_native_ui_verify.nut') -Raw
# Use the existing native editor fixture, adding no diagnostic code to active mods.
$fdVerify=$fdVerify.Replace('"map mp_homestead"','"map '+$Map+'"').Replace('"setplaylist fd_easy"','"setplaylist '+$Playlist+'"')
$fdVerify=$fdVerify.Replace('ClientCommand( "map '+$Map+'" )','ClientCommand( "map '+$Map+'" )'+"`n    while ( !IsFullyConnected() ) wait 0.1`n    wait 3.0`n    FDNativeUIVerify_Check()")
if($Menu){$fdVerify=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_solo_menu_verify.nut') -Raw}
if($Sweep){$fdVerify=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_solo_sweep_verify.nut') -Raw}
if($DifficultySweep){
    $fdVerify=$fdVerify -replace 'const array<string> FD_SWEEP_MAPS = \[.*?\]', 'const array<string> FD_SWEEP_MAPS = [ "mp_homestead" ]'
    $fdVerify=$fdVerify.Replace('fdSweepIndex == 60','fdSweepIndex == 5').Replace('all 60 map/difficulty','all five selected-difficulty').Replace('/60','/5')
}
if($Playing){$fdVerify=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_solo_playing_verify.nut') -Raw}
if($TitanSwitch){
    $fdVerify=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_titan_switch_verify.nut') -Raw
    # Expose the real private menu click/focus handlers only in this disposable copy.
    foreach($fdMenu in @('menu_titan_loadouts.nut','menu_edit_titan_loadouts.nut')){
        $fdMenuPath=Join-Path $fdFramework ('mod/scripts/vscripts/ui/'+$fdMenu)
        $fdFunction=if($fdMenu -eq 'menu_titan_loadouts.nut'){'FDTitanSwitch_NativeActivate'}else{'FDTitanSwitch_EditActivate'}
        $fdExtra="`nvoid function $fdFunction( int index ) { OnLoadoutButton_Activate( Hud_GetChild( file.menu, `"Button`" + index ) ) }`n"
        [IO.File]::WriteAllText($fdMenuPath,(Get-Content -LiteralPath $fdMenuPath -Raw).Replace('untyped',"untyped`nglobal function $fdFunction")+$fdExtra,[Text.UTF8Encoding]::new($false))
    }
    $fdTeamPath=Join-Path $fdFramework 'mod/scripts/vscripts/ui/menu_team_titan_select.nut'
    $fdTeamExtra=@'

void function FDTitanSwitch_TeamActivate( int index )
{
    var b = file.titanButtons[index]
    if ( index < 7 ) TitanButton_OnClick( b )
    else FrameworkLTSCallback_TitanButton_OnClick( b, FDFW_DirectIndex( FDFW_DirectRef( index == 7 ? "#DEFAULT_TITAN_1" : "#DEFAULT_TITAN_6" ) ) )
}
void function FDTitanSwitch_TeamFocus( int index ) { TitanButton_OnFocused( file.titanButtons[index] ) }
'@
    [IO.File]::WriteAllText($fdTeamPath,"global function FDTitanSwitch_TeamActivate`nglobal function FDTitanSwitch_TeamFocus`n"+(Get-Content -LiteralPath $fdTeamPath -Raw)+$fdTeamExtra,[Text.UTF8Encoding]::new($false))
}
$fdVerify=$fdVerify.Replace('37019',[string]$Port)
[IO.File]::WriteAllText((Join-Path $fdFramework 'mod/scripts/vscripts/fd_solo_ui_verify.nut'),$fdVerify,[Text.UTF8Encoding]::new($false))
$fdMeta.Scripts += @{Path='fd_solo_ui_verify.nut';RunOn='UI';UICallback=@{After='FDNativeUIVerify_Init'}}
[IO.File]::WriteAllText((Join-Path $fdFramework 'mod.json'),($fdMeta|ConvertTo-Json -Depth 8),[Text.UTF8Encoding]::new($false))
# Existing fixture invokes a diagnostic reward check; supply its implementation only here.
$fdReward=Join-Path $fdMod 'mod/scripts/vscripts/ui/fd_rl_menu.nut'
[IO.File]::WriteAllText($fdReward,(Get-Content -LiteralPath $fdReward -Raw).Replace('untyped',"untyped`nglobal function FDRL_TestNativeMenus")+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_reward_menu_verify.nut') -Raw).Replace('global function FDRL_TestNativeMenus',''),[Text.UTF8Encoding]::new($false))
$fdStarted=Get-Date
$fdProcess=$null
$fdText=''
$fdPortHolder=$null
$fdActualPorts=@()
if($BusyPort){
    $fdPortHolder=[Net.Sockets.Socket]::new([Net.Sockets.AddressFamily]::InterNetworkV6,[Net.Sockets.SocketType]::Dgram,[Net.Sockets.ProtocolType]::Udp)
    $fdPortHolder.DualMode=$true
    $fdPortHolder.ExclusiveAddressUse=$true
    $fdPortHolder.Bind([Net.IPEndPoint]::new([Net.IPAddress]::IPv6Any,$Port))
}
try{
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w','1920','-h','1080','-port',([string]$Port),'+hostport',([string]$Port),'+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    Write-Output "Started exact fixture PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds($(if($SpawnSweep){1800}elseif($Sweep){1800}elseif($Playing){340}elseif($Menu){260}else{100}))
    do{
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        $fdLogs=@(Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' -ErrorAction SilentlyContinue | Where-Object CreationTime -ge $fdStarted.AddSeconds(-1))
        $fdText=($fdLogs|ForEach-Object {Get-Content -LiteralPath $_.FullName -Raw}) -join "`n"
        if($fdText -match 'COMPILE ERROR|SCRIPT ERROR|FDSOLO-VERIFY\] FAIL'){break}
        if($Menu){if($fdText -match 'FDSOLO-VERIFY\] FINISHED'){break}}
        elseif($fdText -match 'FDSOLO-VERIFY\] PASS actual listen-server'){break}
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
    foreach($fdLog in $fdLogs){Copy-Item -LiteralPath $fdLog.FullName -Destination (Join-Path $fdReport ($Label+'-startup.log')) -Force}
    if($BusyPort){$fdActualPorts=@(Get-NetUDPEndpoint -OwningProcess $fdProcess.Id -ErrorAction SilentlyContinue | Select-Object LocalAddress,LocalPort);$fdActualPorts|Format-Table -AutoSize}
    $fdText -split "`n" | Select-String -Pattern 'FDSOLO|FDUI-VERIFY|Unknown command:.*Framework|COMPILE ERROR|SCRIPT ERROR' | Select-Object -Last 12 | ForEach-Object {$_.Line}
}finally{
    if($fdPortHolder){$fdPortHolder.Dispose()}
    if($fdProcess){
        $fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            $fdIdentity=Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
            if($fdIdentity.ExecutablePath -eq (Join-Path $fdRoot 'NorthstarLauncher.exe') -and $fdIdentity.CommandLine.Contains('-profile='+$fdProfileName)) {Stop-Process -Id $fdProcess.Id; $fdProcess.WaitForExit(5000)|Out-Null}
            else{throw 'Changed fixture process identity; nothing stopped'}
        }
    }
    @{label=$Label;pid=if($fdProcess){$fdProcess.Id}else{$null};profile=$fdProfileName;scriptError=($fdText -match 'COMPILE ERROR|SCRIPT ERROR');kitAccepted=($fdText -match 'PASS actual listen-server');menuFinished=($fdText -match 'FDSOLO-VERIFY\] FINISHED');heldBusyPort=$BusyPort.IsPresent;actualUDP=$fdActualPorts}|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
if($fdText -match 'COMPILE ERROR|SCRIPT ERROR|FDSOLO-VERIFY\] FAIL'){throw 'Native fixture failed; inspect saved log'}
if(!$Menu -and $fdText -notmatch 'PASS actual listen-server'){throw 'Actual selected kit not verified'}
if($Menu -and $fdText -notmatch 'FDSOLO-VERIFY\] FINISHED'){throw 'Menu fixture did not finish'}
