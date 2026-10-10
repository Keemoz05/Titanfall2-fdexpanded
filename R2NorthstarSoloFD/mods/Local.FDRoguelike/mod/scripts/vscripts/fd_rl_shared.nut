global function FDRL_CategoryColor
global function FDRL_CategoryIconPath
global function FDRL_Name
global function FDRL_Description
global function FDRL_Category
global function FDRL_HexEncode
global function FDRL_HexDecode

string function FDRL_HexEncode( string text )
{
    string encoded = ""
    for ( int i = 0; i < text.len(); i++ ) encoded += format( "%02x", text[i] )
    return encoded
}

string function FDRL_HexDecode( string encoded )
{
    if ( encoded.len() % 2 ) throw "Odd hex payload length"
    string digits = "0123456789abcdef"
    string decoded = ""
    for ( int i = 0; i < encoded.len(); i += 2 )
    {
        var high = digits.find( encoded.slice( i, i + 1 ) )
        var low = digits.find( encoded.slice( i + 1, i + 2 ) )
        if ( high == null || low == null ) throw "Invalid hex payload"
        decoded += format( "%c", expect int( high ) * 16 + expect int( low ) )
    }
    return decoded
}

string function FDRL_Name( var id )
{
    switch ( id )
    {
        case "ion_flight": return "Borrowed Flight"
        case "legion_wall": return "Particle Wall"
        case "field_repair": return "Field Repair"
        case "second_wind": return "Second Wind"
        case "emergency_thrusters": return "Emergency Thrusters"
        case "emergency_reserve": return "Emergency Reserve"
        case "shield_gate": return "Shield Gate"
        case "afterburner": return "Afterburner"
        case "titanless": return "Titanless"
        case "battery_raider": return "Battery Raider"
        case "cash": return "Cash Reserve"
    }
    return expect string( id )
}

string function FDRL_Description( var id )
{
    switch ( id )
    {
        case "ion_flight": return "Added key: fly for 6s. Then wait 18s."
        case "legion_wall": return "Added key: deploy Particle Wall for 6s. Cooldown: 10s."
        case "field_repair": return "Each new Wall restores 10% shield. Needs Particle Wall."
        case "second_wind": return "Use a core: restore 10% shield."
        case "emergency_thrusters": return "Enter doomed: +50% movement speed for 3s."
        case "emergency_reserve": return "Once per Titan lifetime, avoid doom with 10% health."
        case "shield_gate": return "Shield breaks: 80% less damage for 3s. Full recharge resets it."
        case "afterburner": return "Dash during flight. Uses normal dash charges. Needs Borrowed Flight."
        case "titanless": return "No Titan. 2x health/tactical recharge, Amped Weapons, +50% reload. Hard+: unlimited reserves."
        case "cash": return "+100 coins. No augment available."
        case "battery_raider": return "Pilot: steal batteries 2x faster, carry +2 batteries, deal +100% rodeo damage."
    }
    return ""
}

string function FDRL_Category( var id )
{
    switch ( id )
    {
        case "battery_raider": return "Pilot"
        case "afterburner":
        case "emergency_thrusters":
        case "ion_flight": return "Mobility"
        case "titanless": return "Firepower"
        case "legion_wall":
        case "emergency_reserve":
        case "shield_gate":
        case "field_repair": return "Defense"
        case "second_wind": return "Core"
    }
    return "Cash"
}

vector function FDRL_CategoryColor( string category )
{
    switch ( category )
    {
        case "Defense": return <0.30, 0.78, 1.0>
        case "Mobility": return <0.30, 0.95, 0.65>
        case "Firepower": return <1.0, 0.48, 0.25>
        case "Core": return <0.78, 0.53, 1.0>
        case "Pilot": return <1.0, 0.82, 0.37>
    }
    return <1.0, 0.82, 0.37>
}


string function FDRL_CategoryIconPath( string category )
{
    switch ( category )
    {
        case "Defense": return "rui/titan_loadout/defensive/titan_defensive_vortex"
        case "Mobility": return "rui/pilot_loadout/tactical/pilot_tactical_grapple"
        case "Firepower": return "rui/titan_loadout/tactical/titan_tactical_rearm"
        case "Core": return "rui/titan_loadout/core/titan_core_vanguard"
        case "Pilot": return "rui/pilot_loadout/tactical/pilot_tactical_grapple"
    }
    return "rui/hud/gametype_icons/bounty_hunt/bh_bonus_icon"
}

