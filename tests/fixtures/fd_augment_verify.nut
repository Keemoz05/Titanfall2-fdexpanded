untyped
global function FDSelectionVerify_Init
global function FDSelectionCheck

void function FDSelectionVerify_Init()
{
    AddCallback_EntitiesDidLoad( FDSelectionVerify_Loaded )
    if ( [ "expansion-player", "barrage-player" ].contains( GetConVarString( "fd_rl_verify_phase" ) ) )
        AddCallback_OnPlayerRespawned( FDExpansionPlayerSpawned )
}

void function FDExpansionPlayerSpawned( entity player )
{
    if ( GetConVarString( "fd_rl_verify_phase" ) == "barrage-player" && GetGameState() != eGameState.Playing ) return
    if ( "fdrlExpansionPlayerTest" in player.s ) return
    player.s.fdrlExpansionPlayerTest <- true
    if ( GetConVarString( "fd_rl_verify_phase" ) == "barrage-player" ) thread FDBarragePlayerNative( player )
    else thread FDExpansionPlayerNative( player )
}

void function FDExpansionPlayerNative( entity player )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    wait 1.0
    player.SetInvulnerable()
    player.SetOrigin( GetEntArrayByClass_Expensive( "info_spawnpoint_titan" )[0].GetOrigin() + <0,0,80> )
    local run = FDRL_Run( player )
    FDSelectionCheck( run != null && !player.IsTitan(), "Connected fixture pilot is run-owned" )
    entity tactical = player.GetOffhandWeapon( OFFHAND_SPECIAL )
    float nativeCharge = tactical.GetWeaponChargeFraction()
    int originalWeapons = player.GetMainWeapons().len()
    run.pilotAugments = [ "movement_demon" ]
    FDRL_PilotPower( player, 4, false )
    FDRL_PilotPower( player, 5, false )
    wait 0.3
    FDRL_PilotPower( player, 5, true )
    wait 0.2
    FDSelectionCheck( player.GetOffhandWeapon( OFFHAND_SPECIAL ) == tactical && tactical.GetWeaponChargeFraction() == nativeCharge, "Added Stim/Grapple retain native tactical and its charge" )
    print( "[FDEXP-PLAYER] PASS native Stim/Grapple API and tactical retention" )
    run.pilotAugments = [ "cloak_phase" ]
    run.pilotReady = {}
    FDRL_PilotPower( player, 4, false )
    FDSelectionCheck( IsCloaked( player ), "Added Cloak activates native cloak" )
    FDRL_PilotPower( player, 5, false )
    wait 0.1
    FDSelectionCheck( player.IsPhaseShifted(), "Added Phase Shift activates native phase" )
    wait 2.2
    print( "[FDEXP-PLAYER] PASS native Cloak/Phase" )
    run.pilotAugments = [ "pulse_holo" ]
    run.pilotReady = {}
    FDRL_PilotApply( player, run )
    FDSelectionCheck( PlayerHasPassive( player, ePassives.PAS_FAST_EMBARK ), "Automatic native Phase Embark" )
    FDRL_PilotPower( player, 4, false )
    FDRL_PilotPower( player, 5, false )
    wait 1.4
    foreach ( entity gun in player.GetMainWeapons() ) FDSelectionCheck( !( "fdrlCarrier" in gun.s ), "Pulse Blade completes its native throw and returns pilot weapons" )
    print( "[FDEXP-PLAYER] inventory=" + player.GetMainWeapons().len() + " native=" + originalWeapons + " tactical retained=" + ( player.GetOffhandWeapon( OFFHAND_SPECIAL ) == tactical ) )
    FDSelectionCheck( player.GetMainWeapons().len() == originalWeapons && player.GetOffhandWeapon( OFFHAND_SPECIAL ) == tactical, "Pulse/Holo leave normal weapons and tactical intact" )
    print( "[FDEXP-PLAYER] PASS native Pulse/Holo/Phase Embark API" )
    array<entity> points = GetEntArrayByClass_Expensive( "info_spawnpoint_titan" )
    string preset = FDTitanGuard_Preset( GetConVarString( "fd_rl_verify_titan" ) )
    entity titan = CreateNPCTitan( preset, TEAM_MILITIA, points[0].GetOrigin(), points[0].GetAngles() )
    SetSpawnOption_AISettings( titan, "npc_" + preset )
    titan.ai.titanSpawnLoadout.setFile = preset
    OverwriteLoadoutWithDefaultsForSetFile( titan.ai.titanSpawnLoadout )
    DispatchSpawn( titan )
    PilotBecomesTitan( player, titan )
    // The native client deploy/class transition must finish before testing
    // borrowed input and animations on the temporary weapon.
    wait 3.0
    FDSelectionCheck( player.IsTitan(), "Connected fixture Titan transfer" )
    local build = run.builds[FDRL_TitanType( player )]
    build.augments = [ "tether_trap", "tripwire", "heat_shield", "vortex_shield", "fire_wall", "energy_siphon", "laser_shot", "arc_wave", "cluster_missile", "phase_dash", "backup_xo16", "backup_leadwall", "battery_thief", "execution_cover" ]
    array<entity> originalOffhands = player.GetOffhandWeapons()
    array<string> expectedMainNames
    foreach ( entity gun in player.GetMainWeapons() ) expectedMainNames.append( gun.GetWeaponClassName() )
    foreach ( string name in [ "mp_titanweapon_xo16_vanguard", "mp_titanweapon_leadwall" ] )
        if ( !expectedMainNames.contains( name ) ) expectedMainNames.append( name )
    FDRL_ExpansionApply( player, run )
    FDSelectionCheck( player.GetMainWeapons().len() == expectedMainNames.len(), "Both backup primaries coexist with original without duplicating a native gun" )
    array<entity> backupInventory = player.GetMainWeapons()
    foreach ( string name in expectedMainNames )
    {
        bool found = false
        foreach ( entity gun in backupInventory ) if ( gun.GetWeaponClassName() == name ) found = true
        FDSelectionCheck( found, "Original and backup primary retained: " + name )
    }
    foreach ( string id in [ "tether_trap", "tripwire" ] )
    {
        FDRL_ExpansionPower( player, id, false )
        wait 0.4
        foreach ( entity gun in backupInventory ) FDSelectionCheck( player.GetMainWeapons().contains( gun ), "Instant borrowed attack restores the exact original gun" )
    }
    foreach ( string id in [ "heat_shield", "vortex_shield" ] )
    {
        FDRL_ExpansionPower( player, id, false )
        wait 1.5
        FDSelectionCheck( "fdrlHeldShield" in player.s && player.s.fdrlHeldShield == id, "Held native shield activation: " + id )
        entity held = player.GetActiveWeapon()
        FDSelectionCheck( IsValid( held ) && "fdrlCarrier" in held.s && held.GetWeaponClassName() == ( id == "heat_shield" ? "mp_titanweapon_fdrl_heat_shield" : "mp_titanweapon_fdrl_vortex_shield" ), "Native shield viewmodel carrier is active" )
        FDSelectionCheck( player.GetViewModelEntity().Anim_HasSequence( "charge_seq" ), "Native shield charge animation is available" )
        FDSelectionCheck( IsVortexing( player ), "Native shield sphere is active with the animation" )
        if ( id == "heat_shield" )
        {
            FDSelectionCheck( held.GetWeaponSettingInt( eWeaponVar.damage_near_value ) == 25 && held.GetWeaponSettingInt( eWeaponVar.damage_near_value_titanarmor ) == 200, "Borrowed Heat Shield retains native burn damage" )
            FDSelectionCheck( held.GetWeaponSettingFloat( eWeaponVar.damage_near_distance ) == 200.0, "Borrowed Heat Shield retains native burn range" )
        }
        WeaponPrimaryAttackParams primaryInput
        primaryInput.pos = player.EyePosition()
        primaryInput.dir = player.GetPlayerOrNPCViewVector()
        FDSelectionCheck( OnWeaponPrimaryAttack_fdrl_presentation( held, primaryInput ) == 0 && IsVortexing( player ), "Presentation primary callback cannot release the borrowed shield" )
        FDSelectionCheck( held.s.fxChargingFPControlPointReplay != $"", "Native first-person shield effect is retained" )
        int heldInventoryCount = player.GetMainWeapons().len()
        FDRL_ExpansionApply( player, run )
        FDSelectionCheck( player.GetMainWeapons().len() == heldInventoryCount, "Periodic backup application does not duplicate a displaced gun" )
        FDRL_ExpansionPower( player, "laser_shot", false )
        FDSelectionCheck( !( "laser_shot" in build.powerReady ), "Overlapping borrowed cast does not consume cooldown or displace a carrier" )
        FDRL_ExpansionPower( player, id, true )
        WaitFrame()
        FDSelectionCheck( !( "fdrlHeldShield" in player.s ), "Held native shield releases: " + id )
        foreach ( entity gun in backupInventory ) FDSelectionCheck( player.GetMainWeapons().contains( gun ), "Held shield restores the exact original gun" )
    }
    build.powerReady.heat_shield = 0.0
    FDRL_ExpansionPower( player, "heat_shield", false )
    wait 0.05
    FDRL_ExpansionPower( player, "heat_shield", true )
    wait 0.5
    FDSelectionCheck( !( "fdrlHeldShield" in player.s ), "Early key release cancels a shield during native deployment" )
    foreach ( entity gun in backupInventory ) FDSelectionCheck( player.GetMainWeapons().contains( gun ), "Early release returns every original and backup gun" )
    entity beforeFireWall = player.GetActiveWeapon()
    FDRL_ExpansionPower( player, "fire_wall", false )
    wait 0.8
    FDSelectionCheck( player.GetActiveWeapon().GetWeaponClassName() == "mp_titanweapon_fdrl_flame_wall", "Fire Wall equips its native Scorch viewmodel" )
    FDSelectionCheck( player.GetViewModelEntity().Anim_HasSequence( "attack_seq" ), "Native Fire Wall attack animation is available" )
    wait 2.0
    FDSelectionCheck( player.GetActiveWeapon() == beforeFireWall, "Fire Wall restores the exact active primary after animation" )
    foreach ( entity gun in backupInventory ) FDSelectionCheck( player.GetMainWeapons().contains( gun ), "Fire Wall restores every original and backup gun" )
    foreach ( string id in [ "energy_siphon", "laser_shot", "arc_wave", "cluster_missile" ] )
    {
        table nativeSources = { energy_siphon = eDamageSourceId.mp_titanweapon_stun_laser, laser_shot = eDamageSourceId.mp_titanweapon_laser_lite, arc_wave = eDamageSourceId.mp_titanweapon_arc_wave, cluster_missile = eDamageSourceId.mp_titanweapon_dumbfire_rockets }
        entity beforeAttack = player.GetActiveWeapon()
        FDRL_ExpansionPower( player, id, false )
        float fireDeadline = Time() + 3.0
        while ( Time() < fireDeadline && !( "fdrlPresentationFired" in player.GetActiveWeapon().s ) ) WaitFrame()
        entity carrier = player.GetActiveWeapon()
        FDSelectionCheck( IsValid( carrier ) && "fdrlCarrier" in carrier.s && "fdrlPresentationFired" in carrier.s, "Borrowed native controller fired exactly once: " + id )
        FDSelectionCheck( carrier.GetDamageSourceID() == nativeSources[id], "Borrowed damage source retains native callbacks: " + id )
        FDSelectionCheck( player.GetViewModelEntity().Anim_HasSequence( "attack_seq" ), "Borrowed native attack sequence: " + id )
        wait 2.0
        FDSelectionCheck( player.GetActiveWeapon() == beforeAttack, "Borrowed attack returns exact active gun: " + id )
        foreach ( entity gun in backupInventory ) FDSelectionCheck( player.GetMainWeapons().contains( gun ), "Borrowed attack restores exact inventory: " + id )
    }
    FDRL_ExpansionPower( player, "phase_dash", false )
    wait 0.1
    FDSelectionCheck( player.IsPhaseShifted(), "Borrowed native Phase Dash" )
    wait 1.2
    for ( int i = 0; i < originalOffhands.len(); i++ ) FDSelectionCheck( player.GetOffhandWeapons()[i] == originalOffhands[i], "Player activation retains every native offhand" )
    entity soul = player.GetTitanSoul()
    int before = GetSoulBatteryCount( soul )
    FDRL_ExecutionStarted( player )
    FDRL_ExecutionCompleted( player, player.GetOrigin() )
    FDSelectionCheck( GetSoulBatteryCount( soul ) == before + 1, "Successful execution applies one native battery" )
    FDRL_ExecutionCompleted( player, player.GetOrigin() )
    FDSelectionCheck( GetSoulBatteryCount( soul ) == before + 1, "Duplicate execution callback cannot apply another battery" )
    FDRL_ExecutionStarted( player )
    Rodeo_GiveExecutingTitanABattery( player )
    FDSelectionCheck( soul.s.fdrlExecutionBatteryApplied, "The active native rodeo override marks an execution battery benefit" )
    int nativeBenefit = GetSoulBatteryCount( soul )
    FDRL_ExecutionCompleted( player, player.GetOrigin() )
    FDSelectionCheck( GetSoulBatteryCount( soul ) == nativeBenefit, "Battery Thief cannot double a native Monarch execution benefit" )
    print( "[FDEXP-PLAYER] PASS native borrowed powers and animation events; both backups; native battery/dedup; native offhands retained" )
    build.powerReady.heat_shield = 0.0
    FDRL_ExpansionPower( player, "heat_shield", false )
    wait 0.1
    // Match the native disembark path: spawn and transfer its soul in one frame.
    entity restoredTitan = CreateAutoTitanForPlayer_ForTitanBecomesPilot( player )
    DispatchSpawn( restoredTitan )
    TitanBecomesPilot( player, restoredTitan )
    FDSelectionCheck( !player.IsTitan() && player.GetMainWeapons().len() == originalWeapons, "Native disembark restores the pilot inventory after borrowed powers" )
    FDSelectionCheck( restoredTitan.GetMainWeapons().len() == expectedMainNames.len(), "Native disembark retains both backup guns during a held shield" )
    foreach ( entity gun in restoredTitan.GetMainWeapons() ) FDSelectionCheck( !( "fdrlCarrier" in gun.s ), "Disembark never transfers borrowed carriers" )
    wait 1.0
    print( "[FDEXP-PLAYER] FINISHED" )
    // Restore the normal pilot state before closing this private listen session.
    ServerCommand( "disconnect" )
}

