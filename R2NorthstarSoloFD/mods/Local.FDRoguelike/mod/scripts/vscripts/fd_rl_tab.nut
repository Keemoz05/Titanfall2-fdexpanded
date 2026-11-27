untyped
global function FDRL_TabInit
global function FDRL_TabState
global function FDRL_TabHide
global function FDRL_TabSetJoin

struct
{
    var title
    var background
    array<var> icons
    array<var> names
    array<var> descriptions
    array<string> augments
    bool ready = false
    string pending = ""
    int offset = 0
    string heading = ""
    table keys
    table trial
    array active
    var joinBackground
    var joinLabel
    string join = ""
} file

void function FDRL_TabInit()
{
    // The native client callback runs after scoreboard and player HUD setup.
    AddCallback_OnClientScriptInit( FDRL_TabCreate )
    RegisterButtonPressedCallback( KEY_UP, void function( entity player ) { FDRL_TabScroll( -1 ) } )
    RegisterButtonPressedCallback( KEY_DOWN, void function( entity player ) { FDRL_TabScroll( 1 ) } )
}

void function FDRL_TabCreate( entity player )
{
    var scoreboard = HudElement( "Scoreboard" )
    file.title = HudElement( "FDRLTabTitle", scoreboard )
    file.background = HudElement( "FDRLTabBackground", scoreboard )
    file.joinBackground = HudElement( "FDRLTabJoinBackground", scoreboard )
    file.joinLabel = HudElement( "FDRLTabJoin", scoreboard )
    for ( int i = 0; i < 9; i++ )
    {
        file.icons.append( HudElement( "FDRLTabIcon" + i, scoreboard ) )
        file.names.append( HudElement( "FDRLTabName" + i, scoreboard ) )
        file.descriptions.append( HudElement( "FDRLTabDescription" + i, scoreboard ) )
    }
    AddScoreboardShowCallback( FDRL_TabShow )
    AddScoreboardHideCallback( FDRL_TabHide )
    file.ready = true
    Hud_SetText( file.joinLabel, file.join )
    FDRL_TabHide()
    if ( file.pending != "" ) FDRL_TabState( file.pending )
}

void function FDRL_TabState( string json )
{
    local packet = DecodeJSON( json, true )
    if ( !( "augments" in packet ) || !( "abilityKeys" in packet ) || !( "type" in packet ) ) return
    if ( !file.ready ) { file.pending = json; return }
    file.trial = "trial" in packet?expect table(packet.trial):{}
    file.augments.clear()
    if(file.trial.len()) file.augments.append("evolution_trial")
    // Pilot ownership stays visible alongside every equipped Titan build.
    if ( "pilotAugments" in packet )
        foreach ( id in packet.pilotAugments )
            if ( !FDRL_IsRetiredAugment( id ) ) file.augments.append( expect string( id ) )
    file.active = expect array( packet.augments )
    array owned = "ownedAugments" in packet ? expect array(packet.ownedAugments) : file.active
    foreach ( id in owned )
    {
        string augment = expect string(id)
        if(!file.augments.contains(augment)) file.augments.append(augment)
    }
    if("evolutions" in packet) foreach(string bundle in FDRL_GOLD_BUNDLES) if(FDRL_GoldOwned({evolutions=packet.evolutions},bundle)) file.augments.append(bundle)
    file.heading = "OWNED AUGMENTS - " + packet.type.toupper()
    file.keys = expect table( packet.abilityKeys )
    file.offset = minint( file.offset, maxint( 0, file.augments.len() - 9 ) )
    FDRL_TabRender()
    if ( clGlobal.showingScoreboard ) FDRL_TabShow()
}

// Multiplayer only: the address friends use to join, and the player count.
void function FDRL_TabSetJoin( string text )
{
    file.join = text
    if ( !file.ready ) return
    Hud_SetText( file.joinLabel, text )
    if ( clGlobal.showingScoreboard ) FDRL_TabShow()
}

void function FDRL_TabScroll( int direction )
{
    if ( !file.ready || !clGlobal.showingScoreboard ) return
    file.offset = minint( maxint( 0, file.offset + direction ), maxint( 0, file.augments.len() - 9 ) )
    FDRL_TabRender()
    FDRL_TabShow()
}

void function FDRL_TabRender()
{
    bool inactive = false
    foreach ( string id in file.augments )
        if ( FDRL_TabInactive( id ) ) inactive = true
    string title = file.augments.len() == 0 ? "OWNED AUGMENTS - NONE" : file.heading
    if ( inactive ) title += " | GRAY: INACTIVE"
    if ( file.augments.len() > 9 ) title += " | UP/DOWN: SCROLL"
    Hud_SetText( file.title, title )
    for ( int i = 0; i + file.offset < file.augments.len() && i < 9; i++ )
    {
        string id = file.augments[i + file.offset]
        string name = id=="evolution_trial"?expect string(file.trial.name):FDRL_Name( id )
        if ( id in file.keys ) name += " [" + FDRL_KeyLabel( expect int( file.keys[id] ) ) + "]"
        // Gray marks an augment this Titan cannot use; a text suffix overflowed.
        bool off = FDRL_TabInactive( id )
        Hud_SetText( file.names[i], name )
        Hud_SetColor( file.names[i], off ? 140 : 255, off ? 140 : 255, off ? 140 : 255, 255 )
        Hud_SetText( file.descriptions[i], id=="evolution_trial" ? expect string(file.trial.text) : FDRL_Description( id ) )
        RuiSetImage( Hud_GetRui( file.icons[i] ), "basicImage", StringToAsset( id=="evolution_trial"?FDRL_CategoryIconPath("Core"):FDRL_AugmentIcon(id) ) )
    }
}

bool function FDRL_TabInactive( string id )
{
    return id!="evolution_trial" && !FDRL_IsPilotAugment( id ) && !FDRL_IsGold(id) && !file.active.contains( id )
}

void function FDRL_TabShow()
{
    if(GetGameState()>=eGameState.Postmatch) { FDRL_TabHide(); return }
    Hud_Show( file.title )
    Hud_Show( file.background )
    Hud_SetVisible( file.joinBackground, file.join != "" )
    Hud_SetVisible( file.joinLabel, file.join != "" )
    for ( int i = 0; i < 9; i++ )
    {
        bool visible = i + file.offset < file.augments.len()
        Hud_SetVisible( file.icons[i], visible )
        Hud_SetVisible( file.names[i], visible )
        Hud_SetVisible( file.descriptions[i], visible )
    }
}

void function FDRL_TabHide()
{
    Hud_Hide( file.title )
    Hud_Hide( file.background )
    Hud_Hide( file.joinBackground )
    Hud_Hide( file.joinLabel )
    foreach ( element in file.icons ) Hud_Hide( element )
    foreach ( element in file.names ) Hud_Hide( element )
    foreach ( element in file.descriptions ) Hud_Hide( element )
}
