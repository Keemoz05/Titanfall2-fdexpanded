param(
    [string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37028,
    [ValidateSet('infantry','infantry-weapons','infantry-defense','titan-core','ronin-combat','command-kits','friendly-nuke','titan-ledge','shield-breaker')][string]$Mode='infantry',
    [ValidateSet('mp_homestead','mp_rise')][string]$Map='mp_homestead',
    [ValidateSet('ion','scorch','northstar','ronin','tone','legion','vanguard')][string[]]$Types=@('ion','scorch','northstar','ronin','tone','legion','vanguard')
)
$ErrorActionPreference='Stop'
if(-not $GameRoot){$GameRoot=Join-Path $PSScriptRoot '../..'}
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTesting=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation/testing'))
$fdProfileName='.fd-preparation\testing\fd-army\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
$fdReport=Join-Path $fdRoot '.fd-preparation/test-results/fd-army-2026-11-02'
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
    $fdMod=Join-Path $fdProfile 'mods/Local.FDRoguelike'
    if($Mode -in @('infantry','infantry-weapons','infantry-defense','titan-ledge')){
        $fdGameMode=Join-Path $fdProfile 'mods/Northstar.Custom/mod/scripts/vscripts/gamemodes/_gamemode_fd.nut'
        $fdModeSource=[IO.File]::ReadAllText($fdGameMode)
        [IO.File]::WriteAllText($fdGameMode,$fdModeSource.Replace('untyped',"untyped`nglobal function FD_createHarvester"),[Text.UTF8Encoding]::new($false))
    }
    if($Mode -eq 'titan-ledge'){
        $fdTitans=Join-Path $fdProfile 'mods/Local.FDNativeTitans/mod/scripts/vscripts/fd_native_titans.nut'
        $fdSource=[IO.File]::ReadAllText($fdTitans)
        $fdProbe=@'

vector function FDTitanTeam_VerifyHop(entity titan)
{
    vector mins = titan.GetBoundingMins()
    vector maxs = titan.GetBoundingMaxs()
    foreach (entity spawn in GetEntArrayByClass_Expensive("info_spawnpoint_titan"))
    {
        for (int x = -512; x <= 512; x += 256)
        for (int y = -512; y <= 512; y += 256)
        {
            vector search = spawn.GetOrigin() + <float(x),float(y),0>
            vector ornull nav = NavMesh_ClampPointForHullWithExtents(search, HULL_TITAN, <48,48,128>)
            if (nav == null) continue
            expect vector(nav)
            TraceResults ground = TraceHull(nav + <0,0,48>, nav - <0,0,48>, mins, maxs,
                [titan], TRACE_MASK_TITANSOLID, TRACE_COLLISION_GROUP_NONE)
            if (ground.startSolid || ground.fraction >= 1.0 || ground.surfaceNormal.z < 0.7) continue
            vector start = ground.endPos
            for (int yaw = 0; yaw < 360; yaw += 45)
            {
                vector direction = AnglesToForward(<0,float(yaw),0>)
                foreach (float distance in [160.0, 280.0, 400.0])
                {
                    vector edge = start + direction * distance + <0,0,8>
                    vector ornull landing = FDTitanTeam_LedgeLanding(titan, start, edge, true)
                    if (landing == null) continue
                    titan.SetOrigin(start)
                    print("[FD-ARMY] PASS found Titan-sized world ledge at " + start + " toward " + edge)
                    return edge
                }
            }
        }
    }
    throw "No safe ledge fixture found on " + GetMapName()
    unreachable
}

bool function FDTitanTeam_VerifyDescend(entity titan, vector toward)
{
    FDTitanMotion motion
    return FDTitanTeam_TryLedgeHop(titan, motion, toward, false)
}
'@
        [IO.File]::WriteAllText($fdTitans,$fdSource.Replace('untyped',"untyped`nglobal function FDTitanTeam_VerifyHop`nglobal function FDTitanTeam_VerifyDescend")+ $fdProbe,[Text.UTF8Encoding]::new($false))
    }
    if($Mode -eq 'infantry-defense'){
        $fdInfantry=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_infantry.nut'
        $fdSource=[IO.File]::ReadAllText($fdInfantry)
        $fdProbe='    return Distance2D(point,home)<=750.0 && FDRL_InfantryClearOfHarvester(point,90.0) &&'
        if(!$fdSource.Contains($fdProbe)){throw 'Defense post probe could not be installed'}
        $fdSource=$fdSource.Replace($fdProbe,('    if("fdTestBlockPosts" in npc.s) return false'+"`n"+$fdProbe))
        [IO.File]::WriteAllText($fdInfantry,$fdSource,[Text.UTF8Encoding]::new($false))
    }
    $fdFixture=if($Mode -eq 'infantry-defense'){'fd_infantry_defense_verify.nut'}elseif($Mode -eq 'titan-core'){'fd_titan_ai_verify.nut'}elseif($Mode -eq 'ronin-combat'){'fd_ronin_combat_verify.nut'}elseif($Mode -in @('command-kits','friendly-nuke')){'fd_command_kits_verify.nut'}elseif($Mode -eq 'titan-ledge'){'fd_titan_ledge_verify.nut'}elseif($Mode -eq 'shield-breaker'){'fd_shield_breaker_verify.nut'}else{'fd_army_verify.nut'}
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot ('../fixtures/'+$fdFixture)) -Destination (Join-Path $fdMod 'mod/scripts/vscripts')
    $fdMetaPath=Join-Path $fdMod 'mod.json'
    $fdMeta=Get-Content -LiteralPath $fdMetaPath -Raw|ConvertFrom-Json
    $fdMeta.Scripts+=@{Path=$fdFixture;RunOn='SERVER && MP';ServerCallback=@{After='FDArmyVerify_Init'}}
    $fdMeta.ConVars+=@{Name='fd_army_types';DefaultValue=($Types -join ',')}
    $fdMeta.ConVars+=@{Name='fd_army_weapons_only';DefaultValue=if($Mode -eq 'infantry-weapons'){'1'}else{'0'}}
    if($Mode -in @('command-kits','friendly-nuke')) {
        $fdMeta.ConVars+=@{Name='fd_army_nuke_only';DefaultValue=if($Mode -eq 'friendly-nuke'){'1'}else{'0'}}
    }
    [IO.File]::WriteAllText($fdMetaPath,($fdMeta|ConvertTo-Json -Depth 8),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-dedicated','-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+sv_hibernate_when_empty','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0','+setplaylist','fd_master','+mp_gamemode','fd','+map',$Map)
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    Write-Output "Started test-owned army combat check PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds($(if($Mode -in @('titan-ledge','shield-breaker','friendly-nuke')){65}else{240}))
    do {
        Start-Sleep -Milliseconds 500
        $fdProcess.Refresh()
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt'|Sort-Object CreationTime -Descending|Select-Object -First 1
            if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
            if($fdText -match '\[FD-ARMY\] PASS finished|\[FD-ARMY\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){break}
        }
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
} finally {
    if($fdProcess){
        $fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            $fdIdentity=Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
            if($null -eq $fdIdentity){
                $fdProcess.Refresh()
                if(-not $fdProcess.HasExited){throw 'Test process identity unavailable; leaving it alone'}
            } else {
                $fdProcess.Refresh()
                if(-not $fdProcess.HasExited){
                    if($fdIdentity.ExecutablePath -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or -not $fdIdentity.CommandLine.Contains('-profile='+$fdProfileName)){throw 'Refusing to stop a process with changed identity'}
                    Stop-Process -Id $fdProcess.Id
                }
            }
            $fdProcess.WaitForExit(5000)|Out-Null
        }
    }
    if($fdLog){
        $fdText=Get-Content -LiteralPath $fdLog -Raw
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))
        $fdPass=$fdText -match '\[FD-ARMY\] PASS finished' -and $fdText -notmatch '\[FD-ARMY\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'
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
        @{label=$Label;pass=$fdPass;profileRemoved=(-not(Test-Path -LiteralPath $fdProfile));pid=if($fdProcess){$fdProcess.Id}else{$null};scope='Native server army state, damage and combat checks; no full-match or player-control claim'}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
    }
}
$fdText -split "`n"|Where-Object {$_ -match '\[FD-ARMY\]|COMPILE ERROR|SCRIPT ERROR'}|Select-Object -Last 14
if(-not $fdPass){throw 'Native army combat check failed. Inspect the retained log.'}
