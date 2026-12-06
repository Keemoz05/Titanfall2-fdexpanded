untyped
globalize_all_functions

void function FDRL_MobilityAttach( entity player )
{
    if ( "fdrlDodgeCallback" in player.s ) return
    player.s.fdrlDodgeCallback <- true
    AddPlayerMovementEventCallback( player, ePlayerMovementEvents.DODGE, FDRL_Dodged )
    AddButtonPressedPlayerInputCallback( player, IN_OFFHAND2, FDPowers_CoreHoverPressed )
    AddButtonPressedPlayerInputCallback( player, IN_OFFHAND3, FDRL_IonCorePressed )
    AddButtonReleasedPlayerInputCallback( player, IN_OFFHAND3, FDRL_IonCoreReleased )
    AddButtonPressedPlayerInputCallback( player, IN_OFFHAND3, FDRL_FlightCorePressed )
    AddButtonPressedPlayerInputCallback( player, IN_DUCK, FDRL_TitanSlidePressed )
    AddButtonPressedPlayerInputCallback( player, IN_DUCKTOGGLE, FDRL_TitanSlidePressed )
    FDRL_PilotPassivesAttach(player)
    thread FDRL_SlipstreamMovement( player )
    thread FDRL_ClearSightOptics( player )
}

void function FDRL_IonCoreReleased( entity player )
{
    if ( !FDRL_IonLaserCoreActive( player ) || !FDRL_EvolutionHas( player, "laser_core_mobility" ) ) return
    entity core = player.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    core.s.fdrlLaserCanStop <- true
}

void function FDRL_IonCorePressed( entity player )
{
    if ( !FDRL_IonLaserCoreActive( player ) || !FDRL_EvolutionHas( player, "laser_core_mobility" ) ) return
    entity core = player.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    if ( !( "fdrlLaserCanStop" in core.s ) || !expect bool( core.s.fdrlLaserCanStop ) ) return
    core.s.fdrlLaserCanStop = false
    core.s.fdrlLaserStopRequested <- true
    core.s.fdrlLaserStopCommandUntil <- Time() + 0.15
    entity soul = player.GetTitanSoul()
    // Manual cancellation never triggers the full-duration Aftershock.
    soul.s.fdrlCoreNaturalEnd <- Time() + 1.0
    if ( core.IsDischarging() )
        core.ForceSustainedDischargeEnd()
    else
        core.ForceChargeEndNoAttack()
}

bool function FDRL_EvolutionFlightCoreActive( entity player )
{
    if ( GAMETYPE != "fd" || !IsValidPlayer( player ) || !IsAlive( player ) || !player.IsTitan() || FDRL_TitanType( player ) != "northstar" ) return false
    if ( !FDRL_EvolutionHas( player, "flight_clusters" ) || !IsTitanCoreFiring( player ) ) return false
    entity core = player.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    return IsValid( core ) && core.GetWeaponClassName() == "mp_titancore_flight_core" && core.IsDischarging()
}

void function FDRL_FlightCorePressed( entity player )
{
    if ( !FDRL_EvolutionFlightCoreActive( player ) ) return
    entity soul = player.GetTitanSoul()
    // Ignore the press that started the Core.
    if ( Time() - soul.GetCoreChargeStartTime() < 0.5 ) return
    entity core = player.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    // Like Ion: cancelling spends the charge and never triggers Aftershock.
    soul.s.fdrlCoreNaturalEnd <- Time() + 1.0
    SoulTitanCore_SetExpireTime( soul, Time() )
    core.ForceSustainedDischargeEnd()
}

void function FDRL_IonCoreDash( entity player, entity weapon )
{
    entity soul = player.GetTitanSoul()
    if ( !IsValid( soul ) ) return
    weapon.EndSignal( "OnDestroy" )
    weapon.EndSignal( "OnSustainedDischargeEnd" )
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    player.EndSignal( "DisembarkingTitan" )
    player.EndSignal( "TitanEjectionStarted" )
    player.EndSignal( "CoreEnd" )
    svGlobal.levelEnt.EndSignal( "CleanUpEntitiesForRoundEnd" )

    // Use Sword Core's meter and recharge rate without changing Ion's melee.
    ServerToClientStringCommand( player, "fd_rl_dash_meter 1" )
    player.Server_SetDodgePower( 100.0 )
    player.SetPowerRegenRateScale( 6.5 )
    OnThreadEnd( function() : ( player, soul )
    {
        if ( !IsValid( player ) ) return
        ServerToClientStringCommand( player, "fd_rl_dash_meter 0" )
        float normalScale = 1.0
        if ( IsValid( soul ) && player.GetTitanSoul() == soul && "fdrlDashRegenScale" in soul.s )
            normalScale = expect float( soul.s.fdrlDashRegenScale )
        player.SetPowerRegenRateScale( normalScale )
    } )
    while ( FDRL_EvolutionHas( player, "laser_core_mobility" ) )
        WaitFrame()
}

