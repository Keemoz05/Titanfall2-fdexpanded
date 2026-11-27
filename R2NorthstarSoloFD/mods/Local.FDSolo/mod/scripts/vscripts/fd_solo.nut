untyped
globalize_all_functions

const array<string> FDSOLO_MAPS = [ "mp_angel_city", "mp_black_water_canal", "mp_colony02", "mp_drydock", "mp_forwardbase_kodai", "mp_glitch", "mp_grave", "mp_homestead", "mp_relic02", "mp_rise", "mp_thaw", "mp_wargames" ]
const array<string> FDSOLO_PLAYLISTS = [ "fd_easy", "fd_normal", "fd_hard", "fd_master", "fd_insane" ]
const array<string> FDSOLO_DIFFICULTIES = [ "Easy", "Regular", "Hard", "Master", "Insane" ]
const int FDSOLO_MAX_PLAYERS = 4
const int FDSOLO_DEFAULT_PORT = 37015

#if UI
struct
{
    var menu
    var maps
    var difficulty
    ComboStruct &controls
    bool starting = false
    bool connected = false
    bool host = false
    bool returnPending = false
    int attempt = 0
    string address = ""
    string message = ""
    bool checkingSave = false
    bool resumeFound = false
    string replacing = ""
    string resuming = ""
    bool leaving = false
    bool testRun = false
    bool testQueued = false
    bool multiplayer = false
    bool joining = false
    bool joinedAsClient = false
    int joinAttempt = 0
    var addressMenu
    string addressMode = ""
    var multiplayerMenu
    var hostMenu
} soloUI
#endif
#if SERVER
bool soloServerEnding = false
#endif

bool function FDSolo_ValidPair( string mapName, string playlist )
{
    return FDSOLO_MAPS.contains( mapName ) && FDSOLO_PLAYLISTS.contains( playlist )
}

string function FDSolo_Trim( string text )
{
    int start = 0
    int end = text.len()
    while ( start < end && text[start] <= 32 ) start++
    while ( end > start && text[end - 1] <= 32 ) end--
    return text.slice( start, end )
}

// Accepts host, host:port, IPv6 and [IPv6]:port. Returns "" when invalid.
// Only address characters pass, so the text cannot add console commands.
string function FDSolo_ParseAddress( string raw, int defaultPort )
{
    string text = FDSolo_Trim( raw )
    if ( text.len() < 1 || text.len() > 80 ) return ""
    int colons = 0
    for ( int i = 0; i < text.len(); i++ )
    {
        var c = text[i]
        bool allowed = ( c >= 48 && c <= 57 ) || ( c >= 65 && c <= 90 ) || ( c >= 97 && c <= 122 ) || c == 45 || c == 46 || c == 58 || c == 91 || c == 93
        if ( !allowed ) return ""
        if ( c == 58 ) colons++
    }
    string host = text
    string port = ""
    if ( text[0] == 91 )
    {
        var close = text.find( "]" )
        if ( close == null ) return ""
        int end = expect int( close )
        host = text.slice( 1, end )
        string rest = text.slice( end + 1 )
        if ( rest != "" )
        {
            if ( rest[0] != 58 ) return ""
            port = rest.slice( 1 )
            if ( port == "" ) return ""
        }
        if ( host.find( ":" ) == null ) return ""
    }
    else if ( colons == 1 )
    {
        int split = expect int( text.find( ":" ) )
        host = text.slice( 0, split )
        port = text.slice( split + 1 )
        if ( port == "" ) return ""
    }
    if ( host == "" || host.find( "[" ) != null || host.find( "]" ) != null || host[0] == 45 || host[0] == 46 ) return ""
    int portNumber = defaultPort
    if ( port != "" )
    {
        if ( port.len() > 5 ) return ""
        for ( int i = 0; i < port.len(); i++ )
            if ( port[i] < 48 || port[i] > 57 ) return ""
        portNumber = port.tointeger()
    }
    if ( portNumber < 1 || portNumber > 65535 ) return ""
    return ( host.find( ":" ) != null ? "[" + host + "]" : host ) + ":" + portNumber
}

string function FDSolo_FormatIP( int ip )
{
    if ( ip == 0 ) return ""
    return ( ( ip >> 24 ) & 255 ) + "." + ( ( ip >> 16 ) & 255 ) + "." + ( ( ip >> 8 ) & 255 ) + "." + ( ip & 255 )
}

#if UI

void function FDSolo_AddMenus()
{
    // Direct LAN connects and local hosting must also work before online consent.
    SetConVarBool( "ns_auth_allow_insecure", true )
    SetConVarInt( "fd_solo_port", FDSolo_LaunchPort() )
    AddMenu( "FDSoloMenu", $"resource/ui/menus/fd_solo.menu", FDSolo_InitMenu )
    AddMenu( "FDSoloMapsMenu", $"resource/ui/menus/fd_solo_maps.menu", FDSolo_InitMaps )
    AddMenu( "FDSoloDifficultyMenu", $"resource/ui/menus/fd_solo_difficulty.menu", FDSolo_InitDifficulty )
    AddMenu( "FDSoloAddressMenu", $"resource/ui/menus/fd_solo_address.menu", FDSolo_InitAddress )
    AddMenu( "FDSoloMultiplayerMenu", $"resource/ui/menus/fd_solo_multiplayer.menu", FDSolo_InitMultiplayer )
    AddMenu( "FDSoloHostMenu", $"resource/ui/menus/fd_solo_host.menu", FDSolo_InitHost )
    FDRL_ProfileAddMenus()
}

int function FDSolo_LaunchPort()
{
    // Networking binds before UI scripts; hostport alone does not rebind it.
    return Dev_CommandLineHasParm( "-port" ) ? Dev_CommandLineParmValue( "-port" ).tointeger() : 37015
}

void function FDSolo_Text( var menu, string name, string text )
{
    RuiSetString( Hud_GetRui( Hud_GetChild( menu, name ) ), "buttonText", text )
}

void function FDSolo_OpenSubmenu( string name )
{
    if ( soloUI.starting ) return
    AdvanceMenu( GetMenu( name ) )
}

