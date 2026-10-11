untyped

global function FDRL_Titanless
global function FDRL_TitanlessApply
global function FDRL_TitanlessWeapon
global function FDRL_TitanOwner
global function FDRL_BeforeTitanDamage
global function FDRL_AfterTitanShield
global function FDRL_AbilityCommand
global function FDRL_AugmentInit
global function FDRL_AugmentTest
global function FDRL_AssignAbilityKey
global function FDRL_ValidAbilityKeys
global function FDRL_AbilityKey
global function FDRL_DamageBuild

void function FDRL_AugmentInit()
{
    AddClientCommandCallback( "fd_ability", FDRL_AbilityCommand )
    AddSoulDeathCallback( FDRL_MonarchSoulDied )
    AddCallback_OnTitanDoomed( FDRL_ThrustersDoomed )
}

bool function FDRL_AddedActive( var id )
{
    return id == "ion_flight" || id == "legion_wall" || id == "energy_siphon" || id == "heat_shield" || id == "vortex_shield" || id == "tether_trap" || id == "phase_dash" || id == "arc_wave" || id == "fire_wall" || id == "laser_shot" || id == "cluster_missile" || id == "tripwire"
}

void function FDRL_AssignAbilityKey( var build, var id )
{
    if ( !FDRL_AddedActive( id ) || id in build.abilityKeys ) return
    array used
    foreach ( key, slot in build.abilityKeys ) used.append( slot )
    for ( int slot = 1; slot <= 18; slot++ )
        if ( !used.contains( slot ) ) { build.abilityKeys[id] <- slot; return }
}

bool function FDRL_ValidAbilityKeys( var build )
{
    if ( typeof build.abilityKeys != "table" ) return false
    array used
    foreach ( id, slot in build.abilityKeys )
    {
        if ( !FDRL_AddedActive( id ) || !build.augments.contains( id ) || typeof slot != "int" || slot < 1 || slot > 18 || used.contains( slot ) ) return false
        used.append( slot )
    }
    foreach ( id in build.augments )
        if ( FDRL_AddedActive( id ) && !( id in build.abilityKeys ) ) return false
    return true
}

int function FDRL_AbilityKey( entity player, string id )
{
    local run = FDRL_Run( player )
    if ( run == null ) return 0
    local keys = run.builds[FDRL_Type( player )].abilityKeys
    return id in keys ? expect int( keys[id] ) : 0
}

bool function FDRL_ThrustersTrigger( var state, bool owned )
{
    if ( !owned || "fdrlThrustersTriggered" in state ) return false
    state.fdrlThrustersTriggered <- true
    return true
}

void function FDRL_ThrustersDoomed( entity titan, var damageInfo )
{
    local data = FDRL_DamageBuild( titan )
    entity soul = titan.GetTitanSoul()
    if ( data == null || !IsValid( soul ) || !FDRL_ThrustersTrigger( soul.s, expect bool( data.build.augments.contains( "emergency_thrusters" ) ) ) ) return
    StatusEffect_AddTimed( soul, eStatusEffect.speed_boost, 0.5, 3.0, 0.0 )
    thread FDRL_ThrustersReset( titan, soul )
}

void function FDRL_ThrustersReset( entity titan, entity soul )
{
    soul.EndSignal( "OnDestroy" )
    soul.EndSignal( "OnTitanDeath" )
    // The native doom callback runs before SetDoomed. Follow the soul across embark,
    // and only rearm after an actual later undoom transition.
    while ( true )
    {
        WaitFrame()
        entity owner = soul.GetTitan()
        if ( IsValid( owner ) && IsAlive( owner ) && owner.IsTitan() && !GetDoomedState( owner ) )
        {
            if ( "fdrlThrustersTriggered" in soul.s ) delete soul.s.fdrlThrustersTriggered
            return
        }
    }
}

entity function FDRL_TitanOwner( entity titan )
{
    if ( !IsValid( titan ) || !titan.IsTitan() ) return null
    if ( titan.IsPlayer() ) return titan
    entity owner = GetPetTitanOwner( titan )
    return IsValidPlayer( owner ) ? owner : null
}

