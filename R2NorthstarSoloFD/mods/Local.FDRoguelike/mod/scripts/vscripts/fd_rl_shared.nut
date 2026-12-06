global const array<string> FDRL_TYPES = [ "ion", "scorch", "northstar", "ronin", "tone", "legion", "vanguard", "archon", "brute4" ]
// Enabled only in disposable developer test copies, never by saved settings.
global const bool FDRL_DEVELOPMENT_ENABLED = false
// Final-wave starts are available only in explicitly prepared test copies.
global const bool FDRL_FINAL_WAVE_TEST_ENABLED = false

global function FDRL_IsRetiredAugment
global function FDRL_IsPilotCombo
global function FDRL_IsPilotAugment
global function FDRL_KeyLabel
global function FDRL_IsBorrowedPower
global function FDRL_BorrowedPowerCount
global const int FDRL_POWER_LIMIT = 9
global const asset FDRL_INFANTRY_ICON = $"rui/hud/gametype_icons/fd/fd_icon_grunt"
global const asset FDRL_MORTAR_HUNTER_ICON = $"rui/hud/gametype_icons/fd/fd_icon_drone"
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
global function FDRL_MultiplayerRun
global function FDRL_RunSavingActive
global function FDRL_CategoryBonusText
global function FDRL_AugmentIcon
global function FDRL_AugmentDetails
global function FDRL_SoloItemUnlocked
global function FDRL_ClearRetiredRunState
global function FDRL_MortarCheckpointValid
global const array<string> FDRL_POOL = [ "multi_missiles", "melee_repair", "blast_plating", "reaper_salvage", "shield_recovery", "dash_reserve", "combat_strafe", "slipstream", "vector_thrusters", "titan_slide", "clear_sight", "core_guard", "core_conduit", "core_aftershock", "ion_flight", "legion_wall", "second_wind", "shield_gate", "titanless", "battery_raider", "last_stand", "execution_cover", "weakpoint_specialist", "energy_siphon", "heat_shield", "tether_trap", "phase_dash", "backup_xo16", "backup_leadwall", "arc_wave", "fire_wall", "laser_shot", "cluster_missile", "shield_breaker", "battery_thief", "overdrive", "extended_operation", "encore", "pilot_dash", "triple_jump", "soft_landing", "at_magazines", "movement_demon", "cloak_phase", "pulse_holo", "recharging_smoke" ]

// Explicit solo checkpoints and manual Resume. Permanent progression stays separate.
const bool FDRL_RUN_SAVING_ENABLED = true
bool function FDRL_RunStorageAvailable() { return FDRL_RUN_SAVING_ENABLED && GetConVarBool("fd_rl_saving") && GetConVarBool("fd_rl_local_progression") }
// Set by the host when it starts a multiplayer run. Multiplayer runs are never saved.
bool function FDRL_MultiplayerRun() { return GetConVarBool("fd_solo_multiplayer") }
bool function FDRL_RunSavingActive() { return FDRL_RunStorageAvailable() && !FDRL_MultiplayerRun() }

// Shared by frontend metadata checks and the server's full checkpoint validator.
// Legacy records have no squad field because those versions could not save one.
bool function FDRL_MortarCheckpointValid(var value,string identity)
{
    try
    {
        if(typeof value!="table") return false
        table entry=expect table(value)
        table run=expect table(entry.run)
        bool owned="mortarHunter" in run && expect bool(run.mortarHunter)
        if("mortarHunter" in run && typeof run.mortarHunter!="bool") return false
        if(!("mortar" in entry)) return !owned
        if(typeof entry.mortar!="table") return false
        table data=expect table(entry.mortar)
        if(typeof data!="table" || data.len()!=3 || typeof data.owner!="string" || data.owner!=identity ||
            typeof data.refreshedWave!="int" || data.refreshedWave < -1 || data.refreshedWave>20 ||
            typeof data.units!="array" || (expect array(data.units)).len()>4 || (!owned && (expect array(data.units)).len()>0)) return false
        foreach(var item in expect array(data.units))
        {
            if(typeof item!="table") return false
            table unit=expect table(item)
            if(typeof unit!="table" || unit.len()!=2 || typeof unit.health!="int" || unit.health<1 || unit.health>250 ||
                typeof unit.origin!="array" || (expect array(unit.origin)).len()!=3) return false
            foreach(var number in expect array(unit.origin))
                if(!["int","float"].contains(typeof number) || !(number>= -100000.0 && number<=100000.0)) return false
        }
        return true
    }
    catch(ex) { return false }
}