void function FDSelectionVerify_Loaded()
{
    thread FDSelectionVerify_Run()
}

void function FDSelectionVerify_Run()
{
    print( "[FDSELECT-VERIFY] BEGIN" )
    FDRL_AugmentTest()
    FDRL_UIVerify()
    FDRL_TestSelectionModel()
    if ( GetConVarString( "fd_rl_verify_phase" ) == "expansion-salvage" )
    {
        array<entity> before = GetEntArrayByClass_Expensive( "npc_drone" )
        thread FDRL_SalvageDrones( GetEntArrayByClass_Expensive( "info_spawnpoint_titan" )[0].GetOrigin(), TEAM_MILITIA )
        WaitFrame()
        array<entity> drones
        foreach ( entity drone in GetEntArrayByClass_Expensive( "npc_drone" ) ) if ( !before.contains( drone ) ) drones.append( drone )
        FDSelectionCheck( drones.len() == 5, "Salvage spawns five native combat drones" )
        foreach ( entity drone in drones ) FDSelectionCheck( IsAlive( drone ) && drone.GetTeam() == TEAM_MILITIA, "Friendly salvage drone" )
        wait 30.6
        foreach ( entity drone in drones ) FDSelectionCheck( !IsValid( drone ), "Salvage drones expire after thirty seconds" )
        print( "[FDEXP-VERIFY] PASS five friendly native rocket drones; thirty-second expiry" )
        print( "[FDSELECT-VERIFY] FINISHED" )
        ServerCommand( "quit" )
        return
    }
    if ( [ "expansion-player", "barrage-player" ].contains( GetConVarString( "fd_rl_verify_phase" ) ) )
    {
        print( "[FDSELECT-VERIFY] FINISHED" )
        // This private listen client starts as a spectator without menu input.
        while ( GetPlayerArray().len() == 0 ) wait 0.2
        entity player = GetPlayerArray()[0]
        wait 3.0
        SetTeam( player, TEAM_MILITIA )
        DoRespawnPlayer( player, null )
        if ( GetConVarString( "fd_rl_verify_phase" ) == "barrage-player" )
        {
            // The ordinary prematch intro owns a separate ability-disable count.
            // Exercise Barrage after that native transition has completed.
            while ( GetGameState() != eGameState.Playing ) wait 0.2
            if ( !( "fdrlExpansionPlayerTest" in player.s ) ) FDExpansionPlayerSpawned( player )
        }
        return
    }
    array<entity> points = GetEntArrayByClass_Expensive( "info_spawnpoint_titan" )
    if ( !points.len() ) points = GetEntArrayByClass_Expensive( "info_spawnpoint_titan_start" )
    FDSelectionCheck( points.len() > 0, "Fixture Titan spawnpoint" )
    if ( GetConVarString( "fd_rl_verify_phase" ) == "barrage-stats" )
    {
        frameworkPersistentTitanLoadout entry = FDFW_DefaultLoadout( "#DEFAULT_TITAN_6" )
        entity titan = CreateNPCTitan( entry.loadout.setFile, TEAM_MILITIA, points[0].GetOrigin(), points[0].GetAngles() )
        SetSpawnOption_AISettings( titan, "npc_" + FDTitanGuard_Preset( GetModdedTitanClassForMods( "#DEFAULT_TITAN_6" ) ) )
        titan.ai.titanSpawnLoadout = entry.loadout
        DispatchSpawn( titan )
        entity primary = titan.GetMainWeapons()[0]
        titan.GiveWeapon( "mp_titanweapon_leadwall" )
        titan.GiveWeapon( "mp_titanweapon_barrage_core_launcher" )
        titan.SetActiveWeaponByName( "mp_titanweapon_barrage_core_launcher" )
        entity launcher = titan.GetActiveWeapon()
        float nativeReload = primary.GetWeaponSettingFloat( eWeaponVar.reload_time )
        array<string> launcherMods = launcher.GetMods()
        table ranks = { reload = 1, dash = 0, health = 0, shield = 0, ability = 0, dash_recharge = 0 }
        print( "[FDBARRAGE-VERIFY] Applying rank-one reload with Brute4, Leadwall and active Barrage launcher" )
        FDRL_ApplyEntityStats( titan, ranks, "" )
        FDSelectionCheck( fabs( primary.GetWeaponSettingFloat( eWeaponVar.reload_time ) - nativeReload / 1.2 ) < 0.01, "Brute primary keeps reload rank" )
        FDSelectionCheck( EncodeJSON( { items = launcher.GetMods() } ) == EncodeJSON( { items = launcherMods } ), "Temporary Barrage launcher keeps native mods" )
        FDRL_ApplyEntityStats( titan, ranks, "slow_reload" )
        FDSelectionCheck( EncodeJSON( { items = launcher.GetMods() } ) == EncodeJSON( { items = launcherMods } ), "Temporary launcher keeps native mods under reload curse" )
        print( "[FDBARRAGE-VERIFY] PASS native launcher protected; primary rank retained; repeated refresh and curse" )
        titan.Destroy()
        print( "[FDSELECT-VERIFY] FINISHED" )
        ServerCommand( "quit" )
        return
    }
    array<string> nativeTypes = [ "ion", "scorch", "northstar", "ronin", "tone", "legion", "vanguard" ]
    foreach ( string type in nativeTypes )
    {
        string preset = FDTitanGuard_Preset( type )
        entity titan = CreateNPCTitan( preset, TEAM_MILITIA, points[0].GetOrigin(), points[0].GetAngles() )
        SetSpawnOption_AISettings( titan, "npc_" + preset )
        titan.ai.titanSpawnLoadout.setFile = preset
        OverwriteLoadoutWithDefaultsForSetFile( titan.ai.titanSpawnLoadout )
        DispatchSpawn( titan )
        titan.ClearBossPlayer()
        titan.GetTitanSoul().capturable = false
        FDSelectionCheck( IsAlive( titan ) && GetTitanCharacterName( titan ) == type && titan.GetTeam() == TEAM_MILITIA && !IsValid( titan.GetBossPlayer() ) && !titan.GetTitanSoul().capturable, "Correct ownerless defender " + type )
        FDSelectionCheck( titan.GetMainWeapons().len() > 0, "Defender weapon " + type )
        print( "[FDSELECT-VERIFY] PASS defender=" + type + " health=" + titan.GetHealth() + " weapon=" + titan.GetMainWeapons()[0].GetWeaponClassName() )
        FDSelectionAugmentNative( titan )
        titan.Destroy()
    }
    foreach ( string type in [ "#DEFAULT_TITAN_1", "#DEFAULT_TITAN_6" ] )
    {
        frameworkPersistentTitanLoadout entry = FDFW_DefaultLoadout( type )
        table values = TitanLoadoutDefToTable( entry.loadout )
        foreach ( string key, bool functionref( string value, string property, TitanLoadoutDef acceptedLoadout ) valid in GetModdedTitanData( type ).derivedData.PersistentValuesValidation )
        {
            if ( key in entry.additionalVars ) FDSelectionCheck( valid( string( entry.additionalVars[key] ), key, entry.loadout ), "Default custom variable passes server selection validation: " + key )
            else if ( key in values ) FDSelectionCheck( valid( string( values[key] ), key, entry.loadout ), "Default custom field passes server selection validation: " + key )
        }
        entry.fileName = type == "#DEFAULT_TITAN_1" ? "T_LOADOUT_0.json" : "T_LOADOUT_1.json"
        table snapshot = FDFW_Snapshot( entry )
        FDSelectionCheck( FDFW_ValidSnapshot( snapshot ), "Custom Titan snapshot validates: " + type )
        frameworkPersistentTitanLoadout restored = FDFW_FromSnapshot( DecodeJSON( EncodeJSON( snapshot ), true ) )
        FDSelectionCheck( restored.loadout.primary == entry.loadout.primary && restored.loadout.titanClass == type && restored.loadout.passive2 == entry.loadout.passive2, "Custom loadout JSON round trip" )
        TitanLoadoutDef loadout = restored.loadout
        string primary = loadout.primary
        OverwriteLoadoutWithDefaultsForSetFile( loadout )
        FDSelectionCheck( loadout.primary == primary, "Native refresh preserves explicit custom weapons" )
        entity titan = CreateNPCTitan( loadout.setFile, TEAM_MILITIA, points[0].GetOrigin(), points[0].GetAngles() )
        SetSpawnOption_AISettings( titan, "npc_" + FDTitanGuard_Preset( GetModdedTitanClassForMods( type ) ) )
        titan.ai.titanSpawnLoadout = loadout
        DispatchSpawn( titan )
        FDSelectionCheck( IsAlive( titan ) && FDRL_TitanType( titan ) == FDFW_Type( type ), "Living Titan uses its custom soul build" )
        entity weapon = titan.GetMainWeapons()[0]
        FDSelectionCheck( weapon.GetWeaponClassName() == loadout.primary, "Custom primary equipped" )
        float reload = weapon.GetWeaponSettingFloat( eWeaponVar.reload_time )
        FDSelectionCheck( fabs( weapon.GetWeaponSettingFloat( eWeaponVar.reload_time ) - reload ) < 0.01, "Titan reload retains native baseline" )
        weapon.SetMods( [] )
        foreach ( int slot in [ OFFHAND_SPECIAL, OFFHAND_ORDNANCE, OFFHAND_ANTIRODEO ] )
        {
            entity offhand = titan.GetOffhandWeapon( slot )
            FDSelectionCheck( IsValid( offhand ), "Custom ability slot equipped" )
            float rate = offhand.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate )
            float cooldown = offhand.GetWeaponSettingFloat( eWeaponVar.charge_cooldown_time )
            array<string> mods = offhand.GetMods()
            mods.append( "fdrl_cd_titan_5" )
            offhand.SetMods( mods )
            FDSelectionCheck( fabs( offhand.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate ) - rate / 0.6 ) < 0.01, "Custom ability maximum refill rate" )
            FDSelectionCheck( fabs( offhand.GetWeaponSettingFloat( eWeaponVar.charge_cooldown_time ) - cooldown * 0.6 ) < 0.01, "Custom ability maximum cooldown" )
            mods.remove( mods.len() - 1 )
            offhand.SetMods( mods )
        }
        FDSelectionCheck( FD_GetUpgradesForTitanClass( type ).len() == 7, "Seven registered Aegis upgrades" )
        FDRL_TestSelectionStats( titan )
        print( "[FDSELECT-VERIFY] PASS custom=" + FDFW_Type( type ) + " weapon=" + loadout.primary + " core=" + loadout.coreAbility + " snapshot/reload/three cooldown slots/Aegis registry" )
        FDSelectionAugmentNative( titan )
        titan.Destroy()
    }
    FDSelectionCheck( GetPlayerArray().len() == 0, "No AI pilots or player slots" )
    print( "[FDSELECT-VERIFY] FINISHED" )
    // Graceful exit flushes the dedicated native logger's buffered final checks.
    ServerCommand( "quit" )
}

