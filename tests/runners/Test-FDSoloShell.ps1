param(
    [Parameter(Mandatory=$true)][string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37023,
    [ValidateRange(1024,2560)][int]$Width=1920,
    [ValidateRange(720,1440)][int]$Height=1080,
    [switch]$NativeMenus,
    [ValidateSet('write','read')][string]$Stage='write',
    [string]$Records='.fd-preparation/testing/fd-native-menu-records',
    [switch]$FirstBoot,
    [switch]$LaunchMatch,
    [switch]$FailExit
)
$ErrorActionPreference='Stop'
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTestRoot=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation\testing'))
$fdProfileName='.fd-preparation\testing\fd-solo-shell\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
if(-not $fdProfile.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test profile escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh label'}
$fdRecords=[IO.Path]::GetFullPath((Join-Path $fdRoot $Records))
if(-not $fdRecords.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test records escaped testing directory'}
if($NativeMenus -and $Stage -eq 'write' -and (Test-Path -LiteralPath $fdRecords)){throw 'Choose fresh records'}
$fdReport=Join-Path $fdRoot '.fd-preparation\test-results\fd-solo-shell-2026-10-16'
$fdProcess=$null
$fdLog=$null
$fdText=''
$fdPass=$false
$fdFailure=$null
$fdStarted=Get-Date
try {
    New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD\Northstar.dll') -Destination $fdProfile
    foreach($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDRoguelike','Local.FDSolo','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4')){
        Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD\mods\'+$fdName)) -Destination (Join-Path $fdProfile 'mods') -Recurse
    }
    $fdMod=Join-Path $fdProfile 'mods\Local.FDSolo'
    $fdScript=Join-Path $fdMod 'mod\scripts\vscripts\fd_solo.nut'
    $fdSource=(Get-Content -LiteralPath $fdScript -Raw).Replace('Hud_AddEventHandler(', 'FDShell_Register(').Replace('AddButtonEventHandler(', 'FDShell_Register(')
    $fdFixtureName=if($NativeMenus){'fd_native_menus_verify.nut'}else{'fd_solo_shell_verify.nut'}
    $fdFixture=Get-Content -LiteralPath (Join-Path $PSScriptRoot ('../fixtures/'+$fdFixtureName)) -Raw
    $fdSource+="`n"+$fdFixture
    [IO.File]::WriteAllText($fdScript,$fdSource,[Text.UTF8Encoding]::new($false))
    $fdMeta=Get-Content -LiteralPath (Join-Path $fdMod 'mod.json') -Raw|ConvertFrom-Json
    ($fdMeta.Scripts|Where-Object Path -eq 'fd_solo.nut')|Add-Member -NotePropertyName UICallback -NotePropertyValue @{After='FDShell_Init'}
    $fdMeta.ConVars+=@{Name='fd_shell_label';DefaultValue=$Label}
    if($NativeMenus){
        $fdMeta.ConVars+=@{Name='fd_native_stage';DefaultValue=$Stage}
        $fdMeta.ConVars+=@{Name='fd_native_launch';DefaultValue=$(if($LaunchMatch){'1'}else{'0'})},@{Name='fd_native_test_failure';DefaultValue=$(if($FailExit){'1'}else{'0'})},@{Name='fd_native_fail';DefaultValue='0'},@{Name='fd_native_match_done';DefaultValue='0'}
        foreach($fdField in @('pilotKit','titanKit','titanClass')){$fdMeta.ConVars+=@{Name=('fd_native_expect_'+$fdField);DefaultValue=''}}
        ($fdMeta.Scripts|Where-Object Path -eq 'fd_solo.nut').ServerCallback.After='FDNative_ServerInit'
        $fdSave=Join-Path $fdProfile 'save_data/Local.FDRoguelike'
        New-Item -ItemType Directory -Path $fdSave -Force|Out-Null
        $fdSeed=if($Stage -eq 'read'){$fdRecords}elseif(-not $FirstBoot){Join-Path $fdRoot 'R2NorthstarSoloFD/save_data/Local.FDRoguelike'}else{$null}
        if($fdSeed){Get-ChildItem -LiteralPath $fdSeed -File|Where-Object {$_.Name -like 'fd_profile_v1*.json' -or $_.Name -eq 'fd_native_expected.json'}|ForEach-Object {Copy-Item -LiteralPath $_.FullName -Destination $fdSave}}
        foreach($fdNativeFile in @('Northstar.Client/mod/scripts/vscripts/ui/menu_edit_pilot_loadouts.nut','peepee.Titanframework/mod/scripts/vscripts/ui/menu_edit_titan_loadouts.nut','peepee.Titanframework/mod/scripts/vscripts/ui/menu_edit_loadout_titan.nut','peepee.Titanframework/mod/scripts/vscripts/titanframework/fd_framework_bridge.gnut')){
            $fdNativePath=Join-Path $fdProfile ('mods/'+$fdNativeFile)
            $fdNativeText=(Get-Content -LiteralPath $fdNativePath -Raw).Replace('Hud_AddEventHandler(', 'FDShell_Register(').Replace('AddButtonEventHandler(', 'FDShell_Register(')
            [IO.File]::WriteAllText($fdNativePath,$fdNativeText,[Text.UTF8Encoding]::new($false))
        }
        $fdPilotOriginal=Join-Path $fdRoot '.fd-preparation/archive/github-20261010/staging/fd-expansion-2026-10-07/base-scripts/scripts/vscripts/ui/menu_edit_loadout_pilot.nut'
        $fdPilotPath=Join-Path $fdProfile 'mods/Northstar.Client/mod/scripts/vscripts/ui/menu_edit_loadout_pilot.nut'
        [IO.File]::WriteAllText($fdPilotPath,(Get-Content -LiteralPath $fdPilotOriginal -Raw).Replace('Hud_AddEventHandler(', 'FDShell_Register('),[Text.UTF8Encoding]::new($false))
        $fdShared=Join-Path $fdProfile 'mods/peepee.Titanframework/mod/scripts/vscripts/ui/_loadout_shared.nut'
        [IO.File]::WriteAllText($fdShared,(Get-Content -LiteralPath $fdShared -Raw).Replace('global function InitCategorySelectMenu',"global function FDNative_ChooseItem`nglobal function FDNative_ChooseDifferentItem`nglobal function InitCategorySelectMenu"),[Text.UTF8Encoding]::new($false))
        Add-Content -LiteralPath $fdShared -Value @'

void function FDNative_ChooseItem(string ref)
{
    foreach(var button,ItemDisplayData item in file.buttonItemData)
    {
        if(item.ref!=ref || !Hud_IsVisible(button) || GetParentMenu(button)!=GetTopNonDialogMenu()) continue
        if(GetTopNonDialogMenu()==GetMenu("WeaponSelectMenu")) OnWeaponButton_Activate(button)
        else OnAbilityOrPassiveSelectButton_Activate(button)
        return
    }
    throw "[FD-SHELL] FAIL native choice absent: "+ref
}
string function FDNative_ChooseDifferentItem(string current)
{
    foreach(var button,ItemDisplayData item in file.buttonItemData)
    {
        if(item.ref=="" || item.ref==current || item.itemType!=uiGlobal.editingItemType || !Hud_IsVisible(button) || GetParentMenu(button)!=GetTopNonDialogMenu()) continue
        bool locked=item.parentRef==""?IsItemLocked(GetUIPlayer(),item.ref):IsSubItemLocked(GetUIPlayer(),item.ref,item.parentRef)
        if(locked) continue
        string ref=item.ref
        FDNative_ChooseItem(ref)
        return ref
    }
    throw "[FD-SHELL] FAIL no other unlocked native choice"
    unreachable
}
'@
        $fdStorage=Join-Path $fdProfile 'mods/Local.FDRoguelike/mod/scripts/vscripts/fd_rl_storage.nut'
        $fdStorageText=(Get-Content -LiteralPath $fdStorage -Raw).Replace('    try { NSSaveJSONFile( path, data ) }',@'
    #if CLIENT
    if(path=="fd_profile_v1.head.json" && GetConVarBool("fd_native_fail"))
    { print("[FD-SHELL] INJECTED native menu head-write failure");return false }
    #endif
    try { NSSaveJSONFile( path, data ) }
'@)
        [IO.File]::WriteAllText($fdStorage,$fdStorageText,[Text.UTF8Encoding]::new($false))
    }
    [IO.File]::WriteAllText((Join-Path $fdMod 'mod.json'),($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w',"$Width",'-h',"$Height",'-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    if($NativeMenus){$fdArgs+=@('+sp_not_focus_pause','0','+host_sleep','0')}
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds($(if($NativeMenus){300}else{120}))
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt'|Where-Object {$_.CreationTime -ge $fdStarted.AddSeconds(-1)}|Sort-Object CreationTime|Select-Object -First 1
            if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
            if($fdText -match '\[FD-SHELL\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){break}
            if($fdText -match '\[FD-SHELL\] PASS UI'){$fdPass=$true;break}
        }
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
} finally {
    if($fdProcess){
        $fdProcess.WaitForExit(3000)|Out-Null
        $fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            $fdIdentity=Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
            if($null -eq $fdIdentity){$fdProcess.Refresh();if(-not $fdProcess.HasExited){throw 'Test process identity unavailable'}}
            else {
                if($fdIdentity.ExecutablePath -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or -not $fdIdentity.CommandLine.Contains('-profile='+$fdProfileName)){throw 'Refusing to stop a process with changed identity'}
                Stop-Process -Id $fdProcess.Id
            }
            $fdProcess.WaitForExit(5000)|Out-Null
        }
    }
    if($fdLog){
        $fdText=Get-Content -LiteralPath $fdLog -Raw
        if($fdText -match '\[FD-SHELL\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){$fdPass=$false}
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))
    }
    if($fdPass -and $NativeMenus -and $Stage -eq 'write'){
        New-Item -ItemType Directory -Path $fdRecords|Out-Null
        Get-ChildItem -LiteralPath (Join-Path $fdProfile 'save_data/Local.FDRoguelike') -File|Where-Object {$_.Name -like 'fd_profile_v1*.json' -or $_.Name -eq 'fd_native_expected.json'}|ForEach-Object {Copy-Item -LiteralPath $_.FullName -Destination $fdRecords}
    }
    foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2\screenshots') -Filter ('fd_solo_shell_'+$Label+'-*.jpg') -File -ErrorAction SilentlyContinue){
        Copy-Item -LiteralPath $fdImage.FullName -Destination (Join-Path $fdReport $fdImage.Name)
        Remove-Item -LiteralPath $fdImage.FullName
    }
    if(Test-Path -LiteralPath $fdProfile){
        $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
        if(-not $fdResolved.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
        for($fdAttempt=0;$fdAttempt -lt 5;$fdAttempt++){
            try {Remove-Item -LiteralPath $fdResolved -Recurse -Force;break}
            catch {if($fdAttempt -eq 4){throw};Start-Sleep -Milliseconds 400}
        }
    }
    $fdViewport=[regex]::Match($fdText,'\[FD-SHELL\] VIEWPORT (\d+)x(\d+)')
    if(-not $fdPass){
        $fdFailure=if(-not $fdLog){'No Northstar startup log was produced; the native UI fixture did not run.'}
        elseif($fdText -match '\[FD-SHELL\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){'Native UI check or script failed; inspect the retained log.'}
        else{'Native UI fixture did not reach its completion marker before exit or timeout.'}
    }
    @{label=$Label;scenario='shell';pass=$fdPass;failure=$fdFailure;width=$Width;height=$Height;actualWidth=if($fdViewport.Success){[int]$fdViewport.Groups[1].Value}else{$null};actualHeight=if($fdViewport.Success){[int]$fdViewport.Groups[2].Value}else{$null};profileRemoved=(-not(Test-Path -LiteralPath $fdProfile));pid=if($fdProcess){$fdProcess.Id}else{$null}}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n"|Where-Object {$_ -match '\[FD-SHELL\]|COMPILE ERROR|SCRIPT ERROR' -and $_ -notmatch '\] flush'}
if(-not $fdPass){throw $fdFailure}
