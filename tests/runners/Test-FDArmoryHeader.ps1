param(
    [Parameter(Mandatory=$true)][string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37022,
    [ValidateRange(1024,2560)][int]$Width=1920,
    [ValidateRange(720,1440)][int]$Height=1080,
    [switch]$PointerInput
)
$ErrorActionPreference='Stop'
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTesting=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation/testing'))
$fdProfileName='.fd-preparation\testing\fd-armory-header\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
if(-not $fdProfile.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Profile escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw 'Test port occupied'}
$fdReport=Join-Path $fdRoot '.fd-preparation/test-results/fd-armory-header-2026-10-17'
$fdProcess=$null;$fdLog=$null;$fdText='';$fdPass=$false;$fdStarted=Get-Date
try {
    New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/Northstar.dll') -Destination $fdProfile
    foreach($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDBetterKits','Local.FDRoguelike','Local.FDSolo','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4','Raintrap341.EntityStatus')){
        Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD/mods/'+$fdName)) -Destination (Join-Path $fdProfile 'mods') -Recurse
    }
    $fdMod=Join-Path $fdProfile 'mods/Local.FDRoguelike'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_armory_header_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_armory_header_verify.nut')
    foreach($fdName in @('menu_boost_store.nut','fd_rl_menu.nut')){
        $fdPath=Join-Path $fdMod ('mod/scripts/vscripts/ui/'+$fdName)
        $fdSource=(Get-Content -LiteralPath $fdPath -Raw).Replace('AddButtonEventHandler(','FDArmory_Register(')
        if($fdName -eq 'fd_rl_menu.nut'){
            $fdSource=$fdSource.Replace('global function FDRL_UIState',"global function FDRL_UIState`nglobal function FDArmory_Receive").Replace('void function FDRL_UIState(','void function FDArmory_Receive(')
            $fdSource+=@'

void function FDRL_UIState(string json)
{
    table incoming=DecodeJSON(json,true)
    if(GetConVarBool("fd_armory_busy") && incoming.action!="shop") return
    FDArmory_Receive(json)
}
'@
        }
        [IO.File]::WriteAllText($fdPath,$fdSource,[Text.UTF8Encoding]::new($false))
    }
    $fdMetaPath=Join-Path $fdMod 'mod.json'
    $fdMeta=Get-Content -LiteralPath $fdMetaPath -Raw|ConvertFrom-Json
    $fdMeta.Scripts+=@{Path='fd_armory_header_verify.nut';RunOn='UI || SERVER';UICallback=@{After='FDArmory_UIInit'};ServerCallback=@{After='FDArmory_ServerInit'}}
    $fdMeta.ConVars+=@{Name='fd_armory_port';DefaultValue=[string]$Port},@{Name='fd_armory_label';DefaultValue=$Label},@{Name='fd_armory_ready';DefaultValue='0'},@{Name='fd_armory_busy';DefaultValue='0'},@{Name='fd_armory_pointer';DefaultValue=[string][int]$PointerInput.IsPresent}
    foreach($fdName in @('fd_rl_local_progression','fd_rl_saving')){($fdMeta.ConVars|Where-Object Name -eq $fdName).DefaultValue='0'}
    [IO.File]::WriteAllText($fdMetaPath,($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w',"$Width",'-h',"$Height",'-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    # The user authorizes a visible window before an interactive pointer run.
    $fdWindowStyle=if($PointerInput){'Normal'}else{'Hidden'}
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle $fdWindowStyle -PassThru
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds($(if($PointerInput){1400}else{190}))
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' -ErrorAction SilentlyContinue|Where-Object {$_.CreationTime -ge $fdStarted.AddSeconds(-1)}|Sort-Object CreationTime|Select-Object -First 1
        if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
        if($fdText -match '\[FD-ARMORY\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){break}
        if($fdText -match '\[FD-ARMORY\] PASS'){$fdPass=$true;break}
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
    if($fdText -match '\[FD-ARMORY\] FAIL|\[FD-ARMORY\] DIAGNOSTIC|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){$fdPass=$false}
    foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2/screenshots') -Filter ('fd_armory_'+$Label+'-*.jpg') -File -ErrorAction SilentlyContinue){Move-Item -LiteralPath $fdImage.FullName -Destination (Join-Path $fdReport $fdImage.Name)}
    if(Test-Path -LiteralPath $fdProfile){
        $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
        if(-not $fdResolved.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
        Remove-Item -LiteralPath $fdResolved -Recurse -Force
    }
    @{label=$Label;pass=$fdPass;inputMode=$(if($PointerInput){'native-input'}else{'callback-only'});width=$Width;height=$Height;profileRemoved=(-not(Test-Path -LiteralPath $fdProfile));pid=if($fdProcess){$fdProcess.Id}else{$null}}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n"|Where-Object {$_ -match '\[FD-ARMORY\]|COMPILE ERROR|SCRIPT ERROR' -and $_ -notmatch '\] flush'}|Select-Object -Last 25
if(-not $fdPass){throw 'Native Armory header checks failed; see retained diagnostics'}
