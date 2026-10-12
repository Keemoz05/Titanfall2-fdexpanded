untyped
global function FDBarragePlayerNative

void function FDBarragePlayerNative( entity player )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    wait 1.0
    player.SetInvulnerable()
    array<entity> points = GetEntArrayByClass_Expensive( "info_spawnpoint_titan" )
    frameworkPersistentTitanLoadout entry = FDFW_DefaultLoadout( "#DEFAULT_TITAN_6" )
    entity titan = CreateNPCTitan( entry.loadout.setFile, TEAM_MILITIA, points[0].GetOrigin(), points[0].GetAngles() )
    SetSpawnOption_AISettings( titan, "npc_" + FDTitanGuard_Preset( GetModdedTitanClassForMods( "#DEFAULT_TITAN_6" ) ) )
    titan.ai.titanSpawnLoadout = entry.loadout
    DispatchSpawn( titan )
    PilotBecomesTitan( player, titan )
    wait 3.0
    FDSelectionCheck( player.IsTitan() && FDRL_TitanType( player ) == "brute4", "Actual player Brute4 transfer" )
    local run = FDRL_Run( player )
    local build = run.builds.brute4
    run.shared.powerReady.clear()
    run.shared.augments = [ "heat_shield", "fire_wall", "core_guard", "core_aftershock" ]
    int gunCount = GetConVarInt( "fd_rl_verify_barrage_guns" )
    if ( gunCount >= 2 ) run.shared.augments.append( "backup_leadwall" )
    if ( gunCount >= 3 ) run.shared.augments.append( "backup_xo16" )
    run.shared.ranks.magazine = 1
    FDRL_SyncBuilds( run )
    FDRL_ExpansionApply( player, run )
    array<entity> guns = player.GetMainWeapons()
    array<entity> offhands = player.GetOffhandWeapons()
    FDSelectionCheck( guns.len() == gunCount, "Selected native and backup inventory" )
    entity core = player.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    float originalDuration = core.GetCoreDuration()
    entity soul = player.GetTitanSoul()
    entity pulseTarget=CreateNPCTitan("titan_atlas_tracker",TEAM_IMC,player.GetOrigin()-AnglesToForward(player.GetAngles())*180.0,player.GetAngles())
    SetSpawnOption_AISettings(pulseTarget,"npc_titan_atlas_tracker")
    DispatchSpawn(pulseTarget)
    pulseTarget.SetMaxHealth(300000)
    pulseTarget.SetHealth(300000)
    pulseTarget.SetNoTarget(true)
    pulseTarget.s.fdTestPulses <- 0
    AddDamageCallbackSourceID(eDamageSourceId["fdrl_core_aftershock"],void function(entity victim,var info)
    {
        if("fdTestPulses" in victim.s) victim.s.fdTestPulses++
    })
    OnThreadEnd(void function() : (pulseTarget) { if(IsValid(pulseTarget)) pulseTarget.Destroy() })
    for ( int cycle = 0; cycle < 3; cycle++ )
    {
        if ( cycle == 1 )
            run.shared.augments.extend( [ "emergency_activation", "overdrive", "extended_operation", "encore" ] )
        FDRL_SyncBuilds( run )
        float charge = cycle == 1 ? 2.0 : cycle == 0 ? 1.0 : 0.0
        FDSelectionCheck( cycle != 2 || build.encoreReady, "Encore retained after normal gun and ability use" )
        SoulTitanCore_SetNextAvailableTime( soul, charge )
        print( "[FDBARRAGE-PLAYER] BEGIN cycle=" + cycle + "; encore=" + build.encoreReady + "; minimum=" + FDRL_CoreMinimum( player ) + "; coreAmmo=" + core.GetWeaponPrimaryClipCount() + "; offhandStack=" + player.p.disableOffhandWeaponsStackCount )
        if ( cycle == 0 && gunCount == 3 )
        {
            FDRL_ExpansionPower( player, "heat_shield", false )
            wait 1.2
            FDSelectionCheck( IsVortexing( player ), "Held native shield before core" )
        }
        if ( cycle == 1 )
        {
            FDRL_ExpansionPower( player, "fire_wall", false )
            wait 0.05
        }
        ServerToClientStringCommand( player, "fd_barrage_verify core" )
        float deadline = Time() + 8.0
        while ( Time() < deadline && !( "fdrlBarrageActive" in player.s ) ) WaitFrame()
        FDSelectionCheck( "fdrlBarrageActive" in player.s, "Native core input starts Barrage cycle " + cycle )
        FDSelectionCheck(pulseTarget.s.fdTestPulses==cycle,"Duration Aftershock does not pulse on activation")
        FDSelectionCheck(soul.s.fdrlCoreActive && soul.s.fdrlCoreStarted,"Native duration Core activates Guard lifecycle")
        deadline = Time() + 3.0
        while ( Time() < deadline && ( !IsValid( player.GetActiveWeapon() ) || player.GetActiveWeapon().GetWeaponClassName() != "mp_titanweapon_barrage_core_launcher" ) ) WaitFrame()
        wait 0.7
        entity launcher = player.GetActiveWeapon()
        FDSelectionCheck( IsValid( launcher ) && launcher.GetWeaponClassName() == "mp_titanweapon_barrage_core_launcher", "Native Barrage launcher deployed" )
        FDSelectionCheck( !IsVortexing( player ) && !( "fdrlHeldShield" in player.s ), "Core closes borrowed shield" )
        foreach ( string mod in launcher.GetMods() ) FDSelectionCheck( mod.find( "fdrl_" ) != 0, "Launcher keeps only its native kit mods" )
        float expectedDuration = originalDuration * ( cycle == 1 ? 2.25 : cycle == 2 ? 0.5625 : 1.0 )
        FDSelectionCheck( fabs( core.GetCoreDuration() - expectedDuration ) < 0.01, "Native scaled core timer and Encore" )
        int coreGunCount = minint( gunCount + 1, 3 )
        FDSelectionCheck( player.GetMainWeapons().len() == coreGunCount, "Barrage temporary inventory size" )
        FDRL_SyncBuilds( run )
    FDRL_ExpansionApply( player, run )
        FDSelectionCheck( player.GetMainWeapons().len() == coreGunCount, "Periodic backup apply leaves reserved core slot intact" )
        build.powerReady.fire_wall <- 0.0
        FDRL_ExpansionPower( player, "fire_wall", false )
        FDSelectionCheck( build.powerReady.fire_wall == 0.0 && player.GetActiveWeapon() == launcher, "Borrowed cast blocked during core without consuming cooldown" )
        FDRL_ApplyEntityStats( player, build.ranks, "slow_reload", build )
        int beforeShots = "fdBarrageShots" in player.s ? expect int( player.s.fdBarrageShots ) : 0
        ServerToClientStringCommand( player, "fd_barrage_verify fire" )
        wait 0.6
        FDSelectionCheck( "fdBarrageShots" in player.s && player.s.fdBarrageShots > beforeShots, "Native player Barrage launcher actually fires" )
        deadline = Time() + expectedDuration + 3.0
        while ( Time() < deadline && "fdrlBarrageActive" in player.s ) WaitFrame()
        FDSelectionCheck( !( "fdrlBarrageActive" in player.s ), "Native Barrage ends and clears slot guard" )
        print("[FDBARRAGE-PLAYER] pulse="+pulseTarget.s.fdTestPulses+" serial="+soul.s.fdrlCoreSerial+" triggered="+("fdrlAftershockSerial" in soul.s?soul.s.fdrlAftershockSerial:-1)+" deadlineDelta="+(soul.s.fdrlCoreNaturalEnd-Time())+" context="+player.ContextAction_IsActive()+" parent="+(player.GetParent()!=null))
        print("[FDBARRAGE-PLAYER] target distance="+Distance(player.GetWorldSpaceCenter(),pulseTarget.GetWorldSpaceCenter())+" trace="+TraceLine(player.GetWorldSpaceCenter(),pulseTarget.GetWorldSpaceCenter(),[player,pulseTarget],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE).fraction)
        FDSelectionCheck(pulseTarget.s.fdTestPulses==cycle+1,"Native duration Core completes with one Aftershock")
        FDSelectionCheck(soul.s.fdrlCoreGuardUntil<=Time(),"Duration Guard ends with the native Core")
        foreach ( entity gun in guns ) FDSelectionCheck( player.GetMainWeapons().contains( gun ), "Exact original and backup guns return" )
        FDSelectionCheck( player.GetMainWeapons().len() == gunCount, "No leaked temporary core gun" )
        for ( int i = 0; i < offhands.len(); i++ ) FDSelectionCheck( player.GetOffhandWeapons()[i] == offhands[i], "Native offhands retained" )
        wait 0.8
        FDSelectionCheck( !FDRL_CoreControlsWeapons( player ), "Core releases added ability guard" )
        FDSelectionCheck( player.p.disableOffhandWeaponsStackCount == 0, "Core releases native offhand disable stack" )
        deadline = Time() + 3.0
        while ( Time() < deadline && ( !IsValid( player.GetActiveWeapon() ) || !player.GetActiveWeapon().IsReadyToFire() ) ) WaitFrame()
        entity active = player.GetActiveWeapon()
        FDSelectionCheck( IsValid( active ) && guns.contains( active ) && active.IsReadyToFire(), "Original main weapon is deployed and ready after core" )
        int beforePrimary = "fdBruteShots" in player.s ? expect int( player.s.fdBruteShots ) : 0
        player.SetActiveWeaponByName( "mp_titanweapon_brute4_quad_rocket" )
        deadline = Time() + 3.0
        while ( Time() < deadline && ( !IsValid( player.GetActiveWeapon() ) || player.GetActiveWeapon().GetWeaponClassName() != "mp_titanweapon_brute4_quad_rocket" || !player.GetActiveWeapon().IsReadyToFire() ) ) WaitFrame()
        ServerToClientStringCommand( player, "fd_barrage_verify fire-main" )
        deadline = Time() + 4.5
        while ( Time() < deadline && !( "fdBruteShots" in player.s && player.s.fdBruteShots > beforePrimary ) ) WaitFrame()
        FDSelectionCheck( "fdBruteShots" in player.s && player.s.fdBruteShots > beforePrimary, "Normal Brute main weapon actually fires after core" )
        wait 0.6 // Let the client release the separate test firing source.
        entity ordnance = player.GetOffhandWeapon( OFFHAND_RIGHT )
        ordnance.SetWeaponPrimaryClipCount( ordnance.GetWeaponPrimaryClipCountMax() )
        int beforeGrenades = "fdBruteGrenades" in player.s ? expect int( player.s.fdBruteGrenades ) : 0
        ServerToClientStringCommand( player, "fd_barrage_verify ordnance" )
        wait 1.0
        FDSelectionCheck( "fdBruteGrenades" in player.s && player.s.fdBruteGrenades > beforeGrenades, "Native ordnance actually fires after core" )
        deadline = Time() + 4.0
        while ( Time() < deadline && ( !IsValid( player.GetActiveWeapon() ) || player.GetActiveWeapon().IsWeaponOffhand() || !player.GetActiveWeapon().IsReadyToFire() ) ) WaitFrame()
        build.powerReady.heat_shield <- 0.0
        FDRL_ExpansionPower( player, "heat_shield", false )
        deadline = Time() + 3.0
        while ( Time() < deadline && !IsVortexing( player ) ) WaitFrame()
        FDSelectionCheck( IsVortexing( player ), "Borrowed ability works after core" )
        FDRL_ExpansionPower( player, "heat_shield", true )
        deadline = Time() + 3.0
        while ( Time() < deadline && ( "fdrlHeldShield" in player.s || !IsValid( player.GetActiveWeapon() ) || !guns.contains( player.GetActiveWeapon() ) || !player.GetActiveWeapon().IsReadyToFire() ) ) WaitFrame()
        FDSelectionCheck( !( "fdrlHeldShield" in player.s ) && IsValid( player.GetActiveWeapon() ) && guns.contains( player.GetActiveWeapon() ) && player.GetActiveWeapon().IsReadyToFire(), "Main gun returns ready after post-core borrowed shield" )
        wait 0.3 // Allow the client to finish the same native deployment.
        print( "[FDBARRAGE-PLAYER] PASS cycle=" + cycle + " native activation/fire/end; timer=" + expectedDuration + "; exact inventory; post-core main fire, native ordnance and borrowed shield" )
        wait 0.5
    }
    FDSelectionCheck( !build.encoreReady, "Encore does not chain" )
    // Return the test player to a pilot before closing the private fixture.
    entity restoredTitan = CreateAutoTitanForPlayer_ForTitanBecomesPilot( player )
    DispatchSpawn( restoredTitan )
    TitanBecomesPilot( player, restoredTitan )
    FDSelectionCheck( !player.IsTitan() && restoredTitan.GetMainWeapons().len() == gunCount, "Native disembark retains restored gun build" )
    FDSelectionCheck( !HasWeapon( restoredTitan, "mp_titanweapon_barrage_core_launcher" ), "Disembark has no leftover core launcher" )
    wait 3.0
    print( "[FDBARRAGE-PLAYER] FINISHED" )
    // Restore the pilot before disconnect so the Titan core HUD has stopped.
    // A graceful disconnect also flushes the native logger's buffered records.
    ServerCommand( "disconnect" )
}
