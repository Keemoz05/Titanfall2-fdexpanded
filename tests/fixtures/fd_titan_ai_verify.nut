void function FDAIVerify_Init()
{
    FDTitanGuard_Init()
    if ( GetConVarInt( "hostport" ) == 37018 )
        AddCallback_EntitiesDidLoad( FDAIVerify_Loaded )
}

void function FDAIVerify_Loaded()
{
    thread FDAIVerify_Run()
}

void function FDAIVerify_Check( bool passed, string name )
{
    if ( !passed )
        aiVerify.failures++
    print( "[FDAI-VERIFY] " + ( passed ? "PASS " : "FAIL " ) + name )
}

entity function FDAIVerify_Titan( vector origin )
{
    entity titan = CreateNPCTitan( "titan_atlas_stickybomb", TEAM_MILITIA, origin, < 0, 0, 0 > )
    SetSpawnOption_AISettings( titan, "npc_titan_atlas_stickybomb" )
    titan.ai.titanSpawnLoadout.setFile = "titan_atlas_stickybomb"
    OverwriteLoadoutWithDefaultsForSetFile( titan.ai.titanSpawnLoadout )
    SetSpawnOption_NPCTitan( titan, TITAN_MERC )
    DispatchSpawn( titan )
    titan.ClearBossPlayer()
    titan.GetTitanSoul().ClearBossPlayer()
    titan.GetTitanSoul().capturable = false
    titan.DisableNPCFlag( NPC_ALLOW_INVESTIGATE | NPC_ALLOW_PATROL )
    titan.DisableBehavior( "Follow" )
    titan.EnableNPCFlag( NPC_IGNORE_ALL )
    return titan
}

