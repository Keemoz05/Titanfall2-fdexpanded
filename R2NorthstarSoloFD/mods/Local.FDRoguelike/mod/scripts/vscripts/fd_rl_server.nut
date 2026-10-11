untyped

global function FDRL_Init
global function FDRL_BeforeMatch
global function FDRL_PreWave
global function FDRL_StartWave
global function FDRL_WaveEnd
global function FDRL_CoreUsed
global function FDRL_Status
global function FDRL_TestModel
global function FDRL_TestAssets
global function FDRL_TestIO
global function FDRL_Defeat
global function FDRL_CoreRate
global function FDRL_Run
global function FDRL_Type
global function FDRL_TitanType
global function FDRL_DefenderType
global function FDRL_EnsureDefender
global function FDRL_NextRandom
global function FDRL_Apply
global function FDRL_Message
global function FDRL_IsCleanup
global function FDRL_HasAugment
global function FDRL_PilotHasAugment
global function FDRL_PilotBatteryCapacity
global function FDRL_PilotRodeoScale
global function FDRL_CategoryStep
global function FDRL_ApplyEntityStats

const int FDRL_SAVE_VERSION = 8
// Testing pause: retain live retry state, but never read or write local checkpoints.
const bool FDRL_LOCAL_CHECKPOINTS_ENABLED = false
const int FDRL_CASH_REWARD = 100
const array<string> FDRL_NATIVE_TYPES = [ "ion", "scorch", "northstar", "ronin", "tone", "legion", "vanguard" ]
const array<string> FDRL_TYPES = [ "ion", "scorch", "northstar", "ronin", "tone", "legion", "vanguard", "archon", "brute4" ]
const array<string> FDRL_STATS = [ "reload", "dash", "health", "shield", "ability", "dash_recharge" ]
const array<string> FDRL_POOL = [ "ion_flight", "legion_wall", "field_repair", "second_wind", "shield_gate", "afterburner", "emergency_thrusters", "titanless", "battery_raider", "last_stand", "execution_cover", "energy_siphon", "heat_shield", "vortex_shield", "tether_trap", "phase_dash", "backup_xo16", "backup_leadwall", "arc_wave", "fire_wall", "laser_shot", "cluster_missile", "tripwire", "salvage_drones", "battery_thief", "core_reserve", "overdrive", "extended_operation", "emergency_activation", "encore", "movement_demon", "cloak_phase", "pulse_holo" ]
const array<string> FDRL_RETIRED = [ "reinforced_hull", "shield_capacitor", "dash_drive", "quick_thrusters", "rapid_loader", "tactical_cycle", "core_dynamo", "emergency_reserve", "long_stride" ]
const array<string> FDRL_CURSES = [ "slow_reload", "slow_dash", "weak_shield" ]
const array<string> FDRL_LOADOUT_FIELDS = [ "name", "titanClass", "primaryMod", "special", "antirodeo", "passive1", "passive2", "passive3", "passive4", "passive5", "passive6", "skinIndex", "camoIndex", "decalIndex", "primarySkinIndex", "primaryCamoIndex", "titanExecution", "isPrime", "primeSkinIndex", "primeCamoIndex", "primeDecalIndex", "showArmBadge" ]

struct
{
    table stateByUID
    table<entity, string> uidByPlayer
    table<string, array<string> > offlineSlots
    int nextOfflineSlot = 0
    string teamDefender = ""
    table<entity, bool> attached
    table<entity, table> baselines
    table<entity, table> soulBaselines
    table<string, table> documents
    table<string, bool> loading
    table<string, bool> writing
    bool matchReady = false
    bool intermission = true
    bool resumeApplied = false
    bool cleanup = false
    table<entity, bool> retryTitanHealth
    float nextUIUpdate = 0.0
    bool verifyIO = false
    int uiSerial = 0
} file

void function FDRL_Init()
{
    if ( GAMETYPE != "fd" )
        return
    AddClientCommandCallback( "fd_rl", FDRL_Command )
    AddClientCommandCallback( "fd_shop", FDRL_ShopCommand )
    AddClientCommandCallback( "fd_rl_status", FDRL_StatusCommand )
    FDRL_AugmentInit()
    FDRL_LifelinesInit()
    FDRL_ExpansionInit()
    FDRL_CoreInit()
    AddCallback_OnClientConnected( FDRL_Connected )
    AddCallback_OnClientDisconnected( FDRL_Disconnected )
    AddCallback_OnRoundEndCleanup( FDRL_Cleanup )
    AddCallback_OnPlayerRespawned( FDRL_Respawned )
    AddCallback_GameStateEnter( eGameState.Playing, FDRL_Playing )
    thread FDRL_Manager()
    print( "[FDRL] v0.6.0 ready. Local checkpoints disabled for testing. cmd fd_shop; cmd fd_rl_status. Prices: testing=" + GetConVarInt( "fd_rl_test_prices" ) )
}

table function FDRL_NewRun()
{
    table builds
    foreach ( string type in FDRL_TYPES )
        builds[type] <- { augments = [], ranks = { reload = 0, dash = 0, health = 0, shield = 0, ability = 0, dash_recharge = 0 }, free = [], sale = "", saleBought = false, rerolls = 0, abilityKeys = {}, lastStandUsed = false, coreCharge = 0.0, encoreReady = false }
    return { completed = 0, nextWave = 0, prepared = -1, claimed = -1, seed = RandomIntRange( 1, 1000000 ),
        equipped = "ion", loadoutIndex = 0, loadout = {}, builds = builds, pilotRanks = { reload = 0, tactical = 0 }, pilotAugments = [],
        cash = 0, reserve = 0, retries = 3, curse = "", activeCurse = "", scheduled = -1,
        harvesterHealth = 0, harvesterShield = 0, unfinished = true, titanless = false,
        defender = "", customLoadout = {}, monarch = { count = 0, owned = [], scaling = 0 }, totalWaves = 0 }
}

table function FDRL_NewDocument( var uid )
{
    return { version = FDRL_SAVE_VERSION, uid = uid, map = GetMapName(), playlist = GetCurrentPlaylistName(),
        generation = 0, profile = { pdata = {}, bestWave = 0, wins = 0, unlocks = [] }, run = FDRL_NewRun() }
}

string function FDRL_UID( entity player )
{
    if ( player in file.uidByPlayer )
        return file.uidByPlayer[player]
    array<string> occupied
    foreach ( entity connected, string existing in file.uidByPlayer )
        if ( connected != player && IsValid( connected ) ) occupied.append( existing )
    string uid = FDRL_Identity( player.GetUID(), player.GetPlayerName(), occupied )
    // Do not silently merge two concurrent clients with the same nonzero UID.
    if ( occupied.contains( uid ) )
    {
        NSDisconnectPlayer( player, "Duplicate player identity on this FD run" )
        return "duplicate_" + player.GetEncodedEHandle()
    }
    file.uidByPlayer[player] <- uid
    return uid
}

string function FDRL_Identity( string raw, string name, array<string> occupied )
{
    // Real UIDs retain reconnect state. Offline players get separate name/slot identities.
    string uid = "solo"
    if ( raw != "" && raw != "0" )
    {
        uid = ""
        for ( int i = 0; i < raw.len(); i++ )
            if ( raw[i] >= 48 && raw[i] <= 57 )
                uid += raw.slice( i, i + 1 )
        if ( uid == "" )
            uid = "solo"
    }
    if ( uid == "solo" )
    {
        if ( !( name in file.offlineSlots ) ) file.offlineSlots[name] <- []
        string available = ""
        foreach ( string candidate in file.offlineSlots[name] )
        {
            if ( !occupied.contains( candidate ) ) { available = candidate; break }
        }
        if ( available == "" )
        {
            available = "solo_" + file.nextOfflineSlot++
            file.offlineSlots[name].append( available )
        }
        uid = available
    }
    return uid
}

string function FDRL_SavePath( var uid, bool previous = false )
{
    return "player_" + uid + ( previous ? ".previous.json" : ".json" )
}

void function FDRL_Connected( entity player )
{
    string uid = FDRL_UID( player )
    if ( uid in file.stateByUID || uid in file.loading )
        return
    file.loading[uid] <- true
    if ( !FDRL_LOCAL_CHECKPOINTS_ENABLED )
    {
        FDRL_Loaded( uid, FDRL_NewDocument( uid ) )
        return
    }
    NSLoadJSONFile( FDRL_SavePath( uid ), void function( table data ) : ( uid )
    {
        if ( FDRL_Validate( data, uid ) )
            FDRL_Loaded( uid, data )
        else
            FDRL_LoadPrevious( uid )
    }, void function() : ( uid ) { FDRL_LoadPrevious( uid ) } )
}

void function FDRL_LoadPrevious( string uid )
{
    if ( !FDRL_LOCAL_CHECKPOINTS_ENABLED )
    {
        FDRL_Loaded( uid, FDRL_NewDocument( uid ) )
        return
    }
    NSLoadJSONFile( FDRL_SavePath( uid, true ), void function( table data ) : ( uid )
    {
        if ( FDRL_Validate( data, uid ) )
        {
            print( "[FDRL] Recovered previous checkpoint for " + uid )
            FDRL_Loaded( uid, data )
        }
        else
            FDRL_Loaded( uid, FDRL_NewDocument( uid ) )
    }, void function() : ( uid ) { FDRL_Loaded( uid, FDRL_NewDocument( uid ) ) } )
}