void function FDRL_SlipstreamMovement( entity player )
{
    player.EndSignal( "OnDestroy" )
    table movement = { soul = null, effect = -1 }
    OnThreadEnd( function() : ( movement )
    {
        if ( movement.effect >= 0 && IsValid( movement.soul ) ) StatusEffect_Stop( movement.soul, movement.effect )
    } )
    while ( IsValid( player ) )
    {
        entity soul = player.GetTitanSoul()
        bool active = IsAlive( player ) && player.IsTitan() && player.IsSprinting() && IsValid( soul ) && "fdrlSlipstreamUntil" in soul.s && soul.s.fdrlSlipstreamUntil > Time() && FDRL_HasAugment( player, "slipstream" )
        if ( movement.effect >= 0 && ( !active || movement.soul != soul ) )
        {
            if ( IsValid( movement.soul ) ) StatusEffect_Stop( movement.soul, movement.effect )
            movement.soul = null
            movement.effect = -1
        }
        // Native speed boosts scale the final sprint value, including paid ranks.
        // Apply only while sprinting; keep walking and other native effects intact.
        if ( active && movement.effect < 0 )
        {
            movement.soul = soul
            // Native Titan movement contributes twice the effect severity.
            movement.effect = StatusEffect_AddEndless( soul, eStatusEffect.speed_boost, 0.25 )
        }
        WaitFrame()
    }
}

// Clear Sight: a Titan dash clears FD sky smoke walls, and cloaked enemies near
// the Titan get the native sonar outline for the whole team.
const float FDRL_CLEAR_SIGHT_DASH_TIME = 0.45   // how long after a dash the Titan clears smoke it touches
const float FDRL_CLEAR_SIGHT_TOUCH = 64.0       // extra reach around the Titan's centre
const float FDRL_CLEAR_SIGHT_RANGE = 1575.0     // 40 metres
const float FDRL_CLEAR_SIGHT_LINGER = 1.0       // outline stays this long after leaving range or cloak

struct
{
    table<entity, float> revealedUntil
} fdrlClearSight

void function FDRL_ClearSightDash( entity player )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    float until = Time() + FDRL_CLEAR_SIGHT_DASH_TIME
    while ( Time() < until && player.IsTitan() )
    {
        Smokescreen_ClearSky( player.GetWorldSpaceCenter(), FDRL_CLEAR_SIGHT_TOUCH )
        WaitFrame()
    }
}

void function FDRL_ClearSightOptics( entity player )
{
    player.EndSignal( "OnDestroy" )
    while ( true )
    {
        wait 0.5
        if ( !IsAlive( player ) || !player.IsTitan() || !FDRL_HasAugment( player, "clear_sight" ) ) continue
        foreach ( entity npc in GetNPCArrayEx( "any", TEAM_IMC, TEAM_ANY, player.GetOrigin(), FDRL_CLEAR_SIGHT_RANGE ) )
        {
            if ( !IsAlive( npc ) || !IsCloaked( npc ) ) continue
            bool active = npc in fdrlClearSight.revealedUntil
            fdrlClearSight.revealedUntil[npc] <- Time() + FDRL_CLEAR_SIGHT_LINGER
            if ( !active ) thread FDRL_ClearSightReveal( npc )
        }
    }
}

