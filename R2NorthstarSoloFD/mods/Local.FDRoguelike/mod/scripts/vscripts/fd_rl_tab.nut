untyped
global function FDRL_TabInit
global function FDRL_TabState
global function FDRL_TabHide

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
    array active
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
    for ( int i = 0; i < 9; i++ )
    {
        file.icons.append( HudElement( "FDRLTabIcon" + i, scoreboard ) )
        file.names.append( HudElement( "FDRLTabName" + i, scoreboard ) )
        file.descriptions.append( HudElement( "FDRLTabDescription" + i, scoreboard ) )
    }
    AddScoreboardShowCallback( FDRL_TabShow )
    AddScoreboardHideCallback( FDRL_TabHide )
    file.ready = true
    FDRL_TabHide()
    if ( file.pending != "" ) FDRL_TabState( file.pending )
}

void function FDRL_TabState( string json )
{
    local packet = DecodeJSON( json, true )
    if ( !( "augments" in packet ) || !( "abilityKeys" in packet ) || !( "type" in packet ) ) return
    if ( !file.ready ) { file.pending = json; return }
    file.augments.clear()
    // Pilot ownership stays visible alongside every equipped Titan build.
    if ( "pilotAugments" in packet )
        foreach ( id in packet.pilotAugments ) file.augments.append( expect string( id ) )
    file.active = expect array( packet.augments )
    foreach ( id in packet.ownedAugments ) file.augments.append( expect string( id ) )
    if("evolutions" in packet) foreach(string bundle in FDRL_GOLD_BUNDLES) if(FDRL_GoldOwned({evolutions=packet.evolutions},bundle)) file.augments.append(bundle)
    file.heading = "OWNED AUGMENTS - " + ( packet.titanless ? "PILOT" : packet.type.toupper() )
    file.keys = expect table( packet.abilityKeys )
    file.offset = minint( file.offset, maxint( 0, file.augments.len() - 9 ) )
    FDRL_TabRender()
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
    Hud_SetText( file.title, file.augments.len() == 0 ? "OWNED AUGMENTS - NONE" : file.heading + ( file.augments.len() > 9 ? " | UP/DOWN: SCROLL" : "" ) )
    for ( int i = 0; i + file.offset < file.augments.len() && i < 9; i++ )
    {
        string id = file.augments[i + file.offset]
        string name = FDRL_Name( id )
        if ( id in file.keys ) name += " [" + FDRL_KeyLabel( expect int( file.keys[id] ) ) + "]"
        if ( !FDRL_IsPilotAugment( id ) && !FDRL_IsGold(id) && !file.active.contains( id ) ) name += " (inactive)"
        Hud_SetText( file.names[i], name )
        Hud_SetText( file.descriptions[i], FDRL_TabDescription( id ) )
        RuiSetImage( Hud_GetRui( file.icons[i] ), "basicImage", StringToAsset( FDRL_AugmentIcon(id) ) )
    }
}

string function FDRL_TabDescription( string id )
{
    switch ( id )
    {
        case "gold_ronin": return "Faster sword swings, Sword Core Arc Waves and Phase Dash fire."
        case "gold_legion": return "Shotgun mode and stronger Smart Core fire."
        case "gold_ion": return "Laser hits grant flat 50% Core charge; Tripwire sets rearm."
        case "gold_northstar": return "Flight Core clusters, stronger weak-point hits and nuclear Titan kills."
        case "gold_tone": return "Faster primary and Tracker Rockets, with stronger Salvo Core."
        case "gold_scorch": return "Own thermite restores shields; Heat Shield damage heals."
        case "multi_missiles": return FDRL_Description(id)
        case "ion_flight": return "Use VTOL Flight"
        case "legion_wall": return "Wall 6s. Base cooldown 10s."
        case "field_repair": return "Removed augment; no effect."
        case "melee_repair": return "Melee hits restore 5% health, even while doomed."
        case "second_wind": return "Core use: 100% shield."
        case "emergency_thrusters": return "Removed augment; no effect."
        case "shield_gate": return "Take 80% less damage for 3 seconds after shields break."
        case "afterburner": return "Dash during VTOL Flight and steer more easily in the air."
        case "titanless": return "Double Pilot health and ability recharge, with Amped Weapons."
        case "battery_raider": return FDRL_Description(id)
        case "encore": return FDRL_Description(id)
    }
    return FDRL_Description( id )
}

void function FDRL_TabShow()
{
    if(GetGameState()>=eGameState.Postmatch) { FDRL_TabHide(); return }
    Hud_Show( file.title )
    Hud_Show( file.background )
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
    foreach ( element in file.icons ) Hud_Hide( element )
    foreach ( element in file.names ) Hud_Hide( element )
    foreach ( element in file.descriptions ) Hud_Hide( element )
}
