global function FDRL_TestSelectionModel
global function FDRL_TestSelectionStats

void function FDRL_TestSelectionModel()
{
    table doc = FDRL_NewDocument( "solo" )
    FDSelectionCheck( doc.run.defender == "", "Fresh defender waits for run initialization" )
    array<string> rolled
    for ( int seed = 0; seed < 100; seed++ )
    {
        table r = FDRL_NewRun()
        r.seed = seed
        string type = FDRL_EnsureDefender( r )
        FDSelectionCheck( FDRL_NATIVE_TYPES.contains( type ), "Defender native pool only" )
        if ( !rolled.contains( type ) ) rolled.append( type )
        int state = expect int( r.seed )
        FDSelectionCheck( FDRL_EnsureDefender( r ) == type && r.seed == state, "Replacement/retry does not reroll or advance seed" )
        table restored = DecodeJSON( EncodeJSON( r ), true )
        FDSelectionCheck( FDRL_EnsureDefender( restored ) == type && restored.seed == state, "Resume retains defender" )
    }
    FDSelectionCheck( rolled.len() == 7, "All seven defender outcomes reachable" )
    doc.run.defender = "vanguard"
    FDSelectionCheck( FDRL_Validate( doc, "solo" ), "Monarch defender validates" )
    doc.run.defender = "archon"
    FDSelectionCheck( !FDRL_Validate( doc, "solo" ), "Custom Titans excluded from defender pool" )
    doc.run.defender = "ion"
    FDRL_Prepare( doc.run, 0 )
    string nativeOffers = EncodeJSON( { cards = doc.run.builds.ion.free } )
    doc.version = 3
    delete doc.run.builds.archon
    delete doc.run.builds.brute4
    delete doc.run.customLoadout
    doc.run.builds.ion.ranks.reload = 4
    doc.run.monarch.count = 0
    FDSelectionCheck( FDRL_Validate( doc, "solo" ) && doc.version == 4 && doc.run.defender == "" && doc.run.builds.archon.ranks.reload == 0 && doc.run.builds.ion.ranks.reload == 4, "Old Ion placeholder migrates; existing purchases survive" )
    FDSelectionCheck( doc.run.builds.archon.free.len() == 3 && nativeOffers == EncodeJSON( { cards = doc.run.builds.ion.free } ), "Migration fills custom offers without refreshing native offers" )
    doc.run.builds.archon.augments.append( "shield_gate" )
    doc.run.builds.brute4.ranks.reload = 6
    FDSelectionCheck( doc.run.builds.ion.augments.len() == 0 && doc.run.builds.northstar.ranks.reload == 0 && doc.run.builds.archon.ranks.reload == 0, "Custom builds are separate from base chassis and each other" )
    FDRL_Prepare( doc.run, 0 )
    FDSelectionCheck( doc.run.builds.archon.free.len() == 3 && doc.run.builds.brute4.free.len() == 3, "Custom reward offers generated" )
    FDSelectionCheck( !FDRL_Compatible( "ion_flight", "archon", doc.run.builds.archon ), "Archon cannot borrow Ion-only flight through base identity" )
    foreach ( int version in [ 1, 2 ] )
    {
        table old = FDRL_NewDocument( "solo" )
        old.version = version
        delete old.run.builds.archon
        delete old.run.builds.brute4
        delete old.run.customLoadout
        foreach ( string nativeType in FDRL_NATIVE_TYPES )
        {
            delete old.run.builds[nativeType].reserveWave
            if ( version == 1 )
            {
                delete old.run.builds[nativeType].ranks.ability
                delete old.run.builds[nativeType].ranks.dash_recharge
            }
        }
        if ( version == 1 )
        {
            old.run.pilotRanks.health <- 3
            delete old.run.pilotRanks.tactical
        }
        FDSelectionCheck( FDRL_Validate( old, "solo" ) && old.version == 4, "Legacy checkpoint migration " + version )
        if ( version == 1 ) FDSelectionCheck( old.run.pilotRanks.tactical == 3, "Legacy pilot tactical rank retained" )
    }
    foreach ( string type in [ "#DEFAULT_TITAN_1", "#DEFAULT_TITAN_6" ] )
    {
        table checkpoint = FDRL_NewDocument( "solo" )
        frameworkPersistentTitanLoadout loadout = FDFW_DefaultLoadout( type )
        loadout.fileName = "T_LOADOUT_0.json"
        checkpoint.run.customLoadout = FDFW_Snapshot( loadout )
        checkpoint.run.equipped = FDFW_Type( type )
        checkpoint.run.defender = "ronin"
        checkpoint.run.builds[checkpoint.run.equipped].ranks.reload = 7
        table restored = DecodeJSON( EncodeJSON( checkpoint ), true )
        FDSelectionCheck( FDRL_Validate( restored, "solo" ) && restored.run.defender == "ronin" && restored.run.builds[restored.run.equipped].ranks.reload == 7, "Complete custom checkpoint JSON round trip" )
        restored.run.customLoadout.fileName = "../bad.json"
        FDSelectionCheck( !FDRL_Validate( restored, "solo" ), "Malformed custom checkpoint rejected" )
    }
    print( "[FDSELECT-VERIFY] PASS model: seven outcomes; death/retry/resume retention; schema-3 migration; custom per-type ranks/offers" )
}

