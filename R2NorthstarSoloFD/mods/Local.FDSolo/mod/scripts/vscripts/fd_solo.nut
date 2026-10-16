untyped
globalize_all_functions

const array<string> FDSOLO_MAPS = [ "mp_angel_city", "mp_black_water_canal", "mp_colony02", "mp_drydock", "mp_forwardbase_kodai", "mp_glitch", "mp_grave", "mp_homestead", "mp_relic02", "mp_rise", "mp_thaw", "mp_wargames" ]
const array<string> FDSOLO_PLAYLISTS = [ "fd_easy", "fd_normal", "fd_hard", "fd_master", "fd_insane" ]
const array<string> FDSOLO_DIFFICULTIES = [ "Easy", "Regular", "Hard", "Master", "Insane" ]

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
    bool preparingMenu = false
    bool menuReady = false
    bool menuExiting = false
    int menuExitSerial = 0
    string menuTarget = ""
} soloUI
#endif
#if SERVER
bool soloServerEnding = false
table<entity,string> soloMenuStarts
#endif

bool function FDSolo_ValidPair( string mapName, string playlist )
{
    return FDSOLO_MAPS.contains( mapName ) && FDSOLO_PLAYLISTS.contains( playlist )
}

bool function FDSolo_IsMenuContext()
{
    if ( !GetConVarBool("fd_solo_menu") ) return false
    #if UI
        return uiGlobal.loadedLevel == "mp_lobby"
    #else
        return GetMapName() == "mp_lobby"
    #endif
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

void function FDSolo_OpenLoadouts( string type )
{
    if ( soloUI.starting || soloUI.preparingMenu || soloUI.menuExiting ) return
    if ( !IsFullyConnected() )
    {
        if(!GetConVarBool("fd_rl_local_progression")) { FDSolo_OfflineError("Enable local progression to customize saved Solo FD loadouts.");return }
        if ( !FDSolo_LoadoutsReady() ) return
        soloUI.preparingMenu = true
        soloUI.menuReady = false
        soloUI.menuTarget = type
        soloUI.message = "Loading native loadout menus..."
        FDSolo_Draw()
        SetConVarBool("fd_solo_menu",true)
        SetConVarBool("ns_auth_allow_insecure",true)
        SetConVarBool("ns_report_server_to_masterserver",false)
        SetConVarBool("ns_report_sp_server_to_masterserver",false)
        SetConVarBool("ns_should_return_to_lobby",false)
        ClientCommand("setplaylist tdm")
        ClientCommand("mp_gamemode tdm")
        ClientCommand("map mp_lobby")
        thread FDSolo_MenuLoadTimeout()
        return
    }
    if ( FDSolo_IsMenuContext() && !soloUI.menuReady ) return
    AdvanceMenu( GetMenu( type == "pilot" ? "EditPilotLoadoutsMenu" : "EditTitanLoadoutsMenu" ) )
}

void function FDSolo_MenuLoadTimeout()
{
    float deadline = Time()+120.0
    while ( soloUI.preparingMenu && Time()<deadline ) wait 0.2
    if ( !soloUI.preparingMenu ) return
    soloUI.preparingMenu=false
    soloUI.message="Native loadout menus could not load. Your saved files were kept. Return and try again."
    CloseAllDialogs()
    AdvanceMenu(soloUI.menu)
    FDSolo_Draw()
}

void function FDSolo_MenuProfileReady() { soloUI.menuReady=true }

void function FDSolo_MenuLevelReady()
{
    float deadline=Time()+110.0
    AdvanceMenu(soloUI.menu)
    while(FDSolo_IsMenuContext() && Time()<deadline)
    {
        if(soloUI.menuReady && FDRL_NativeLoadoutMenusReady())
        {
            soloUI.preparingMenu=false
            soloUI.message=""
            FDSolo_Draw()
            FDSolo_OpenLoadouts(soloUI.menuTarget)
            return
        }
        wait 0.1
    }
}

void function FDSolo_ExitMenuContext(string action)
{
    if(soloUI.menuExiting || !FDSolo_IsMenuContext()) return
    soloUI.menuExiting=true
    soloUI.message="Saving loadouts..."
    FDSolo_Draw()
    // Use the same CLIENT queue as framework edits and next-loadout selection.
    int serial=++soloUI.menuExitSerial
    RunClientScript("FDSolo_RequestMenuExit",action,serial)
    thread FDSolo_MenuExitTimeout(serial)
}

void function FDSolo_MenuExitTimeout(int serial)
{
    float deadline=Time()+120.0
    while(soloUI.menuExiting && serial==soloUI.menuExitSerial && Time()<deadline) wait 0.2
    if(!soloUI.menuExiting || serial!=soloUI.menuExitSerial) return
    soloUI.menuExiting=false
    soloUI.message="Loadout save confirmation timed out. Stay here and try again."
    FDSolo_Draw()
}

void function FDSolo_MenuExitResult(string action,bool ok,int serial)
{
    if(!FDSolo_IsMenuContext() || !soloUI.menuExiting || serial!=soloUI.menuExitSerial) return
    soloUI.menuExiting=false
    if(!ok)
    {
        soloUI.message="Loadouts could not be saved. Your earlier save was kept. Try again before leaving."
        FDSolo_Draw()
        return
    }
    if(action=="start") { thread FDSolo_StartAfterMenuSave(serial); return }
    thread FDSolo_CloseMenuToMain()
}

void function FDSolo_CloseMenuToMain()
{
    soloUI.menuExiting=true
    WaitFrame()
    UI_SetPresentationType(ePresentationType.INACTIVE)
    CloseAllMenus()
    // Let the CLIENT clear its menu camera before its scene/entities go away.
    wait 0.1
    SetConVarBool("fd_solo_menu",false)
    soloUI.menuReady=false
    Disconnect()
}

void function FDSolo_StartAfterMenuSave(int serial)
{
    soloUI.starting=true
    int attempt=++soloUI.attempt
    string mapName=GetConVarString("fd_solo_map")
    soloUI.returnPending=true
    soloUI.message="Starting match..."
    FDSolo_Draw()
    WaitFrame()
    UI_SetPresentationType(ePresentationType.INACTIVE)
    CloseAllMenus()
    // This CLIENT queue runs after the native camera cleanup, then acknowledges
    // readiness to the lobby server's normal map-change handler.
    RunClientScript("FDSolo_RequestMenuMapStart",serial)
    float deadline=Time()+90.0
    while(Time()<deadline && attempt==soloUI.attempt)
    {
        if(IsFullyConnected() && uiGlobal.loadedLevel==mapName)
        { soloUI.starting=false;soloUI.menuReady=false;return }
        wait 0.1
    }
    if(attempt!=soloUI.attempt) return
    soloUI.starting=false
    soloUI.message="Match did not start. Your loadouts were saved. Return and try Start again."
    if(GetTopNonDialogMenu()==soloUI.menu) FDSolo_Draw()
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
    Hud_AddEventHandler( mapButton, UIE_CLICK, void function( var b ) { FDSolo_OpenSubmenu( "FDSoloMapsMenu" ) } )
    Hud_AddEventHandler( difficultyButton, UIE_CLICK, void function( var b ) { FDSolo_OpenSubmenu( "FDSoloDifficultyMenu" ) } )
    AddComboButtonHeader( soloUI.controls, 1, "CUSTOMIZE" )
    var pilotButton = AddComboButton( soloUI.controls, 1, 0, "Pilot" )
    var titanButton = AddComboButton( soloUI.controls, 1, 1, "#TITAN" )
    Hud_AddEventHandler(pilotButton,UIE_CLICK,void function(var b){FDSolo_OpenLoadouts("pilot")})
    Hud_AddEventHandler(titanButton,UIE_CLICK,void function(var b){FDSolo_OpenLoadouts("titan")})
    AddComboButtonHeader( soloUI.controls, 2, "#MENU_HEADER_SETTINGS" )
    var controlsButton = AddComboButton( soloUI.controls, 2, 0, "#CONTROLS" )
    var audioButton = AddComboButton( soloUI.controls, 2, 1, "#AUDIO" )
    var videoButton = AddComboButton( soloUI.controls, 2, 2, "#VIDEO" )
    Hud_AddEventHandler( controlsButton, UIE_CLICK, void function( var b ) { FDSolo_OpenSubmenu( "ControlsMenu" ) } )
    Hud_AddEventHandler( audioButton, UIE_CLICK, void function( var b ) { FDSolo_OpenSubmenu( "AudioMenu" ) } )
    Hud_AddEventHandler( videoButton, UIE_CLICK, void function( var b ) { FDSolo_OpenSubmenu( "VideoMenu" ) } )
    ComboButtons_Finalize( soloUI.controls )
    AddButtonEventHandler( Hud_GetChild( soloUI.menu, "Start" ), UIE_CLICK, void function( var b ) { FDSolo_Start() } )
    AddButtonEventHandler( Hud_GetChild( soloUI.menu, "Resume" ), UIE_CLICK, FDSolo_ResumeMenu )
    AddButtonEventHandler( Hud_GetChild( soloUI.menu, "Back" ), UIE_CLICK, void function( var b ) { FDSolo_Back() } )
    AddMenuEventHandler( soloUI.menu, eUIEvent.MENU_OPEN, void function()
    {
        UI_SetPresentationType( ePresentationType.NO_MODELS )
        thread FDSolo_CheckResume()
        FDSolo_Draw()
        thread FDSolo_InitialFocus()
    } )
    AddMenuEventHandler( soloUI.menu, eUIEvent.MENU_NAVIGATE_BACK, FDSolo_Back )
    AddMenuFooterOption( soloUI.menu, BUTTON_B, "#B_BUTTON_BACK", "#BACK" )
    thread FDSolo_MenuVisibility()
}

void function FDSolo_MenuVisibility()
{
    while(true)
    {
        var top=GetTopNonDialogMenu()
        foreach(var menu in [soloUI.menu,soloUI.maps,soloUI.difficulty])
            if(menu!=null) Hud_SetVisible(menu,menu==top)
        WaitFrame()
    }
}

bool function FDSolo_Starting() { return soloUI.starting }
void function FDSolo_OfflineError(string message) { soloUI.message=message; FDSolo_Draw() }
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
    var start = Hud_GetChild( menu, "Start" )
    var resume = Hud_GetChild( menu, "Resume" )
    Hud_SetPos( start, left, top )
    Hud_SetSize( start, buttonWidth, buttonHeight )
    Hud_SetPos( resume, left, top + buttonHeight + gap )
    Hud_SetSize( resume, buttonWidth, buttonHeight )
    int setupY = top + buttonHeight + gap * 2
    if ( showResume ) setupY += buttonHeight + gap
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
    AddMenuFooterOption( soloUI.difficulty, BUTTON_B, "#B_BUTTON_BACK", "#BACK" )
}

