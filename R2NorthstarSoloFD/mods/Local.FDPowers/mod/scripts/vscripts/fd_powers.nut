global function FDPowers_Init
global function FDPowers_OnWallCreated
global function FDPowers_WallCommand
global function FDPowers_RepairShield
global function FDPowers_FlightVelocity
global function FDPowers_FlightCommand
global function FDPowers_CoreHoverPressed
global function FDPowers_SetBuild
global function FDPowers_HUDText
global function FDPowers_BuffState
global function FDPowers_Capture
global function FDPowers_Restore
global function FDPowers_RearmCooldowns

const FD_POWER_WALL = "mp_titanability_particle_wall"
const FD_POWER_REPAIR_FRACTION = 0.50
const FD_POWER_FLIGHT_DURATION = 6.0
const FD_POWER_FLIGHT_COOLDOWN = 18.0
const FD_POWER_FLIGHT_SPEED = 250.0
const FD_POWER_CORE_HOVER_SPEED = 450.0
const FD_POWER_CORE_HOVER_ACCELERATION = 1350.0

struct FDPowerState
{
    bool legionWall = false
    bool fieldRepair = false
    bool ionFlight = false
    bool flying = false
    bool coreHover = false
    float coreHoverInputAt = 0.0
    float flightReadyAt = 0.0
    float flightEndsAt = 0.0
    float flightStartedAt = 0.0
    float nextFlightHudAt = 0.0
    float dashUntil = 0.0
    float wallReadyAt = 0.0
    float wallEndsAt = 0.0
    bool restoringWall = false
}

struct FDPowerWall
{
    entity owner
    entity wall
    float expires = 0.0
}

struct
{
    table<entity, table<string, FDPowerState> > players
    table<entity, string> activeType
    array<FDPowerWall> walls
} file

void function FDPowers_Init()
{
    if ( GAMETYPE != "fd" )
        return
    PrecacheWeapon( FD_POWER_WALL )
    PrecacheParticleSystem( $"P_xo_jet_fly_large" )
    PrecacheParticleSystem( $"P_xo_jet_fly_small" )
    RegisterSignal( "FDPowers_StopFlight" )
    AddClientCommandCallback( "fd_power_legion", FDPowers_LegionCommand )
    AddClientCommandCallback( "fd_power_ion", FDPowers_IonCommand )
    AddClientCommandCallback( "fd_flight", FDPowers_FlightCommand )
    AddClientCommandCallback( "fd_ion_core_hover", FDPowers_CoreHoverCommand )
    AddClientCommandCallback( "fd_power_test_core", FDPowers_TestCoreCommand )
    AddClientCommandCallback( "fd_power_status", FDPowers_StatusCommand )
    AddClientCommandCallback( "fd_power_reset", FDPowers_ResetCommand )
    AddCallback_OnClientDisconnected( FDPowers_Disconnected )
    AddCallback_OnRoundEndCleanup( FDPowers_RoundCleanup )
    thread FDPowers_Manager()
    print( "[FDPOWER] Ready v0.7.0. Flight/Wall use shared direct keys and independent cooldowns." )
}

FDPowerState function FDPowers_State( entity player )
{
    if ( !( player in file.players ) ) file.players[player] <- {}
    string type = "shared"
    if ( !( type in file.players[player] ) )
    {
        FDPowerState state
        file.players[player][type] <- state
    }
    return file.players[player][type]
}

bool function FDPowers_Allowed( entity player )
{
    return GAMETYPE == "fd" && IsValidPlayer( player ) && player.GetTeam() == TEAM_MILITIA && GetGameState() == eGameState.Playing
}

void function FDPowers_Message( entity player, string message )
{
    print( "[FDPOWER] " + message )
    if ( player in file.players )
        FDPowers_State( player ).nextFlightHudAt = Time() + 4.5
    // Keep diagnostics without blue HUD notices.
}

bool function FDPowers_LegionCommand( entity player, array<string> args )
{
    if ( !FDPowers_Allowed( player ) )
        return true
    FDPowerState state = FDPowers_State( player )
    FDPowers_Message( player, "Choose Particle Wall and then Field Repair through rewards or cmd fd_shop. They are separate run augments." )
    return true
}