void function FDSolo_InitMenu()
{
    soloUI.menu = GetMenu( "FDSoloMenu" )
    // Reuse the private lobby's controls, without its connected lobby handlers.
    ComboStruct controls = ComboButtons_Create( soloUI.menu )
    soloUI.controls = controls
    soloUI.controls.navUpButton = Hud_GetChild( soloUI.menu, "Start" )
    soloUI.controls.navDownButton = Hud_GetChild( soloUI.menu, "Start" )
    AddComboButtonHeader( soloUI.controls, 0, "MATCH SETUP" )
    var mapButton = AddComboButton( soloUI.controls, 0, 0, "#MENU_TITLE_SELECT_MAP" )
    var difficultyButton = AddComboButton( soloUI.controls, 0, 1, "Difficulty" )
    var profilesButton = AddComboButton( soloUI.controls, 0, 2, "Profiles" )
    Hud_AddEventHandler( profilesButton, UIE_CLICK, void function( var b ) { FDRL_ProfileMenu() } )
    Hud_AddEventHandler( mapButton, UIE_CLICK, void function( var b ) { FDSolo_OpenSubmenu( "FDSoloMapsMenu" ) } )
    Hud_AddEventHandler( difficultyButton, UIE_CLICK, void function( var b ) { FDSolo_OpenSubmenu( "FDSoloDifficultyMenu" ) } )
    // Settings live in the main menu; this menu only sets up the match.
    ComboButtons_Finalize( soloUI.controls )
    AddButtonEventHandler( Hud_GetChild( soloUI.menu, "Start" ), UIE_CLICK, void function( var b ) { FDSolo_Start() } )
    AddButtonEventHandler( Hud_GetChild( soloUI.menu, "Resume" ), UIE_CLICK, FDSolo_ResumeMenu )
    AddButtonEventHandler( Hud_GetChild( soloUI.menu, "Multiplayer" ), UIE_CLICK, void function( var b ) { FDSolo_MultiplayerMenu() } )
    AddButtonEventHandler( Hud_GetChild( soloUI.menu, "Back" ), UIE_CLICK, void function( var b ) { FDSolo_Back() } )
    AddMenuEventHandler( soloUI.menu, eUIEvent.MENU_OPEN, void function()
    {
        UI_SetPresentationType( ePresentationType.NO_MODELS )
        thread FDSolo_CheckResume()
        FDSolo_Draw()
        thread FDSolo_InitialFocus()
        if (FDRL_ProfileNeedsChoice()) thread FDRL_FirstProfileChoice()
    } )
    AddMenuEventHandler( soloUI.menu, eUIEvent.MENU_NAVIGATE_BACK, FDSolo_Back )
    AddMenuFooterOption( soloUI.menu, BUTTON_B, "#B_BUTTON_BACK", "#BACK" )
}

void function FDSolo_InitialFocus()
{
    WaitFrame()
    if(GetTopNonDialogMenu()==soloUI.menu && !soloUI.starting) Hud_SetFocused(Hud_GetChild(soloUI.menu,"Start"))
}

void function FDSolo_Layout( bool showResume )
{
    var menu = soloUI.menu
    int width = Hud_GetWidth( menu )
    int height = Hud_GetHeight( menu )
    int left = int( width * 0.035 )
    int top = int( height * 0.14 )
    int buttonWidth = int( width * 0.30 )
    int buttonHeight = int( height * 0.055 )
    int gap = int( height * 0.02 )
    // Solo buttons first, then the multiplayer button.
    int y = top
    foreach ( string name in [ "Start", "Resume", "Multiplayer" ] )
    {
        var button = Hud_GetChild( menu, name )
        Hud_SetPos( button, left, y )
        Hud_SetSize( button, buttonWidth, buttonHeight )
        if ( name != "Resume" || showResume ) y += buttonHeight + gap
    }
    int setupY = y + gap
    Hud_SetPos( Hud_GetChild( menu, "ButtonRowAnchor" ), left, setupY )
    var back = Hud_GetChild( menu, "Back" )
    Hud_SetPos( back, left, int( height * 0.80 ) )
    Hud_SetSize( back, buttonWidth, buttonHeight )
    int imageX = int( width * 0.38 )
    int imageY = int( height * 0.28 )
    int imageWidth = minint( int( width * 0.46 ), int( height * 0.52 / 0.576 ) )
    int imageHeight = int( imageWidth * 0.576 )
    Hud_SetPos( Hud_GetChild( menu, "MapImage" ), imageX, imageY )
    Hud_SetSize( Hud_GetChild( menu, "MapImage" ), imageWidth, imageHeight )
    Hud_SetPos( Hud_GetChild( menu, "MapName" ), imageX + gap, imageY + imageHeight - int( height * 0.10 ) )
    Hud_SetSize( Hud_GetChild( menu, "MapName" ), imageWidth - gap * 2, int( height * 0.05 ) )
    Hud_SetPos( Hud_GetChild( menu, "ModeName" ), imageX + gap, imageY + imageHeight - int( height * 0.05 ) )
    Hud_SetSize( Hud_GetChild( menu, "ModeName" ), imageWidth - gap * 2, int( height * 0.04 ) )
    Hud_SetPos( Hud_GetChild( menu, "Message" ), imageX, imageY + imageHeight + gap )
    Hud_SetSize( Hud_GetChild( menu, "Message" ), imageWidth, int( height * 0.15 ) )
}

void function FDSolo_InitMaps()
{
    soloUI.maps = GetMenu( "FDSoloMapsMenu" )
    foreach ( int index, string mapName in FDSOLO_MAPS )
    {
        int card = index
        string selected = mapName
        var b = Hud_GetChild( soloUI.maps, "Map" + index )
        Hud_SetText( Hud_GetChild( soloUI.maps, "MapName" + index ), GetMapDisplayName( mapName ) )
        RuiSetImage( Hud_GetRui( Hud_GetChild( soloUI.maps, "MapImage" + index ) ), "basicImage", GetMapImageForMapName( mapName ) )
        FDSolo_Text( soloUI.maps, "Map" + index, "" )
        Hud_SetAlpha( b, 0 ) // Keep the full thumbnail clickable; names/images draw separately.
        AddButtonEventHandler( b, UIE_GET_FOCUS, void function( var button ) : ( card )
        { Hud_SetColor( Hud_GetChild( soloUI.maps, "MapName" + card ), 80, 200, 255, 255 ) } )
        AddButtonEventHandler( b, UIE_LOSE_FOCUS, void function( var button ) : ( card )
        { Hud_SetColor( Hud_GetChild( soloUI.maps, "MapName" + card ), 255, 255, 255, 255 ) } )
        AddButtonEventHandler( b, UIE_CLICK, void function( var button ) : ( selected )
        { SetConVarString( "fd_solo_map", selected ); CloseActiveMenu(); FDSolo_Draw(); thread FDSolo_CheckResume() } )
    }
    AddMenuEventHandler( soloUI.maps, eUIEvent.MENU_OPEN, void function()
    {
        int index = FDSOLO_MAPS.find( GetConVarString( "fd_solo_map" ) )
        Hud_SetFocused( Hud_GetChild( soloUI.maps, "Map" + maxint( 0, index ) ) )
    } )
    AddMenuFooterOption( soloUI.maps, BUTTON_B, "#B_BUTTON_BACK", "#BACK" )
}

void function FDSolo_InitDifficulty()
{
    soloUI.difficulty = GetMenu( "FDSoloDifficultyMenu" )
    foreach ( int index, string playlist in FDSOLO_PLAYLISTS )
    {
        string selected = playlist
        FDSolo_Text( soloUI.difficulty, "Difficulty" + index, FDSOLO_DIFFICULTIES[index] )
        AddButtonEventHandler( Hud_GetChild( soloUI.difficulty, "Difficulty" + index ), UIE_CLICK, void function( var button ) : ( selected )
        { SetConVarString( "fd_solo_playlist", selected ); CloseActiveMenu(); FDSolo_Draw(); thread FDSolo_CheckResume() } )
    }
    AddMenuEventHandler( soloUI.difficulty, eUIEvent.MENU_OPEN, FDSolo_DrawDifficulty )
    AddMenuFooterOption( soloUI.difficulty, BUTTON_B, "#B_BUTTON_BACK", "#BACK" )
}

