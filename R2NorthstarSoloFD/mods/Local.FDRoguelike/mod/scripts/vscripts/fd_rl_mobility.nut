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
    FDRL_PilotPassivesAttach(player)
    thread FDRL_SlipstreamMovement( player )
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

void function FDRL_Dodged( entity player )
{
    if ( !player.IsTitan() || !IsAlive( player ) ) return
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

