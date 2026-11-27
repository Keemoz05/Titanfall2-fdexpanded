untyped

global function FDRL_Titanless
global function FDRL_TitanlessApply
global function FDRL_TitanlessWeapon
global function FDRL_UndoTitanless
global function FDRL_TitanOwner
global function FDRL_BeforeTitanDamage
global function FDRL_AfterTitanShield
global function FDRL_AbilityCommand
global function FDRL_AugmentInit
global function FDRL_AugmentTest
global function FDRL_AssignAbilityKey
global function FDRL_RebuildAbilityKeys
global function FDRL_ValidAbilityKeys
global function FDRL_AbilityKey
global function FDRL_DamageBuild
global function FDRL_FirepowerDamage
global function FDRL_WeakpointDamage
global function FDRL_DamageContext
global function FDRL_ShieldBreakerApplies
global function FDRL_CaptureDamageSource
global function FDRL_SourceSpawned
global function FDRL_MeleeRepairDamage

void function FDRL_MeleeRepairDamage( entity victim, var damageInfo, float shieldDamage = 0.0 )
{
    if ( GAMETYPE != "fd" || FDRL_IsCleanup() || !IsValid( victim ) ) return
    if ( DamageInfo_GetDamage( damageInfo ) <= 0.0 && shieldDamage <= 0.0 ) return
    if ( DamageInfo_GetForceKill( damageInfo ) || IsInstantDeath( damageInfo ) ) return
    int flags = DamageInfo_GetCustomDamageType( damageInfo )
    if ( flags & ( DF_SKIPS_DOOMED_STATE | DF_DOOMED_HEALTH_LOSS ) ) return
    int source = DamageInfo_GetDamageSourceIdentifier( damageInfo )
    if ( !( flags & DF_MELEE ) && ![ eDamageSourceId.melee_titan_punch, eDamageSourceId.melee_titan_sword, eDamageSourceId.auto_titan_melee ].contains( source ) ) return
    entity titan = DamageInfo_GetAttacker( damageInfo )
    if ( !IsValid( titan ) || !IsAlive( titan ) || !titan.IsTitan() || titan == victim || !IsEnemyTeam( titan.GetTeam(), victim.GetTeam() ) ) return
    local data = FDRL_DamageBuild( titan )
    if ( data == null || !data.build.augments.contains( "melee_repair" ) ) return
    // SetHealth preserves the native doomed flag and execution vulnerability.
    // Heal the actual attacking body, including its Auto-Titan, never its Pilot.
    int amount = maxint( 1, int( titan.GetMaxHealth() * 0.05 ) )
    titan.SetHealth( minint( titan.GetMaxHealth(), titan.GetHealth() + amount ) )
}

void function FDRL_AugmentInit()
{
    AddClientCommandCallback( "fd_ability", FDRL_AbilityCommand )
    AddSoulDeathCallback( FDRL_MonarchSoulDied )
}

bool function FDRL_AddedActive( var id )
{
    return FDRL_IsBorrowedPower(id)
}

void function FDRL_RebuildAbilityKeys(var build)
{
    build.abilityKeys={}
    int slot=0
    foreach(var id in build.augments)
        if(FDRL_AddedActive(id) && slot<FDRL_POWER_LIMIT) build.abilityKeys[id] <- ++slot
}

void function FDRL_AssignAbilityKey( var build, var id )
{
    if(FDRL_AddedActive(id)) FDRL_RebuildAbilityKeys(build)
}

bool function FDRL_ValidAbilityKeys( var build )
{
    if ( typeof build.abilityKeys != "table" ) return false
    array used
    foreach ( id, slot in build.abilityKeys )
    {
        if ( !FDRL_AddedActive( id ) || !build.augments.contains( id ) || typeof slot != "int" || slot < 1 || slot > FDRL_POWER_LIMIT || used.contains( slot ) ) return false
        used.append( slot )
    }
    int expected=0
    foreach ( id in build.augments )
        if ( FDRL_AddedActive( id ) )
        {
            if(expected<FDRL_POWER_LIMIT)
            {
                if(!(id in build.abilityKeys) || build.abilityKeys[id]!=++expected) return false
            }
            else if(id in build.abilityKeys) return false
        }
    return true
}

