global function FDRL_ClientInit
global function FDRL_ClientCoreMinimum
global function FDRL_Wheel
global function FDRL_DirectWeapon
global function FDRL_NumberPressed
global function FDRL_NumberReleased
#if CLIENT
global function FDRL_IonHoverKey
#endif

struct
{
    int serial = -1
    int total = 0
    table<int, string> chunks
    table<int, int> heldKeys
    float coreMinimum = 1.0
    bool ionCoreControls = false
    string ionCoreHint = ""
    var trialHint
    var trialHintBack
    int trialHintSerial = 0
} file

#if CLIENT
// The cockpit health bar counts its segments from the Titan's settings health.
// The native code recounts only when Monarch's upgrade count changes, but the
// mod adds Superior Chassis after that count, and Core 6, restores and new
// Titans add it with no count change. The server sends this command once when
// it adds the health; recount now and again when the new health arrives.
void function FDRL_HealthSegmentsCommand( array<string> args )
{
    thread FDRL_HealthSegmentsRefresh()
}

void function FDRL_HealthSegmentsRefresh()
{
    entity player = GetLocalViewPlayer()
    if ( !IsValid( player ) || !player.IsTitan() ) return
    player.EndSignal( "OnDestroy" )
    float before = player.GetPlayerModHealth()
    UpdateHealthSegmentCount()
    float deadline = Time() + 1.0
    while ( Time() < deadline && player.IsTitan() )
    {
        WaitFrame()
        if ( player.GetPlayerModHealth() == before ) continue
        UpdateHealthSegmentCount()
        return
    }
}
#endif

void function FDRL_ClientInit()
{
    if ( GAMETYPE != "fd" ) return
    AddServerToClientStringCommandCallback( "fd_rl_state", FDRL_StateCommand )
    AddServerToClientStringCommandCallback( "fd_rl_core_min", FDRL_CoreMinimumCommand )
    #if CLIENT
    FDRL_ProfileClientInit()
    AddServerToClientStringCommandCallback( "fd_rl_dash_meter", FDRL_IonCoreControls )
    RegisterButtonPressedCallback( KEY_G, FDRL_IonHoverKey )
    AddServerToClientStringCommandCallback( "fd_rl_select_gun", FDRL_SelectGunCommand )
    FDRL_TabInit()
    FDRL_BuffClientInit()
    FDRL_AbilityClientInit()
    AddServerToClientStringCommandCallback( "fd_rl_animation", FDRL_AnimationCommand )
    AddServerToClientStringCommandCallback( "fd_rl_animation_stop", FDRL_AnimationStopCommand )
    FDRL_MissileClientInit()
    AddServerToClientStringCommandCallback( "fd_rl_health_segments", FDRL_HealthSegmentsCommand )
    RegisterSignal( "FDRL_StopBorrowedAnimation" )
    RegisterSignal( "FDRL_StopGateHUD" )
    AddServerToClientStringCommandCallback( "fd_rl_gate", FDRL_GateCommand )
    AddServerToClientStringCommandCallback( "fd_rl_mortar_hint", FDRL_MortarHintCommand )
    AddServerToClientStringCommandCallback( "fd_rl_flight_core_hint", FDRL_FlightCoreHint )
    AddServerToClientStringCommandCallback( "fd_rl_trial_hint", FDRL_TrialHintCommand )
    AddCallback_OnClientScriptInit(FDRL_TrialHintInit)
    thread FDRL_ApplyControls()
    RegisterButtonPressedCallback( MOUSE_WHEEL_UP, void function( entity player ) { FDRL_Wheel( player, -1 ) } )
    RegisterButtonPressedCallback( MOUSE_WHEEL_DOWN, void function( entity player ) { FDRL_Wheel( player, 1 ) } )
    array<int> directKeys = [ KEY_F1, KEY_F2, KEY_F3 ]
    foreach ( int index, int key in directKeys )
        RegisterButtonPressedCallback( key, void function(entity player) : (index)
        { FDRL_DirectWeapon(player,index) } )
    #endif
    array<int> keys = [ KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9 ]
    for ( int i = 0; i < keys.len(); i++ )
    {
        int slot = i + 1
        RegisterButtonPressedCallback( keys[i], void function( entity player ) : ( slot )
        {
            FDRL_NumberPressed( player, slot )
        } )
        RegisterButtonReleasedCallback( keys[i], void function( entity player ) : ( slot )
        {
            FDRL_NumberReleased( player, slot )
        } )
    }
}

