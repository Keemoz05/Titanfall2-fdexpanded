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
global function FDRL_CoreDamageScale
global function FDRL_CoreOverdriveBonus
global function FDRL_CoreAddTime
global function FDRL_CoreFlightBonus

// Overdrive: Core damage rises evenly over 10 seconds, up to +50%.
const float FDRL_OVERDRIVE_MAX = 0.5
const float FDRL_OVERDRIVE_RAMP = 10.0
// Extended Operation: matches the native Ion Aegis Laser Core kill rewards.
const float FDRL_EXTEND_TITAN = 2.5
const float FDRL_EXTEND_REAPER = 1.5
const float FDRL_EXTEND_OTHER = 0.5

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
    FDRL_LaserReflectionPrecache()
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
    AddCallback_OnPlayerKilled( FDRL_CoreKill )
    AddCallback_OnNPCKilled( FDRL_CoreKill )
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
    soul.s.fdrlCoreEncore <- encore
    // Base scale only. Overdrive's ramp is added live by FDRL_CoreDamageScale.
    soul.s.fdrlCoreDamageScale <- encore && !duration ? 0.5 : 1.0
    soul.s.fdrlCoreOverdrive <- duration && build.augments.contains( "overdrive" )
    // No ramp until the Core actually starts firing.
    if ( "fdrlCoreRampStart" in soul.s ) delete soul.s.fdrlCoreRampStart
    if ( "fdrlCoreRampStop" in soul.s ) delete soul.s.fdrlCoreRampStop
    soul.s.fdrlCoreLength <- 0.0
    soul.s.fdrlCoreAdded <- 0.0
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
    // Freeze Overdrive so late rockets and clusters keep the final ramp value.
    if ( "fdrlCoreRampStart" in soul.s ) soul.s.fdrlCoreRampStop <- Time()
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
    if ( titan.IsPlayer() && FDRL_TitanType(titan)=="northstar" ) thread FDRL_FlightCoreSelect(titan)
    bool duration = FDRL_DurationCore( titan )
    entity weapon = titan.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    float seconds = duration ? ( weapon.IsSustainedDischargeWeapon() ? weapon.GetSustainedDischargeDuration() : weapon.GetCoreDuration() ) : 3.0
    soul.s.fdrlCoreNaturalEnd <- Time() + seconds
    soul.s.fdrlCoreRampStart <- Time()
    if ( "fdrlCoreRampStop" in soul.s ) delete soul.s.fdrlCoreRampStop
    soul.s.fdrlCoreLength <- duration ? seconds : 0.0
    soul.s.fdrlCoreAdded <- 0.0
    local build = FDRL_CoreBuild( titan )
    if ( build != null && build.augments.contains( "core_guard" ) ) soul.s.fdrlCoreGuardUntil <- Time() + seconds
    if ( !duration ) FDRL_Aftershock( titan )
}

