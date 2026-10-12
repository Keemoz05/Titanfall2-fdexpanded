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
    table payload = { action = "reward", wave = 0, total = 5, type = "ion", cash = 2000,
        offers = [ "ion_flight", "second_wind", "cash" ], claimed = false, mustChoose = true,
        rewardActive = true, opening = 1, revisions = [ 1,1,1 ], cardReroll = [ 1,1,1 ],
        counts = { Defense = 0, Mobility = 0, Firepower = 0, Core = 0 },
        ranks = { magazine = 0, sprint = 0, ability = 0, meter = 0, pilot = 0 },
        sale = "ion_flight", saleBought = false, curse = "", activeCurse = "", canCurse = false,
        upgradePrice = 1, cursePrice = 1, augmentPrice = 1, canBuy = true, titanless = false, magazineText = "" }
    FDRL_UIState( EncodeJSON( payload ) )
    var reward = GetMenu( "FDRLRewardMenu" )
    file.back[reward]()
    if ( file.top != null ) throw "Back must dismiss without a grant"
    payload.action = "update"
    FDRL_UIState( EncodeJSON( payload ) )
    if ( file.top != null ) throw "Repaint cannot create a new opening"
    payload.action = "reward"
    FDRL_UIState( EncodeJSON( payload ) )
    file.clicks[Hud_GetChild( reward, "Select0" )]( null )
    if ( file.command != "cmd fd_rl choose 0 0 ion 1 1 ion_flight" || file.top != null ) throw "Revision-bearing claim must close"
    int count = file.commandCount
    file.clicks[Hud_GetChild( reward, "Select1" )]( null )
    if ( file.commandCount != count ) throw "Repeat claim must be blocked"
    payload.claimed = true
    payload.mustChoose = false
    payload.action = "chosen"
    FDRL_UIState( EncodeJSON( payload ) )
    payload.action = "shop"
    FDRL_UIState( EncodeJSON( payload ) )
    var shop = GetMenu( "FDRLShopMenu" )
    file.clicks[Hud_GetChild( shop, "Tab1" )]( null )
    if ( !Hud_GetChild( shop, "Item4" ).enabled || Hud_GetChild( shop, "Item5" ).visible ) throw "Exactly five affordable rows"
    file.clicks[Hud_GetChild( shop, "Item2" )]( null )
    if ( file.command != "fd_rl upgrade shared ability ion" ) throw "Shared ability purchase route"
    payload.ranks.ability = 5
    payload.action = "update"
    FDRL_UIState( EncodeJSON( payload ) )
    if ( Hud_GetChild( shop, "Item2" ).enabled ) throw "Full point row disabled"
    payload.titanless = true
    FDRL_UIState( EncodeJSON( payload ) )
    if ( Hud_GetChild( shop, "Item0" ).enabled || !Hud_GetChild( shop, "Item1" ).enabled || !Hud_GetChild( shop, "Item4" ).enabled ) throw "Titanless retains sprint/Pilot only"
    payload.cash = 0
    FDRL_UIState( EncodeJSON( payload ) )
    if ( Hud_GetChild( shop, "Item4" ).enabled ) throw "One coin test cost enforced in UI"
    print( "[FDRL-UI-VERIFY] PASS current shared packet/claim guards/five shop rows using stubs; native UI tested separately" )
}

entity function FDRLStub_LocalClientPlayer() { return null }
var function FDRLStub_CreateRui( asset path, var topo, int draw, int sort ) { return {} }
void function RuiDestroy( var rui ) {}
void function RuiSetGameTime( var rui, string key, float value ) {}
void function RuiSetBool( var rui, string key, bool value ) {}