void function FDSolo_Draw()
{
    string mapName = GetConVarString( "fd_solo_map" )
    string playlist = GetConVarString( "fd_solo_playlist" )
    if ( !FDSOLO_MAPS.contains( mapName ) ) { mapName = "mp_black_water_canal"; SetConVarString( "fd_solo_map", mapName ) }
    if ( !FDSOLO_PLAYLISTS.contains( playlist ) ) { playlist = "fd_hard"; SetConVarString( "fd_solo_playlist", playlist ) }
    FDSolo_Text( soloUI.menu, "Start", soloUI.starting ? "Starting match..." : "Start New Run" )
    FDSolo_Text( soloUI.menu, "Resume", "Resume Previous Run" )
    FDSolo_Text( soloUI.menu, "Back", soloUI.starting ? "Cancel Start" : "Back" )
    RuiSetImage( Hud_GetRui( Hud_GetChild( soloUI.menu, "MapImage" ) ), "basicImage", GetMapImageForMapName( mapName ) )
    Hud_SetText( Hud_GetChild( soloUI.menu, "MapName" ), Localize( GetMapDisplayName( mapName ) ) )
    Hud_SetText( Hud_GetChild( soloUI.menu, "ModeName" ), "FRONTIER DEFENSE / " + FDSOLO_DIFFICULTIES[FDSOLO_PLAYLISTS.find( playlist )] )
    Hud_SetText( Hud_GetChild( soloUI.menu, "Message" ), soloUI.message )
    foreach ( string name in [ "Start", "ButtonRow0x0", "ButtonRow0x1", "ButtonRow1x0", "ButtonRow1x1", "ButtonRow2x0", "ButtonRow2x1", "ButtonRow2x2" ] )
        Hud_SetEnabled( Hud_GetChild( soloUI.menu, name ), !soloUI.starting && !soloUI.preparingMenu && !soloUI.menuExiting )
    Hud_SetEnabled( Hud_GetChild( soloUI.menu, "Resume" ), FDSolo_ResumeAvailable() )
    bool showResume = FDSolo_ResumeAvailable()
    Hud_SetVisible(Hud_GetChild(soloUI.menu,"Resume"),showResume)
    soloUI.controls.navUpButton = Hud_GetChild( soloUI.menu, showResume ? "Resume" : "Start" )
    Hud_SetNavDown(Hud_GetChild(soloUI.menu,"Start"),Hud_GetChild(soloUI.menu,showResume ? "Resume" : "ButtonRow0x0"))
    Hud_SetNavUp(Hud_GetChild(soloUI.menu,"Start"),Hud_GetChild(soloUI.menu,"ButtonRow2x0"))
    Hud_SetNavUp(Hud_GetChild(soloUI.menu,"Resume"),Hud_GetChild(soloUI.menu,"Start"))
    Hud_SetNavDown(Hud_GetChild(soloUI.menu,"Resume"),Hud_GetChild(soloUI.menu,"ButtonRow0x0"))
    Hud_SetNavDown(Hud_GetChild(soloUI.menu,"Back"),Hud_GetChild(soloUI.menu,"Start"))
    foreach ( string name in [ "ButtonRow0x0", "ButtonRow0x1" ] )
        Hud_SetNavUp( Hud_GetChild( soloUI.menu, name ), soloUI.controls.navUpButton )
    if ( !showResume && GetFocus()==Hud_GetChild(soloUI.menu,"Resume") ) Hud_SetFocused(Hud_GetChild(soloUI.menu,"Start"))
    // Normal Back lives in the native footer. Keep an explicit launch cancel.
    Hud_SetVisible( Hud_GetChild( soloUI.menu, "Back" ), soloUI.starting )
    if ( soloUI.starting ) Hud_SetFocused( Hud_GetChild( soloUI.menu, "Back" ) )
    else if ( GetFocus() == Hud_GetChild( soloUI.menu, "Back" ) ) Hud_SetFocused( Hud_GetChild( soloUI.menu, "Start" ) )
    FDSolo_Layout( showResume )
    SetBlurEnabled( false )
}

