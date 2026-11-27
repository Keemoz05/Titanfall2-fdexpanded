untyped
global function FDTitanGuard_Init
global function FDTitanGuard_CreateIon
global function FDTitanTeam_CreateNPC
global function FDTitanGuard_Preset
global function FDTitanTeam_RespawnDeadline
global function FDTitanTeam_Capture
global function FDTitanTeam_Restore
global function FDTitanTeam_NamesValid
global function FDTitanTeam_Status
global function FDTitanTeam_Command
global function FDTitanTeam_CommandValid
global function FDTitanTeam_ClearOfHarvester
global function FDTitanTeam_FindGuardPost

const float FD_GUARD_FIGHT_RADIUS = 600.0
const float FD_GUARD_RETURN_RADIUS = 900.0
const float FD_GUARD_HOME_RADIUS = 300.0
const float FD_ATTACK_FIGHT_RADIUS = 800.0
const float FD_MOVE_STALL_TIME = 6.0
const float FD_LEDGE_MIN_DROP = 96.0
const float FD_LEDGE_MAX_DROP = 480.0
const float FD_LEDGE_RETRY_TIME = 8.0
const float FD_TARGET_RETRY_TIME = 20.0
const float FD_FRIENDLY_RESPAWN_DELAY = 30.0
const int FD_SEARCH_POINTS_PER_FRAME = 2
const array<string> FD_FRIENDLY_NAMES = [ "Aimbot", "Archimedes!", "ChuckleNutes", "NumNutz", "TinyBabyMan" ]

struct FDTitanDeferred {
    float retryAt = 0.0
    vector targetOrigin = < 0, 0, 0 >
    vector titanOrigin = < 0, 0, 0 >
    int failures = 0
}

struct FDTitanMotion {
    string mode = "idle"
    entity target = null
    vector targetOrigin = < 0, 0, 0 >
    vector goal = < 0, 0, 0 >
    bool activeGoal = false
    bool firingGoal = false
    float bestDistance = 0.0
    float progressAt = 0.0
    float pauseUntil = 0.0
    float travelUntil = 0.0
    int patrolIndex = 0
    bool waveActive = false
    table<entity, FDTitanDeferred> deferred
    vector rejectedGoal = < 0, 0, 0 >
    float rejectUntil = 0.0
    array<vector> failedGoals
    array<float> failedUntil
    vector progressOrigin = <0,0,0>
    float movementAt = 0.0
    float ledgeCheckAt = 0.0
}

struct {
    array<string> chassis = [ "", "", "" ]
    array<string> kits = [ "", "", "" ]
    array<string> orders = [ "defend", "attack", "attack" ]
    array<bool> called = [ false, false, false ]
    array<string> buyers = [ "", "", "" ]
    array<int> revisions = [ 0, 0, 0 ]
    entity defender = null
    string defenderType = ""
    float defenderRespawnAt = 0.0
    bool managerRunning = false
    bool restoring = false
    float searchFrame = -1.0
    int searchPoints = 0
    int drops = 0
    array<string> names
    vector home = < 0, 0, 0 >
    array<entity> attackers = [ null, null ]
    array<int> attackerDrops = [ 0, 0 ]
    array<float> attackerRespawnAt = [ 0.0, 0.0 ]
    table<entity, FDTitanMotion> movement
    array<vector> attackerSpawnPoints = [ < 0, 0, 0 >, < 0, 0, 0 > ]
    array<string> attackerPresets = [ "titan_atlas_stickybomb", "titan_ogre_meteor", "titan_stryder_sniper",
        "titan_stryder_leadwall", "titan_atlas_tracker", "titan_ogre_minigun" ]
} file

void function FDTitanGuard_Init()
{
    if ( GAMETYPE != "fd" )
        return
    AddCallback_GameStateEnter( eGameState.Playing, FDTitanGuard_OnPlaying )
    RegisterSignal("FDTitanTeam_OrderChanged")
    AddClientCommandCallback( "fd_titan_status", FDTitanGuard_Status )
    print( "[FDTITAN] Ready v0.4.1: native team, 30-second replacement delay, quiet patrols and reachable firing positions. No AI pilots." )
}

void function FDTitanGuard_OnPlaying()
{
    if ( file.managerRunning )
        return
    file.managerRunning = true
    thread FDTitanGuard_Manager()
}

void function FDTitanGuard_Manager()
{
    FDTitanTeam_EnsureNames()
    svGlobal.levelEnt.EndSignal("CleanUpEntitiesForRoundEnd")
    OnThreadEnd(void function()
    {
        file.managerRunning=false
        foreach(entity titan in [file.defender,file.attackers[0],file.attackers[1]])
            if(IsValid(titan)) titan.Destroy()
        file.defender=null
        file.attackers=[null,null]
        file.defenderRespawnAt=0.0
        file.attackerRespawnAt=[0.0,0.0]
        file.movement.clear()
    })
    while(GetGameState()==eGameState.Playing)
    {
        if(file.restoring || FDRL_CheckpointBusy()) { WaitFrame(); continue }
        entity harvester=GetGlobalNetEnt("FD_activeHarvester")
        if(!IsValid(harvester)) { wait 0.25; continue }
        if(!IsHarvesterAlive(harvester)) return
        for(int i=0;i<3;i++)
        {
            // Uncalled slots have no death/replacement deadline.
            if(!file.called[i]) continue
            entity titan=i==0?file.defender:file.attackers[i-1]
            float previous=i==0?file.defenderRespawnAt:file.attackerRespawnAt[i-1]
            float deadline=FDTitanTeam_RespawnDeadline(IsValid(titan)&&IsAlive(titan),previous,Time())
            if(i==0) file.defenderRespawnAt=deadline
            else file.attackerRespawnAt[i-1]=deadline
            if(IsValid(titan)&&IsAlive(titan) || Time()<deadline) continue
            vector ornull point=FDTitanGuard_FindHome(harvester.GetOrigin())
            if(point==null) continue
            expect vector(point)
            // Creation does not yield: a body reserves its landing site before
            // another slot is examined. No random chassis rerolls.
            titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset(file.chassis[i]),point,harvester.GetAngles(),file.names[i])
            FDRL_CommandKitAttach(titan,file.kits[i])
            if(i==0)
            {
                file.defender=titan; file.defenderType=file.chassis[i]
                file.home=point; file.defenderRespawnAt=-1.0; file.drops++
            }
            else
            {
                file.attackers[i-1]=titan; file.attackerSpawnPoints[i-1]=point
                file.attackerRespawnAt[i-1]=-1.0; file.attackerDrops[i-1]++
            }
            FDTitanTeam_StartOrder(titan,i,point)
        }
        wait 0.25
    }
}

float function FDTitanTeam_RespawnDeadline( bool alive, float deadline, float now )
{
    if ( alive ) return -1.0
    // Negative means this slot had a living Titan. Set its deadline only once.
    return deadline < 0.0 ? now + FD_FRIENDLY_RESPAWN_DELAY : deadline
}

