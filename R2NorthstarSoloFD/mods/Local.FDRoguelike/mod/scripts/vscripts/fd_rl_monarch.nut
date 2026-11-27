untyped

global function FDRL_MonarchCore
global function FDRL_MonarchRestore
global function FDRL_MonarchAdvance
global function FDRL_MonarchValid
global function FDRL_MonarchSnapshotValid
global function FDRL_MonarchSoulDied
global function FDRL_MonarchReset
global function FDRL_MonarchTest
global function FDRL_MonarchCores
global function FDRL_MonarchFullRearm
global function FDRL_MonarchSiphonCast
global function FDRL_MonarchExecutionRate

// Upgrade Cores that spend charge in one Titan life unlock these steps.
const int FDRL_SIPHON_SMOKE_CORE = 4
const int FDRL_FULL_REARM_CORE = 5
const int FDRL_MONARCH_EVOLUTION_CORE = 6
const int FDRL_MONARCH_CORE_CAP = 99
const float FDRL_MONARCH_EXECUTION_RATE = 1.5
const float FDRL_SIPHON_SMOKE_SLOW = 0.3
const float FDRL_SIPHON_SMOKE_SHIELD_PER_TICK = 0.025 // 10% of max shields per second
const float FDRL_SIPHON_SMOKE_RADIUS = 450.0
const float FDRL_SIPHON_SMOKE_HEIGHT = 260.0

int function FDRL_MonarchCores( var m )
{
    return "cores" in m ? expect int( m.cores ) : 0
}

// Core 6 is Monarch's Evolution: all nine upgrades for this Titan life.
bool function FDRL_MonarchEvolved( var run )
{
    return FDRL_MonarchCores( run.monarch ) >= FDRL_MONARCH_EVOLUTION_CORE
}

// Superior Chassis is owned through a selected upgrade or the Core 6 Evolution.
bool function FDRL_MonarchHasSuperior( var run, int cores )
{
    return expect bool( run.monarch.owned.contains( 8 ) ) || cores >= FDRL_MONARCH_EVOLUTION_CORE
}

bool function FDRL_MonarchValid( var m )
{
    if ( typeof m != "table" || typeof m.count != "int" || m.count < 0 || m.count > 9 || typeof m.scaling != "int" || m.scaling != 0 || typeof m.owned != "array" || m.owned.len() > 9 ) return false
    // Older saves have no Core counter; they read as zero Cores used.
    if ( "cores" in m && ( typeof m.cores != "int" || m.cores < 0 || m.cores > FDRL_MONARCH_CORE_CAP ) ) return false
    array seen
    foreach ( id in m.owned )
    {
        if ( typeof id != "int" || id < 1 || id > 9 || seen.contains( id ) ) return false
        seen.append( id )
    }
    return true
}

bool function FDRL_MonarchSnapshotValid( var m )
{
    try
    {
        if ( FDRL_MonarchValid( m ) ) return true
        if ( typeof m == "table" && typeof m.count == "int" && m.count >= 0 && m.count <= 10 &&
            typeof m.scaling == "int" && m.scaling == maxint(0,m.count-3) )
        {
            table normalized=clone expect table(m)
            normalized.count=minint(9,expect int(m.count))
            normalized.scaling=0
            return FDRL_MonarchValid(normalized)
        }
        // Older fresh-Pilot checkpoints wrote zero as a float. No other malformed
        // life state is accepted; resume resets this supported legacy value.
        return typeof m == "table" && typeof m.count == "int" && m.count == 0 &&
            typeof m.owned == "array" && m.owned.len() == 0 && typeof m.scaling == "float" && m.scaling == 0.0
    }
    catch ( ex ) { return false }
}

int function FDRL_MonarchAdvance( var run, int nativeID )
{
    local m = run.monarch
    m.count = minint(9,expect int(m.count))
    m.scaling = 0
    if ( m.count >= 3 ) return 0
    int id = nativeID
    if ( id > 0 && !m.owned.contains( id ) ) m.owned.append( id )
    else id = 0
    if ( m.count < 3 || id > 0 ) m.count = minint(9,expect int(m.count)+1)
    return id
}