void function FDSolo_Open( var button )
{
    if ( soloUI.starting || IsFullyConnected() && !FDSolo_IsMenuContext() ) return
    soloUI.message = ""
    AdvanceMenu( soloUI.menu )
}

void function FDSolo_Back()
{
    if(soloUI.menuExiting) return
    if(FDSolo_IsMenuContext())
    {
        if(!soloUI.menuReady)
        {
            soloUI.preparingMenu=false
            thread FDSolo_CloseMenuToMain()
            return
        }
        FDSolo_ExitMenuContext("back")
        return
    }
    if ( soloUI.starting )
    {
        // Before engine map loading takes control, Back cancels this attempt.
        soloUI.attempt++
        soloUI.starting = false
        SetConVarBool( "fd_solo_active", false )
        soloUI.message = "Start cancelled."
        FDSolo_Draw()
        return
    }
    CloseActiveMenu()
}

void function FDSolo_Start()
{
    if(!FDSolo_LoadoutsReady()) return
    if ( FDRL_RunStorageAvailable() ) { thread FDSolo_ReviewNewRun(); return }
    FDSolo_StartFresh()
}

bool function FDSolo_ResumeAvailable() { return FDRL_RunStorageAvailable() && soloUI.resumeFound && !soloUI.starting && !soloUI.checkingSave }

