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
global function FDRL_AttachLifetime

void function FDRL_AugmentInit()
{
    AddClientCommandCallback( "fd_ability", FDRL_AbilityCommand )
    AddSoulDeathCallback( FDRL_MonarchSoulDied )
    AddSoulDeathCallback( FDRL_AugmentSoulDied )
    AddCallback_OnTitanDoomed( FDRL_ThrustersDoomed )
}

bool function FDRL_AddedActive( var id )
{
    return id == "ion_flight" || id == "legion_wall"
}

void function FDRL_AssignAbilityKey( var build, var id )
{
    if ( !FDRL_AddedActive( id ) || id in build.abilityKeys ) return
    array used
    foreach ( key, slot in build.abilityKeys ) used.append( slot )
    for ( int slot = 1; slot <= 9; slot++ )
        if ( !used.contains( slot ) ) { build.abilityKeys[id] <- slot; return }
}

bool function FDRL_ValidAbilityKeys( var build )
{
    if ( typeof build.abilityKeys != "table" ) return false
    array used
    foreach ( id, slot in build.abilityKeys )
    {
        if ( !FDRL_AddedActive( id ) || !build.augments.contains( id ) || typeof slot != "int" || slot < 1 || slot > 9 || used.contains( slot ) ) return false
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

void function FDRL_AttachLifetime( entity titan, var build )
{
    entity soul = titan.GetTitanSoul()
    if ( !IsValid( soul ) ) return
    if ( !( "fdrlLifetimeBuild" in soul.s ) )
    {
        soul.s.fdrlLifetimeBuild <- build
        soul.s.fdrlLifetime <- build.reserveLifetime
    }
}

void function FDRL_EndLifetime( var build, int lifetime, bool cleanup )
{
    if ( cleanup || build.reserveLifetime != lifetime ) return
    build.reserveUsed = false
    build.reserveLifetime++
}

void function FDRL_AugmentSoulDied( entity soul, var damageInfo )
{
    if ( !( "fdrlLifetimeBuild" in soul.s ) ) return
    bool cleanup = FDRL_IsCleanup() || GetGameState() != eGameState.Playing || DamageInfo_GetDamageSourceIdentifier( damageInfo ) == eDamageSourceId.round_end
    FDRL_EndLifetime( soul.s.fdrlLifetimeBuild, expect int( soul.s.fdrlLifetime ), cleanup )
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
    if ( !IsValidPlayer( player ) || !IsAlive( player ) || !player.IsTitan() || FDRL_Run( player ) == null || FDRL_Titanless( player ) || args.len() != 1 ) return true
    int slot = 0
    try { slot = args[0].tointeger() } catch ( ex ) { return true }
    if ( slot < 1 || slot > 9 ) return true
    local build = FDRL_Run( player ).builds[FDRL_Type( player )]
    foreach ( id, assigned in build.abilityKeys )
        if ( assigned == slot && build.augments.contains( id ) )
        {
            if ( id == "ion_flight" ) FDPowers_FlightCommand( player, [] )
            if ( id == "legion_wall" ) FDPowers_WallCommand( player, [] )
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
    FDRL_AttachLifetime( titan, run.builds[type] )
    return { run = run, build = run.builds[type] }
}

int function FDRL_ReserveProtect( var build, int health, int maxHealth, float damage )
{
    if ( !build.augments.contains( "emergency_reserve" ) || build.reserveUsed || damage <= 0 || health - damage > DOOMED_MIN_HEALTH ) return 0
    build.reserveUsed = true
    return maxint( DOOMED_MIN_HEALTH + 1, int( maxHealth * 0.1 ) )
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
    // The native killshot path enters doom at DOOMED_MIN_HEALTH, before lethal zero health.
    if ( GetDoomedState( titan ) || DoomStateDisabled() || soul.soul.skipDoomState || GetTitanSoulDoomedHealth( soul ) <= 0 ) return
    int remaining = FDRL_ReserveProtect( data.build, titan.GetHealth(), titan.GetMaxHealth(), DamageInfo_GetDamage( damageInfo ) )
    if ( remaining > 0 )
    {
        if ( titan.GetHealth() < remaining ) titan.SetHealth( remaining )
        DamageInfo_SetDamage( damageInfo, float( maxint( 0, titan.GetHealth() - remaining ) ) )
    }
}

void function FDRL_AugmentTest()
{
    table build = { augments = [ "emergency_reserve" ], reserveUsed = false, reserveLifetime = 0 }
    FDRL_AugmentCheck( FDRL_ReserveProtect( build, 1000, 10000, 900.0 ) == 0 && !build.reserveUsed, "Non-dooming hit does not consume Reserve" )
    FDRL_AugmentCheck( FDRL_ReserveProtect( build, 1000, 10000, float( 1000 - DOOMED_MIN_HEALTH ) ) == 1000, "Reserve intercepts native doom threshold and leaves ten percent" )
    FDRL_AugmentCheck( FDRL_ReserveProtect( build, 1000, 10000, 1500.0 ) == 0, "Consumed Reserve does not refresh" )
    local saved = DecodeJSON( EncodeJSON( build ), true )
    FDRL_AugmentCheck( FDRL_ReserveProtect( saved, 1000, 10000, 1500.0 ) == 0, "Saved Reserve consumption survives serialization" )
    FDRL_EndLifetime( saved, 0, true )
    FDRL_AugmentCheck( saved.reserveUsed && saved.reserveLifetime == 0, "Retry/load cleanup preserves consumption" )
    FDRL_EndLifetime( saved, 0, false )
    FDRL_AugmentCheck( !saved.reserveUsed && saved.reserveLifetime == 1, "Real death starts a new lifetime" )
    FDRL_AugmentCheck( FDRL_ReserveProtect( saved, 1000, 10000, 1500.0 ) == 1000, "New lifetime rearms Reserve" )
    FDRL_EndLifetime( saved, 0, false )
    FDRL_AugmentCheck( saved.reserveUsed, "Duplicate old death callback cannot rearm the next lifetime" )
    table gate = { fdrlGateArmed = true }
    FDRL_AugmentCheck( !FDRL_GateBreak( gate, 100, 50, 10.0 ), "Partial shield loss does not trigger Gate" )
    FDRL_AugmentCheck( FDRL_GateBreak( gate, 50, 0, 10.0 ) && gate.fdrlGateUntil == 13.0, "Gate activates for three seconds on break" )
    FDRL_AugmentCheck( !FDRL_GateBreak( gate, 50, 0, 20.0 ), "Partial shield recharge cannot rearm Gate" )
    gate.fdrlGateArmed = true
    FDRL_AugmentCheck( FDRL_GateBreak( gate, 100, 0, 20.0 ), "Full shield recharge rearms Gate" )
    table thrusters = {}
    FDRL_AugmentCheck( !FDRL_ThrustersTrigger( thrusters, false ) && FDRL_ThrustersTrigger( thrusters, true ) && !FDRL_ThrustersTrigger( thrusters, true ), "Thrusters requires ownership and triggers once per transition" )
    print( "[FDAUG-VERIFY] PASS Reserve threshold/lifetime/death/retry/JSON; Gate break/rearm; Thrusters deduplication" )
}

void function FDRL_AugmentCheck( var condition, string message )
{
    if ( !condition ) throw message
}