// Presentation snapshot only. Never create owners, players or extra Titans.
array function FDTitanTeam_Status()
{
    array rows
    FDTitanTeam_EnsureNames()
    array<entity> bodies=[file.defender,file.attackers[0],file.attackers[1]]
    array<float> deadlines=[file.defenderRespawnAt,file.attackerRespawnAt[0],file.attackerRespawnAt[1]]
    for(int i=0;i<3;i++)
    {
        entity titan=bodies[i]
        bool alive=IsValid(titan)&&IsAlive(titan)
        table row={name=file.names[i],role=file.orders[i]=="attack"?"HUNTER":"GUARD",order=file.orders[i],type=file.chassis[i],kit=file.kits[i],called=file.called[i],
            buyer=FDRL_MultiplayerRun()?file.buyers[i]:"",revision=file.revisions[i],health=0,maximum=0,shield=0,shieldMax=0,doomed=false,remaining=0,status="In reserve",activeKit="",nukeReady=false}
        if(file.called[i]&&!alive)
        {
            row.remaining=maxint(0,int(ceil(FDTitanTeam_RespawnDeadline(false,deadlines[i],Time())-Time())))
            row.status=row.remaining>0?"Replacement in "+row.remaining+"s":"Waiting for safe landing"
        }
        if(alive)
        {
            row.status=titan.e.isHotDropping?"Titanfall inbound":file.orders[i]=="attack"?"Hunting enemies":"Defending Harvester"
            row.type=FDRL_TitanType(titan)
            row.health=titan.GetHealth(); row.maximum=titan.GetMaxHealth()
            row.activeKit="fdrlCommandKit" in titan.s?titan.s.fdrlCommandKit:""
            row.nukeReady=FDRL_CommandNukeReady(titan)
            entity soul=titan.GetTitanSoul()
            if(IsValid(soul)) { row.shield=soul.GetShieldHealth(); row.shieldMax=soul.GetShieldHealthMax(); row.doomed=soul.IsDoomed() }
        }
        // Keep queued choices distinct from the living body's chassis/Kit.
        row.nextType <- file.chassis[i]
        rows.append(row)
    }
    return rows
}

vector ornull function FDTitanGuard_FindHome( vector harvesterPos )
{
    array<vector> directions = [ < 1, 0, 0 >, < -1, 0, 0 >, < 0, 1, 0 >, < 0, -1, 0 >,
        < 0.707, 0.707, 0 >, < -0.707, 0.707, 0 >, < 0.707, -0.707, 0 >, < -0.707, -0.707, 0 > ]
    // Raised Harvesters and nearby walls (notably War Games) can put every
    // original 480-unit probe outside the Titan mesh. Search nearby rings and
    // the floor below, rather than waiting forever on the same eight points.
    foreach ( float radius in [ 480.0, 800.0, 1120.0, 1440.0 ] )
    foreach ( vector direction in directions )
    {
        vector ornull point = NavMesh_ClampPointForHullWithExtents( harvesterPos + direction * radius, HULL_TITAN, < 256, 256, 768 > )
        if ( point == null )
            continue
        expect vector( point )
        float distance = Distance2D( harvesterPos, point )
        if ( distance < 300.0 || distance > 1800.0 || fabs( point.z - harvesterPos.z ) > 768.0 )
            continue
        if ( !FDTitanTeam_ClearOfHarvester(point) ) continue
        bool occupied = false
        // Reserve landing points while hotdrops are overhead. NPC origins can be in the sky.
        if ( IsValid( file.defender ) && IsAlive( file.defender ) && Distance( file.home, point ) < 350.0 )
            occupied = true
        for ( int i = 0; i < file.attackers.len(); i++ )
        {
            if ( IsValid( file.attackers[i] ) && IsAlive( file.attackers[i] ) && file.attackers[i].e.isHotDropping && Distance( file.attackerSpawnPoints[i], point ) < 350.0 )
                occupied = true
        }
        foreach ( entity player in GetPlayerArray() )
        {
            if ( IsAlive( player ) && Distance( player.GetOrigin(), point ) < 250.0 )
                occupied = true
        }
        foreach ( entity npc in GetNPCArray() )
        {
            if ( IsAlive( npc ) && npc.IsTitan() && Distance( npc.GetOrigin(), point ) < 350.0 )
                occupied = true
        }
        if ( !occupied )
            return point
    }
    return null
}

string function FDTitanGuard_Preset( string type )
{
    switch ( type )
    {
        case "ion": return "titan_atlas_stickybomb"
        case "scorch": return "titan_ogre_meteor"
        case "northstar": return "titan_stryder_sniper"
        case "ronin": return "titan_stryder_leadwall"
        case "tone": return "titan_atlas_tracker"
        case "legion": return "titan_ogre_minigun"
        case "vanguard": return "titan_atlas_vanguard"
    }
    throw "Invalid native defender type: " + type
    unreachable
}

entity function FDTitanGuard_CreateIon( vector origin, vector angles )
{
    FDTitanTeam_EnsureNames()
    return FDTitanTeam_CreateNPC( "titan_atlas_stickybomb", origin, angles, file.names[0] )
}

void function FDTitanTeam_EnsureNames()
{
    if ( file.names.len()==3 ) return
    array<string> available = clone FD_FRIENDLY_NAMES
    file.names.clear()
    for ( int i=0; i<3; i++ )
    {
        int pick = RandomIntRange(0,available.len())
        file.names.append(available[pick])
        available.remove(pick)
    }
}

bool function FDTitanTeam_NamesValid( array<string> names )
{
    if ( names.len()!=3 ) return false
    array<string> seen
    foreach ( string name in names )
    {
        if ( !FD_FRIENDLY_NAMES.contains(name) || seen.contains(name) ) return false
        seen.append(name)
    }
    return true
}

entity function FDTitanTeam_CreateNPC( string preset, vector origin, vector angles, string role, bool drop = true, table saved = {} )
{
    // Use each class's ordinary FD NPC AI and standard loadout, without a player owner.
    entity titan = CreateNPCTitan( preset, TEAM_MILITIA, origin, angles )
    SetSpawnOption_AISettings( titan, "fd_friendly_" + preset )
    titan.ai.titanSpawnLoadout.setFile = preset
    titan.ai.titanSpawnLoadout.titanClass = GetTitanClassFromSetFile(preset)
    OverwriteLoadoutWithDefaultsForSetFile( titan.ai.titanSpawnLoadout )
    if(saved.len())
    {
        TableToTitanLoadoutInplace(titan.ai.titanSpawnLoadout,expect table(saved.loadout))
        titan.ai.titanSpawnLoadout.setFileMods=UntypedArrayToStringArray(expect array(saved.setFileMods))
        table state=expect table(titan.s)
        state.fdrlSavedAegisRank <- expect int(saved.aegisRank)
    }
    if ( drop ) SetSpawnOption_Titanfall( titan )
    SetSpawnOption_Alert( titan )
    SetTargetName( titan, "fd_friendly_npc_titan" )
    DispatchSpawn( titan )
    titan.ClearBossPlayer()
    entity soul = titan.GetTitanSoul()
    if ( IsValid( soul ) )
    {
        soul.ClearBossPlayer()
        soul.capturable = false
    }
    titan.SetTitle( role )
    titan.SetEfficientMode(false)
    titan.SetHudInfoVisibilityTestAlwaysPasses( true )
    ShowName( titan )
    titan.DisableNPCFlag( NPC_ALLOW_INVESTIGATE | NPC_ALLOW_PATROL )
    titan.DisableBehavior( "Follow" )
    FDRL_TitanAI_Attach(titan)
    return titan
}

table function FDTitanTeam_Capture()
{
    array slots
    FDTitanTeam_EnsureNames()
    table result={defenderType=file.defenderType==""?FDRL_DefenderType():file.defenderType,
        home=FDRL_VectorData(file.home),slots=slots,names=clone file.names}
    array<entity> bodies=[file.defender,file.attackers[0],file.attackers[1]]
    array<float> deadlines=[file.defenderRespawnAt,file.attackerRespawnAt[0],file.attackerRespawnAt[1]]
    for(int i=0;i<3;i++)
    {
        entity titan=bodies[i]
        bool ejecting=IsValid(titan) && IsAlive(titan) && "fdrlCommandNuking" in titan.s
        table body={alive=false}
        if(!ejecting) body=FDRL_BodyData(titan)
        float remaining=ejecting?FD_FRIENDLY_RESPAWN_DELAY:max(0.0,deadlines[i]-Time())
        table slot={body=body,remaining=remaining,
            drops=i==0?file.drops:file.attackerDrops[i-1],chassis=file.chassis[i],kit=file.kits[i],called=file.called[i],order=file.orders[i]}
        slot.kitRemaining <- FDRL_CommandKitRemaining(bodies[i])
        slots.append(slot)
    }
    return result
}