void function FDRL_MonarchReset( var run, bool cleanup )
{
    if ( !cleanup ) run.monarch = { count = 0, owned = [], scaling = 0, cores = 0 }
}

void function FDRL_MonarchSoulDied( entity soul, var damageInfo )
{
    if ( !( "fdrlRun" in soul.s ) || !( "fdrlMonarch" in soul.s ) ) return
    bool cleanup = FDRL_IsCleanup() || GetGameState() != eGameState.Playing || damageInfo == null || DamageInfo_GetDamageSourceIdentifier( damageInfo ) == eDamageSourceId.round_end
    FDRL_MonarchReset( soul.s.fdrlRun, cleanup )
}

void function FDRL_MonarchMods( entity weapon, array<string> remove, array<string> add )
{
    if ( !IsValid( weapon ) ) return
    array<string> old = weapon.GetMods()
    array<string> mods
    // Keep the existing order. The stat refresh appends its cooldown mod after
    // these; a reorder rebuilt Siphon every half second and stopped its regen.
    foreach ( string mod in old ) if ( !remove.contains( mod ) || add.contains( mod ) ) mods.append( mod )
    foreach ( string mod in add ) if ( !mods.contains( mod ) ) mods.append( mod )
    if ( !FDRL_SameMods( old, mods ) )
    {
        bool charged=weapon.IsChargeWeapon()
        float charge=charged ? weapon.GetWeaponChargeFraction() : 0.0
        int clip=weapon.GetWeaponPrimaryClipCount()
        int reserve=weapon.GetWeaponPrimaryAmmoCount()
        try { weapon.SetMods( mods ) }
        catch ( ex ) { throw "Monarch modifiers " + weapon.GetWeaponClassName() + " " + EncodeJSON( { items = mods } ) + ": " + ex }
        if(weapon.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)>0) weapon.SetWeaponPrimaryClipCount(minint(clip,weapon.GetWeaponPrimaryClipCountMax()))
        if(reserve>=0) weapon.SetWeaponPrimaryAmmoCount(reserve)
        // Charge weapons can derive charge from their clip; restore charge last.
        if(charged && weapon.GetWeaponChargeFraction()!=charge) weapon.SetWeaponChargeFractionForced(charge)
    }
}

void function FDRL_MonarchDetect( entity titan, var m )
{
    entity primary = titan.GetMainWeapons().len() ? titan.GetMainWeapons()[0] : null
    entity right = titan.GetOffhandWeapon( OFFHAND_RIGHT )
    entity left = titan.GetOffhandWeapon( OFFHAND_LEFT )
    entity rearm = titan.GetOffhandWeapon( OFFHAND_ANTIRODEO )
    array ids
    if ( IsValid( primary ) )
    {
        if ( primary.HasMod( "arc_rounds" ) || primary.HasMod( "arc_rounds_with_battle_rifle" ) ) ids.append( 1 )
        if ( primary.HasMod( "rapid_reload" ) ) ids.append( 4 )
        if ( primary.HasMod( "battle_rifle" ) || primary.HasMod( "arc_rounds_with_battle_rifle" ) ) ids.append( 9 )
    }
    if ( IsValid( right ) )
    {
        if ( right.HasMod( "missile_racks" ) || right.HasMod( "upgradeCore_MissileRack_Vanguard" ) ) ids.append( 2 )
        if ( right.GetWeaponClassName() == "mp_titanweapon_shoulder_rockets" ) ids.append( 7 )
    }
    if ( IsValid( left ) )
    {
        if ( left.HasMod( "energy_transfer" ) || left.HasMod( "energy_field_energy_transfer" ) ) ids.append( 3 )
        if ( left.HasMod( "energy_field" ) || left.HasMod( "energy_field_energy_transfer" ) ) ids.append( 6 )
    }
    if ( IsValid( rearm ) && rearm.HasMod( "rapid_rearm" ) && !ids.contains( 4 ) ) ids.append( 4 )
    entity smoke = titan.GetOffhandWeapon( OFFHAND_INVENTORY )
    if ( IsValid( smoke ) && smoke.HasMod( "maelstrom" ) ) ids.append( 5 )
    entity soul = titan.GetTitanSoul()
    if ( soul.soul.titanLoadout.setFileMods.contains( "core_health_upgrade" ) ) ids.append( 8 )
    foreach ( id in ids ) if ( !m.owned.contains( id ) ) m.owned.append( id )
}