bool function FDRL_Validate( var data, var uid )
{
    try
    {
        // Upgrade old checkpoints without discarding their paid ranks or builds.
        if ( data.version == 1 )
        {
            foreach ( string type in FDRL_NATIVE_TYPES )
            {
                data.run.builds[type].ranks.ability <- 0
                data.run.builds[type].ranks.dash_recharge <- 0
            }
            data.run.pilotRanks.tactical <- data.run.pilotRanks.health
            delete data.run.pilotRanks.health
            data.version = 2
            // Replace only obsolete, unclaimed all-cash offers from the tiny old pool.
            foreach ( string type in FDRL_NATIVE_TYPES )
            {
                local b = data.run.builds[type]
                if ( data.run.claimed != data.run.prepared && b.free.len() == 3 && b.free[0] == "cash" && b.free[1] == "cash" && b.free[2] == "cash" )
                {
                    local eligible = FDRL_Eligible( data.run, type )
                    b.free = []
                    while ( b.free.len() < 3 && eligible.len() )
                    {
                        int index = FDRL_NextRandom( data.run, eligible.len() )
                        b.free.append( eligible[index] )
                        eligible.remove( index )
                    }
                    while ( b.free.len() < 3 ) b.free.append( "cash" )
                }
            }
        }
        if ( data.version == 2 )
        {
            foreach ( string type in FDRL_NATIVE_TYPES ) data.run.builds[type].reserveWave <- -1
            data.version = 3
        }
        if ( data.version == 3 )
        {
            local defaults = FDRL_NewRun()
            foreach ( string type in [ "archon", "brute4" ] )
                if ( !( type in data.run.builds ) )
                {
                    data.run.builds[type] <- defaults.builds[type]
                    if ( data.run.prepared >= 0 ) FDRL_PrepareType( data.run, type )
                }
            // Schema 3's Ion field was a placeholder, never a rolled defender.
            data.run.defender = ""
            data.run.customLoadout <- {}
            data.version = 4
        }
        if ( data.version == 4 )
        {
            foreach ( string type in FDRL_TYPES )
            {
                local b = data.run.builds[type]
                // Validate the historical field before removing it; Reserve is retired.
                if ( "reserveWave" in b && ( typeof b.reserveWave != "int" || b.reserveWave < -1 || b.reserveWave > 20 ) ) return false
                if ( "reserveWave" in b ) delete b.reserveWave
                b.abilityKeys <- {}
                for ( int i = expect int( b.augments.len() ) - 1; i >= 0; i-- )
                    if ( FDRL_RETIRED.contains( expect string( b.augments[i] ) ) ) b.augments.remove( i )
                // Preserve valid card positions and all reward markers. Retired cards become cash,
                // without a new roll, free reward or seed change.
                for ( int i = 0; i < b.free.len(); i++ )
                    if ( FDRL_RETIRED.contains( expect string( b.free[i] ) ) ) b.free[i] = "cash"
                if ( FDRL_RETIRED.contains( expect string( b.sale ) ) ) b.sale = "cash"
                foreach ( id in b.augments ) FDRL_AssignAbilityKey( b, id )
            }
            data.version = 5
        }
        if ( data.version == 5 ) { data.run.pilotAugments <- []; data.version = 6 }
        if ( data.version == 6 )
        {
            foreach ( string type in FDRL_TYPES )
            {
                local b = data.run.builds[type]
                for ( int i = expect int( b.augments.len() ) - 1; i >= 0; i-- )
                    if ( FDRL_RETIRED.contains( expect string( b.augments[i] ) ) ) b.augments.remove( i )
                // Keep card positions, cash, seed and reward markers. Never grant another pick.
                for ( int i = 0; i < b.free.len(); i++ )
                    if ( FDRL_RETIRED.contains( expect string( b.free[i] ) ) ) b.free[i] = "cash"
                if ( FDRL_RETIRED.contains( expect string( b.sale ) ) ) b.sale = "cash"
                foreach ( string key in [ "reserveWave", "reserveUsed", "reserveLifetime" ] )
                    if ( key in b ) delete b[key]
            }
            data.version = 7
        }
        if ( data.version == 7 )
        {
            foreach ( string type in FDRL_TYPES )
            {
                data.run.builds[type].lastStandUsed <- false
                data.run.builds[type].coreCharge <- 0.0
                data.run.builds[type].encoreReady <- false
            }
            data.version = 8
        }
        if ( data.version != FDRL_SAVE_VERSION || data.uid != uid || typeof data.generation != "int" || data.generation < 0 )
            return false
        local r = data.run
        if ( typeof r.pilotAugments != "array" || r.pilotAugments.len() > 2 ) return false
        int comboCount = 0
        array pilotSeen
        foreach ( id in r.pilotAugments )
        {
            if ( !FDRL_IsPilotAugment( id ) || pilotSeen.contains( id ) ) return false
            pilotSeen.append( id )
            if ( FDRL_IsPilotCombo( id ) ) comboCount++
        }
        if ( comboCount > 1 ) return false
        if ( !FDRL_MonarchValid( r.monarch ) ) return false
        if ( typeof r.defender != "string" || !( r.defender == "" || FDRL_NATIVE_TYPES.contains( expect string( r.defender ) ) ) ) return false
        if ( !FDFW_ValidSnapshot( r.customLoadout ) ) return false
        if ( r.customLoadout.len() && FDFW_Type( r.customLoadout.titanName ) != r.equipped ) return false
        if ( typeof data.profile.pdata != "table" || typeof data.profile.unlocks != "array" || typeof r.builds != "table" || typeof r.loadout != "table" )
            return false
        foreach ( key, value in r.loadout )
            if ( !FDRL_LOADOUT_FIELDS.contains( expect string( key ) ) || !( typeof value == "string" || typeof value == "int" || typeof value == "bool" ) ) return false
        foreach ( string key in [ "completed", "nextWave", "prepared", "claimed", "seed", "cash", "reserve", "retries", "scheduled", "harvesterHealth", "harvesterShield", "loadoutIndex", "totalWaves" ] )
            if ( typeof r[key] != "int" )
                return false
        if ( r.completed < 0 || r.completed > 20 || r.nextWave < 0 || r.nextWave > 20 || r.prepared < -1 || r.prepared > 20 || r.claimed < -1 || r.claimed > r.prepared || r.seed < 0 || r.seed >= 1000003 || r.cash < 0 || r.cash > 100000000 || r.reserve < 0 || r.retries < 0 || r.retries > 3 || r.loadoutIndex < 0 || r.loadoutIndex > 6 )
            return false
        if ( typeof r.equipped != "string" || !FDRL_TYPES.contains( expect string( r.equipped ) ) || typeof r.unfinished != "bool" || typeof r.titanless != "bool" || !FDRL_ValidCurse( r.curse ) || !FDRL_ValidCurse( r.activeCurse ) )
            return false
        foreach ( string type in FDRL_TYPES )
        {
            local b = r.builds[type]
            if ( typeof b.lastStandUsed != "bool" || typeof b.encoreReady != "bool" || !( typeof b.coreCharge == "float" || typeof b.coreCharge == "int" ) || b.coreCharge < 0 || b.coreCharge > 5.0 ) return false
            if ( typeof b.augments != "array" || typeof b.free != "array" || b.free.len() > 3 || typeof b.saleBought != "bool" || typeof b.rerolls != "int" || b.rerolls < 0 || !FDRL_ValidAbilityKeys( b ) )
                return false
            array seen
            foreach ( id in b.augments )
            {
                if ( typeof id != "string" || FDRL_IsPilotAugment( id ) || !FDRL_POOL.contains( expect string( id ) ) || seen.contains( id ) )
                    return false
                seen.append( id )
            }
            foreach ( id in b.free )
                if ( typeof id != "string" || !( FDRL_POOL.contains( expect string( id ) ) || id == "cash" ) )
                    return false
            if ( typeof b.sale != "string" || !( b.sale == "" || b.sale == "cash" || FDRL_POOL.contains( expect string( b.sale ) ) ) )
                return false
            foreach ( string stat in FDRL_STATS )
                if ( typeof b.ranks[stat] != "int" || b.ranks[stat] < 0 || b.ranks[stat] > 10 )
                    return false
        }
        foreach ( string stat in [ "reload", "tactical" ] )
            if ( typeof r.pilotRanks[stat] != "int" || r.pilotRanks[stat] < 0 || r.pilotRanks[stat] > 10 )
                return false
        foreach ( key, value in data.profile.pdata )
            if ( typeof key != "string" || !( typeof value == "int" || typeof value == "float" || typeof value == "bool" || typeof value == "string" ) )
                return false
        return true
    }
    catch ( ex ) { print( "[FDRL] Invalid save: " + ex ); return false }
}

bool function FDRL_ValidCurse( var id )
{
    return typeof id == "string" && ( id == "" || FDRL_CURSES.contains( expect string( id ) ) )
}

void function FDRL_Loaded( string uid, table doc )
{
    if ( !FDRL_LOCAL_CHECKPOINTS_ENABLED ) doc = FDRL_NewDocument( uid )
    file.documents[uid] <- doc
    // Deep-copy durable data: in-memory purchases must never mutate the previous checkpoint.
    local live = DecodeJSON( EncodeJSON( doc ), true )
    if ( !live.run.unfinished || live.map != GetMapName() || live.playlist != GetCurrentPlaylistName() )
        live.run = FDRL_NewRun()
    file.stateByUID[uid] <- live
    delete file.loading[uid]
    print( "[FDRL] Loaded " + uid + " completed=" + live.run.completed + " generation=" + doc.generation )
    if ( file.verifyIO && uid == "verification" )
    {
        Assert( FDRL_Equal( doc, FDRL_IOFixture() ), "Restart/recovery must retain the complete coherent checkpoint" )
        print( "[FDRL-VERIFY] IO PASS restart/recovery cash, builds, per-type ranks, offers, pending reward and profile fields" )
        print( "[FDRL-VERIFY] FINISHED" )
    }
}

function FDRL_Document( entity player )
{
    string uid = FDRL_UID( player )
    if ( !( uid in file.stateByUID ) )
        return null
    return file.stateByUID[uid]
}