void function FDSelectionCheck( var condition, string message )
{
    if ( !condition ) throw message
}

void function FDSelectionAugmentNative( entity titan )
{
    if ( GetConVarString( "fd_rl_verify_phase" ) == "carrier-probe" ) FDExpansionCarrierProbe( titan )
    entity soul = titan.GetTitanSoul()
    entity defensive = titan.GetOffhandWeapon( OFFHAND_SPECIAL )
    bool nativeTone = FDRL_TitanType( titan ) == "tone"
    if ( nativeTone ) defensive.SetWeaponPrimaryClipCount( 0 )
    array<entity> wallsBefore = GetEntArrayByClass_Expensive( "vortex_sphere" )
    CreateParticleWallForOwnerFromDirection( titan, 6.0, <1,0,0> )
    array<entity> newWalls
    foreach ( entity wall in GetEntArrayByClass_Expensive( "vortex_sphere" ) )
        if ( !wallsBefore.contains( wall ) ) newWalls.append( wall )
    FDSelectionCheck( newWalls.len() == 1 && newWalls[0].GetHealth() == SHIELD_WALL_HEALTH, "Native wall created with normal health" )
    FDSelectionCheck( titan.GetOffhandWeapon( OFFHAND_SPECIAL ) == defensive, "Native defensive ability retained after added wall" )
    if ( nativeTone )
    {
        FDSelectionCheck( defensive.GetWeaponClassName() == "mp_titanability_particle_wall" && defensive.GetWeaponPrimaryClipCount() == 0, "Added Wall deploys while native Wall is unready, without refilling its ammo" )
        print( "[FDAUG-VERIFY] PASS Tone duplicate Wall: native ability unready; added wall creates; native ammo untouched" )
    }
    foreach ( entity wall in newWalls ) wall.Destroy()
    soul.SetShieldHealth( 100 )
    int repaired = FDPowers_RepairShield( titan )
    FDSelectionCheck( repaired == int( soul.GetShieldHealthMax() * 0.5 ), "Native Field Repair restores fifty percent" )
    soul.SetShieldHealth( soul.GetShieldHealthMax() - 100 )
    FDSelectionCheck( FDPowers_RepairShield( titan ) == 100, "Native Field Repair caps a partial restore at maximum" )
    soul.SetShieldHealth( soul.GetShieldHealthMax() )
    FDSelectionCheck( FDPowers_RepairShield( titan ) == 0, "Native Field Repair caps at maximum" )
    // The runner injects a fixture-only ownership resolver for ownerless NPCs. All native
    // damage callbacks, production Gate logic and doom handling remain unchanged.
    table builds
    table run = { builds = builds }
    table build = { augments = [ "shield_gate" ], lastStandUsed = false, coreCharge = 0.0, encoreReady = false }
    builds[FDRL_TitanType( titan )] <- build
    titan.s.fdrlFixtureRun <- run
    if ( GetConVarString( "fd_rl_verify_phase" ) == "expansion-attacks" )
    {
        FDExpansionNative( titan, build )
        return
    }
    FDRL_TestSecondWind( titan )
    titan.SetHealth( 5000 )
    soul.SetShieldHealth( 100 )
    soul.s.fdrlGateArmed <- true
    titan.TakeDamage( 500, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_xo16_vanguard } )
    FDSelectionCheck( soul.GetShieldHealth() == 0 && titan.GetHealth() == 4920, "Gate reduces break-hit health overflow by eighty percent" )
    titan.TakeDamage( 500, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_xo16_vanguard } )
    FDSelectionCheck( titan.GetHealth() == 4820, "Gate reduces subsequent active-window hits once" )
    soul.s.fdrlGateUntil = Time() - 1.0
    titan.TakeDamage( 500, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_xo16_vanguard } )
    FDSelectionCheck( titan.GetHealth() == 4320, "Gate stops reducing damage after expiry" )
    // A stale removed ID must never intercept native doom or restore health.
    build.augments = [ "emergency_reserve", "emergency_thrusters", "last_stand" ]
    print( "[FDEXP-VERIFY] Native doomed health " + FDRL_TitanType( titan ) + "=" + GetTitanSoulDoomedHealth( soul ) + " autoEject=" + SoulHasPassive( soul, ePassives.PAS_AUTO_EJECT ) )
    titan.SetHealth( 1000 )
    titan.TakeDamage( 1500, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_xo16_vanguard } )
    FDSelectionCheck( GetDoomedState( titan ), "Removed Reserve cannot prevent native doom" )
    FDSelectionCheck( !( "fdrlThrustersTriggered" in soul.s ), "Removed Thrusters cannot activate on doom" )
    WaitFrame()
    print( "[FDEXP-VERIFY] Last Stand " + FDRL_TitanType( titan ) + " doom=" + GetDoomedState( titan ) + " shield=" + soul.GetShieldHealth() + "/" + soul.GetShieldHealthMax() + " used=" + build.lastStandUsed + " soulTitan=" + soul.GetTitan() + " alive=" + IsAlive( titan ) )
    if ( !IsAlive( titan ) )
    {
        FDSelectionCheck( soul.GetShieldHealth() == 0 && build.lastStandUsed, "Last Stand cannot resurrect native immediate destruction" )
        print( "[FDEXP-VERIFY] PASS native immediate destruction bypass; MANUAL custom player doomed shield: " + FDRL_TitanType( titan ) )
        return
    }
    FDSelectionCheck( GetDoomedState( titan ) && soul.GetShieldHealth() == soul.GetShieldHealthMax() && build.lastStandUsed, "Last Stand refills shield after native doomed entry" )
    soul.SetShieldHealth( 100 )
    FDRL_LastStandDoomed( titan, null )
    WaitFrame()
    FDSelectionCheck( soul.GetShieldHealth() == 100, "Last Stand repeat callback cannot rearm" )
    int healthBefore = titan.GetHealth()
    titan.TakeDamage( 50, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_xo16_vanguard } )
    FDSelectionCheck( soul.GetShieldHealth() == 65 && titan.GetHealth() == healthBefore && GetDoomedState( titan ), "Last Stand reduces ordinary doomed shield damage by 30% and keeps doom" )
    soul.SetShieldHealth( 0 )
    // Test ordinary HP damage after native post-doom invulnerability, without waiting for bleedout.
    soul.soul.doomedStartTime = Time()-10.0
    healthBefore = titan.GetHealth()
    titan.TakeDamage( 100, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_xo16_vanguard } )
    FDSelectionCheck( abs(healthBefore-titan.GetHealth()-70)<=1 && GetDoomedState(titan), "Last Stand reduces doomed HP damage by 30%; actual="+(healthBefore-titan.GetHealth()) )
    build.augments = [ "last_stand", "melee_repair", "execution_cover", "energy_siphon" ]
    healthBefore = titan.GetHealth()
    titan.TakeDamage( 100, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_xo16_vanguard } )
    FDSelectionCheck( abs(healthBefore-titan.GetHealth()-49)<=1, "Last Stand multiplies with four-Defense reduction; actual="+(healthBefore-titan.GetHealth()) )
    healthBefore = titan.GetHealth()
    titan.TakeDamage( 100, svGlobal.worldspawn, svGlobal.worldspawn, { scriptType = DF_DOOMED_HEALTH_LOSS, damageSourceId = eDamageSourceId.mp_titanweapon_xo16_vanguard } )
    FDSelectionCheck( healthBefore-titan.GetHealth() == 100 && GetDoomedState(titan), "Last Stand leaves native doomed health drain unchanged" )
    print( "[FDAUG-VERIFY] PASS native " + FDRL_TitanType( titan ) + ": Wall/native defensive retained; Repair 50%/cap; Second Wind 100%/dedup; Gate 80%/expiry; retired Reserve inert; Last Stand 30%; retired Thrusters inert" )
}