// Framed buttons like the main FD menu, on a dark panel. The current choice has
// an amber bar and "(Current)".
void function FDSolo_DrawDifficulty()
{
    UI_SetPresentationType( ePresentationType.NO_MODELS )
    var menu = soloUI.difficulty
    int current = maxint( 0, FDSOLO_PLAYLISTS.find( GetConVarString( "fd_solo_playlist" ) ) )
    int width = Hud_GetWidth( menu )
    int height = Hud_GetHeight( menu )
    int left = int( width * 0.035 )
    int top = int( height * 0.14 )
    int buttonWidth = int( width * 0.30 )
    int buttonHeight = int( height * 0.065 )
    int gap = int( height * 0.02 )
    int pad = int( height * 0.02 )
    int count = FDSOLO_PLAYLISTS.len()
    Hud_SetPos( Hud_GetChild( menu, "Backdrop" ), left - pad, top - pad )
    Hud_SetSize( Hud_GetChild( menu, "Backdrop" ), buttonWidth + pad * 2, count * buttonHeight + ( count - 1 ) * gap + pad * 2 )
    for ( int index = 0; index < count; index++ )
    {
        var button = Hud_GetChild( menu, "Difficulty" + index )
        int y = top + index * ( buttonHeight + gap )
        Hud_SetPos( button, left, y )
        Hud_SetSize( button, buttonWidth, buttonHeight )
        FDSolo_Text( menu, "Difficulty" + index, FDSOLO_DIFFICULTIES[index] + ( index == current ? "  (Current)" : "" ) )
        if ( index == current )
        {
            Hud_SetPos( Hud_GetChild( menu, "CurrentMark" ), left - pad + int( pad * 0.25 ), y )
            Hud_SetSize( Hud_GetChild( menu, "CurrentMark" ), maxint( 4, int( pad * 0.4 ) ), buttonHeight )
        }
    }
    Hud_SetFocused( Hud_GetChild( menu, "Difficulty" + current ) )
}

void function FDSolo_Draw()
{
    string mapName = GetConVarString( "fd_solo_map" )
    string playlist = GetConVarString( "fd_solo_playlist" )
    if ( !FDSOLO_MAPS.contains( mapName ) ) { mapName = "mp_black_water_canal"; SetConVarString( "fd_solo_map", mapName ) }
    if ( !FDSOLO_PLAYLISTS.contains( playlist ) ) { playlist = "fd_hard"; SetConVarString( "fd_solo_playlist", playlist ) }
    bool busy = soloUI.starting || soloUI.joining
    FDSolo_Text( soloUI.menu, "Start", soloUI.starting && !soloUI.multiplayer ? "Starting match..." : "Start Solo Run" )
    FDSolo_Text( soloUI.menu, "Resume", "Resume Previous Run" )
    FDSolo_Text( soloUI.menu, "Multiplayer", soloUI.starting && soloUI.multiplayer ? "Starting match..." : soloUI.joining ? "Connecting..." : "Multiplayer (W.I.P)" )
    FDSolo_Text( soloUI.menu, "Back", "Back" )
    RuiSetImage( Hud_GetRui( Hud_GetChild( soloUI.menu, "MapImage" ) ), "basicImage", GetMapImageForMapName( mapName ) )
    Hud_SetText( Hud_GetChild( soloUI.menu, "MapName" ), Localize( GetMapDisplayName( mapName ) ) )
    Hud_SetText( Hud_GetChild( soloUI.menu, "ModeName" ), "FRONTIER DEFENSE / " + FDSOLO_DIFFICULTIES[FDSOLO_PLAYLISTS.find( playlist )] )
    Hud_SetUTF8Text( Hud_GetChild( soloUI.menu, "Message" ), FDRL_ProfileSelectionName() + (soloUI.message=="" ? "" : "\n"+soloUI.message) )
    foreach ( string name in [ "Start", "Multiplayer", "ButtonRow0x0", "ButtonRow0x1", "ButtonRow0x2" ] )
        Hud_SetEnabled( Hud_GetChild( soloUI.menu, name ), !busy )
    Hud_SetEnabled(Hud_GetChild(soloUI.menu,"ButtonRow0x2"),!busy && FDRL_ProfileMenuAvailable())
    Hud_SetEnabled( Hud_GetChild( soloUI.menu, "Resume" ), FDSolo_ResumeAvailable() )
    bool showResume = FDSolo_ResumeAvailable()
    Hud_SetVisible(Hud_GetChild(soloUI.menu,"Resume"),showResume)
    array<var> launch = [ Hud_GetChild( soloUI.menu, "Start" ) ]
    if ( showResume ) launch.append( Hud_GetChild( soloUI.menu, "Resume" ) )
    launch.append( Hud_GetChild( soloUI.menu, "Multiplayer" ) )
    for ( int i = 0; i < launch.len(); i++ )
    {
        Hud_SetNavUp( launch[i], i == 0 ? Hud_GetChild( soloUI.menu, "ButtonRow0x2" ) : launch[i - 1] )
        Hud_SetNavDown( launch[i], i == launch.len() - 1 ? Hud_GetChild( soloUI.menu, "ButtonRow0x0" ) : launch[i + 1] )
    }
    soloUI.controls.navUpButton = launch[launch.len() - 1]
    Hud_SetNavDown(Hud_GetChild(soloUI.menu,"Back"),Hud_GetChild(soloUI.menu,"Start"))
    foreach ( string name in [ "ButtonRow0x0", "ButtonRow0x1", "ButtonRow0x2" ] )
        Hud_SetNavUp( Hud_GetChild( soloUI.menu, name ), soloUI.controls.navUpButton )
    if ( !showResume && GetFocus()==Hud_GetChild(soloUI.menu,"Resume") ) Hud_SetFocused(Hud_GetChild(soloUI.menu,"Start"))
    // Back stays in the native footer. There is no separate launch-cancel button.
    Hud_SetVisible( Hud_GetChild( soloUI.menu, "Back" ), false )
    if ( GetFocus() == Hud_GetChild( soloUI.menu, "Back" ) ) Hud_SetFocused( Hud_GetChild( soloUI.menu, "Start" ) )
    FDSolo_Layout( showResume )
    SetBlurEnabled( false )
}

void function FDSolo_Open( var button )
{
    if ( soloUI.starting || IsFullyConnected() ) return
    soloUI.message = ""
    AdvanceMenu( soloUI.menu )
}

void function FDSolo_Back()
{
    if ( soloUI.starting )
    {
        // Before engine map loading takes control, Back cancels this attempt.
        soloUI.attempt++
        soloUI.starting = false
        SetConVarBool( "fd_solo_active", false )
        SetConVarBool( "fd_solo_test_run", false )
        soloUI.message = "Start cancelled."
        FDSolo_Draw()
        return
    }
    CloseActiveMenu()
}

void function FDSolo_TestRunCommand( array<string> args = [] )
{
    if ( args.len() != 0 ) { print("Usage: fd_test_run"); return }
    if ( soloUI.testQueued || soloUI.starting || soloUI.leaving || IsFullyConnected() ) return
    soloUI.testQueued = true
    thread FDSolo_TestRunStart()
}