bool function FDRL_HasAugment( entity player, string id )
{
    local run = FDRL_Run( player )
    return run != null && !run.titanless && expect bool( run.builds[FDRL_Type( player )].augments.contains( id ) )
}

function FDRL_Run( entity player )
{
    local doc = FDRL_Document( player )
    return doc == null ? null : doc.run
}

void function FDRL_Disconnected( entity player )
{
    // Reconnect keeps live run state. A new server session starts fresh during testing.
    if ( player in file.attached ) delete file.attached[player]
    if ( player in file.uidByPlayer ) delete file.uidByPlayer[player]
    if ( player in file.retryTitanHealth ) delete file.retryTitanHealth[player]
}

void function FDRL_Playing()
{
    file.cleanup = false
}

void function FDRL_Respawned( entity player )
{
    if ( player in file.baselines ) delete file.baselines[player]
    if ( FDRL_Titanless( player ) && !player.IsTitan() )
    {
        FDRL_Apply( player )
        player.SetHealth( player.GetMaxHealth() )
    }
}

void function FDRL_Cleanup()
{
    file.cleanup = true
    file.retryTitanHealth.clear()
    file.baselines.clear()
    file.soulBaselines.clear()
}

bool function FDRL_IsCleanup()
{
    return file.cleanup
}

void function FDRL_Attach( entity player )
{
    if ( player in file.attached || FDRL_Document( player ) == null )
        return
    local doc = FDRL_Document( player )
    FDRL_RestoreProgression( player, doc.profile.pdata )
    local r = doc.run
    file.attached[player] <- true
}

void function FDRL_BeforeMatch()
{
    // Called before the FD loop reads its starting wave. Async load must finish first.
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
    {
        FDRL_Connected( player )
        float deadline = Time() + 15.0
        while ( FDRL_Document( player ) == null && Time() < deadline )
            WaitFrame()
        if ( FDRL_Document( player ) == null )
            throw "FDRL checkpoint load did not finish; refusing to overwrite an unknown save"
        FDRL_Attach( player )
        local r = FDRL_Run( player )
        FDRL_EnsureDefender( r )
        if ( FDRL_LOCAL_CHECKPOINTS_ENABLED && r.completed > 0 && !file.resumeApplied && r.nextWave < WaveSpawnEvents.len() )
        {
            FDFW_RestoreServer( player, r.customLoadout )
            if ( !r.customLoadout.len() )
                foreach ( string key, value in r.loadout )
                    player.SetPersistentVar( "titanLoadouts[" + r.loadoutIndex + "]." + key, value )
            player.SetPersistentVar( "activeTitanLoadoutIndex", r.loadoutIndex + 1 )
            SetActiveTitanLoadoutIndex( player, expect int( r.loadoutIndex ) )
            SetActiveTitanLoadout( player )
            SetMoneyForPlayer( player, expect int( r.cash ) )
            SetGlobalNetInt( "FD_currentWave", expect int( r.nextWave ) )
            SetGlobalNetInt( "FD_restartsRemaining", expect int( r.retries ) )
            UpdateTeamReserve( expect int( r.reserve ) )
            entity h = GetGlobalNetEnt( "FD_activeHarvester" )
            if ( IsValid( h ) )
            {
                h.SetHealth( minint( h.GetMaxHealth(), maxint( 1, expect int( r.harvesterHealth ) ) ) )
                h.SetShieldHealth( minint( h.GetShieldHealthMax(), maxint( 0, expect int( r.harvesterShield ) ) ) )
            }
            PlayerEarnMeter_SetEnabled( true )
            if ( !r.titanless ) GiveTitanToPlayer( player )
            player.SetPersistentVar( "spawnAsTitan", false )
            if ( IsAlive( player ) && !player.IsTitan() )
            {
                FDRL_Apply( player )
                player.SetHealth( player.GetMaxHealth() )
            }
            FDRL_SendPayload( player, { action = "framework", customLoadout = r.customLoadout } )
            file.resumeApplied = true
            FDRL_Message( player, "Resumed after wave " + r.completed + ( r.titanless ? ". Titanless." : ". Call your Titan normally." ) )
        }
    }
    file.cleanup = false
    file.matchReady = true
}

int function FDRL_NextRandom( var r, var count )
{
    r.seed = ( r.seed * 37 + 101 ) % 1000003
    return count > 0 ? expect int( r.seed % count ) : 0
}

string function FDRL_Type( entity player )
{
    if ( player.IsTitan() ) return FDRL_TitanType( player )
    return FDFW_Type( GetActiveTitanLoadout( player ).titanClass )
}

string function FDRL_TitanType( entity titan )
{
    entity soul = titan.GetTitanSoul()
    if ( IsValid( soul ) && soul.soul.titanLoadout.titanClass != "" )
        return FDFW_Type( soul.soul.titanLoadout.titanClass )
    return FDFW_Type( GetTitanCharacterName( titan ) )
}

string function FDRL_EnsureDefender( var r )
{
    if ( file.teamDefender == "" && r.defender != "" ) file.teamDefender = expect string( r.defender )
    if ( r.defender == "" )
    {
        if ( file.teamDefender == "" ) file.teamDefender = FDRL_NATIVE_TYPES[FDRL_NextRandom( r, FDRL_NATIVE_TYPES.len() )]
        r.defender = file.teamDefender
    }
    return expect string( r.defender )
}

string function FDRL_DefenderType()
{
    // The team waits for async checkpoint loading and match restoration.
    if ( !file.matchReady ) return ""
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
    {
        local r = FDRL_Run( player )
        if ( r != null ) return FDRL_EnsureDefender( r )
    }
    return ""
}

bool function FDRL_Compatible( var id, var type, var b )
{
    if ( b.augments.contains( id ) ) return false
    switch ( id )
    {
        case "ion_flight": return type != "northstar"
        case "legion_wall": return true
        case "field_repair": return expect bool( b.augments.contains( "legion_wall" ) )
        case "afterburner": return type != "northstar" && expect bool( b.augments.contains( "ion_flight" ) )
        case "shield_gate":
        case "titanless":
        case "emergency_thrusters":
        case "second_wind": return true
        case "backup_xo16": return type != "vanguard"
        case "backup_leadwall": return type != "ronin"
        case "last_stand":
        case "execution_cover":
        case "energy_siphon":
        case "heat_shield":
        case "vortex_shield":
        case "tether_trap":
        case "phase_dash":
        case "arc_wave":
        case "fire_wall":
        case "laser_shot":
        case "cluster_missile":
        case "tripwire":
        case "salvage_drones":
        case "battery_thief":
        case "core_reserve":
        case "overdrive":
        case "extended_operation":
        case "emergency_activation":
        case "encore":
            return true
        case "cash": return true
    }
    return false
}

bool function FDRL_PilotHasAugment( entity player, string id )
{
    if ( GAMETYPE != FD || !IsValid( player ) || !player.IsPlayer() ) return false
    local run = FDRL_Run( player )
    return run != null && expect bool( run.pilotAugments.contains( id ) )
}

int function FDRL_PilotBatteryCapacity( entity player, int baseline )
{
    return baseline + ( FDRL_PilotHasAugment( player, "battery_raider" ) ? 2 : 0 )
}

float function FDRL_PilotRodeoScale( entity player, entity titan )
{
    if ( !IsValid( titan ) || !titan.IsTitan() || !IsValid( player ) || player.GetTeam() == titan.GetTeam() || player.IsTitan() ) return 1.0
    return FDRL_PilotHasAugment( player, "battery_raider" ) ? 2.0 : 1.0
}

bool function FDRL_OfferEligible( var r, var type, var id )
{
    if ( FDRL_IsPilotAugment( id ) )
    {
        if ( r.pilotAugments.contains( id ) ) return false
        if ( FDRL_IsPilotCombo( id ) ) foreach ( owned in r.pilotAugments ) if ( FDRL_IsPilotCombo( owned ) ) return false
        return true
    }
    return !r.titanless && FDRL_Compatible( id, type, r.builds[type] )
}

array function FDRL_Eligible( var r, var type )
{
    array ids
    foreach ( string id in FDRL_POOL )
        if ( FDRL_OfferEligible( r, type, id ) ) ids.append( id )
    return ids
}

void function FDRL_Prepare( var r, int wave )
{
    if ( r.prepared == wave ) return
    r.prepared = wave
    r.nextWave = wave
    foreach ( string type in FDRL_TYPES )
        FDRL_PrepareType( r, type )
    if ( difficultyLevel != eFDDifficultyLevel.EASY && ( wave + 1 ) % 5 == 0 && wave < 20 && r.scheduled != wave )
    {
        r.curse = FDRL_RollCurse( r )
        r.scheduled = wave
    }
}

void function FDRL_PrepareType( var r, string type )
{
    local b = r.builds[type]
    local eligible = FDRL_Eligible( r, type )
    b.free = []
    while ( b.free.len() < 3 && eligible.len() )
    {
        int index = FDRL_NextRandom( r, eligible.len() )
        b.free.append( eligible[index] )
        eligible.remove( index )
    }
    while ( b.free.len() < 3 ) b.free.append( "cash" )
    local salePool = FDRL_Eligible( r, type )
    b.sale = salePool.len() ? salePool[FDRL_NextRandom( r, salePool.len() )] : "cash"
    b.saleBought = false
    b.rerolls = 0
}

string function FDRL_RollCurse( var r )
{
    array pool
    foreach ( string id in FDRL_CURSES ) if ( id != r.curse ) pool.append( id )
    return expect string( pool[FDRL_NextRandom( r, pool.len() )] )
}