void function FDTitanTeam_Restore(table data)
{
    file.restoring=true
    OnThreadEnd(void function() { file.restoring=false })
    if("names" in data) file.names=UntypedArrayToStringArray(expect array(data.names))
    FDTitanTeam_EnsureNames()
    file.defenderType=expect string(data.defenderType)
    file.home=FDRL_DataVector(data.home)
    array slots=expect array(data.slots)
    for(int i=0;i<3;i++)
    {
        table slot=expect table(slots[i])
        table body=expect table(slot.body)
        // Legacy saves keep their already deployed/replacing team, with no Kit.
        file.called[i]="called" in slot?expect bool(slot.called):true
        if(!file.called[i]) file.buyers[i]=""
        file.chassis[i]="chassis" in slot?expect string(slot.chassis):(body.alive?FDRL_TitanTypeFromPreset(expect string(body.loadout.setFile)):file.defenderType)
        file.kits[i]="kit" in slot?expect string(slot.kit):""
        file.orders[i]="order" in slot?expect string(slot.order):"defend"
        file.revisions[i]++
        entity old=i==0?file.defender:file.attackers[i-1]
        if(IsValid(old)) { old.Destroy(); WaitFrame() }
        entity titan=null
        if(expect bool(body.alive))
        {
            titan=FDTitanTeam_CreateNPC(expect string(body.loadout.setFile),FDRL_DataVector(body.origin),FDRL_DataVector(body.angles),file.names[i],false,body)
            FDRL_RestoreStatBaseline(titan,expect table(body.statBaseline))
            FDRL_RestoreBodyValues(titan,body)
            string activeKit="commandKit" in body?expect string(body.commandKit):file.kits[i]
            FDRL_CommandKitAttach(titan,activeKit,false,"kitRemaining" in slot?FDRL_Number(slot.kitRemaining):FDRL_COMMAND_TETHER_COOLDOWN)
            FDTitanTeam_StartOrder(titan,i,FDRL_DataVector(body.origin))
        }
        float deadline=IsValid(titan)?-1.0:Time()+min(FD_FRIENDLY_RESPAWN_DELAY,FDRL_Number(slot.remaining))
        if(i==0) { file.defender=titan; file.defenderRespawnAt=deadline; file.drops=expect int(slot.drops) }
        else { file.attackers[i-1]=titan; file.attackerRespawnAt[i-1]=deadline; file.attackerDrops[i-1]=expect int(slot.drops) }
    }
}

void function FDTitanTeam_Attack( entity titan, int number )
{
    titan.EndSignal("FDTitanTeam_OrderChanged")
    titan.EndSignal( "OnDeath" )
    titan.EndSignal( "OnDestroy" )
    svGlobal.levelEnt.EndSignal( "CleanUpEntitiesForRoundEnd" )
    WaitTillHotDropComplete( titan )
    FDTitanMotion motion
    file.movement[titan] <- motion
    OnThreadEnd( function() : ( titan ) { if ( titan in file.movement ) delete file.movement[titan] } )
    titan.AssaultSetGoalRadius( 150.0 )
    titan.AssaultSetArrivalTolerance( 120.0 )
    titan.AssaultSetFightRadius( FD_ATTACK_FIGHT_RADIUS )
    print( "[FDTITAN] Attacker " + number + " landed; hunting FD enemies across the map." )
    // Offset decisions, not the initial/retry hotdrop.
    if ( number == 2 ) wait 0.5

    while ( IsAlive( titan ) )
    {
        // A Core or native action can deliberately stop locomotion. Resume
        // the watchdog after that action, without cancelling normal abilities.
        if(titan.ContextAction_IsActive() || titan.IsPhaseShifted() || TitanCoreInUse(titan))
        {
            motion.progressAt=Time(); motion.movementAt=Time(); motion.progressOrigin=titan.GetOrigin()
            wait 1.0
            continue
        }
        FDTitanTeam_PruneDeferred( motion, titan )
        entity nativeEnemy = titan.GetEnemy()
        // Native AI can shoot hostile equipment. Props must never enter the
        // NPC navigation path (Laser Tripwire Base caused a server error).
        if ( IsValid( nativeEnemy ) && IsAlive( nativeEnemy ) && nativeEnemy.GetTeam() == TEAM_IMC && !nativeEnemy.IsNPC() && !nativeEnemy.IsPlayer() )
        {
            FDTitanTeam_HoldForCombat( titan, motion )
            wait 1.0
            continue
        }
        // Clear only this Titan's unusable target, never disable sensing globally.
        if ( FDTitanTeam_IsDeferred( motion, nativeEnemy ) )
        {
            if ( FDTitanTeam_HasShot( titan, nativeEnemy, titan.GetOrigin() ) )
                delete motion.deferred[nativeEnemy]
            else
            {
                titan.ClearEnemy()
                titan.ClearEnemyMemory()
                nativeEnemy = null
            }
        }
        if ( motion.mode == "recover" && Time() < motion.travelUntil && Distance( titan.GetOrigin(), motion.goal ) > 180.0 )
        {
            wait 1.0
            continue
        }
        if(motion.mode=="recover" && Distance(titan.GetOrigin(),motion.goal)>180.0 && FDTitanTeam_Stalled(titan,motion))
        {
            FDTitanTeam_RejectGoal(motion)
            FDTitanTeam_Recover(titan,motion,number,motion.goal)
            wait 1.0
            continue
        }
        titan.AssaultSetFightRadius( FD_ATTACK_FIGHT_RADIUS )
        if ( motion.mode == "recover" )
            motion.activeGoal = false

        // Native air combat must also interrupt a ground patrol.
        if ( FDTitanTeam_LiveEnemy( nativeEnemy ) && IsAirDrone( nativeEnemy ) )
        {
            FDTitanTeam_HoldForCombat( titan, motion )
            wait 1.0
            continue
        }
        if ( FDTitanTeam_LiveEnemy( nativeEnemy ) && nativeEnemy != motion.target && FDTitanTeam_HasShot( titan, nativeEnemy, titan.GetOrigin() ) )
        {
            motion.target = nativeEnemy
            motion.activeGoal = false
        }

        entity target = FDTitanTeam_FindGroundEnemy( titan, motion )
        if ( IsValid( target ) )
        {
            bool newTarget = target != motion.target
            if ( newTarget || !motion.activeGoal || Distance( target.GetOrigin(), motion.targetOrigin ) > 300.0 )
            {
                vector targetBefore = target.GetOrigin()
                vector titanBefore = titan.GetOrigin()
                vector ornull goal = FDTitanTeam_FindAttackPoint( titan, target )
                // The search can yield. Never order toward a dead target or a
                // result computed before a large target/Titan movement.
                if ( !FDTitanTeam_LiveEnemy( target ) ) { wait 0.1; continue }
                if ( Distance( target.GetOrigin(), targetBefore ) > 300.0 || Distance( titan.GetOrigin(), titanBefore ) > 300.0 ) { wait 0.1; continue }
                if ( goal == null )
                {
                    FDTitanTeam_DeferTarget( titan, motion, target, "no reachable firing/approach point" )
                    FDTitanTeam_Recover( titan, motion, number, targetBefore )
                    wait 1.0
                    continue
                }
                expect vector( goal )
                motion.target = target
                motion.targetOrigin = target.GetOrigin()
                motion.firingGoal = FDTitanTeam_NeedsFiringPoint( titan, target ) || Distance( goal, target.GetOrigin() ) > 350.0
                titan.AssaultSetGoalRadius( motion.firingGoal ? 80.0 : 150.0 )
                titan.AssaultSetArrivalTolerance( motion.firingGoal ? 60.0 : 120.0 )
                FDTitanTeam_Order( titan, motion, goal, motion.firingGoal ? "firing-position" : "attack" )
                motion.travelUntil = Time() + FD_MOVE_STALL_TIME
            }
            bool clearShot = FDTitanTeam_HasShot( titan, target, titan.GetOrigin() )
            float distance = Distance( titan.GetOrigin(), motion.goal )
            bool stalled = FDTitanTeam_Stalled( titan, motion )
            if ( clearShot && distance <= 180.0 )
            {
                motion.progressAt = Time()
                motion.movementAt = Time()
            }
            if ( (stalled && distance > 180.0) || (!clearShot && ( stalled || ( motion.firingGoal && distance <= 100.0 ) )) )
            {
                FDTitanTeam_DeferTarget( titan, motion, target, "blocked shot or no movement progress" )
                FDTitanTeam_Recover( titan, motion, number, target.GetOrigin() )
            }
            else if ( motion.firingGoal && !clearShot && distance > 100.0 && Time() < motion.travelUntil )
            {
                // Step out from under a wall before resuming native combat.
                titan.AssaultSetFightRadius( 0.0 )
            }
            else if ( clearShot && motion.firingGoal && distance <= 100.0 )
                motion.mode = "firing"
        }
        else
        {
            if ( motion.target != null )
            {
                motion.target = null
                motion.activeGoal = false
                motion.pauseUntil = Time() + 2.0
                titan.AssaultPointClamped( titan.GetOrigin() )
            }
            FDTitanTeam_Patrol( titan, motion, file.home, number, false )
        }
        wait 1.0
    }
}