bool function FDRL_Titanless( entity player )
{
    if ( GAMETYPE != "fd" || !IsValidPlayer( player ) ) return false
    local run = FDRL_Run( player )
    return run != null && expect bool( run.titanless )
}

bool function FDRL_AbilityCommand( entity player, array<string> args )
{
    if ( !IsValidPlayer( player ) || !IsAlive( player ) || FDRL_Run( player ) == null || args.len() < 1 || args.len() > 2 ) return true
    int slot = 0
    try { slot = args[0].tointeger() } catch ( ex ) { return true }
    if ( slot < 1 || slot > 18 ) return true
    bool release = args.len() == 2 && args[1] == "up"
    if ( !player.IsTitan() ) { FDRL_PilotPower( player, slot, release ); return true }
    if ( FDRL_Titanless( player ) ) return true
    if ( !release && FDRL_CoreControlsWeapons( player ) ) return true
    local build = FDRL_Run( player ).builds[FDRL_Type( player )]
    foreach ( id, assigned in build.abilityKeys )
        if ( assigned == slot && build.augments.contains( id ) )
        {
            if ( !release && id == "ion_flight" ) FDPowers_FlightCommand( player, [] )
            if ( !release && id == "legion_wall" ) FDPowers_WallCommand( player, [] )
            if ( id != "ion_flight" && id != "legion_wall" ) FDRL_ExpansionPower( player, expect string( id ), release )
        }
    return true
}

void function FDRL_TitanlessApply( entity player )
{
    if ( !FDRL_Titanless( player ) || !IsAlive( player ) ) return
    PlayerEarnMeter_SetMode( player, eEarnMeterMode.DISABLED )
    PlayerEarnMeter_SetOwnedFrac( player, 0.0 )
    ClearTitanAvailable( player )
    if ( player.IsTitan() )
    {
        entity soul = player.GetTitanSoul()
        if ( IsValid( soul ) && !soul.IsEjecting() && !player.ContextAction_IsActive() && !IsPlayerDisembarking( player ) ) thread TitanEjectPlayer( player, true )
        return
    }
    entity pet = player.GetPetTitan()
    if ( IsValid( pet ) && IsAlive( pet ) ) pet.Die( svGlobal.worldspawn, svGlobal.worldspawn, { scriptType = DF_SKIP_DAMAGE_PROT | DF_SKIPS_DOOMED_STATE | DF_GIB, damageSourceId = eDamageSourceId.damagedef_suicide } )
    foreach ( entity weapon in player.GetMainWeapons() ) FDRL_TitanlessWeapon( weapon, difficultyLevel >= eFDDifficultyLevel.HARD )
}

void function FDRL_TitanlessWeapon( entity weapon, bool infiniteReserves )
{
        array<string> mods = weapon.GetMods()
        bool changed = false
        foreach ( string mod in GetWeaponBurnMods( weapon.GetWeaponClassName() ) )
            if ( !mods.contains( mod ) ) { mods.append( mod ); changed = true }
        if ( changed )
        {
            // Native Amped Weapons removes the conflicting silencer FX mod.
            mods.fastremovebyvalue( "silencer" )
            weapon.SetMods( mods )
            weapon.SetScriptFlags0( weapon.GetScriptFlags0() | WEAPONFLAG_AMPED )
        }
        if ( infiniteReserves )
        {
            int reserve = weapon.GetWeaponSettingInt( eWeaponVar.ammo_stockpile_max )
            if ( reserve > 0 && weapon.GetWeaponPrimaryAmmoCount() < reserve ) weapon.SetWeaponPrimaryAmmoCount( reserve )
        }
}

function FDRL_DamageBuild( entity titan )
{
    entity player = FDRL_TitanOwner( titan )
    if ( !IsValid( player ) || FDRL_IsCleanup() || FDRL_Run( player ) == null || FDRL_Titanless( player ) ) return null
    string type = FDRL_TitanType( titan )
    local run = FDRL_Run( player )
    if ( !( type in run.builds ) ) return null
    return { run = run, build = run.builds[type] }
}

