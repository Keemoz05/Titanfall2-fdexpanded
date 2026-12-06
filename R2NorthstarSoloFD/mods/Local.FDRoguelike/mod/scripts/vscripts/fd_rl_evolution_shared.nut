untyped
globalize_all_functions

// Native viewmodel placement and the pod's measured firing muzzle.
global const vector FDRL_TONE_POD_OFFSET = <0,-12,0>
global const vector FDRL_TONE_MUZZLE_OFFSET = <54,-16,14>



global const array<string> FDRL_EVOLUTIONS = [ "sword_arc", "phase_fire", "legion_shotgun", "smart_ramp", "laser_charge", "laser_core_mobility", "flight_clusters", "railgun_nuke", "tone_barrage", "super_salvo", "thermite_shields", "heat_heal" ]
global const array<string> FDRL_GOLD_BUNDLES = [ "gold_ronin", "gold_legion", "gold_ion", "gold_northstar", "gold_tone", "gold_scorch" ]

bool function FDRL_IsGold(var id) { return FDRL_GOLD_BUNDLES.contains(expect string(id)) }

array<string> function FDRL_GoldEffects(string id)
{
    switch(id)
    {
        case "gold_ronin": return ["sword_arc","phase_fire"]
        case "gold_legion": return ["legion_shotgun","smart_ramp"]
        case "gold_ion": return ["laser_charge","laser_core_mobility"]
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
        case "gold_ronin": return "Faster sword, Arc Waves in Sword Core, fire trail on Phase Dash."
        case "gold_legion": return "Press B for a 35-round shotgun mode. Smart Core ramps up damage."
        case "gold_ion": return "Laser Shot hits give 50% Core. Laser Core bounces and can hover."
        case "gold_northstar": return "Faster Flight Core with clusters. B at full charge for a Nuclear Supershot."
        case "gold_tone": return "Gun and Tracker Rockets fire 50% faster. Salvo Core hits harder."
        case "gold_scorch": return "Napalm gun; thermite lasts 5 seconds longer and restores shields. Heat Shield damage restores health."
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
        if ( typeof id != "string" ) return false
        string effect = id == "permanent_tripwire" ? "laser_core_mobility" : expect string(id)
        if ( !FDRL_EVOLUTIONS.contains( effect ) || seen.contains(effect) ) return false
        seen.append(effect)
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
        case "laser_core_mobility": return "Laser Core Mobility"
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
    RegisterNetworkedVariable("fdrlNuclearState",SNDC_PLAYER_EXCLUSIVE,SNVT_INT,0)
    RegisterNetworkedVariable("fdrlNuclearReadyAt",SNDC_PLAYER_EXCLUSIVE,SNVT_TIME,0.0)
    RegisterNetworkedVariable("fdrlNuclearCooldownEnd",SNDC_PLAYER_EXCLUSIVE,SNVT_TIME,0.0)
    // Lets the client show the Nuclear Supershot key hint only when owned.
    RegisterNetworkedVariable("fdrlNuclearOwned",SNDC_PLAYER_EXCLUSIVE,SNVT_BOOL,false)
}
#endif