void function FDSolo_TestRunStart()
{
    // Console callbacks run inside the engine command buffer. Open menus next frame.
    WaitFrame()
    float deadline = Time() + 10.0
    while ( soloUI.checkingSave && !soloUI.starting && !soloUI.leaving && !IsFullyConnected() && Time() < deadline ) WaitFrame()
    soloUI.testQueued = false
    if ( soloUI.starting || soloUI.leaving || IsFullyConnected() ) return
    if ( soloUI.checkingSave || (GetActiveMenu() != null && IsDialog(GetActiveMenu())) )
    {
        print("[FDSOLO] Finish the current menu or save check, then enter fd_test_run again.")
        return
    }
    if ( GetConVarBool("fd_rl_local_progression") && !FDRL_ProfilesReady() && GetTopNonDialogMenu() != soloUI.menu )
    {
        FDSolo_Open(null)
        print("[FDSOLO] Choose a profile, then enter fd_test_run again.")
        return
    }
    ClientCommand("hideconsole")
    FDSolo_Start(true)
}

void function FDSolo_Start( bool testRun = false )
{
    if ( soloUI.starting || soloUI.checkingSave || soloUI.joining || IsFullyConnected() ) return
    if(!FDSolo_LoadoutsReady()) return
    soloUI.testRun = testRun
    if ( FDRL_RunStorageAvailable() ) { thread FDSolo_ReviewNewRun(); return }
    FDSolo_StartFresh()
}

bool function FDSolo_ResumeAvailable() { return FDRL_RunStorageAvailable() && FDRL_ProfilesReady() && soloUI.resumeFound && !soloUI.starting && !soloUI.checkingSave && !soloUI.joining }

bool function FDSolo_Busy() { return soloUI.starting || soloUI.checkingSave || soloUI.joining || soloUI.leaving }

// Multiplayer runs are never saved and never replace the solo saved run.
// Work in progress: only local network play is supported for now.
void function FDSolo_MultiplayerMenu()
{
    if ( FDSolo_Busy() || IsConnected() ) return
    if ( !FDSolo_LoadoutsReady() ) return
    soloUI.message = ""
    AdvanceMenu( soloUI.multiplayerMenu )
}

// Same button size and column as the Frontier Defense Expanded menu.
void function FDSolo_PlaceButtons( var menu, array<string> names, string note = "" )
{
    int width = Hud_GetWidth( menu )
    int height = Hud_GetHeight( menu )
    int left = int( width * 0.035 )
    int y = int( height * 0.14 )
    int buttonWidth = int( width * 0.30 )
    int buttonHeight = int( height * 0.055 )
    int gap = int( height * 0.02 )
    foreach ( string name in names )
    {
        var button = Hud_GetChild( menu, name )
        Hud_SetPos( button, left, y )
        Hud_SetSize( button, buttonWidth, buttonHeight )
        y += buttonHeight + gap
    }
    if ( note != "" )
    {
        Hud_SetPos( Hud_GetChild( menu, note ), left, y + gap )
        Hud_SetSize( Hud_GetChild( menu, note ), int( width * 0.45 ), int( height * 0.10 ) )
        y += int( height * 0.10 ) + gap
    }
    Hud_SetPos( Hud_GetChild( menu, "Status" ), left, y + gap )
    Hud_SetSize( Hud_GetChild( menu, "Status" ), int( width * 0.45 ), int( height * 0.10 ) )
}

void function FDSolo_InitMultiplayer()
{
    var menu = GetMenu( "FDSoloMultiplayerMenu" )
    soloUI.multiplayerMenu = menu
    AddButtonEventHandler( Hud_GetChild( menu, "HostMatch" ), UIE_CLICK, void function( var b )
    {
        if ( FDSolo_Busy() || IsConnected() ) return
        AdvanceMenu( soloUI.hostMenu )
    } )
    AddButtonEventHandler( Hud_GetChild( menu, "JoinMatch" ), UIE_CLICK, void function( var b ) { FDSolo_JoinMenu() } )
    AddMenuEventHandler( menu, eUIEvent.MENU_OPEN, void function() : ( menu )
    {
        UI_SetPresentationType( ePresentationType.NO_MODELS )
        FDSolo_Text( menu, "HostMatch", "Host Match" )
        FDSolo_Text( menu, "JoinMatch", "Join Match" )
        Hud_SetText( Hud_GetChild( menu, "Notice" ), "Work in progress. Only local network (LAN) play works for now." )
        Hud_SetText( Hud_GetChild( menu, "Status" ), "" )
        FDSolo_PlaceButtons( menu, [ "HostMatch", "JoinMatch" ], "Notice" )
        Hud_SetFocused( Hud_GetChild( menu, "HostMatch" ) )
    } )
    AddMenuFooterOption( menu, BUTTON_B, "#B_BUTTON_BACK", "#BACK" )
}

void function FDSolo_InitHost()
{
    var menu = GetMenu( "FDSoloHostMenu" )
    soloUI.hostMenu = menu
    AddButtonEventHandler( Hud_GetChild( menu, "HostGame" ), UIE_CLICK, void function( var b ) { FDSolo_HostGame() } )
    AddMenuEventHandler( menu, eUIEvent.MENU_OPEN, void function() : ( menu )
    {
        UI_SetPresentationType( ePresentationType.NO_MODELS )
        FDSolo_Text( menu, "HostGame", "Host Game" )
        Hud_SetText( Hud_GetChild( menu, "Status" ), "" )
        FDSolo_PlaceButtons( menu, [ "HostGame" ] )
        Hud_SetFocused( Hud_GetChild( menu, "HostGame" ) )
    } )
    AddMenuFooterOption( menu, BUTTON_B, "#B_BUTTON_BACK", "#BACK" )
}

void function FDSolo_HostGame()
{
    if ( FDSolo_Busy() || IsConnected() ) return
    if ( !FDSolo_LoadoutsReady() ) return
    // Friends see this PC's local address in Tab.
    SetConVarString( "fd_solo_share_address", "" )
    FDSolo_CloseToMain()
    FDSolo_StartFresh( false, true )
}

// Close the multiplayer screens and return to the Frontier Defense Expanded menu.
void function FDSolo_CloseToMain()
{
    for ( int i = 0; i < 4 && GetActiveMenu() != null && GetActiveMenu() != soloUI.menu; i++ )
        CloseActiveMenu()
}

void function FDSolo_JoinMenu()
{
    if ( FDSolo_Busy() || IsConnected() ) return
    if ( !FDSolo_LoadoutsReady() ) return
    FDSolo_OpenAddress( "join" )
}

void function FDSolo_OpenAddress( string mode )
{
    soloUI.addressMode = mode
    soloUI.message = ""
    AdvanceMenu( soloUI.addressMenu )
}

void function FDSolo_InitAddress()
{
    soloUI.addressMenu = GetMenu( "FDSoloAddressMenu" )
    AddButtonEventHandler( Hud_GetChild( soloUI.addressMenu, "Confirm" ), UIE_CLICK, void function( var b ) { FDSolo_AddressConfirm() } )
    RegisterButtonPressedCallback( KEY_ENTER, void function( var b ) { if ( GetTopNonDialogMenu() == soloUI.addressMenu ) FDSolo_AddressConfirm() } )
    AddMenuEventHandler( soloUI.addressMenu, eUIEvent.MENU_OPEN, FDSolo_AddressOpened )
    AddMenuFooterOption( soloUI.addressMenu, BUTTON_B, "#B_BUTTON_BACK", "#BACK" )
}

