global function FDRL_TestSelectionModel
global function FDRL_TestSelectionStats

void function FDRL_TestSelectionModel()
{
    FDRL_TestAugmentRevision()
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
    FDSelectionCheck( FDRL_Validate( doc, "solo" ) && doc.version == 5 && doc.run.defender == "" && doc.run.builds.archon.ranks.reload == 0 && doc.run.builds.ion.ranks.reload == 4, "Old Ion placeholder migrates; existing purchases survive" )
    FDSelectionCheck( doc.run.builds.archon.free.len() == 3 && nativeOffers == EncodeJSON( { cards = doc.run.builds.ion.free } ), "Migration fills custom offers without refreshing native offers" )
    doc.run.builds.archon.augments.append( "shield_gate" )
    doc.run.builds.brute4.ranks.reload = 6
    FDSelectionCheck( doc.run.builds.ion.augments.len() == 0 && doc.run.builds.northstar.ranks.reload == 0 && doc.run.builds.archon.ranks.reload == 0, "Custom builds are separate from base chassis and each other" )
    FDRL_Prepare( doc.run, 0 )
    FDSelectionCheck( doc.run.builds.archon.free.len() == 3 && doc.run.builds.brute4.free.len() == 3, "Custom reward offers generated" )
    FDSelectionCheck( FDRL_Compatible( "ion_flight", "archon", doc.run.builds.archon ), "Archon can borrow Flight using its custom identity" )
    foreach ( int version in [ 1, 2 ] )
    {
        table old = FDRL_NewDocument( "solo" )
        old.version = version
        delete old.run.builds.archon
        delete old.run.builds.brute4
        delete old.run.customLoadout
        foreach ( string nativeType in FDRL_NATIVE_TYPES )
        {
            old.run.builds[nativeType].reserveWave <- -1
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
        FDSelectionCheck( FDRL_Validate( old, "solo" ) && old.version == 5, "Legacy checkpoint migration " + version )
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
}

void function FDRL_TestAugmentRevision()
{
    table doc = FDRL_NewDocument( "solo" )
    FDRL_Prepare( doc.run, 0 )
    foreach ( string type in FDRL_TYPES )
    {
        local b = doc.run.builds[type]
        FDSelectionCheck( b.free.len() == 3, "Three cards for every Titan type" )
        foreach ( id in b.free ) FDSelectionCheck( !FDRL_RETIRED.contains( expect string( id ) ), "No retired rewards" )
        FDSelectionCheck( FDRL_Compatible( "ion_flight", type, b ) == ( type != "northstar" ), "Flight eligibility " + type )
        FDSelectionCheck( FDRL_Compatible( "legion_wall", type, b ), "Wall eligibility " + type )
        FDSelectionCheck( !FDRL_Compatible( "field_repair", type, b ) && !FDRL_Compatible( "afterburner", type, b ), "Prerequisites before ownership" )
        b.augments = [ "legion_wall", "ion_flight" ]
        FDRL_AssignAbilityKey( b, "legion_wall" )
        FDRL_AssignAbilityKey( b, "ion_flight" )
        FDRL_AssignAbilityKey( b, "legion_wall" )
        FDSelectionCheck( b.abilityKeys.legion_wall == 1 && b.abilityKeys.ion_flight == 2 && FDRL_ValidAbilityKeys( b ), "Acquisition order assigns stable next-free keys" )
        FDSelectionCheck( FDRL_Compatible( "field_repair", type, b ) && FDRL_Compatible( "afterburner", type, b ) == ( type != "northstar" ), "Owned prerequisites " + type )
        b.augments = []
        b.abilityKeys = {}
    }
    local ion = doc.run.builds.ion
    ion.augments = [ "emergency_reserve", "shield_gate", "legion_wall", "field_repair" ]
    FDRL_AssignAbilityKey( ion, "legion_wall" )
    FDSelectionCheck( FDRL_CategoryStep( ion, "Defense" ) == 4 && FDRL_CategoryBonus( 4 ) == 0.10, "Four selected Defense entries retain category bonus" )
    FDSelectionCheck( FDRL_Category( "legion_wall" ) == "Defense" && FDRL_Category( "titanless" ) == "Firepower", "Logical categories" )
    ion.reserveUsed = true
    ion.reserveLifetime = 7
    ion.ranks.reload = 4
    doc.run.claimed = 0
    doc.run.cash = 87
    doc.run.monarch = { count = 4, owned = [ 1,4,8,2 ], scaling = 1 }
    table restored = DecodeJSON( EncodeJSON( doc ), true )
    FDSelectionCheck( FDRL_Validate( restored, "solo" ) && restored.run.builds.ion.reserveUsed && restored.run.builds.ion.reserveLifetime == 7 && restored.run.builds.ion.abilityKeys.legion_wall == 1, "Schema five lifetime and keys round trip" )
    string before = EncodeJSON( doc.run )
    FDRL_Prepare( doc.run, 0 )
    FDSelectionCheck( before == EncodeJSON( doc.run ), "Retry preserves offers, cash, ranks, lifetime and keys" )
    restored.run.builds.ion.abilityKeys.field_repair <- 2
    FDSelectionCheck( !FDRL_Validate( restored, "solo" ), "Passive key mapping rejected" )
    restored = DecodeJSON( EncodeJSON( doc ), true )
    restored.run.builds.ion.augments.append( "ion_flight" )
    restored.run.builds.ion.abilityKeys.ion_flight <- 1
    FDSelectionCheck( !FDRL_Validate( restored, "solo" ), "Duplicate key mapping rejected" )
    foreach ( int version in [ 1,2,3,4 ] )
    {
        table old = DecodeJSON( EncodeJSON( doc ), true )
        old.version = version
        foreach ( string type in FDRL_TYPES )
        {
            local b = old.run.builds[type]
            b.reserveWave <- type == "ion" ? 0 : -1
            delete b.reserveUsed
            delete b.reserveLifetime
            delete b.abilityKeys
            if ( version == 1 )
            {
                delete b.ranks.ability
                delete b.ranks.dash_recharge
            }
            if ( version < 3 ) delete b.reserveWave
        }
        if ( version < 4 )
        {
            delete old.run.builds.archon
            delete old.run.builds.brute4
            delete old.run.customLoadout
        }
        if ( version == 1 )
        {
            old.run.pilotRanks.health <- 3
            delete old.run.pilotRanks.tactical
        }
        old.run.builds.ion.augments.extend( FDRL_RETIRED )
        old.run.builds.ion.free = [ "shield_gate", "rapid_loader", "second_wind" ]
        old.run.builds.ion.sale = "core_dynamo"
        int seed = expect int( old.run.seed )
        FDSelectionCheck( FDRL_Validate( old, "solo" ) && old.version == 5, "Migration from schema " + version )
        local b = old.run.builds.ion
        FDSelectionCheck( b.augments.len() == 4 && b.ranks.reload == 4 && b.free[0] == "shield_gate" && b.free[1] == "cash" && b.free[2] == "second_wind" && b.sale == "cash", "Migration removes retired IDs while preserving valid content/ranks/card positions" )
        FDSelectionCheck( b.reserveUsed == ( version >= 3 ) && b.abilityKeys.legion_wall == 1 && old.run.claimed == 0 && old.run.cash == 87 && old.run.monarch.count == 4, "Migration retains markers, cash, Monarch, keys and legacy consumption" )
        if ( version == 4 ) FDSelectionCheck( old.run.seed == seed, "Schema four migration does not reroll" )
    }
    print( "[FDAUG-VERIFY] PASS catalog-only offers; compatibility; category bonuses; stable keys; schemas 1-5; no retry refresh; cash/ranks/Monarch retention" )
}
