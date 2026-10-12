global function FDRL_IsPilotCombo
global function FDRL_IsPilotAugment
global function FDRL_KeyLabel
global function FDRL_CategoryColor
global function FDRL_CategoryIconPath
global function FDRL_Name
global function FDRL_Description
global function FDRL_Category
global function FDRL_HexEncode
global function FDRL_HexDecode
global function FDRL_KeepCosmeticUnlocked
global function FDRL_RunMetadataValid
global function FDRL_RunStorageAvailable

// Saving uses the versioned store; the retired per-player writer stays disabled.
bool function FDRL_RunStorageAvailable() { return GetConVarBool("fd_rl_saving") && GetConVarBool("fd_rl_local_progression") }

bool function FDRL_RunMetadataValid( var data )
{
    try
    {
        if ( typeof data != "table" ) return false
        table snapshot = expect table(data)
        if ( snapshot.schema != 2 || snapshot.spawn != "fresh_pilot" || typeof snapshot.phase != "string" || typeof snapshot.identity != "string" || (expect string(snapshot.identity)).len()==0 || typeof snapshot.unfinished != "bool" ) return false
        if ( typeof snapshot.map != "string" || typeof snapshot.playlist != "string" || !FDSolo_ValidPair(expect string(snapshot.map),expect string(snapshot.playlist)) ) return false
        if ( typeof snapshot.wave != "int" || typeof snapshot.retries != "int" || typeof snapshot.players != "table" ) return false
        int wave = expect int(snapshot.wave)
        int retries = expect int(snapshot.retries)
        table players = expect table(snapshot.players)
        return wave>=0 && wave<20 && retries>=0 && retries<=3 && players.len()>0 && players.len()<=4
    }
    catch ( ex ) { return false }
}

