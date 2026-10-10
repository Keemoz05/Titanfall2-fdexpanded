untyped
global function FDNativeUIVerify_Init
global function FDNativeUIVerify_Check
bool fdUIVerifyStarted = false
bool fdUIRegressionRunning = false
void function FDNativeUIVerify_Init()
{
    AddMenuEventHandler( GetMenu( "MainMenu" ), eUIEvent.MENU_OPEN, void function() { thread FDNativeUIVerify_Run() } )
}
void function FDNativeUIVerify_Run()
{
    if ( fdUIVerifyStarted ) return
    fdUIVerifyStarted = true
    for ( int f = 0; f < 120; f++ ) WaitFrame()
    ClientCommand( "hostport 37019" )
    ClientCommand( "setplaylist fd_easy" )
    ClientCommand( "mp_gamemode fd" )
    ClientCommand( "map mp_homestead" )
 }
void function FDNativeUIVerify_Check()
{
    if ( fdUIRegressionRunning ) return
    fdUIRegressionRunning = true
    thread FDNativeUIVerify_Regression()
}
void function FDNativeUIVerify_Regression()
{
    try
    {
        // Full native menu transitions require the post-connect model/persistence state.
        while ( !IsFullyConnected() ) wait 0.1
        wait 2.0
        while ( clientframeworkPersistentTitanLoadouts.filesToLoad.len() ) wait 0.1
        print( "[FDUI-VERIFY] STAGE seed" )
        FDFW_EnsureDefaultLoadouts()
        RunClientScript( "FDFW_EnsureDefaultLoadouts" )
        wait 2.0
        foreach ( string menuName in [ "TitanLoadoutsMenu", "EditTitanLoadoutsMenu" ] )
        {
            var menu = GetMenu( menuName )
            print( "[FDUI-VERIFY] STAGE rows " + menuName )
            FDFW_OpenDirectList( menu )
            // Exercise native updates too: these are the seven BUTTON regression rows.
            array<var> natives
            for ( int n = 0; n < 7; n++ ) natives.append( Hud_GetChild( menu, "Button" + n ) )
            // The original function takes a fixed seven-element array.
            var[7] nativeButtons
            for ( int n = 0; n < 7; n++ )
            {
                nativeButtons[n] = natives[n]
                OverwriteGlobalTitanLoadoutByIndex( n, GetDefaultTitanLoadout( n ) )
            }
            UpdateTitanLoadoutButtons( 0, nativeButtons, false )
            foreach ( int offset, string type in [ "#DEFAULT_TITAN_1", "#DEFAULT_TITAN_6" ] )
            {
                string ref = FDFW_DirectRef( type )
                if ( ref == "" || GetCachedTitanLoadout( FDFW_DirectIndex( ref ) ).titanClass != type ) throw "Direct kit index mismatch"
                var b = Hud_GetChild( menu, "Button" + ( 7 + offset ) )
                if ( !Hud_IsVisible( b ) || b.s.loadoutID != ref ) throw "Direct row missing"
                FDFW_PreviewDirect( menu, ref )
                var display = Hud_GetChild( menu, "TitanLoadoutDisplay" )
                FDFW_SetLoadoutMode( display, false )
                if ( Hud_IsVisible( Hud_GetChild( Hud_GetChild( display, "TitanLoadoutFD" ), "FDProperties" ) ) ) throw "Aegis overlaps standard body"
                FDFW_SetLoadoutMode( display, true )
                if ( Hud_IsVisible( Hud_GetChild( Hud_GetChild( display, "TitanXP" ), "TitanName" ) ) || Hud_IsVisible( Hud_GetChild( Hud_GetChild( display, "TitanLoadout" ), "CoreName" ) ) ) throw "Standard body overlaps Aegis"
                var panel = Hud_GetChild( display, "TitanLoadoutFD" )
                print( "[FDUI-VERIFY] STAGE Aegis " + type )
                array<ItemDisplayData> upgrades = FD_GetUpgradesForTitanClass( type )
                if ( upgrades.len() != 7 ) throw "Aegis registry mismatch"
                foreach ( int i, ItemDisplayData item in upgrades )
                {
                    var icon = FDFW_AegisButton( Hud_GetChild( panel, "BtnSub" + i ), item, type, i )
                    UpdateFDPanel( panel, FDFW_DirectIndex( ref ), true )
                    Hud_SetFocused( icon )
                    if ( FDFW_AegisDescription( type, item ) == "" ) throw "Empty Aegis description"
                    FDFW_ShowAegisDetail( panel, type, item )
                    var detail = Hud_GetChild( menu, "FDFWAegisDetail" )
                    if ( !Hud_IsVisible( detail ) ) throw "Wrapped Aegis detail missing"
                    var pos = Hud_GetAbsPos( detail )
                    if ( pos[0] < 0 || pos[1] < 0 || pos[0] + Hud_GetWidth( detail ) > Hud_GetWidth( menu ) || pos[1] + Hud_GetHeight( detail ) > Hud_GetHeight( menu ) - 40 ) throw "Aegis detail outside screen/footer bounds"
                    FDFW_ClearAegisDetail( panel )
                    if ( Hud_IsVisible( detail ) ) throw "Stale Aegis detail remains"
                }
            }
        }
        var team = GetMenu( "TeamTitanSelectMenu" )
        foreach ( int i, string type in [ "#DEFAULT_TITAN_1", "#DEFAULT_TITAN_6" ] )
        {
            asset image = FDFW_SelectionPlaceholder( type )
            if ( image == $"" ) throw "Blank selection placeholder"
            RuiSetImage( Hud_GetRui( Hud_GetChild( team, "TitanButton" + ( 7 + i ) ) ), "buttonImage", image )
        }
        if ( Hud_IsVisible( Hud_GetChild( team, "CustomTitanButton" ) ) ) throw "Separate custom selection still visible"
        FDRL_TestNativeMenus()
        print( "[FDUI-VERIFY] PASS native direct rows, actual custom hover, native row update, exclusive FD/normal bodies, Aegis focus, nonblank selection placeholders" )
    }
    catch ( ex ) { print( "[FDUI-VERIFY] FAIL " + ex ) }

}
