global function FDRL_TestSelectionModel
global function FDRL_TestSelectionStats
global function FDRL_TestSecondWind

void function FDRL_TestSecondWind( entity titan )
{
    entity soul = titan.GetTitanSoul()
    int health = titan.GetHealth()
    soul.SetShieldHealth( 0 )
    FDRL_SecondWindRepair( soul )
    FDSelectionCheck( soul.GetShieldHealth() == soul.GetShieldHealthMax() && titan.GetHealth() == health, "Second Wind refills native shields without healing health" )
    soul.SetShieldHealth( 100 )
    FDRL_SecondWindRepair( soul )
    FDSelectionCheck( soul.GetShieldHealth() == 100, "Duplicate core callback cannot refill shields twice" )
    soul.s.fdrlLastRepair = Time() - 2.0
    FDRL_SecondWindRepair( soul )
    FDSelectionCheck( soul.GetShieldHealth() == soul.GetShieldHealthMax(), "Later core activation refills partially depleted shields" )
    soul.s.fdrlCoreSerial <- 101
    soul.SetShieldHealth( 0 )
    FDRL_SecondWindRepair( soul )
    FDSelectionCheck( soul.GetShieldHealth() == soul.GetShieldHealthMax(), "Core serial identifies a real activation" )
    soul.SetShieldHealth( 100 )
    FDRL_SecondWindRepair( soul )
    FDSelectionCheck( soul.GetShieldHealth() == 100, "Same core serial cannot refill twice" )
    soul.s.fdrlCoreSerial = 102
    FDRL_SecondWindRepair( soul )
    FDSelectionCheck( soul.GetShieldHealth() == soul.GetShieldHealthMax(), "A rapid Encore activation still receives Second Wind" )
}