void function FDRL_NumberPressed( entity player, int slot )
{
    if ( !IsValid( player ) || !IsAlive( player ) || slot < 1 || slot > 9 ) return
    if ( !player.IsTitan() && slot <= 3 )
    {
        FDRL_DirectWeapon( player, slot - 1 )
        return
    }
    int assigned = slot
    if(player.IsTitan() && FDFW_Type(GetTitanCharacterName(player))=="legion")
        print("[FDRL-POWER] Legion client key slot="+assigned+"; active="+player.GetActiveWeapon()+"; zoom="+player.GetZoomFrac())
    file.heldKeys[slot] <- assigned
    player.ClientCommand( "fd_ability " + assigned )
}

void function FDRL_NumberReleased( entity player, int slot )
{
    if ( !( slot in file.heldKeys ) ) return
    if ( IsValid( player ) ) player.ClientCommand( "fd_ability " + file.heldKeys[slot] + " up" )
    delete file.heldKeys[slot]
}

#if CLIENT
void function FDRL_IonCoreControls( array<string> args )
{
    if ( args.len() != 1 ) return
    file.ionCoreControls = args[0] == "1"
    if ( GetLocalViewPlayer() == GetLocalClientPlayer() )
        SetUnlimitedDash( file.ionCoreControls )

    if ( file.ionCoreHint != "" ) HidePlayerHint( file.ionCoreHint )
    file.ionCoreHint = ""
    if ( file.ionCoreControls )
    {
        string binding = GetKeyBinding( KEY_G )
        bool controller = IsControllerModeActive()
        bool sameKey = !controller && ( binding == "+offhand2" || binding == "+ability 7" )
        string hoverKeys = sameKey ? "G" : ( controller ? "%ability 7%/G" : "%+offhand2%/G" )
        file.ionCoreHint = hoverKeys + " for hover, %ability 1% to cancel"
        AddPlayerHint( 3.0, 0.0, $"", file.ionCoreHint )
    }
}

void function FDRL_IonHoverKey( entity player )
{
    if ( !file.ionCoreControls || !IsAlive( player ) || !player.IsTitan() || clGlobal.isMenuOpen || clGlobal.showingScoreboard ) return
    player.ClientCommand( "fd_ion_core_hover" )
}

void function FDRL_SelectGunCommand( array<string> args )
{
    if ( args.len() != 1 ) return
    entity player = GetLocalClientPlayer()
    if ( !IsValid( player ) || !IsAlive( player ) ) return
    array<entity> guns = player.GetMainWeapons()
    for ( int i = 0; i < guns.len(); i++ )
        if ( guns[i].GetWeaponClassName() == args[0] )
        {
            // Select through native input as well as the authoritative server.
            // Prediction would otherwise restore the client's previous gun.
            player.ClientCommand( "weaponSelectPrimary" + i )
            return
        }
}

void function FDRL_DirectWeapon(entity player, int index)
{
    if ( IsValid(player) && IsAlive(player) ) player.ClientCommand("fd_rl_cycle slot " + index)
}

void function FDRL_Wheel( entity player, int direction )
{
    if ( !IsValid( player ) || !IsAlive( player ) ) return
    // A native tap can skip the Pilot Anti-Titan gun. Enumerate all carried
    // regular guns, then select through native input without changing inventory.
    player.ClientCommand( "fd_rl_cycle " + direction )
}

void function FDRL_ApplyControls()
{
    while ( !IsValid( GetLocalClientPlayer() ) ) WaitFrame()
    GetLocalClientPlayer().ClientCommand( "exec fd_rl_controls" )
}

#if CLIENT
void function FDRL_FlightCoreHint( array<string> args )
{
    AddPlayerHint( 3.0, 0.0, $"", "Hold Ctrl to descend, Space to climb. %ability 1% to cancel." )
}

void function FDRL_MortarHintCommand(array<string> args)
{
    string text="Press %use% to repair Mortar Hunter Drones"
    entity player=GetLocalClientPlayer()
    if(args.len()==1 && args[0]=="1" && IsValid(player) && IsAlive(player) && !player.IsTitan() && !clGlobal.isMenuOpen && !clGlobal.isSoloDialogMenuOpen)
        AddPlayerHint(0.4,0.0,$"",text)
    else HidePlayerHint(text)
}

void function FDRL_TrialHintInit(entity player)
{
    file.trialHint=HudElement("FDRLTrialHint")
    file.trialHintBack=HudElement("FDRLTrialHintBack")
}

void function FDRL_TrialHintCommand(array<string> args)
{
    if(args.len()!=1 || args[0].len()>320 || file.trialHint==null) return
    string text=FDRL_HexDecode(args[0])
    if(text=="") return
    Hud_SetText(file.trialHint,text)
    thread FDRL_TrialHintShow(++file.trialHintSerial)
}

