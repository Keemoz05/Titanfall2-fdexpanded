untyped
global function FDNativeUIVerify_Init
bool fdSoloVerifyRunning = false
int fdSoloVerifyStage = 0
void function FDNativeUIVerify_Init()
{
    var main = GetMenu( "MainMenu" )
    void functionref() normalOpen = uiGlobal.menuData[main].openFunc
    AddMenuEventHandler( main, eUIEvent.MENU_OPEN, void function() : ( normalOpen ) { thread normalOpen(); thread FDNativeUIVerify_Run() } )
}
void function FDSoloVerify_Flush()
{
    for ( int i = 0; i < 80; i++ ) print( "[FDSOLO-VERIFY] diagnostic flush " + i )
}
void function FDNativeUIVerify_Run()
{
    if ( fdSoloVerifyRunning ) return
    fdSoloVerifyRunning = true
    try
    {
        wait 2.0
        var menu = GetMenu( "FDSoloMenu" )
        if ( fdSoloVerifyStage > 0 )
        {
            if ( GetTopNonDialogMenu() != menu ) throw "Return did not reopen selection"
            if ( !Hud_IsEnabled( Hud_GetChild( menu, "Start" ) ) ) throw "Start stayed disabled"
            if ( GetConVarBool( "fd_solo_active" ) ) throw "Stale local host flag"
            print( "[FDSOLO-VERIFY] PASS return to selection stage " + fdSoloVerifyStage )
        }
        else
        {
            SetConVarInt( "ns_has_agreed_to_send_token", 0 )
            FDSolo_Open( null )
            if ( GetTopNonDialogMenu() != menu ) throw "Solo menu did not open"
            foreach ( string name in [ "Map", "Difficulty", "Start", "Back", "MapImage", "FeaturesTitle", "Features", "Credit", "Message" ] )
                if ( !Hud_IsVisible( Hud_GetChild( menu, name ) ) ) throw "Missing menu control " + name
            var maps = GetMenu( "FDSoloMapsMenu" )
            AdvanceMenu( maps )
            for ( int i = 0; i < 12; i++ )
            {
                if ( !Hud_IsEnabled( Hud_GetChild( maps, "Map" + i ) ) ) throw "Missing installed map"
                if ( !Hud_IsVisible( Hud_GetChild( maps, "MapImage" + i ) ) || Hud_GetUTF8Text( Hud_GetChild( maps, "MapName" + i ) ) == "" ) throw "Missing map thumbnail/name " + i
                var card = Hud_GetChild( maps, "Map" + i )
                var pos = Hud_GetAbsPos( card )
                if ( pos[0] < 0 || pos[1] < 0 || pos[0] + Hud_GetWidth( card ) > Hud_GetWidth( maps ) || pos[1] + Hud_GetHeight( card ) > Hud_GetHeight( maps ) - 40 ) throw "Map thumbnail outside menu/footer " + i
            }
            UICodeCallback_NavigateBack()
            AdvanceMenu( GetMenu( "FDSoloDifficultyMenu" ) )
            for ( int i = 0; i < 5; i++ )
                if ( !Hud_IsEnabled( Hud_GetChild( GetMenu( "FDSoloDifficultyMenu" ), "Difficulty" + i ) ) ) throw "Missing difficulty"
            UICodeCallback_NavigateBack()
            SetConVarString( "fd_solo_map", "invalid" )
            SetConVarString( "fd_solo_playlist", "invalid" )
            FDSolo_Draw()
            if ( GetConVarString( "fd_solo_map" ) != "mp_black_water_canal" || GetConVarString( "fd_solo_playlist" ) != "fd_hard" ) throw "Invalid preference recovery failed"
            SetConVarInt( "fd_solo_port", 1 )
            FDSolo_Start()
            if ( !Hud_IsEnabled( Hud_GetChild( menu, "Start" ) ) ) throw "Invalid port left Start disabled"
            SetConVarInt( "fd_solo_port", 37019 )
            FDSolo_Start()
            FDSolo_Back() // Before the launch thread's first frame.
            WaitFrame()
            if ( GetConVarBool( "fd_solo_active" ) || !Hud_IsEnabled( Hud_GetChild( menu, "Start" ) ) ) throw "Cancellation failed"
            print( "[FDSOLO-VERIFY] PASS native menus, 12 maps, five difficulties, invalid preferences/port, prelaunch cancel" )
        }
        if ( fdSoloVerifyStage == 3 )
        {
            print( "[FDSOLO-VERIFY] FINISHED three fresh starts, manual exit and native postmatch return" )
            FDSoloVerify_Flush()
            return
        }
        SetConVarInt( "fd_solo_verify_done", 0 )
        SetConVarString( "fd_solo_map", fdSoloVerifyStage < 2 ? "mp_homestead" : "mp_black_water_canal" )
        SetConVarString( "fd_solo_playlist", fdSoloVerifyStage < 2 ? "fd_easy" : "fd_hard" )
        SetConVarInt( "fd_solo_port", 37019 )
        int session = GetConVarInt( "fd_solo_session" )
        FDSolo_Draw()
        FDSolo_Start()
        FDSolo_Start()
        float deadline = Time() + 75.0
        while ( !IsFullyConnected() && Time() < deadline ) wait 0.1
        if ( !IsFullyConnected() ) throw "Production Start did not connect"
        if ( GetConVarInt( "fd_solo_session" ) != session + 1 ) throw "Double Start created two runs"
        if ( NSIsMasterServerAuthenticated() ) print( "[FDSOLO-VERIFY] masterserver already authenticated externally" )
        if ( GetConVarInt( "ns_has_agreed_to_send_token" ) != 0 ) throw "Start changed online consent"
        wait 5.0
        FDFW_EnsureDefaultLoadouts()
        RunClientScript( "FDFW_EnsureDefaultLoadouts" )
        wait 2.0
        FDFW_SelectDirect( FDFW_DirectRef( "#DEFAULT_TITAN_6" ) )
        deadline = Time() + 65.0
        while ( GetConVarInt( "fd_solo_verify_done" ) == 0 && Time() < deadline ) wait 0.1
        if ( GetConVarInt( "fd_solo_verify_done" ) != 1 ) throw "Server lifecycle check did not pass"
        // Run the editor/reward checks once, after the initial setup is complete.
        if ( fdSoloVerifyStage == 0 ) FDRL_TestNativeMenus()
        print( "[FDSOLO-VERIFY] PASS production Start without online consent; duplicate guard; fresh server run stage " + fdSoloVerifyStage )
        fdSoloVerifyStage++
        fdSoloVerifyRunning = false
        if ( fdSoloVerifyStage < 3 ) FDSolo_ConfirmLeave()
        else ClientCommand( "cmd fd_solo_verify_postmatch" )
    }
    catch ( ex ) { print( "[FDSOLO-VERIFY] FAIL " + ex ); FDSoloVerify_Flush() }
}