void function FDRL_FlightCoreSelect(entity titan)
{
    titan.EndSignal("OnDeath")
    titan.EndSignal("OnDestroy")
    titan.EndSignal("CoreEnd")
    // Native liftoff holsters weapons for one second. Select on both sides
    // afterwards so prediction cannot restore the Railgun over Core rockets.
    wait 1.1
    while(IsAlive(titan) && titan.IsTitan() && IsTitanCoreFiring(titan) &&
        HasWeapon(titan,"mp_titanweapon_flightcore_rockets"))
    {
        entity active=titan.GetActiveWeapon()
        if(!IsValid(active) || active.GetWeaponClassName()!="mp_titanweapon_flightcore_rockets")
        {
            titan.SetActiveWeaponByName("mp_titanweapon_flightcore_rockets")
            ServerToClientStringCommand(titan,"fd_rl_select_gun mp_titanweapon_flightcore_rockets")
        }
        wait 0.1
    }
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
    bool legionCore = source == eDamageSourceId.mp_titanweapon_predator_cannon && "fdrlCoreActive" in soul.s && expect bool( soul.s.fdrlCoreActive ) && FDRL_TitanType( attacker ) == "legion"
    if ( legionCore ) coreDamage = true
    if ( !coreDamage ) return
    float scale = FDRL_CoreDamageScale( soul )
    // Ramping Smart Core multiplies Predator damage by 1 + ramp in the Evolution
    // callback. Overdrive adds to that ramp instead of multiplying it (max 2.5x).
    if ( legionCore && FDRL_EvolutionHas( attacker, "smart_ramp" ) && TitanCoreInUse( attacker ) && "fdEvoFiring" in soul.s )
    {
        float ramp = min( 5.0, FDRL_Number( soul.s.fdEvoFiring ) ) / 5.0
        float overdrive = FDRL_CoreOverdriveBonus( soul )
        scale = FDRL_Number( soul.s.fdrlCoreDamageScale ) * ( 1.0 + ramp + overdrive ) / ( 1.0 + ramp )
    }
    DamageInfo_ScaleDamage( damageInfo, scale )
}

float function FDRL_CoreOverdriveBonus( entity soul )
{
    if ( !IsValid( soul ) || !( "fdrlCoreOverdrive" in soul.s ) || !expect bool( soul.s.fdrlCoreOverdrive ) || !( "fdrlCoreRampStart" in soul.s ) ) return 0.0
    float start = FDRL_Number( soul.s.fdrlCoreRampStart )
    float stop = "fdrlCoreRampStop" in soul.s ? FDRL_Number( soul.s.fdrlCoreRampStop ) : Time()
    return clamp( ( stop - start ) / FDRL_OVERDRIVE_RAMP * FDRL_OVERDRIVE_MAX, 0.0, FDRL_OVERDRIVE_MAX )
}

// Current Core damage scale: Encore base times the live Overdrive ramp.
float function FDRL_CoreDamageScale( entity soul )
{
    if ( !IsValid( soul ) || !( "fdrlCoreDamageScale" in soul.s ) ) return 1.0
    return FDRL_Number( soul.s.fdrlCoreDamageScale ) * ( 1.0 + FDRL_CoreOverdriveBonus( soul ) )
}

void function FDRL_CoreKill( entity victim, entity attacker, var damageInfo )
{
    if ( !IsValid( victim ) || !IsValid( attacker ) || victim == attacker || !attacker.IsTitan() || FDRL_IsCleanup() ) return
    if ( !IsEnemyTeam( victim.GetTeam(), attacker.GetTeam() ) ) return
    entity soul = attacker.GetTitanSoul()
    if ( !IsValid( soul ) || !( "fdrlCoreActive" in soul.s ) || !expect bool( soul.s.fdrlCoreActive ) || !( "fdrlCoreStarted" in soul.s ) || !expect bool( soul.s.fdrlCoreStarted ) ) return
    if ( !FDRL_DurationCore( attacker ) || !( "fdrlCoreLength" in soul.s ) ) return
    local build = FDRL_CoreBuild( attacker )
    if ( build == null || !build.augments.contains( "extended_operation" ) ) return
    float bonus = victim.IsTitan() ? FDRL_EXTEND_TITAN : IsSuperSpectre( victim ) ? FDRL_EXTEND_REAPER : FDRL_EXTEND_OTHER
    // Kills can add at most the Core's starting length (stored charge included).
    float room = FDRL_Number( soul.s.fdrlCoreLength ) - FDRL_Number( soul.s.fdrlCoreAdded )
    bonus = min( bonus, room )
    if ( bonus < 0.05 ) return
    soul.s.fdrlCoreAdded <- FDRL_Number( soul.s.fdrlCoreAdded ) + bonus
    FDRL_CoreAddTime( attacker, bonus )
}

