untyped
global function FDRL_TabInit
global function FDRL_TabState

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
} file

void function FDRL_TabInit()
{
    // The native client callback runs after scoreboard and player HUD setup.
    AddCallback_OnClientScriptInit( FDRL_TabCreate )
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
    foreach ( id in packet.augments ) file.augments.append( expect string( id ) )
    Hud_SetText( file.title, "EQUIPPED AUGMENTS - " + ( packet.titanless ? "PILOT" : packet.type.toupper() ) )
    for ( int i = 0; i < file.augments.len() && i < 9; i++ )
    {
        string id = file.augments[i]
        string name = FDRL_Name( id )
        if ( id in packet.abilityKeys ) name += " [" + packet.abilityKeys[id] + "]"
        Hud_SetText( file.names[i], name )
        Hud_SetText( file.descriptions[i], FDRL_TabDescription( id ) )
        RuiSetImage( Hud_GetRui( file.icons[i] ), "basicImage", StringToAsset( FDRL_CategoryIconPath( FDRL_Category( id ) ) ) )
    }
    if ( file.augments.len() == 0 ) Hud_SetText( file.title, "EQUIPPED AUGMENTS - NONE" )
    if ( clGlobal.showingScoreboard ) FDRL_TabShow()
}

string function FDRL_TabDescription( string id )
{
    switch ( id )
    {
        case "ion_flight": return "Fly 6s. Cooldown 18s."
        case "legion_wall": return "Wall 6s. Cooldown 10s."
        case "field_repair": return "New Wall: +10% shield."
        case "second_wind": return "Core use: +10% shield."
        case "emergency_thrusters": return "Doomed: +50% speed, 3s."
        case "emergency_reserve": return "Avoid doom once: 10% health."
        case "shield_gate": return "Shield break: -80% damage, 3s."
        case "afterburner": return "Normal dashes while flying."
        case "titanless": return "2x pilot health/tactical. Amped."
        case "battery_raider": return "Pilot: 2x steal/damage. +2 batteries."
    }
    return FDRL_Description( id )
}

void function FDRL_TabShow()
{
    Hud_Show( file.title )
    Hud_Show( file.background )
    for ( int i = 0; i < 9; i++ )
    {
        bool visible = i < file.augments.len()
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