bool function FDPowers_WallCommand( entity player, array<string> args )
{
    if ( !FDPowers_Allowed( player ) || !IsAlive( player ) || !player.IsTitan() || !FDRL_HasAugment( player, "legion_wall" ) ) return true
    if ( player.ContextAction_IsActive() || player.GetParent() != null || player.IsPhaseShifted() || !IsValid( player.GetTitanSoul() ) ) return true
    FDPowerState state = FDPowers_State( player )
    table timers = FDRL_SharedTimers( player )
    if ( "wall" in timers && Time() < expect float( timers.wall ) ) return true
    // Native wall helper needs no offhand replacement. Gun Shield and other slots stay intact.
    state.wallReadyAt = Time() + 10.0 * FDRL_CooldownScale( player )
    timers.wall <- state.wallReadyAt
    state.wallEndsAt = Time() + 6.0
    vector angles = player.CameraAngles()
    angles.x = 0
    CreateParticleWallForOwnerFromDirection( player, 6.0, AnglesToForward( angles ) )
    state.nextFlightHudAt = 0.0
    return true
}

int function FDPowers_RepairShield( entity titan )
{
    if ( !IsValid( titan ) || !IsAlive( titan ) || !titan.IsTitan() )
        return 0
    entity soul = titan.GetTitanSoul()
    if ( !IsValid( soul ) )
        return 0
    int before = soul.GetShieldHealth()
    int maximum = soul.GetShieldHealthMax()
    int after = minint( maximum, before + int( maximum * FD_POWER_REPAIR_FRACTION ) )
    soul.SetShieldHealth( after )
    return after - before
}

// Called only after the native wall helper has created a real vortex_sphere.
void function FDPowers_OnWallCreated( entity owner, entity wall, float duration = 6.0 )
{
    if ( !FDPowers_Allowed( owner ) || !IsValid( wall ) || !owner.IsTitan() )
        return
    if ( !( owner in file.players ) )
        return
    foreach ( record in file.walls )
        if ( record.wall == wall )
            return
    FDPowerWall record
    record.owner = owner
    record.wall = wall
    record.expires = Time()+duration
    file.walls.append( record )
}

// The roguelike manager supplies only the equipped type's build. These are session flags,
// not the durable ownership store; cleanup must not delete the per-type run build.
void function FDPowers_SetBuild( entity player, bool wall, bool repair, bool flight )
{
    string type = FDRL_Type( player )
    if ( player in file.activeType && file.activeType[player] != type ) player.Signal( "FDPowers_StopFlight" )
    file.activeType[player] <- type
    FDPowerState state = FDPowers_State( player )
    if ( state.ionFlight && !flight && state.flying ) player.Signal( "FDPowers_StopFlight" )
    table timers = FDRL_SharedTimers( player )
    if ( "flight" in timers ) state.flightReadyAt = expect float( timers.flight )
    if ( "wall" in timers ) state.wallReadyAt = expect float( timers.wall )
    state.legionWall = wall
    state.fieldRepair = repair && wall
    state.ionFlight = flight
}

void function FDPowers_Manager()
{
    while ( true )
    {
        foreach ( player in GetPlayerArray() )
            if ( player in file.players )
            {
                // The roguelike manager presents all added powers together.
            }
        for ( int i = file.walls.len() - 1; i >= 0; i-- )
            if ( !IsValid( file.walls[i].wall ) )
                file.walls.remove( i )
        wait 0.5
    }
}

void function FDPowers_DestroyWalls( entity owner = null )
{
    for ( int i = file.walls.len() - 1; i >= 0; i-- )
    {
        if ( owner != null && file.walls[i].owner != owner )
            continue
        if ( IsValid( file.walls[i].wall ) )
            file.walls[i].wall.Destroy()
        file.walls.remove( i )
    }
}

void function FDPowers_RoundCleanup()
{
    foreach ( player, builds in file.players )
        if ( IsValid( player ) )
            player.Signal( "FDPowers_StopFlight" )
    FDPowers_DestroyWalls()
}

void function FDPowers_Disconnected( entity player )
{
    if ( IsValid( player ) )
        player.Signal( "FDPowers_StopFlight" )
    FDPowers_DestroyWalls( player )
    if ( player in file.players )
        delete file.players[player]
    if ( player in file.activeType ) delete file.activeType[player]
}