void function FDSolo_AddressOpened()
{
    UI_SetPresentationType( ePresentationType.NO_MODELS )
    var menu = soloUI.addressMenu
    // Join only. The host's address and port are shown in the host's Tab screen.
    Hud_SetText( Hud_GetChild( menu, "Title" ), "JOIN MATCH" )
    Hud_SetText( Hud_GetChild( menu, "Label" ), "HOST ADDRESS AND PORT" )
    Hud_SetText( Hud_GetChild( menu, "AddressBox" ), GetConVarString( "fd_solo_join_address" ) )
    Hud_SetText( Hud_GetChild( menu, "Confirm" ), "Join Game" )
    Hud_SetText( Hud_GetChild( menu, "Hint" ), "Enter the address and port from the host's Tab screen.\nExamples: 192.168.1.20:37015 or 10.0.0.5:37015. If you leave out the port, 37015 is used." )
    Hud_SetText( Hud_GetChild( menu, "Status" ), "" )
    Hud_SetFocused( Hud_GetChild( menu, "AddressBox" ) )
}

void function FDSolo_AddressConfirm()
{
    var menu = soloUI.addressMenu
    string raw = Hud_GetUTF8Text( Hud_GetChild( menu, "AddressBox" ) )
    string address = FDSolo_ParseAddress( raw, FDSOLO_DEFAULT_PORT )
    if ( address == "" ) { Hud_SetText( Hud_GetChild( menu, "Status" ), "Enter an address like 192.168.1.20:37015." ); return }
    SetConVarString( "fd_solo_join_address", address )
    FDSolo_CloseToMain()
    FDSolo_Join( address )
}

void function FDSolo_Join( string address )
{
    if ( FDSolo_Busy() || IsConnected() ) return
    if ( !FDSolo_LoadoutsReady() ) return
    FDRL_ClearSessionUI()
    // This PC joins as a client. It never starts or resumes its own run.
    SetConVarBool( "fd_solo_multiplayer", false )
    SetConVarBool( "fd_rl_resume", false )
    SetConVarBool( "fd_solo_test_run", false )
    soloUI.joining = true
    soloUI.joinedAsClient = true
    soloUI.joinAttempt++
    soloUI.returnPending = true
    SetConVarBool( "fd_solo_return", true )
    soloUI.message = "Connecting to " + address + "..."
    FDSolo_Draw()
    print( "[FDSOLO] Join requested: " + address )
    ClientCommand( "connect " + address )
    thread FDSolo_JoinWatch( address, soloUI.joinAttempt )
}

void function FDSolo_JoinWatch( string address, int attempt )
{
    float deadline = Time() + 45.0
    while ( Time() < deadline && attempt == soloUI.joinAttempt )
    {
        if ( IsConnected() ) { soloUI.joining = false; return }
        WaitFrame()
    }
    if ( attempt != soloUI.joinAttempt ) return
    soloUI.joining = false
    soloUI.joinedAsClient = false
    soloUI.returnPending = false
    SetConVarBool( "fd_solo_return", false )
    ClientCommand( "disconnect" )
    soloUI.message = "Could not reach " + address + ". Check the address and port, and that the host started a multiplayer run."
    print( "[FDSOLO] Join timed out: " + address )
    if ( GetTopNonDialogMenu() == soloUI.menu ) FDSolo_Draw()
}

void function FDSolo_CheckResume()
{
    if ( soloUI.checkingSave || soloUI.starting || !FDRL_ProfilesReady() ) return
    soloUI.resumeFound = false
    if ( !FDRL_RunStorageAvailable() ) { FDSolo_Draw(); return }
    soloUI.checkingSave = true
    FDSolo_Draw()
    table saved = FDRL_StoreLoad("run",true)
    soloUI.checkingSave = false
    if ( !saved.ok ) soloUI.message = "Could not read your saved run. Your saved files were kept."
    else if ( !saved.absent )
    {
        if ( !FDRL_RunMetadataValid(saved.payload) ) soloUI.message = "This saved run uses an unsupported format. Your saved files were kept."
        else soloUI.resumeFound = expect bool(saved.payload.unfinished)
    }
    FDSolo_Draw()
}

void function FDSolo_ReviewNewRun()
{
    if ( soloUI.checkingSave || soloUI.starting || IsFullyConnected() ) return
    soloUI.checkingSave = true
    table previous = FDRL_StoreLoad("run",true)
    soloUI.checkingSave = false
    if ( !previous.ok ) { soloUI.message="Could not read your saved run. Your saved files were kept."; FDSolo_Draw(); return }
    if ( previous.absent ) { FDSolo_StartFresh(); return }
    if ( !("unfinished" in previous.payload) || typeof previous.payload.unfinished != "bool" )
    { soloUI.message="This saved run uses an unsupported format. Your saved files were kept."; FDSolo_Draw(); return }
    if ( !previous.payload.unfinished ) { FDSolo_StartFresh(); return }
    soloUI.replacing = expect string(previous.identity)
    DialogData data
    data.header="REPLACE SAVED RUN?"
    data.message=soloUI.testRun ? "Starting a test run at wave 5 with 5000 coins replaces the previous run. Permanent progress is kept." : "Starting a new run replaces the previous run. Permanent progress is kept."
    AddDialogButton(data,"#CANCEL",void function() { soloUI.testRun = false })
    AddDialogButton(data,"Start New Run",FDSolo_ConfirmReplacement)
    OpenDialog(data)
}

void function FDSolo_ConfirmReplacement() { CloseAllDialogs(); thread FDSolo_ReplaceSavedRun() }
void function FDSolo_ReplaceSavedRun()
{
    if ( soloUI.checkingSave || soloUI.starting || IsFullyConnected() ) return
    if(!FDSolo_LoadoutsReady()) return
    soloUI.checkingSave=true
    bool ok = FDRL_StoreFinish(soloUI.replacing)
    soloUI.checkingSave=false
    if ( !ok ) { soloUI.message="Could not replace your saved run. Your previous run was kept."; FDSolo_Draw(); return }
    FDSolo_StartFresh()
}

void function FDSolo_ResumeMenu( var button ) { thread FDSolo_LoadResume() }
void function FDSolo_LoadResume()
{
    if ( !FDSolo_ResumeAvailable() || IsFullyConnected() ) return
    soloUI.checkingSave=true
    FDSolo_Draw()
    table previous=FDRL_StoreLoad("run",true)
    soloUI.checkingSave=false
    FDSolo_Draw()
    soloUI.resumeFound = expect bool(previous.ok) && !expect bool(previous.absent) && FDRL_RunMetadataValid(previous.payload) && expect bool(previous.payload.unfinished)
    if ( !soloUI.resumeFound )
    { soloUI.message=!previous.ok ? "Could not read your saved run. Your saved files were kept." : "There is no saved run you can resume. Your saved files were kept."; FDSolo_Draw(); return }
    soloUI.resuming = expect string(previous.identity)
    SetConVarString("fd_solo_map",expect string(previous.payload.map))
    SetConVarString("fd_solo_playlist",expect string(previous.payload.playlist))
    soloUI.message="Resume wave "+(previous.payload.wave+1)+" on "+Localize(GetMapDisplayName(expect string(previous.payload.map)))
    FDSolo_Draw()
    DialogData data
    data.header="RESUME PREVIOUS RUN?"
    data.message=soloUI.message
    AddDialogButton(data,"#CANCEL")
    AddDialogButton(data,"Resume previous run",FDSolo_ConfirmResume)
    OpenDialog(data)
}

