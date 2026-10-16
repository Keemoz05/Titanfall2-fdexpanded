// Appended to fd_solo.nut only in the disposable profile. Capture real click
// callbacks to exercise the production wiring without physical mouse input.
#if UI
table<var, void functionref( var )> fdShellClicks
bool fdShellStarted = false
void function FDShell_Register( var button, int event, void functionref( var ) callback )
{
    Hud_AddEventHandler( button, event, callback )
    if ( event == UIE_CLICK ) fdShellClicks[button] <- callback
}
void function FDShell_Init()
{
    var main = GetMenu( "MainMenu" )
    void functionref() normalOpen = uiGlobal.menuData[main].openFunc
    AddMenuEventHandler( main, eUIEvent.MENU_OPEN, void function() : ( normalOpen ) { thread normalOpen(); thread FDShell_Run() } )
}
void function FDShell_Check( var ok, string message ) { if ( !ok ) throw message }
void function FDShell_Click( var menu, string name )
{
    var button = Hud_GetChild( menu, name )
    FDShell_Check( button in fdShellClicks, "Missing real click callback: " + name )
    void functionref( var ) callback = fdShellClicks[button]
    callback( button )
}
void function FDShell_Bounds( var menu, string name )
{
    var control = Hud_GetChild( menu, name )
    var pos = Hud_GetAbsPos( control )
    FDShell_Check( pos[0] >= 0 && pos[1] >= 0 && pos[0] + Hud_GetWidth( control ) <= Hud_GetWidth( menu ) && pos[1] + Hud_GetHeight( control ) <= Hud_GetHeight( menu ), "Outside menu: " + name )
}
void function FDShell_Screenshot( string name )
{
    wait 0.3
    ClientCommand( "jpeg fd_solo_shell_" + GetConVarString( "fd_shell_label" ) + "-" + name )
    wait 0.3
}
void function FDShell_Run()
{
    if ( fdShellStarted ) return
    fdShellStarted = true
    try
    {
        wait 3.0
        FDShell_Check( !IsConnected(), "Frontend unexpectedly connected" )
        bool oldFDMode = Lobby_IsFDMode()
        SetConVarInt( "ns_has_agreed_to_send_token", 0 )
        FDSolo_Open( null )
        wait 1.0
        var menu = soloUI.menu
        print( "[FD-SHELL] VIEWPORT " + Hud_GetWidth( menu ) + "x" + Hud_GetHeight( menu ) )
        FDShell_Check( GetTopNonDialogMenu() == menu && !IsConnected(), "Solo menu requires a connection" )
        FDShell_Check( GetFocus() == Hud_GetChild( menu, "Start" ), "Initial focus is not Start" )
        FDShell_Check( !Hud_IsVisible( Hud_GetChild( menu, "Resume" ) ), "Empty profile shows Resume" )
        FDShell_Check( Lobby_IsFDMode() == oldFDMode, "UI-only menu changes lobby context" )
        foreach ( string name in [ "Title", "Start", "Back", "MapImage", "MapName", "ModeName", "Message" ] ) FDShell_Bounds( menu, name )
        waitthread FDShell_Screenshot( "start" )
        foreach ( int row, int columns in [ 2, 2, 3 ] )
        {
            for ( int col = 0; col < columns; col++ )
            {
                string name = "ButtonRow" + row + "x" + col
                var button = Hud_GetChild( menu, name )
                FDShell_Check( Hud_IsEnabled( button ) && Hud_IsVisible( button ), "Unavailable native control " + name )
                Hud_SetFocused( button )
                wait 0.15
                FDShell_Bounds( menu, name )
                FDShell_Bounds( menu, "TitleRow" + row )
                var pos = Hud_GetAbsPos( button )
                FDShell_Check( pos[0] + Hud_GetWidth( button ) < Hud_GetAbsX( Hud_GetChild( menu, "MapImage" ) ), "Native options overlap preview " + name )
            }
            waitthread FDShell_Screenshot( "row" + row )
        }
        print( "[FD-SHELL] PASS disconnected native controls, expanded rows and menu bounds" )

        FDShell_Click( menu, "ButtonRow0x0" )
        FDShell_Check( GetTopNonDialogMenu() == soloUI.maps, "Map action" )
        for ( int i = 0; i < FDSOLO_MAPS.len(); i++ )
        {
            FDShell_Click( soloUI.maps, "Map" + i )
            wait 0.1
            FDShell_Check( GetConVarString( "fd_solo_map" ) == FDSOLO_MAPS[i], "Map selection " + i )
            string actualName = Hud_GetUTF8Text( Hud_GetChild( menu, "MapName" ) )
            string expectedName = Localize( GetMapDisplayName( FDSOLO_MAPS[i] ) )
            FDShell_Check( actualName.tolower() == expectedName.tolower(), "Preview map name " + i + ": actual=" + actualName + " expected=" + expectedName )
            if ( i + 1 < FDSOLO_MAPS.len() ) FDShell_Click( menu, "ButtonRow0x0" )
        }
        for ( int i = 0; i < FDSOLO_PLAYLISTS.len(); i++ )
        {
            FDShell_Click( menu, "ButtonRow0x1" )
            FDShell_Check( GetTopNonDialogMenu() == soloUI.difficulty, "Difficulty action" )
            FDShell_Click( soloUI.difficulty, "Difficulty" + i )
            wait 0.1
            FDShell_Check( GetConVarString( "fd_solo_playlist" ) == FDSOLO_PLAYLISTS[i], "Difficulty selection " + i )
            FDShell_Check( Hud_GetUTF8Text( Hud_GetChild( menu, "ModeName" ) ).tolower().find( FDSOLO_DIFFICULTIES[i].tolower() ) != null, "Preview difficulty " + i )
        }
        print( "[FD-SHELL] PASS real map/difficulty clicks and preview updates: 12 maps, five difficulties" )

        foreach ( string button, string target in { ButtonRow2x0 = "ControlsMenu", ButtonRow2x1 = "AudioMenu", ButtonRow2x2 = "VideoMenu" } )
        {
            FDShell_Click( menu, button )
            wait 0.4
            FDShell_Check( GetTopNonDialogMenu() == GetMenu( target ), "Submenu action " + target )
            UICodeCallback_NavigateBack()
            wait 0.2
            FDShell_Check( GetTopNonDialogMenu() == menu && !IsConnected(), "Return from " + target )
        }
        print( "[FD-SHELL] PASS disconnected Controls/Audio/Video actions and return" )

        // Test the supported-save presentation without creating or enabling saves.
        soloUI.resumeFound = true
        soloUI.checkingSave = false
        FDSolo_Draw()
        FDShell_Check( FDSolo_ResumeAvailable() && Hud_IsVisible( Hud_GetChild( menu, "Resume" ) ), "Ready Resume hidden" )
        FDShell_Bounds( menu, "Resume" )
        Hud_SetFocused( Hud_GetChild( menu, "ButtonRow0x1" ) )
        wait 0.2
        FDShell_Check( Hud_GetAbsY( Hud_GetChild( menu, "TitleRow0" ) ) > Hud_GetAbsY( Hud_GetChild( menu, "Resume" ) ) + Hud_GetHeight( Hud_GetChild( menu, "Resume" ) ), "Resume overlaps setup" )
        waitthread FDShell_Screenshot( "resume" )
        Hud_SetFocused( Hud_GetChild( menu, "Resume" ) )
        soloUI.checkingSave = true
        FDSolo_Draw()
        FDShell_Check( !Hud_IsVisible( Hud_GetChild( menu, "Resume" ) ) && GetFocus() != Hud_GetChild( menu, "Resume" ), "Checking save leaves hidden focus" )
        soloUI.checkingSave = false
        soloUI.resumeFound = false
        FDSolo_Draw()
        SetConVarInt( "fd_solo_port", 1 )
        FDShell_Click( menu, "Start" )
        wait 0.2
        FDShell_Check( !soloUI.starting && !IsConnected() && soloUI.message != "", "Invalid launch port not reported" )
        SetConVarInt( "fd_solo_port", FDSolo_LaunchPort() )
        // StartFresh yields once before map loading; cancel before that yield.
        FDSolo_StartFresh()
        FDShell_Check( soloUI.starting && !Hud_IsEnabled( Hud_GetChild( menu, "ButtonRow1x0" ) ), "Launch leaves settings enabled" )
        FDSolo_OpenSubmenu( "ControlsMenu" )
        FDShell_Check( GetTopNonDialogMenu() == menu, "Submenu bypasses launch lock" )
        FDShell_Click( menu, "Back" )
        WaitFrame()
        FDShell_Check( !IsConnected() && !soloUI.starting && Hud_IsEnabled( Hud_GetChild( menu, "ButtonRow1x0" ) ), "Prelaunch cancel failed" )
        print( "[FD-SHELL] PASS conditional Resume, hidden focus, invalid-port message, launch locks and cancel" )
        FDShell_Click( menu, "Back" )
        wait 0.3
        FDShell_Check( GetTopNonDialogMenu() == GetMenu( "MainMenu" ), "Back target=" + (GetTopNonDialogMenu() == null ? "null" : Hud_GetHudName( GetTopNonDialogMenu() )) )
        FDShell_Check( Lobby_IsFDMode() == oldFDMode, "Back changes lobby context" )
        print( "[FD-SHELL] PASS UI" )
    }
    catch ( ex ) { print( "[FD-SHELL] FAIL " + ex ) }
    for ( int i = 0; i < 80; i++ ) print( "[FD-SHELL] flush " + i )
    wait 0.5
    ClientCommand( "quit" )
}
#endif