void function FDExpansionNative( entity titan, table build )
{
    entity soul = titan.GetTitanSoul()
    array<entity> offhands = titan.GetOffhandWeapons()
    entity primary = titan.GetMainWeapons()[0]
    foreach ( string id, string name in { energy_siphon = "mp_titanweapon_fdrl_stun_laser", tether_trap = "mp_titanability_tether_trap", arc_wave = "mp_titanweapon_fdrl_arc_wave", fire_wall = "mp_titanweapon_fdrl_flame_wall", laser_shot = "mp_titanweapon_fdrl_laser_lite", cluster_missile = "mp_titanweapon_fdrl_dumbfire_rockets", tripwire = "mp_titanability_laser_trip" } )
    {
        // The NPC engine allows only one tactical even after detachment. Probe
        // tactical carriers with the separate connected-player fixture instead.
        if ( id == "tether_trap" || id == "tripwire" ) continue
        entity carrier = FDRL_NativeCarrier( titan, name )
        FDSelectionCheck( carrier.GetWeaponOwner() == titan && !carrier.IsWeaponOffhand() && carrier.GetWeaponCurrentEnergyCost() == 0, "Borrowed native carrier owner, removable inventory and independent resources: " + id )
        FDRL_NativeAttack( titan, carrier, id )
        carrier.Destroy()
        print( "[FDEXP-VERIFY] PASS " + FDRL_TitanType( titan ) + " native " + id )
    }
    for ( int i = 0; i < offhands.len(); i++ ) FDSelectionCheck( titan.GetOffhandWeapons()[i] == offhands[i], "Borrowed attacks retain each original offhand" )
    FDSelectionCheck( titan.GetMainWeapons()[0] == primary, "Borrowed attacks retain primary" )
    build.augments = [ "second_wind", "encore" ]
    FDSelectionCheck( FDRL_CoreCap( titan ) == 2.0, "Two Core augments allow 200%" )
    FDRL_CoreAttach( titan )
    SoulTitanCore_SetNextAvailableTime( soul, 1.2 )
    AddCreditToTitanCoreBuilder( titan, 1.0 )
    FDSelectionCheck( fabs( soul.GetNextCoreChargeAvailable() - 2.0 ) < 0.001, "Real native earning stops at 200% at two augments" )
    build.augments = [ "extended_operation", "second_wind", "core_guard", "encore" ]
    FDSelectionCheck( FDRL_CoreCap( titan ) == 4.0, "Four Core milestone caps at 400%" )
    SoulTitanCore_SetNextAvailableTime( soul, 3.9 )
    AddCreditToTitanCoreBuilder( titan, 1.0 )
    FDSelectionCheck( fabs( soul.GetNextCoreChargeAvailable() - 4.0 ) < 0.001 && fabs( build.coreCharge - 4.0 ) < 0.001, "Real native earning stores 400% in the equipped build" )
    entity core = titan.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    float original = core.GetCoreDuration()
    bool duration = FDRL_DurationCore( titan )
    float remainder = FDRL_CoreActivate( titan, 2.0 )
    FDSelectionCheck( fabs( remainder - ( duration ? 0.0 : 1.0 ) ) < 0.001, "Duration spends all stored charge; instant spends 100%" )
    if ( duration ) FDSelectionCheck( fabs( core.GetCoreDuration() - original * 3.0 ) < 0.01, "Actual native 200% duration with Extended" )
    if ( duration )
    {
        FDRL_ApplyEntityStats( titan, { magazine = 0, sprint = 0, ability = 0, meter = 0, pilot = 0 }, "", build )
        FDSelectionCheck( fabs( core.GetCoreDuration() - original * 3.0 ) < 0.01, "Periodic stat refresh retains active core duration" )
    }
    SoulTitanCore_SetNextAvailableTime( soul, remainder )
    FDRL_CoreStarted( titan )
    FDRL_CoreEnd( titan )
    FDSelectionCheck( soul.s.fdrlEncoreReady && fabs( core.GetCoreDuration() - original ) < 0.01, "Core end offers one Encore and restores native duration" )
    remainder = FDRL_CoreActivate( titan, soul.GetNextCoreChargeAvailable() )
    FDSelectionCheck( fabs( remainder - ( duration ? 0.0 : 1.0 ) ) < 0.001, "Encore preserves stored charge without keeping artificial refill" )
    if ( duration ) FDSelectionCheck( fabs( core.GetCoreDuration() - original * 0.75 ) < 0.01, "Encore uses half native duration" )
    SoulTitanCore_SetNextAvailableTime( soul, remainder )
    FDRL_CoreStarted( titan )
    FDRL_CoreEnd( titan )
    FDSelectionCheck( !soul.s.fdrlEncoreReady, "Encore cannot generate another Encore" )
    if ( duration )
    {
        build.augments = [ "emergency_activation", "overdrive" ]
        FDSelectionCheck( FDRL_CoreMinimum( titan ) == 1.0, "Removed Emergency Activation leaves minimum at 100%" )
        FDRL_CoreActivate( titan, 1.0 )
        FDSelectionCheck( fabs( core.GetCoreDuration() - original * 0.75 ) < 0.01, "Retired Activation is inert; Overdrive scales normal duration" )
        FDRL_CoreEnd( titan )
        build.augments = [ "extended_operation" ]
        FDRL_CoreActivate( titan, 1.0 )
        FDSelectionCheck( fabs( core.GetCoreDuration() - original * 1.5 ) < 0.01, "Extended Operation scales actual duration" )
        FDRL_CoreEnd( titan )
    }
    entity target = CreateNPCTitan( "titan_atlas_tracker", TEAM_IMC, titan.GetOrigin() + <1000,0,0>, titan.GetAngles() )
    SetSpawnOption_AISettings( target, "npc_titan_atlas_tracker" )
    target.ai.titanSpawnLoadout.setFile = "titan_atlas_tracker"
    OverwriteLoadoutWithDefaultsForSetFile( target.ai.titanSpawnLoadout )
    DispatchSpawn( target )
    target.GetTitanSoul().SetShieldHealth( 0 )
    target.SetHealth( 5000 )
    soul.s.fdrlCoreDamageScale <- 1.0
    target.TakeDamage( 100, titan, titan, { damageSourceId = eDamageSourceId.mp_titancore_salvo_core } )
    int baseline = 5000 - target.GetHealth()
    FDSelectionCheck( baseline > 0, "Native core damage fixture baseline" )
    foreach ( string id, float scale in { overdrive = 1.5, extended_operation = 0.75 } )
    {
        build.augments = [ id ]
        FDRL_CoreActivate( titan, 1.0 )
        target.SetHealth( 5000 )
        target.TakeDamage( 100, titan, titan, { damageSourceId = eDamageSourceId.mp_titancore_salvo_core } )
        FDSelectionCheck( fabs( ( 5000 - target.GetHealth() ) - baseline * scale ) < 1.1, "Real native core damage scaling: " + id )
        target.SetHealth( 5000 )
        target.TakeDamage( 100, titan, titan, { damageSourceId = eDamageSourceId.mp_titanweapon_salvo_rockets } )
        FDSelectionCheck( 5000 - target.GetHealth() == baseline, "Ordinary tracking rockets keep normal damage during a modified core" )
        FDRL_CoreEnd( titan )
    }
    target.Destroy()
    build.augments = [ "shield_gate" ]
    print( "[FDEXP-VERIFY] PASS " + FDRL_TitanType( titan ) + " 200%/400%/spending/native duration/Encore/core damage only" )
}