void function FDRL_MonarchRestore( entity titan, var run )
{
    if ( !IsValid( titan ) || !titan.IsTitan() || GetTitanCharacterName( titan ) != "vanguard" || !IsValid( titan.GetTitanSoul() ) ) return
    entity soul = titan.GetTitanSoul()
    local m = run.monarch
    // Detect native/Aegis grants before rolling another unowned upgrade.
    if(!("fdrlMonarchNineApplied" in soul.s)) FDRL_MonarchDetect( titan, m )
    m.count = minint(9,expect int(m.count))
    m.scaling = 0
    // Evolution is a view of this Titan's loadout, never permanent Core ownership.
    bool evolved=FDRL_MonarchEvolved( run )
    if(evolved)
    {
        m={count=m.count,scaling=0,owned=[1,2,3,4,5,6,7,8,9]}
        soul.s.fdrlMonarchNineApplied <- true
    }
    soul.s.fdrlMonarch <- true
    soul.s.fdrlRun <- run
    soul.s.fdrlMonarchScaling <- 0
    if ( "fdrlMoveEffect" in soul.s )
    {
        StatusEffect_Stop( soul, expect int( soul.s.fdrlMoveEffect ) )
        delete soul.s.fdrlMoveEffect
    }
    soul.s.fdrlMoveStep <- 0
    soul.SetTitanSoulNetInt( "upgradeCount", expect int( m.count ) )
    array<string> primaryMods
    if ( m.owned.contains( 1 ) ) primaryMods.append( m.owned.contains( 9 ) ? "arc_rounds_with_battle_rifle" : "arc_rounds" )
    else if ( m.owned.contains( 9 ) ) primaryMods.extend( [ "battle_rifle", "battle_rifle_icon" ] )
    if ( m.owned.contains( 4 ) ) primaryMods.append( "rapid_reload" )
    if ( titan.GetMainWeapons().len() ) FDRL_MonarchMods( titan.GetMainWeapons()[0], [ "arc_rounds", "arc_rounds_with_battle_rifle", "battle_rifle", "battle_rifle_icon", "rapid_reload" ], primaryMods )
    entity right = titan.GetOffhandWeapon( OFFHAND_RIGHT )
    if ( m.owned.contains( 7 ) && IsValid( right ) && right.GetWeaponClassName() != "mp_titanweapon_shoulder_rockets" )
    {
        // Rocket Salvo has a charge windup but recharges through ammo, not charge.
        // Its native IsChargeWeapon() is true even while charge debt reads zero.
        float fraction = right.GetWeaponClassName()=="mp_titanweapon_salvo_rockets" ?
            (right.GetWeaponPrimaryClipCountMax()>0 ? float(right.GetWeaponPrimaryClipCount())/float(right.GetWeaponPrimaryClipCountMax()) : 0.0) :
            (right.IsChargeWeapon() ? 1.0-right.GetWeaponChargeFraction() : 0.0)
        array<string> mods = [ m.owned.contains( 2 ) ? "upgradeCore_MissileRack_Vanguard" : "upgradeCore_Vanguard" ]
        if ( right.HasMod( "fd_balance" ) ) mods.append( "fd_balance" )
        titan.TakeWeaponNow( right.GetWeaponClassName() )
        titan.GiveOffhandWeapon( "mp_titanweapon_shoulder_rockets", OFFHAND_RIGHT, mods )
        right = titan.GetOffhandWeapon( OFFHAND_RIGHT )
        right.SetWeaponChargeFractionForced( 1.0 - fraction )
    }
    array<string> missileMods
    if ( m.owned.contains( 7 ) ) missileMods.append( m.owned.contains( 2 ) ? "upgradeCore_MissileRack_Vanguard" : "upgradeCore_Vanguard" )
    else if ( m.owned.contains( 2 ) ) missileMods.append( "missile_racks" )
    FDRL_MonarchMods( right, [ "missile_racks", "upgradeCore_Vanguard", "upgradeCore_MissileRack_Vanguard" ], missileMods )
    array<string> siphonMods
    if ( m.owned.contains( 3 ) ) siphonMods.append( m.owned.contains( 6 ) ? "energy_field_energy_transfer" : "energy_transfer" )
    else if ( m.owned.contains( 6 ) ) siphonMods.append( "energy_field" )
    // Core 4: Siphon hits an area. Energy Field builds get a larger one.
    if ( FDRL_MonarchCores( run.monarch ) >= FDRL_SIPHON_SMOKE_CORE )
        siphonMods.append( m.owned.contains( 6 ) ? "fdrl_core4_field_large" : m.owned.contains( 3 ) ? "fdrl_core4_field_transfer" : "fdrl_core4_field" )
    FDRL_MonarchMods( titan.GetOffhandWeapon( OFFHAND_LEFT ), [ "energy_transfer", "energy_field", "energy_field_energy_transfer", "fdrl_core4_field", "fdrl_core4_field_transfer", "fdrl_core4_field_large" ], siphonMods )
    array<string> rearmMods
    if ( m.owned.contains( 4 ) ) rearmMods.append( "rapid_rearm" )
    FDRL_MonarchMods( titan.GetOffhandWeapon( OFFHAND_ANTIRODEO ), [ "rapid_rearm" ], rearmMods )
    // Maelstrom belongs to the native smoke weapon, not Rearm.
    array<string> smokeMods
    if ( m.owned.contains( 5 ) ) smokeMods.append( "maelstrom" )
    foreach ( entity offhand in titan.GetOffhandWeapons() )
        if ( offhand.GetWeaponClassName() == "mp_titanability_electric_smoke" ) FDRL_MonarchMods( offhand, [ "maelstrom" ], smokeMods )
    if ( m.owned.contains( 8 ) && !GetDoomedState( titan ) )
    {
        if ( titan.IsPlayer() )
        {
            array<string> settingsMods = titan.GetPlayerSettingsMods()
            if ( !settingsMods.contains( "core_health_upgrade" ) )
            {
                int health = titan.GetHealth()
                int shield = soul.GetShieldHealth()
                settingsMods.append( "core_health_upgrade" )
                titan.SetPlayerSettingsWithMods( titan.GetPlayerSettings(), settingsMods )
                // Like native Superior Chassis, the added health also fills the bar,
                // once per Titan life so a re-applied setting never heals again.
                int bonus = "fdrlSuperiorHealthGiven" in soul.s ? 0 : VANGUARD_CORE8_HEALTH_AMOUNT
                titan.SetHealth( minint( health + bonus, titan.GetMaxHealth() ) )
                soul.s.fdrlSuperiorHealthGiven <- true
                soul.SetShieldHealth( minint( shield, soul.GetShieldHealthMax() ) )
                // The cockpit health bar does not recount on its own here.
                if ( IsValidPlayer( titan ) ) ServerToClientStringCommand( titan, "fd_rl_health_segments" )
            }
        }
        else if ( !( "fdrlSuperiorNPC" in soul.s ) )
        {
            titan.SetMaxHealth( titan.GetMaxHealth() + VANGUARD_CORE8_HEALTH_AMOUNT )
            if ( !( "fdrlSuperiorHealthGiven" in soul.s ) ) titan.SetHealth( minint( titan.GetHealth() + VANGUARD_CORE8_HEALTH_AMOUNT, titan.GetMaxHealth() ) )
            soul.s.fdrlSuperiorHealthGiven <- true
            soul.s.fdrlSuperiorNPC <- true
        }
        if ( !soul.soul.titanLoadout.setFileMods.contains( "core_health_upgrade" ) ) soul.soul.titanLoadout.setFileMods.append( "core_health_upgrade" )
    }
    if(m.owned.contains(8)) soul.SetPreventCrits(true)
}

