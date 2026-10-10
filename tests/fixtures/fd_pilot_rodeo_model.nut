void function FDRL_TestPilotRodeo()
{
    local doc = FDRL_NewDocument( "rodeo-fixture" )
    local r = doc.run
    foreach ( string type in FDRL_TYPES )
    {
        if ( !FDRL_Eligible( r, type ).contains( "battery_raider" ) ) throw "Missing pilot offer: " + type
        r.builds[type].free = [ "battery_raider", "shield_gate", "cash" ]
        r.builds[type].sale = "battery_raider"
    }
    r.titanless = true
    array eligible = FDRL_Eligible( r, "ion" )
    if ( eligible.len() != 1 || eligible[0] != "battery_raider" ) throw "Titanless must keep only pilot eligibility"
    int seed = expect int( r.seed )
    if ( !FDRL_GrantPilotAugment( r, "battery_raider" ) ) throw "Pilot grant failed"
    if ( FDRL_GrantPilotAugment( r, "battery_raider" ) || r.pilotAugments.len() != 1 ) throw "Duplicate pilot grant"
    if ( r.seed != seed || r.claimed != -1 || r.prepared != -1 ) throw "Pilot grant reset reward markers"
    foreach ( string type in FDRL_TYPES )
    {
        if ( FDRL_OfferEligible( r, type, "battery_raider" ) || FDRL_Eligible( r, type ).len() ) throw "Owned pilot offer still eligible"
        if ( r.builds[type].free[0] != "cash" || r.builds[type].free[1] != "shield_gate" || r.builds[type].sale != "cash" ) throw "Shared stale offers not removed in place"
        if ( r.builds[type].augments.len() || FDRL_CategoryStep( r.builds[type], "Firepower" ) ) throw "Pilot ownership leaked into Titan milestones"
    }
    r.titanless = false
    if ( !FDRL_Eligible( r, "archon" ).contains( "legion_wall" ) || FDRL_Eligible( r, "archon" ).contains( "battery_raider" ) ) throw "Type switch lost ownership"
    if ( !FDRL_Validate( DecodeJSON( EncodeJSON( doc ), true ), "rodeo-fixture" ) ) throw "Pilot ownership document invalid"
    local legacy = FDRL_NewDocument( "legacy" )
    legacy.version = 5
    delete legacy.run.pilotAugments
    legacy.run.builds.ion.ranks.reload = 7
    legacy.run.builds.ion.free = [ "legion_wall", "cash", "shield_gate" ]
    if ( !FDRL_Validate( legacy, "legacy" ) || legacy.version != FDRL_SAVE_VERSION || legacy.run.pilotAugments.len() || legacy.run.builds.ion.ranks.reload != 7 || legacy.run.builds.ion.free[0] != "legion_wall" ) throw "Schema 5 migration lost state"
    if ( FDRL_NewDocument( "fresh" ).run.pilotAugments.len() ) throw "New run retains pilot ownership"
    if ( FDRL_LOCAL_CHECKPOINTS_ENABLED ) throw "Checkpoint pause changed"
    print( "[FDRODEO-VERIFY] PASS nine chassis/Titanless offers, single pilot grant, shared stale offers, milestones, type retention, fresh run, schema migration, checkpoint pause" )
}