void function FDSolo_ConfirmResume() { CloseAllDialogs(); thread FDSolo_VerifyResumeSelection() }
void function FDSolo_VerifyResumeSelection()
{
    if ( soloUI.checkingSave || soloUI.starting || IsFullyConnected() ) return
    soloUI.checkingSave=true
    table current=FDRL_StoreLoad("run",true)
    soloUI.checkingSave=false
    if ( !current.ok || current.absent || current.identity!=soloUI.resuming || !FDRL_RunMetadataValid(current.payload) || !current.payload.unfinished )
    { soloUI.message="Your saved run changed or could not be checked. Select Resume again."; FDSolo_Draw(); return }
    FDSolo_StartFresh(true)
}

void function FDSolo_StartFresh( bool resume = false, bool multiplayer = false )
{
    if ( soloUI.starting || soloUI.joining || IsFullyConnected() ) return
    if(!FDSolo_LoadoutsReady()) return
    string mapName = GetConVarString( "fd_solo_map" )
    string playlist = GetConVarString( "fd_solo_playlist" )
    if ( !FDSolo_ValidPair( mapName, playlist ) ) { soloUI.message = "Choose an installed FD map and difficulty."; FDSolo_Draw(); return }
    int port = GetConVarInt( "fd_solo_port" )
    if ( port < 1024 || port > 65535 ) { soloUI.message = "Invalid local port. Set fd_solo_port to 1024-65535."; FDSolo_Draw(); return }
    if ( port != FDSolo_LaunchPort() ) { soloUI.message = "Port changes need a restart. Update your launch port before restarting Northstar."; FDSolo_Draw(); return }
    FDRL_ClearSessionUI()
    SetConVarBool("fd_rl_resume",resume)
    // Arm only this validated launch. Normal Start and Resume always clear it.
    SetConVarBool("fd_solo_test_run",!resume && soloUI.testRun)
    if ( multiplayer ) SetConVarBool( "fd_solo_test_run", false )
    soloUI.testRun = false
    soloUI.multiplayer = multiplayer && !resume
    soloUI.joinedAsClient = false
    soloUI.starting = true
    soloUI.message = soloUI.multiplayer ? "Starting multiplayer match..." : "Starting match..."
    soloUI.attempt++
    int attempt = soloUI.attempt
    FDSolo_Draw()
    thread FDSolo_Launch( mapName, playlist, port, attempt, soloUI.multiplayer )
}

bool function FDSolo_LoadoutsReady()
{
    if (GetConVarBool("fd_rl_local_progression") && !FDRL_ProfilesReady())
    {
        soloUI.message=FDRL_ProfileSelectionError()!="" ? FDRL_ProfileSelectionError() : "Choose a profile before starting."
        FDSolo_Draw()
        if (FDRL_ProfileNeedsChoice()) FDRL_CreateProfileDialog(true)
        return false
    }
    if(!GetConVarBool("fd_rl_local_progression") || FDRL_LobbyProfileReady() && !FDRL_LobbySavePending()) return true
    FDRL_RetryLobbySave()
    soloUI.message=FDRL_LobbySaveStatus()+"\nStart again after the save finishes."
    FDSolo_Draw()
    print("[FDSOLO] " + soloUI.message)
    return false
}

void function FDSolo_Launch( string mapName, string playlist, int port, int attempt, bool multiplayer = false )
{
    WaitFrame()
    if ( attempt != soloUI.attempt || !soloUI.starting ) return
    SetConVarBool( "ns_auth_allow_insecure", true )
    SetConVarBool( "ns_report_server_to_masterserver", false )
    SetConVarBool( "ns_report_sp_server_to_masterserver", false )
    SetConVarBool( "ns_should_return_to_lobby", false )
    SetConVarBool( "fd_solo_active", true )
    // The server reads this to allow joins and to skip all run saves.
    SetConVarBool( "fd_solo_multiplayer", multiplayer )
    SetConVarBool( "fd_solo_return", true )
    soloUI.returnPending = true
    soloUI.host = true
    SetConVarInt( "fd_solo_session", GetConVarInt( "fd_solo_session" ) + 1 )
    SetConVarInt( "hostport", port )
    SetConVarInt( "ns_fd_min_numplayers_to_start", 1 )
    print("[FDSOLO] Launch requested: "+mapName+" / "+playlist+(multiplayer ? " / multiplayer" : " / solo"))
    ClientCommand( "setplaylist " + playlist )
    // Difficulty lives on the inherited gamemode, not just the playlist label.
    // The engine resolves fd_easy/normal/hard/master/insane to the fd script mode.
    ClientCommand( "mp_gamemode " + playlist )
    // map creates a new SERVER VM; native wave retries do not reload it.
    ClientCommand( "map " + mapName )
    float deadline = Time() + 60.0
    while ( Time() < deadline && attempt == soloUI.attempt )
    {
        if ( IsFullyConnected() && uiGlobal.loadedLevel==mapName ) { soloUI.starting = false; return }
        WaitFrame()
    }
    if ( attempt != soloUI.attempt ) return
    soloUI.starting = false
    soloUI.host = false
    soloUI.multiplayer = false
    SetConVarBool( "fd_solo_active", false )
    SetConVarBool( "fd_solo_multiplayer", false )
    SetConVarBool( "fd_solo_return", false )
    SetConVarBool( "fd_solo_test_run", false )
    soloUI.message = "Match did not start. Check the local port and Northstar logs, then try again."
    if ( GetTopNonDialogMenu() == soloUI.menu ) FDSolo_Draw()
}

void function FDSolo_MainMenuOpen()
{
    SetConVarBool( "fd_solo_test_run", false )
    soloUI.testRun = false
    soloUI.leaving = false
    soloUI.connected = false
    soloUI.host = false
    soloUI.multiplayer = false
    soloUI.joining = false
    soloUI.joinAttempt++
    soloUI.address = ""
    SetConVarBool( "fd_solo_multiplayer", false )
    if ( !soloUI.returnPending && !GetConVarBool( "fd_solo_return" ) ) return
    soloUI.returnPending = false
    SetConVarBool( "fd_solo_return", false )
    SetConVarBool( "fd_solo_active", false )
    soloUI.attempt++
    soloUI.starting = false
    soloUI.message = ""
    thread FDSolo_OpenAfterReturn()
    FDRL_ClearSessionUI()
}

