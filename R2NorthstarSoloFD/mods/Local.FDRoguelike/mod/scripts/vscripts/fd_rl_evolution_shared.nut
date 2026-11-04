untyped
globalize_all_functions

// Native viewmodel placement and the pod's measured firing muzzle.
global const vector FDRL_TONE_POD_OFFSET = <0,-12,0>
global const vector FDRL_TONE_MUZZLE_OFFSET = <54,-16,14>



global const array<string> FDRL_EVOLUTIONS = [ "sword_arc", "phase_fire", "legion_shotgun", "smart_ramp", "laser_charge", "permanent_tripwire", "flight_clusters", "railgun_nuke", "tone_barrage", "super_salvo", "thermite_shields", "heat_heal" ]
global const array<string> FDRL_GOLD_BUNDLES = [ "gold_ronin", "gold_legion", "gold_ion", "gold_northstar", "gold_tone", "gold_scorch" ]

bool function FDRL_IsGold(var id) { return FDRL_GOLD_BUNDLES.contains(expect string(id)) }

array<string> function FDRL_GoldEffects(string id)
{
    switch(id)
    {
        case "gold_ronin": return ["sword_arc","phase_fire"]
        case "gold_legion": return ["legion_shotgun","smart_ramp"]
        case "gold_ion": return ["laser_charge","permanent_tripwire"]
        case "gold_northstar": return ["flight_clusters","railgun_nuke"]
        case "gold_tone": return ["tone_barrage","super_salvo"]
        case "gold_scorch": return ["thermite_shields","heat_heal"]
    }
    return []
}

bool function FDRL_GoldOwned(var shared,string id)
{
    if(!FDRL_IsGold(id) || !("evolutions" in shared)) return false
    foreach(string effect in FDRL_GoldEffects(id)) if(!shared.evolutions.contains(effect)) return false
    return true
}

string function FDRL_GoldName(string id)
{
    switch(id)
    {
        case "gold_ronin": return "Ronin"
        case "gold_legion": return "Legion"
        case "gold_ion": return "Ion"
        case "gold_northstar": return "Northstar"
        case "gold_tone": return "Tone"
        case "gold_scorch": return "Scorch"
    }
    return ""
}

string function FDRL_GoldDescription(string id)
{
    switch(id)
    {
        case "gold_ronin": return "Swing your sword 25% faster and shoot an Arc Wave during each Sword Core cut. Phase Dash leaves a trail of fire."
        case "gold_legion": return "Gain a 35-round shotgun with full close-range Power Shot damage and knockback. Smart Core switches to close range, blocks shotgun mode and builds up to double damage as you fire."
        case "gold_ion": return "Each Laser Shot that hits an enemy grants a flat 50% Core charge. Keep up to three Tripwire sets that rearm after 10 seconds."
        case "gold_northstar": return "Flight Core missiles leave cluster explosions. Railgun hits deal 30% more weak-point damage to Titans and Reapers, and Titan weak-point kills cause nuclear ejection."
        case "gold_tone": return "Fire your primary and Tracker Rockets 50% faster, including together. Salvo Core deals 50% more damage with larger rockets and explosions."
        case "gold_scorch": return "Your thermite restores shields without hurting you. Heat Shield damage restores health."
    }
    return ""
}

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

#if SERVER || CLIENT
void function FDRL_EvolutionNetworkInit()
{
    AddCallback_OnRegisteringCustomNetworkVars(FDRL_EvolutionNetworkVars)
}

void function FDRL_EvolutionNetworkVars()
{
    RegisterNetworkedVariable("fdrlShotgunLong",SNDC_PLAYER_EXCLUSIVE,SNVT_BOOL,false)
}
#endif