void function FDRL_TrialHintShow(int serial)
{
    float until=Time()+5.0
    while(serial==file.trialHintSerial && Time()<until && GetGameState()<eGameState.Postmatch)
    {
        bool visible=!clGlobal.showingScoreboard && !clGlobal.isMenuOpen && !clGlobal.isSoloDialogMenuOpen
        Hud_SetVisible(file.trialHint,visible)
        Hud_SetVisible(file.trialHintBack,visible)
        wait 0.1
    }
    if(serial!=file.trialHintSerial) return
    Hud_Hide(file.trialHint)
    Hud_Hide(file.trialHintBack)
}
#endif

void function FDRL_AnimationStopCommand( array<string> args )
{
    entity player = GetLocalClientPlayer()
    if ( IsValid( player ) ) player.Signal( "FDRL_StopBorrowedAnimation" )
}

void function FDRL_AnimationCommand( array<string> args )
{
    if ( args.len() != 2 ) return
    string name = args[0]
    string sequence = args[1]
    if ( !( [ "mp_titanweapon_fdrl_heat_shield", "mp_titanweapon_fdrl_vortex_shield", "mp_titanweapon_fdrl_flame_wall", "mp_titanweapon_fdrl_stun_laser", "mp_titanweapon_fdrl_laser_lite", "mp_titanweapon_fdrl_arc_wave", "mp_titanweapon_fdrl_dumbfire_rockets", "mp_weapon_fdrl_grenade_sonar" ].contains( name ) ) ) return
    string expectedSequence = name == "mp_weapon_fdrl_grenade_sonar" ? "toss_seq" : ( name == "mp_titanweapon_fdrl_heat_shield" || name == "mp_titanweapon_fdrl_vortex_shield" ? "charge_seq" : "attack_seq" )
    if ( sequence != expectedSequence ) return
    entity player = GetLocalClientPlayer()
    if ( !IsValid( player ) || !IsAlive( player ) || player.IsTitan() == ( name == "mp_weapon_fdrl_grenade_sonar" ) ) return
    player.Signal( "FDRL_StopBorrowedAnimation" )
    thread FDRL_BorrowedAnimation( player, name, sequence )
}

void function FDRL_BorrowedAnimation( entity player, string name, string sequence )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    player.EndSignal( "FDRL_StopBorrowedAnimation" )
    // Allow the selected carrier and model to arrive together over the network.
    float deadline = Time() + 1.0
    bool selected=false
    while ( Time() < deadline )
    {
        bool pilot = name == "mp_weapon_fdrl_grenade_sonar"
        if ( player.IsTitan() == pilot ) return
        if(!selected)
        {
            array<entity> guns=player.GetMainWeapons()
            for(int i=0;i<guns.len();i++)
                if(guns[i].GetWeaponClassName()==name)
                {
                    player.ClientCommand("weaponSelectPrimary"+i)
                    selected=true
                    break
                }
        }
        entity weapon = player.GetActiveWeapon()
        entity viewModel = player.GetViewModelEntity()
        if ( IsValid( weapon ) && weapon.GetWeaponClassName() == name && weapon.IsReadyToFire() && IsValid( viewModel ) && viewModel.GetModelName() == weapon.GetWeaponInfoFileKeyFieldAsset( "viewmodel" ) && viewModel.Anim_HasSequence( sequence ) )
        {
            // Let the native weapon controller play its charge/fire animation.
            // A separate input source leaves the player's mouse source intact.
            player.ClientCommand( "+attack -2" )
            OnThreadEnd( void function() : ( player )
            {
                if ( IsValid( player ) ) player.ClientCommand( "-attack -2" )
            } )
            if ( pilot )
            {
                wait 0.2
                player.ClientCommand( "-attack -2" )
            }
            while ( IsValid( weapon ) && IsValid( viewModel ) && player.IsTitan() != pilot && player.GetActiveWeapon() == weapon && viewModel.GetModelName() == weapon.GetWeaponInfoFileKeyFieldAsset( "viewmodel" ) )
                WaitFrame()
            return
        }
        WaitFrame()
    }
}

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
        var packet = DecodeJSON( json, true )
        if ( "coreMinimum" in expect table( packet ) ) file.coreMinimum = expect table( packet ).coreMinimum == 0 ? 0.0 : expect table( packet ).coreMinimum == 0.5 ? 0.5 : 1.0
        #if CLIENT
        FDFW_ApplyClientSnapshot( json )
        FDRL_TabState( json )
        FDRL_PilotDashPacket(expect table(packet))
        #endif
        RunUIScript( "FDRL_UIState", json )
        file.chunks.clear()
    }
    catch ( ex ) { print( "[FDRL] Invalid menu state packet: " + ex ) }
}

float function FDRL_ClientCoreMinimum( entity player )
{
    return file.coreMinimum
}

void function FDRL_CoreMinimumCommand( array<string> args )
{
    if ( args.len() != 1 ) return
    file.coreMinimum = args[0] == "0" ? 0.0 : args[0] == "0.5" ? 0.5 : 1.0
}
