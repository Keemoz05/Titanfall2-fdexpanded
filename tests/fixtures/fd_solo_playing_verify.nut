untyped
global function FDNativeUIVerify_Init
bool fdPlayingRunning = false
int fdPlayingStage = 0
const array<string> FD_PLAYING_MAPS = [ "mp_angel_city", "mp_black_water_canal", "mp_colony02", "mp_drydock", "mp_forwardbase_kodai", "mp_glitch", "mp_grave", "mp_homestead", "mp_relic02", "mp_rise", "mp_thaw", "mp_wargames" ]
void function FDNativeUIVerify_Init()
{
    var main = GetMenu( "MainMenu" )
    void functionref() normalOpen = uiGlobal.menuData[main].openFunc
    AddMenuEventHandler( main, eUIEvent.MENU_OPEN, void function() : ( normalOpen ) { thread normalOpen(); thread FDPlaying_Run() } )
}
void function FDPlaying_Run()
{
    if ( fdPlayingRunning ) return
    fdPlayingRunning = true
    try
    {
        wait 2.0
        bool singleMap = GetConVarString( "fd_solo_verify_map" ) != ""
        bool spawnSweep = GetConVarInt( "fd_solo_verify_spawn_sweep" ) == 1
        if ( fdPlayingStage == ( spawnSweep ? FD_PLAYING_MAPS.len() : ( singleMap ? 1 : 2 ) ) )
        {
            print( "[FDSOLO-VERIFY] FINISHED " + ( spawnSweep ? "three landed friendly Titans in actual Playing on all 12 maps / Regular" : "actual Playing, three friendly NPCs and selected native custom Titan spawn on " + ( singleMap ? GetConVarString( "fd_solo_verify_map" ) : "both fixture maps" ) ) )
            for ( int i = 0; i < 80; i++ ) print( "[FDSOLO-VERIFY] playing flush " + i )
            return
        }
        if ( fdPlayingStage == 0 ) FDSolo_Open( null )
        SetConVarInt( "fd_solo_verify_done", 0 )
        SetConVarString( "fd_solo_map", spawnSweep ? FD_PLAYING_MAPS[fdPlayingStage] : ( singleMap ? GetConVarString( "fd_solo_verify_map" ) : ( fdPlayingStage == 0 ? "mp_homestead" : "mp_black_water_canal" ) ) )
        SetConVarString( "fd_solo_playlist", spawnSweep ? "fd_normal" : ( singleMap ? GetConVarString( "fd_solo_verify_playlist" ) : ( fdPlayingStage == 0 ? "fd_easy" : "fd_hard" ) ) )
        SetConVarInt( "fd_solo_port", 37019 )
        SetConVarInt( "ns_has_agreed_to_send_token", 0 )
        FDSolo_Draw()
        FDSolo_Start()
        float deadline = Time() + 140.0
        while ( !IsFullyConnected() && Time() < deadline ) wait 0.1
        wait 5.0
        FDFW_EnsureDefaultLoadouts()
        RunClientScript( "FDFW_EnsureDefaultLoadouts" )
        wait 2.0
        FDFW_SelectDirect( FDFW_DirectRef( !spawnSweep && !singleMap && fdPlayingStage == 0 ? "#DEFAULT_TITAN_1" : "#DEFAULT_TITAN_6" ) )
        while ( GetConVarInt( "fd_solo_verify_done" ) == 0 && Time() < deadline ) wait 0.1
        if ( GetConVarInt( "fd_solo_verify_done" ) != 1 ) throw "Actual Playing/spawn check did not finish"
        fdPlayingStage++
        fdPlayingRunning = false
        FDSolo_ConfirmLeave()
    }
    catch ( ex )
    {
        print( "[FDSOLO-VERIFY] FAIL " + ex )
        for ( int i = 0; i < 80; i++ ) print( "[FDSOLO-VERIFY] failed playing flush " + i )
    }
}