bool function FDTitanTeam_LiveEnemy( entity target )
{
    return IsValid( target ) && ( target.IsNPC() || target.IsPlayer() ) && IsAlive( target ) && target.GetTeam() == TEAM_IMC && target.GetClassName()!="npc_frag_drone"
}

bool function FDTitanTeam_IsDeferred( FDTitanMotion motion, entity target )
{
    return IsValid( target ) && target in motion.deferred && motion.deferred[target].retryAt > Time()
}

void function FDTitanTeam_PruneDeferred( FDTitanMotion motion, entity titan = null )
{
    array<entity> expired
    foreach ( entity target, FDTitanDeferred rejected in motion.deferred )
        // Keep expired live records for backoff, until the situation changes.
        if ( !FDTitanTeam_LiveEnemy( target ) || Distance( target.GetOrigin(), rejected.targetOrigin ) > 300.0 ||
            ( IsValid( titan ) && Distance( titan.GetOrigin(), rejected.titanOrigin ) > 300.0 ) )
            expired.append( target )
    foreach ( entity target in expired )
        delete motion.deferred[target]
}

entity function FDTitanTeam_FindGroundEnemy( entity titan, FDTitanMotion motion )
{
    // Keep a usable target rather than changing direction for every nearby grunt.
    if ( FDTitanTeam_LiveEnemy( motion.target ) && !IsAirDrone( motion.target ) && !FDTitanTeam_IsDeferred( motion, motion.target ) )
        return motion.target
    entity best = null
    float bestDistance = -1.0
    foreach ( entity npc in GetNPCArray() )
    {
        if ( !FDTitanTeam_LiveEnemy( npc ) || IsAirDrone( npc ) || FDTitanTeam_IsDeferred( motion, npc ) )
            continue
        float distance = DistanceSqr( titan.GetOrigin(), npc.GetOrigin() )
        if ( bestDistance >= 0.0 && distance >= bestDistance )
            continue
        best = npc
        bestDistance = distance
    }
    return best
}

bool function FDTitanTeam_NeedsFiringPoint( entity titan, entity target )
{
    if ( !FDTitanTeam_LiveEnemy( target ) ) return false
    return ( target.IsNPC() && target.GetAISettingsName() == "npc_spectre_mortar" ) || target.GetOrigin().z - titan.GetOrigin().z > 180.0
}

void function FDTitanTeam_SearchStep()
{
    // Both hunters share this allowance. Avoid a whole 24-point search in one
    // server frame; native sensing and combat continue during these yields.
    while ( file.searchFrame == Time() && file.searchPoints >= FD_SEARCH_POINTS_PER_FRAME ) WaitFrame()
    if ( file.searchFrame != Time() ) { file.searchFrame = Time(); file.searchPoints = 0 }
    file.searchPoints++
}

bool function FDTitanTeam_HasShot( entity titan, entity target, vector point )
{
    if ( !FDTitanTeam_LiveEnemy( target ) )
        return false
    vector eye = point + ( titan.EyePosition() - titan.GetOrigin() )
    // A clear vertical ray from below a roof is not a useful native aiming angle.
    if ( target.GetWorldSpaceCenter().z - eye.z > Distance2D( eye, target.GetWorldSpaceCenter() ) * 0.75 )
        return false
    TraceResults trace = TraceLine( eye, target.GetWorldSpaceCenter(), [ titan, target ], TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_NONE )
    return !trace.startSolid && trace.fraction >= 0.999
}

vector ornull function FDTitanTeam_FindAttackPoint( entity titan, entity target )
{
    if ( !FDTitanTeam_LiveEnemy( target ) ) return null
    if ( Distance( titan.GetOrigin(), target.GetOrigin() ) <= 2400.0 && FDTitanTeam_HasShot( titan, target, titan.GetOrigin() ) )
        return titan.GetOrigin()
    FDTitanTeam_SearchStep()
    if ( !IsValid( titan ) || !IsAlive( titan ) || !FDTitanTeam_LiveEnemy( target ) ) return null
    if ( !FDTitanTeam_NeedsFiringPoint( titan, target ) )
    {
        vector ornull direct = NavMesh_ClampPointForHullWithExtents( target.GetOrigin(), HULL_TITAN, < 240, 240, 256 > )
        if ( direct != null )
        {
            expect vector( direct )
            if ( FDTitanTeam_PointSafe( titan, direct, false ) && target.GetOrigin().z - direct.z <= 180.0 )
                return direct
        }
    }
    // Rooftops are shooting targets, not destinations. Search reachable ground
    // around them at stand-off distance and require a clear shot from Titan height.
    if ( Distance( titan.GetOrigin(), target.GetOrigin() ) <= 2400.0 && FDTitanTeam_HasShot( titan, target, titan.GetOrigin() ) )
        return titan.GetOrigin()
    vector center = target.GetOrigin()
    center.z = titan.GetOrigin().z
    array<vector> directions = [ < 1, 0, 0 >, < 0.707, 0.707, 0 >, < 0, 1, 0 >, < -0.707, 0.707, 0 >,
        < -1, 0, 0 >, < -0.707, -0.707, 0 >, < 0, -1, 0 >, < 0.707, -0.707, 0 > ]
    vector ornull best = null
    float bestDistance = 99999999.0
    foreach ( float radius in [ 650.0, 1100.0, 1700.0 ] )
    {
        foreach ( vector direction in directions )
        {
            FDTitanTeam_SearchStep()
            if ( !IsValid( titan ) || !IsAlive( titan ) || !FDTitanTeam_LiveEnemy( target ) ) return null
            vector ornull point = NavMesh_ClampPointForHullWithExtents( center + direction * radius, HULL_TITAN, < 192, 192, 512 > )
            if ( point == null )
                continue
            expect vector( point )
            if ( Distance2D( point, target.GetOrigin() ) < 500.0 || !FDTitanTeam_PointSafe( titan, point, false ) || !FDTitanTeam_HasShot( titan, target, point ) )
                continue
            float distance = DistanceSqr( titan.GetOrigin(), point )
            if ( distance < bestDistance )
            {
                bestDistance = distance
                best = point
            }
        }
    }
    return best
}