void function FDSolo_OpenAfterReturn()
{
    // Shutdown can finish after MainMenu opens. Wait for the engine to settle.
    wait 0.5
    while ( IsFullyConnected() ) WaitFrame()
    // A joined player keeps the engine's disconnect reason (such as a solo run
    // or a full match) on screen until they close it.
    bool client = soloUI.joinedAsClient
    soloUI.joinedAsClient = false
    if ( client )
    {
        while ( GetActiveMenu() != null && IsDialog( GetActiveMenu() ) ) WaitFrame()
    }
    else CloseAllDialogs()
    AdvanceMenu( soloUI.menu )
    print( "[FDSOLO] Returned to map and difficulty selection" )
}

void function FDSolo_ProfileChanged()
{
    soloUI.resumeFound=false
    soloUI.resuming=""
    soloUI.replacing=""
    soloUI.message=""
    if (GetTopNonDialogMenu()==soloUI.menu) FDSolo_Draw()
    thread FDSolo_ProfileResumeRefresh()
}

bool function FDSolo_ProfileSelectionBusy()
{
    return soloUI.starting || soloUI.checkingSave || soloUI.leaving
}

void function FDSolo_ProfileResumeRefresh()
{
    while (FDRL_ProfileChanging()) WaitFrame()
    waitthread FDSolo_CheckResume()
    if (GetTopNonDialogMenu()==soloUI.menu) FDSolo_Draw()
}

void function FDSolo_Connection( string address, bool host, bool multiplayer = false )
{
    SetConVarBool("fd_solo_active",true)
    soloUI.connected = true
    soloUI.joining = false
    soloUI.host = host
    soloUI.multiplayer = multiplayer
    soloUI.address = address
    soloUI.returnPending = true
    SetConVarBool( "fd_solo_return", true )
}

void function FDSolo_ShowConnection( var button )
{
    if ( !FDSolo_HasConnection() ) return
    DialogData data
    data.header = "MULTIPLAYER / JOIN ADDRESS"
    data.message = "Friends choose Join Multiplayer Game and enter: " + soloUI.address + "\nEveryone needs the same mods."
    if ( soloUI.address.find( "LAN-IP:" ) == 0 ) data.message = "This PC's address was not found. Start a new multiplayer run and enter the address to share.\nPort: " + GetConVarInt( "hostport" )
    AddDialogButton( data, "#OK" )
    OpenDialog( data )
}

// True for a friend who joined someone else's match.
bool function FDSolo_IsGuest()
{
    return soloUI.connected && !soloUI.host
}

bool function FDSolo_HasConnection()
{
    // Solo runs do not accept joins, so they have no address to share.
    return soloUI.connected && soloUI.multiplayer
}

bool function FDSolo_LeaveMenu( bool fromTitanSelection = false )
{
    if ( soloUI.leaving ) return true
    if ( !soloUI.connected && !GetConVarBool( "fd_solo_active" ) ) return false
    DialogData data
    data.header = soloUI.host ? "END LOCAL MATCH?" : "LEAVE MATCH?"
    data.message = soloUI.host ? "This ends the match for everyone." : "The host's match continues."
    AddDialogButton( data, "#CANCEL" )
    if ( fromTitanSelection && soloUI.host )
    {
        data.message = "Return to the main menu. Your profile and any saved run will be kept."
        AddDialogButton( data, "Leave match", void function() { FDSolo_RequestLeave("setup") } )
        OpenDialog( data )
        return true
    }
    if ( soloUI.host && soloUI.multiplayer )
    {
        data.header = "END MULTIPLAYER RUN?"
        data.message = "Multiplayer runs are not saved. This ends the match for everyone. Permanent progress is kept."
        if ( GetConVarBool("fd_rl_local_progression") ) AddDialogButton( data, "End match", FDSolo_Abandon )
        else AddDialogButton( data, "End match", FDSolo_ConfirmLeave )
        OpenDialog( data )
        return true
    }
    if ( GetConVarBool("fd_rl_local_progression") && soloUI.host )
    {
        data.message=FDRL_RunStorageAvailable() ? "Saving during combat restarts this wave with a fresh Pilot and zero Titan meter. Your permanent progress is kept." : "Run saving is off in settings. Leaving keeps your permanent progress and existing run saves."
        AddDialogButton(data,"Leave and abandon",FDSolo_Abandon)
        if ( FDRL_RunStorageAvailable() ) AddDialogButton(data,"Save and leave game",FDSolo_SaveLeave)
        OpenDialog(data)
        return true
    }
    AddDialogButton( data, "#YES", FDSolo_ConfirmLeave )
    OpenDialog( data )
    return true
}

void function FDSolo_Abandon() { FDSolo_RequestLeave("abandon") }
void function FDSolo_SaveLeave() { FDSolo_RequestLeave("save") }

void function FDSolo_RequestLeave(string action)
{
    if ( soloUI.leaving || !IsFullyConnected() ) return
    soloUI.leaving = true
    CloseAllDialogs()
    thread FDSolo_BeginLeave(action)
}

void function FDSolo_BeginLeave(string action)
{
    // Let the clicked confirmation finish closing before opening its status.
    WaitFrame()
    if ( !IsFullyConnected() ) { soloUI.leaving=false; return }
    DialogData data
    data.header = action == "save" ? "SAVING AND LEAVING..." : action == "setup" ? "LEAVING MATCH..." : "ABANDONING MATCH..."
    data.message = "Checking your saved progress. Please wait."
    data.showSpinner = true
    data.forceChoice = true
    OpenDialog(data)
    ClientCommand("cmd fd_rl_leave " + action)
}

void function FDSolo_LeaveFailed(string message)
{
    soloUI.leaving = false
    CloseAllDialogs()
    DialogData data
    data.header = "COULD NOT LEAVE MATCH"
    data.message = message
    AddDialogButton(data,"#OK")
    OpenDialog(data)
}

void function FDSolo_ReturnToMainMenu()
{
    var returnUI=FDSolo_ReturnToMainMenuUI.bindenv(getroottable())
    returnUI()
}
void function FDSolo_ReturnToMainMenuUI()
{
    // Completed reports return to setup through the existing main-menu hook.
    bool reportReturn = FDRL_ReportActive() && GetTopNonDialogMenu() == GetMenu("PostGameMenu")
    soloUI.leaving = false
    soloUI.returnPending = reportReturn
    SetConVarBool("fd_solo_return",reportReturn)
    SetConVarBool("fd_solo_active",false)
    soloUI.starting = false
    soloUI.message = ""
    soloUI.attempt++
    CloseAllDialogs()
    FDRL_ClearSessionUI()
    ClientCommand("disconnect")
}

void function FDSolo_ConfirmLeave()
{
    CloseAllDialogs()
    if ( soloUI.host ) ClientCommand( "cmd fd_solo_stop" )
    else FDSolo_ReturnToSelection()
}

void function FDSolo_ReturnToSelection()
{
    soloUI.returnPending = true
    SetConVarBool( "fd_solo_return", true )
    soloUI.starting = false
    soloUI.attempt++
    CloseAllDialogs()
    ClientCommand( "disconnect" )
}
#endif