void function FDRL_PreWave( int wave, bool retry )
{
    file.intermission = true
    file.cleanup = false
    file.retryTitanHealth.clear()
    OpenBoostStores()
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
    {
        local r = FDRL_Run( player )
        if ( r == null ) continue
        if ( retry && !r.titanless ) file.retryTitanHealth[player] <- true
        FDRL_Prepare( r, wave )
        // Save the selected next drop even if a living Titan still uses the old build.
        r.equipped = FDFW_Type( GetActiveTitanLoadout( player ).titanClass )
        FDRL_PushUI( player, r.claimed != wave ? "reward" : "update" )
    }
    // Choice gates the new wave, including wave 1. Timer/readiness cannot bypass it.
    while ( GetGameState() == eGameState.Playing )
    {
        bool pending = false
        foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
        {
            local r = FDRL_Run( player )
            if ( r == null || r.claimed != wave ) pending = true
        }
        if ( !pending ) break
        wait 0.1
    }
}

void function FDRL_StartWave( int wave )
{
    file.intermission = false
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
    {
        local r = FDRL_Run( player )
        if ( r == null ) continue
        r.activeCurse = difficultyLevel == eFDDifficultyLevel.EASY ? "" : r.curse
        FDRL_Apply( player )
        FDRL_PushUI( player, "update" )
    }
}

void function FDRL_WaveEnd( int wave, bool won )
{
    file.intermission = true
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
    {
        local doc = FDRL_Document( player )
        if ( doc == null ) continue
        local r = doc.run
        r.completed = wave + 1
        r.nextWave = wave + 1
        r.totalWaves = WaveSpawnEvents.len()
        r.unfinished = !won
        r.cash = GetPlayerMoney( player )
        r.reserve = GetTeamReserve()
        r.retries = FD_GetNumRestartsLeft()
        // Save the selected next drop, even while the previous Titan is still alive.
        r.equipped = FDFW_Type( GetActiveTitanLoadout( player ).titanClass )
        if ( !won ) FDRL_Prepare( r, wave + 1 )
        // Live wave/reward state is needed for retries; checkpoint snapshots are paused.
        if ( !FDRL_LOCAL_CHECKPOINTS_ENABLED ) continue
        r.customLoadout = FDFW_CaptureServer( player )
        r.loadoutIndex = minint( 6, maxint( 0, GetActiveTitanLoadoutIndex( player ) ) )
        r.loadout = {}
        foreach ( string key in FDRL_LOADOUT_FIELDS )
            r.loadout[key] <- player.GetPersistentVar( "activeTitanLoadout." + key )
        entity h = GetGlobalNetEnt( "FD_activeHarvester" )
        if ( IsValid( h ) ) { r.harvesterHealth = h.GetHealth(); r.harvesterShield = h.GetShieldHealth() }
        doc.profile.bestWave = maxint( expect int( doc.profile.bestWave ), expect int( r.completed ) )
        if ( won ) doc.profile.wins++
        doc.profile.pdata = FDRL_CaptureProgression( player )
        doc.map = GetMapName()
        doc.playlist = GetCurrentPlaylistName()
        doc.generation++
        thread FDRL_WriteCheckpoint( player, DecodeJSON( EncodeJSON( doc ), true ) )
    }
}

void function FDRL_Defeat()
{
    if ( !FDRL_LOCAL_CHECKPOINTS_ENABLED ) return
    // Finish the run without committing purchases from an uncleared wave.
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
    {
        string uid = FDRL_UID( player )
        if ( !( uid in file.documents ) ) continue
        table snapshot = DecodeJSON( EncodeJSON( file.documents[uid] ), true )
        snapshot.run.unfinished = false
        snapshot.profile.pdata = FDRL_CaptureProgression( player )
        snapshot.generation++
        thread FDRL_WriteCheckpoint( player, snapshot )
    }
}

int function FDRL_CategoryStep( var b, string category )
{
    int count = 0
    foreach ( id in b.augments ) if ( FDRL_Category( id ) == category ) count++
    return count >= 4 ? 4 : ( count >= 2 ? 2 : 0 )
}

float function FDRL_CategoryBonus( int step )
{
    return step >= 4 ? 0.10 : ( step >= 2 ? 0.05 : 0.0 )
}

float function FDRL_CoreRate( entity player )
{
    if ( FDRL_Titanless( player ) ) return 0.0
    if ( GAMETYPE != "fd" || !player.IsTitan() || FDRL_Run( player ) == null ) return 1.0
    local b = FDRL_Run( player ).builds[FDRL_Type( player )]
    return 1.0 + FDRL_CategoryBonus( FDRL_CategoryStep( b, "Core" ) )
}

void function FDRL_WriteCheckpoint( entity player, table snapshot )
{
    if ( !FDRL_LOCAL_CHECKPOINTS_ENABLED ) return
    string uid = expect string( snapshot.uid )
    if ( uid in file.writing && file.writing[uid] )
    {
        print( "[FDRL] Writer busy; checkpoint queued" )
        while ( file.writing[uid] ) wait 0.1
    }
    file.writing[uid] <- true
    OnThreadEnd( void function() : ( uid ) { file.writing[uid] = false } )
    local previous = file.documents[uid]
    if ( previous.generation > 0 ) NSSaveJSONFile( FDRL_SavePath( uid, true ), previous )
    NSSaveJSONFile( FDRL_SavePath( uid ), snapshot )
    table result = { verified = false, returned = false }
    float deadline = Time() + 12.0
    while ( !result.verified && Time() < deadline )
    {
        wait 0.5
        result.returned = false
        NSLoadJSONFile( FDRL_SavePath( uid ), void function( table data ) : ( uid, snapshot, result )
        {
            result.verified = FDRL_Validate( data, uid ) && data.generation == snapshot.generation && FDRL_Equal( data, snapshot )
            result.returned = true
        }, void function() : ( result ) { result.returned = true } )
        while ( !result.returned && Time() < deadline ) WaitFrame()
    }
    if ( result.verified )
    {
        file.documents[uid] = snapshot
        print( "[FDRL] CHECKPOINT VERIFIED generation=" + snapshot.generation + " completed=" + snapshot.run.completed )
        if ( IsValidPlayer( player ) ) FDRL_Message( player, "Wave-end checkpoint saved." )
    }
    else
    {
        print( "[FDRL] CHECKPOINT NOT VERIFIED; previous file retained" )
        if ( IsValidPlayer( player ) ) FDRL_Message( player, "Checkpoint write not verified. Check server log." )
    }
}

void function FDRL_Message( entity player, var message )
{
    print( "[FDRL] " + message )
    if ( IsValidPlayer( player ) ) SendHudMessage( player, message, -1, 0.25, 110, 225, 255, 255, 0.1, 4.0, 0.2 )
}

bool function FDRL_CanBuy( entity player )
{
    return file.matchReady && IsValidPlayer( player ) && player.GetTeam() == TEAM_MILITIA && IsAlive( player ) && !player.IsTitan() && !player.IsPhaseShifted() && !player.ContextAction_IsActive() && GetGameState() == eGameState.Playing && FDRL_Run( player ) != null
}

int function FDRL_UpgradePrice()
{
    return GetConVarInt( "fd_rl_test_prices" ) == 1 ? 1 : 400
}

bool function FDRL_Pay( entity player, int cost )
{
    if ( cost < 1 || GetPlayerMoney( player ) < cost ) { FDRL_Message( player, "Not enough coins." ); return false }
    AddMoneyToPlayer( player, -cost )
    return true
}

bool function FDRL_Grant( entity player, var id, var type )
{
    local r = FDRL_Run( player )
    if ( id == "cash" ) { AddMoneyToPlayer( player, FDRL_CASH_REWARD ); return true }
    local b = r.builds[type]
    if ( !FDRL_OfferEligible( r, type, id ) ) return false
    if ( FDRL_IsPilotAugment( id ) )
    {
        if ( !FDRL_GrantPilotAugment( r, id ) ) return false
        FDRL_Apply( player )
        return true
    }
    b.augments.append( id )
    FDRL_AssignAbilityKey( b, id )
    if ( id == "titanless" ) r.titanless = true
    FDRL_Apply( player )
    return true
}

bool function FDRL_GrantPilotAugment( var run, var id )
{
    if ( !FDRL_IsPilotAugment( id ) || !FDRL_OfferEligible( run, run.equipped, id ) ) return false
    run.pilotAugments.append( id )
    // Replace now-ineligible shared cards in place; retain all other rolls.
    foreach ( string chassis in FDRL_TYPES )
    {
        local offers = run.builds[chassis]
        for ( int i = 0; i < offers.free.len(); i++ )
            if ( FDRL_IsPilotAugment( offers.free[i] ) && !FDRL_OfferEligible( run, chassis, offers.free[i] ) ) offers.free[i] = "cash"
        if ( FDRL_IsPilotAugment( offers.sale ) && !FDRL_OfferEligible( run, chassis, offers.sale ) ) offers.sale = "cash"
    }
    return true
}

bool function FDRL_PendingChoice( var run )
{
    return run.prepared >= 0 && run.claimed != run.prepared
}

void function FDRL_Acquired( entity player, var id, string action )
{
    // Close the picker/shop first. Native FD item RUI animates the granted name
    // and category icon over play; Northstar queues consecutive acquisitions.
    FDRL_PushUI( player, action )
    string category = FDRL_Category( id )
    NSSendAnnouncementMessageToPlayer( player, FDRL_Name( id ), "", FDRL_CategoryColor( category ), 100,
        ANNOUNCEMENT_STYLE_FD_ITEM, FDRL_CategoryIconPath( category ) )
}

bool function FDRL_Command( entity player, array<string> args )
{
    try { return FDRL_HandleCommand( player, args ) }
    catch ( ex ) { print( "[FDRL] Rejected malformed command: " + ex ); return true }
}

