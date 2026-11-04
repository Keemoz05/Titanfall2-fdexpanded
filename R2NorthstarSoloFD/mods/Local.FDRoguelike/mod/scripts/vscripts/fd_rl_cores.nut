untyped

global function FDRL_CoreInit
global function FDRL_CoreAttach
global function FDRL_CoreCap
global function FDRL_CoreStore
global function FDRL_CoreActivate
global function FDRL_CoreEnd
global function FDRL_CoreMinimum
global function FDRL_CoreStarted
global function FDRL_CoreControlsWeapons
global function FDRL_IonLaserCoreActive
global function FDRL_CoreGainRate
global function FDRL_DurationCore

bool function FDRL_IonLaserCoreActive( entity titan )
{
    if ( GAMETYPE != "fd" || !IsValidPlayer( titan ) || !IsAlive( titan ) || !titan.IsTitan() || FDRL_TitanType( titan ) != "ion" ) return false
    entity core = titan.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    return IsValid( core ) && core.GetWeaponClassName() == "mp_titancore_laser_cannon" && FDRL_CoreControlsWeapons( titan )
}

bool function FDRL_CoreControlsWeapons( entity titan )
{
    if ( !IsValid( titan ) || !titan.IsTitan() ) return false
    entity soul = titan.GetTitanSoul()
    if ( !IsValid( soul ) ) return false
    return "fdrlBarrageActive" in titan.s || IsTitanCoreFiring( titan ) || ( "fdrlCoreActive" in soul.s && expect bool( soul.s.fdrlCoreActive ) )
}

void function FDRL_CoreInit()
{
    RegisterWeaponDamageSources( { fdrl_core_aftershock = "Core Aftershock" } )
    PrecacheParticleSystem( $"P_arcwave_exp" )
    AddDamageCallback( "player", FDRL_CoreDamage )
    AddDamageCallback( "npc_titan", FDRL_CoreDamage )
    AddDamageCallback( "npc_soldier", FDRL_CoreDamage )
    AddDamageCallback( "npc_spectre", FDRL_CoreDamage )
    AddDamageCallback( "npc_stalker", FDRL_CoreDamage )
    AddDamageCallback( "npc_super_spectre", FDRL_CoreDamage )
    AddDamageCallback( "npc_drone", FDRL_CoreDamage )
    AddDamageCallback( "npc_frag_drone", FDRL_CoreDamage )
    AddDamageCallback( "npc_turret_sentry", FDRL_CoreDamage )
    AddDamageCallback( "npc_turret_mega", FDRL_CoreDamage )
}

bool function FDRL_DurationCore( entity titan )
{
    if ( !IsValid( titan ) || !titan.IsTitan() ) return false
    entity weapon = titan.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    if ( !IsValid( weapon ) ) return false
    return [ "mp_titancore_laser_cannon", "mp_titancore_flight_core", "mp_titancore_shift_core", "mp_titancore_siege_mode", "mp_titancore_barrage_core" ].contains( weapon.GetWeaponClassName() )
}

function FDRL_CoreBuild( entity titan )
{
    local data = FDRL_DamageBuild( titan )
    return data == null ? null : data.build
}

float function FDRL_CoreCap( entity titan )
{
    local build = FDRL_CoreBuild( titan )
    if ( build == null ) return 1.0
    if ( FDRL_CategoryStep( build, "Core" ) == 4 ) return 4.0
    return FDRL_CategoryStep( build, "Core" ) >= 2 ? 2.0 : 1.0
}

float function FDRL_CoreMinimum( entity titan )
{
    local build = FDRL_CoreBuild( titan )
    if ( build != null && build.encoreReady ) return 0.0
    return 1.0
}

void function FDRL_CoreAttach( entity titan )
{
    local build = FDRL_CoreBuild( titan )
    entity soul = titan.GetTitanSoul()
    if ( build == null || !IsValid( soul ) ) return
    if ( !( "fdrlCoreBuild" in soul.s ) )
    {
        soul.s.fdrlCoreBuild <- build
        float stored = typeof build.coreCharge == "int" ? float( expect int( build.coreCharge ) ) : expect float( build.coreCharge )
        SoulTitanCore_SetNextAvailableTime( soul, max( stored, soul.GetNextCoreChargeAvailable() ) )
    }
    if ( titan.IsPlayer() )
    {
        float minimum = FDRL_CoreMinimum( titan )
        if ( !( "fdrlCoreClient" in soul.s ) || soul.s.fdrlCoreClient != titan || soul.s.fdrlCoreMinimum != minimum )
        {
            soul.s.fdrlCoreClient <- titan
            soul.s.fdrlCoreMinimum <- minimum
            ServerToClientStringCommand( titan, "fd_rl_core_min " + ( minimum == 0.0 ? "0" : minimum == 0.5 ? "0.5" : "1" ) )
        }
    }
}

void function FDRL_CoreStore( entity soul, float charge )
{
    if ( !FDRL_IsCleanup() && "fdrlCoreBuild" in soul.s ) soul.s.fdrlCoreBuild.coreCharge = charge
}

