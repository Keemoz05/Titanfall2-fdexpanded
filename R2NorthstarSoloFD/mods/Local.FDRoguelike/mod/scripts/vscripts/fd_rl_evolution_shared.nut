untyped
globalize_all_functions

global const array<string> FDRL_EVOLUTIONS = [ "sword_arc", "phase_fire", "legion_shotgun", "smart_ramp", "laser_charge", "permanent_tripwire", "flight_clusters", "railgun_nuke", "tone_barrage", "super_salvo", "thermite_shields", "heat_heal" ]

bool function FDRL_EvolutionDataValid( var shared )
{
    if ( typeof shared != "table" ) return false
    if ( !( "evolutions" in shared ) ) return true // Older saves have no evolutions.
    if ( typeof shared.evolutions != "array" || shared.evolutions.len() > FDRL_EVOLUTIONS.len() ) return false
    array seen
    foreach ( id in shared.evolutions )
    {
        if ( typeof id != "string" || !FDRL_EVOLUTIONS.contains( expect string(id) ) || seen.contains(id) ) return false
        seen.append(id)
    }
    return true
}

string function FDRL_EvolutionName( string id )
{
    switch ( id )
    {
        case "sword_arc": return "Arc Sword"
        case "phase_fire": return "Phase Fire"
        case "legion_shotgun": return "Legion Shotgun"
        case "smart_ramp": return "Ramping Smart Core"
        case "laser_charge": return "Laser Charge"
        case "permanent_tripwire": return "Permanent Tripwire"
        case "flight_clusters": return "Cluster Flight Core"
        case "railgun_nuke": return "Nuclear Railgun"
        case "tone_barrage": return "Rapid Tracker Rockets"
        case "super_salvo": return "Super Salvo Core"
        case "thermite_shields": return "Thermite Shields"
        case "heat_heal": return "Healing Heat Shield"
    }
    return id
}