table function FDPowers_Capture( entity player )
{
    FDPowerState state = FDPowers_State(player)
    array walls
    table data = { flight = state.flying ? max(0.0,state.flightEndsAt-Time()) : 0.0, flightElapsed = state.flying ? max(0.0,Time()-state.flightStartedAt) : 0.0, dash = max(0.0,state.dashUntil-Time()), walls = walls }
    foreach ( record in file.walls )
        if ( record.owner == player && IsValid(record.wall) )
            walls.append( { origin = FDRL_VectorData(record.wall.GetOrigin()), angles = FDRL_VectorData(record.wall.GetAngles()), duration = max(0.0,record.expires-Time()), health = record.wall.GetHealth() } )
    return data
}

void function FDPowers_Restore( entity player, table data )
{
    if ( !IsAlive(player) || !player.IsTitan() ) return
    FDPowerState state = FDPowers_State(player)
    state.dashUntil = Time()+FDRL_Number(data.dash)
    if ( data.flight > 0.0 && !state.coreHover && FDRL_HasAugment(player,"ion_flight") )
    {
        state.flying = true
        state.flightEndsAt = Time()+FDRL_Number(data.flight)
        thread FDPowers_Flight(player,state,player.GetTitanSoul(),FDRL_Number(data.flightElapsed))
    }
    state.restoringWall = true
    array walls = expect array(data.walls)
    foreach ( value in walls )
    {
        table wall = expect table(value)
        if ( FDRL_Number(wall.duration) > 0.0 ) FDPowers_RestoreWall(player,wall)
    }
    state.restoringWall = false
}

bool function FDPowers_ResetCommand( entity player, array<string> args )
{
    FDPowers_Message( player, "New Starts reset the run. Use Resume Previous Run to continue a saved run." )
    return true
}

bool function FDPowers_StatusCommand( entity player, array<string> args )
{
    if ( !FDPowers_Allowed( player ) )
        return true
    FDPowerState state = FDPowers_State( player )
    string message = "Wall=" + state.legionWall + " key=" + FDRL_AbilityKey( player, "legion_wall" ) + " cooldown=" + format( "%.1f", max( 0.0, state.wallReadyAt - Time() ) ) + " | Flight=" + state.ionFlight + " key=" + FDRL_AbilityKey( player, "ion_flight" ) + " | flying=" + state.flying + " cooldown=" + format( "%.1f", max( 0.0, state.flightReadyAt - Time() ) )
    if ( player.IsTitan() )
    {
        entity defensive = player.GetOffhandWeapon( OFFHAND_SPECIAL )
        message += " | " + GetTitanCharacterName( player ) + " | defense=" + ( IsValid( defensive ) ? defensive.GetWeaponClassName() : "none" )
    }
    FDPowers_Message( player, message )
    return true
}

bool function FDPowers_IonCommand( entity player, array<string> args )
{
    if ( !FDPowers_Allowed( player ) )
        return true
    FDPowerState state = FDPowers_State( player )
    FDPowers_Message( player, "Choose Borrowed Flight through rewards or cmd fd_shop. Use its assigned key or cmd fd_flight." )
    return true
}

bool function FDPowers_FlightCommand( entity player, array<string> args )
{
    if ( !FDPowers_Allowed( player ) || !( player in file.players ) )
        return true
    FDPowerState state = FDPowers_State( player )
    if ( !FDRL_HasAugment( player, "ion_flight" ) )
        return true
    if ( state.coreHover )
        return true
    if ( state.flying )
    {
        player.Signal( "FDPowers_StopFlight" )
        return true
    }
    if ( !IsAlive( player ) || !player.IsTitan() || FDRL_TitanType( player ) == "northstar" )
    {
        FDPowers_Message( player, "Flight requires a compatible Titan." )
        return true
    }
    if ( player.ContextAction_IsActive() || player.GetParent() != null || player.IsPhaseShifted() )
        return true
    if ( !IsValid( player.GetTitanSoul() ) )
        return true
    if ( "flight" in FDRL_SharedTimers( player ) && Time() < expect float( FDRL_SharedTimers( player ).flight ) )
    {
        FDPowers_Message( player, "Flight cooldown: " + format( "%.1f", state.flightReadyAt - Time() ) + "s" )
        return true
    }
    // Commit before starting the thread: repeated input cannot start parallel flights.
    state.flying = true
    state.flightEndsAt = Time() + FD_POWER_FLIGHT_DURATION
    state.flightReadyAt = state.flightEndsAt + FD_POWER_FLIGHT_COOLDOWN * FDRL_CooldownScale( player )
    state.nextFlightHudAt = 0.0
    thread FDPowers_Flight( player, state, player.GetTitanSoul() )
    return true
}