void function FDTitanTeam_Order( entity titan, FDTitanMotion motion, vector goal, string mode )
{
    // Target churn must not restart the physical movement watchdog.
    if(motion.movementAt==0.0 || Distance(titan.GetOrigin(),motion.goal)<=180.0)
    { motion.progressOrigin=titan.GetOrigin(); motion.movementAt=Time() }
    motion.goal = goal
    motion.mode = mode
    motion.activeGoal = true
    motion.bestDistance = Distance( titan.GetOrigin(), goal )
    motion.progressAt = Time()
    titan.AssaultPointClamped( goal )
}

bool function FDTitanTeam_Stalled( entity titan, FDTitanMotion motion )
{
    if(Distance(titan.GetOrigin(),motion.progressOrigin)>=60.0)
    { motion.progressOrigin=titan.GetOrigin(); motion.movementAt=Time() }
    float distance = Distance( titan.GetOrigin(), motion.goal )
    if ( distance < motion.bestDistance - 60.0 )
    {
        motion.bestDistance = distance
        motion.progressAt = Time()
    }
    return Time() - motion.progressAt >= FD_MOVE_STALL_TIME || Time()-motion.movementAt>=FD_MOVE_STALL_TIME
}

void function FDTitanTeam_RejectGoal(FDTitanMotion motion)
{
    if(!motion.activeGoal) return
    motion.rejectedGoal=motion.goal
    motion.rejectUntil=Time()+FD_TARGET_RETRY_TIME
    // Remember several failed exits. Alternating between two bad points must
    // not erase the first failure and trap a Titan on the same ledge.
    for(int i=motion.failedUntil.len()-1;i>=0;i--)
        if(motion.failedUntil[i]<=Time()) { motion.failedUntil.remove(i); motion.failedGoals.remove(i) }
    if(motion.failedGoals.len()>=16) { motion.failedGoals.remove(0); motion.failedUntil.remove(0) }
    motion.failedGoals.append(motion.goal)
    motion.failedUntil.append(Time()+60.0)
}

void function FDTitanTeam_DeferTarget( entity titan, FDTitanMotion motion, entity target, string reason )
{
    FDTitanDeferred rejected
    if ( target in motion.deferred ) rejected = motion.deferred[target]
    rejected.failures = minint( 3, rejected.failures + 1 )
    float delay = FD_TARGET_RETRY_TIME * rejected.failures
    rejected.retryAt = Time() + delay
    rejected.targetOrigin = target.GetOrigin()
    rejected.titanOrigin = titan.GetOrigin()
    motion.deferred[target] <- rejected
    FDTitanTeam_RejectGoal(motion)
    motion.target = null
    motion.activeGoal = false
    if ( titan.GetEnemy() == target )
    {
        titan.ClearEnemy()
        titan.ClearEnemyMemory()
    }
    print( "[FDTITAN] " + titan.GetTitle() + " target deferred for " + delay + "s: " + reason + " enemy=" + target )
}

bool function FDTitanTeam_PointSafe( entity titan, vector point, bool defender, bool requireReachable = true )
{
    if(requireReachable && titan in file.movement)
    {
        FDTitanMotion motion=file.movement[titan]
        for(int i=0;i<motion.failedGoals.len();i++)
            if(motion.failedUntil[i]>Time() && Distance(point,motion.failedGoals[i])<300.0) return false
    }
    if ( !FDTitanTeam_ClearOfHarvester(point) ) return false
    if ( requireReachable && !NavMesh_IsPosReachableForAI( titan, point ) )
        return false
    TraceResults hull=TraceHull(point+<0,0,8>,point+<0,0,8>,titan.GetBoundingMins(),titan.GetBoundingMaxs(),[titan],TRACE_MASK_TITANSOLID,TRACE_COLLISION_GROUP_NONE)
    if(hull.startSolid || hull.allSolid) return false
    foreach ( entity player in GetPlayerArray() )
        if ( IsAlive( player ) && Distance( player.GetOrigin(), point ) < 220.0 )
            return false
    foreach ( entity npc in GetNPCArray() )
        if ( npc != titan && IsAlive( npc ) && npc.IsTitan() && Distance( npc.GetOrigin(), point ) < 300.0 )
            return false
    if ( !defender && IsValid( file.defender ) && Distance( file.home, point ) < 350.0 )
        return false
    for ( int i = 0; i < file.attackers.len(); i++ )
        if ( IsValid( file.attackers[i] ) && file.attackers[i].e.isHotDropping && Distance( point, file.attackerSpawnPoints[i] ) < 350.0 )
            return false
    foreach ( entity other, FDTitanMotion movement in file.movement )
        if ( other != titan && IsValid( other ) && movement.activeGoal && Distance( point, movement.goal ) < 300.0 )
            return false
    if ( GetMapName() == "mp_black_water_canal" && Distance( point, < 3314, -846, -256 > ) < 400.0 )
        return false
    if ( GetMapName() == "mp_homestead" && Distance( point, < -800, -4250, -63 > ) < 400.0 )
        return false
    return true
}

TraceResults function FDTitanTeam_TraceMove( entity titan, vector start, vector end )
{
    return TraceHull( start, end, titan.GetBoundingMins(), titan.GetBoundingMaxs(),
        [ titan ], TRACE_MASK_TITANSOLID, TRACE_COLLISION_GROUP_NONE )
}

vector ornull function FDTitanTeam_LedgeLanding( entity titan, vector origin, vector edge, bool defender )
{
    TraceResults lift = FDTitanTeam_TraceMove( titan, origin, origin + <0,0,8> )
    if ( lift.startSolid || lift.fraction < 1.0 )
        return null
    TraceResults across = FDTitanTeam_TraceMove( titan, origin + <0,0,8>, edge )
    if ( across.startSolid || across.fraction < 1.0 )
        return null
    TraceResults down = FDTitanTeam_TraceMove( titan, edge, edge - <0,0,FD_LEDGE_MAX_DROP + 8.0> )
    if ( down.startSolid || down.fraction >= 1.0 || down.surfaceNormal.z < 0.7 ||
        !IsValid( down.hitEnt ) || !down.hitEnt.IsWorld() || origin.z - down.endPos.z < FD_LEDGE_MIN_DROP )
        return null
    vector landing = down.endPos
    vector ornull navPoint = NavMesh_ClampPointForHullWithExtents( landing, HULL_TITAN, <64,64,48> )
    if ( navPoint == null || Distance( landing, expect vector( navPoint ) ) > 64.0 ||
        !FDTitanTeam_PointSafe( titan, landing, defender, false ) )
        return null
    foreach ( string classname in [ "trigger_hurt", "trigger_out_of_bounds" ] )
        foreach ( entity trigger in GetEntArrayByClass_Expensive( classname ) )
            if ( trigger.ContainsPoint( landing + <0,0,32> ) || trigger.ContainsPoint( ( landing + edge ) * 0.5 ) )
                return null
    return landing
}

bool function FDTitanTeam_CanHop( entity titan )
{
    return IsAlive( titan ) && !titan.e.isHotDropping && !IsValid( titan.GetParent() ) &&
        !IsValid( GetRodeoPilot( titan ) ) && !titan.ContextAction_IsActive() &&
        !titan.IsPhaseShifted() && !TitanCoreInUse( titan )
}

