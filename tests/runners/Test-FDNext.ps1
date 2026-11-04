param(
    [Parameter(Mandatory=$true)][string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37022,
    [ValidateSet("aegis","drone","squad","paused-exit","legion","balance","ability-hud","missile-volley","monarch-missiles","economy","ready-waves","final-wave","evolutions","combat-fixes","shop-rework","upgrade-clicks","normal-start","ion-core","afterburner","augment-revision","laser-jump","friendly-ride")][string]$Mode="aegis",
    [switch]$MonarchMissileBaseline,
    [ValidateRange(1024,2560)][int]$Width=1920,
    [ValidateRange(720,1440)][int]$Height=1080,
    [switch]$DoubleXP,
    [switch]$LegionTransitions,
    [switch]$EvolutionWorldOnly,
    [switch]$EvolutionLegionOnly,
    [switch]$EvolutionToneOnly,
    [switch]$ReworkCombatExit,
    [switch]$UpgradeClickBaseline,
    [switch]$Interactive,
    [string]$PackageZip
)
$ErrorActionPreference='Stop'
if($LegionTransitions -and $Mode -ne 'legion'){throw 'LegionTransitions requires legion mode'}
if($EvolutionWorldOnly -and $Mode -ne 'evolutions'){throw 'EvolutionWorldOnly requires evolutions mode'}
if($EvolutionToneOnly -and ($Mode -ne 'combat-fixes' -or $EvolutionLegionOnly -or $EvolutionWorldOnly)){throw 'EvolutionToneOnly requires combat-fixes without another focus'}
if($EvolutionLegionOnly -and ($Mode -notin @('evolutions','combat-fixes') -or $EvolutionWorldOnly)){throw 'EvolutionLegionOnly requires evolutions/combat-fixes mode without EvolutionWorldOnly'}
if($MonarchMissileBaseline -and $Mode -ne 'monarch-missiles'){throw 'MonarchMissileBaseline requires monarch-missiles mode'}
if($UpgradeClickBaseline -and $Mode -ne 'upgrade-clicks'){throw 'UpgradeClickBaseline requires upgrade-clicks mode'}
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTesting=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation/testing'))
$fdProfileName='.fd-preparation\testing\fd-next\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
if(-not $fdProfile.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Profile escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw 'Test port occupied'}
$fdReport=Join-Path $fdRoot '.fd-preparation/test-results/fd-next-2026-10-18'
$fdProcess=$null;$fdOwnedStart=$null;$fdLog=$null;$fdText='';$fdPass=$false;$fdFailureReason='';$fdStarted=Get-Date
try {
    New-Item -ItemType Directory -Path $fdProfile,$fdReport -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/Northstar.dll') -Destination $fdProfile
    if($PackageZip){
        if($Mode -ne 'normal-start'){throw 'PackageZip currently requires normal-start mode'}
        Expand-Archive -LiteralPath (Resolve-Path -LiteralPath $PackageZip).Path -DestinationPath $fdProfile
    } else {
        New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods') -Force|Out-Null
        foreach($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDRoguelike','Local.FDSolo','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4','Raintrap341.EntityStatus')){
            Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD/mods/'+$fdName)) -Destination (Join-Path $fdProfile 'mods') -Recurse
        }
    }
    $fdMod=Join-Path $fdProfile 'mods/Local.FDRoguelike'
    $fdShared=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_shared.nut'
    if($Mode -notin @('normal-start','ion-core','afterburner','final-wave','friendly-ride')){
        # Development helpers stay disabled in live files. Enable only this copy.
        $fdShared=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_shared.nut'
        [IO.File]::WriteAllText($fdShared,[IO.File]::ReadAllText($fdShared).Replace('const bool FDRL_DEVELOPMENT_ENABLED = false','const bool FDRL_DEVELOPMENT_ENABLED = true'),[Text.UTF8Encoding]::new($false))
    }
    [IO.File]::Copy((Join-Path $PSScriptRoot '../fixtures/fd_normal_start_verify.nut'),(Join-Path $fdMod 'mod/scripts/vscripts/fd_normal_start_verify.nut'))
    [IO.File]::Copy((Join-Path $PSScriptRoot '../fixtures/fd_ion_core_verify.nut'),(Join-Path $fdMod 'mod/scripts/vscripts/fd_ion_core_verify.nut'))
    $fdAbilityPath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_ability_hud.nut'
    [IO.File]::AppendAllText($fdAbilityPath,"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_ability_hud_verify.nut') -Raw),[Text.UTF8Encoding]::new($false))
    if($Mode -eq 'ability-hud'){
        $fdAbilitySource=[IO.File]::ReadAllText($fdAbilityPath).Replace('AddServerToClientStringCommandCallback("fd_rl_ability_frame",FDRL_AbilityFrameCommand)','AddServerToClientStringCommandCallback("fd_ability_verify",FDAbility_VerifyCommand); AddServerToClientStringCommandCallback("fd_rl_ability_frame",FDRL_AbilityFrameCommand)')
        [IO.File]::WriteAllText($fdAbilityPath,$fdAbilitySource,[Text.UTF8Encoding]::new($false))
    }
    if($Mode -eq 'paused-exit'){
        # Regression coverage of the disabled-setting branch only in this copy.
        $fdShared=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_shared.nut'
        [IO.File]::WriteAllText($fdShared,(Get-Content -LiteralPath $fdShared -Raw).Replace('const bool FDRL_RUN_SAVING_ENABLED = true','const bool FDRL_RUN_SAVING_ENABLED = false'),[Text.UTF8Encoding]::new($false))
    }
    $fdServerPath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_server.nut'
    [IO.File]::WriteAllText($fdServerPath,(Get-Content -LiteralPath $fdServerPath -Raw).Replace('untyped',"untyped`nglobal function FDRL_Command`nglobal function FDRL_PushUI`nglobal function FDRL_Grant`nglobal function FDRL_GrantPilotAugment`nglobal function FDRL_BuyBlocked`nglobal function FDRL_OfferEligible"),[Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($fdServerPath,(Get-Content -LiteralPath $fdServerPath -Raw).Replace('untyped',"untyped`nglobal function FDRL_Prepare`nglobal function FDRL_ShopPrice`nglobal function FDRL_UpgradePrice"),[Text.UTF8Encoding]::new($false))
    $fdPlaylistPath=Join-Path $fdProfile 'mods/Northstar.CustomServers/keyvalues/playlists_v2.txt'
    [IO.File]::WriteAllText($fdPlaylistPath,(Get-Content -LiteralPath $fdPlaylistPath -Raw).Replace('player_force_respawn 15',('player_force_respawn 15'+"`n"+'                double_xp_enabled '+[int][bool]$DoubleXP)),[Text.UTF8Encoding]::new($false))
    $fdDronePath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_mortar.nut'
    if($Mode -eq 'monarch-missiles'){
        $fdMissilePath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_missiles.nut'
        $fdMissileSource=[IO.File]::ReadAllText($fdMissilePath)
        $fdMissileSource=$fdMissileSource.Replace('        if(blocked) return','        if(blocked) { print("[FD-NEXT] Monarch continuation blocked context="+owner.ContextAction_IsActive()+" phase="+owner.IsPhaseShifted()+" core="+FDRL_CoreControlsWeapons(owner)+" cleanup="+FDRL_IsCleanup()+" right="+owner.GetOffhandWeapon(OFFHAND_RIGHT)+" weapon="+weapon); return }')
        $fdMissileSource=$fdMissileSource.Replace('        attack.burstIndex=expect int(weapon.s.fdrlNativeMissileShots)','        print("[FD-NEXT] Monarch continue missing shot="+weapon.s.fdrlNativeMissileShots); attack.burstIndex=expect int(weapon.s.fdrlNativeMissileShots)')
        $fdMissileSource=$fdMissileSource.Replace('    if(attack.burstIndex==0)',"    print(""[FD-NEXT] Monarch callback index=""+attack.burstIndex+"" burst=""+weapon.GetWeaponBurstFireCount()+"" pending=""+weapon.GetBurstFireShotsPending()+"" debt=""+weapon.GetWeaponChargeFraction())`n    if(attack.burstIndex==0)")
        $fdMissileSource=$fdMissileSource.Replace('    weapon.s.fdrlNativeMissileShots=attack.burstIndex+1',"    weapon.s.fdrlNativeMissileShots=attack.burstIndex+1`n    print(""[FD-NEXT] Monarch callback finished index=""+attack.burstIndex+"" burst=""+weapon.GetWeaponBurstFireCount()+"" pending=""+weapon.GetBurstFireShotsPending()+"" debt=""+weapon.GetWeaponChargeFraction())")
        [IO.File]::WriteAllText($fdMissilePath,$fdMissileSource,[Text.UTF8Encoding]::new($false))
    }
    if($MonarchMissileBaseline){
        $fdMissilePath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_missiles.nut'
        $fdBaselineSource=[IO.File]::ReadAllText($fdMissilePath).Replace('weapon.SetWeaponBurstFireCount(expect int(weapon.s.fdrlNativeMissileBudget))','// Baseline only: allow the original native burst reset.').Replace('thread FDRL_FinishMonarchVolley(weapon,owner,expect int(weapon.s.fdrlNativeMissileSerial))','// Baseline only: no stalled-volley continuation.')
        [IO.File]::WriteAllText($fdMissilePath,$fdBaselineSource,[Text.UTF8Encoding]::new($false))
    }
    if($Mode -eq 'balance'){
        $fdMissilePath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_missiles.nut'
        $fdMissileText=(Get-Content -LiteralPath $fdMissilePath -Raw).Replace('    return OnWeaponChargeBegin_titanweapon_shoulder_rockets(weapon)','    print("[FD-NEXT] missile charge begin "+Time()); return OnWeaponChargeBegin_titanweapon_shoulder_rockets(weapon)').Replace('    var fired=OnWeaponPrimaryAttack_titanweapon_shoulder_rockets(weapon,attack)','    if(attack.burstIndex==0) print("[FD-NEXT] missile first shot "+Time()+" enabled="+weapon.SmartAmmo_IsEnabled()); var fired=OnWeaponPrimaryAttack_titanweapon_shoulder_rockets(weapon,attack)')
        [IO.File]::WriteAllText($fdMissilePath,$fdMissileText,[Text.UTF8Encoding]::new($false))
    }
    [IO.File]::WriteAllText($fdDronePath,(Get-Content -LiteralPath $fdDronePath -Raw).Replace('entity missile=weapon.FireWeaponMissile(', 'drone.s.fdNextShots <- ("fdNextShots" in drone.s ? drone.s.fdNextShots : 0)+1; entity missile=weapon.FireWeaponMissile('),[Text.UTF8Encoding]::new($false))
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_next_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_next_verify.nut')
    if($Mode -notin @('evolutions','combat-fixes','laser-jump')){
        [IO.File]::AppendAllText((Join-Path $fdMod 'mod/scripts/vscripts/fd_next_verify.nut'),"`n#if SERVER`nvoid function FDEvolution_Verify(entity player) { throw `"Evolution fixture is not enabled`" }`n#endif`n",[Text.UTF8Encoding]::new($false))
    }
    if($Mode -eq 'shop-rework'){
        $fdReworkFixture=(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_shop_rework_verify.nut') -Raw) -replace '^untyped\r?\nglobalize_all_functions\r?\n',''
        $fdReworkServer=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_server.nut'
        [IO.File]::WriteAllText($fdReworkServer,[IO.File]::ReadAllText($fdReworkServer).Replace('untyped',"untyped`nglobal function FDRework_Server"),[Text.UTF8Encoding]::new($false))
        foreach($fdReworkScript in @('fd_rl_server.nut','ui/fd_rl_catalog.nut')){
            [IO.File]::AppendAllText((Join-Path $fdMod ('mod/scripts/vscripts/'+$fdReworkScript)),"`n"+$fdReworkFixture,[Text.UTF8Encoding]::new($false))
        }
        $fdCheckpointScript=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_checkpoints.nut'
        # Test-only stage traces distinguish capture, profile transport and disk writes.
        $fdCheckpointTrace=[IO.File]::ReadAllText($fdCheckpointScript).Replace('        // Capture before profile transport yields,','        print("[FD-NEXT] Save leave capture begins");'+"`n"+'        // Capture before profile transport yields,').Replace('        bool ok = true','        print("[FD-NEXT] Save leave capture complete; flush begins");'+"`n"+'        bool ok = true').Replace('        if ( ok )','        print("[FD-NEXT] Save leave first flush="+ok);'+"`n"+'        if ( ok )')
        [IO.File]::WriteAllText($fdCheckpointScript,$fdCheckpointTrace,[Text.UTF8Encoding]::new($false))
    }
    else {
        [IO.File]::AppendAllText((Join-Path $fdMod 'mod/scripts/vscripts/fd_next_verify.nut'),"`n#if SERVER`nvoid function FDRework_Server(entity player) { throw `"Shop rework fixture is not enabled`" }`n#endif`n#if UI`nvoid function FDRework_UI() { }`nvoid function FDRework_Returned() { }`n#endif`n",[Text.UTF8Encoding]::new($false))
    }
    $fdMenuPath=Join-Path $fdMod 'mod/scripts/vscripts/ui/fd_rl_menu.nut'
    if($Mode -eq 'upgrade-clicks'){
        $fdClickFixture=(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_upgrade_click_verify.nut') -Raw) -replace '^untyped\r?\nglobalize_all_functions\r?\n',''
        foreach($fdClickScript in @('fd_rl_server.nut','ui/fd_rl_catalog.nut')){
            [IO.File]::AppendAllText((Join-Path $fdMod ('mod/scripts/vscripts/'+$fdClickScript)),"`n"+$fdClickFixture,[Text.UTF8Encoding]::new($false))
        }
        [IO.File]::WriteAllText($fdServerPath,[IO.File]::ReadAllText($fdServerPath).Replace('untyped',"untyped`nglobal function FDClick_Server"),[Text.UTF8Encoding]::new($false))
        if($UpgradeClickBaseline){
            # Restore the old native click handlers and hit rectangle only in this copy.
            $fdClickUpgradePath=Join-Path $fdMod 'mod/scripts/vscripts/ui/fd_rl_upgrades.nut'
            $fdClickUpgradeText=[IO.File]::ReadAllText($fdClickUpgradePath).Replace('FDRL_UpgradePressed(key)','if(key!=MOUSE_LEFT) FDRL_UpgradePressed(key)').Replace('FDRL_UpgradeReleased(key)','if(key!=MOUSE_LEFT) FDRL_UpgradeReleased(key)')
            $fdOldClickHandlers='int slot=i'+"`n"+'        AddButtonEventHandler(Hud_GetChild(menu,"Item"+i),UIE_CLICK,void function(var button) : (slot) { FDRL_ShopClick(slot) })'+"`n"+'        AddButtonEventHandler(Hud_GetChild(menu,"UpgradeSelect"+i),UIE_CLICK,void function(var button) : (slot) { if(IsControllerModeActive() || InputIsButtonDown(KEY_ENTER)) FDRL_ShopClick(slot) })'
            $fdClickUpgradeText=$fdClickUpgradeText.Replace('int slot=i',$fdOldClickHandlers).Replace('x+tileWidth-70*s,y,70*s,76*s','x+tileWidth-64*s,y+14*s,50*s,54*s')
            [IO.File]::WriteAllText($fdClickUpgradePath,$fdClickUpgradeText,[Text.UTF8Encoding]::new($false))
        }
    }
    else {
        [IO.File]::AppendAllText((Join-Path $fdMod 'mod/scripts/vscripts/fd_next_verify.nut'),"`n#if SERVER`nvoid function FDClick_Server(entity player) { throw `"Click fixture is not enabled`" }`n#endif`n#if UI`nvoid function FDClick_UI() { }`n#endif`n",[Text.UTF8Encoding]::new($false))
    }
    $fdMenuSource=(Get-Content -LiteralPath $fdMenuPath -Raw).Replace('untyped',"untyped`nglobal function FDNext_ShopUI`nglobal function FDNext_MoneyUI`nglobal function FDNext_ReadyCapture")
    if($UpgradeClickBaseline){$fdMenuSource=$fdMenuSource.Replace('cmd fd_rl upgrade shared','fd_rl upgrade shared').Replace('cmd fd_rl mortar_hunter','fd_rl mortar_hunter')}
    if($Mode -in @('ability-hud','monarch-missiles','evolutions','combat-fixes','afterburner','augment-revision','laser-jump','friendly-ride')){
        $fdMenuSource=$fdMenuSource.Replace('global function FDNext_ShopUI',"global function FDNext_ShopUI`nglobal function FDAbility_CloseMenus")
        $fdMenuSource+="`nvoid function FDAbility_CloseMenus() { if(GetTopNonDialogMenu()==GetMenu(""FDRLRewardMenu"")) FDRL_RewardBack(); CloseAllInGameMenus() }`n"
    }
    [IO.File]::WriteAllText($fdMenuPath,($fdMenuSource+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_next_shop_verify.nut') -Raw)),[Text.UTF8Encoding]::new($false))
    $fdProfilePath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_profile.nut'
    [IO.File]::AppendAllText($fdProfilePath,"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_aegis_profile_verify.nut') -Raw),[Text.UTF8Encoding]::new($false))
    $fdGamePath=Join-Path $fdProfile 'mods/Northstar.Custom/mod/scripts/vscripts/gamemodes/_gamemode_fd.nut'
    $fdGameSource=(Get-Content -LiteralPath $fdGamePath -Raw).Replace('untyped',"untyped`nglobal function FDRate_Verify`nglobal function FDNext_Aegis")
    $fdGameSource+="`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_aegis_rate_verify.nut') -Raw)+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_next_aegis_verify.nut') -Raw)
    # Every mode must compile the shared dispatcher, including its economy branch.
    $fdGameSource=$fdGameSource.Replace('global function FDRate_Verify',"global function FDRate_Verify`nglobal function FDNext_Economy`nglobal function FDNext_Ready")
    $fdGameSource+="`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_wave_payout_verify.nut') -Raw)
    $fdGameSource+="`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_ready_verify.nut') -Raw)
    [IO.File]::WriteAllText($fdGamePath,$fdGameSource,[Text.UTF8Encoding]::new($false))
    $fdMetaPath=Join-Path $fdMod 'mod.json'
    $fdMeta=Get-Content -LiteralPath $fdMetaPath -Raw|ConvertFrom-Json
    # Opt in only in this disposable copy; never reactivate the live test start.
    $fdUseFinalWave=$Mode -in @('final-wave','shop-rework','upgrade-clicks')
    # Normal-start intentionally simulates a stale enabled console setting.
    ($fdMeta.ConVars|Where-Object Name -eq 'fd_rl_test_final_wave').DefaultValue=$(if($fdUseFinalWave -or $Mode -eq 'normal-start'){'1'}else{'0'})
    if($fdUseFinalWave){
        [IO.File]::WriteAllText($fdShared,[IO.File]::ReadAllText($fdShared).Replace('const bool FDRL_FINAL_WAVE_TEST_ENABLED = false','const bool FDRL_FINAL_WAVE_TEST_ENABLED = true'),[Text.UTF8Encoding]::new($false))
    }
    $fdMeta.Scripts+=@{Path='fd_normal_start_verify.nut';RunOn='UI || MP'}
    $fdMeta.Scripts+=@{Path='fd_ion_core_verify.nut';RunOn='MP';ClientCallback=@{After='FDIonCore_ClientInit'}}
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_afterburner_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_afterburner_verify.nut')
    $fdMeta.Scripts+=@{Path='fd_afterburner_verify.nut';RunOn='MP';ClientCallback=@{After='FDAfterburner_ClientInit'}}
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_augment_revision_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_augment_revision_verify.nut')
    $fdMeta.Scripts+=@{Path='fd_augment_revision_verify.nut';RunOn='MP';ClientCallback=@{After='FDRevision_ClientInit'}}
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_friendly_ride_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_friendly_ride_verify.nut')
    $fdMeta.Scripts+=@{Path='fd_friendly_ride_verify.nut';RunOn='MP';ClientCallback=@{After='FDFriendlyRide_ClientInit'}}
    if($Mode -eq 'laser-jump'){
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_laser_jump_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_laser_jump_verify.nut')
        $fdMeta.Scripts+=@{Path='fd_laser_jump_verify.nut';RunOn='MP';ClientCallback=@{After='FDLaserJump_ClientInit'}}
    } else {
        [IO.File]::AppendAllText((Join-Path $fdMod 'mod/scripts/vscripts/fd_next_verify.nut'),"`n#if SERVER`nvoid function FDLaserJump_Server(entity player) { throw `"Laser/jump fixture is not enabled`" }`n#endif`n",[Text.UTF8Encoding]::new($false))
    }
    if($Mode -eq 'augment-revision'){
        $fdPassivePath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_passives.nut'
        [IO.File]::WriteAllText($fdPassivePath,[IO.File]::ReadAllText($fdPassivePath).Replace('    Smokescreen(smoke)','    Smokescreen(smoke); player.s.fdRevisionSmokeCount <- ("fdRevisionSmokeCount" in player.s?player.s.fdRevisionSmokeCount:0)+1'),[Text.UTF8Encoding]::new($false))
    }
    if($Mode -eq 'laser-jump'){
        $fdPassivePath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_passives.nut'
        $fdJumpTrace='player.s.fdTestJumpAt <- Time(); player.s.fdTestJumpBefore <- velocity; player.SetVelocity(<velocity.x,velocity.y,270.0>); player.s.fdTestJumpAfter <- player.GetVelocity()'
        [IO.File]::WriteAllText($fdPassivePath,[IO.File]::ReadAllText($fdPassivePath).Replace('player.SetVelocity(<velocity.x,velocity.y,270.0>)',$fdJumpTrace),[Text.UTF8Encoding]::new($false))
    }
    $fdMeta.Scripts+=@{Path='fd_next_verify.nut';RunOn='UI || MP';UICallback=@{After='FDNext_UIInit'};ClientCallback=@{After='FDNext_ClientInit'};ServerCallback=@{After='FDNext_ServerInit'}}
    if($Mode -in @('evolutions','combat-fixes','laser-jump')){
        $fdEvolutionRuntime=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_evolutions.nut'
        $fdEvolutionDiagnostic=[IO.File]::ReadAllText($fdEvolutionRuntime).Replace('    entity owner=projectile.GetOwner()','    entity owner=projectile.GetOwner(); print("[FD-NEXT] Flight collision pos="+pos+" owner="+owner+" tagged="+("fdEvoFlightScale" in projectile.s)); if(IsValid(owner) && owner.IsPlayer()) owner.s.fdEvoTestFlightImpact <- pos')
        [IO.File]::WriteAllText($fdEvolutionRuntime,$fdEvolutionDiagnostic,[Text.UTF8Encoding]::new($false))
        $fdToneCount=[IO.File]::ReadAllText($fdEvolutionRuntime).Replace('FDRL_CaptureDamageSource(missile,owner)','FDRL_CaptureDamageSource(missile,owner); weapon.s.fdEvoTestToneShots <- ("fdEvoTestToneShots" in weapon.s ? weapon.s.fdEvoTestToneShots : 0)+1; print("[FD-NEXT] Tone actual missile="+weapon.s.fdEvoTestToneShots)')
        $fdToneCount=$fdToneCount.Replace('    pod.RenderWithViewModels(true)','    player.s.fdEvoTestPod <- pod; pod.RenderWithViewModels(true)')
        [IO.File]::WriteAllText($fdEvolutionRuntime,$fdToneCount,[Text.UTF8Encoding]::new($false))
        [IO.File]::AppendAllText($fdEvolutionRuntime,"`n#if SERVER`nint function FDEvolution_TestTrailCount() { return fdEvo.trails.len() }`n#endif`n",[Text.UTF8Encoding]::new($false))
        $fdEvolutionProjectiles=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_evolution_projectiles.nut'
        $fdEvolutionCollision=[IO.File]::ReadAllText($fdEvolutionProjectiles).Replace('if(!projectile.ProjectileGetMods().contains("fd_evo_salvo")) return','if(!projectile.ProjectileGetMods().contains("fd_evo_salvo")) return; entity testOwner=projectile.GetOwner(); if(IsValidPlayer(testOwner)) { testOwner.s.fdEvoTestSalvoImpact <- ("fdEvoTestSalvoImpact" in testOwner.s ? testOwner.s.fdEvoTestSalvoImpact : 0)+1; testOwner.s.fdEvoTestSalvoScale <- float(projectile.kv.modelscale); bool bounds=("fdEvoTestMins" in projectile.s && DistanceSqr(projectile.GetBoundingMins(),projectile.s.fdEvoTestMins)<0.001 && DistanceSqr(projectile.GetBoundingMaxs(),projectile.s.fdEvoTestMaxs)<0.001); testOwner.s.fdEvoTestSalvoBounds <- bounds && (!("fdEvoTestSalvoBounds" in testOwner.s) || testOwner.s.fdEvoTestSalvoBounds) }')
        [IO.File]::WriteAllText($fdEvolutionProjectiles,$fdEvolutionCollision,[Text.UTF8Encoding]::new($false))
        $fdEvolutionSalvo=Join-Path $fdMod 'mod/scripts/vscripts/weapons/mp_titancore_salvo_core.nut'
        $fdEvolutionSalvoSource=[IO.File]::ReadAllText($fdEvolutionSalvo).Replace('if(weapon.HasMod("fd_evo_salvo")) missile.kv.modelscale=1.5','if(weapon.HasMod("fd_evo_salvo")) { missile.s.fdEvoTestMins <- missile.GetBoundingMins(); missile.s.fdEvoTestMaxs <- missile.GetBoundingMaxs(); missile.kv.modelscale=1.5 }')
        [IO.File]::WriteAllText($fdEvolutionSalvo,$fdEvolutionSalvoSource,[Text.UTF8Encoding]::new($false))
        $fdPredatorPath=Join-Path $fdMod 'mod/scripts/vscripts/weapons/mp_titanweapon_predator_cannon.nut'
        $fdPredatorSource=[IO.File]::ReadAllText($fdPredatorPath).Replace('if(fired>0) FDRL_EvolutionLegionFired(weapon)','if(fired>0) { if(!("fdEvoTestShots" in weapon.s)) weapon.s.fdEvoTestShots <- []; weapon.s.fdEvoTestShots.append(Time()); print("[FD-NEXT] Legion actual shot time="+Time()+" ammo="+weapon.GetWeaponPrimaryClipCount()); FDRL_EvolutionLegionFired(weapon) }')
        [IO.File]::WriteAllText($fdPredatorPath,$fdPredatorSource,[Text.UTF8Encoding]::new($false))
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_evolution_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_evolution_verify.nut')
        $fdMeta.Scripts+=@{Path='fd_evolution_verify.nut';RunOn='MP';ClientCallback=@{After='FDEvolution_VerifyClientInit'}}
    }
    if($Mode -eq 'legion'){
        $fdPowersPath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_powers.nut'
        [IO.File]::WriteAllText($fdPowersPath,(Get-Content -LiteralPath $fdPowersPath -Raw).Replace('FDRL_NativeAttack( player, weapon, "fire_wall" )','FDRL_NativeAttack( player, weapon, "fire_wall" ); weapon.s.fdrlPresentationFired <- true'),[Text.UTF8Encoding]::new($false))
    }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_legion_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_legion_verify.nut')
    $fdMeta.Scripts+=@{Path='fd_legion_verify.nut';RunOn='MP';ClientCallback=@{After='FDLegion_ClientInit'}}
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_balance_player_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_balance_player_verify.nut')
    $fdMeta.Scripts+=@{Path='fd_balance_player_verify.nut';RunOn='MP';ClientCallback=@{After='FDBalance_ClientInit'}}
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_monarch_missiles_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts/fd_monarch_missiles_verify.nut')
    $fdMeta.Scripts+=@{Path='fd_monarch_missiles_verify.nut';RunOn='MP';ClientCallback=@{After='FDMonarchMissiles_ClientInit'}}
    $fdMeta.ConVars+=@{Name='fd_next_port';DefaultValue=[string]$Port},@{Name='fd_next_label';DefaultValue=$Label},@{Name='fd_next_mode';DefaultValue=$Mode}
    $fdMeta.ConVars+=@{Name='fd_next_done';DefaultValue='0'}
    $fdMeta.ConVars+=@{Name='fd_next_capture';DefaultValue='0'}
    $fdMeta.ConVars+=@{Name='fd_ability_stage';DefaultValue='0'}
    $fdMeta.ConVars+=@{Name='fd_legion_transitions';DefaultValue=[string][int][bool]$LegionTransitions}
    $fdMeta.ConVars+=@{Name='fd_evo_world_only';DefaultValue=[string][int][bool]$EvolutionWorldOnly}
    $fdMeta.ConVars+=@{Name='fd_evo_legion_only';DefaultValue=[string][int][bool]$EvolutionLegionOnly}
    $fdMeta.ConVars+=@{Name='fd_evo_tone_only';DefaultValue=[string][int][bool]$EvolutionToneOnly}
    $fdMeta.ConVars+=@{Name='fd_next_shop';DefaultValue='0'}
    $fdMeta.ConVars+=@{Name='fd_rework_stage';DefaultValue='0'},@{Name='fd_rework_combat_exit';DefaultValue=[string][int][bool]$ReworkCombatExit}
    $fdMeta.ConVars+=@{Name='fd_click_ready';DefaultValue='0'},@{Name='fd_click_finish';DefaultValue='0'},@{Name='fd_click_low_cash';DefaultValue='0'},@{Name='fd_click_counts';DefaultValue='{"counts":[0,0,0,0,0,0,0]}'},@{Name='fd_click_attempted';DefaultValue='0'},@{Name='fd_click_baseline';DefaultValue=[string][int][bool]$UpgradeClickBaseline}
    $fdMeta.ConVars+=@{Name='fd_next_leaving';DefaultValue='0'},@{Name='fd_next_fail_profile';DefaultValue='0'}
    if($Mode -eq 'paused-exit'){
        $fdSaveFolder=Join-Path $fdProfile 'save_data/Local.FDRoguelike'
        New-Item -ItemType Directory -Path $fdSaveFolder -Force|Out-Null
        # Deliberately invalid sentinel: paused paths must neither read nor alter it.
        [IO.File]::WriteAllText((Join-Path $fdSaveFolder 'fd_run_v1.head.json'),'{"fdAuditSentinel":"preserve existing saves"}')
        $fdStoragePath=Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_storage.nut'
        [IO.File]::WriteAllText($fdStoragePath,(Get-Content -LiteralPath $fdStoragePath -Raw).Replace('    try { NSSaveJSONFile( path, data ) }','    if(GetConVarBool("fd_next_fail_profile") && path=="fd_profile_v1.head.json") return false'+"`n"+'    try { NSSaveJSONFile( path, data ) }'),[Text.UTF8Encoding]::new($false))
    }
    [IO.File]::WriteAllText($fdMetaPath,($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    if($PackageZip){
        $fdPackage=Join-Path $fdProfile 'packages/Keemoz05-Frontier_Defense_Expanded_Roguelike-0.1.0'
        $fdMoveSource=[IO.Path]::GetFullPath((Join-Path $fdProfile 'mods'))
        $fdMoveTarget=[IO.Path]::GetFullPath((Join-Path $fdPackage 'mods'))
        foreach($fdMovePath in @($fdMoveSource,$fdMoveTarget)){
            if(-not $fdMovePath.StartsWith($fdProfile+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Package move escaped disposable profile'}
        }
        if((Get-Item -LiteralPath $fdMoveSource).Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Package mods must not be linked'}
        New-Item -ItemType Directory -Path $fdPackage -Force|Out-Null
        Move-Item -LiteralPath $fdMoveSource -Destination $fdMoveTarget
        # Northstar still expects the profile's mods directory to exist.
        New-Item -ItemType Directory -Path $fdMoveSource|Out-Null
        foreach($fdPackageFile in @('README.md','manifest.json','icon.png')){
            Copy-Item -LiteralPath (Join-Path $fdProfile $fdPackageFile) -Destination $fdPackage
        }
        Write-Output 'Testing actual ZIP via native AUTHOR-MOD-VERSION package loading'
    }
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w',"$Width",'-h',"$Height",'-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+fps_max','60','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    $fdWindowStyle=if($Interactive){'Normal'}else{'Hidden'}
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle $fdWindowStyle -PassThru
    $fdOwnedStart=$fdProcess.StartTime
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds($(if($Mode -eq 'upgrade-clicks'){900}elseif($Mode -eq 'ready-waves'){600}else{360}))
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt' -ErrorAction SilentlyContinue|Where-Object {$_.CreationTime -ge $fdStarted.AddSeconds(-1)}|Sort-Object CreationTime|Select-Object -First 1
        if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
        if(-not $fdLog -and (Get-Date) -gt $fdStarted.AddSeconds(120)){Write-Output 'FAIL: no native startup log within 120 seconds';break}
        if($fdText -match '\[FD-NEXT\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){break}
        if($PackageZip -and $fdText -match "did not match 'AUTHOR-MOD-VERSION'"){Write-Output 'FAIL: native package folder name rejected';break}
        if($fdText -match '\[FD-NEXT\] PASS finished'){$fdPass=$true;break}
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
    if(-not $fdPass){
        $fdFailureReason=if(-not $fdLog){'No native startup log'}elseif($fdText -match 'COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|\[FD-NEXT\] FAIL'){'Native script/component failure; see retained log'}elseif((Get-Date) -ge $fdDeadline){'Timed out before the native finished marker'}else{'Native process ended or package loading stopped before the finished marker'}
        Write-Output ('FAIL: '+$fdFailureReason)
    }
} finally {
    if($fdProcess){
        $fdProcess.WaitForExit(2000)|Out-Null;$fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            $fdIdentity=Get-Process -Id $fdProcess.Id -ErrorAction SilentlyContinue
            if($null -ne $fdIdentity){
                if($fdIdentity.Path -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or $fdIdentity.StartTime -ne $fdOwnedStart){throw 'Refusing to stop changed process identity'}
                Stop-Process -Id $fdProcess.Id;$fdProcess.WaitForExit(5000)|Out-Null
            }
        }
    }
    if($fdLog){$fdText=Get-Content -LiteralPath $fdLog -Raw;Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))}
    foreach($fdDump in Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter '*.dmp' -File -ErrorAction SilentlyContinue){Copy-Item -LiteralPath $fdDump.FullName -Destination (Join-Path $fdReport ($Label+'-'+$fdDump.Name))}
    if($fdText -match '\[FD-NEXT\] FAIL|\[FD-AEGIS-RATE\] FAIL|\[FD-NEXT\] DIAGNOSTIC|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){$fdPass=$false}
    if($Mode -eq 'aegis' -and $fdText -notmatch '\[FD-AEGIS-RATE\] PASS'){$fdPass=$false}
    if($Mode -eq 'paused-exit'){
        $fdRunFiles=@(Get-ChildItem -LiteralPath $fdSaveFolder -Filter 'fd_run_v1*.json' -File)
        if($fdRunFiles.Count -ne 1 -or [IO.File]::ReadAllText((Join-Path $fdSaveFolder 'fd_run_v1.head.json')) -ne '{"fdAuditSentinel":"preserve existing saves"}'){$fdPass=$false; Write-Output 'FAIL: paused exit modified the run-record sentinel'}
    }
    foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2/screenshots') -Filter ('fd_next_'+$Label+'-*.jpg') -File -ErrorAction SilentlyContinue){Move-Item -LiteralPath $fdImage.FullName -Destination (Join-Path $fdReport $fdImage.Name)}
    foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2/screenshots') -Filter ('fd_ability_'+$Label+'-*.jpg') -File -ErrorAction SilentlyContinue){Move-Item -LiteralPath $fdImage.FullName -Destination (Join-Path $fdReport $fdImage.Name)}
    if(Test-Path -LiteralPath $fdProfile){
        $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
        if(-not $fdResolved.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
        # The native crash writer can briefly hold its log after the game exits.
        for($fdCleanupAttempt=0;$fdCleanupAttempt -lt 5;$fdCleanupAttempt++){
            try { Remove-Item -LiteralPath $fdResolved -Recurse -Force; break }
            catch { if($fdCleanupAttempt -eq 4){Write-Output ('FAIL: temporary profile cleanup: '+$_);$fdPass=$false}else{Start-Sleep -Milliseconds 500} }
        }
    }
    $fdScope=if($Mode -eq 'upgrade-clicks'){'Native shop with actual Windows pointer input; keyboard/controller, full matches and LAN remain player checks'}else{'Native connected component checks; physical controls, full matches and LAN remain player checks'}
    @{label=$Label;pass=$fdPass;failureReason=$fdFailureReason;mode=$Mode;evolutionLegionOnly=[bool]$EvolutionLegionOnly;evolutionToneOnly=[bool]$EvolutionToneOnly;monarchMissileBaseline=[bool]$MonarchMissileBaseline;scope=$fdScope;width=$Width;height=$Height;profileRemoved=(-not(Test-Path -LiteralPath $fdProfile));pid=if($fdProcess){$fdProcess.Id}else{$null}}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n"|Where-Object {$_ -match '\[FD-NEXT\]|COMPILE ERROR|SCRIPT ERROR' -and $_ -notmatch '\] flush'}|Select-Object -Last 25
if(-not $fdPass){throw 'Native next-work checks failed; see retained diagnostics'}