void function FDPowers_CoreHoverPressed( entity player )
{
    if ( !FDPowers_Allowed( player ) || !FDRL_IonLaserCoreActive( player ) || !IsTitanCoreFiring( player ) ||
        !FDRL_EvolutionHas( player, "laser_core_mobility" ) || player.ContextAction_IsActive() ||
        player.GetParent() != null || player.IsPhaseShifted() )
        return
    entity soul = player.GetTitanSoul()
    if ( !IsValid( soul ) ) return
    FDPowerState state = FDPowers_State( player )
    // A G press may also arrive as the bound Tactical input.
    if ( Time() < state.coreHoverInputAt ) return
    state.coreHoverInputAt = Time() + 0.12
    // A press can end either active flight. The next press starts the Core hover.
    if ( state.flying || state.coreHover )
    {
        player.Signal( "FDPowers_StopFlight" )
        return
    }
    state.coreHover = true
    thread FDPowers_Flight( player, state, soul, 0.0, player.GetOffhandWeapon( OFFHAND_EQUIPMENT ) )
}

bool function FDPowers_CoreHoverCommand( entity player, array<string> args )
{
    if ( args.len() == 0 ) FDPowers_CoreHoverPressed( player )
    return true
}

// Borrow Northstar's acceleration curve for takeoff, then hold altitude.
// This is an additional scripted active power; no engine offhand slot is consumed.
vector function FDPowers_FlightVelocity( vector current, float elapsed, float speed = FD_POWER_FLIGHT_SPEED )
{
    if ( elapsed < 0.5 )
        current.z = GraphCapped( elapsed, 0.0, 0.5, 225.0, 450.0 )
    else if ( elapsed < 1.25 )
        current.z = GraphCapped( elapsed, 0.5, 1.25, 450.0, 0.0 )
    else
        current.z = 0.0
    vector horizontal = <current.x, current.y, 0>
    if ( Length( horizontal ) > speed )
    {
        horizontal = Normalize( horizontal ) * speed
        current.x = horizontal.x
        current.y = horizontal.y
    }
    return current
}