int function FDRL_AbilityKey( entity player, string id )
{
    local run = FDRL_Run( player )
    if ( run == null ) return 0
    local keys = run.builds[FDRL_Type( player )].abilityKeys
    return id in keys ? expect int( keys[id] ) : 0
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
    if ( slot < 1 || slot > FDRL_POWER_LIMIT ) return true
    bool release = args.len() == 2 && args[1] == "up"
    if ( !player.IsTitan() ) { FDRL_PilotPower( player, slot, release ); return true }
    if ( FDRL_Titanless( player ) ) return true
    local build = FDRL_Run( player ).builds[FDRL_Type( player )]
    bool matched=false
    foreach ( id, assigned in build.abilityKeys )
        if ( assigned == slot && build.augments.contains( id ) )
        {
            matched=true
            if ( !release && FDRL_CoreControlsWeapons( player ) && !( id == "ion_flight" && FDRL_IonLaserCoreActive( player ) ) ) { FDRL_PowerBlocked(player,"slot "+slot,"Core weapon lock"); return true }
            if ( !release && id == "ion_flight" ) FDPowers_FlightCommand( player, [] )
            if ( !release && id == "legion_wall" ) FDPowers_WallCommand( player, [] )
            if ( id != "ion_flight" && id != "legion_wall" ) FDRL_ExpansionPower( player, expect string( id ), release )
        }
    if(!matched && !release) FDRL_PowerBlocked(player,"slot "+slot,"no compatible augment assigned")
    return true
}

void function FDRL_TitanlessApply(entity player)
{
    if(!FDRL_Titanless(player) || !IsAlive(player)) return
    if(player.IsTitan())
    {
        if(!player.ContextAction_IsActive() && !IsPlayerDisembarking(player)) thread ForcedTitanDisembark(player)
        return
    }
    foreach(entity weapon in player.GetMainWeapons()) FDRL_TitanlessWeapon(weapon,difficultyLevel>=eFDDifficultyLevel.HARD)
    FDRL_WingmanRodeoShields(player)
}