void function FDSolo_CheckResume()
{
    if ( soloUI.checkingSave || soloUI.starting ) return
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
    if ( soloUI.checkingSave || soloUI.starting || IsFullyConnected() && !FDSolo_IsMenuContext() ) return
    soloUI.checkingSave = true
    table previous = FDRL_StoreLoad("run",true)
    soloUI.checkingSave = false
    if ( !previous.ok ) { soloUI.message="Saved run could not be read. Existing files were preserved."; FDSolo_Draw(); return }
    if ( previous.absent ) { FDSolo_StartFresh(); return }
    if ( !("unfinished" in previous.payload) || typeof previous.payload.unfinished != "bool" )
    { soloUI.message="Unknown saved run format. Existing files were preserved."; FDSolo_Draw(); return }
    if ( !previous.payload.unfinished ) { FDSolo_StartFresh(); return }
    soloUI.replacing = expect string(previous.identity)
    DialogData data
    data.header="REPLACE SAVED RUN?"
    data.message="Starting a new run replaces the previous run. Permanent progress is kept."
    AddDialogButton(data,"#CANCEL")
    AddDialogButton(data,"Start New Run",FDSolo_ConfirmReplacement)
    OpenDialog(data)
}

void function FDSolo_ConfirmReplacement() { CloseAllDialogs(); thread FDSolo_ReplaceSavedRun() }
void function FDSolo_ReplaceSavedRun()
{
    if ( soloUI.checkingSave || soloUI.starting || IsFullyConnected() && !FDSolo_IsMenuContext() ) return
    if(!FDSolo_LoadoutsReady()) return
    soloUI.checkingSave=true
    bool ok = FDRL_StoreFinish(soloUI.replacing)
    soloUI.checkingSave=false
    if ( !ok ) { soloUI.message="Replacement could not be verified. The previous run was kept."; FDSolo_Draw(); return }
    FDSolo_StartFresh()
}