bool function FDRL_KeepCosmeticUnlocked( string ref )
{
    if ( !GetConVarBool("fd_rl_local_progression") || !ItemDefined(ref) ) return false
    int type = GetItemType(ref)
    return [ eItemTypes.CAMO_SKIN, eItemTypes.CAMO_SKIN_TITAN, eItemTypes.CAMO_SKIN_PILOT, eItemTypes.WEAPON_SKIN,
        eItemTypes.TITAN_WARPAINT, eItemTypes.TITAN_NOSE_ART, eItemTypes.PRIME_TITAN_NOSE_ART, eItemTypes.PRIME_TITAN,
        eItemTypes.CALLING_CARD, eItemTypes.CALLSIGN_ICON, eItemTypes.PILOT_EXECUTION, eItemTypes.PILOT_SUIT,
        eItemTypes.TITAN_ION_EXECUTION, eItemTypes.TITAN_TONE_EXECUTION, eItemTypes.TITAN_SCORCH_EXECUTION,
        eItemTypes.TITAN_LEGION_EXECUTION, eItemTypes.TITAN_NORTHSTAR_EXECUTION, eItemTypes.TITAN_RONIN_EXECUTION, eItemTypes.TITAN_VANGUARD_EXECUTION ].contains(type)
}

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
        case "dash_reserve": return "Dash Reserve"
        case "combat_strafe": return "Combat Strafe"
        case "slipstream": return "Slipstream"
        case "vector_thrusters": return "Vector Thrusters"
        case "core_guard": return "Core Guard"
        case "core_conduit": return "Core Conduit"
        case "core_aftershock": return "Core Aftershock"
        case "last_stand": return "Last Stand"
        case "execution_cover": return "Execution Cover"
        case "energy_siphon": return "Borrowed Energy Siphon"
        case "heat_shield": return "Borrowed Heat Shield"
        case "vortex_shield": return "Borrowed Vortex Shield"
        case "tether_trap": return "Borrowed Tether Trap"
        case "phase_dash": return "Borrowed Phase Dash"
        case "backup_xo16": return "Backup Gun: XO-16"
        case "backup_leadwall": return "Backup Gun: Leadwall"
        case "arc_wave": return "Borrowed Arc Wave"
        case "fire_wall": return "Borrowed Fire Wall"
        case "laser_shot": return "Borrowed Laser Shot"
        case "cluster_missile": return "Borrowed Cluster Missile"
        case "tripwire": return "Borrowed Tripwire"
        case "salvage_drones": return "Salvage Drones"
        case "battery_thief": return "Battery Thief"
        case "overdrive": return "Overdrive"
        case "extended_operation": return "Extended Operation"
        case "emergency_activation": return "Emergency Activation"
        case "encore": return "Encore"
        case "movement_demon": return "Movement Demon"
        case "cloak_phase": return "Cloak + Phase Shift"
        case "pulse_holo": return "Pulse Blade + Holo Pilot + Phase Embark"
        case "ion_flight": return "Borrowed Flight"
        case "legion_wall": return "Particle Wall"
        case "field_repair": return "Field Repair"
        case "second_wind": return "Second Wind"
        case "emergency_thrusters": return "Emergency Thrusters"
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
        case "dash_reserve": return "+1 dash capacity. No free charged dash on acquisition."
        case "combat_strafe": return "25% less movement penalty while aiming or firing."
        case "slipstream": return "Dash: +20% sprint speed for 3s. Refreshes; does not stack."
        case "vector_thrusters": return "+20% dash distance. Normal dash cost and recharge."
        case "core_guard": return "20% less damage during a duration Core, or 3s after an instant Core."
        case "core_conduit": return "+10% actual Titan Core gains. Does not affect Pilot build meter."
        case "core_aftershock": return "Core: 400-radius Arc pulse, 500 Titan / 50 other damage; 2s slow. Duration Cores pulse on natural end. Encore: half damage."
        case "last_stand": return "Enter doomed: refill shields once per Titan life."
        case "execution_cover": return "Complete an execution: leave native Electric Smoke."
        case "energy_siphon": return "Added key: Energy Siphon. Cooldown: 12s."
        case "heat_shield": return "Hold added key: Heat Shield, up to 4s. Cooldown: 12s."
        case "vortex_shield": return "Hold added key: catch and release shots, up to 4s. Cooldown: 12s."
        case "tether_trap": return "Added key: Tether Trap. Cooldown: 12s."
        case "phase_dash": return "Added key: Phase Dash. Cooldown: 12s."
        case "backup_xo16": return "Add a native XO-16. Switch with normal weapon controls."
        case "backup_leadwall": return "Add a native Leadwall. Switch with normal weapon controls."
        case "arc_wave": return "Added key: Arc Wave. Cooldown: 10s."
        case "fire_wall": return "Added key: Fire Wall. Cooldown: 10s."
        case "laser_shot": return "Added key: Laser Shot. Cooldown: 10s."
        case "cluster_missile": return "Added key: Cluster Missile. Cooldown: 12s."
        case "tripwire": return "Added key: Tripwire. Cooldown: 12s."
        case "salvage_drones": return "Real Titan death releases two rocket drones for 30s."
        case "battery_thief": return "Complete an execution: apply one native battery directly."
        case "overdrive": return "Core damage +50%; duration -25%."
        case "extended_operation": return "Core duration +50%; damage -25%."
        case "emergency_activation": return "Duration cores start at 50% with proportional duration."
        case "encore": return "One free second core: half duration/damage. Monarch: half shields, no upgrade/heal. No chain."
        case "movement_demon": return "4: Stim (6s/25s). 5: Grapple (15s cooldown)."
        case "cloak_phase": return "4: Cloak (8s/25s). 5: Phase Shift (2s/20s)."
        case "pulse_holo": return "4: Pulse Blade (25s). 5: Holo Pilot (20s). Native Phase Embark."
        case "ion_flight": return "Added key: fly for 6s. Then wait 18s."
        case "legion_wall": return "Added key: deploy Particle Wall for 6s. Cooldown: 10s."
        case "field_repair": return "Each new Wall restores 50% maximum shield. Needs Particle Wall."
        case "second_wind": return "Use a core: refill shields to 100%."
        case "emergency_thrusters": return "Enter doomed: +50% movement speed for 3s."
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
        case "dash_reserve":
        case "combat_strafe":
        case "slipstream":
        case "vector_thrusters": return "Mobility"
        case "core_guard":
        case "core_conduit":
        case "core_aftershock": return "Core"
        case "last_stand": return "Defense"
        case "execution_cover": return "Defense"
        case "energy_siphon": return "Defense"
        case "heat_shield": return "Defense"
        case "vortex_shield": return "Defense"
        case "tether_trap": return "Defense"
        case "phase_dash": return "Mobility"
        case "backup_xo16": return "Firepower"
        case "backup_leadwall": return "Firepower"
        case "arc_wave": return "Firepower"
        case "fire_wall": return "Firepower"
        case "laser_shot": return "Firepower"
        case "cluster_missile": return "Firepower"
        case "tripwire": return "Firepower"
        case "salvage_drones": return "Firepower"
        case "battery_thief": return "Firepower"
        case "overdrive": return "Core"
        case "extended_operation": return "Core"
        case "emergency_activation": return "Core"
        case "encore": return "Core"
        case "movement_demon": return "Pilot"
        case "cloak_phase": return "Pilot"
        case "pulse_holo": return "Pilot"
        case "battery_raider": return "Pilot"
        case "afterburner":
        case "emergency_thrusters":
        case "ion_flight": return "Mobility"
        case "titanless": return "Firepower"
        case "legion_wall":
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


bool function FDRL_IsPilotCombo( var id )
{
    return id == "movement_demon" || id == "cloak_phase" || id == "pulse_holo"
}
bool function FDRL_IsPilotAugment( var id )
{
    return id == "battery_raider" || FDRL_IsPilotCombo( id )
}
string function FDRL_KeyLabel( int slot )
{
    return slot > 9 ? "Shift+" + ( slot - 9 ) : "" + slot
}
