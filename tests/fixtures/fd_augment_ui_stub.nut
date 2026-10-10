untyped
globalize_all_functions
global const int UIE_CLICK = 1
global const int UIE_GET_FOCUS = 2
global const int UIE_LOSE_FOCUS = 3
global const int BUTTON_B = 1
global const int KEY_1 = 1
global const int KEY_2 = 2
global const int KEY_3 = 3
global const int KEY_4 = 4
global const int KEY_5 = 5
global const int KEY_6 = 6
global const int KEY_7 = 7
global const int KEY_8 = 8
global const int KEY_9 = 9
global const int KEY_LSHIFT = 10
global const int KEY_RSHIFT = 11
struct
{
    table menus
    var top
    array<void functionref()> inits
    table<var, void functionref( var )> clicks
    table<var, void functionref()> back
    void functionref( array<string> ) receive
    string command = ""
    int commandCount = 0
    table<int, void functionref( entity )> keys
} file
void function AddMenu( string name, asset path, void functionref() init ) { file.menus[name] <- { children = {} }; file.inits.append( init ) }
var function GetMenu( string name ) { return file.menus[name] }
var function Hud_GetChild( var menu, string name )
{
    if ( !( name in menu.children ) ) menu.children[name] <- { text = "", enabled = true, visible = true }
    return menu.children[name]
}
var function Hud_GetRui( var control ) { return control }
void function RuiSetString( var rui, string key, string value ) { rui.text = value }
void function RuiSetFloat3( var rui, string key, vector value ) {}
void function RuiSetFloat( var rui, string key, float value ) {}
void function RuiSetImage( var rui, string key, asset value ) {}
void function Hud_SetColor( var control, int r, int g, int b, int a ) {}
void function SetBlurEnabled( bool enabled ) {}
void function Hud_SetText( var control, string value ) { control.text = value }
void function Hud_SetEnabled( var control, bool value ) { control.enabled = value }
bool function Hud_IsEnabled( var control ) { return expect bool( control.enabled ) }
void function Hud_SetAlpha( var control, int alpha ) {}
void function Hud_SetVisible( var control, bool value ) { control.visible = value }
void function AddButtonEventHandler( var control, int event, void functionref( var ) callback ) { if ( event == UIE_CLICK ) file.clicks[control] <- callback }
void function AddMenuEventHandler( var menu, int event, void functionref() callback )
{ if ( event == eUIEvent.MENU_NAVIGATE_BACK ) file.back[menu] <- callback }
void function AddMenuFooterOption( var menu, int button, string hint, string label ) {}
var function GetTopNonDialogMenu() { return file.top }
void function AdvanceMenu( var menu ) { file.top = menu }
void function CloseActiveMenu() { file.top = null }
void function FDRLStub_ClientCommand( string command ) { file.command = command; file.commandCount++; print( "[FDRL-UI-VERIFY] command " + command ) }
void function OpenBoostStore() {}
void function AddServerToClientStringCommandCallback( string name, void functionref( array<string> ) callback ) { if ( name == "fd_rl_state" ) file.receive = callback }
void function RegisterButtonPressedCallback( int key, void functionref( entity ) callback ) { file.keys[key] <- callback }
void function RegisterButtonReleasedCallback( int key, void functionref( entity ) callback ) {}
void function RunUIScript( string name, string json ) { FDRL_UIState( json ) }
void function FDRL_UIVerify()
{
    FDRL_AddMenus()
    foreach ( void functionref() init in file.inits ) init()
    table payload = { action = "reward", wave = 0, total = 5, type = "ion", cash = 100, offers = [ "ion_flight", "second_wind", "cash" ], claimed = false,
        counts = { Defense = 0, Mobility = 0, ["Firepower"] = 0, Core = 0 }, ranks = { reload = 0, dash = 0, health = 0, shield = 0, ability = 0, dash_recharge = 0 }, pilotRanks = { reload = 0, tactical = 0 },
        sale = "ion_flight", saleBought = false, curse = "", activeCurse = "", canCurse = false, upgradePrice = 1, augmentPrice = 1, canBuy = true, mustChoose = true }
    FDRL_UIState( EncodeJSON( payload ) )
    var reward = GetMenu( "FDRLRewardMenu" )
    file.back[reward]()
    Assert( file.top == reward, "Back cannot dismiss a pending choice" )
    payload.action = "shop"
    FDRL_UIState( EncodeJSON( payload ) )
    Assert( file.top == reward, "Pending choice takes priority over shop" )
    CloseActiveMenu()
    payload.action = "update"
    FDRL_UIState( EncodeJSON( payload ) )
    Assert( file.top == reward, "Periodic update restores a dismissed pending overlay" )
    file.clicks[Hud_GetChild( reward, "Select0" )]( null )
    Assert( file.command == "cmd fd_rl choose 0 0 ion" && file.top == null, "One card click sends the choice and closes the overlay" )
    int count = file.commandCount
    file.clicks[Hud_GetChild( reward, "Select1" )]( null )
    Assert( file.commandCount == count, "Repeated clicks cannot submit a second pending reward" )
    FDRL_UIState( EncodeJSON( payload ) )
    Assert( file.top == null, "Updates cannot reopen cards while the choice is in flight" )
    payload.claimed = true
    payload.mustChoose = false
    payload.action = "chosen"
    FDRL_UIState( EncodeJSON( payload ) )
    payload.action = "shop"
    FDRL_UIState( EncodeJSON( payload ) )
    var shop = GetMenu( "FDRLShopMenu" )
    Assert( Hud_GetChild( shop, "Tab0" ).text == "Armory" && Hud_GetChild( shop, "Item0" ).text == "OPEN ARMORY", "Armory labels" )
    Assert( Hud_GetChild( shop, "Detail" ).text == "", "Armory has no explanatory text" )
    Assert( !( "Reward" in shop.children ) && !( "Notice" in shop.children ) && !( "Shop" in reward.children ), "Removed reward button, notices and shop escape" )
    file.clicks[Hud_GetChild( shop, "Tab1" )]( null )
    Assert( Hud_GetChild( shop, "Item0" ).enabled, "Pilot with cash can buy rank" )
    file.clicks[Hud_GetChild( shop, "Item7" )]( null )
    Assert( file.command == "fd_rl upgrade pilot tactical ion", "Pilot health row is replaced by tactical recharge" )
    file.clicks[Hud_GetChild( shop, "Item4" )]( null )
    Assert( file.command == "fd_rl upgrade titan ability ion", "Titan ability cooldown purchase route" )
    file.clicks[Hud_GetChild( shop, "Item5" )]( null )
    Assert( file.command == "fd_rl upgrade titan dash_recharge ion", "Dash recharge is separate from dash speed" )
    payload.titanless <- true
    FDRL_UIState( EncodeJSON( payload ) )
    Assert( !Hud_GetChild( shop, "Item0" ).enabled && !Hud_GetChild( shop, "Item5" ).enabled && Hud_GetChild( shop, "Item6" ).enabled && Hud_GetChild( shop, "Item7" ).enabled, "Titanless blocks Titan ranks and retains pilot upgrades" )
    payload.titanless = false
    payload.cash = 0
    FDRL_UIState( EncodeJSON( payload ) )
    Assert( !Hud_GetChild( shop, "Item0" ).enabled, "Insufficient cash disables purchase" )
    payload.cash = 100
    payload.canBuy = false
    FDRL_UIState( EncodeJSON( payload ) )
    Assert( !Hud_GetChild( shop, "Item0" ).enabled, "Titan cannot buy" )
    payload.action = "acquired"
    FDRL_UIState( EncodeJSON( payload ) )
    Assert( file.top == null, "Successful paid acquisition closes shop for HUD animation" )
    payload.action = "reward"
    FDRL_UIState( EncodeJSON( payload ) )
    Assert( file.top == null, "Claimed reward cannot reopen disabled cards" )
    FDRL_ClientInit()
    Assert( file.keys.len() == 11, "Direct ability keys 1-9 and both Shift modifiers registered" )
    payload.action = "reward"
    payload.claimed = false
    payload.mustChoose = true
    string encoded = FDRL_HexEncode( EncodeJSON( payload ) )
    Assert( FDRL_HexDecode( encoded ) == EncodeJSON( payload ), "JSON hex transport round trip" )
    int total = int( ceil( float( encoded.len() ) / 400.0 ) )
    for ( int i = total - 1; i >= 0; i-- )
        file.receive( [ "1", string( i ), string( total ), encoded.slice( i * 400, minint( encoded.len(), ( i + 1 ) * 400 ) ) ] )
    Assert( Hud_GetChild( reward, "Select2" ).enabled, "Reassembled state arrived at UI" )
    print( "[FDRL-UI-VERIFY] PASS typed script and menu state logic using stubs; native UI rendering remains manual" )
}

entity function FDRLStub_LocalClientPlayer() { return null }
var function FDRLStub_CreateRui( asset path, var topo, int draw, int sort ) { return {} }
void function RuiDestroy( var rui ) {}
void function RuiSetGameTime( var rui, string key, float value ) {}
void function RuiSetBool( var rui, string key, bool value ) {}
