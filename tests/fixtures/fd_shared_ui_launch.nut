untyped
global function FDSharedUI_Init
bool fdSharedUIStarted = false
void function FDSharedUI_Init()
{
    AddMenuEventHandler( GetMenu( "MainMenu" ), eUIEvent.MENU_OPEN, FDSharedUI_Open )
}
void function FDSharedUI_Open()
{
    if ( fdSharedUIStarted ) return
    fdSharedUIStarted = true
    thread FDSharedUI_Run()
}
void function FDSharedUI_Run()
{
    wait 2.0
    ClientCommand( "ns_report_server_to_masterserver 0" )
    FDSolo_Open( null )
    SetConVarInt( "fd_solo_port", 37018 )
    SetConVarString( "fd_solo_map", "mp_homestead" )
    SetConVarString( "fd_solo_playlist", GetConVarString( "fd_shared_verify_playlist" ) )
    FDSolo_Draw()
    FDSolo_Start()
    while ( !IsFullyConnected() ) wait 0.1
    wait 5.0
    try
    {
        FDRL_TestNativeMenus()
        print( "[FDRL-REWORK] UI PASS native reward/shop controls" )
        FDFW_EnsureDefaultLoadouts()
        RunClientScript( "FDFW_EnsureDefaultLoadouts" )
        wait 2.0
        FDFW_SelectDirect( FDFW_DirectRef( "#DEFAULT_TITAN_6" ) )
    }
    catch ( ex ) { print( "[FDRL-REWORK] FAIL UI " + ex ) }
}