void function FDPowers_Flight( entity player, FDPowerState state, entity soul, float elapsed = 0.0, entity core = null )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    player.EndSignal( "TitanEjectionStarted" )
    player.EndSignal( "DisembarkingTitan" )
    player.EndSignal( "OnSyncedMelee" )
    player.EndSignal( "FDPowers_StopFlight" )
    svGlobal.levelEnt.EndSignal( "CleanUpEntitiesForRoundEnd" )
    bool coreHover = IsValid( core )
    if ( coreHover )
    {
        core.EndSignal( "OnDestroy" )
        core.EndSignal( "OnSustainedDischargeEnd" )
        player.EndSignal( "CoreEnd" )
    }
    array<entity> flightFX
    table sharedTimers = FDRL_SharedTimers( player )
    float cooldownScale = FDRL_CooldownScale( player )
    float startedAt = Time() - elapsed
    if ( !coreHover ) state.flightStartedAt = startedAt
    // Read the active settings once. Cleanup does not overwrite a newly spawned pilot/Titan.
    // GetPlayerSettingsField returns a boxed float. A float(...) conversion on
    // that value raises "Cannot cast type float to float" in this game's VM.
    float normalAirSpeed = expect float( player.GetPlayerSettingsField( "airSpeed" ) )
    float normalAirAcceleration = expect float( player.GetPlayerSettingsField( "airAcceleration" ) )
    float normalGravity = expect float( player.GetPlayerSettingsField( "gravityScale" ) )
    table movementState = expect table( player.s )
    table flightLocks = { dodge = false }

    OnThreadEnd( function() : ( player, state, soul, flightFX, normalAirSpeed, normalAirAcceleration, normalGravity, sharedTimers, cooldownScale, flightLocks, coreHover )
    {
        if ( coreHover ) state.coreHover = false
        else
        {
            state.flying = false
            state.flightEndsAt = 0.0
            state.flightStartedAt = 0.0
            // Cancel/interrupt never clears cooldown. It starts from the actual end of flight.
            float endingScale = IsValidPlayer( player ) ? FDRL_CooldownScale( player ) : cooldownScale
            state.flightReadyAt = Time() + FD_POWER_FLIGHT_COOLDOWN * endingScale
            sharedTimers.flight <- state.flightReadyAt
        }
        foreach ( fx in flightFX )
            if ( IsValid( fx ) )
                fx.Destroy()
        if ( IsValid( player ) )
        {
            StopSoundOnEntity( player, "titan_flight_hover_1p" )
            StopSoundOnEntity( player, "titan_flight_hover_3p" )
            if ( player.IsTitan() && player.GetTitanSoul() == soul )
            {
                if ( flightLocks.dodge ) player.Server_TurnDodgeDisabledOff()
                player.kv.airSpeed = normalAirSpeed
                player.kv.airAcceleration = normalAirAcceleration
                player.kv.gravity = normalGravity
                if ( IsAlive( player ) )
                {
                    vector velocity = player.GetVelocity()
                    if ( coreHover && velocity.z > 0.0 )
                        player.SetVelocity( <velocity.x, velocity.y, 0> )
                    EmitSoundOnEntityOnlyToPlayer( player, player, "titan_flight_descent_1p" )
                    EmitSoundOnEntityExceptToPlayer( player, player, "titan_flight_descent_3p" )
                }
            }
        }
        if ( !coreHover ) print( "[FDPOWER] Flight ended; movement restored; cooldown=" + FD_POWER_FLIGHT_COOLDOWN )
    } )

    float speed = coreHover ? FD_POWER_CORE_HOVER_SPEED : FD_POWER_FLIGHT_SPEED
    player.kv.airSpeed = speed
    player.kv.airAcceleration = coreHover ? FD_POWER_CORE_HOVER_ACCELERATION : 540.0
    player.kv.gravity = 0.0
    // Own only Flight's dash lock. Other ability/context locks remain independent.
    // Check each attachment separately; Ion does not promise Northstar's full thruster set.
    array<string> attachments = [ "FX_L_BOT_THRUST", "FX_R_BOT_THRUST", "FX_L_TOP_THRUST", "FX_R_TOP_THRUST" ]
    foreach ( int i, string name in attachments )
    {
        int attachment = player.LookupAttachment( name )
        if ( attachment <= 0 )
            continue
        asset effect = i < 2 ? $"P_xo_jet_fly_large" : $"P_xo_jet_fly_small"
        flightFX.append( StartParticleEffectOnEntity_ReturnEntity( player, GetParticleSystemIndex( effect ), FX_PATTACH_POINT_FOLLOW, attachment ) )
    }
    EmitSoundOnEntityOnlyToPlayer( player, player, "titan_flight_liftoff_1p" )
    EmitSoundOnEntityExceptToPlayer( player, player, "titan_flight_liftoff_3p" )
    EmitSoundOnEntityOnlyToPlayer( player, player, "titan_flight_hover_1p" )
    EmitSoundOnEntityExceptToPlayer( player, player, "titan_flight_hover_3p" )
    if ( !coreHover ) print( "[FDPOWER] Flight started: 6 seconds; primary, core and offhands retained." )
    float previousDashPower = player.GetDodgePower()
    while ( coreHover ? FDRL_IonLaserCoreActive( player ) && FDRL_EvolutionHas( player, "laser_core_mobility" ) : Time() < state.flightEndsAt )
    {
        if ( !FDPowers_Allowed( player ) || !IsAlive( player ) || !player.IsTitan() || player.GetTitanSoul() != soul || player.ContextAction_IsActive() || player.GetParent() != null )
            break
        entity harvester = GetGlobalNetEnt( "FD_activeHarvester" )
        if ( IsValid( harvester ) && !IsHarvesterAlive( harvester ) )
            break
        bool allowDash = coreHover || FDRL_IonLaserCoreActive( player )
        player.kv.airAcceleration = coreHover ? FD_POWER_CORE_HOVER_ACCELERATION : 540.0
        if ( flightLocks.dodge && allowDash )
        {
            player.Server_TurnDodgeDisabledOff()
            flightLocks.dodge = false
        }
        else if ( !flightLocks.dodge && !allowDash )
        {
            player.Server_TurnDodgeDisabledOn()
            flightLocks.dodge = true
        }
        vector velocity = player.GetVelocity()
        // Keep native dash bursts; ordinary flight still uses its cruise limit.
        float dashPower = player.GetDodgePower()
        if ( allowDash && "fdrlFlightDashUntil" in movementState )
            state.dashUntil = max( state.dashUntil, expect float( movementState.fdrlFlightDashUntil ) )
        if ( allowDash && dashPower < previousDashPower - 0.1 )
        {
            // Never generate an impulse from charge changes alone: buying Dash
            // Reserve also rescales power. Only the native event accepts a dash.
            state.dashUntil = Time() + 0.3
        }
        previousDashPower = dashPower
        // Sustain only an accepted native dash, using its current kit settings.
        if ( allowDash && Time() < state.dashUntil )
            player.SetVelocity( FDRL_FlightDashVelocity( player, velocity ) )
        else
            player.SetVelocity( FDPowers_FlightVelocity( velocity, Time() - startedAt, speed ) )
        WaitFrame()
    }
}

