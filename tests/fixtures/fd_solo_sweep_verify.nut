untyped
global function FDNativeUIVerify_Init
bool fdSweepRunning = false
int fdSweepIndex = 0
const array<string> FD_SWEEP_MAPS = [ "mp_angel_city", "mp_black_water_canal", "mp_colony02", "mp_drydock", "mp_forwardbase_kodai", "mp_glitch", "mp_grave", "mp_homestead", "mp_relic02", "mp_rise", "mp_thaw", "mp_wargames" ]
const array<string> FD_SWEEP_PLAYLISTS = [ "fd_easy", "fd_normal", "fd_hard", "fd_master", "fd_insane" ]
void function FDNativeUIVerify_Init()
{
    var main = GetMenu( "MainMenu" )
    void functionref() normalOpen = uiGlobal.menuData[main].openFunc
    AddMenuEventHandler( main, eUIEvent.MENU_OPEN, void function() : ( normalOpen ) { thread normalOpen(); thread FDSoloSweep_Run() } )
}
void function FDSoloSweep_Run()
{
    if ( fdSweepRunning ) return
    fdSweepRunning = true
    try
    {
        wait 1.0
        var menu = GetMenu( "FDSoloMenu" )
        if ( fdSweepIndex == 0 )
        {
            FDSolo_Open( null )
            foreach ( string name in [ "Map", "Difficulty", "Start", "Back", "MapImage", "Status", "Message", "RunRule" ] )
            {
                var control = Hud_GetChild( menu, name )
                var pos = Hud_GetAbsPos( control )
                if ( pos[0] < 0 || pos[1] < 0 || pos[0] + Hud_GetWidth( control ) > Hud_GetWidth( menu ) || pos[1] + Hud_GetHeight( control ) > Hud_GetHeight( menu ) - 40 ) throw "Control outside menu/footer: " + name + " menu=" + Hud_GetWidth( menu ) + "x" + Hud_GetHeight( menu )
            }
            print( "[FDSOLO-VERIFY] PASS native menu control bounds " + Hud_GetWidth( menu ) + "x" + Hud_GetHeight( menu ) )
        }
        else if ( GetTopNonDialogMenu() != menu ) throw "Sweep did not return to selection"
        if ( fdSweepIndex == 60 )
        {
            print( "[FDSOLO-VERIFY] FINISHED all 60 map/difficulty listen initializations" )
            for ( int i = 0; i < 80; i++ ) print( "[FDSOLO-VERIFY] sweep finished flush " + i )
            return
        }
        string mapName = FD_SWEEP_MAPS[fdSweepIndex / 5]
        string playlist = FD_SWEEP_PLAYLISTS[fdSweepIndex % 5]
        SetConVarInt( "fd_solo_verify_done", 0 )
        SetConVarString( "fd_solo_map", mapName )
        SetConVarString( "fd_solo_playlist", playlist )
        SetConVarInt( "fd_solo_port", 37019 )
        SetConVarInt( "ns_has_agreed_to_send_token", 0 )
        FDSolo_Draw()
        FDSolo_Start()
        float deadline = Time() + 75.0
        while ( GetConVarInt( "fd_solo_verify_done" ) == 0 && Time() < deadline ) wait 0.1
        if ( GetConVarInt( "fd_solo_verify_done" ) != 1 || !IsFullyConnected() ) throw "Map/playlist initialization failed " + mapName + " / " + playlist
        print( "[FDSOLO-VERIFY] PASS sweep " + ( fdSweepIndex + 1 ) + "/60 " + mapName + " / " + playlist )
        fdSweepIndex++
        fdSweepRunning = false
        FDSolo_ConfirmLeave()
    }
    catch ( ex )
    {
        print( "[FDSOLO-VERIFY] FAIL " + ex )
        for ( int i = 0; i < 80; i++ ) print( "[FDSOLO-VERIFY] failed sweep flush " + i )
    }
}
