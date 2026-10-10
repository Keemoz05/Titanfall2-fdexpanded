untyped
global function FDNativeUIVerify_Init
bool fdTitanSwitchRunning = false
bool fdTitanSwitchFinished = false
void function FDNativeUIVerify_Init()
{
    var main = GetMenu( "MainMenu" )
    void functionref() normalOpen = uiGlobal.menuData[main].openFunc
    AddMenuEventHandler( main, eUIEvent.MENU_OPEN, void function() : ( normalOpen ) { thread normalOpen(); thread FDTitanSwitch_Run() } )
}
void function FDTitanSwitch_Run()
{
    if ( fdTitanSwitchRunning ) return
    fdTitanSwitchRunning = true
    try
    {
        wait 2.0
        if ( fdTitanSwitchFinished )
        {
            print( "[FDSOLO-VERIFY] FINISHED seven mid-run Titan selections, actual drops, meter, preview and build retention" )
            for ( int i = 0; i < 80; i++ ) print( "[FDSOLO-VERIFY] Titan switch flush " + i )
            return
        }
        FDSolo_Open( null )
        SetConVarInt( "fd_solo_verify_done", 0 )
        SetConVarInt( "fd_titan_verify_stage", 0 )
        SetConVarString( "fd_solo_map", "mp_homestead" )
        SetConVarString( "fd_solo_playlist", "fd_hard" )
        SetConVarInt( "fd_solo_port", 37019 )
        SetConVarInt( "ns_has_agreed_to_send_token", 0 )
        FDSolo_Draw()
        FDSolo_Start()
        float deadline = Time() + 200.0
        while ( !IsFullyConnected() && Time() < deadline ) wait 0.1
        wait 5.0
        FDFW_EnsureDefaultLoadouts()
        RunClientScript( "FDFW_EnsureDefaultLoadouts" )
        while ( GetConVarInt( "fd_solo_verify_done" ) != 1 && Time() < deadline ) wait 0.1
        if ( GetConVarInt( "fd_solo_verify_done" ) != 1 ) throw "Playing readiness timed out"
        for ( int stage = 1; stage <= 7; stage++ )
        {
            string brute = FDFW_DirectRef( "#DEFAULT_TITAN_6" )
            if ( stage == 5 )
            {
                ServerCallback_OpenTeamTitanMenu( 120.0 )
                wait 0.5
                FDTitanSwitch_TeamActivate( 7 )
                ServerCallback_CloseTeamTitanMenu()
            }
            else
            {
                bool editing = stage >= 6
                var menu = GetMenu( editing ? "EditTitanLoadoutsMenu" : "TitanLoadoutsMenu" )
                AdvanceMenu( menu )
                wait 0.5
                if ( stage == 1 ) FDTitanSwitch_NativeActivate( 4 )
                if ( stage == 3 ) FDTitanSwitch_NativeActivate( 0 )
                if ( stage == 6 ) FDTitanSwitch_EditActivate( 6 )
                if ( stage == 2 || stage == 4 || stage == 7 )
                {
                    if ( stage == 4 )
                    {
                        FDFW_SelectNative( 4 )
                        FDFW_SelectDirect( brute )
                        FDFW_SelectNative( 0 )
                    }
                    FDFW_ActivateDirect( Hud_GetChild( menu, "Button8" ), editing )
                }
                CloseAllInGameMenus()
            }
            if ( stage == 2 )
            {
                // Native previews used to clear the selected custom kit.
                ServerCallback_OpenTeamTitanMenu( 120.0 )
                wait 0.5
                FDTitanSwitch_TeamFocus( 4 )
                wait 0.75
                if ( GetCurrentModdedPersistentTitanLoadoutIndex() != brute || uiGlobal.titanSpawnLoadoutIndex != FDFW_DirectIndex( brute ) ) throw "Tone focus replaced clicked Brute4"
                ServerCallback_CloseTeamTitanMenu()
            }
            wait 0.75
            SetConVarInt( "fd_titan_verify_stage", stage )
            while ( GetConVarInt( "fd_solo_verify_done" ) != stage + 1 && Time() < deadline ) wait 0.1
            if ( GetConVarInt( "fd_solo_verify_done" ) != stage + 1 ) throw "Titan switch stage timed out: " + stage
        }
        fdTitanSwitchFinished = true
        fdTitanSwitchRunning = false
        FDSolo_ConfirmLeave()
    }
    catch ( ex )
    {
        print( "[FDSOLO-VERIFY] FAIL " + ex )
        for ( int i = 0; i < 80; i++ ) print( "[FDSOLO-VERIFY] failed Titan switch flush " + i )
    }
}