void function FDSolo_ResumeMenu( var button ) { thread FDSolo_LoadResume() }
void function FDSolo_LoadResume()
{
    if ( !FDSolo_ResumeAvailable() || IsFullyConnected() && !FDSolo_IsMenuContext() ) return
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
    if ( soloUI.checkingSave || soloUI.starting || IsFullyConnected() && !FDSolo_IsMenuContext() ) return
    soloUI.checkingSave=true
    table current=FDRL_StoreLoad("run",true)
    soloUI.checkingSave=false
    if ( !current.ok || current.absent || current.identity!=soloUI.resuming || !FDRL_RunMetadataValid(current.payload) || !current.payload.unfinished )
    { soloUI.message="Saved run changed or could not be validated. Select Resume again."; FDSolo_Draw(); return }
    FDSolo_StartFresh(true)
}

void function FDSolo_StartFresh( bool resume = false )
{
    if ( soloUI.starting || soloUI.preparingMenu || soloUI.menuExiting || IsFullyConnected() && !FDSolo_IsMenuContext() ) return
    if(!FDSolo_LoadoutsReady()) return
    string mapName = GetConVarString( "fd_solo_map" )
    string playlist = GetConVarString( "fd_solo_playlist" )
    if ( !FDSolo_ValidPair( mapName, playlist ) ) { soloUI.message = "Choose an installed FD map and difficulty."; FDSolo_Draw(); return }
    int port = GetConVarInt( "fd_solo_port" )
    if ( port < 1024 || port > 65535 ) { soloUI.message = "Invalid local port. Set fd_solo_port to 1024-65535."; FDSolo_Draw(); return }
    if ( port != FDSolo_LaunchPort() ) { soloUI.message = "Port changes need a restart. Update your launch port before restarting Northstar."; FDSolo_Draw(); return }
    if(FDSolo_IsMenuContext())
    {
        SetConVarBool("fd_rl_resume",resume)
        FDSolo_ExitMenuContext("start")
        return
    }
    FDRL_ClearSessionUI()
    SetConVarBool("fd_rl_resume",resume)
    soloUI.starting = true
    soloUI.message = "Starting match..."
    soloUI.attempt++
    int attempt = soloUI.attempt
    FDSolo_Draw()
    thread FDSolo_Launch( mapName, playlist, port, attempt )
}