void function FDRL_ClearRetiredRunState( table run )
{
    foreach ( string key in ["curse","activeCurse","scheduled"] ) if ( key in run ) delete run[key]
    table builds=expect table(run.builds)
    foreach ( var value in builds )
    {
        table build=expect table(value)
        foreach ( string key in ["sale","saleBought","rerolls"] ) if ( key in build ) delete build[key]
    }
}

bool function FDRL_SoloItemUnlocked( string ref )
{
    bool solo = GetConVarBool("fd_solo_active")
    #if UI
    solo = IsFullyConnected() ? solo && GetCurrentPlaylistVarString("boost_store_mode","off")=="fd" : solo || GetConVarBool("fd_rl_local_progression")
    #else
    solo = solo && GAMETYPE=="fd"
    #endif
    if ( !solo ) return false
    // These class IDs must work before the frontend item catalog is ready.
    if ( ["ion","scorch","northstar","ronin","tone","legion","vanguard","#DEFAULT_TITAN_1","#DEFAULT_TITAN_6"].contains(ref) ) return true
    if ( ["burnmeter_ap_turret_weapon","burnmeter_at_turret_weapon","burnmeter_ap_turret_weapon_infinite","burnmeter_at_turret_weapon_infinite","burnmeter_harvester_shield"].contains(ref) ) return true
    return ItemDefined(ref) && GetItemType(ref)==eItemTypes.TITAN
}

string function FDRL_CategoryBonusText( string category, int count )
{
    int step = count >= 4 ? 4 : count >= 2 ? 2 : 0
    switch ( category )
    {
        case "Defense": return step == 4 ? "Take 30% less damage." : step == 2 ? "Take 15% less damage." : "No damage reduction yet."
        case "Mobility": return step == 4 ? "Dash recharge time is 50% shorter." : step == 2 ? "Dash recharge time is 25% shorter." : "Normal dash recharge time."
        case "Firepower": return step == 4 ? "Deal 30% more damage." : step == 2 ? "Deal 15% more damage." : "No extra damage yet."
        case "Core": return step == 4 ? "Hold up to 400% Core charge." : step == 2 ? "Hold up to 200% Core charge." : "Hold up to 100% Core charge."
        case "Pilot": return ""
    }
    return ""
}

string function FDRL_AugmentDetails( string id )
{
    switch ( id )
    {

        case "multi_missiles": return "12 rockets. Full refill: 30s + 2s delay"
        case "ion_flight": return "Cooldown: 18s after landing"
        case "legion_wall": return "Cooldown: 10s"
        case "heat_shield":
        case "vortex_shield": return "Hold to block | Cooldown: 12s"
        case "energy_siphon":
        case "tether_trap":
        case "phase_dash":
        case "cluster_missile":
        case "tripwire": return "Cooldown: 12s"
        case "arc_wave":
        case "fire_wall":
        case "laser_shot": return "Cooldown: 10s"
        case "overdrive": return "Timed Cores only | +5% each second"
        case "extended_operation": return "Timed Cores only | Up to double Core time"
        case "movement_demon": return "4: Stim | 5: Grapple"
        case "cloak_phase": return "4: Cloak | 5: Phase Shift"
        case "pulse_holo": return "4: Pulse Blade | 5: Holo Pilot"
    }
    return ""
}