bool function FDRL_HandleCommand( entity player, array<string> args )
{
    if ( !IsValidPlayer( player ) || player.GetTeam() != TEAM_MILITIA || FDRL_Run( player ) == null ) return true
    local r = FDRL_Run( player )
    string type = FDRL_Type( player )
    local b = r.builds[type]
    if ( FDRL_PendingChoice( r ) && ( !args.len() || args[0] != "choose" ) )
    { FDRL_PushUI( player, "reward" ); return true }
    if ( !args.len() || args[0] == "open" ) { FDRL_PushUI( player, "shop" ); return true }
    if ( args[0] == "reward" )
    {
        if ( r.prepared < 0 ) FDRL_Message( player, "The first free offer is being prepared." )
        else FDRL_PushUI( player, "reward" )
        return true
    }
    if ( args[0] == "choose" && args.len() == 4 && file.intermission && GetGameState() == eGameState.Playing )
    {
        int wave = args[1].tointeger()
        int index = args[2].tointeger()
        string chosen = index >= 0 && index < b.free.len() ? expect string( b.free[index] ) : ""
        if ( args[3] == type && wave == r.prepared && r.claimed != wave && index >= 0 && index < b.free.len() && FDRL_Grant( player, chosen, type ) )
        {
            r.claimed = wave
            FDRL_Acquired( player, chosen, "chosen" )
        }
        else FDRL_PushUI( player, "reward" )
        return true
    }
    if ( !FDRL_CanBuy( player ) ) { FDRL_Message( player, "Buying requires a living pilot." ); return true }
    if ( args[0] == "upgrade" && args.len() == 4 && args[3] == type )
    {
        bool pilot = args[1] == "pilot"
        string stat = args[2]
        local ranks = pilot ? r.pilotRanks : b.ranks
        if ( ( pilot || ( args[1] == "titan" && !r.titanless ) ) && stat in ranks && ranks[stat] < 10 && FDRL_Pay( player, FDRL_UpgradePrice() ) )
        { ranks[stat]++; FDRL_Apply( player ); FDRL_Message( player, args[1] + " " + stat + " rank " + ranks[stat] + "/10" ) }
    }
    else if ( args[0] == "buy" && args.len() == 3 && args[1].tointeger() == r.prepared && args[2] == type && !b.saleBought )
    {
        string purchased = expect string( b.sale )
        if ( purchased != "cash" && FDRL_OfferEligible( r, type, purchased ) && FDRL_Pay( player, maxint( 1, GetConVarInt( "fd_rl_augment_price" ) ) ) )
        {
            if ( FDRL_Grant( player, purchased, type ) )
            { b.saleBought = true; FDRL_Acquired( player, purchased, "acquired" ); return true }
        }
    }
    else if ( args[0] == "reroll" && args.len() == 3 && args[1].tointeger() == r.prepared && args[2] == type && FDRL_Eligible( r, type ).len() && FDRL_Pay( player, 1 ) )
    {
        local pool = FDRL_Eligible( r, type )
        b.sale = pool[FDRL_NextRandom( r, pool.len() )]
        b.saleBought = false
        b.rerolls++
    }
    else if ( args[0] == "curse" && file.intermission && difficultyLevel != eFDDifficultyLevel.EASY && r.curse != "" && FDRL_Pay( player, 200 ) )
    { r.curse = FDRL_RollCurse( r ); FDRL_Message( player, "Curse changed. Effect starts with next wave." ) }
    FDRL_PushUI( player, "update" )
    return true
}

bool function FDRL_ShopCommand( entity player, array<string> args )
{
    if ( FDRL_Run( player ) != null && player.GetTeam() == TEAM_MILITIA ) FDRL_PushUI( player, "shop" )
    return true
}

bool function FDRL_StatusCommand( entity player, array<string> args )
{
    FDRL_Status( player )
    return true
}

void function FDRL_Status( entity player )
{
    local r = FDRL_Run( player )
    if ( r == null ) return
    string type = FDRL_Type( player )
    print( "[FDRL] STATE " + EncodeJSON( r ) )
    FDRL_Message( player, type + " | completed " + r.completed + " | reward wave " + ( r.claimed + 1 ) + " | coins " + GetPlayerMoney( player ) + " | curse " + r.curse )
}

void function FDRL_PushUI( entity player, var action )
{
    if ( !IsValidPlayer( player ) ) return
    local r = FDRL_Run( player )
    if ( r == null ) return
    string type = FDRL_Type( player )
    r.equipped = type
    local b = r.builds[type]
    table counts = { Defense = 0, Mobility = 0, ["Firepower"] = 0, Core = 0 }
    foreach ( id in b.augments ) counts[FDRL_Category( id )]++
    bool mustChoose = file.intermission && GetGameState() == eGameState.Playing && FDRL_PendingChoice( r )
    if ( mustChoose && action == "shop" ) action = "reward"
    if ( !FDRL_PendingChoice( r ) && action == "reward" ) action = "update"
    table payload = { action = action, wave = r.prepared, total = WaveSpawnEvents.len(), type = type, cash = GetPlayerMoney( player ),
        augments = b.augments, pilotAugments = r.pilotAugments, abilityKeys = b.abilityKeys,
        coreMinimum = b.encoreReady ? 0.0 : b.augments.contains( "emergency_activation" ) && [ "ion", "northstar", "ronin", "legion", "brute4" ].contains( type ) ? 0.5 : 1.0,
        offers = b.free, claimed = r.claimed == r.prepared, mustChoose = mustChoose, ranks = b.ranks, pilotRanks = r.pilotRanks, counts = counts,
        sale = b.sale, saleBought = b.saleBought || b.sale == "cash" || !FDRL_OfferEligible( r, type, b.sale ), canReroll = FDRL_Eligible( r, type ).len() > 0, titanless = r.titanless,
        curse = r.curse, activeCurse = r.activeCurse, canCurse = file.intermission && r.curse != "" && difficultyLevel != eFDDifficultyLevel.EASY,
        upgradePrice = FDRL_UpgradePrice(), augmentPrice = maxint( 1, GetConVarInt( "fd_rl_augment_price" ) ), canBuy = FDRL_CanBuy( player ) }
    if ( r.titanless ) { payload.augments = [ "titanless" ]; payload.abilityKeys = {} }
    // Native remote calls use fixed scalar arguments. Use Northstar's existing
    // string-command bridge for JSON, with short hex chunks that survive token splitting.
    FDRL_SendPayload( player, payload )
}

void function FDRL_SendPayload( entity player, table payload )
{
    string encoded = FDRL_HexEncode( EncodeJSON( payload ) )
    int chunks = int( ceil( float( encoded.len() ) / 400.0 ) )
    file.uiSerial++
    for ( int i = 0; i < chunks; i++ )
        ServerToClientStringCommand( player, "fd_rl_state " + file.uiSerial + " " + i + " " + chunks + " " + encoded.slice( i * 400, minint( encoded.len(), ( i + 1 ) * 400 ) ) )
}

void function FDRL_CoreUsed( entity titan )
{
    if ( !IsValidPlayer( titan ) || !titan.IsTitan() || FDRL_Run( titan ) == null ) return
    local b = FDRL_Run( titan ).builds[FDRL_Type( titan )]
    if ( !b.augments.contains( "second_wind" ) ) return
    entity soul = titan.GetTitanSoul()
    if ( !IsValid( soul ) ) return
    FDRL_SecondWindRepair( soul )
}

void function FDRL_SecondWindRepair( entity soul )
{
    // Native successful-use callback is the event; charge reaching 100% does not grant repair.
    if ( "fdrlCoreSerial" in soul.s )
    {
        if ( "fdrlLastRepairSerial" in soul.s && soul.s.fdrlLastRepairSerial == soul.s.fdrlCoreSerial ) return
        soul.s.fdrlLastRepairSerial <- soul.s.fdrlCoreSerial
    }
    else if ( "fdrlLastRepair" in soul.s && Time() - soul.s.fdrlLastRepair < 1.0 ) return
    soul.s.fdrlLastRepair <- Time()
    soul.SetShieldHealth( soul.GetShieldHealthMax() )
}

void function FDRL_Manager()
{
    while ( true )
    {
        if ( !file.cleanup && file.matchReady )
            foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
            {
                if ( FDRL_Document( player ) == null ) continue
                FDRL_Attach( player )
                if ( IsAlive( player ) ) FDRL_Apply( player )
                if ( Time() >= file.nextUIUpdate ) FDRL_PushUI( player, "update" )
            }
        if ( Time() >= file.nextUIUpdate ) file.nextUIUpdate = Time() + 2.0
        foreach ( entity ent, baseline in clone file.baselines )
            if ( !IsValid( ent ) ) delete file.baselines[ent]
        foreach ( entity soul, baseline in clone file.soulBaselines )
            if ( !IsValid( soul ) ) delete file.soulBaselines[soul]
        wait 0.5
    }
}