void function FDRL_ClearSightReveal( entity npc )
{
    npc.EndSignal( "OnDestroy" )
    npc.EndSignal( "OnDeath" )
    svGlobal.levelEnt.EndSignal( "CleanUpEntitiesForRoundEnd" )
    // No owner: the FD sonar score is only for real sonar pulses.
    SonarStart( npc, npc.GetOrigin(), TEAM_MILITIA, null )
    IncrementSonarPerTeam( TEAM_MILITIA )
    OnThreadEnd( function() : ( npc )
    {
        DecrementSonarPerTeam( TEAM_MILITIA )
        if ( IsValid( npc ) ) SonarEnd( npc, TEAM_MILITIA )
        if ( npc in fdrlClearSight.revealedUntil ) delete fdrlClearSight.revealedUntil[npc]
    } )
    while ( Time() < fdrlClearSight.revealedUntil[npc] ) wait 0.25
}

// Titan Slide tuning. Feel is untested; adjust these after play.
const float FDRL_SLIDE_MIN_SPEED = 250.0     // horizontal speed needed when not sprinting or dashing
const float FDRL_SLIDE_START_FLOOR = 480.0   // slowest slide start speed
const float FDRL_SLIDE_START_CAP = 650.0     // fastest slide start speed (a dash is not carried in full)
const float FDRL_SLIDE_END_SPEED = 260.0     // speed when the slide hands control back
const float FDRL_SLIDE_DURATION = 0.75       // about 8 metres at the default values
const float FDRL_SLIDE_COOLDOWN = 1.2        // from the end of one slide to the next
const float FDRL_SLIDE_STEER = 0.06          // how much movement input bends the slide each frame

void function FDRL_TitanSlidePressed( entity player )
{
    if ( !IsValidPlayer( player ) || !IsAlive( player ) || !player.IsTitan() || !player.IsOnGround() ) return
    if ( !FDRL_HasAugment( player, "titan_slide" ) ) return
    if ( "fdrlSlideReadyAt" in player.s && Time() < player.s.fdrlSlideReadyAt ) return
    vector velocity = player.GetVelocity()
    vector flat = <velocity.x, velocity.y, 0>
    float speed = Length( flat )
    bool dashed = "fdrlLastTitanDash" in player.s && Time() - player.s.fdrlLastTitanDash < 0.6
    // Needs momentum: sprinting, a recent dash, or already moving fast.
    if ( speed < 120.0 || ( !player.IsSprinting() && !dashed && speed < FDRL_SLIDE_MIN_SPEED ) ) return
    player.s.fdrlSlideReadyAt <- Time() + FDRL_SLIDE_DURATION + FDRL_SLIDE_COOLDOWN
    thread FDRL_TitanSlide( player, Normalize( flat ), speed )
}

void function FDRL_TitanSlide( entity player, vector direction, float speed )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    player.EndSignal( "DisembarkingTitan" )
    player.EndSignal( "TitanEjectionStarted" )
    svGlobal.levelEnt.EndSignal( "CleanUpEntitiesForRoundEnd" )

    float start = Time()
    float startSpeed = clamp( speed * 1.15, FDRL_SLIDE_START_FLOOR, FDRL_SLIDE_START_CAP )
    float dashAtStart = "fdrlLastTitanDash" in player.s ? expect float( player.s.fdrlLastTitanDash ) : -1.0
    float lastSet = startSpeed
    float groundTime = Time()
    while ( Time() - start < FDRL_SLIDE_DURATION )
    {
        if ( !IsAlive( player ) || !player.IsTitan() ) return
        // Small bumps keep the slide; leaving a ledge ends it and keeps momentum.
        if ( player.IsOnGround() ) groundTime = Time()
        else if ( Time() - groundTime > 0.15 ) return
        // A new dash takes over the movement.
        if ( "fdrlLastTitanDash" in player.s && player.s.fdrlLastTitanDash > dashAtStart ) return
        vector velocity = player.GetVelocity()
        // Stop when a wall or enemy blocks the slide.
        if ( Time() - start > 0.1 && Length( <velocity.x, velocity.y, 0> ) < lastSet * 0.5 ) return
        vector angles = player.EyeAngles()
        angles.x = 0
        angles.z = 0
        vector input = AnglesToForward( angles ) * player.GetInputAxisForward() + AnglesToRight( angles ) * player.GetInputAxisRight()
        if ( LengthSqr( input ) > 0.01 ) direction = Normalize( direction + Normalize( input ) * FDRL_SLIDE_STEER )
        float t = ( Time() - start ) / FDRL_SLIDE_DURATION
        // Ease out: fast at first, then settle to the end speed.
        lastSet = FDRL_SLIDE_END_SPEED + ( startSpeed - FDRL_SLIDE_END_SPEED ) * ( 1.0 - t ) * ( 1.0 - t )
        vector slide = direction * lastSet
        player.SetVelocity( <slide.x, slide.y, velocity.z> )
        WaitFrame()
    }
}