void function FDRL_CoreScaleMods( entity weapon, float multiplier )
{
    array<string> mods
    foreach ( string mod in weapon.GetMods() ) if ( mod.find( "fdrl_duration_" ) != 0 ) mods.append( mod )
    if ( fabs( multiplier - 1.0 ) > 0.0001 )
    {
        // Binary logarithmic modifiers keep the actual native weapon/core timers
        // proportional within 0.01%, without replacing native core scripts.
        int bits = int( floor( log( max( 0.25, multiplier ) * 4.0 ) / log( 2.0 ) * 4096.0 + 0.5 ) )
        mods.append( "fdrl_duration_half" )
        for ( int bit = 0; bit < 15; bit++ ) if ( bits & ( 1 << bit ) ) mods.append( "fdrl_duration_" + bit )
    }
    weapon.SetMods( mods )
}

float function FDRL_CoreActivate( entity titan, float charge )
{
    FDRL_EvolutionCoreReset(titan)
    local build = FDRL_CoreBuild( titan )
    if ( build == null ) return 0.0
    FDRL_EvolutionLegionCoreStart(titan)
    entity soul = titan.GetTitanSoul()
    entity weapon = titan.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    FDRL_StopCarriers( titan )
    if ( titan.IsPlayer() ) ServerToClientStringCommand( titan, "fd_rl_animation_stop" )
    soul.s.fdrlCoreSerial <- ( "fdrlCoreSerial" in soul.s ? expect int( soul.s.fdrlCoreSerial ) : 0 ) + 1
    bool duration = FDRL_DurationCore( titan )
    bool encore = expect bool( build.encoreReady )
    float spent = duration ? charge : 1.0
    float multiplier = duration ? spent : 1.0
    if ( encore )
    {
        spent = 0.0
        multiplier = 0.5
        soul.s.fdrlEncoreReady <- false
        build.encoreReady = false
    }
    if ( duration && build.augments.contains( "extended_operation" ) ) multiplier *= 1.5
    soul.s.fdrlCoreEncore <- encore
    soul.s.fdrlCoreDamageScale <- ( build.augments.contains( "overdrive" ) ? 1.5 : 1.0 ) * ( encore && !duration ? 0.5 : 1.0 )
    soul.s.fdrlCoreActive <- true
    soul.s.fdrlCoreStarted <- false
    if ( duration ) FDRL_CoreScaleMods( weapon, multiplier )
    float remaining = max( 0.0, charge - spent )
    soul.s.fdrlCoreRemainder <- remaining
    if ( titan.IsPlayer() ) ServerToClientStringCommand( titan, "fd_rl_core_min " + FDRL_CoreMinimum( titan ) )
    return remaining
}

void function FDRL_CoreEnd( entity titan )
{
    local build = FDRL_CoreBuild( titan )
    if ( build == null || !IsValid( titan.GetTitanSoul() ) ) return
    entity soul = titan.GetTitanSoul()
    if ( !( "fdrlCoreActive" in soul.s ) || !soul.s.fdrlCoreActive ) return
    soul.s.fdrlCoreActive = false
    FDRL_EvolutionCoreReset(titan)
    bool natural = "fdrlCoreNaturalEnd" in soul.s && Time() + 0.05 >= soul.s.fdrlCoreNaturalEnd && IsAlive( titan ) && !titan.ContextAction_IsActive() && titan.GetParent() == null
    if ( FDRL_DurationCore( titan ) && soul.s.fdrlCoreStarted && natural ) FDRL_Aftershock( titan )
    if ( FDRL_DurationCore( titan ) ) soul.s.fdrlCoreGuardUntil <- 0.0
    entity weapon = titan.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    if ( IsValid( weapon ) && FDRL_DurationCore( titan ) ) FDRL_CoreScaleMods( weapon, 1.0 )
    SoulTitanCore_SetNextAvailableTime( soul, max( soul.GetNextCoreChargeAvailable(), expect float( soul.s.fdrlCoreRemainder ) ) )
    if ( build.augments.contains( "encore" ) && soul.s.fdrlCoreStarted && !soul.s.fdrlCoreEncore )
    {
        soul.s.fdrlEncoreReady <- true
        build.encoreReady = true
        // Readiness is separate from real charge, so Encore cannot displace earned
        // charge or increase the storage cap with a temporary meter refill.
        if ( titan.IsPlayer() ) ServerToClientStringCommand( titan, "fd_rl_core_min 0" )
    }
}

void function FDRL_CoreStarted( entity titan )
{
    entity soul = titan.GetTitanSoul()
    if ( !IsValid( soul ) || !( "fdrlCoreActive" in soul.s ) || soul.s.fdrlCoreStarted ) return
    soul.s.fdrlCoreStarted = true
    bool duration = FDRL_DurationCore( titan )
    entity weapon = titan.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    float seconds = duration ? ( weapon.IsSustainedDischargeWeapon() ? weapon.GetSustainedDischargeDuration() : weapon.GetCoreDuration() ) : 3.0
    soul.s.fdrlCoreNaturalEnd <- Time() + seconds
    local build = FDRL_CoreBuild( titan )
    if ( build != null && build.augments.contains( "core_guard" ) ) soul.s.fdrlCoreGuardUntil <- Time() + seconds
    if ( !duration ) FDRL_Aftershock( titan )
}