void function FDPowers_FlightHUD( entity player )
{
    // The compact ability HUD owns status presentation; no blue text overlay.
}

string function FDPowers_HUDText( entity player )
{
    FDPowerState state = FDPowers_State( player )
    if ( !( state.ionFlight || state.legionWall ) || !FDPowers_Allowed( player ) || !IsAlive( player ) || !player.IsTitan() ) return ""
    string status = ""
    if ( state.ionFlight )
    {
        status = FDRL_KeyLabel( FDRL_AbilityKey( player, "ion_flight" ) ) + ": FLIGHT "
        if ( state.flying ) status += format( "%.1f", max( 0.0, state.flightEndsAt - Time() ) ) + "s | press again to descend"
        else if ( Time() < state.flightReadyAt ) status += format( "%.0f", state.flightReadyAt - Time() ) + "s cooldown"
        else status += "READY"
    }
    if ( state.legionWall )
    {
        if ( status != "" ) status += "\n"
        status += FDRL_KeyLabel( FDRL_AbilityKey( player, "legion_wall" ) ) + ": WALL "
        if ( Time() < state.wallEndsAt ) status += format( "%.0f", state.wallEndsAt - Time() ) + "s active"
        else if ( Time() < state.wallReadyAt ) status += format( "%.0f", state.wallReadyAt - Time() ) + "s cooldown"
        else status += "READY"
    }
    return status
}

table function FDPowers_BuffState(entity player)
{
    FDPowerState state=FDPowers_State(player)
    float wall=0.0
    foreach(FDPowerWall entry in file.walls)
        if(entry.owner==player && IsValid(entry.wall)) wall=max(wall,entry.expires)
    return {flight=state.flying?state.flightEndsAt:0.0,wall=wall}
}

// Monarch Full Rearm: make Flight and Particle Wall ready only while they are
// on cooldown. A flight in progress or a standing wall is left alone.
array<string> function FDPowers_RearmCooldowns( entity player, bool flight, bool wall )
{
    array<string> reset
    if ( !FDPowers_Allowed( player ) )
        return reset
    FDPowerState state = FDPowers_State( player )
    table timers = FDRL_SharedTimers( player )
    table active = FDPowers_BuffState( player )
    float now = Time()
    if ( flight && !state.flying && "flight" in timers && expect float( timers.flight ) > now )
    {
        state.flightReadyAt = now
        timers.flight <- now
        reset.append( "ion_flight" )
    }
    if ( wall && expect float( active.wall ) <= now && "wall" in timers && expect float( timers.wall ) > now )
    {
        state.wallReadyAt = now
        timers.wall <- now
        reset.append( "legion_wall" )
    }
    return reset
}

bool function FDPowers_TestCoreCommand( entity player, array<string> args )
{
    if ( !FDPowers_Allowed( player ) || !IsAlive( player ) || !player.IsTitan() )
        return true
    string type = GetTitanCharacterName( player )
    bool monarch = type == "vanguard" && FDRL_Run( player ) != null
    bool ion = type == "ion" && player in file.players && FDPowers_State( player ).ionFlight
    if ( !monarch && !ion )
        return true
    entity soul = player.GetTitanSoul()
    if ( !IsValid( soul ) || player.ContextAction_IsActive() || player.GetPlayerNetInt( EARNMETER_MODE ) == eEarnMeterMode.CORE_ACTIVE || soul.GetCoreChargeExpireTime() > Time() )
        return true
    SoulTitanCore_SetNextAvailableTime( soul, 1.0 )
    FDPowers_Message( player, monarch ? "TEST: Upgrade Core ready. Use your normal core button." : "TEST: Laser Core ready. Use your normal core button." )
    return true
}
