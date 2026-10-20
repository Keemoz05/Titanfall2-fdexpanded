untyped

global function FDRL_LifelinesInit
global function FDRL_LifelinesAttach
global function FDRL_LastStandDoomed
global function FDRL_ExecutionCompleted
global function FDRL_ExecutionStarted
global function FDRL_SalvageDrones
global function FDRL_SalvageDroneLifetime

void function FDRL_LifelinesInit()
{
    AddCallback_OnTitanDoomed( FDRL_LastStandDoomed )
    AddSoulDeathCallback( FDRL_LifelinesDeath )
}

void function FDRL_LifelinesAttach( entity titan, var run )
{
    if ( !IsValid( titan ) || !titan.IsTitan() || !IsValid( titan.GetTitanSoul() ) ) return
    string type = FDRL_TitanType( titan )
    if ( !( type in run.builds ) ) return
    entity soul = titan.GetTitanSoul()
    soul.s.fdrlLifetimeRun <- run
    soul.s.fdrlLifetimeType <- type
    soul.s.fdrlLastOrigin <- titan.GetOrigin()
    soul.s.fdrlLastTeam <- titan.GetTeam()
}

void function FDRL_LastStandDoomed( entity titan, var damageInfo )
{
    local data = FDRL_DamageBuild( titan )
    if ( data == null ) return
    local run = data.run
    string type = FDRL_TitanType( titan )
    local build = run.builds[type]
    entity soul = titan.GetTitanSoul()
    if ( !IsValid( soul ) || !build.augments.contains( "last_stand" ) || build.lastStandUsed ) return
    build.lastStandUsed = true
    soul.s.fdrlLastStandUsed <- true
    thread FDRL_LastStandRefill( titan, soul )
}

void function FDRL_LastStandRefill( entity enteredTitan, entity soul )
{
    soul.EndSignal( "OnDestroy" )
    soul.EndSignal( "OnTitanDeath" )
    // Native doom entry and its damage must finish before the shield refill.
    WaitFrame()
    entity titan = soul.GetTitan()
    if ( !IsValid( titan ) && IsValid( enteredTitan ) && enteredTitan.GetTitanSoul() == soul ) titan = enteredTitan
    if ( !IsValid( titan ) || !IsAlive( titan ) || !GetDoomedState( titan ) || FDRL_IsCleanup() ) return
    soul.SetShieldHealth( soul.GetShieldHealthMax() )
}

void function FDRL_LifelinesDeath( entity soul, var damageInfo )
{
    if ( !( "fdrlLifetimeRun" in soul.s ) ) return
    if ( FDRL_IsCleanup() || GetGameState() != eGameState.Playing || damageInfo == null || DamageInfo_GetDamageSourceIdentifier( damageInfo ) == eDamageSourceId.round_end ) return
    local run = soul.s.fdrlLifetimeRun
    local build = run.builds[soul.s.fdrlLifetimeType]
    build.lastStandUsed = false
    build.coreCharge = 0.0
    build.encoreReady = false
    if ( !run.titanless && build.augments.contains( "salvage_drones" ) )
        thread FDRL_SalvageDrones( expect vector( soul.s.fdrlLastOrigin ), expect int( soul.s.fdrlLastTeam ), { run = run, type = soul.s.fdrlLifetimeType, pilot = false } )
}

void function FDRL_SalvageDrones( vector origin, int team, var context = null )
{
    foreach ( vector offset in [ <100,0,100>, <31,95,100>, < -81,59,100>, < -81, -59,100>, <31, -95,100> ] )
    {
        entity drone = CreateRocketDrone( team, origin + offset, <0,0,0> )
        if ( context != null ) drone.s.fdrlDamageContext <- context
        drone.s.fdrlSalvageExpires <- Time() + 30.0
        DispatchSpawn( drone )
        thread FDRL_SalvageDroneLifetime( drone )
    }
}

void function FDRL_SalvageDroneLifetime( entity drone )
{
    drone.EndSignal( "OnDestroy" )
    OnThreadEnd( void function() : ( drone ) { if ( IsValid( drone ) ) drone.Destroy() } )
    while ( Time() < expect float( drone.s.fdrlSalvageExpires ) && !FDRL_IsCleanup() ) WaitFrame()
}

void function FDRL_ExecutionStarted( entity attacker )
{
    if ( !IsValid( attacker ) || !attacker.IsTitan() || !IsValid( attacker.GetTitanSoul() ) ) return
    entity soul = attacker.GetTitanSoul()
    soul.s.fdrlExecutionBattery <- GetSoulBatteryCount( soul )
    soul.s.fdrlExecutionBatteryApplied <- false
    soul.s.fdrlExecutionDone <- false
}

void function FDRL_ExecutionCompleted( entity attacker, vector origin )
{
    entity player = FDRL_TitanOwner( attacker )
    if ( !IsValidPlayer( player ) || FDRL_Titanless( player ) || FDRL_IsCleanup() ) return
    local run = FDRL_Run( player )
    entity soul = attacker.GetTitanSoul()
    if ( run == null || !IsValid( soul ) || !( "fdrlExecutionDone" in soul.s ) || soul.s.fdrlExecutionDone ) return
    soul.s.fdrlExecutionDone = true
    local build = run.builds[FDRL_TitanType( attacker )]
    if ( build.augments.contains( "battery_thief" ) && !soul.s.fdrlExecutionBatteryApplied )
        Rodeo_GiveExecutingTitanABattery( attacker )
    if ( build.augments.contains( "execution_cover" ) )
    {
        SmokescreenStruct smoke
        smoke.isElectric = true
        smoke.ownerTeam = attacker.GetTeam()
        smoke.attacker = attacker
        smoke.inflictor = attacker
        smoke.origin = origin
        smoke.angles = <0,attacker.GetAngles().y,0>
        smoke.damageInnerRadius = 320.0
        smoke.damageOuterRadius = 375.0
        smoke.dpsPilot = 45
        smoke.dpsTitan = 450
        smoke.damageDelay = 1.0
        smoke.fxOffsets = [ < -200,0,20>, <0,200,20>, <0,-200,20>, <0,0,148>, < -200,0,148> ]
        Smokescreen( smoke )
    }
}