float function FDRL_CoreGainRate( entity titan )
{
    entity player = FDRL_TitanOwner( titan )
    float rate = IsValidPlayer( player ) ? FDRL_CoreRate( player ) : 1.0
    local build = FDRL_CoreBuild( titan )
    return rate * ( build != null && build.augments.contains( "core_conduit" ) ? 1.5 : 1.0 )
}

void function FDRL_Aftershock( entity titan )
{
    local build = FDRL_CoreBuild( titan )
    entity soul = titan.GetTitanSoul()
    if ( build == null || !build.augments.contains( "core_aftershock" ) || !IsValid( soul ) || !IsAlive( titan ) || FDRL_IsCleanup() ) return
    if ( "fdrlAftershockSerial" in soul.s && soul.s.fdrlAftershockSerial == soul.s.fdrlCoreSerial ) return
    soul.s.fdrlAftershockSerial <- soul.s.fdrlCoreSerial
    float multiplier = soul.s.fdrlCoreEncore ? 0.5 : 1.0
    vector origin = titan.GetWorldSpaceCenter()
    PlayFX( $"P_arcwave_exp", titan.GetOrigin() )
    entity source = CreateEntity( "info_target" )
    FDRL_CaptureDamageSource( source, titan )
    DispatchSpawn( source )
    array<entity> targets = GetNPCArray()
    targets.extend( GetPlayerArray() )
    foreach ( entity target in targets )
    {
        if ( !IsAlive( target ) || target.GetTeam() == titan.GetTeam() || DistanceSqr( origin, target.GetWorldSpaceCenter() ) > 400.0 * 400.0 ) continue
        TraceResults obstruction = TraceLine( origin, target.GetWorldSpaceCenter(), [ titan, target ], TRACE_MASK_NPCWORLDSTATIC, TRACE_COLLISION_GROUP_NONE )
        if ( obstruction.fraction < 1.0 ) continue
        target.TakeDamage( ( target.IsTitan() ? 500.0 : 50.0 ) * multiplier, titan, source,
            { origin = target.GetWorldSpaceCenter(), force = <0,0,0>, scriptType = DF_ELECTRICAL | DF_STOPS_TITAN_REGEN, damageSourceId = eDamageSourceId["fdrl_core_aftershock"] } )
        if ( !IsValid( target ) || !IsAlive( target ) ) continue
        // Native Arc Wave puts Titan movement effects on the soul, which survives
        // embark/disembark. Pilot and other NPC effects belong to their body.
        entity slowTarget=target.GetTitanSoul()
        if(!IsValid(slowTarget)) slowTarget=target
        if ( "fdrlAftershockSlow" in slowTarget.s ) StatusEffect_Stop( slowTarget, expect int( slowTarget.s.fdrlAftershockSlow ) )
        if ( "fdrlAftershockDodgeSlow" in slowTarget.s ) StatusEffect_Stop( slowTarget, expect int( slowTarget.s.fdrlAftershockDodgeSlow ) )
        slowTarget.s.fdrlAftershockSlow <- StatusEffect_AddTimed( slowTarget, eStatusEffect.move_slow, 0.5, 2.0, 1.0 )
        slowTarget.s.fdrlAftershockDodgeSlow <- StatusEffect_AddTimed( slowTarget, eStatusEffect.dodge_speed_slow, 0.5, 2.0, 1.0 )
    }
    source.Destroy()
}

void function FDRL_CoreDamage( entity victim, var damageInfo )
{
    entity attacker = DamageInfo_GetAttacker( damageInfo )
    if ( !IsValid( attacker ) || !attacker.IsTitan() || !IsValid( attacker.GetTitanSoul() ) ) return
    entity soul = attacker.GetTitanSoul()
    if ( !( "fdrlCoreDamageScale" in soul.s ) ) return
    int source = DamageInfo_GetDamageSourceIdentifier( damageInfo )
    bool coreDamage = [ eDamageSourceId.mp_titancore_laser_cannon, eDamageSourceId.mp_titancore_flame_wave, eDamageSourceId.mp_titancore_salvo_core, eDamageSourceId.mp_titanweapon_flightcore_rockets, eDamageSourceId.mp_titancore_storm_core, eDamageSourceId.mp_titancore_storm_core_smoke, eDamageSourceId.mp_titanweapon_barrage_core_launcher ].contains( source )
    if ( source == eDamageSourceId.melee_titan_sword && "fdrlCoreActive" in soul.s && soul.s.fdrlCoreActive ) coreDamage = true
    if ( source == eDamageSourceId.mp_titanweapon_predator_cannon && "fdrlCoreActive" in soul.s && soul.s.fdrlCoreActive && FDRL_TitanType( attacker ) == "legion" ) coreDamage = true
    if ( coreDamage ) DamageInfo_ScaleDamage( damageInfo, expect float( soul.s.fdrlCoreDamageScale ) )
}

