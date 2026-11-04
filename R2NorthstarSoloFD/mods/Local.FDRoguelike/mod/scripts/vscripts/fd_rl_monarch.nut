untyped

global function FDRL_MonarchCore
global function FDRL_MonarchRestore
global function FDRL_MonarchAdvance
global function FDRL_MonarchValid
global function FDRL_MonarchSnapshotValid
global function FDRL_MonarchSoulDied
global function FDRL_MonarchReset
global function FDRL_MonarchTest

bool function FDRL_MonarchValid( var m )
{
    if ( typeof m != "table" || typeof m.count != "int" || m.count < 0 || m.count > 9 || typeof m.scaling != "int" || m.scaling != 0 || typeof m.owned != "array" || m.owned.len() > 9 ) return false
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
    if ( m.count >= 3 && m.owned.len() == 9 ) return 0
    int id = nativeID
    if ( m.count >= 3 )
    {
        array remaining
        for ( int choice = 1; choice <= 9; choice++ ) if ( !m.owned.contains( choice ) ) remaining.append( choice )
        id = remaining.len() ? expect int( remaining[FDRL_NextRandom( run, remaining.len() )] ) : 0
    }
    if ( id > 0 && !m.owned.contains( id ) ) m.owned.append( id )
    else id = 0
    if ( m.count < 3 || id > 0 ) m.count = minint(9,expect int(m.count)+1)
    return id
}

void function FDRL_MonarchReset( var run, bool cleanup )
{
    if ( !cleanup ) run.monarch = { count = 0, owned = [], scaling = 0 }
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
    foreach ( string mod in old ) if ( !remove.contains( mod ) ) mods.append( mod )
    foreach ( string mod in add ) if ( !mods.contains( mod ) ) mods.append( mod )
    if ( EncodeJSON( { items = old } ) != EncodeJSON( { items = mods } ) )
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
    FDRL_MonarchDetect( titan, m )
    m.count = minint(9,expect int(m.count))
    m.scaling = 0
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
    FDRL_MonarchMods( titan.GetOffhandWeapon( OFFHAND_LEFT ), [ "energy_transfer", "energy_field", "energy_field_energy_transfer" ], siphonMods )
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
                titan.SetHealth( minint( health, titan.GetMaxHealth() ) )
                soul.SetShieldHealth( minint( shield, soul.GetShieldHealthMax() ) )
            }
        }
        else if ( !( "fdrlSuperiorNPC" in soul.s ) )
        {
            titan.SetMaxHealth( titan.GetMaxHealth() + VANGUARD_CORE8_HEALTH_AMOUNT )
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
    int tier = expect int( run.monarch.count )
    array<int> passives = [ ePassives.PAS_VANGUARD_CORE1, ePassives.PAS_VANGUARD_CORE2, ePassives.PAS_VANGUARD_CORE3, ePassives.PAS_VANGUARD_CORE4, ePassives.PAS_VANGUARD_CORE5, ePassives.PAS_VANGUARD_CORE6, ePassives.PAS_VANGUARD_CORE7, ePassives.PAS_VANGUARD_CORE8, ePassives.PAS_VANGUARD_CORE9 ]
    int selected = 0
    if ( tier < 3 )
        for ( int i = tier * 3; i < tier * 3 + 3; i++ )
            if ( SoulHasPassive( soul, passives[i] ) ) { selected = i + 1; break }
    int id = FDRL_MonarchAdvance( run, selected )
    FDRL_MonarchRestore( titan, run )
    if ( id == 1 && titan.GetMainWeapons().len() )
    {
        entity primary = titan.GetMainWeapons()[0]
        primary.SetWeaponPrimaryClipCount( minint( primary.GetWeaponPrimaryClipCountMax(), primary.GetWeaponPrimaryClipCount() + 10 ) )
    }
    FDRL_Apply( player )
    // Every normal use refills shields, even after all upgrades are owned.
    soul.SetShieldHealth( soul.GetShieldHealthMax() )
    if ( id > 0 ) Remote_CallFunction_NonReplay( player, "ServerCallback_VanguardUpgradeMessage", id )
    FDRL_Message( player, "Monarch: " + run.monarch.owned.len() + "/9 native upgrades; shields refilled" )
    return true
}

void function FDRL_MonarchTest()
{
    table run = { seed = 100, monarch = { count = 0, owned = [], scaling = 0 } }
    foreach ( int id in [ 1, 4, 8 ] ) FDRL_MonarchAdvance( run, id )
    FDRL_Check( run.monarch.count == 3 && run.monarch.owned.len() == 3 && run.monarch.scaling == 0, "First three native upgrades retained" )
    FDRL_MonarchAdvance( run, 0 )
    FDRL_Check( run.monarch.count == 4 && run.monarch.owned.len() == 4 && run.monarch.scaling == 0, "Fourth use grants a new upgrade without scaling" )
    while ( run.monarch.count < 9 ) FDRL_MonarchAdvance( run, 0 )
    FDRL_Check( run.monarch.owned.len() == 9 && run.monarch.scaling == 0 && FDRL_MonarchValid( run.monarch ), "Nine unique upgrades after nine uses" )
    FDRL_Check( FDRL_MonarchAdvance( run, 0 ) == 0 && run.monarch.count == 9 && run.monarch.scaling == 0, "Pool exhaustion has no progression or stat step" )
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
    print( "[FDRL-VERIFY] MONARCH MODEL PASS uses 3/4/9, exhaustion, cap, duplicates, death and cleanup/resume copy" )
}