void function FDRL_Apply( entity player )
{
    local r = FDRL_Run( player )
    if ( r == null || !IsAlive( player ) ) return
    FDRL_TitanlessApply( player )
    if ( r.titanless && player.IsTitan() ) return
    string type = FDRL_Type( player )
    local b = r.builds[type]
    FDPowers_SetBuild( player, !r.titanless && expect bool( b.augments.contains( "legion_wall" ) ), !r.titanless && expect bool( b.augments.contains( "field_repair" ) ), !r.titanless && expect bool( b.augments.contains( "ion_flight" ) ) )
    if ( player.IsTitan() )
    {
        FDRL_MonarchRestore( player, r )
        FDRL_LifelinesAttach( player, r )
        FDRL_ExpansionApply( player, r )
        FDRL_CoreAttach( player )
    }
    else FDRL_PilotApply( player, r )
    FDRL_ApplyEntityStats( player, player.IsTitan() ? b.ranks : r.pilotRanks, r.activeCurse, player.IsTitan() ? b : null )
    if ( player.IsTitan() ) FDRL_RefillRetryTitan( player, player )
    entity pet = player.GetPetTitan()
    if ( !r.titanless && !player.IsTitan() && IsValid( pet ) && IsAlive( pet ) )
    {
        string petType = FDRL_TitanType( pet )
        if ( petType in r.builds )
        {
            FDRL_MonarchRestore( pet, r )
            FDRL_LifelinesAttach( pet, r )
            FDRL_ExpansionApply( pet, r )
            FDRL_CoreAttach( pet )
            FDRL_ApplyEntityStats( pet, r.builds[petType].ranks, r.activeCurse, r.builds[petType] )
            FDRL_RefillRetryTitan( player, pet )
        }
    }
}

void function FDRL_RefillRetryTitan( entity player, entity titan )
{
    if ( file.cleanup || !( player in file.retryTitanHealth ) || !IsAlive( titan ) || !titan.IsTitan() ) return
    // Wait for the drop/embark action and restored stat capacity before consuming the refill.
    if ( titan.ContextAction_IsActive() || !( titan in file.baselines ) || file.baselines[titan].signature == "" ) return
    entity soul = titan.GetTitanSoul()
    if ( !IsValid( soul ) ) return
    titan.SetHealth( titan.GetMaxHealth() )
    soul.SetShieldHealth( soul.GetShieldHealthMax() )
    delete file.retryTitanHealth[player]
}

bool function FDRL_Owns( var build, string id )
{
    return build != null && expect bool( build.augments.contains( id ) )
}

void function FDRL_RankMods( array<string> mods, string prefix, int rank )
{
    if ( rank == 7 ) { mods.append( prefix + "1" ); mods.append( prefix + "5" ) }
    else if ( rank == 9 ) { mods.append( prefix + "2" ); mods.append( prefix + "5" ) }
    else if ( rank > 0 ) mods.append( prefix + rank )
}

void function FDRL_ApplyEntityStats( entity ent, var ranks, var curse, var build = null )
{
    bool titan = ent.IsTitan()
    bool player = ent.IsPlayer()
    bool titanless = player && !titan && FDRL_Titanless( ent )
    entity monarchSoul = ent.GetTitanSoul()
    int monarch = titan && IsValid( monarchSoul ) && "fdrlMonarchScaling" in monarchSoul.s ? expect int( monarchSoul.s.fdrlMonarchScaling ) : 0
    int defense = build == null ? 0 : FDRL_CategoryStep( build, "Defense" )
    int mobility = build == null ? 0 : FDRL_CategoryStep( build, "Mobility" )
    int arsenal = build == null ? 0 : FDRL_CategoryStep( build, "Firepower" )
    // Settings/weapon mods preserve native kits and Aegis; one generated rank mod replaces the old one.
    array<string> settingsMods
    if ( player ) settingsMods = UntypedArrayToStringArray( ent.GetPlayerSettingsMods() )
    string settings = player ? ent.GetPlayerSettings() : GetNPCTitanSettingFile( ent )
    array<string> cleanSettings
    foreach ( string mod in settingsMods ) if ( mod.find( "fdrl_" ) != 0 ) cleanSettings.append( mod )
    string signature = settings + "|" + EncodeJSON( ranks ) + "|" + ( build == null ? "" : EncodeJSON( { items = build.augments } ) ) + "|" + curse + "|" + defense + "|" + mobility + "|" + arsenal + "|" + monarch + "|" + titanless + "|" + EncodeJSON( { items = cleanSettings } )
    entity entitySoul = ent.GetTitanSoul()
    bool superior = cleanSettings.contains( "core_health_upgrade" ) || ( IsValid( entitySoul ) && "fdrlSuperiorNPC" in entitySoul.s )
    if ( titan && IsValid( entitySoul ) && !( entitySoul in file.soulBaselines ) )
        file.soulBaselines[entitySoul] <- { health = ent.GetMaxHealth(), shield = entitySoul.GetShieldHealthMax(), superior = superior }
    if ( titan && entitySoul in file.soulBaselines && superior && !file.soulBaselines[entitySoul].superior )
    {
        file.soulBaselines[entitySoul].health += VANGUARD_CORE8_HEALTH_AMOUNT
        file.soulBaselines[entitySoul].superior = true
        if ( ent in file.baselines ) file.baselines[ent].health = file.soulBaselines[entitySoul].health
    }
    if ( !( ent in file.baselines ) || file.baselines[ent].settings != settings || file.baselines[ent].soul != entitySoul )
    {
        // Health/shield baselines follow the soul through NPC/player transfer.
        // Capturing the already-upgraded transferred entity would multiply twice.
        table original = { health = ent.GetMaxHealth(), shield = 0 }
        if ( titan && entitySoul in file.soulBaselines ) original = file.soulBaselines[entitySoul]
        file.baselines[ent] <- { settings = settings, soul = entitySoul, health = original.health, signature = "", shield = original.shield }
    }
    local baseline = file.baselines[ent]
    // Native recharge scale avoids exhausting player-settings ClassMods.
    // Sword/Shift cores own their recharge overrides while active.
    if ( player && titan && !TitanCoreInUse( ent ) )
        ent.SetPowerRegenRateScale( 1.0 + 0.2 * ranks.dash_recharge )
    if ( baseline.signature != signature && !ent.ContextAction_IsActive() )
    {
        // SetPlayerSettingsWithMods can refill an entity. Snapshot first, including
        // native Monarch/Aegis health already granted before this custom update.
        int health = ent.GetHealth()
        int shield = titan && IsValid( entitySoul ) ? entitySoul.GetShieldHealth() : 0
        if ( player && titan ) FDRL_RankMods( cleanSettings, "fdrl_dash_", expect int( ranks.dash ) )
        if ( player && titan && curse == "slow_dash" ) cleanSettings.append( "fdrl_curse_dash" )
        if ( player && titan && mobility > 0 ) cleanSettings.append( "fdrl_category_mobility_" + mobility )
        if ( player && monarch > 0 ) cleanSettings.append( "fdrl_monarch_" + monarch )
        if ( player && EncodeJSON( { items = settingsMods } ) != EncodeJSON( { items = cleanSettings } ) ) ent.SetPlayerSettingsWithMods( settings, cleanSettings )
        int maxHealth = int( baseline.health * ( 1.0 + ( titan ? 0.2 * ranks.health : 0.0 ) + 0.1 * monarch ) * ( titanless ? 2.0 : 1.0 ) )
        ent.SetMaxHealth( maxHealth )
        ent.SetHealth( minint( health, maxHealth ) )
        if ( titan && IsValid( ent.GetTitanSoul() ) )
        {
            entity soul = ent.GetTitanSoul()
            int maxShield = int( baseline.shield * ( 1.0 + 0.2 * ranks.shield + FDRL_CategoryBonus( defense ) + 0.1 * monarch ) * ( curse == "weak_shield" ? 0.8 : 1.0 ) )
            soul.SetShieldHealthMax( maxShield )
            soul.SetShieldHealth( minint( shield, maxShield ) )
        }
        baseline.signature = signature
    }
    // Titan ordnance, tactical and defensive slots; pilot tactical only.
    array<int> slots = [ OFFHAND_LEFT ]
    if ( titan ) slots = [ OFFHAND_SPECIAL, OFFHAND_ORDNANCE, OFFHAND_ANTIRODEO ]
    int cooldownRank = titan ? expect int( ranks.ability ) : expect int( ranks.tactical )
    foreach ( int slot in slots )
    {
        entity offhand = ent.GetOffhandWeapon( slot )
        if ( !IsValid( offhand ) ) continue
        array<string> oldMods = offhand.GetMods()
        array<string> mods
        foreach ( string mod in oldMods ) if ( mod.find( "fdrl_cd_" ) != 0 && mod != "fdrl_titanless_tactical" ) mods.append( mod )
        // Rank 10 is 50% less Titan cooldown; a shared augment cannot exceed it.
        int rank = cooldownRank
        if ( rank > 0 ) mods.append( ( titan ? "fdrl_cd_titan_" : "fdrl_cd_pilot_" ) + rank )
        if ( titanless ) mods.append( "fdrl_titanless_tactical" )
        if ( EncodeJSON( { items = oldMods } ) != EncodeJSON( { items = mods } ) ) offhand.SetMods( mods )
    }
    foreach ( entity weapon in ent.GetMainWeapons() )
    {
        if ( "fdrlCarrier" in weapon.s || weapon.GetWeaponClassName() == "mp_titanweapon_barrage_core_launcher" ) continue
        array<string> oldMods = weapon.GetMods()
        array<string> mods
        foreach ( string mod in oldMods ) if ( mod.find( "fdrl_" ) != 0 ) mods.append( mod )
        if ( ranks.reload == 7 ) { mods.append( "fdrl_reload_1" ); mods.append( "fdrl_reload_5" ) }
        else if ( ranks.reload == 9 ) { mods.append( "fdrl_reload_2" ); mods.append( "fdrl_reload_5" ) }
        else if ( ranks.reload > 0 ) mods.append( "fdrl_reload_" + ranks.reload )
        if ( curse == "slow_reload" ) mods.append( "fdrl_curse_reload" )
        if ( arsenal > 0 ) mods.append( "fdrl_category_reload_" + arsenal )
        if ( monarch > 0 ) mods.append( "fdrl_monarch_reload_" + monarch )
        if ( titanless ) mods.append( "fdrl_titanless_reload" )
        if ( EncodeJSON( { items = oldMods } ) != EncodeJSON( { items = mods } ) ) weapon.SetMods( mods )
    }
}