void function FDRL_TitanlessWeapon( entity weapon, bool infiniteReserves )
{
    if ( !("fdrlTitanlessWeapon" in weapon.s) )
        weapon.s.fdrlTitanlessWeapon <- { mods = weapon.GetMods(), flags = weapon.GetScriptFlags0() }
        array<string> mods = weapon.GetMods()
        bool changed = false
        if(FDRL_WingmanFirearm(weapon.GetWeaponClassName()) && !mods.contains("fdrl_wingman_ap")) { mods.append("fdrl_wingman_ap"); changed=true }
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

void function FDRL_UndoTitanless( entity player )
{
    if ( player.IsTitan() ) return
    PlayerEarnMeter_SetMode(player,IsValid(player.GetPetTitan()) ? eEarnMeterMode.PET : eEarnMeterMode.DEFAULT)
    foreach ( entity weapon in player.GetMainWeapons() )
    {
        if ( !("fdrlTitanlessWeapon" in weapon.s) ) continue
        var original = weapon.s.fdrlTitanlessWeapon
        array<string> mods = weapon.GetMods()
        mods.fastremovebyvalue("fdrl_wingman_ap")
        foreach ( string mod in GetWeaponBurnMods(weapon.GetWeaponClassName()) )
            if ( !original.mods.contains(mod) ) mods.fastremovebyvalue(mod)
        if ( original.mods.contains("silencer") && !mods.contains("silencer") ) mods.append("silencer")
        weapon.SetMods(mods)
        if ( !(original.flags & WEAPONFLAG_AMPED) ) weapon.SetScriptFlags0(weapon.GetScriptFlags0() & ~WEAPONFLAG_AMPED)
        delete weapon.s.fdrlTitanlessWeapon
    }
}

function FDRL_DamageBuild( entity titan )
{
    entity player = FDRL_TitanOwner( titan )
    if ( !IsValid( player ) || FDRL_IsCleanup() || FDRL_Run( player ) == null ) return null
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
    if ( data == null || DamageInfo_GetForceKill( damageInfo ) || IsInstantDeath( damageInfo ) ) return
    if ( DamageInfo_GetCustomDamageType( damageInfo ) & ( DF_SKIPS_DOOMED_STATE | DF_DOOMED_HEALTH_LOSS ) ) return
    entity damagedSoul = titan.GetTitanSoul()
    if ( IsValid(damagedSoul) && DamageInfo_GetDamage(damageInfo)>0.0 ) damagedSoul.s.fdrlLastDamageAt <- Time()
    if ( (DamageInfo_GetCustomDamageType(damageInfo) & DF_EXPLOSION) && data.build.augments.contains("blast_plating") ) DamageInfo_ScaleDamage(damageInfo,0.70)
    if ( GetDoomedState( titan ) && data.build.augments.contains( "last_stand" ) ) DamageInfo_ScaleDamage( damageInfo, 0.70 )
    int tier = FDRL_CategoryStep( data.build, "Defense" )
    DamageInfo_ScaleDamage( damageInfo, tier >= 4 ? 0.70 : tier >= 2 ? 0.85 : 1.0 )
    entity guardSoul = titan.GetTitanSoul()
    bool guarded = IsValid(guardSoul) && ( FDRL_DurationCore(titan) ?
        ( "fdrlCoreActive" in guardSoul.s && expect bool(guardSoul.s.fdrlCoreActive) && expect bool(guardSoul.s.fdrlCoreStarted) ) :
        ( "fdrlCoreGuardUntil" in guardSoul.s && guardSoul.s.fdrlCoreGuardUntil > Time() ) )
    if ( guarded && data.build.augments.contains("core_guard") ) DamageInfo_ScaleDamage(damageInfo,0.7)
    if ( !data.build.augments.contains( "shield_gate" ) ) return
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
    print( "[FDAUG-VERIFY] PASS Gate break/rearm" )
}

void function FDRL_AugmentCheck( var condition, string message )
{
    if ( !condition ) throw message
}


bool function FDRL_ShieldBreakerApplies( entity shield, entity attacker, entity source )
{
    if ( GAMETYPE != "fd" || FDRL_IsCleanup() || !IsValid( attacker ) ) return false
    int shieldTeam
    if ( "fdrlPhysicalShieldTeam" in shield.s )
        shieldTeam = expect int( shield.s.fdrlPhysicalShieldTeam )
    else if ( shield.GetTargetName() == GUN_SHIELD_WALL && IsValid( shield.GetOwner() ) )
        shieldTeam = shield.GetOwner().GetTeam()
    else
        return false
    if ( attacker.GetTeam() != TEAM_MILITIA || shieldTeam != TEAM_IMC ) return false

    var context = FDRL_DamageContext( source )
    if ( context == null && attacker.IsTitan() ) context = FDRL_DamageContext( attacker )
    return context != null && !context.pilot && context.type in context.run.builds &&
        FDRL_Owns( context.run.builds[context.type], "shield_breaker" )
}

function FDRL_DamageContext( entity source )
{
    if ( GAMETYPE != "fd" || !IsValid( source ) ) return null
    // Native projectiles/helpers can name a weapon or another helper as owner.
    // Follow that chain while it is live; captured attacks keep their old context.
    for ( int depth = 0; depth < 8; depth++ )
    {
        if ( "fdrlDamageContext" in source.s || source.IsPlayer() || source.IsTitan() ) break
        string name = source.GetClassName()
        entity owner = name.find( "weapon_" ) == 0 || name.find( "mp_weapon_" ) == 0 || name.find( "mp_titanweapon_" ) == 0 ? source.GetWeaponOwner() : source.GetOwner()
        if ( !IsValid( owner ) || owner == source ) return null
        source = owner
    }
    if ( "fdrlDamageContext" in source.s ) return source.s.fdrlDamageContext
    entity player = source.IsTitan() ? FDRL_TitanOwner( source ) : source.IsPlayer() ? source : null
    if ( !IsValidPlayer( player ) ) return null
    local run = FDRL_Run( player )
    if ( run == null ) return null
    return { run = run, type = source.IsTitan() ? FDRL_TitanType( source ) : FDFW_Type( GetActiveTitanLoadout( player ).titanClass ), pilot = !source.IsTitan() }
}

void function FDRL_CaptureDamageSource( entity source, entity owner )
{
    if ( !IsValid( source ) || "fdrlDamageContext" in source.s ) return
    local context = FDRL_DamageContext( owner )
    if ( context != null ) source.s.fdrlDamageContext <- context
}

void function FDRL_SourceSpawned( entity source )
{
    if ( GAMETYPE != "fd" || !IsValid( source ) || source.IsPlayer() || source.IsTitan() ) return
    string name = source.GetClassName()
    if(name=="grenade_frag") FDRL_InfantryGrenadeCreated(source)
    if ( name.find( "weapon_" ) == 0 || name.find( "mp_weapon_" ) == 0 || name.find( "mp_titanweapon_" ) == 0 ) return
    // GetOwner is safe on spawn; weapon-info APIs are not. Try again next frame
    // for native helpers which assign ownership just after DispatchSpawn.
    FDRL_CaptureDamageSource( source, source.GetOwner() )
    if ( !( "fdrlDamageContext" in source.s ) ) thread FDRL_SourceOwnerLater( source )
}

void function FDRL_SourceOwnerLater( entity source )
{
    source.EndSignal( "OnDestroy" )
    WaitFrame()
    FDRL_CaptureDamageSource( source, source.GetOwner() )
}

void function FDRL_FirepowerDamage( entity victim, var damageInfo )
{
    if ( GAMETYPE != "fd" || DamageInfo_GetDamage( damageInfo ) <= 0 || DamageInfo_GetForceKill( damageInfo ) || IsInstantDeath( damageInfo ) ) return
    int flags = DamageInfo_GetCustomDamageType( damageInfo )
    if ( flags & ( DF_SKIPS_DOOMED_STATE | DF_DOOMED_HEALTH_LOSS ) ) return
    local context = FDRL_DamageContext( DamageInfo_GetInflictor( damageInfo ) )
    if ( context == null ) context = FDRL_DamageContext( DamageInfo_GetAttacker( damageInfo ) )
    if ( context == null ) return
    local run = context.run
    // Spawned attacks retain their original chassis even after owner death/switch.
    string type = expect string( context.type )
    if ( !( type in run.builds ) ) return
    FDRL_WingmanDamage(victim,damageInfo,context)
    int tier = FDRL_CategoryStep( run.builds[type], "Firepower" )
    // Railgun adds charged-shot damage in its native source callback later.
    if(DamageInfo_GetDamageSourceIdentifier(damageInfo)!=eDamageSourceId.mp_titanweapon_sniper) FDRL_WeakpointDamage(victim,damageInfo)
    DamageInfo_ScaleDamage( damageInfo, tier >= 4 ? 1.30 : tier >= 2 ? 1.15 : 1.0 )
}

void function FDRL_WeakpointDamage(entity victim,var info)
{
    if(GAMETYPE!="fd" || FDRL_IsCleanup() || DamageInfo_GetDamage(info)<=0.0 || DamageInfo_GetForceKill(info) || IsInstantDeath(info)) return
    if(DamageInfo_GetCustomDamageType(info) & (DF_SKIPS_DOOMED_STATE | DF_DOOMED_HEALTH_LOSS)) return
    var context=FDRL_DamageContext(DamageInfo_GetInflictor(info))
    if(context==null) context=FDRL_DamageContext(DamageInfo_GetAttacker(info))
    if(context==null || !(context.type in context.run.builds) ||
        !context.run.builds[context.type].augments.contains("weakpoint_specialist")) return
    entity attacker=DamageInfo_GetAttacker(info)
    if(IsValid(attacker) && IsValid(victim) && (victim.IsTitan() || victim.GetClassName()=="npc_super_spectre") &&
        IsEnemyTeam(victim.GetTeam(),attacker.GetTeam()) && CritWeaponInDamageInfo(info) &&
        IsCriticalHit(attacker,victim,DamageInfo_GetHitBox(info),DamageInfo_GetDamage(info),DamageInfo_GetDamageType(info)))
        DamageInfo_ScaleDamage(info,1.25)
}