bool function FDRL_MonarchCore( entity titan )
{
    entity player=FDRL_TitanOwner(titan)
    if ( GAMETYPE != "fd" || !IsValidPlayer(player) || !titan.IsTitan() || FDRL_Run(player)==null ) return false
    local run = FDRL_Run(player)
    entity soul = titan.GetTitanSoul()
    FDRL_MonarchRestore( titan, run )
    // The native successful weapon attack is the only progression entry point.
    if ( "fdrlLastMonarchUse" in soul.s && Time() - soul.s.fdrlLastMonarchUse < 0.1 ) return true
    soul.s.fdrlLastMonarchUse <- Time()
    // This callback runs before CoreActivate consumes Encore readiness.
    if ( run.builds.vanguard.encoreReady )
    {
        soul.SetShieldHealth( minint( soul.GetShieldHealthMax(), soul.GetShieldHealth() + int( soul.GetShieldHealthMax() * 0.5 ) ) )
        FDRL_Message( player, "Monarch Encore: half shields, no upgrade or health heal" )
        return true
    }
    // Count every normal Core use in this Titan life. Encore above does not count.
    int cores = minint( FDRL_MONARCH_CORE_CAP, FDRL_MonarchCores( run.monarch ) + 1 )
    run.monarch.cores <- cores
    // Cores 4-6 use the native upgrade popup, as Cores 1-3 do (client IDs 10-12).
    if ( cores == FDRL_SIPHON_SMOKE_CORE ) Remote_CallFunction_NonReplay( player, "ServerCallback_VanguardUpgradeMessage", 10 )
    if ( cores == FDRL_FULL_REARM_CORE ) Remote_CallFunction_NonReplay( player, "ServerCallback_VanguardUpgradeMessage", 11 )
    if ( cores == FDRL_MONARCH_EVOLUTION_CORE ) Remote_CallFunction_NonReplay( player, "ServerCallback_VanguardUpgradeMessage", 12 )
    int tier = expect int( run.monarch.count )
    array<int> passives = [ ePassives.PAS_VANGUARD_CORE1, ePassives.PAS_VANGUARD_CORE2, ePassives.PAS_VANGUARD_CORE3, ePassives.PAS_VANGUARD_CORE4, ePassives.PAS_VANGUARD_CORE5, ePassives.PAS_VANGUARD_CORE6, ePassives.PAS_VANGUARD_CORE7, ePassives.PAS_VANGUARD_CORE8, ePassives.PAS_VANGUARD_CORE9 ]
    int selected = 0
    if ( tier < 3 )
        for ( int i = tier * 3; i < tier * 3 + 3; i++ )
            if ( SoulHasPassive( soul, passives[i] ) ) { selected = i + 1; break }
    bool superiorBefore = FDRL_MonarchHasSuperior( run, cores - 1 )
    int id = FDRL_MonarchAdvance( run, selected )
    FDRL_MonarchRestore( titan, run )
    // Native Superior Chassis fully heals a doomed Titan instead of raising its health.
    if ( !superiorBefore && FDRL_MonarchHasSuperior( run, cores ) && GetDoomedState( titan ) )
        titan.SetHealth( titan.GetMaxHealth() )
    if ( id == 1 && titan.GetMainWeapons().len() )
    {
        entity primary = titan.GetMainWeapons()[0]
        primary.SetWeaponPrimaryClipCount( minint( primary.GetWeaponPrimaryClipCountMax(), primary.GetWeaponPrimaryClipCount() + 10 ) )
    }
    FDRL_Apply( player )
    // Every normal use refills shields, even after all upgrades are owned.
    soul.SetShieldHealth( soul.GetShieldHealthMax() )
    if ( id > 0 ) Remote_CallFunction_NonReplay( player, "ServerCallback_VanguardUpgradeMessage", id )
    bool evolved = FDRL_MonarchEvolved( run )
    FDRL_Message( player, evolved?"Monarch Evolution: all nine upgrades; shields refilled":"Monarch: " + run.monarch.owned.len() + "/3 selected upgrades; shields refilled" )
    if ( IsValidPlayer( player ) ) FDRL_PushUI( player, "update" )
    return true
}