void function FDRL_TestSelectionModel()
{
    FDRL_TestAugmentRevision()
    table doc = FDRL_NewDocument( "solo" )
    FDSelectionCheck( doc.run.defender == "", "Fresh defender waits for run initialization" )
    array<string> rolled
    string existingDefender = file.teamDefender
    for ( int seed = 0; seed < 100; seed++ )
    {
        // Each seed models a fresh team, rather than another player on the same team.
        file.teamDefender = ""
        table r = FDRL_NewRun()
        r.seed = seed
        string type = FDRL_EnsureDefender( r )
        FDSelectionCheck( FDRL_NATIVE_TYPES.contains( type ), "Defender native pool only" )
        if ( !rolled.contains( type ) ) rolled.append( type )
        int state = expect int( r.seed )
        FDSelectionCheck( FDRL_EnsureDefender( r ) == type && r.seed == state, "Replacement/retry does not reroll or advance seed" )
        table restored = DecodeJSON( EncodeJSON( r ), true )
        FDSelectionCheck( FDRL_EnsureDefender( restored ) == type && restored.seed == state, "Resume retains defender" )
        table teammate = FDRL_NewRun()
        int teammateSeed = expect int( teammate.seed )
        FDSelectionCheck( FDRL_EnsureDefender( teammate ) == type && teammate.seed == teammateSeed, "Another player retains the team's defender without reroll" )
    }
    file.teamDefender = existingDefender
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
    FDSelectionCheck( FDRL_Validate( doc, "solo" ) && doc.version == FDRL_SAVE_VERSION && doc.run.defender == "" && doc.run.builds.archon.ranks.reload == 0 && doc.run.builds.ion.ranks.reload == 4, "Old Ion placeholder migrates; existing purchases survive" )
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
        FDSelectionCheck( FDRL_Validate( old, "solo" ) && old.version == FDRL_SAVE_VERSION, "Legacy checkpoint migration " + version )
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
    ion.augments = [ "shield_gate", "legion_wall", "field_repair" ]
    FDRL_AssignAbilityKey( ion, "legion_wall" )
    FDSelectionCheck( FDRL_CategoryStep( ion, "Defense" ) == 2 && FDRL_CategoryBonus( 4 ) == 0.10, "Three installed Defense entries use two milestone; four bonus stays defined" )
    FDSelectionCheck( FDRL_Category( "legion_wall" ) == "Defense" && FDRL_Category( "titanless" ) == "Firepower", "Logical categories" )
    ion.ranks.reload = 4
    doc.run.claimed = 0
    doc.run.cash = 87
    doc.run.monarch = { count = 4, owned = [ 1,4,8,2 ], scaling = 1 }
    table restored = DecodeJSON( EncodeJSON( doc ), true )
    FDSelectionCheck( FDRL_Validate( restored, "solo" ) && !( "reserveUsed" in restored.run.builds.ion ) && restored.run.builds.ion.abilityKeys.legion_wall == 1, "Current schema keys round trip without Reserve state" )
    string before = EncodeJSON( doc.run )
    FDRL_Prepare( doc.run, 0 )
    FDSelectionCheck( before == EncodeJSON( doc.run ), "Retry preserves offers, cash, ranks and keys" )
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
        FDSelectionCheck( FDRL_Validate( old, "solo" ) && old.version == FDRL_SAVE_VERSION, "Migration from schema " + version )
        local b = old.run.builds.ion
        FDSelectionCheck( b.augments.len() == 3 && b.ranks.reload == 4 && b.free[0] == "shield_gate" && b.free[1] == "cash" && b.free[2] == "second_wind" && b.sale == "cash", "Migration removes retired IDs while preserving valid content/ranks/card positions" )
        FDSelectionCheck( !( "reserveUsed" in b ) && !( "reserveLifetime" in b ) && b.abilityKeys.legion_wall == 1 && old.run.claimed == 0 && old.run.cash == 87 && old.run.monarch.count == 4, "Migration retains markers, cash, Monarch and keys; removes Reserve state" )
        if ( version == 4 ) FDSelectionCheck( old.run.seed == seed, "Schema four migration does not reroll" )
    }
    foreach ( int version in [ 5,6 ] )
    {
        table old = DecodeJSON( EncodeJSON( doc ), true )
        old.version = version
        old.run.builds.ion.augments.append( "emergency_reserve" )
        old.run.builds.ion.reserveUsed <- true
        old.run.builds.ion.reserveLifetime <- 7
        old.run.builds.ion.free = [ "second_wind", "emergency_reserve", "shield_gate" ]
        old.run.builds.ion.sale = "emergency_reserve"
        int seed = expect int( old.run.seed )
        FDSelectionCheck( FDRL_Validate( old, "solo" ) && old.version == FDRL_SAVE_VERSION, "Recent schema migration " + version )
        local b = old.run.builds.ion
        FDSelectionCheck( !b.augments.contains( "emergency_reserve" ) && b.free[0] == "second_wind" && b.free[1] == "cash" && b.free[2] == "shield_gate" && b.sale == "cash", "Reserve ownership and stale offers retired in place" )
        FDSelectionCheck( !( "reserveUsed" in b ) && !( "reserveLifetime" in b ) && old.run.seed == seed && old.run.cash == 87 && old.run.claimed == 0 && b.ranks.reload == 4 && old.run.monarch.count == 4, "Retirement preserves seed/economy/reward/ranks/Monarch" )
    }
    FDSelectionCheck( FDRL_POOL.len() == 33 && !FDRL_POOL.contains( "emergency_reserve" ) && !FDRL_Compatible( "emergency_reserve", "ion", ion ), "Reserve absent from rewards and incompatible with stale grants" )
    table schemaSeven = DecodeJSON( EncodeJSON( doc ), true )
    schemaSeven.version = 7
    foreach ( type, b in schemaSeven.run.builds )
    {
        delete b.lastStandUsed
        delete b.coreCharge
        delete b.encoreReady
    }
    FDSelectionCheck( FDRL_Validate( schemaSeven, "solo" ) && schemaSeven.version == 8 && !schemaSeven.run.builds.ion.lastStandUsed && schemaSeven.run.builds.ion.coreCharge == 0.0 && !schemaSeven.run.builds.ion.encoreReady, "Schema seven gains valid lifeline/core defaults without rerolling" )
    table all = FDRL_NewRun()
    foreach ( string id in FDRL_POOL )
    {
        if ( FDRL_Category( id ) == "Pilot" ) continue
        all.builds.ion.augments.append( id )
        FDRL_AssignAbilityKey( all.builds.ion, id )
    }
    FDSelectionCheck( all.builds.ion.abilityKeys.len() == 12 && FDRL_ValidAbilityKeys( all.builds.ion ), "All twelve active powers fit stable direct and Shift keys" )
    FDSelectionCheck( FDRL_KeyLabel( 10 ) == "Shift+1" && FDRL_KeyLabel( 18 ) == "Shift+9", "Overflow key labels" )
    foreach ( string combo in [ "movement_demon", "cloak_phase", "pulse_holo" ] )
    {
        table pilot = FDRL_NewRun()
        FDRL_Prepare( pilot, 0 )
        pilot.builds.ion.free = [ combo, "battery_raider", "second_wind" ]
        FDSelectionCheck( FDRL_GrantPilotAugment( pilot, combo ), "Pilot combo grant " + combo )
        foreach ( string other in [ "movement_demon", "cloak_phase", "pulse_holo" ] )
            FDSelectionCheck( !FDRL_OfferEligible( pilot, "ion", other ) && !FDRL_GrantPilotAugment( pilot, other ), "One combo limit on offers and stale grants" )
        FDSelectionCheck( FDRL_GrantPilotAugment( pilot, "battery_raider" ) && pilot.pilotAugments.len() == 2 && pilot.builds.ion.augments.len() == 0, "Passive ownership is separate from combo and Titan categories" )
        pilot.titanless = true
        FDSelectionCheck( !FDRL_OfferEligible( pilot, "ion", "last_stand" ), "Titanless blocks Titan effects" )
        pilot.builds.ion.lastStandUsed = true
        pilot.builds.ion.coreCharge = 4.25
        pilot.builds.ion.encoreReady = true
        string retained = EncodeJSON( pilot )
        FDRL_Prepare( pilot, 0 )
        FDSelectionCheck( retained == EncodeJSON( pilot ), "Pilot ownership, offers, spent lifeline and stored cores survive retry" )
    }
    table freshPilot = FDRL_NewRun()
    freshPilot.titanless = true
    FDSelectionCheck( FDRL_OfferEligible( freshPilot, "ion", "movement_demon" ), "Titanless keeps active Pilot rewards" )
    print( "[FDAUG-VERIFY] PASS 33 catalog offers; retired Reserve; compatibility; category bonuses; Shift keys; one Pilot combo; schema 8 migration; no retry refresh; cash/ranks/Monarch retention" )
}