void function FDExpansionCarrierProbe( entity titan )
{
    print( "[FDEXP-PROBE] offhand count=" + OFFHAND_COUNT + " melee=" + OFFHAND_MELEE + " inventory=" + OFFHAND_INVENTORY + " equipment=" + OFFHAND_EQUIPMENT )
    array<entity> before = titan.GetMainWeapons()
    entity weapon = CreateWeaponEntityByNameWithPhysics( "mp_titanweapon_laser_lite", titan.GetOrigin(), titan.GetAngles() )
    titan.GiveExistingWeapon( weapon )
    print( "[FDEXP-PROBE] owner=" + weapon.GetOwner() + " weaponOwner=" + weapon.GetWeaponOwner() )
    print( "[FDEXP-PROBE] inventory before=" + before.len() + " after=" + titan.GetMainWeapons().len() + " index=" + weapon.GetInventoryIndex() )
    FDSelectionCheck( weapon.GetWeaponOwner() == titan, "Standalone carrier resolves native weapon owner" )
    WeaponPrimaryAttackParams attack
    attack.pos = titan.EyePosition()
    attack.dir = titan.GetPlayerOrNPCViewVector()
    OnWeaponPrimaryAttack_titanweapon_laser_lite( weapon, attack )
    titan.TakeWeapon_NoDelete( weapon.GetWeaponClassName() )
    print( "[FDEXP-PROBE] detached owner=" + weapon.GetOwner() + " weaponOwner=" + weapon.GetWeaponOwner() + " inventory=" + titan.GetMainWeapons().len() )
    weapon.Destroy()
    print( "[FDEXP-PROBE] native standalone Laser Shot fired" )
}
