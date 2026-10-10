global function FDRL_ClientInit

struct
{
    int serial = -1
    int total = 0
    table<int, string> chunks
} file

void function FDRL_ClientInit()
{
    if ( GAMETYPE != "fd" ) return
    AddServerToClientStringCommandCallback( "fd_rl_state", FDRL_StateCommand )
    #if CLIENT
    FDRL_TabInit()
    RegisterSignal( "FDRL_StopGateHUD" )
    AddServerToClientStringCommandCallback( "fd_rl_gate", FDRL_GateCommand )
    #endif
    array<int> keys = [ KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9 ]
    for ( int i = 0; i < keys.len(); i++ )
    {
        int slot = i + 1
        RegisterButtonPressedCallback( keys[i], void function( entity player ) : ( slot )
        {
            if ( IsValid( player ) && player.IsTitan() ) player.ClientCommand( "fd_ability " + slot )
        } )
    }
}

#if CLIENT
void function FDRL_GateCommand( array<string> args )
{
    if ( args.len() != 1 ) return
    entity player = GetLocalClientPlayer()
    if ( !IsValid( player ) || !IsAlive( player ) || !player.IsTitan() ) return
    player.Signal( "FDRL_StopGateHUD" )
    thread FDRL_GateHUD( player, player.GetTitanSoul() )
}

void function FDRL_GateHUD( entity player, entity soul )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    player.EndSignal( "FDRL_StopGateHUD" )
    // Use the native FD shield animation as a timed active-state indicator.
    // It is sent on shield break, separately from acquisition announcements.
    var rui = RuiCreate( $"ui/harvester_shield_use.rpak", clGlobal.topoFullScreen, RUI_DRAW_HUD, 0 )
    OnThreadEnd( void function() : ( rui ) { RuiDestroy( rui ) } )
    RuiSetGameTime( rui, "startTime", Time() )
    RuiSetFloat( rui, "duration", 3.0 )
    RuiSetString( rui, "title", "SHIELD GATE: 80% REDUCTION" )
    RuiSetImage( rui, "icon", $"rui/titan_loadout/defensive/titan_defensive_vortex" )
    RuiSetBool( rui, "small", true )
    float endsAt = Time() + 3.0
    while ( Time() < endsAt && IsAlive( player ) && player.IsTitan() && player.GetTitanSoul() == soul ) WaitFrame()
}
#endif

void function FDRL_StateCommand( array<string> args )
{
    if ( args.len() != 4 ) return
    try
    {
        int serial = args[0].tointeger()
        int index = args[1].tointeger()
        int total = args[2].tointeger()
        if ( total < 1 || total > 32 || index < 0 || index >= total || args[3].len() > 400 || serial < file.serial ) return
        if ( serial != file.serial )
        {
            file.serial = serial
            file.total = total
            file.chunks.clear()
        }
        if ( total != file.total ) return
        file.chunks[index] <- args[3]
        if ( file.chunks.len() != total ) return
        string encoded = ""
        for ( int i = 0; i < total; i++ ) encoded += file.chunks[i]
        string json = FDRL_HexDecode( encoded )
        #if CLIENT
        FDFW_ApplyClientSnapshot( json )
        FDRL_TabState( json )
        #endif
        RunUIScript( "FDRL_UIState", json )
        file.chunks.clear()
    }
    catch ( ex ) { print( "[FDRL] Invalid menu state packet: " + ex ) }
}