// Core 4: each Monarch Siphon cast leaves one Electric Smoke cloud where the
// beam lands. It slows enemies and restores allied Titan shields. It uses no
// Smoke charge. Called from the server Siphon fire callbacks.
void function FDRL_MonarchSiphonCast( entity weapon, vector pos, vector dir )
{
    if ( GAMETYPE != "fd" || !IsValid( weapon ) || FDRL_IsCleanup() ) return
    entity titan = weapon.GetWeaponOwner()
    if ( !IsAlive( titan ) || !titan.IsTitan() || GetTitanCharacterName( titan ) != "vanguard" ) return
    entity player = FDRL_TitanOwner( titan )
    if ( !IsValidPlayer( player ) || FDRL_Run( player ) == null ) return
    var run = FDRL_Run( player )
    if ( FDRL_MonarchCores( run.monarch ) < FDRL_SIPHON_SMOKE_CORE ) return
    if ( "fdrlSiphonSmokeAt" in weapon.s && Time() - expect float( weapon.s.fdrlSiphonSmokeAt ) < 0.2 ) return
    weapon.s.fdrlSiphonSmokeAt <- Time()
    // Siphon's beam reaches well past its 4,000-unit damage falloff.
    TraceResults hit = TraceLine( pos, pos + dir * 6000.0, [ titan ], TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_NONE )
    vector origin = hit.endPos
    // Settle the cloud on the ground below an air or Titan impact.
    TraceResults ground = TraceLine( origin + <0,0,16>, origin - <0,0,800>, [ titan ], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
    if ( ground.fraction < 1.0 ) origin = ground.endPos

    // Native Titan Electric Smoke values; Maelstrom raises damage as usual.
    SmokescreenStruct smoke
    bool maelstrom = expect bool( run.monarch.owned.contains( 5 ) ) || FDRL_MonarchEvolved( run )
    smoke.isElectric = true
    smoke.ownerTeam = titan.GetTeam()
    smoke.attacker = titan
    smoke.inflictor = titan
    smoke.weaponOrProjectile = weapon
    smoke.damageInnerRadius = 320.0
    smoke.damageOuterRadius = 375.0
    smoke.dangerousAreaRadius = 1.0
    smoke.dpsPilot = maelstrom ? 90 : 45
    smoke.dpsTitan = maelstrom ? 1350 : 450
    if ( maelstrom )
    {
        smoke.deploySound1p = SFX_SMOKE_DEPLOY_BURN_1P
        smoke.deploySound3p = SFX_SMOKE_DEPLOY_BURN_3P
    }
    smoke.damageDelay = 1.0
    smoke.blockLOS = false
    smoke.angles = <0.0, titan.EyeAngles().y, 0.0>
    smoke.origin = origin
    float fxOffset = 200.0
    float fxHeightOffset = 148.0
    smoke.fxOffsets = [ < -fxOffset, 0.0, 20.0>, <0.0, fxOffset, 20.0>, <0.0, -fxOffset, 20.0>, <0.0, 0.0, fxHeightOffset>, < -fxOffset, 0.0, fxHeightOffset> ]
    Smokescreen( smoke )
    titan.s.fdrlSiphonSmokeOrigin <- origin
    thread FDRL_MonarchSiphonSmokeSupport( titan.GetTeam(), origin, smoke.lifetime )
}

// Slow enemies and restore allied Titan shields inside the Core 4 cloud.
// Shield restore shares Enhanced Electric Smoke's per-soul tick, so
// overlapping clouds never stack the rate.
void function FDRL_MonarchSiphonSmokeSupport( int team, vector origin, float lifetime )
{
    svGlobal.levelEnt.EndSignal( "CleanUpEntitiesForRoundEnd" )
    float expires = Time() + lifetime
    while ( Time() + 0.24 <= expires && !FDRL_IsCleanup() )
    {
        wait 0.25
        array<entity> nearby = GetNPCArray()
        nearby.extend( GetPlayerArray() )
        foreach ( entity ent in nearby )
        {
            if ( !IsAlive( ent ) ) continue
            vector center = ent.GetWorldSpaceCenter()
            if ( Distance2D( center, origin ) > FDRL_SIPHON_SMOKE_RADIUS || fabs( center.z - origin.z ) > FDRL_SIPHON_SMOKE_HEIGHT ) continue
            if ( IsEnemyTeam( team, ent.GetTeam() ) )
            {
                StatusEffect_AddTimed( ent, eStatusEffect.move_slow, FDRL_SIPHON_SMOKE_SLOW, 0.35, 0.0 )
                continue
            }
            if ( ent.GetTeam() != team || !ent.IsTitan() ) continue
            entity soul = ent.GetTitanSoul()
            if ( !IsValid( soul ) ) continue
            if ( "fdrlSmokeShieldAt" in soul.s && Time() - FDRL_Number( soul.s.fdrlSmokeShieldAt ) < 0.24 ) continue
            soul.s.fdrlSmokeShieldAt <- Time()
            int maximum = soul.GetShieldHealthMax()
            soul.SetShieldHealth( minint( maximum, soul.GetShieldHealth() + int( maximum * FDRL_SIPHON_SMOKE_SHIELD_PER_TICK ) ) )
        }
    }
}

// Core 5: Monarch's executions, including Energy Thief, play faster.
float function FDRL_MonarchExecutionRate( entity attacker )
{
    if ( GAMETYPE != "fd" || !IsAlive( attacker ) || !attacker.IsTitan() || GetTitanCharacterName( attacker ) != "vanguard" ) return 1.0
    entity player = FDRL_TitanOwner( attacker )
    if ( !IsValidPlayer( player ) || FDRL_Run( player ) == null ) return 1.0
    return FDRL_MonarchCores( FDRL_Run( player ).monarch ) >= FDRL_FULL_REARM_CORE ? FDRL_MONARCH_EXECUTION_RATE : 1.0
}

// Ready borrowed Titan powers that are on cooldown. Powers in use are skipped.
array<string> function FDRL_RearmBorrowedPowers( entity player, var run )
{
    array<string> reset
    var build = run.builds[FDRL_TitanType( player )]
    array ids = FDRL_OrderedAbilityIDs( build )
    float now = Time()
    array<string> powers = FDPowers_RearmCooldowns( player, ids.contains( "ion_flight" ), ids.contains( "legion_wall" ) )
    foreach ( var value in ids )
    {
        string id = expect string( value )
        if ( id == "ion_flight" || id == "legion_wall" )
        {
            if ( powers.contains( id ) ) reset.append( id )
            continue
        }
        if ( "fdrlHeldShield" in player.s && player.s.fdrlHeldShield == id ) continue
        if ( id == "phase_dash" && player.IsPhaseShifted() ) continue
        if ( id == "multi_missiles" )
        {
            // A volley in flight is in use; recharge debt or the post-fire delay is cooldown.
            if ( "fdrlMissileVolley" in player.s ) continue
            table timers = expect table( run.shared.timers )
            bool delayed = "missile_delay" in timers && expect float( timers.missile_delay ) > now
            if ( FDRL_MissileDebt( run.shared ) <= 0.0 && !delayed ) continue
            run.shared.powerReady.multi_missiles <- now
            timers.missile_delay <- now
            reset.append( id )
            continue
        }
        // Builds normally share one cooldown table; update both if an old run split them.
        table ready = expect table( build.powerReady )
        table shared = expect table( run.shared.powerReady )
        bool cooling = false
        if ( id in ready && expect float( ready[id] ) > now ) { ready[id] <- now; cooling = true }
        if ( id in shared && expect float( shared[id] ) > now ) { shared[id] <- now; cooling = true }
        if ( cooling ) reset.append( id )
    }
    return reset
}

// Native Rearm has already refilled dash, ordnance and Energy Siphon. After the
// fifth Core, also refill shields and borrowed powers on cooldown. Electric
// Smoke keeps its native earned charges.
bool function FDRL_MonarchFullRearm( entity player )
{
    if ( GAMETYPE != "fd" || !IsValidPlayer( player ) || !IsAlive( player ) || !player.IsTitan() ) return false
    if ( GetTitanCharacterName( player ) != "vanguard" || FDRL_IsCleanup() ) return false
    var run = FDRL_Run( player )
    entity soul = player.GetTitanSoul()
    if ( run == null || !IsValid( soul ) || FDRL_MonarchCores( run.monarch ) < FDRL_FULL_REARM_CORE ) return false
    if ( "fdrlLastFullRearm" in soul.s && Time() - soul.s.fdrlLastFullRearm < 0.2 ) return false
    soul.s.fdrlLastFullRearm <- Time()
    soul.SetShieldHealth( soul.GetShieldHealthMax() )
    array<string> powers = FDRL_RearmBorrowedPowers( player, run )
    FDRL_SendAbilityHUD( player )
    string list = ""
    foreach ( string id in powers ) list += ( list == "" ? "" : "," ) + id
    print( "[FDRL] Full Rearm powers=" + list )
    return true
}

void function FDRL_MonarchTest()
{
    table run = { seed = 100, monarch = { count = 0, owned = [], scaling = 0 } }
    foreach ( int id in [ 1, 4, 8 ] ) FDRL_MonarchAdvance( run, id )
    FDRL_Check( run.monarch.count == 3 && run.monarch.owned.len() == 3 && run.monarch.scaling == 0, "First three native upgrades retained" )
    FDRL_MonarchAdvance( run, 0 )
    FDRL_Check( run.monarch.count == 3 && run.monarch.owned.len() == 3 && run.monarch.scaling == 0, "Fourth Core keeps the three selected upgrades" )
    FDRL_Check( FDRL_MonarchAdvance( run, 0 ) == 0 && run.monarch.count == 3 && run.monarch.scaling == 0, "Later Cores have no extra upgrade or stat step" )
    string capped = EncodeJSON( run )
    FDRL_MonarchAdvance( run, 0 )
    FDRL_Check( capped == EncodeJSON( run ), "Exhausted uses preserve all progression" )
    local copy = DecodeJSON( capped, true )
    FDRL_MonarchReset( copy, true )
    FDRL_Check( FDRL_JSONEqual(run,copy), "Retry/load cleanup preserves progression" )
    FDRL_MonarchReset( copy, false )
    FDRL_Check( copy.monarch.count == 0 && !copy.monarch.owned.len(), "Real Titan death resets progression" )
    run.monarch.owned.append( 1 )
    FDRL_Check( !FDRL_MonarchValid( run.monarch ), "Duplicate IDs rejected" )
    print( "[FDRL-VERIFY] MONARCH MODEL PASS three selected upgrades, cap, duplicates, death and cleanup/resume copy" )
}