bool function FDTitanTeam_TryLedgeHop( entity titan, FDTitanMotion motion, vector toward, bool defender )
{
    if ( Time() < motion.ledgeCheckAt || !FDTitanTeam_CanHop( titan ) || !titan.IsOnGround() )
        return false
    motion.ledgeCheckAt = Time() + FD_LEDGE_RETRY_TIME
    vector origin = titan.GetOrigin()
    float yaw = VectorToAngles( toward - origin ).y
    foreach ( float offset in [ 0.0, -45.0, 45.0, -90.0, 90.0, -135.0, 135.0, 180.0 ] )
    {
        vector direction = AnglesToForward( <0,yaw + offset,0> )
        foreach ( float distance in [ 160.0, 280.0, 400.0 ] )
        {
            FDTitanTeam_SearchStep()
            if ( !FDTitanTeam_CanHop( titan ) || !titan.IsOnGround() || Distance( titan.GetOrigin(), origin ) > 12.0 )
                return false
            vector edge = origin + direction * distance + <0,0,8>
            vector ornull landing = FDTitanTeam_LedgeLanding( titan, origin, edge, defender )
            if ( landing == null )
                continue
            expect vector( landing )
            if ( defender && Distance2D( landing, toward ) > max( FD_GUARD_RETURN_RADIUS, Distance2D( origin, toward ) ) )
                continue
            FDTitanTeam_Hop( titan, motion, edge, landing )
            return true
        }
    }
    return false
}

void function FDTitanTeam_Hop( entity titan, FDTitanMotion motion, vector edge, vector landing )
{
    vector origin = titan.GetOrigin()
    titan.AssaultPointClamped( origin )
    titan.AssaultSetFightRadius( 0.0 )
    motion.goal = landing
    motion.activeGoal = true
    motion.mode = "ledge-hop"
    float start = Time()
    float crossingTime = Distance2D( origin, edge ) / 450.0
    float fallTime = sqrt( (edge.z - landing.z) / 400.0 )
    // Move the same NPC through the checked path one frame at a time. Trace
    // again before each step because players and Titans can enter the path.
    while ( FDTitanTeam_CanHop( titan ) )
    {
        float elapsed = Time() - start
        float across = min( elapsed / crossingTime, 1.0 )
        float down = clamp( (elapsed - crossingTime) / fallTime, 0.0, 1.0 )
        vector next = origin + (edge - origin) * across
        next += (landing - edge) * (down * down)
        TraceResults path = FDTitanTeam_TraceMove( titan, titan.GetOrigin(), next )
        if ( path.startSolid || ( path.fraction < 1.0 &&
            ( !IsValid( path.hitEnt ) || !path.hitEnt.IsWorld() || Distance( path.endPos, landing ) > 2.0 ) ) )
            break
        titan.SetOrigin( path.endPos )
        if ( down == 1.0 )
            break
        WaitFrame()
    }
    motion.activeGoal = false
    motion.pauseUntil = Time() + 1.0
    motion.progressAt = Time()
    motion.movementAt = Time()
    motion.progressOrigin = titan.GetOrigin()
    if ( origin.z - motion.progressOrigin.z >= FD_LEDGE_MIN_DROP && Distance( motion.progressOrigin, landing ) <= 2.0 )
    {
        motion.deferred.clear()
        print( "[FDTITAN] " + titan.GetTitle() + " used ledge recovery at " + origin + " -> " + landing )
    }
    if ( FDTitanTeam_CanHop( titan ) )
        titan.AssaultPointClamped( titan.GetOrigin() )
}

array<vector> function FDTitanTeam_PatrolPoints( vector home, int number, bool defender )
{
    if ( defender )
        return [ home + < 240, 0, 0 >, home + < 0, 240, 0 >, home + < -240, 0, 0 >, home + < 0, -240, 0 > ]
    array<vector> lane
    if ( GetMapName() == "mp_black_water_canal" )
        lane = number == 1 ? [ < -650, -1450, 0 >, < -1700, 100, -384 >, < -500, 1600, -256 > ] : [ < 2700, -2700, -150 >, < 3800, -2900, -128 >, < 1300, 2200, -257 > ]
    else if ( GetMapName() == "mp_homestead" )
        lane = number == 1 ? [ < -1434, -1792, -154 >, < -600, 850, -167 >, < -2473, 874, -116 > ] : [ < 1200, -2000, -100 >, < 2600, -700, -130 >, < 3800, -2200, -80 > ]
    else
    {
        float side = number == 1 ? -1.0 : 1.0
        lane = [ home + < 900, 0, 0 > * side, home + < 900, 700, 0 > * side, home + < 450, 1000, 0 > * side ]
    }
    if ( !GetGlobalNetBool( "FD_waveActive" ) )
        return [ lane[0], lane[0] + < 360, 0, 0 >, lane[0] + < 0, 360, 0 > ]
    return lane
}

void function FDTitanTeam_HoldForCombat( entity titan, FDTitanMotion motion )
{
    if ( motion.mode != "combat" )
        titan.AssaultPointClamped( titan.GetOrigin() )
    motion.mode = "combat"
    motion.target = null
    motion.activeGoal = false
    motion.pauseUntil = Time() + 3.0
    motion.movementAt=Time()
    motion.progressOrigin=titan.GetOrigin()
}

void function FDTitanTeam_Patrol( entity titan, FDTitanMotion motion, vector home, int number, bool defender )
{
    if ( FDTitanTeam_PausePatrolForEnemy( titan, motion, titan.GetEnemy() ) )
        return
    bool waveActive = GetGlobalNetBool( "FD_waveActive" )
    if ( waveActive != motion.waveActive )
    {
        motion.waveActive = waveActive
        motion.activeGoal = false
        motion.patrolIndex = 0
    }
    if ( motion.activeGoal )
    {
        float arrival = defender ? 100.0 : 180.0
        if ( Distance( titan.GetOrigin(), motion.goal ) <= arrival || FDTitanTeam_Stalled( titan, motion ) )
        {
            if ( Distance( titan.GetOrigin(), motion.goal ) > arrival )
            {
                FDTitanTeam_RejectGoal(motion)
                if ( FDTitanTeam_TryLedgeHop( titan, motion, defender ? home : motion.goal, defender ) )
                    return
            }
            titan.AssaultPointClamped( titan.GetOrigin() )
            motion.activeGoal = false
            motion.mode = "patrol-pause"
            motion.pauseUntil = Time() + 3.0
        }
        return
    }
    if ( Time() < motion.pauseUntil )
        return
    array<vector> points = FDTitanTeam_PatrolPoints( home, number, defender )
    for ( int i = 0; i < points.len(); i++ )
    {
        int index = motion.patrolIndex++ % points.len()
        vector ornull point = NavMesh_ClampPointForHullWithExtents( points[index], HULL_TITAN, < 192, 192, 256 > )
        if ( point == null )
            continue
        expect vector( point )
        if ( defender && Distance( home, point ) > FD_GUARD_HOME_RADIUS )
            continue
        if ( Distance( titan.GetOrigin(), point ) < 140.0 || ( Time() < motion.rejectUntil && Distance( point, motion.rejectedGoal ) < 300.0 ) || !FDTitanTeam_PointSafe( titan, point, defender ) )
            continue
        titan.AssaultSetGoalRadius( defender ? 60.0 : 150.0 )
        titan.AssaultSetArrivalTolerance( defender ? 60.0 : 120.0 )
        FDTitanTeam_Order( titan, motion, point, "patrol" )
        return
    }
    if ( FDTitanTeam_TryLedgeHop( titan, motion, home, defender ) )
        return
    // Invalid or occupied routes are retried slowly.
    motion.mode = "waiting-for-patrol"
    motion.pauseUntil = Time() + 4.0
    titan.AssaultPointClamped( titan.GetOrigin() )
}