bool function FDSolo_LoadoutsReady()
{
    if(!GetConVarBool("fd_rl_local_progression") || FDRL_LobbyProfileReady() && !FDRL_LobbySavePending()) return true
    FDRL_RetryLobbySave()
    soloUI.message=FDRL_LobbySaveStatus()+"\nStart again after the save finishes."
    FDSolo_Draw()
    return false
}

void function FDSolo_Launch( string mapName, string playlist, int port, int attempt )
{
    WaitFrame()
    if ( attempt != soloUI.attempt || !soloUI.starting ) return
    SetConVarBool( "ns_auth_allow_insecure", true )
    SetConVarBool( "ns_report_server_to_masterserver", false )
    SetConVarBool( "ns_report_sp_server_to_masterserver", false )
    SetConVarBool( "ns_should_return_to_lobby", false )
    SetConVarBool( "fd_solo_active", true )
    SetConVarBool( "fd_solo_menu", false )
    soloUI.menuReady=false
    SetConVarBool( "fd_solo_return", true )
    soloUI.returnPending = true
    SetConVarInt( "fd_solo_session", GetConVarInt( "fd_solo_session" ) + 1 )
    SetConVarInt( "hostport", port )
    SetConVarInt( "ns_fd_min_numplayers_to_start", 1 )
    print("[FDSOLO] Launch requested: "+mapName+" / "+playlist)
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
    SetConVarBool( "fd_solo_active", false )
    SetConVarBool( "fd_solo_return", false )
    soloUI.message = "Match did not start. Check the local port and Northstar logs, then try again."
    if ( GetTopNonDialogMenu() == soloUI.menu ) FDSolo_Draw()
}

void function FDSolo_MainMenuOpen()
{
    if(!IsConnected())
    {
        SetConVarBool("fd_solo_menu",false)
        soloUI.menuReady=false
        soloUI.preparingMenu=false
        soloUI.menuExiting=false
    }
    soloUI.leaving = false
    soloUI.connected = false
    soloUI.host = false
    soloUI.address = ""
    if ( !soloUI.returnPending && !GetConVarBool( "fd_solo_return" ) ) return
    soloUI.returnPending = false
    SetConVarBool( "fd_solo_return", false )
    SetConVarBool( "fd_solo_active", false )
    soloUI.attempt++
    soloUI.starting = false
    thread FDSolo_OpenAfterReturn()
    FDRL_ClearSessionUI()
}

void function FDSolo_OpenAfterReturn()
{
    // Shutdown can finish after MainMenu opens. Wait for the engine to settle.
    wait 0.5
    while ( IsFullyConnected() ) WaitFrame()
    CloseAllDialogs()
    AdvanceMenu( soloUI.menu )
    print( "[FDSOLO] Returned to map and difficulty selection" )
}

void function FDSolo_Connection( string address, bool host )
{
    SetConVarBool("fd_solo_active",true)
    soloUI.connected = true
    soloUI.host = host
    soloUI.address = address
    soloUI.returnPending = true
    SetConVarBool( "fd_solo_return", true )
}

void function FDSolo_ShowConnection( var button )
{
    if ( !soloUI.connected ) return
    DialogData data
    data.header = "FRONTIER DEFENSE / LAN"
    data.message = "Direct connect: " + soloUI.address + "\nFriends need the same FD mods.\nConsole: connect " + soloUI.address
    if ( soloUI.address.find( "LAN-IP:" ) == 0 ) data.message = "LAN address could not be detected. Set fd_solo_lan_hint to this PC's LAN IPv4 address.\nPort: " + GetConVarInt( "hostport" )
    AddDialogButton( data, "#OK" )
    OpenDialog( data )
}

bool function FDSolo_HasConnection()
{
    return soloUI.connected
}