// Adds time to an active Core. Native Ion Aegis kills also use this, so both
// rewards stack and share one timer, Core bar and beam length.
void function FDRL_CoreAddTime( entity titan, float seconds )
{
    if ( !IsValid( titan ) || !titan.IsTitan() || seconds <= 0.0 ) return
    entity soul = titan.GetTitanSoul()
    if ( !IsValid( soul ) || !( "fdrlCoreActive" in soul.s ) || !expect bool( soul.s.fdrlCoreActive ) ) return
    entity weapon = titan.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    if ( !IsValid( weapon ) ) return
    float now = Time()
    float remaining = max( 0.0, soul.GetCoreChargeExpireTime() - now ) + seconds
    float expiry = now + remaining
    bool sustained = weapon.IsSustainedDischargeWeapon()
    float full = sustained ? weapon.GetSustainedDischargeDuration() : FDRL_Number( soul.s.fdrlCoreLength )
    if ( full <= 0.0 ) full = remaining
    soul.SetCoreChargeExpireTime( expiry )
    // Sustained Cores (Laser, Flight, Barrage) end when this fraction reaches zero.
    soul.SetTitanSoulNetFloat( "coreExpireFrac", clamp( remaining / full, 0.0, 1.0 ) )
    soul.SetTitanSoulNetFloatOverTime( "coreExpireFrac", 0.0, remaining )
    if ( "fdrlCoreNaturalEnd" in soul.s ) soul.s.fdrlCoreNaturalEnd <- max( FDRL_Number( soul.s.fdrlCoreNaturalEnd ), expiry )
    if ( "fdrlCoreGuardUntil" in soul.s && FDRL_Number( soul.s.fdrlCoreGuardUntil ) > now ) soul.s.fdrlCoreGuardUntil <- max( FDRL_Number( soul.s.fdrlCoreGuardUntil ), expiry )
    if ( "fdrlSmartCoreDuration" in soul.s ) soul.s.fdrlSmartCoreDuration <- max( FDRL_Number( soul.s.fdrlSmartCoreDuration ), remaining )
    if ( sustained && !( "fdrlCoreSyncSerial" in soul.s && soul.s.fdrlCoreSyncSerial == soul.s.fdrlCoreSerial ) )
    {
        soul.s.fdrlCoreSyncSerial <- soul.s.fdrlCoreSerial
        thread FDRL_CoreDischargeSync( titan, weapon, expect int( soul.s.fdrlCoreSerial ) )
    }
}

// Keeps the weapon's discharge in step with the extended Core bar. Ion's native
// passive thread forces the same value, so the two never disagree.
void function FDRL_CoreDischargeSync( entity titan, entity weapon, int serial )
{
    titan.EndSignal( "OnDestroy" )
    titan.EndSignal( "OnDeath" )
    titan.EndSignal( "CoreEnd" )
    weapon.EndSignal( "OnDestroy" )
    entity soul = titan.GetTitanSoul()
    while ( IsValid( soul ) && IsValid( weapon ) && soul.s.fdrlCoreSerial == serial && expect bool( soul.s.fdrlCoreActive ) )
    {
        float fraction = soul.GetTitanSoulNetFloat( "coreExpireFrac" )
        if ( fraction <= 0.01 ) break
        weapon.SetSustainedDischargeFractionForced( fraction )
        WaitFrame()
    }
}

// Extra hover time for Flight Core from Extended Operation kills.
float function FDRL_CoreFlightBonus( entity titan )
{
    if ( !IsValid( titan ) || !titan.IsTitan() ) return 0.0
    entity soul = titan.GetTitanSoul()
    entity weapon = titan.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    if ( !IsValid( soul ) || !IsValid( weapon ) || weapon.GetWeaponClassName() != "mp_titancore_flight_core" ) return 0.0
    if ( !( "fdrlCoreActive" in soul.s ) || !expect bool( soul.s.fdrlCoreActive ) || !( "fdrlCoreAdded" in soul.s ) ) return 0.0
    return FDRL_Number( soul.s.fdrlCoreAdded )
}