bool function FDRL_GateBreak( var state, int before, int after, float now )
{
    if ( !( "fdrlGateArmed" in state ) || !state.fdrlGateArmed || before <= 0 || after > 0 ) return false
    state.fdrlGateArmed = false
    state.fdrlGateUntil <- now + 3.0
    return true
}

void function FDRL_BeforeTitanDamage( entity titan, var damageInfo )
{
    local data = FDRL_DamageBuild( titan )
    if ( data == null || !data.build.augments.contains( "shield_gate" ) ) return
    if ( DamageInfo_GetCustomDamageType( damageInfo ) & ( DF_SKIP_DAMAGE_PROT | DF_SKIPS_DOOMED_STATE | DF_DOOMED_HEALTH_LOSS ) ) return
    entity soul = titan.GetTitanSoul()
    if ( !IsValid( soul ) ) return
    if ( soul.GetShieldHealthMax() > 0 && soul.GetShieldHealth() >= soul.GetShieldHealthMax() ) soul.s.fdrlGateArmed <- true
    if ( !( "fdrlGateUntil" in soul.s ) ) soul.s.fdrlGateUntil <- 0.0
    soul.s.fdrlGateActiveHit <- soul.s.fdrlGateUntil > Time()
    soul.s.fdrlShieldBeforeHit <- soul.GetShieldHealth()
    if ( soul.s.fdrlGateActiveHit && !DamageInfo_GetForceKill( damageInfo ) && !IsInstantDeath( damageInfo ) ) DamageInfo_SetDamage( damageInfo, DamageInfo_GetDamage( damageInfo ) * 0.2 )
}

void function FDRL_AfterTitanShield( entity titan, var damageInfo )
{
    local data = FDRL_DamageBuild( titan )
    if ( data == null || DamageInfo_GetForceKill( damageInfo ) || IsInstantDeath( damageInfo ) ) return
    int flags = DamageInfo_GetCustomDamageType( damageInfo )
    if ( flags & ( DF_SKIP_DAMAGE_PROT | DF_SKIPS_DOOMED_STATE | DF_DOOMED_HEALTH_LOSS ) ) return
    entity soul = titan.GetTitanSoul()
    if ( !IsValid( soul ) ) return
    if ( data.build.augments.contains( "shield_gate" ) && "fdrlShieldBeforeHit" in soul.s && FDRL_GateBreak( soul.s, expect int( soul.s.fdrlShieldBeforeHit ), soul.GetShieldHealth(), Time() ) )
    {
        if ( !soul.s.fdrlGateActiveHit ) DamageInfo_SetDamage( damageInfo, DamageInfo_GetDamage( damageInfo ) * 0.2 )
        entity owner = FDRL_TitanOwner( titan )
        if ( IsValidPlayer( owner ) && owner.IsTitan() && owner.GetTitanSoul() == soul ) ServerToClientStringCommand( owner, "fd_rl_gate 3" )
    }
}

void function FDRL_AugmentTest()
{
    table gate = { fdrlGateArmed = true }
    FDRL_AugmentCheck( !FDRL_GateBreak( gate, 100, 50, 10.0 ), "Partial shield loss does not trigger Gate" )
    FDRL_AugmentCheck( FDRL_GateBreak( gate, 50, 0, 10.0 ) && gate.fdrlGateUntil == 13.0, "Gate activates for three seconds on break" )
    FDRL_AugmentCheck( !FDRL_GateBreak( gate, 50, 0, 20.0 ), "Partial shield recharge cannot rearm Gate" )
    gate.fdrlGateArmed = true
    FDRL_AugmentCheck( FDRL_GateBreak( gate, 100, 0, 20.0 ), "Full shield recharge rearms Gate" )
    table thrusters = {}
    FDRL_AugmentCheck( !FDRL_ThrustersTrigger( thrusters, false ) && FDRL_ThrustersTrigger( thrusters, true ) && !FDRL_ThrustersTrigger( thrusters, true ), "Thrusters requires ownership and triggers once per transition" )
    print( "[FDAUG-VERIFY] PASS Gate break/rearm; Thrusters deduplication" )
}

void function FDRL_AugmentCheck( var condition, string message )
{
    if ( !condition ) throw message
}