#if SERVER
void function FDSolo_ServerInit()
{
    if ( GAMETYPE != "fd" || !GetConVarBool( "fd_solo_active" ) ) return
    SetConVarBool( "ns_should_return_to_lobby", false )
    AddClientCommandCallback( "fd_solo_info", FDSolo_InfoCommand )
    AddClientCommandCallback( "fd_solo_stop", FDSolo_StopCommand )
    AddClientCommandCallback( "fd_rl_report_continue", FDRL_ReportContinue )
    AddCallback_OnClientConnected( void function( entity p ) { thread FDSolo_CheckJoin( p ); thread FDSolo_InfoDelayed( p ) } )
    AddCallback_OnClientDisconnected( void function( entity p ) { thread FDSolo_InfoAfterLeave() } )
    AddCallback_GameStateEnter( eGameState.Postmatch, FDSolo_Postmatch )
    print( "[FDSOLO] New local run " + GetConVarInt( "fd_solo_session" ) + " " + GetMapName() + " / " + GetCurrentPlaylistName() + ( GetConVarBool( "fd_solo_multiplayer" ) ? " / multiplayer" : " / solo" ) )
}

bool function FDSolo_StopCommand( entity p, array<string> args )
{
    if ( !NSIsPlayerLocalPlayer( p ) ) return true
    if ( GetConVarBool("fd_rl_local_progression") ) { FDRL_LeaveCommand(p,["abandon"]); return true }
    FDSolo_EndLocalMatch()
    return true
}

string function FDSolo_Address()
{
    int port = GetConVarInt( "hostport" )
    // The host may share a VPN, tunnel or public address instead of this PC's own.
    string shared = FDSolo_ParseAddress( GetConVarString( "fd_solo_share_address" ), port )
    if ( GetConVarBool( "fd_solo_multiplayer" ) && shared != "" ) return shared
    string address = FDSolo_FormatIP( GetConVarInt( "hostip" ) )
    if ( address == "" || address == "127.0.0.1" ) address = GetConVarString( "fd_solo_lan_hint" )
    return address + ":" + port
}

int function FDSolo_HumanCount()
{
    int count = 0
    foreach ( entity p in GetPlayerArray() )
        if ( IsValid( p ) && !p.IsBot() ) count++
    return count
}

void function FDSolo_CheckJoin( entity p )
{
    p.EndSignal( "OnDestroy" )
    WaitFrame()
    if ( NSIsPlayerLocalPlayer( p ) || p.IsBot() ) return
    if ( !GetConVarBool( "fd_solo_multiplayer" ) )
    {
        print( "[FDSOLO] Join refused: solo run" )
        NSDisconnectPlayer( p, "This is a solo run. Ask the host to start a multiplayer run." )
        return
    }
    if ( FDSolo_HumanCount() > FDSOLO_MAX_PLAYERS )
    {
        print( "[FDSOLO] Join refused: match full" )
        NSDisconnectPlayer( p, "This match is full. Up to " + FDSOLO_MAX_PLAYERS + " players can play." )
    }
}

void function FDSolo_InfoDelayed( entity p )
{
    p.EndSignal( "OnDestroy" )
    wait 3.0
    FDSolo_InfoAll()
}

void function FDSolo_InfoAfterLeave()
{
    // The leaving player still exists during its disconnect callback.
    WaitFrame()
    FDSolo_InfoAll()
}

void function FDSolo_InfoAll()
{
    foreach ( entity p in GetPlayerArray() )
        if ( IsValid( p ) && !p.IsBot() ) FDSolo_InfoCommand( p, [] )
}

bool function FDSolo_InfoCommand( entity p, array<string> args )
{
    string mode = GetConVarBool( "fd_solo_multiplayer" ) ? "1" : "0"
    ServerToClientStringCommand( p, "FDSoloInfo " + FDSolo_Address() + " " + ( NSIsPlayerLocalPlayer( p ) ? "1" : "0" ) + " " + mode + " " + FDSolo_HumanCount() + " " + FDSOLO_MAX_PLAYERS )
    return true
}

void function FDSolo_Postmatch()
{
    thread FDSolo_Finish()
}

void function FDSolo_Finish()
{
    // Preserve native result/fade time, then leave before native lobby/rotation.
    wait GAME_POSTMATCH_LENGTH
    bool saved=FDRL_CanFinishExit()
    if ( FDRL_ReportOwnsEnd() )
    {
        foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA)) thread FDRL_ReportShow(player)
        return
    }
    if(!saved) return
    FDSolo_EndLocalMatch()
}

void function FDSolo_EndLocalMatch()
{
    if ( soloServerEnding ) return
    soloServerEnding = true
    thread FDSolo_VerifiedShutdown()
}

void function FDSolo_VerifiedShutdown()
{
    // End living Pilot resource threads while their network vars still exist.
    foreach (entity player in GetPlayerArray()) player.Signal("OnDeath")
    // Stop native Titan resource threads before disconnect unregisters netvars.
    // The checkpoint and permanent record have already been verified.
    foreach ( entity soul in GetEntArrayByClass_Expensive("titan_soul") )
        soul.Signal("OnTitanDeath")
    WaitFrame()
    if ( GetPlayerArray().len()==1 )
    {
        foreach ( entity p in GetPlayerArray() )
            if ( NSIsPlayerLocalPlayer(p) ) ServerToClientStringCommand(p,"FDSoloReturn")
        return
    }
    foreach ( entity p in GetPlayerArray() )
        if ( !NSIsPlayerLocalPlayer( p ) ) ServerToClientStringCommand( p, "FDSoloReturn" )
    thread FDSolo_DisconnectHost()
}

void function FDSolo_DisconnectHost()
{
    wait 0.5
    foreach ( entity p in GetPlayerArray() )
        if ( NSIsPlayerLocalPlayer( p ) ) ServerToClientStringCommand( p, "FDSoloReturn" )
}
#endif

#if CLIENT
bool soloClientLeaving = false
bool soloClientFastIntro = false

bool function FDSolo_FastIntroClient()
{
    return soloClientFastIntro
}

bool function FDSolo_ClientLeaving()
{
    return soloClientLeaving
}

void function FDSolo_ClientInit()
{
    if ( GAMETYPE != "fd" ) return
    soloClientFastIntro=GetConVarBool("fd_solo_active") && GetConVarBool("fd_solo_test_run")
    AddServerToClientStringCommandCallback( "FDSoloInfo", FDSolo_InfoReceived )
    AddServerToClientStringCommandCallback( "FDSoloReturn", void function( array<string> args )
    {
        // Netvar callbacks can arrive while the UI disconnects this client.
        soloClientLeaving = true
        RunUIScript( "FDSolo_ReturnToMainMenu" )
    } )
    AddServerToClientStringCommandCallback( "FDSoloLeaveFailed", void function( array<string> args )
    { if ( args.len()==1 ) RunUIScript("FDSolo_LeaveFailed",FDRL_HexDecode(args[0])) } )
    // The server also sends after connect; no unsupported command sent to other FD servers.
}

void function FDSolo_InfoReceived( array<string> args )
{
    if ( args.len() < 2 ) return
    bool multiplayer = args.len() == 5 && args[2] == "1"
    RunUIScript( "FDSolo_Connection", args[0], args[1] == "1", multiplayer )
    FDRL_TabSetJoin( multiplayer ? "MULTIPLAYER  |  JOIN " + args[0] + "  |  PLAYERS " + args[3] + "/" + args[4] : "" )
}
#endif
