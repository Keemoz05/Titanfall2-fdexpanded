
global function FDRL_TestNativeTab
global function FDRL_TestNativeTabDelayed
void function FDRL_TestNativeTab() {}
void function FDRL_TestNativeTabDelayed()
{
    if ( !file.ready || GetGameState() >= eGameState.Postmatch ) throw "Native Tab is not ready"
    string pending = file.pending
    file.pending = ""
    print( "[FDUI-VERIFY] STAGE native Tab ready" )
    FDRL_TabState( EncodeJSON( { augments = [ "ion_flight", "second_wind" ],
        ownedAugments = [ "ion_flight", "shield_gate", "second_wind" ], pilotAugments = [ "triple_jump" ],
        abilityKeys = { ion_flight = 2 }, type = "archon" } ) )
    if ( file.augments.len() != 4 ) throw "Tab owned build missing"
    FDRL_TabShow()
    if ( !Hud_IsVisible( file.icons[3] ) || Hud_IsVisible( file.icons[4] ) ) throw "Tab icon ownership mismatch"
    // Inactive augments are grayed (with a title legend) instead of a long name suffix.
    if ( !FDRL_TabInactive( file.augments[2] ) || FDRL_TabInactive( file.augments[1] ) || Hud_GetUTF8Text( file.title ).find("GRAY: INACTIVE") == null ||
        Hud_GetUTF8Text( file.names[2] ).find("(inactive)") != null ) throw "Tab inactive augment marker missing"
    foreach ( int index, string id in file.augments )
        if ( !Hud_IsVisible( file.descriptions[index] ) || Hud_GetUTF8Text( file.descriptions[index] ) != FDRL_Description(id) )
            throw "Tab description missing for " + id
    FDRL_TabHide()
    if ( Hud_IsVisible( file.background ) || Hud_IsVisible( file.descriptions[0] ) ) throw "Tab did not hide"
    FDRL_TabState( EncodeJSON( { augments = [], abilityKeys = {}, type = "ion", titanless = false } ) )
    if ( file.augments.len() ) throw "Tab type change retained old build"
    FDRL_TabState( EncodeJSON( { augments = [], pilotAugments = [ "titanless" ], abilityKeys = {}, type = "ion" } ) )
    if ( file.augments.len() != 1 || file.augments[0] != "titanless" ) throw "Tab pilot state missing"
    FDRL_TabState( EncodeJSON( { action = "grant" } ) )
    if ( file.augments.len() != 1 ) throw "Tab acquisition packet cleared build"
    FDRL_TabState( EncodeJSON( { augments = [], abilityKeys = {}, type = "ion" } ) )
    if ( pending != "" ) FDRL_TabState( pending )
    print( "[FDUI-VERIFY] PASS native CLIENT Tab controls, packet ownership/key data, type switching, empty build, Titanless and hide" )
}