void function FDRL_Dodged( entity player )
{
    if ( !player.IsTitan() || !IsAlive( player ) ) return
    // Titan Slide reads this to allow a slide out of a dash, and a dash ends a slide.
    player.s.fdrlLastTitanDash <- Time()
    if ( FDRL_HasAugment( player, "clear_sight" ) ) thread FDRL_ClearSightDash( player )
    // Mark the burst at the native event, before any flight velocity write.
    // Polling charge alone can see it one frame late and cancel the impulse.
    if ( FDRL_IonLaserCoreActive( player ) )
        FDRL_RecordFlightDash( player )
    if ( !FDRL_HasAugment( player, "slipstream" ) ) return
    entity soul = player.GetTitanSoul()
    if ( !IsValid( soul ) ) return
    soul.s.fdrlSlipstreamUntil <- Time() + 3.0
    FDRL_Apply( player )
}

void function FDRL_RecordFlightDash( entity player )
{
    table settings = GetSettingsForPlayer_DodgeTable( player )
    vector angles = player.EyeAngles()
    angles.x = 0
    angles.z = 0
    vector direction = AnglesToForward( angles ) * player.GetInputAxisForward() + AnglesToRight( angles ) * player.GetInputAxisRight()
    if ( LengthSqr( direction ) < 0.01 ) direction = AnglesToForward( angles )
    float slow = max( 0.0, 1.0 - StatusEffect_Get( player, eStatusEffect.dodge_speed_slow ) )
    player.s.fdrlFlightDashVelocity <- Normalize( direction ) * FDRL_Number( settings.dodgeSpeed ) * slow
    player.s.fdrlFlightDashImpulseUntil <- Time() + FDRL_Number( settings.dodgeDuration )
    player.s.fdrlFlightDashUntil <- Time() + 0.3
}

vector function FDRL_FlightDashVelocity( entity player, vector velocity )
{
    if ( "fdrlFlightDashImpulseUntil" in player.s && Time() < player.s.fdrlFlightDashImpulseUntil )
    {
        vector dash = expect vector( player.s.fdrlFlightDashVelocity )
        velocity.x = dash.x
        velocity.y = dash.y
    }
    return velocity
}

float function FDRL_Number( var value )
{
    return typeof value == "int" ? float( expect int( value ) ) : expect float( value )
}

// Native kit capacity is measured before our modifier. Reduce normalized stored
// power with the cost, retaining the same number of already charged dashes.
table function FDRL_DashSettings( entity player, var baseline, var build, string legacy = "" )
{
    string type = FDRL_TitanType( player )
    int normal = ["ronin","northstar","brute4"].contains( type ) ? 2 : 1
    float oldRatio = 1.0
    array<string> current = UntypedArrayToStringArray( player.GetPlayerSettingsMods() )
    if ( current.contains( "fdrl_reserve" ) || current.contains( "fdrl_reserve_kit" ) )
    {
        int previousCapacity = normal + ( current.contains( "fdrl_reserve_kit" ) ? 1 : 0 )
        oldRatio = [0.0,50.0,33.0,25.0,20.0][previousCapacity] / [0.0,100.0,50.0,33.0,25.0][previousCapacity]
    }
    float drain = FDRL_Number( GetSettingsForPlayer_DodgeTable( player )["dodgePowerDrain"] ) / oldRatio
    int capacity = maxint( 1, minint( 4, int( floor( 100.0 / drain + 0.5 ) ) ) )
    int reserve = FDRL_Owns( build, "dash_reserve" ) ? capacity : 0
    float ratio = reserve ? [0.0,50.0,33.0,25.0,20.0][capacity] / drain : 1.0
    baseline.dashRatio <- ratio
    return { mod = reserve ? ( capacity > normal ? "fdrl_reserve_kit" : "fdrl_reserve" ) : "", powerRatio = ratio / oldRatio }
}