void function FDAIVerify_Run()
{
    wait 1.0
    print( "[FDAI-VERIFY] BEGIN map=" + GetMapName() )
    FDTitanTeam_EnsureNames()
    array<string> names=clone file.names
    FDAIVerify_Check(FDTitanTeam_NamesValid(names),"Three distinct friendly names come from the player's list")
    FDTitanTeam_EnsureNames()
    FDAIVerify_Check(names[0]==file.names[0] && names[1]==file.names[1] && names[2]==file.names[2],"Retry/replacement setup retains friendly slot names")
    FDAIVerify_Check(!FDTitanTeam_NamesValid(["Aimbot","Aimbot","NumNutz"]) && !FDTitanTeam_NamesValid(["Aimbot","Attacker 1","NumNutz"]),"Checkpoint rejects duplicate or unknown friendly names")
    table snapshot=DecodeJSON(EncodeJSON(FDTitanTeam_Capture()),true)
    file.names.clear()
    waitthread FDTitanTeam_Restore(snapshot)
    FDAIVerify_Check(names[0]==file.names[0] && names[1]==file.names[1] && names[2]==file.names[2],"JSON/checkpoint restoration retains friendly names")
    delete snapshot.names
    waitthread FDTitanTeam_Restore(snapshot)
    FDAIVerify_Check(FDTitanTeam_NamesValid(file.names),"Legacy checkpoints without names remain supported")
    array<entity> spawns = GetEntArrayByClass_Expensive( "info_spawnpoint_titan" )
    if ( spawns.len() == 0 )
        spawns = GetEntArrayByClass_Expensive( "info_spawnpoint_titan_start" )
    FDAIVerify_Check( spawns.len() > 0, "Titan spawnpoints available" )
    if ( spawns.len() == 0 )
        return
    vector ornull start = NavMesh_ClampPointForHullWithExtents( spawns[0].GetOrigin(), HULL_TITAN, < 512, 512, 512 > )
    FDAIVerify_Check( start != null, "Titan navigation start available" )
    if ( start == null )
        return
    expect vector( start )
    entity titan = FDAIVerify_Titan( start )
    wait 0.5
    FDAIVerify_Check( IsAlive( titan ) && titan.GetTeam() == TEAM_MILITIA && !IsValid( titan.GetBossPlayer() ) && !titan.GetTitanSoul().capturable && GetPlayerArray().len() == 0, "native ownerless team-3 Titan; no player slots" )
    file.home = start
    entity tripwire = CreateEntity( "prop_script" )
    tripwire.SetOrigin( start + < 200, 0, 0 > )
    SetTeam( tripwire, TEAM_IMC )
    DispatchSpawn( tripwire )
    tripwire.SetMaxHealth( 100 )
    tripwire.SetHealth( 100 )
    FDTitanMotion propTarget
    propTarget.target = tripwire
    FDAIVerify_Check( !FDTitanTeam_LiveEnemy( tripwire ) && !FDTitanTeam_NeedsFiringPoint( titan, tripwire ) && FDTitanTeam_FindAttackPoint( titan, tripwire ) == null && FDTitanTeam_FindGroundEnemy( titan, propTarget ) != tripwire, "live enemy CScriptProp never enters NPC navigation or AI-settings calls" )
    tripwire.Destroy()
    float budgetStarted = Time()
    for ( int i = 0; i < 7; i++ ) FDTitanTeam_SearchStep()
    FDAIVerify_Check( Time() > budgetStarted && file.searchPoints <= FD_SEARCH_POINTS_PER_FRAME, "shared search budget yields across native frames" )

    SetGlobalNetBool( "FD_waveActive", true )
    array<vector> lane1 = FDTitanTeam_PatrolPoints( start, 1, false )
    array<vector> lane2 = FDTitanTeam_PatrolPoints( start, 2, false )
    FDAIVerify_Check( lane1.len() == 3 && lane2.len() == 3 && Distance( lane1[0], lane2[0] ) > 600.0, "attacker lanes are separate" )
    for ( int slot = 1; slot <= 2; slot++ )
    {
        int reachable = 0
        foreach ( vector raw in FDTitanTeam_PatrolPoints( start, slot, false ) )
        {
            vector ornull point = NavMesh_ClampPointForHullWithExtents( raw, HULL_TITAN, < 192, 192, 256 > )
            if ( point == null )
                continue
            expect vector( point )
            if ( NavMesh_IsPosReachableForAI( titan, point ) )
            {
                reachable++
                print( "[FDAI-VERIFY] route slot=" + slot + " point=" + point )
            }
        }
        // The established Homestead/Canal lanes have two reachable checkpoints.
        // Relic uses generic offsets: record their coverage without claiming a
        // full map-specific route test. Its target/class regression is separate.
        int required = GetMapName() == "mp_grave" ? 1 : 2
        FDAIVerify_Check( reachable >= required, "reachable patrol checkpoints slot=" + slot + " count=" + reachable + " required=" + required )
    }
    SetGlobalNetBool( "FD_waveActive", false )
    array<vector> intermission = FDTitanTeam_PatrolPoints( start, 1, false )
    FDAIVerify_Check( Distance( intermission[0], intermission[1] ) <= 400.0 && Distance( intermission[0], intermission[2] ) <= 400.0, "intermission patrol stays near interception point" )
    bool closeGuard = true
    foreach ( vector point in FDTitanTeam_PatrolPoints( start, 0, true ) )
        closeGuard = closeGuard && Distance( start, point ) <= FD_GUARD_HOME_RADIUS
    FDAIVerify_Check( closeGuard, "defender patrol points inside home radius" )

    FDTitanMotion stalled
    stalled.goal = titan.GetOrigin() + < 800, 0, 0 >
    stalled.bestDistance = 800.0
    stalled.progressAt = Time() - 7.0
    FDAIVerify_Check( FDTitanTeam_Stalled( titan, stalled ), "no-progress timeout detects wall-sticking" )
    stalled.bestDistance = 1000.0
    FDAIVerify_Check( !FDTitanTeam_Stalled( titan, stalled ), "real movement progress resets timeout" )

    entity spectre = CreateNPCFromAISettings( "npc_spectre_mortar", TEAM_IMC, start + < 0, 0, 600 >, < 0, 0, 0 > )
    DispatchSpawn( spectre )
    spectre.EnableNPCFlag( NPC_IGNORE_ALL )
    wait 0.1
    FDAIVerify_Check( IsAlive( spectre ) && spectre.GetTeam() == TEAM_IMC, "live enemy Mortar Spectre fixture" )
    spectre.SetOrigin( titan.GetOrigin() + < 0, 0, 600 > )
    FDAIVerify_Check( FDTitanTeam_NeedsFiringPoint( titan, spectre ), "Mortar Spectre requires firing position" )
    FDAIVerify_Check( !FDTitanTeam_HasShot( titan, spectre, titan.GetOrigin() ), "directly below elevated target is not usable aim" )
    vector ornull firing = FDTitanTeam_FindAttackPoint( titan, spectre )
    bool safeFiring = true
    if ( firing != null )
    {
        expect vector( firing )
        safeFiring = NavMesh_IsPosReachableForAI( titan, firing ) && Distance2D( firing, spectre.GetOrigin() ) >= 500.0 && FDTitanTeam_HasShot( titan, spectre, firing )
        print( "[FDAI-VERIFY] elevated synthetic target firing point=" + firing )
    }
    FDAIVerify_Check( safeFiring, "elevated goal is reachable clear stand-off or safely rejected" )
    bool blockedRay = false
    foreach ( vector offset in [ < 3000, 0, 0 >, < -3000, 0, 0 >, < 0, 3000, 0 >, < 0, -3000, 0 > ] )
    {
        spectre.SetOrigin( titan.GetOrigin() + offset )
        TraceResults wall = TraceLine( titan.EyePosition(), spectre.GetWorldSpaceCenter(), [ titan, spectre ], TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_NONE )
        if ( !wall.startSolid && wall.fraction < 0.98 )
        {
            blockedRay = !FDTitanTeam_HasShot( titan, spectre, titan.GetOrigin() )
            break
        }
    }
    FDAIVerify_Check( blockedRay, "real map wall occlusion rejects firing from current position" )
    spectre.SetOrigin( titan.GetOrigin() + < 0, 0, 5000 > )
    FDAIVerify_Check( FDTitanTeam_FindAttackPoint( titan, spectre ) == null, "unusable elevated target rejected instead of wall goal" )
    FDTitanMotion deferred
    deferred.target = spectre
    titan.SetEnemy( spectre )
    FDTitanTeam_DeferTarget( titan, deferred, spectre, "verification" )
    FDAIVerify_Check( FDTitanTeam_IsDeferred( deferred, spectre ) && FDTitanTeam_FindGroundEnemy( titan, deferred ) != spectre && deferred.target == null, "blocked target skipped on reselection" )
    deferred.deferred[spectre].retryAt = Time() - 1.0
    FDTitanTeam_PruneDeferred( deferred, titan )
    FDAIVerify_Check( !FDTitanTeam_IsDeferred( deferred, spectre ), "deferred target becomes eligible again" )
    FDTitanTeam_DeferTarget( titan, deferred, spectre, "verification repeated" )
    FDAIVerify_Check( deferred.deferred[spectre].failures == 2 && deferred.deferred[spectre].retryAt - Time() >= 39.0, "unchanged repeated failure backs off to 40 seconds" )
    FDTitanTeam_DeferTarget( titan, deferred, spectre, "verification repeated again" )
    FDAIVerify_Check( deferred.deferred[spectre].failures == 3 && deferred.deferred[spectre].retryAt - Time() <= 60.0, "failed-search backoff is capped at 60 seconds" )
    spectre.SetOrigin( spectre.GetOrigin() + < 400, 0, 0 > )
    FDTitanTeam_PruneDeferred( deferred, titan )
    FDAIVerify_Check( !FDTitanTeam_IsDeferred( deferred, spectre ), "target movement releases failed-position cache early" )
    FDTitanTeam_DeferTarget( titan, deferred, spectre, "verification Titan movement" )
    deferred.deferred[spectre].titanOrigin = titan.GetOrigin() + < 400, 0, 0 >
    FDTitanTeam_PruneDeferred( deferred, titan )
    FDAIVerify_Check( !FDTitanTeam_IsDeferred( deferred, spectre ), "Titan movement releases failed-position cache early" )
    FDTitanTeam_Recover( titan, deferred, 1 )
    FDAIVerify_Check( ( deferred.activeGoal && deferred.mode == "recover" && NavMesh_IsPosReachableForAI( titan, deferred.goal ) ) || ( !deferred.activeGoal && deferred.mode == "waiting-for-patrol" ), "blocked-target recovery uses reachable step or safe wait" )
    titan.AssaultSetFightRadius( FD_ATTACK_FIGHT_RADIUS )
    spectre.Destroy()
    titan.ClearEnemy()

    FDTitanMotion patrol
    FDTitanTeam_Patrol( titan, patrol, start, 1, false )
    FDAIVerify_Check( patrol.activeGoal && patrol.mode == "patrol" && NavMesh_IsPosReachableForAI( titan, patrol.goal ), "quiet attacker receives reachable patrol order" )
    entity drone = CreateNPCFromAISettings( "npc_drone_plasma_fd", TEAM_IMC, start + < 800, 0, 500 >, < 0, 0, 0 > )
    DispatchSpawn( drone )
    drone.EnableNPCFlag( NPC_IGNORE_ALL )
    wait 0.1
    bool airInterrupt = FDTitanTeam_PausePatrolForEnemy( titan, patrol, drone )
    FDAIVerify_Check( IsAirDrone( drone ) && airInterrupt && patrol.mode == "combat" && !patrol.activeGoal, "supplied live air-target decision interrupts patrol" )
    print( "[FDAI-VERIFY] NOTE native air sensing/target acquisition remains manual; empty server did not acquire the drone" )
    drone.Destroy()
    titan.ClearEnemy()
    titan.EnableNPCFlag( NPC_IGNORE_ALL )
    titan.AssaultPointClamped( titan.GetOrigin() )

    thread FDTitanTeam_Attack( titan, 1 )
    wait 2.0
    FDAIVerify_Check( titan in file.movement, "attacker controller runs with native APIs" )
    if ( titan in file.movement )
        FDTitanTeam_PrintMovement( titan )
    vector before = titan.GetOrigin()
    wait 5.0
    print( "[FDAI-VERIFY] native patrol displacement=" + Distance( before, titan.GetOrigin() ) + "; full routes/combat remain manual" )
    titan.Die( svGlobal.worldspawn, svGlobal.worldspawn, { scriptType = DF_SKIP_DAMAGE_PROT | DF_SKIPS_DOOMED_STATE | DF_GIB, damageSourceId = eDamageSourceId.round_end } )
    wait 0.1
    FDAIVerify_Check( !( titan in file.movement ), "death retires movement state" )

    entity guard = FDAIVerify_Titan( start )
    entity named=FDTitanTeam_CreateNPC("titan_atlas_stickybomb",start+<500,0,0>,<0,0,0>,file.names[0],false)
    FDAIVerify_Check(named.GetTitle()==file.names[0],"Native title shows the chosen name without role prefixes")
    named.Destroy()
    file.defender = guard
    thread FDTitanGuard_Guard( guard, start )
    wait 2.0
    FDAIVerify_Check( guard in file.movement, "guard controller runs with native APIs" )
    if ( guard in file.movement )
    {
        FDTitanMotion guardMotion = file.movement[guard]
        FDAIVerify_Check( !guardMotion.activeGoal || Distance( guardMotion.goal, start ) <= FD_GUARD_HOME_RADIUS, "actual defender patrol order stays inside home radius" )
        FDTitanTeam_PrintMovement( guard )
    }
    guard.Die( svGlobal.worldspawn, svGlobal.worldspawn, { scriptType = DF_SKIP_DAMAGE_PROT | DF_SKIPS_DOOMED_STATE | DF_GIB, damageSourceId = eDamageSourceId.round_end } )
    wait 0.1
    FDAIVerify_Check( !( guard in file.movement ), "guard death retires movement state" )
    file.defender = null
    print( "[FDAI-VERIFY] FINISHED failures=" + aiVerify.failures + "; fixtures only, not gameplay confirmation" )
    // This native logger buffers its final file block on an empty server.
    // Emit enough trailing text to make the completion/result block readable
    // before the runner stops its own process. This is test-profile output only.
    for ( int i = 0; i < 64; i++ )
        print( "[FDAI-FLUSH] Completed native AI fixtures; real rooftop combat, native air sensing, whole routes and retry gameplay remain manual. Buffer flush " + i )
}