bool function FDTitanTeam_PausePatrolForEnemy( entity titan, FDTitanMotion motion, entity enemy )
{
    if ( !FDTitanTeam_LiveEnemy( enemy ) || FDTitanTeam_IsDeferred( motion, enemy ) || !FDTitanTeam_HasShot(titan,enemy,titan.GetOrigin()) )
        return false
    FDTitanTeam_HoldForCombat( titan, motion )
    return true
}

void function FDTitanTeam_Recover( entity titan, FDTitanMotion motion, int number, vector toward, bool defender = false )
{
    motion.activeGoal=false
    // Include native Titan lane points. Local sideways probes alone can remain
    // on the same raised ledge forever, especially on Homestead and Rise.
    array<vector> offsets = [ < 450, 0, 0 >, < 0, 450, 0 >, < -450, 0, 0 >, < 0, -450, 0 > ]
    array<vector> candidates
    foreach(entity spawn in GetEntArrayByClass_Expensive("info_spawnpoint_titan"))
        if(Distance(titan.GetOrigin(),spawn.GetOrigin())<=6000.0) candidates.append(spawn.GetOrigin())
    foreach(float radius in [450.0,900.0,1350.0])
    for ( int i = 0; i < offsets.len(); i++ )
        candidates.append(titan.GetOrigin()+offsets[(i+number)%offsets.len()]*(radius/450.0)-<0,0,192>)
    vector ornull best=null
    float score=99999999.0
    foreach(vector candidate in candidates)
    {
        FDTitanTeam_SearchStep()
        if ( !IsValid( titan ) || !IsAlive( titan ) ) return
        vector ornull point = NavMesh_ClampPointForHullWithExtents( candidate, HULL_TITAN, < 128, 128, 512 > )
        if ( point == null )
            continue
        expect vector( point )
        if ( Distance( titan.GetOrigin(), point ) < 250.0 ||
            (Time()<motion.rejectUntil && Distance(point,motion.rejectedGoal)<300.0) || !FDTitanTeam_PointSafe( titan, point, defender ) )
            continue
        float value=Distance(titan.GetOrigin(),point)
        // Prefer a reachable lower lane over another point on the same shelf.
        if(point.z<titan.GetOrigin().z-96.0) value-=3000.0
        if(value<score) { best=point; score=value }
    }
    if ( (best == null || (expect vector(best)).z > titan.GetOrigin().z - FD_LEDGE_MIN_DROP) &&
        FDTitanTeam_TryLedgeHop( titan, motion, toward, defender ) )
        return
    if(best!=null)
    {
        FDTitanTeam_Order( titan, motion, expect vector(best), "recover" )
        motion.progressOrigin=titan.GetOrigin()
        motion.movementAt=Time()
        motion.travelUntil = Time() + FD_MOVE_STALL_TIME
        titan.AssaultSetFightRadius( 0.0 )
        return
    }
    titan.AssaultPointClamped( titan.GetOrigin() )
    motion.mode = "waiting-for-patrol"
    motion.pauseUntil = Time() + 3.0
}

bool function FDTitanTeam_ClearOfHarvester(vector point)
{
    entity harvester=GetGlobalNetEnt("FD_activeHarvester")
    if(!IsValid(harvester)) return false
    vector delta=point-harvester.GetOrigin()
    vector offset=<DotProduct(delta,AnglesToForward(harvester.GetAngles())),DotProduct(delta,AnglesToRight(harvester.GetAngles())),delta.z>
    vector mins=harvester.GetBoundingMins()
    vector maxs=harvester.GetBoundingMaxs()
    // Clearance includes the Titan hull, not only the destination point.
    return offset.x<mins.x-160.0 || offset.x>maxs.x+160.0 || offset.y<mins.y-160.0 || offset.y>maxs.y+160.0
}

vector ornull function FDTitanTeam_FindGuardPost(entity titan,vector home,int slot)
{
    vector ornull best=null
    float distance=99999999.0
    foreach(float radius in [480.0,800.0,1120.0,1440.0])
    for(int i=0;i<8;i++)
    {
        vector direction=AnglesToForward(<0,float((i+slot*2)%8)*45.0,0>)
        vector ornull point=NavMesh_ClampPointForHullWithExtents(home+direction*radius,HULL_TITAN,<192,192,512>)
        if(point==null || !FDTitanTeam_PointSafe(titan,expect vector(point),true)) continue
        expect vector(point)
        bool reserved=false
        foreach(entity other in GetNPCArrayByClass("npc_titan"))
            if(other!=titan && IsAlive(other) && "fdrlGuardPost" in other.s && Distance(point,expect vector(other.s.fdrlGuardPost))<350.0) { reserved=true; break }
        if(reserved) continue
        if(titan in file.movement)
        {
            FDTitanMotion motion=file.movement[titan]
            if(Time()<motion.rejectUntil && Distance(point,motion.rejectedGoal)<300.0) continue
        }
        float value=Distance(titan.GetOrigin(),point)+radius*0.25
        if(value<distance) { best=point; distance=value }
    }
    return best
}

void function FDTitanGuard_Guard( entity titan, vector home,int slot=0 )
{
    titan.EndSignal("FDTitanTeam_OrderChanged")
    titan.EndSignal( "OnDeath" )
    titan.EndSignal( "OnDestroy" )
    svGlobal.levelEnt.EndSignal( "CleanUpEntitiesForRoundEnd" )
    WaitTillHotDropComplete( titan )
    FDTitanMotion motion
    file.movement[titan] <- motion
    OnThreadEnd( function() : ( titan )
    {
        if ( titan in file.movement ) delete file.movement[titan]
        if(IsValid(titan) && "fdrlGuardPost" in titan.s) delete titan.s.fdrlGuardPost
    } )
    titan.AssaultSetGoalRadius( 120.0 )
    titan.AssaultSetArrivalTolerance( 100.0 )
    vector harvesterHome = home
    vector ornull post=FDTitanTeam_FindGuardPost(titan,home,slot)
    while(post==null)
    {
        titan.AssaultPointClamped(titan.GetOrigin())
        if ( !FDTitanTeam_TryLedgeHop( titan, motion, harvesterHome, true ) )
            wait 4.0
        post=FDTitanTeam_FindGuardPost(titan,home,slot)
    }
    home=expect vector(post)
    titan.s.fdrlGuardPost <- home
    bool returning = Distance(titan.GetOrigin(),home)>FD_GUARD_HOME_RADIUS
    titan.AssaultSetFightRadius( returning?0.0:FD_GUARD_FIGHT_RADIUS )
    FDTitanTeam_Order(titan,motion,home,returning?"return-home":"guard")
    print( "[FDTITAN] Guard post issued at " + home )

    while ( IsAlive( titan ) )
    {
        float distance=Distance(titan.GetOrigin(),home)
        bool fighting=FDTitanTeam_LiveEnemy(titan.GetEnemy())
        if(titan.ContextAction_IsActive() || titan.IsPhaseShifted() || !titan.IsOnGround() || TitanCoreInUse(titan))
        { motion.progressAt=Time(); motion.movementAt=Time(); wait 1.0; continue }
        bool strandedAbove = titan.GetOrigin().z - home.z >= FD_LEDGE_MIN_DROP && !NavMesh_IsPosReachableForAI( titan, home )
        if(returning)
        {
            if(distance<=FD_GUARD_HOME_RADIUS && !strandedAbove)
            {
                returning=false
                motion.activeGoal=false
                motion.mode="guard-hold"
                titan.AssaultSetFightRadius(FD_GUARD_FIGHT_RADIUS)
            }
            else if((motion.activeGoal && FDTitanTeam_Stalled(titan,motion)) || (!motion.activeGoal && Time()>=motion.pauseUntil))
            {
                FDTitanTeam_RejectGoal(motion)
                if ( strandedAbove && FDTitanTeam_TryLedgeHop( titan, motion, home, true ) )
                {
                    wait 1.0
                    continue
                }
                post=FDTitanTeam_FindGuardPost(titan,harvesterHome,slot)
                if(post!=null)
                {
                    home=expect vector(post); titan.s.fdrlGuardPost=home
                    FDTitanTeam_Order(titan,motion,home,"return-home")
                    motion.progressOrigin=titan.GetOrigin(); motion.movementAt=Time()
                    titan.AssaultSetFightRadius(0.0)
                }
                else FDTitanTeam_Recover(titan,motion,slot,harvesterHome,true)
            }
            else if(motion.mode=="recover" && Distance(titan.GetOrigin(),motion.goal)<=180.0)
                FDTitanTeam_Order(titan,motion,home,"return-home")
        }
        else if(distance>FD_GUARD_RETURN_RADIUS || (!fighting && (distance>FD_GUARD_HOME_RADIUS || strandedAbove)))
        {
            returning=true
            titan.AssaultSetFightRadius(0.0)
            FDTitanTeam_Order(titan,motion,home,"return-home")
        }
        else if(motion.mode!="guard-hold")
        {
            // Hold a reachable post outside the objective instead of circling
            // through its centre. Native fighting can still interrupt this goal.
            titan.AssaultPointClamped(home)
            motion.mode="guard-hold"
            motion.activeGoal=false
        }
        wait 1.0
    }
}

