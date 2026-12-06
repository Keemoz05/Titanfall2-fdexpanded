param(
    [Parameter(Mandatory=$true)][string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateSet('fd_easy','fd_normal','fd_hard','fd_master','fd_insane')][string]$Playlist='fd_easy',
    [ValidateRange(37017,37029)][int]$Port=37018,
    [ValidatePattern('^mp_[a-z0-9_]+$')][string]$Map='mp_homestead',
    [switch]$Listen,
    [switch]$Storage,
    [switch]$Progression,
    [switch]$NextOnly,
    [switch]$AugmentRevision,
    [switch]$DashReserve,
    [switch]$PilotControls,
    [switch]$TitanSelection,
    [switch]$TitanSelectionAll,
    [switch]$SlipstreamProbe,
    [switch]$SlipstreamBaseline,
    [switch]$LoadoutProbe,
    [switch]$PilotMenuFix,
    [switch]$BuffHUD,
    [switch]$CheckpointProbe,
    [switch]$CombatNotes,
    [ValidateSet('','aftershock','mobility','assets','weapon-assets','movement-assets','reserve-assets','reserve-values')][string]$CompileProbe='',
    [ValidateSet('','write','read')][string]$ProfileRoundTrip='',
    [string]$ProfileRecords=''
)
$ErrorActionPreference='Stop'
if($AugmentRevision -and (-not $Listen -or -not $NextOnly)){throw 'Augment revision requires Listen and NextOnly'}
if($CombatNotes -and (-not $Listen -or -not $NextOnly)){throw 'Combat notes fixture requires Listen and NextOnly'}
if($DashReserve -and (-not $Listen -or -not $NextOnly)){throw 'Dash Reserve fixture requires Listen and NextOnly'}
if($PilotControls -and (-not $Listen -or -not $NextOnly)){throw 'Pilot control fixture requires Listen and NextOnly'}
if($TitanSelection -and (-not $Listen -or -not $NextOnly -or $Progression -or $DashReserve -or $PilotControls -or $SlipstreamProbe -or $LoadoutProbe -or $BuffHUD -or $CheckpointProbe)){throw 'Titan selection requires Listen and NextOnly without other optional fixtures'}
if($TitanSelectionAll -and -not $TitanSelection){throw 'TitanSelectionAll requires TitanSelection'}
if(($SlipstreamProbe -or $LoadoutProbe) -and (-not $Listen -or -not $NextOnly -or $DashReserve -or $PilotControls -or $Progression -or $CheckpointProbe)){throw 'Movement/loadout probes require Listen and NextOnly without the other optional fixtures'}
if($SlipstreamBaseline -and -not $SlipstreamProbe){throw 'Baseline requires the movement probe'}
if($PilotMenuFix -and -not $LoadoutProbe){throw 'Pilot menu fix checks require the loadout probe'}
if($BuffHUD -and (-not $Listen -or -not $NextOnly -or $LoadoutProbe -or $SlipstreamProbe -or $DashReserve -or $PilotControls)){throw 'Buff HUD checks require Listen and NextOnly without the other probes'}
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdProfileName='.fd-preparation\testing\fd-shared-upgrades\'+$Label
$fdProfile=Join-Path $fdRoot $fdProfileName
$fdTestRoot=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation\testing'))
if(-not [IO.Path]::GetFullPath($fdProfile).StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test profile escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw 'Test port occupied'}
$fdReport=Join-Path $fdRoot '.fd-preparation\test-results\fd-shared-upgrades-2026-10-12'
if($CombatNotes){$fdReport=Join-Path $fdRoot '.fd-preparation\test-results\fd-combat-notes-2026-10-16'}
New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force | Out-Null
if($ProfileRoundTrip){
    if(-not $Listen -or -not $Progression){throw 'Profile round trip requires Listen and Progression'}
    $fdRecordsPath=[IO.Path]::GetFullPath((Join-Path $fdRoot $ProfileRecords))
    if(-not $ProfileRecords -or -not $fdRecordsPath.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Profile records must stay in the testing directory'}
    if($ProfileRoundTrip -eq 'read'){
        $fdSaveFolder=Join-Path $fdProfile 'save_data\Local.FDRoguelike'
        New-Item -ItemType Directory -Path $fdSaveFolder -Force | Out-Null
        $fdSeedRecords=@(Get-ChildItem -LiteralPath $fdRecordsPath -Filter 'fd_profile_v1*.json' -File)
        if($fdSeedRecords.Count -lt 2){throw 'Profile round trip seed records are missing'}
        foreach($fdRecord in $fdSeedRecords){Copy-Item -LiteralPath $fdRecord.FullName -Destination $fdSaveFolder}
    }elseif(Test-Path -LiteralPath $fdRecordsPath){throw 'Choose a fresh profile records path'}
}
Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD\Northstar.dll') -Destination (Join-Path $fdProfile 'Northstar.dll')
if($LoadoutProbe){
    $fdSeed=Join-Path $fdRoot 'R2NorthstarSoloFD\save_data\Local.FDRoguelike'
    $fdSeedDestination=Join-Path $fdProfile 'save_data\Local.FDRoguelike'
    New-Item -ItemType Directory -Path $fdSeedDestination -Force|Out-Null
    foreach($fdRecord in Get-ChildItem -LiteralPath $fdSeed -Filter 'fd_profile_v1*.json' -File){Copy-Item -LiteralPath $fdRecord.FullName -Destination $fdSeedDestination}
}
foreach($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDBetterKits','Local.FDRoguelike','Local.FDSolo','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4','Raintrap341.EntityStatus')){
    Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD\mods\'+$fdName)) -Destination (Join-Path $fdProfile 'mods') -Recurse
}
$fdMod=Join-Path $fdProfile 'mods\Local.FDRoguelike'
if($SlipstreamBaseline){
    $fdMobilityPath=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_mobility.nut'
    $fdProbeText=Get-Content -LiteralPath $fdMobilityPath -Raw
    $fdOldBoost='StatusEffect_AddEndless( soul, eStatusEffect.speed_boost, 0.25 )'
    if(-not $fdProbeText.Contains($fdOldBoost)){throw 'Comparison boost source is missing'}
    $fdProbeText=$fdProbeText.Replace($fdOldBoost,'StatusEffect_AddEndless( soul, eStatusEffect.speed_boost, 0.1 )')
    [IO.File]::WriteAllText($fdMobilityPath,$fdProbeText,[Text.UTF8Encoding]::new($false))
}
if($CompileProbe -in @('assets','weapon-assets','movement-assets','reserve-assets','reserve-values')){
    $fdExtensions=if($CompileProbe -eq 'weapon-assets'){@('.txt')}elseif($CompileProbe -in @('movement-assets','reserve-assets','reserve-values')){@('.set')}else{@('.set','.txt')}
    foreach($fdAsset in Get-ChildItem -LiteralPath (Join-Path $fdMod 'mod\scripts') -Recurse -File | Where-Object {$_.Extension -in $fdExtensions}){
        $fdProbe=Get-Content -LiteralPath $fdAsset.FullName -Raw
        if($CompileProbe -eq 'reserve-assets'){$fdProbe=[regex]::Replace($fdProbe,'fdrl_reserve_\d+\s*\{[^{}]*\}',"`n")}
        elseif($CompileProbe -eq 'reserve-values'){$fdProbe=[regex]::Replace($fdProbe,'(fdrl_reserve_\d+\s*\{)[^{}]*(\})','$1$2')}
        else{$fdProbe=[regex]::Replace($fdProbe,'\n// FD (added movement|strafe) BEGIN.*?// FD (added movement|strafe) END\n',"`n",[Text.RegularExpressions.RegexOptions]::Singleline)}
        [IO.File]::WriteAllText($fdAsset.FullName,$fdProbe,[Text.UTF8Encoding]::new($false))
    }
}elseif($CompileProbe){
    $fdProbePath=Join-Path $fdMod ('mod\scripts\vscripts\'+$(if($CompileProbe -eq 'aftershock'){'fd_rl_cores.nut'}else{'fd_rl_mobility.nut'}))
    $fdProbe=Get-Content -LiteralPath $fdProbePath -Raw
    $fdNames=if($CompileProbe -eq 'aftershock'){@('FDRL_Aftershock')}else{@('FDRL_DashSettings')}
    foreach($fdName in $fdNames){
        $fdMatch=[regex]::Match($fdProbe,'(?m)^\w+ function '+$fdName+'\([^\r\n]*\)\s*\{')
        if(-not $fdMatch.Success){throw 'Probe function missing'}
        $fdBegin=$fdMatch.Index+$fdMatch.Length
        $fdDepth=1; $fdEnd=$fdBegin
        while($fdDepth -gt 0){if($fdProbe[$fdEnd] -eq '{'){$fdDepth++};if($fdProbe[$fdEnd] -eq '}'){$fdDepth--};$fdEnd++}
        $fdReplacement=if($fdName -eq 'FDRL_DashSettings'){'return {mod="fdrl_dash_0_0_0",powerRatio=1.0}'}else{''}
        $fdProbe=$fdProbe.Substring(0,$fdBegin)+$fdReplacement+$fdProbe.Substring($fdEnd-1)
    }
    [IO.File]::WriteAllText($fdProbePath,$fdProbe,[Text.UTF8Encoding]::new($false))
}
Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_shared_upgrade_verify.nut') -Destination (Join-Path $fdMod 'mod\scripts\vscripts\fd_shared_upgrade_verify.nut')
$fdMeta=Get-Content -LiteralPath (Join-Path $fdMod 'mod.json') -Raw | ConvertFrom-Json
if($Storage){
    if($Listen){throw 'Storage transaction fixture uses a dedicated fresh profile'}
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_storage_verify.nut') -Destination (Join-Path $fdMod 'mod\scripts\vscripts\fd_storage_verify.nut')
    $fdMeta.Scripts+=@{Path='fd_storage_verify.nut';RunOn='SERVER && MP'}
    $fdFixturePath=Join-Path $fdMod 'mod\scripts\vscripts\fd_shared_upgrade_verify.nut'
    [IO.File]::WriteAllText($fdFixturePath,(Get-Content -LiteralPath $fdFixturePath -Raw).Replace('FDRL_TestModel()','FDRL_TestStorage(); FDRL_TestModel()'),[Text.UTF8Encoding]::new($false))
}
if($Listen){
    if($Progression -or $NextOnly){
        $fdProfileScript=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_profile.nut'
        [IO.File]::WriteAllText($fdProfileScript,(Get-Content -LiteralPath $fdProfileScript -Raw)+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_profile_player_verify.nut') -Raw),[Text.UTF8Encoding]::new($false))
        if($Progression){($fdMeta.ConVars|Where-Object Name -eq 'fd_rl_local_progression').DefaultValue='1'}
        $fdMeta.ConVars+=@{Name='fd_profile_verify_stage';DefaultValue=$ProfileRoundTrip}
    }
    foreach($fdFixture in @('fd_shared_listen_verify.nut','fd_shared_ui_launch.nut','fd_shared_announcement_launch.nut')){
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot ('../fixtures/'+$fdFixture)) -Destination (Join-Path $fdMod ('mod\scripts\vscripts\'+$fdFixture))
    }
    $fdMeta.Scripts+=@{Path='fd_shared_listen_verify.nut';RunOn='SERVER && MP';ServerCallback=@{After='FDSharedListen_Init'}}
    $fdMeta.Scripts+=@{Path='fd_shared_ui_launch.nut';RunOn='UI';UICallback=@{After='FDSharedUI_Init'}}
    $fdMeta.Scripts+=@{Path='fd_shared_announcement_launch.nut';RunOn='CLIENT && MP';ClientCallback=@{After='FDSharedAnnouncement_Init'}}
    if($NextOnly){$fdMeta.Scripts=@($fdMeta.Scripts|Where-Object Path -ne 'fd_shared_announcement_launch.nut')}
    $fdQueuePath=Join-Path $fdProfile 'mods\Northstar.Custom\mod\scripts\vscripts\sh_message_utils.gnut'
    $fdQueueText="#if CLIENT`nglobal function FDSharedAnnouncementTest`n#endif`n"+(Get-Content -LiteralPath $fdQueuePath -Raw)+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_shared_announcement_verify.nut') -Raw)
    [IO.File]::WriteAllText($fdQueuePath,$fdQueueText,[Text.UTF8Encoding]::new($false))
    $fdMeta.ConVars+=@{Name='fd_shared_verify_playlist';DefaultValue=$Playlist}
    $fdMeta.ConVars+=@{Name='fd_shared_player_done';DefaultValue='0'}
    $fdServerPath=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_server.nut'
    $fdServerText=(Get-Content -LiteralPath $fdServerPath -Raw).Replace('untyped',"untyped`nglobal function FDRL_VerifySharedPlayer")+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_shared_player_model.nut') -Raw).Replace('global function FDRL_VerifySharedPlayer','')+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_next_augments_player.nut') -Raw)
    if($Progression){$fdServerText=[regex]::Replace($fdServerText,'(void function FDRL_VerifySharedPlayer\( entity player \)\s*\{)','$1'+"`n"+'    FDRL_VerifyProfilePlayer(player)')}
    if($NextOnly){
        $fdServerText=(Get-Content -LiteralPath $fdServerPath -Raw).Replace('untyped',"untyped`nglobal function FDRL_VerifySharedPlayer")+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_next_augments_player.nut') -Raw)+@'

void function FDRL_VerifySharedPlayer(entity player)
{
    if(GetConVarBool("fd_rl_local_progression")) FDRL_VerifyProfilePlayer(player)
    TitanLoadoutDef kit=GetBaseTitanByClassNoPersist("tone")
    array<entity> points=GetEntArrayByClass_Expensive("info_spawnpoint_titan")
    entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,points[0].GetOrigin(),<0,0,0>)
    DispatchSpawn(npc)
    PilotBecomesTitan(player,npc)
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    FDRL_VerifyNextAugments(player)
    SetConVarInt("fd_shared_player_done",1)
}
'@
    }
    if($AugmentRevision){
        $fdServerText=$fdServerText.Replace('    if(GetConVarBool("fd_rl_local_progression")) FDRL_VerifyProfilePlayer(player)','')
    }
    if($TitanSelection){
        $fdServerText=$fdServerText.Replace('    if(GetConVarBool("fd_rl_local_progression")) FDRL_VerifyProfilePlayer(player)','')
        $fdServerText=$fdServerText.Replace('TitanLoadoutDef kit=GetBaseTitanByClassNoPersist("tone")','TitanLoadoutDef kit=clone GetBaseTitanByClassNoPersist("ronin")')
        $fdServerText=$fdServerText.Replace('    FDRL_VerifyNextAugments(player)','    waitthread FDTitanSelection_Verify(player)')+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_titan_selection_player_verify.nut') -Raw)
        if($TitanSelectionAll){$fdServerText=$fdServerText.Replace('    waitthread FDTitanSelection_Verify(player)','    waitthread FDTitanSelection_VerifyAll(player)')}
        $fdLoadoutPath=Join-Path $fdProfile 'mods\Northstar.CustomServers\mod\scripts\vscripts\_loadouts_mp.gnut'
        $fdLoadoutExtra=@'

void function FDTitanSelection_Request(entity player, int index)
{
    ClientCommandCallback_RequestTitanLoadout(player,[string(index)])
    FDTitanSelection_Close(player)
}
void function FDTitanSelection_Close(entity player)
{
    SetPlayerLoadoutDirty(player)
    ClientCommandCallback_LoadoutMenuClosed(player,["1"])
}
'@
        [IO.File]::WriteAllText($fdLoadoutPath,(Get-Content -LiteralPath $fdLoadoutPath -Raw).Replace('untyped',"untyped`nglobal function FDTitanSelection_Request`nglobal function FDTitanSelection_Close")+$fdLoadoutExtra,[Text.UTF8Encoding]::new($false))
        $fdMeleePath=Join-Path $fdProfile 'mods\Northstar.Custom\mod\scripts\vscripts\melee\_melee_synced_titan.gnut'
        $fdMeleeExtra=@'

bool function FDTitanSelection_Execute(entity player, entity target)
{
    SyncedMelee action
    return MeleeThread_TitanVsTitan(action,player,target)
}
'@
        [IO.File]::WriteAllText($fdMeleePath,(Get-Content -LiteralPath $fdMeleePath -Raw).Replace('untyped',"untyped`nglobal function FDTitanSelection_Execute")+$fdMeleeExtra,[Text.UTF8Encoding]::new($false))
    }
    if($DashReserve){
        $fdLifelinesPath=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_lifelines.nut'
        [IO.File]::WriteAllText($fdLifelinesPath,(Get-Content -LiteralPath $fdLifelinesPath -Raw).Replace('global function FDRL_LifelinesInit',"global function FDRL_LifelinesDeath`nglobal function FDRL_LifelinesInit"),[Text.UTF8Encoding]::new($false))
        $fdServerText=$fdServerText.Replace('TitanLoadoutDef kit=GetBaseTitanByClassNoPersist("tone")','TitanLoadoutDef kit=FDFW_DefaultLoadout("#DEFAULT_TITAN_6").loadout'+"`n"+'    kit.passive1="pas_mobility_dash_capacity"')
        $fdServerText=$fdServerText.Replace('    FDRL_VerifyNextAugments(player)','    FDRL_VerifyDashReserve(player)')+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_dash_reserve_verify.nut') -Raw)
    }
    if($PilotControls){
        $fdMeta.ConVars+=@{Name='fd_controls_stage';DefaultValue='0'}
        $fdClientPath=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_client.nut'
        $fdClientText=(Get-Content -LiteralPath $fdClientPath -Raw).Replace('    thread FDRL_ApplyControls()',"    thread FDControls_Verify()`n    thread FDRL_ApplyControls()")
        $fdClientText=$fdClientText.Replace('player.ClientCommand( "fd_ability " + assigned )','FDControls_AbilityCommand( player, "fd_ability " + assigned )').Replace('player.ClientCommand( "fd_ability " + file.heldKeys[slot] + " up" )','FDControls_AbilityCommand( player, "fd_ability " + file.heldKeys[slot] + " up" )')
        $fdClientText+="`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_pilot_controls_verify.nut') -Raw)
        [IO.File]::WriteAllText($fdClientPath,$fdClientText,[Text.UTF8Encoding]::new($false))
        $fdServerText=$fdServerText.Replace('    TitanLoadoutDef kit=',@'
    player.SetPersistentVar("pilotLoadouts[0].secondary","mp_weapon_mgl")
    SetActivePilotLoadoutIndex(player,0)
    SetActivePilotLoadout(player)
    GivePilotLoadout(player,GetActivePilotLoadout(player))
    array<entity> pilotGuns=player.GetMainWeapons()
    foreach(entity gun in pilotGuns) gun.SetWeaponPrimaryClipCount(1)
    FDRL_NativeCarrier(player,"mp_weapon_fdrl_grenade_sonar")
    wait 0.1
    FDRL_StopCarriers(player)
    foreach(entity gun in pilotGuns) FDRL_Check(IsValid(gun) && player.GetMainWeapons().contains(gun) && gun.GetWeaponPrimaryClipCount()==1,"Pilot carrier returns exact guns and spent ammo")
    SetConVarInt("fd_controls_stage",1)
    float controlsDeadline=Time()+24.0
    while(GetConVarInt("fd_controls_stage")!=2 && Time()<controlsDeadline) WaitFrame()
    FDRL_Check(GetConVarInt("fd_controls_stage")==2,"Pilot controls completed")
    TitanLoadoutDef kit=
'@)
        $fdServerText=$fdServerText.Replace('    SetConVarInt("fd_shared_player_done",1)',@'
    SetConVarInt("fd_controls_stage",3)
    float titanControlsDeadline=Time()+10.0
    while(GetConVarInt("fd_controls_stage")!=4 && Time()<titanControlsDeadline) WaitFrame()
    FDRL_Check(GetConVarInt("fd_controls_stage")==4,"Titan number/Shift release routing completed")
    SetConVarInt("fd_shared_player_done",1)
'@)
    }
    if($SlipstreamProbe -or $LoadoutProbe){
        $fdServerText=$fdServerText.Replace('    if(GetConVarBool("fd_rl_local_progression")) FDRL_VerifyProfilePlayer(player)','')
        $fdMeta.ConVars+=@{Name='fd_probe_stage';DefaultValue=$(if($LoadoutProbe -and -not $SlipstreamProbe){'5'}else{'0'})},@{Name='fd_probe_sprint_factor';DefaultValue=$(if($SlipstreamBaseline){'1.2'}else{'1.5'})},@{Name='fd_probe_pilot_fix';DefaultValue=$(if($PilotMenuFix){'1'}else{'0'})}
        if($LoadoutProbe -and -not $SlipstreamProbe){$fdMeta.Scripts=@($fdMeta.Scripts|Where-Object Path -ne 'fd_shared_listen_verify.nut')}
        $fdProbe=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_movement_loadout_probe.nut') -Raw
        $fdClientPath=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_client.nut'
        [IO.File]::WriteAllText($fdClientPath,(Get-Content -LiteralPath $fdClientPath -Raw).Replace('    thread FDRL_ApplyControls()',"    FDProbe_ClientInit()`n    thread FDRL_ApplyControls()")+"`n"+$fdProbe,[Text.UTF8Encoding]::new($false))
        if($SlipstreamProbe){
            # Reward popups must not steal movement input during velocity samples.
            $fdServerText=[regex]::Replace($fdServerText,'(void function FDRL_PushUI\( entity player, var action \)\s*\{)','$1'+"`n    return`n")
            $fdServerText=$fdServerText.Replace('TitanLoadoutDef kit=GetBaseTitanByClassNoPersist("tone")','TitanLoadoutDef kit=FDFW_DefaultLoadout("#DEFAULT_TITAN_6").loadout')
            $fdServerText=$fdServerText.Replace('    FDRL_VerifyNextAugments(player)','    waitthread FDProbe_Movement(player)')+"`n"+$fdProbe
        }else{
            # Loadout tracing needs only the Pilot and the menu connection lifecycle.
            $fdServerText=[regex]::Replace($fdServerText,'    TitanLoadoutDef kit=GetBaseTitanByClassNoPersist\("tone"\).*?    FDRL_VerifyNextAugments\(player\)','    print("[FDRL-REWORK] PLAYER PASS new Mobility probe skipped")',[Text.RegularExpressions.RegexOptions]::Singleline)
        }
        if($LoadoutProbe){$fdServerText=$fdServerText.Replace('    SetConVarInt("fd_shared_player_done",1)',"    SetConVarInt(`"fd_probe_stage`",5)`n    SetConVarInt(`"fd_shared_player_done`",1)")}
    }
    if($BuffHUD){
        $fdAugmentPath=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_augments.nut'
        [IO.File]::WriteAllText($fdAugmentPath,(Get-Content -LiteralPath $fdAugmentPath -Raw).Replace('untyped',"untyped`nglobal function FDRL_GateBreak"),[Text.UTF8Encoding]::new($false))
        $fdMeta.ConVars+=@{Name='fd_buff_stage';DefaultValue='0'},@{Name='fd_buff_label';DefaultValue=$Label}
        $fdBuffPath=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_buffs.nut'
        [IO.File]::WriteAllText($fdBuffPath,(Get-Content -LiteralPath $fdBuffPath -Raw)+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_buff_hud_verify.nut') -Raw),[Text.UTF8Encoding]::new($false))
        $fdClientPath=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_client.nut'
        [IO.File]::WriteAllText($fdClientPath,(Get-Content -LiteralPath $fdClientPath -Raw).Replace('    FDRL_BuffClientInit()',"    FDRL_BuffClientInit()`n    FDRL_BuffTestClientInit()"),[Text.UTF8Encoding]::new($false))
        $fdServerText=[regex]::Replace($fdServerText,'(void function FDRL_PushUI\( entity player, var action \)\s*\{)','$1'+"`n    return`n")
        $fdServerText=$fdServerText.Replace('    TitanLoadoutDef kit=',"    waitthread FDRL_BuffTestPilot(player)`n    TitanLoadoutDef kit=")
        $fdServerText=$fdServerText.Replace('    FDRL_VerifyNextAugments(player)','    waitthread FDRL_BuffTestTitan(player)')
    }
    if($CombatNotes){
        $fdMeta.ConVars+=@{Name='fd_notes_client_stage';DefaultValue='0'},@{Name='fd_notes_label';DefaultValue=$Label}
        $fdNamesPath=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_friendlies.nut'
        $fdNamesText=(Get-Content -LiteralPath $fdNamesPath -Raw).Replace('    AddCallback_OnClientScriptInit( FDRL_FriendlyNamesCreate )',"    FDCombatNotes_ClientInit()`n    AddCallback_OnClientScriptInit( FDRL_FriendlyNamesCreate )")
        $fdNamesText+="`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_combat_notes_client_verify.nut') -Raw)
        [IO.File]::WriteAllText($fdNamesPath,$fdNamesText,[Text.UTF8Encoding]::new($false))
        $fdServerText=$fdServerText.Replace('    if(GetConVarBool("fd_rl_local_progression")) FDRL_VerifyProfilePlayer(player)','')
        $fdServerText=$fdServerText.Replace('    TitanLoadoutDef kit=',"    waitthread FDCombatNotes_Names(player)`n    waitthread FDCombatNotes_Pilot(player)`n    TitanLoadoutDef kit=")
        $fdServerText=$fdServerText.Replace('    FDRL_VerifyNextAugments(player)','    waitthread FDCombatNotes_Titan(player)')
        $fdServerText+="`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_combat_notes_verify.nut') -Raw)
        $fdServerText=[regex]::Replace($fdServerText,'(void function FDRL_PushUI\( entity player, var action \)\s*\{)','$1'+"`n    return`n")
    }
    [IO.File]::WriteAllText($fdServerPath,$fdServerText,[Text.UTF8Encoding]::new($false))
    if($CheckpointProbe){
        if(-not $NextOnly){throw 'Checkpoint probe currently requires NextOnly'}
        if($Progression){$fdServerText=$fdServerText.Replace('FDRL_VerifyNextAugments(player)','FDRL_VerifyAegisThresholds(player); FDRL_VerifyNextAugments(player)')}
        $fdServerText=$fdServerText.Replace('FDRL_VerifyNextAugments(player)',"FDRL_VerifyCheckpointPlayer(player)`n    FDRL_VerifyNextAugments(player)")
        $fdServerText=$fdServerText.Replace('SetConVarInt("fd_shared_player_done",1)',"FDRL_VerifyCheckpointPilotEffects(player)`n    SetConVarInt(""fd_shared_player_done"",1)")
        $fdServerText+="`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_checkpoint_player_verify.nut') -Raw)
        [IO.File]::WriteAllText($fdServerPath,$fdServerText,[Text.UTF8Encoding]::new($false))
    }
    $fdMenuPath=Join-Path $fdMod 'mod\scripts\vscripts\ui\fd_rl_menu.nut'
    $fdMenuText=(Get-Content -LiteralPath $fdMenuPath -Raw).Replace('untyped',"untyped`nglobal function FDRL_TestNativeMenus")+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_reward_menu_verify.nut') -Raw).Replace('global function FDRL_TestNativeMenus','')
    [IO.File]::WriteAllText($fdMenuPath,$fdMenuText,[Text.UTF8Encoding]::new($false))
    $fdLaunchPath=Join-Path $fdMod 'mod\scripts\vscripts\fd_shared_ui_launch.nut'
    $fdLaunchText=(Get-Content -LiteralPath $fdLaunchPath -Raw).Replace('37018',[string]$Port).Replace('mp_homestead',$Map)
    if($LoadoutProbe){
        $fdLaunchText=$fdLaunchText.Replace('    FDSolo_Open( null )',"    FDProbe_LogMenu(`"frontend-before-start`")`n    FDSolo_Open( null )")
        $fdLaunchText=$fdLaunchText.Replace('    wait 5.0',"    thread FDProbe_MenuLifecycle()`n    wait 5.0")
        $fdLaunchText+="`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_movement_loadout_probe.nut') -Raw)
    }
    if($SlipstreamProbe -or $LoadoutProbe -or $BuffHUD -or $TitanSelection -or $CombatNotes -or $AugmentRevision){
        # Keep natural profile imports independent of the unrelated reward UI fixture.
        $fdLaunchText=$fdLaunchText.Substring(0,$fdLaunchText.IndexOf('    wait 5.0'))+"    print(`"[FDRL-REWORK] UI PASS probe launch`")`n}`n"
        if($LoadoutProbe){$fdLaunchText+="`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_movement_loadout_probe.nut') -Raw)}
    }
    if($ProfileRoundTrip -eq 'read'){
        $fdLaunchText=$fdLaunchText.Replace('wait 2.0',"wait 2.0`n    waitthread FDRL_ProfileVerifyLobby()")
        # The full reward/menu fixture was tested separately. Keep this restart
        # check independent of native first-wave selection and restored kit edits.
        $fdLaunchText=$fdLaunchText.Replace('wait 5.0',"print(""[FDRL-REWORK] UI PASS profile frontend"")`n    return`n    wait 5.0")
    }
    [IO.File]::WriteAllText($fdLaunchPath,$fdLaunchText,[Text.UTF8Encoding]::new($false))
}else{
    $fdMeta.Scripts+=@{Path='fd_shared_upgrade_verify.nut';RunOn='SERVER && MP';ServerCallback=@{After='FDSharedVerify_Init'}}
}
[IO.File]::WriteAllText((Join-Path $fdMod 'mod.json'),($fdMeta|ConvertTo-Json -Depth 10),[Text.UTF8Encoding]::new($false))
$fdProcess=$null
$fdStarted=Get-Date
$fdText=''
$fdLog=$null
try{
    $fdArgs=@('-dedicated','-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+sv_hibernate_when_empty','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0','+setplaylist',$Playlist,'+mp_gamemode','fd','+map',$Map)
    if($Listen){$fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w','1280','-h','900','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port")}
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds($(if($TitanSelectionAll){600}elseif($Listen){230}else{65}))
    do{
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' | Where-Object {$_.CreationTime -ge $fdStarted.AddSeconds(-1)} | Sort-Object CreationTime | Select-Object -First 1
            if($fdCandidate){
                $fdLog=$fdCandidate.FullName
                $fdText=Get-Content -LiteralPath $fdLog -Raw
                if($fdText -match '\[FDRL-REWORK\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError'){break}
                if($LoadoutProbe -and -not $SlipstreamProbe -and $fdText -match '\[FD-PROBE\] PASS menu lifecycle'){break}
                if($fdText -match '\[FDRL-REWORK\] FINISHED' -and (-not $Listen -or ($fdText -match '\[FDRL-REWORK\] UI PASS' -and ($NextOnly -or $fdText -match '\[FDRL-REWORK\] QUEUE PASS'))) -and (-not $LoadoutProbe -or $fdText -match '\[FD-PROBE\] PASS menu lifecycle')){break}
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
    if($fdLog){$fdText=Get-Content -LiteralPath $fdLog -Raw;Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))}
    if($CombatNotes){
        foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2\screenshots') -Filter ('fd_combat_notes_'+$Label+'*.jpg') -File -ErrorAction SilentlyContinue){
            Move-Item -LiteralPath $fdImage.FullName -Destination (Join-Path $fdReport $fdImage.Name)
        }
    }
    $fdCompletion=if($LoadoutProbe -and -not $SlipstreamProbe){'\[FD-PROBE\] PASS menu lifecycle'}else{'\[FDRL-REWORK\] FINISHED'}
    $fdPass=$fdText -match $fdCompletion -and $fdText -notmatch '\[FDRL-REWORK\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'
    if($Listen){
        $fdPass=$fdPass -and $fdText -match '\[FDRL-REWORK\] UI PASS'
        if($DashReserve){$fdPass=$fdPass -and $fdText -match '\[FDRL-REWORK\] PLAYER PASS Dash Reserve'}
        elseif($SlipstreamProbe){$fdPass=$fdPass -and $fdText -match '\[FD-PROBE\] PASS movement'}
        elseif($BuffHUD){$fdPass=$fdPass -and $fdText -match '\[FDRL-BUFF-TEST\] PASS'}
        elseif($TitanSelectionAll){$fdPass=$fdPass -and $fdText -match '\[FDRL-REWORK\] PLAYER PASS queued Titan matrix 162 cases, nine finishers and nine actual replacement drops'}
        elseif($TitanSelection){$fdPass=$fdPass -and $fdText -match '\[FDRL-REWORK\] PLAYER PASS queued Titan selection'}
        elseif($CombatNotes){$fdPass=$fdPass -and $fdText -match '\[FD-COMBAT-NOTES\] PASS Titan' -and $fdText -match '\[FD-COMBAT-NOTES\] PASS Pilot' -and $fdText -match '\[FD-COMBAT-NOTES\] PASS Client'}
        elseif($NextOnly -and -not $LoadoutProbe){$fdPass=$fdPass -and $fdText -match '\[FDRL-REWORK\] PLAYER PASS new Mobility'}
        elseif($LoadoutProbe){} # UI-only diagnostic; completion does not mean the bug is fixed.
        else{$fdPass=$fdPass -and $fdText -match '\[FDRL-REWORK\] QUEUE PASS' -and $fdText -match '\[FDRL-REWORK\] PLAYER PASS retry cash' -and $fdText -match '\[FDRL-REWORK\] PLAYER PASS native Monarch paid/Encore'}
    }
    if($Progression){$fdPass=$fdPass -and $fdText -match '\[FDRL-PROFILE\] PASS (first boot|restart)'}
    if($ProfileRoundTrip -eq 'read'){$fdPass=$fdPass -and $fdText -match '\[FDRL-PROFILE\] UI PASS restored menus'}
    if($CheckpointProbe){$fdPass=$fdPass -and $fdText -match '\[FDRL-CHECKPOINT\] PASS native JSON' -and $fdText -match '\[FDRL-CHECKPOINT\] EFFECTS PASS'}
    if($CheckpointProbe -and $Progression){$fdPass=$fdPass -and $fdText -match '\[FDRL-PROFILE\] PASS nine independent rank thresholds'}
    if($Storage){$fdPass=$fdPass -and $fdText -match '\[FDRL-STORAGE\] PASS native writes'}
    if($PilotControls){$fdPass=$fdPass -and $fdText -match '\[FD-CONTROLS\] PASS Pilot' -and $fdText -match '\[FD-CONTROLS\] PASS Titan' -and $fdText -notmatch '\[FD-CONTROLS\] FAIL'}
    if($LoadoutProbe){$fdPass=$fdPass -and $fdText -match '\[FD-PROBE\] PASS menu lifecycle'}
    if($SlipstreamProbe -or $LoadoutProbe){$fdPass=$fdPass -and $fdText -notmatch '\[FD-PROBE\] FAIL'}
    $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
    if(-not $fdResolved.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
    if($ProfileRoundTrip -eq 'write' -and $fdPass){
        New-Item -ItemType Directory -Path $fdRecordsPath | Out-Null
        foreach($fdRecord in Get-ChildItem -LiteralPath (Join-Path $fdResolved 'save_data\Local.FDRoguelike') -Filter 'fd_profile_v1*.json' -File){Copy-Item -LiteralPath $fdRecord.FullName -Destination $fdRecordsPath}
    }
    Remove-Item -LiteralPath $fdResolved -Recurse -Force
    @{label=$Label;playlist=$Playlist;pass=$fdPass;listen=[bool]$Listen;storage=[bool]$Storage;progression=[bool]$Progression;nextOnly=[bool]$NextOnly;dashReserve=[bool]$DashReserve;pilotControls=[bool]$PilotControls;slipstreamProbe=[bool]$SlipstreamProbe;slipstreamBaseline=[bool]$SlipstreamBaseline;loadoutProbe=[bool]$LoadoutProbe;pilotMenuFix=[bool]$PilotMenuFix;buffHUD=[bool]$BuffHUD;checkpointProbe=[bool]$CheckpointProbe;combatNotes=[bool]$CombatNotes;profileRoundTrip=$ProfileRoundTrip;compileProbe=$CompileProbe;pid=if($fdProcess){$fdProcess.Id}else{$null};profileRemoved=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n" | Where-Object {$_ -match 'FDRL-REWORK|COMPILE ERROR|SCRIPT ERROR|ERROR:|FAIL' -and $_ -notmatch 'log flush'} | Select-Object -Last 35
if(-not $fdPass){throw 'Native shared-upgrade checks failed; see retained result log'}