void function FDRL_TestAssets()
{
    array<entity> points = GetEntArrayByClass_Expensive( "info_spawnpoint_titan" )
    if ( !points.len() ) points = GetEntArrayByClass_Expensive( "info_spawnpoint_titan_start" )
    Assert( points.len() > 0, "Fixture spawn point" )
    entity titan = FDTitanTeam_CreateNPC( "titan_ogre_minigun", points[0].GetOrigin(), points[0].GetAngles(), "Milestone fixture" )
    entity weapon = titan.GetMainWeapons()[0]
    float reload = weapon.GetWeaponSettingFloat( eWeaponVar.reload_time )
    int health = titan.GetMaxHealth()
    int shield = titan.GetTitanSoul().GetShieldHealthMax()
    table ranks = { reload = 1, dash = 1, health = 1, shield = 1, ability = 0, dash_recharge = 0 }
    FDRL_ApplyEntityStats( titan, ranks, "" )
    Assert( fabs( weapon.GetWeaponSettingFloat( eWeaponVar.reload_time ) - reload / 1.2 ) < 0.01, "Rank one reload" )
    Assert( titan.GetMaxHealth() == int( health * 1.2 ), "Health rank" )
    Assert( titan.GetTitanSoul().GetShieldHealthMax() == int( shield * 1.2 ), "Shield rank" )
    FDRL_ApplyEntityStats( titan, ranks, "" )
    Assert( titan.GetMaxHealth() == int( health * 1.2 ), "Repeated application has no multiplication" )
    titan.SetHealth( 1234 )
    titan.GetTitanSoul().SetShieldHealth( 123 )
    ranks.health = 2
    ranks.shield = 2
    FDRL_ApplyEntityStats( titan, ranks, "" )
    Assert( titan.GetHealth() == 1234 && titan.GetTitanSoul().GetShieldHealth() == 123, "Stat refresh preserves missing health and shields" )
    ranks.reload = 7
    FDRL_ApplyEntityStats( titan, ranks, "" )
    Assert( fabs( weapon.GetWeaponSettingFloat( eWeaponVar.reload_time ) - reload / 2.4 ) < 0.01, "Compact rank seven reload" )
    ranks.reload = 10
    FDRL_ApplyEntityStats( titan, ranks, "slow_reload" )
    Assert( fabs( weapon.GetWeaponSettingFloat( eWeaponVar.reload_time ) - reload / ( 3.0 * 0.8 ) ) < 0.01, "Rank ten with reload curse" )
    weapon.SetMods( [ "fd_powershot_common", "CloseRangePowerShot" ] )
    Assert( !weapon.GetWeaponSettingBool( eWeaponVar.reload_enabled ), "Power Shot shared fields retain disabled reload" )
    weapon.SetMods( [] )
    Assert( fabs( weapon.GetWeaponSettingFloat( eWeaponVar.reload_time ) - reload ) < 0.01, "Removing modifiers restores native reload" )
    entity ability = titan.GetOffhandWeapon( OFFHAND_LEFT )
    float regen = ability.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate )
    ranks.ability = 10
    FDRL_ApplyEntityStats( titan, ranks, "" )
    Assert( fabs( ability.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate ) - regen * 2.0 ) < 0.01, "Titan maximum cooldown rank halves recharge time" )
    ranks.ability = 0
    FDRL_ApplyEntityStats( titan, ranks, "" )
    Assert( fabs( ability.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate ) - regen ) < 0.01, "Removing cooldown upgrades restores native recharge" )
    print( "[FDRL-VERIFY] ASSETS PASS reload, damaged health/shield preservation, native cooldown ranks and Power Shot data" )
    titan.Destroy()
    FDRL_TestProgressionAssets( points[0].GetOrigin(), points[0].GetAngles() )
}

void function FDRL_TestProgressionAssets( vector origin, vector angles )
{
    entity titan = FDTitanTeam_CreateNPC( "titan_atlas_vanguard", origin, angles, "Monarch fixture" )
    entity soul = titan.GetTitanSoul()
    titan.GiveOffhandWeapon( "mp_titanweapon_salvo_rockets", OFFHAND_RIGHT )
    titan.GiveOffhandWeapon( "mp_titanweapon_stun_laser", OFFHAND_LEFT )
    titan.GiveOffhandWeapon( "mp_titanability_rearm", OFFHAND_ANTIRODEO )
    entity primary = titan.GetMainWeapons()[0]
    float reload = primary.GetWeaponSettingFloat( eWeaponVar.reload_time )
    table run = FDRL_NewRun()
    local build = run.builds.vanguard
    int nativeHealth = titan.GetMaxHealth()
    int nativeShield = soul.GetShieldHealthMax()
    FDRL_MonarchRestore( titan, run )
    FDRL_ApplyEntityStats( titan, build.ranks, "", build )
    Assert( titan.GetMaxHealth() == nativeHealth && soul.GetShieldHealthMax() == nativeShield, "Monarch starts at native health/shield" )
    titan.SetHealth( 1234 )
    soul.SetShieldHealth( 123 )
    run.monarch = { count = 9, scaling = 6, owned = [ 1,2,3,4,5,6,7,8,9 ] }
    FDRL_MonarchRestore( titan, run )
    FDRL_ApplyEntityStats( titan, build.ranks, "", build )
    Assert( titan.GetMaxHealth() == int( ( nativeHealth + VANGUARD_CORE8_HEALTH_AMOUNT ) * 1.6 ), "Superior Chassis plus core scaling from baseline" )
    Assert( soul.GetShieldHealthMax() == int( nativeShield * 1.6 ), "Monarch shield scaling" )
    Assert( titan.GetHealth() == 1234 && soul.GetShieldHealth() == 123, "Restore/stat scaling does not heal" )
    Assert( primary.HasMod( "arc_rounds_with_battle_rifle" ) && primary.HasMod( "rapid_reload" ), "Arc Rounds/Battle Rifle compose without duplicates" )
    Assert( titan.GetOffhandWeapon( OFFHAND_RIGHT ).GetWeaponClassName() == "mp_titanweapon_shoulder_rockets" && titan.GetOffhandWeapon( OFFHAND_RIGHT ).HasMod( "upgradeCore_MissileRack_Vanguard" ), "Multi-target missiles compose with Missile Racks" )
    Assert( titan.GetOffhandWeapon( OFFHAND_LEFT ).HasMod( "energy_field_energy_transfer" ), "Energy Field/Transfer compose" )
    Assert( titan.GetOffhandWeapon( OFFHAND_ANTIRODEO ).HasMod( "rapid_rearm" ), "Native Rearm upgrade" )
    // NPC fixtures allow only one tactical ability; test Smoke separately.
    titan.TakeOffhandWeapon( OFFHAND_ANTIRODEO )
    titan.GiveOffhandWeapon( "mp_titanability_electric_smoke", OFFHAND_INVENTORY )
    FDRL_MonarchRestore( titan, run )
    Assert( titan.GetOffhandWeapon( OFFHAND_INVENTORY ).HasMod( "maelstrom" ), "Native Maelstrom upgrade" )
    string mods = EncodeJSON( { items = primary.GetMods() } )
    int maxHealth = titan.GetMaxHealth()
    FDRL_MonarchRestore( titan, run )
    FDRL_ApplyEntityStats( titan, build.ranks, "", build )
    Assert( mods == EncodeJSON( { items = primary.GetMods() } ) && maxHealth == titan.GetMaxHealth(), "Repeated restore does not duplicate mods or scale twice" )
    // Measure custom reload alone, independently of native Rapid Rearm/Battle Rifle.
    primary.SetMods( [ "fdrl_monarch_reload_7" ] )
    Assert( fabs( primary.GetWeaponSettingFloat( eWeaponVar.reload_time ) - reload / 1.7 ) < 0.01, "Final Monarch reload step is +70% baseline rate" )
    primary.SetMods( [] )
    FDRL_MonarchReset( run, true )
    Assert( run.monarch.count == 9, "Cleanup preserves attached run" )
    print( "[FDRL-VERIFY] MONARCH ASSETS PASS native nine upgrades, combined mods, health/shield/reload scaling and idempotent restore" )
    titan.Destroy()
    // Native pilot weapon/tactical modifiers can be checked without spawning an AI player.
    entity fixture = FDTitanTeam_CreateNPC( "titan_atlas_stickybomb", origin, angles, "Pilot weapon fixture" )
    fixture.GiveWeapon( "mp_weapon_rspn101" )
    entity rifle
    foreach ( entity weapon in fixture.GetMainWeapons() ) if ( weapon.GetWeaponClassName() == "mp_weapon_rspn101" ) rifle = weapon
    float pilotReload = rifle.GetWeaponSettingFloat( eWeaponVar.reload_time )
    rifle.SetMods( [ "fdrl_titanless_reload" ] )
    Assert( fabs( rifle.GetWeaponSettingFloat( eWeaponVar.reload_time ) - pilotReload / 1.5 ) < 0.01, "Titanless +50% reload rate" )
    rifle.SetWeaponPrimaryAmmoCount( 0 )
    rifle.SetWeaponPrimaryClipCount( 3 )
    FDRL_TitanlessWeapon( rifle, false )
    Assert( rifle.GetWeaponPrimaryAmmoCount() == 0 && rifle.GetWeaponPrimaryClipCount() == 3, "Titanless lower difficulty retains reserve and clip counts" )
    FDRL_TitanlessWeapon( rifle, true )
    Assert( rifle.GetWeaponPrimaryAmmoCount() == rifle.GetWeaponSettingInt( eWeaponVar.ammo_stockpile_max ) && rifle.GetWeaponPrimaryClipCount() == 3, "Hard+ refills reserves without skipping reload" )
    foreach ( string mod in GetWeaponBurnMods( rifle.GetWeaponClassName() ) ) Assert( rifle.HasMod( mod ), "Titanless uses native Amped Weapons mods" )
    fixture.TakeOffhandWeapon( OFFHAND_LEFT )
    fixture.GiveOffhandWeapon( "mp_ability_grapple", OFFHAND_LEFT )
    entity tactical = fixture.GetOffhandWeapon( OFFHAND_LEFT )
    float recharge = tactical.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate )
    tactical.SetMods( [ "fdrl_titanless_tactical" ] )
    Assert( fabs( tactical.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate ) - recharge * 2.0 ) < 0.01, "Titanless twice tactical recharge" )
    print( "[FDRL-VERIFY] TITANLESS ASSETS PASS reload, tactical, native amped mods and reserve-only ammo; pilot lifecycle remains manual" )
    fixture.Destroy()
}