bool function FDTitanGuard_Status( entity player, array<string> args )
{
    if ( !IsValidPlayer( player ) || player.GetTeam() != TEAM_MILITIA )
        return true
    string message = "Defender " + ( file.defenderType == "" ? "waiting for run" : file.defenderType ) + " not active yet"
    int livingAttackers = 0
    if ( IsValid( file.defender ) && IsAlive( file.defender ) )
    {
        entity titan = file.defender
        entity enemy = titan.GetEnemy()
        message = GetTitanCharacterName( titan ) + " defender alive, HP " + titan.GetHealth() + ", drop #" + file.drops
        print( "[FDTITAN] " + message + " team=" + titan.GetTeam() + " npc=" + titan.IsNPC() + " owner=" + IsValid( titan.GetBossPlayer() ) + " weapons=" + titan.GetMainWeapons().len() + " position=" + titan.GetOrigin() + " home=" + file.home + " enemy=" + enemy )
        FDTitanTeam_PrintMovement( titan )
    }
    else
    {
        if ( file.defenderRespawnAt > Time() ) message += "; respawn in " + int( file.defenderRespawnAt - Time() + 0.999 ) + "s"
        print( "[FDTITAN] " + message + "; manager=" + file.managerRunning )
    }
    for ( int i = 0; i < file.attackers.len(); i++ )
    {
        entity titan = file.attackers[i]
        if ( !IsValid( titan ) || !IsAlive( titan ) )
        {
            print( "[FDTITAN] Attacker " + ( i + 1 ) + " not active; drops=" + file.attackerDrops[i] + "; respawn in " + maxint( 0, int( file.attackerRespawnAt[i] - Time() + 0.999 ) ) + "s" )
            continue
        }
        livingAttackers++
        print( "[FDTITAN] Attacker " + ( i + 1 ) + " type=" + GetTitanCharacterName( titan ) + " HP=" + titan.GetHealth() + " drop #" + file.attackerDrops[i] + " team=" + titan.GetTeam() + " npc=" + titan.IsNPC() + " owner=" + IsValid( titan.GetBossPlayer() ) + " weapons=" + titan.GetMainWeapons().len() + " position=" + titan.GetOrigin() + " enemy=" + titan.GetEnemy() )
        FDTitanTeam_PrintMovement( titan )
    }
    message += "; attackers " + livingAttackers + "/2"
    SendHudMessage( player, message, -1, 0.4, 255, 255, 255, 255, 0.2, 5.0, 0.2 )
    return true
}

void function FDTitanTeam_PrintMovement( entity titan )
{
    if ( titan in file.movement )
    {
        FDTitanMotion motion = file.movement[titan]
        print( "[FDTITAN] movement=" + motion.mode + " goal=" + motion.goal + " target=" + motion.target + " deferred=" + motion.deferred.len() )
    }
}

bool function FDTitanTeam_CommandValid(table slot)
{
    if("order" in slot && (typeof slot.order!="string" || !["attack","defend"].contains(expect string(slot.order)))) return false
    if(!("called" in slot)) return true
    if(!("chassis" in slot) || !("kit" in slot)) return false
    if(typeof slot.called!="bool" || typeof slot.chassis!="string" || typeof slot.kit!="string") return false
    if(slot.chassis!="" && !FDRL_CommandChassis().contains(expect string(slot.chassis))) return false
    if(slot.kit!="" && !FDRL_CommandKits().contains(expect string(slot.kit))) return false
    if(slot.called && slot.chassis=="") return false
    if(!slot.called && "body" in slot && "alive" in slot.body && slot.body.alive) return false
    return !("kitRemaining" in slot) || FDRL_SnapshotNumber(slot.kitRemaining,0.0,20.0)
}

bool function FDTitanTeam_Command(entity player,int slot,int revision,string action,string choice)
{
    // Any player may command the team's Titans. Revisions reject a stale second click.
    if(!IsAlive(player) || slot<0 || slot>=3 || file.restoring || FDRL_CheckpointBusy() ||
        FDRL_IsCleanup() || GetGameState()!=eGameState.Playing || revision!=file.revisions[slot]) return false
    if(action=="chassis")
    {
        if(!FDRL_CommandChassis().contains(choice)) return false
        file.chassis[slot]=choice
    }
    else if(action=="kit")
    {
        if(!FDRL_CommandKits().contains(choice)) return false
        file.kits[slot]=choice
    }
    else if(action=="order")
    {
        if(!["attack","defend"].contains(choice)) return false
        file.orders[slot]=choice
        entity titan=slot==0?file.defender:file.attackers[slot-1]
        if(IsValid(titan) && IsAlive(titan)) FDTitanTeam_StartOrder(titan,slot,titan.GetOrigin())
    }
    else if(action=="call")
    {
        if(file.called[slot] || file.chassis[slot]=="" || file.kits[slot]=="") return false
        int bought=0
        foreach(bool called in file.called) if(called) bought++
        if(!FDRL_CommandPayTitan(player,slot,bought)) return false
        // Reserve before the manager can yield/create a body; repeated calls fail.
        file.called[slot]=true
        file.buyers[slot]=player.GetPlayerName()
        if(slot==0) file.defenderRespawnAt=0.0
        else file.attackerRespawnAt[slot-1]=0.0
    }
    else if(action=="self_destruct")
    {
        entity titan=slot==0?file.defender:file.attackers[slot-1]
        if(!FDRL_CommandNuke(titan)) return false
        titan.Signal("FDTitanTeam_OrderChanged")
    }
    else return false
    file.revisions[slot]++
    return true
}

void function FDTitanTeam_StartOrder(entity titan,int slot,vector fallback)
{
    if("fdrlCommandNuking" in titan.s) return
    titan.Signal("FDTitanTeam_OrderChanged")
    titan.s.fdrlTeamOrder <- file.orders[slot]
    // Replace the native movement goal too. Ending its script alone leaves the
    // previous assault active while the new routine searches for a target.
    if(!titan.e.isHotDropping)
    {
        titan.AssaultSetFightRadius(0.0)
        titan.AssaultPointClamped(titan.GetOrigin())
    }
    if(file.orders[slot]=="attack") thread FDTitanTeam_Attack(titan,slot+1)
    else
    {
        entity harvester=GetGlobalNetEnt("FD_activeHarvester")
        vector home=IsValid(harvester)?harvester.GetOrigin():fallback
        thread FDTitanGuard_Guard(titan,home,slot)
    }
}
