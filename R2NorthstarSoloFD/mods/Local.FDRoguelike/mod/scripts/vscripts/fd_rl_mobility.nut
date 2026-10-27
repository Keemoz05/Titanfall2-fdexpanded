untyped
globalize_all_functions

void function FDRL_MobilityAttach( entity player )
{
    if ( "fdrlDodgeCallback" in player.s ) return
    player.s.fdrlDodgeCallback <- true
    AddPlayerMovementEventCallback( player, ePlayerMovementEvents.DODGE, FDRL_Dodged )
    FDRL_PilotPassivesAttach(player)
    thread FDRL_SlipstreamMovement( player )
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
    if ( FDRL_HasAugment( player, "afterburner" ) || FDRL_IonLaserCoreActive( player ) )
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

