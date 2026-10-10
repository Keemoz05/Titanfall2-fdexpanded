
global function FDRL_TestNativeTab
global function FDRL_TestNativeTabDelayed
void function FDRL_TestNativeTab() {}
void function FDRL_TestNativeTabDelayed()
{
    print( "[FDUI-VERIFY] STAGE native Tab ready" )
    RunUIScript( "FDNativeUIVerify_Check" )
    FDRL_TabState( EncodeJSON( { augments = [ "ion_flight", "shield_gate", "second_wind" ], abilityKeys = { ion_flight = 2 }, type = "archon", titanless = false } ) )
    if ( file.augments.len() != 3 ) throw "Tab equipped build missing"
    FDRL_TabShow()
    if ( !Hud_IsVisible( file.icons[2] ) || Hud_IsVisible( file.icons[3] ) ) throw "Tab icon ownership mismatch"
    FDRL_TabHide()
    if ( Hud_IsVisible( file.background ) ) throw "Tab did not hide"
    FDRL_TabState( EncodeJSON( { augments = [], abilityKeys = {}, type = "ion", titanless = false } ) )
    if ( file.augments.len() ) throw "Tab type change retained old build"
    FDRL_TabState( EncodeJSON( { augments = [ "titanless" ], abilityKeys = {}, type = "ion", titanless = true } ) )
    if ( file.augments.len() != 1 || file.augments[0] != "titanless" ) throw "Tab pilot state missing"
    FDRL_TabState( EncodeJSON( { action = "grant" } ) )
    if ( file.augments.len() != 1 ) throw "Tab acquisition packet cleared build"
    print( "[FDUI-VERIFY] PASS native CLIENT Tab controls, packet ownership/key data, type switching, empty build, Titanless and hide" )
}