bool function FDSolo_LeaveMenu()
{
    if ( soloUI.leaving ) return true
    if ( !soloUI.connected && !GetConVarBool( "fd_solo_active" ) ) return false
    DialogData data
    data.header = soloUI.host ? "END LOCAL MATCH?" : "LEAVE MATCH?"
    data.message = soloUI.host ? "This ends the match for everyone." : "The host's match continues."
    AddDialogButton( data, "#CANCEL" )
    if ( FDRL_RunStorageAvailable() && soloUI.host )
    {
        data.message="Save during combat restarts this wave. Resume gives you a fresh Pilot with zero Titan meter. Permanent progress is kept."
        AddDialogButton(data,"Leave and abandon",FDSolo_Abandon)
        AddDialogButton(data,"Save and leave game",FDSolo_SaveLeave)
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
    data.header = action == "save" ? "SAVING AND LEAVING..." : "ABANDONING MATCH..."
    data.message = "Verifying permanent progress and the run record. Please wait."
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
    soloUI.leaving = false
    soloUI.returnPending = false
    SetConVarBool("fd_solo_return",false)
    SetConVarBool("fd_solo_active",false)
    soloUI.starting = false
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
    if(FDSolo_IsMenuContext())
    {
        print("[FDSOLO] Native menu profile service: "+GetMapName())
        FDRL_ProfileServerInit()
        AddClientCommandCallback("fd_solo_menu_exit",FDSolo_MenuExitCommand)
        AddClientCommandCallback("fd_solo_menu_start",FDSolo_MenuStartCommand)
        thread FDSolo_MenuFindPlayer()
        return
    }
    if ( GAMETYPE != "fd" || !GetConVarBool( "fd_solo_active" ) ) return
    SetConVarBool( "ns_should_return_to_lobby", false )
    AddClientCommandCallback( "fd_solo_info", FDSolo_InfoCommand )
    AddClientCommandCallback( "fd_solo_stop", FDSolo_StopCommand )
    AddCallback_OnClientConnected( void function( entity p ) { thread FDSolo_InfoDelayed( p ) } )
    AddCallback_GameStateEnter( eGameState.Postmatch, FDSolo_Postmatch )
    print( "[FDSOLO] New local run " + GetConVarInt( "fd_solo_session" ) + " " + GetMapName() + " / " + GetCurrentPlaylistName() )
}

void function FDSolo_MenuProfileRequest(entity player)
{
    player.EndSignal("OnDestroy")
    wait 1.0
    if(!NSIsPlayerLocalPlayer(player)) return
    print("[FDSOLO] Loading native menu profile")
    waitthread FDRL_ProfileRequest(player)
    if(FDRL_MenuProfileReady(player)) ServerToClientStringCommand(player,"fd_solo_menu_ready")
}

void function FDSolo_MenuFindPlayer()
{
    float deadline=Time()+60.0
    while(Time()<deadline)
    {
        foreach(entity player in GetPlayerArray())
            if(IsValidPlayer(player) && NSIsPlayerLocalPlayer(player))
            {
                waitthread FDSolo_MenuProfileRequest(player)
                return
            }
        wait 0.1
    }
    print("[FDSOLO] Native menu local player did not become ready")
}

bool function FDSolo_MenuExitCommand(entity player,array<string> args)
{
    if(!FDSolo_IsMenuContext() || !NSIsPlayerLocalPlayer(player) || args.len()!=2 || !["start","back"].contains(args[0])) return true
    thread FDSolo_MenuVerifyExit(player,args[0],args[1])
    return true
}

void function FDSolo_MenuVerifyExit(entity player,string action,string serial)
{
    player.EndSignal("OnDestroy")
    bool ok=FDRL_MenuProfileReady(player) && FDRL_ProfileFlushCurrent(player)
    if(ok && action=="start") soloMenuStarts[player] <- serial
    else if(player in soloMenuStarts) delete soloMenuStarts[player]
    ServerToClientStringCommand(player,"fd_solo_menu_exit "+action+" "+(ok?"1":"0")+" "+serial)
}

bool function FDSolo_MenuStartCommand(entity player,array<string> args)
{
    if(!FDSolo_IsMenuContext() || !NSIsPlayerLocalPlayer(player) || args.len()!=1 || !(player in soloMenuStarts) || args[0]!=soloMenuStarts[player]) return true
    delete soloMenuStarts[player]
    thread FDSolo_MenuChangeMap()
    return true
}

void function FDSolo_MenuChangeMap()
{
    WaitFrame()
    string mapName=GetConVarString("fd_solo_map")
    string playlist=GetConVarString("fd_solo_playlist")
    if(!FDSolo_ValidPair(mapName,playlist)) return
    // Match the native private-lobby start path, after verified local saving.
    SetCurrentPlaylist(playlist)
    string mode=GetPlaylistGamemodeByIndex(playlist,0)
    SetConVarBool("fd_solo_menu",false)
    SetConVarBool("fd_solo_active",true)
    SetConVarBool("fd_solo_return",true)
    SetConVarBool("ns_should_return_to_lobby",false)
    SetConVarInt("fd_solo_session",GetConVarInt("fd_solo_session")+1)
    SetConVarInt("ns_fd_min_numplayers_to_start",1)
    print("[FDSOLO] Native menu start: "+mapName+" / "+playlist+" / "+mode)
    GameRules_ChangeMap(mapName,mode)
}

bool function FDSolo_StopCommand( entity p, array<string> args )
{
    if ( !NSIsPlayerLocalPlayer( p ) ) return true
    if ( FDRL_RunStorageAvailable() ) { FDRL_LeaveCommand(p,["abandon"]); return true }
    FDSolo_EndLocalMatch()
    return true
}

string function FDSolo_Address()
{
    int ip = GetConVarInt( "hostip" )
    string address = ""
    if ( ip != 0 ) address = ( ( ip >> 24 ) & 255 ) + "." + ( ( ip >> 16 ) & 255 ) + "." + ( ( ip >> 8 ) & 255 ) + "." + ( ip & 255 )
    if ( address == "" || address == "127.0.0.1" ) address = GetConVarString( "fd_solo_lan_hint" )
    return address + ":" + GetConVarInt( "hostport" )
}

void function FDSolo_InfoDelayed( entity p )
{
    p.EndSignal( "OnDestroy" )
    wait 3.0
    FDSolo_InfoCommand( p, [] )
}

bool function FDSolo_InfoCommand( entity p, array<string> args )
{
    ServerToClientStringCommand( p, "FDSoloInfo " + FDSolo_Address() + " " + ( NSIsPlayerLocalPlayer( p ) ? "1" : "0" ) )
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
    if ( !FDRL_CanFinishExit() ) return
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
void function FDSolo_ClientInit()
{
    if(FDSolo_IsMenuContext())
    {
        print("[FDSOLO] Native menu client service")
        FDRL_ProfileClientInit()
        AddServerToClientStringCommandCallback("fd_solo_menu_ready",void function(array<string> args) { RunUIScript("FDSolo_MenuProfileReady") })
        AddServerToClientStringCommandCallback("fd_solo_menu_exit",void function(array<string> args)
        { if(args.len()==3) RunUIScript("FDSolo_MenuExitResult",args[0],args[1]=="1",args[2].tointeger()) })
        return
    }
    if ( GAMETYPE != "fd" ) return
    AddServerToClientStringCommandCallback( "FDSoloInfo", FDSolo_InfoReceived )
    AddServerToClientStringCommandCallback( "FDSoloReturn", void function( array<string> args ) { RunUIScript( "FDSolo_ReturnToMainMenu" ) } )
    AddServerToClientStringCommandCallback( "FDSoloLeaveFailed", void function( array<string> args )
    { if ( args.len()==1 ) RunUIScript("FDSolo_LeaveFailed",FDRL_HexDecode(args[0])) } )
    // The server also sends after connect; no unsupported command sent to other FD servers.
}

void function FDSolo_RequestMenuExit(string action,int serial)
{
    if(FDSolo_IsMenuContext()) GetLocalClientPlayer().ClientCommand("fd_solo_menu_exit "+action+" "+serial)
}

void function FDSolo_RequestMenuMapStart(int serial)
{
    if(FDSolo_IsMenuContext()) GetLocalClientPlayer().ClientCommand("fd_solo_menu_start "+serial)
}

void function FDSolo_InfoReceived( array<string> args )
{
    if ( args.len() == 2 ) RunUIScript( "FDSolo_Connection", args[0], args[1] == "1" )
}
#endif
