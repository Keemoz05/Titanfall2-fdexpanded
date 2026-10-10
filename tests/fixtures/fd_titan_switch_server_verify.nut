untyped
global function FDSoloLifecycleVerify_Init
void function FDSoloLifecycleVerify_Init()
{
    thread FDTitanSwitch_ServerRun()
}
void function FDTitanSwitch_CheckPet( entity titan, string type, string weapon )
{
    if ( !IsValid( titan ) || !IsAlive( titan ) ) throw "Fixture Titan lost before check"
    entity soul = titan.GetTitanSoul()
    if ( !IsValid( soul ) || soul.soul.titanLoadout.titanClass != type ) throw "Wrong actual Titan soul class: " + type
    array<entity> weapons = titan.GetMainWeapons()
    if ( !weapons.len() || weapons[0].GetWeaponClassName() != weapon ) throw "Wrong actual Titan weapon: " + weapon
}
string function FDTitanSwitch_Ownership( var run )
{
    table owned
    foreach ( string type, var build in run.builds )
        owned[type] <- { ranks = build.ranks, augments = build.augments, abilityKeys = build.abilityKeys }
    return EncodeJSON( owned )
}
void function FDTitanSwitch_ServerRun()
{
    wait 5.0
    float deadline = Time() + 180.0
    entity player = null
    while ( Time() < deadline )
    {
        foreach ( entity p in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
            if ( GetGameState() == eGameState.Playing && IsAlive( p ) && !p.GetParent() ) player = p
        if ( IsValid( player ) ) break
        wait 0.1
    }
    if ( !IsValid( player ) ) throw "Fixture did not reach Playing"
    local run = FDRL_Run( player )
    run.cash = 777
    SetMoneyForPlayer( player, 777 )
    run.builds.ion.ranks.health = 2
    run.builds.brute4.ranks.health = 3
    run.builds.archon.ranks.health = 4
    run.builds.brute4.augments.append( "shield_gate" )
    // Lifetime markers change when a Titan is destroyed; purchases must survive.
    string ownership = FDTitanSwitch_Ownership( run )
    SetConVarInt( "fd_solo_verify_done", 1 )
    array<string> types = [ "tone", "#DEFAULT_TITAN_6", "ion", "#DEFAULT_TITAN_6", "#DEFAULT_TITAN_1", "vanguard", "#DEFAULT_TITAN_6" ]
    array<string> weapons = [ "mp_titanweapon_sticky_40mm", "mp_titanweapon_brute4_quad_rocket", "mp_titanweapon_particle_accelerator", "mp_titanweapon_brute4_quad_rocket", "mp_titanweapon_archon_arc_cannon", "mp_titanweapon_xo16_vanguard", "mp_titanweapon_brute4_quad_rocket" ]
    entity previous = null
    for ( int stage = 1; stage <= types.len(); stage++ )
    {
        while ( GetConVarInt( "fd_titan_verify_stage" ) != stage && Time() < deadline ) wait 0.1
        if ( GetConVarInt( "fd_titan_verify_stage" ) != stage ) throw "Selection stage timed out"
        string type = types[stage - 1]
        if ( GetActiveTitanLoadout( player ).titanClass != type ) throw "Server selection differs from clicked Titan at stage " + stage + ": actual=" + GetActiveTitanLoadout( player ).titanClass + " ref=" + GetPlayerActiveModdedLoadoutName( player )
        if ( PlayerEarnMeter_GetGoal( player ).ref != GetModdedTitanClassForMods( type ) ) throw "Titan meter retained previous selection at stage " + stage
        if ( IsValid( previous ) )
        {
            FDTitanSwitch_CheckPet( previous, types[stage - 2], weapons[stage - 2] )
            previous.Destroy()
            wait 1.0
        }
        if ( IsValid( player.GetPetTitan() ) ) throw "Fixture previous pet not cleared"
        Point landing = GetTitanReplacementPoint( player, false )
        thread CreateTitanForPlayerAndHotdrop( player, landing )
        float dropDeadline = Time() + 20.0
        while ( !IsValid( player.GetPetTitan() ) && Time() < dropDeadline ) wait 0.1
        previous = player.GetPetTitan()
        wait 4.0
        FDTitanSwitch_CheckPet( previous, type, weapons[stage - 1] )
        if ( run.cash != 777 || GetPlayerMoney( player ) != 777 || FDTitanSwitch_Ownership( run ) != ownership ) throw "Switch changed cash or per-Titan purchases"
        print( "[FDSOLO-VERIFY] PASS mid-run stage " + stage + " actual hotdrop " + type + " / " + weapons[stage - 1] + "; previous Titan and builds retained" )
        SetConVarInt( "fd_solo_verify_done", stage + 1 )
    }
    for ( int i = 0; i < 80; i++ ) print( "[FDSOLO-VERIFY] Titan server flush " + i )
}