bool function FDRL_RunMetadataValid( var data )
{
    try
    {
        if ( typeof data != "table" ) return false
        table snapshot = expect table(data)
        if ( snapshot.schema != 2 || snapshot.spawn != "fresh_pilot" || typeof snapshot.phase != "string" || !["combat","intermission"].contains(expect string(snapshot.phase)) || typeof snapshot.identity != "string" || (expect string(snapshot.identity)).len()==0 || (expect string(snapshot.identity)).len()>80 || typeof snapshot.unfinished != "bool" ) return false
        if ( typeof snapshot.map != "string" || typeof snapshot.playlist != "string" || !FDSolo_ValidPair(expect string(snapshot.map),expect string(snapshot.playlist)) ) return false
        if ( typeof snapshot.wave != "int" || typeof snapshot.retries != "int" || typeof snapshot.players != "table" ) return false
        int wave = expect int(snapshot.wave)
        int retries = expect int(snapshot.retries)
        table players = expect table(snapshot.players)
        if ( typeof snapshot.reserve!="int" || snapshot.reserve<0 || typeof snapshot.harvester!="table" || typeof snapshot.friendlies!="table" || typeof snapshot.equipment!="array" ) return false
        if("infantry" in snapshot && snapshot.infantry!=null && !FDRL_InfantryStateValid(snapshot.infantry)) return false
        foreach ( identity, value in players )
        {
            if ( typeof value!="table" ) return false
            table entry=expect table(value)
            if ( !("run" in entry) || typeof entry.run!="table" || typeof entry.inventory!="array" || typeof entry.shields!="int" || typeof entry.rodeo!="int" || typeof entry.aegis!="table" ) return false
            table run=expect table(entry.run)
            if(typeof identity!="string" || !FDRL_MortarCheckpointValid(entry,expect string(identity))) return false
            if ( typeof run.shared!="table" || typeof run.builds!="table" || typeof run.pilotAugments!="array" || typeof run.reward!="table" || typeof run.cash!="int" || run.cash<0 ||
                run.nextWave!=wave || run.completed!=wave || typeof run.unfinished!="bool" || !run.unfinished ) return false
            table shared=expect table(run.shared)
            if(!FDRL_EvolutionDataValid(shared)) return false
            if ( typeof shared.augments!="array" || typeof shared.ranks!="table" ) return false
            table ranks=expect table(shared.ranks)
            foreach ( string stat in ["magazine","sprint","ability","meter","pilot"] )
                if ( !(stat in ranks) || typeof ranks[stat]!="int" || ranks[stat]<0 || ranks[stat]>5 ) return false
            if("fire_rate" in ranks && (typeof ranks.fire_rate!="int" || ranks.fire_rate<0 || ranks.fire_rate>5)) return false
        }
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

// Squirrel strings cannot grow in place: "text += piece" copies the whole string.
// Building a 40 KB profile one byte at a time copied about a gigabyte and froze
// the game on every 30 s profile sync. Short pieces are joined in pairs instead.
struct
{
    array<string> byteHex
    array<string> byteChar
} fdrlHex

void function FDRL_HexTables()
{
    if ( fdrlHex.byteHex.len() ) return
    for ( int i = 0; i < 256; i++ )
    {
        fdrlHex.byteHex.append( format( "%02x", i ) )
        fdrlHex.byteChar.append( format( "%c", i ) )
    }
}

string function FDRL_JoinPieces( array<string> parts )
{
    while ( parts.len() > 1 )
    {
        array<string> joined
        for ( int i = 0; i < parts.len(); i += 2 )
            joined.append( i + 1 < parts.len() ? parts[i] + parts[i + 1] : parts[i] )
        parts = joined
    }
    return parts.len() ? parts[0] : ""
}

int function FDRL_HexDigit( int code )
{
    if ( code >= 48 && code <= 57 ) return code - 48   // 0-9
    if ( code >= 97 && code <= 102 ) return code - 87  // a-f
    return -1
}

string function FDRL_HexEncode( string text )
{
    FDRL_HexTables()
    array<string> parts
    string piece = ""
    for ( int i = 0; i < text.len(); i++ )
    {
        piece += fdrlHex.byteHex[expect int( text[i] ) & 255]
        if ( piece.len() >= 64 ) { parts.append( piece ); piece = "" }
    }
    parts.append( piece )
    return FDRL_JoinPieces( parts )
}

string function FDRL_HexDecode( string encoded )
{
    if ( encoded.len() % 2 ) throw "Odd hex payload length"
    FDRL_HexTables()
    array<string> parts
    string piece = ""
    for ( int i = 0; i < encoded.len(); i += 2 )
    {
        int high = FDRL_HexDigit( expect int( encoded[i] ) & 255 )
        int low = FDRL_HexDigit( expect int( encoded[i + 1] ) & 255 )
        if ( high < 0 || low < 0 ) throw "Invalid hex payload"
        piece += fdrlHex.byteChar[high * 16 + low]
        if ( piece.len() >= 32 ) { parts.append( piece ); piece = "" }
    }
    parts.append( piece )
    return FDRL_JoinPieces( parts )
}

string function FDRL_Name( var id )
{
    if(FDRL_IsGold(id)) return FDRL_GoldName(expect string(id)) + " Power-Up"
    switch ( id )
    {

        case "multi_missiles": return "Multi-Missiles"
        case "dash_reserve": return "Dash Reserve"
        case "combat_strafe": return "Combat Strafe"
        case "slipstream": return "Slipstream"
        case "vector_thrusters": return "Vector Thrusters"
        case "titan_slide": return "Titan Slide"
        case "clear_sight": return "Clear Sight"
        case "core_guard": return "Core Guard"
        case "core_conduit": return "Core Conduit"
        case "core_aftershock": return "Core Aftershock"
        case "melee_repair": return "Melee Repair"
        case "last_stand": return "Last Stand"
        case "execution_cover": return "Execution Cover"
        case "blast_plating": return "Blast Plating"
        case "reaper_salvage": return "Reaper Salvage"
        case "shield_recovery": return "Shield Recovery"
        case "weakpoint_specialist": return "Weakpoint Specialist"
        case "recharging_smoke": return "Enhanced Smoke"
        case "ordnance_scavenger": return "Ordnance Scavenger"
        case "hit_and_run": return "Hit and Run"
        case "triple_jump": return "Triple Jump"
        case "pilot_dash": return "Pilot Dash"
        case "soft_landing": return "Air Control"
        case "at_magazines": return "Anti-Titan Magazines"
        case "energy_siphon": return "Energy Siphon"
        case "heat_shield": return "Heat Shield"
        case "vortex_shield": return "Vortex Shield"
        case "tether_trap": return "Tether Trap"
        case "phase_dash": return "Phase Dash"
        case "backup_xo16": return "Backup XO-16"
        case "backup_leadwall": return "Backup Leadwall"
        case "arc_wave": return "Arc Wave"
        case "fire_wall": return "Fire Wall"
        case "laser_shot": return "Laser Shot"
        case "cluster_missile": return "Cluster Missile"
        case "tripwire": return "Tripwire"
        case "salvage_drones": return "Salvage Drones"
        case "shield_breaker": return "Shield Breaker"
        case "battery_thief": return "Battery Thief"
        case "overdrive": return "Overdrive"
        case "extended_operation": return "Extended Operation"
        case "emergency_activation": return "Emergency Activation"
        case "encore": return "Encore"
        case "movement_demon": return "Movement Demon"
        case "cloak_phase": return "Cloak + Phase Shift"
        case "pulse_holo": return "Pulse Blade + Holo"
        case "ion_flight": return "VTOL Flight"
        case "legion_wall": return "Particle Wall"
        case "field_repair": return "Field Repair"
        case "second_wind": return "Second Wind"
        case "emergency_thrusters": return "Emergency Thrusters"
        case "shield_gate": return "Shield Gate"
        case "afterburner": return "Afterburner"
        case "titanless": return "Titan Wingman"
        case "battery_raider": return "Battery Raider"
        case "cash": return "Cash Reserve"
    }
    return expect string( id )
}

string function FDRL_Description( var id )
{
    if(FDRL_IsRetiredAugment(id)) return "Removed augment; no effect."
    if(FDRL_IsGold(id)) return FDRL_GoldDescription(expect string(id))
    switch ( id )
    {

        case "multi_missiles": return "Tap for one rocket. Hold to lock on, release to fire up to 12."
        case "dash_reserve": return "Carry one extra dash charge."
        case "combat_strafe": return "Reduce movement penalties while aiming or firing by 70%."
        case "slipstream": return "After a dash, sprint 50% faster for 3 seconds."
        case "vector_thrusters": return "Dash 40% farther."
        case "titan_slide": return "Press Ctrl while sprinting or dashing to slide forward."
        case "clear_sight": return "Dashing clears smoke walls. See cloaked enemies within 40m."
        case "core_guard": return "Take 30% less damage during and just after your Core."
        case "core_conduit": return "Gain 50% more Core charge."
        case "core_aftershock": return "After your Core, blast nearby enemies and slow them for 2s."
        case "melee_repair": return "Titan melee hits restore 5% health, even while doomed."
        case "last_stand": return "Refill shields when first doomed. Take 30% less doomed damage."
        case "execution_cover": return "Enemy Titans you kill leave damaging Electric Smoke."
        case "blast_plating": return "Take 30% less explosion damage."
        case "reaper_salvage": return "Reaper kills restore 25% of your Titan's maximum shields."
        case "shield_recovery": return "After 10s without damage, regain 5% shields per second."
        case "weakpoint_specialist": return "Deal 25% more weak-point damage to Titans and Reapers."
        case "recharging_smoke": return "Electric Smoke hits harder and restores 10% shields per second."
        case "triple_jump": return "Gain one extra midair jump, resetting on landing."
        case "pilot_dash": return "Tap Shift to dash. Holds 2 charges; one returns every 7s."
        case "soft_landing": return "Gain 2.5x Pilot air acceleration and 25% more air speed."
        case "at_magazines": return "Double anti-Titan weapon magazine size."
        case "energy_siphon": return "Use Monarch's Energy Siphon as an additional ability."
        case "heat_shield": return "Use Scorch's Heat Shield as an additional ability."
        case "vortex_shield": return "Use Ion's Vortex Shield as an additional ability."
        case "tether_trap": return "Use Northstar's Tether Trap as an additional ability."
        case "phase_dash": return "Use Ronin's Phase Dash as an additional ability."
        case "backup_xo16": return "Add an extra XO-16."
        case "backup_leadwall": return "Add an extra Leadwall shotgun."
        case "arc_wave": return "Use Ronin's Arc Wave as an additional ability."
        case "fire_wall": return "Use Scorch's Fire Wall as an additional ability."
        case "laser_shot": return "Add Ion's Laser Shot. Hits give 25% Core charge."
        case "cluster_missile": return "Use Northstar's Cluster Missile as an additional ability."
        case "tripwire": return "Use Ion's Tripwire as an additional ability."
        case "shield_breaker": return "Deal 3x damage to barriers. Breaking one fires an Arc blast."
        case "battery_thief": return "Titan executions give you the effect of one battery."
        case "overdrive": return "Core damage rises over 10s, up to 50% more."
        case "extended_operation": return "Core kills add time: Titan 2.5s, Reaper 1.5s, others 0.5s."
        case "emergency_activation": return "Removed augment; no effect."
        case "encore": return "Repeat your Core once for free at half power."
        case "movement_demon": return "Use Stim and Grapple as additional abilities."
        case "cloak_phase": return "Use Cloak and Phase Shift as additional abilities."
        case "pulse_holo": return "Add Pulse Blade and Holo Pilot, and enter your Titan faster."
        case "ion_flight": return "Use Northstar's VTOL Flight as an additional ability."
        case "legion_wall": return "Use Tone's Particle Wall as an additional ability."
        case "field_repair": return "Removed augment; no effect."
        case "second_wind": return "Using your Core refills your Titan's shields."
        case "emergency_thrusters": return "Removed augment; no effect."
        case "shield_gate": return "When your shields break, take 80% less damage for 3 seconds."
        case "titanless": return "No Titan. Double Pilot health, stronger shots, extra charges."
        case "cash": return "Gain 100 coins."
        case "battery_raider": return "Steal batteries 2x faster, carry 2 more, deal 2x rodeo damage."
    }
    return ""
}

string function FDRL_Category( var id )
{
    if(FDRL_IsGold(id)) return "Titan"
    switch ( id )
    {

        case "multi_missiles": return "Firepower"
        case "dash_reserve":
        case "combat_strafe":
        case "slipstream":
        case "titan_slide":
        case "clear_sight":
        case "vector_thrusters": return "Mobility"
        case "core_guard":
        case "core_conduit":
        case "core_aftershock": return "Core"
        case "melee_repair":
        case "last_stand": return "Defense"
        case "execution_cover": return "Firepower"
        case "blast_plating":
        case "reaper_salvage":
        case "shield_recovery": return "Defense"
        case "weakpoint_specialist":
        case "recharging_smoke": return "Firepower"
        case "ordnance_scavenger":
        case "hit_and_run":
        case "triple_jump":
        case "pilot_dash":
        case "soft_landing":
        case "at_magazines": return "Pilot"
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
        case "shield_breaker": return "Firepower"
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
        case "titanless": return "Pilot"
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
    return (typeof id=="string" && ["titanless","battery_raider","ordnance_scavenger","hit_and_run","pilot_dash","triple_jump","soft_landing","at_magazines"].contains(expect string(id))) || FDRL_IsPilotCombo( id )
}
string function FDRL_KeyLabel( int slot )
{
    return "" + slot
}

bool function FDRL_IsBorrowedPower(var id)
{
    if(typeof id!="string") return false
    return ["multi_missiles","ion_flight","legion_wall","energy_siphon","heat_shield","tether_trap","phase_dash","arc_wave","fire_wall","laser_shot","cluster_missile"].contains(expect string(id))
}

int function FDRL_BorrowedPowerCount(var build)
{
    int count=0
    table collection=expect table(build)
    foreach(var id in expect array(collection.augments)) if(FDRL_IsBorrowedPower(id)) count++
    return count
}

bool function FDRL_IsRetiredAugment( var id )
{
    return typeof id=="string" && ["field_repair","emergency_thrusters","emergency_activation","tripwire","vortex_shield","salvage_drones","ordnance_scavenger","hit_and_run","afterburner"].contains(expect string(id))
}

string function FDRL_AugmentIcon(string id)
{
    switch(id)
    {
        case "gold_ronin": return "rui/titan_loadout/core/titan_core_sword"
        case "gold_legion": return "rui/titan_loadout/core/titan_core_smart"
        case "gold_ion": return "rui/titan_loadout/core/titan_core_laser"
        case "gold_northstar": return "rui/titan_loadout/core/titan_core_flight"
        case "gold_tone": return "rui/titan_loadout/core/titan_core_salvo"
        case "gold_scorch": return "rui/titan_loadout/core/titan_core_flame_wave"

        case "pilot_dash": return "rui/titan_loadout/tactical/titan_tactical_phase_dash"
        case "clear_sight": return "rui/pilot_loadout/tactical/pilot_tactical_pulse_blade"
        case "multi_missiles": return "rui/titan_loadout/ordnance/multilock_rockets"
        case "recharging_smoke": return "rui/titan_loadout/passive/monarch_core_maelstrom"
        case "shield_breaker": return "rui/menu/boosts/boost_icon_arc_trap"
        case "afterburner":
        case "ion_flight": return "rui/titan_loadout/tactical/titan_tactical_hover"
        case "legion_wall": return "rui/titan_loadout/defensive/titan_defensive_particle_wall"
        case "energy_siphon": return "rui/titan_loadout/defensive/titan_defensive_energy_siphon"
        case "heat_shield": return "rui/titan_loadout/defensive/titan_defensive_heat_shield"
        case "vortex_shield": return "rui/titan_loadout/defensive/titan_defensive_vortex"
        case "tether_trap": return "rui/titan_loadout/ordnance/tether"
        case "phase_dash": return "rui/titan_loadout/tactical/titan_tactical_phase_dash"
        case "arc_wave": return "rui/titan_loadout/ordnance/arc_wave"
        case "fire_wall": return "rui/titan_loadout/ordnance/flame_wall"
        case "laser_shot": return "rui/titan_loadout/ordnance/laser_shot"
        case "cluster_missile": return "rui/titan_loadout/ordnance/cluster_missile"
        case "tripwire": return "rui/titan_loadout/tactical/titan_tactical_laser_tripwire"
        case "stim": return "rui/pilot_loadout/tactical/pilot_tactical_stim"
        case "grapple": return "rui/pilot_loadout/tactical/pilot_tactical_grapple"
        case "cloak": return "rui/pilot_loadout/tactical/pilot_tactical_cloak"
        case "phase": return "rui/pilot_loadout/tactical/pilot_tactical_phase_shift"
        case "pulse_blade": return "rui/pilot_loadout/tactical/pilot_tactical_pulse_blade"
        case "holo": return "rui/pilot_loadout/tactical/pilot_tactical_holo_pilot"
    }
    return FDRL_CategoryIconPath(FDRL_Category(id))
}