void function FDRL_TestSelectionStats( entity titan )
{
    if ( FDRL_NATIVE_TYPES.contains( FDRL_TitanType( titan ) ) )
    {
        FDRL_TestRetryHealth( titan )
        return
    }
    table ranks = expect table( FDRL_NewRun().builds.ion.ranks )
    ranks.ability = 10
    ranks.reload = 10
    FDRL_ApplyEntityStats( titan, ranks, "" )
    foreach ( int slot in [ OFFHAND_SPECIAL, OFFHAND_ORDNANCE, OFFHAND_ANTIRODEO ] )
        FDSelectionCheck( titan.GetOffhandWeapon( slot ).HasMod( "fdrl_cd_titan_10" ), "Production stat path covers all three ability slots" )
    FDSelectionCheck( titan.GetMainWeapons()[0].HasMod( "fdrl_reload_10" ), "Production stat path applies custom reload rank" )
    ranks.ability = 0
    ranks.reload = 0
    FDRL_ApplyEntityStats( titan, ranks, "" )
    foreach ( int slot in [ OFFHAND_SPECIAL, OFFHAND_ORDNANCE, OFFHAND_ANTIRODEO ] )
        FDSelectionCheck( !titan.GetOffhandWeapon( slot ).HasMod( "fdrl_cd_titan_10" ), "Production stat path removes old custom cooldown rank" )

    FDRL_TestRetryHealth( titan )
}

void function FDRL_TestRetryHealth( entity titan )
{
    table ranks = expect table( FDRL_NewRun().builds.ion.ranks )
    // Native entities exercise upgraded capacity and the one-time retry exception.
    entity soul = titan.GetTitanSoul()
    int nativeHealth = titan.GetMaxHealth()
    ranks.health = 3
    ranks.shield = 2
    titan.SetHealth( 1234 )
    soul.SetShieldHealth( 123 )
    FDRL_ApplyEntityStats( titan, ranks, "" )
    FDSelectionCheck( titan.GetMaxHealth() == int( nativeHealth * 1.6 ), "Retry capacity includes purchased health ranks" )
    FDRL_RefillRetryTitan( titan, titan )
    FDSelectionCheck( titan.GetHealth() == 1234 && soul.GetShieldHealth() == 123, "Ordinary stat refresh does not heal" )

    file.retryTitanHealth[titan] <- true
    file.cleanup = true
    FDRL_RefillRetryTitan( titan, titan )
    FDSelectionCheck( titan.GetHealth() == 1234 && titan in file.retryTitanHealth, "Cleanup cannot consume retry refill" )
    file.cleanup = false
    FDRL_RefillRetryTitan( titan, titan )
    FDSelectionCheck( titan.GetHealth() == titan.GetMaxHealth() && soul.GetShieldHealth() == soul.GetShieldHealthMax(), "Retry restores full upgraded health/shields" )
    FDSelectionCheck( !( titan in file.retryTitanHealth ), "Retry refill consumed once" )
    titan.SetHealth( 1234 )
    soul.SetShieldHealth( 123 )
    FDRL_ApplyEntityStats( titan, ranks, "" )
    FDRL_RefillRetryTitan( titan, titan )
    FDSelectionCheck( titan.GetHealth() == 1234 && soul.GetShieldHealth() == 123, "Later damage stays after retry refill" )
    print( "[FDSELECT-VERIFY] PASS retry refill type=" + FDRL_TitanType( titan ) + " full upgraded health/shields; one-time; ordinary refresh preserves damage" )
}
