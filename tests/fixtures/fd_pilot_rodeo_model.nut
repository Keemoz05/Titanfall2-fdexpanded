void function FDRL_TestPilotRodeo()
{
    local r = FDRL_NewRun()
    foreach ( string type in FDRL_TYPES )
        if ( !FDRL_Eligible( r, type ).contains( "battery_raider" ) ) throw "Missing Pilot offer " + type
    r.titanless = true
    r.pilotAugments = [ "titanless" ]
    r.reward.cards = [ "battery_raider", "shield_gate", "cash" ]
    r.reward.revisions = [ 1,1,1 ]
    if ( !FDRL_GrantPilotAugment( r, "battery_raider" ) || FDRL_GrantPilotAugment( r, "battery_raider" ) ) throw "Pilot passive duplicate guard"
    if ( r.reward.cards[0] != "cash" || r.reward.cards[1] != "cash" || r.reward.revisions[0] != 2 ) throw "Invalid owned/Titanless cards replaced with revision"
    foreach ( string type in FDRL_TYPES )
        if ( FDRL_OfferEligible( r, type, "battery_raider" ) || FDRL_CategoryStep( r.builds[type], "Firepower" ) != 0 ) throw "Passive ownership/count separation"
    if ( FDRL_Eligible( r, "ion" ).len() != 3 ) throw "Titanless still offers three Pilot combos"
    if ( FDRL_NewRun().pilotAugments.len() || FDRL_LOCAL_CHECKPOINTS_ENABLED ) throw "Fresh run/save pause"
    print( "[FDRODEO-VERIFY] PASS shared Pilot passive eligibility, duplicate guard, card revisions, category separation and paused saving" )
}