bool function FDRL_Equal( var a, var b )
{
    if ( typeof a != typeof b ) return false
    if ( typeof a == "table" || typeof a == "array" )
    {
        if ( a.len() != b.len() ) return false
        foreach ( key, value in a )
        {
            if ( typeof a == "table" && !( key in b ) ) return false
            if ( !FDRL_Equal( value, b[key] ) ) return false
        }
        return true
    }
    return a == b
}

table function FDRL_CaptureProgression( entity player )
{
    table values
    foreach ( string path in FDRL_ProgressionPaths() )
        values[path] <- player.GetPersistentVar( path )
    return values
}

void function FDRL_RestoreProgression( entity player, var values )
{
    array<string> allowed = FDRL_ProgressionPaths()
    foreach ( string path, value in values )
        if ( allowed.contains( path ) ) player.SetPersistentVar( path, value )
    player.SetPersistentVar( "previousXP", player.GetPersistentVarAsInt( "xp" ) )
    foreach ( string type in FDRL_NATIVE_TYPES )
    {
        player.SetPersistentVar( "previousTitanXP[" + type + "]", player.GetPersistentVarAsInt( "titanXP[" + type + "]" ) )
        player.SetPersistentVar( "fdPreviousTitanXP[" + type + "]", player.GetPersistentVarAsInt( "fdTitanXP[" + type + "]" ) )
        player.SetPersistentVar( "previousFDUnlockPoints[" + type + "]", player.GetPersistentVarAsInt( "titanFDUnlockPoints[" + type + "]" ) )
    }
    player.XPChanged()
}

void function FDRL_TestModel()
{
    table r = FDRL_NewRun()
    Assert( !FDRL_PendingChoice( r ), "Unprepared run has no mandatory choice" )
    FDRL_Prepare( r, 0 )
    Assert( FDRL_PendingChoice( r ), "Prepared unclaimed wave blocks shop access" )
    r.claimed = 0
    Assert( !FDRL_PendingChoice( r ), "Claimed wave releases mandatory choice" )
    r.claimed = -1
    string before = EncodeJSON( r )
    FDRL_Prepare( r, 0 )
    Assert( before == EncodeJSON( r ), "Retry must not refresh outcomes" )
    foreach ( string type in FDRL_TYPES )
        Assert( r.builds[type].free.len() == 3 && !r.builds[type].free.contains( "cash" ), "Every native type starts with three real augments" )
    table depleted = FDRL_NewRun()
    foreach ( string id in FDRL_POOL )
        if ( FDRL_Compatible( id, "vanguard", depleted.builds.vanguard ) ) depleted.builds.vanguard.augments.append( id )
    FDRL_Prepare( depleted, 0 )
    Assert( depleted.builds.vanguard.free[0] == "cash" && depleted.builds.vanguard.free[1] == "cash" && depleted.builds.vanguard.free[2] == "cash", "Exhausted pool still falls back safely" )
    r.builds.ion.augments.append( "ion_flight" )
    FDRL_AssignAbilityKey( r.builds.ion, "ion_flight" )
    r.builds.ion.ranks.reload = 3
    Assert( r.builds.legion.augments.len() == 0 && r.builds.legion.ranks.reload == 0, "Independent per-type builds and ranks" )
    Assert( !FDRL_Compatible( "field_repair", "legion", r.builds.legion ), "Repair requires wall" )
    r.builds.legion.augments.append( "legion_wall" )
    FDRL_AssignAbilityKey( r.builds.legion, "legion_wall" )
    Assert( FDRL_Compatible( "field_repair", "legion", r.builds.legion ), "Wall enables repair" )
    Assert( !FDRL_Compatible( "legion_wall", "legion", r.builds.legion ), "Duplicate excluded" )
    Assert( FDRL_Compatible( "afterburner", "ion", r.builds.ion ) && !FDRL_Compatible( "afterburner", "legion", r.builds.legion ), "Afterburner only follows Ion Flight" )
    table categories = FDRL_NewRun()
    categories.builds.ion.augments = [ "legion_wall", "shield_gate" ]
    Assert( FDRL_CategoryBonus( FDRL_CategoryStep( categories.builds.ion, "Defense" ) ) == 0.05, "Two Defense augments give five percent" )
    categories.builds.ion.augments.append( "field_repair" )
    Assert( FDRL_CategoryBonus( FDRL_CategoryStep( categories.builds.ion, "Defense" ) ) == 0.05 && FDRL_CategoryBonus( 4 ) == 0.10, "Three installed Defense augments retain five percent; four milestone remains ten percent" )
    categories.builds.ion.augments = [ "ion_flight", "emergency_thrusters", "afterburner" ]
    Assert( FDRL_CategoryStep( categories.builds.ion, "Mobility" ) == 2, "Three selected Mobility augments retain the two-augment bonus" )
    categories.titanless = true
    foreach ( string type in FDRL_TYPES ) Assert( FDRL_Eligible( categories, type ).len() == 0, "Titanless disables unusable Titan offers on every type" )
    table doc = FDRL_NewDocument( "solo" )
    doc.run = r
    Assert( FDRL_Validate( doc, "solo" ), "Valid checkpoint schema" )
    local old = DecodeJSON( EncodeJSON( doc ), true )
    old.version = 1
    foreach ( string type in FDRL_TYPES )
    {
        delete old.run.builds[type].ranks.ability
        delete old.run.builds[type].ranks.dash_recharge
    }
    delete old.run.builds.archon
    delete old.run.builds.brute4
    delete old.run.pilotRanks.tactical
    old.run.pilotRanks.health <- 4
    Assert( FDRL_Validate( old, "solo" ) && old.version == FDRL_SAVE_VERSION && old.run.pilotRanks.tactical == 4 && old.run.builds.ion.ranks.reload == 3, "Legacy checkpoint preserves purchases while migrating cooldown ranks" )
    local version2 = DecodeJSON( EncodeJSON( doc ), true )
    version2.version = 2
    delete version2.run.builds.archon
    delete version2.run.builds.brute4
    version2.run.monarch = { count = 4, scaling = 1, owned = [ 1,4,8,2 ] }
    Assert( FDRL_Validate( version2, "solo" ) && version2.version == FDRL_SAVE_VERSION && version2.run.monarch.count == 4 && !( "reserveUsed" in version2.run.builds.ion ), "Schema two migration retains Monarch state and removes retired lifetime marker" )
    local copy = DecodeJSON( EncodeJSON( doc ), true )
    copy.run.builds.ion.ranks.reload = 10
    Assert( doc.run.builds.ion.ranks.reload == 3, "Checkpoint is an independent copy" )
    copy.run.builds.ion.ranks.reload = 11
    Assert( !FDRL_Validate( copy, "solo" ), "Corrupt ranks rejected" )
    Assert( ( 1.0 + 0.2 * 10 ) == 3.0, "Ten points is three times baseline" )
    print( "[FDRL-VERIFY] MODEL PASS" )
    FDRL_MonarchTest()
    FDRL_AugmentTest()
}

table function FDRL_IOFixture()
{
    table doc = FDRL_NewDocument( "verification" )
    local r = doc.run
    r.seed = 100
    r.completed = 2
    r.nextWave = 2
    r.totalWaves = 5
    r.claimed = 1
    r.cash = 75
    r.builds.ion.augments.append( "ion_flight" )
    FDRL_AssignAbilityKey( r.builds.ion, "ion_flight" )
    r.builds.ion.ranks.reload = 2
    r.builds.legion.ranks.reload = 5
    FDRL_Prepare( r, 2 )
    doc.generation = 1
    doc.profile.pdata = { xp = 400, ["fdTitanXP[ion]"] = 12, unlockedTitanChassis = 3 }
    return doc
}

void function FDRL_TestIO( string phase )
{
    if ( !FDRL_LOCAL_CHECKPOINTS_ENABLED )
    {
        print( "[FDRL-VERIFY] Local checkpoint I/O disabled for testing." )
        return
    }
    Assert( GetConVarInt( "hostport" ) == 37017, "Verification only on isolated port" )
    file.verifyIO = true
    if ( phase == "skip" ) { print( "[FDRL-VERIFY] FINISHED" ); return }
    print( "[FDRL-VERIFY] IO requested phase=" + phase )
    if ( phase == "write" )
    {
        table doc = FDRL_IOFixture()
        Assert( FDRL_Validate( doc, "verification" ), "I/O fixture validates" )
        NSSaveJSONFile( FDRL_SavePath( "verification", true ), doc )
        NSSaveJSONFile( FDRL_SavePath( "verification" ), doc )
    }
    file.loading["verification"] <- true
    NSLoadJSONFile( FDRL_SavePath( "verification" ), void function( table data )
    {
        if ( FDRL_Validate( data, "verification" ) ) FDRL_Loaded( "verification", data )
        else FDRL_LoadPrevious( "verification" )
    }, void function() { FDRL_LoadPrevious( "verification" ) } )
}
