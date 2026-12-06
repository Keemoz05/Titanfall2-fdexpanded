untyped

global function FDRL_Check

global function FDRL_Init
global function FDRL_PayInfantry
global function FDRL_CanBuy
global function FDRL_CanBuySupport
global function FDRL_PushUI
global function FDRL_NewRun
global function FDRL_ShopPrice
global function FDRL_SetMatchRewardCards
global function FDRL_BeforeMatch
global function FDRL_TestFinalWaveStart
global function FDRL_PreWave
global function FDRL_StartWave
global function FDRL_WaveEnd
global function FDRL_CoreUsed
global function FDRL_Status
global function FDRL_TestModel
global function FDRL_TestAssets
global function FDRL_TestIO
global function FDRL_Defeat
global function FDRL_WavePayoutPaid
global function FDRL_StartCoins
global function FDRL_AwayRuns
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
global function FDRL_Cleanup
global function FDRL_HasAugment
global function FDRL_PilotHasAugment
global function FDRL_PilotBatteryCapacity
global function FDRL_PilotRodeoScale
global function FDRL_CategoryStep
global function FDRL_ApplyEntityStats
global function FDRL_SameMods
global function FDRL_SyncBuilds
global function FDRL_Usable
global function FDRL_CooldownScale
global function FDRL_SharedTimers
global function FDRL_MagazineCapacity
global function FDRL_PilotCharges
global function FDRL_AddWaveMoney
global function FDRL_MoneyChanged
global function FDRL_TransferWaveMoney
global function FDRL_FailWave
global function FDRL_ProfileLoaded
global function FDRL_Owns
global function FDRL_PlayerForRun
global function FDRL_PlayerIdentity
global function FDRL_ReplaceRun
global function FDRL_RetryRefillPending
global function FDRL_StatBaseline
global function FDRL_RestoreStatBaseline

const int FDRL_SAVE_VERSION = 9
// Testing pause: retain live retry state, but never read or write local checkpoints.
const bool FDRL_LOCAL_CHECKPOINTS_ENABLED = false
const int FDRL_CASH_REWARD = 100
const array<string> FDRL_NATIVE_TYPES = [ "ion", "scorch", "northstar", "ronin", "tone", "legion", "vanguard" ]
global const array<string> FDRL_STATS = [ "magazine", "sprint", "ability", "meter", "pilot", "fire_rate" ]
const array<string> FDRL_RETIRED = [ "reinforced_hull", "shield_capacitor", "dash_drive", "quick_thrusters", "rapid_loader", "tactical_cycle", "core_dynamo", "emergency_reserve", "long_stride" ]
global const array<string> FDRL_LOADOUT_FIELDS = [ "name", "titanClass", "primaryMod", "special", "antirodeo", "passive1", "passive2", "passive3", "passive4", "passive5", "passive6", "skinIndex", "camoIndex", "decalIndex", "primarySkinIndex", "primaryCamoIndex", "titanExecution", "isPrime", "primeSkinIndex", "primeCamoIndex", "primeDecalIndex", "showArmBadge" ]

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
    bool initialGrantClosed = false
    int lateJoinCoins = 0
    bool testFinalWaveStart = false
    bool intermission = true
    bool resumeApplied = false
    bool cleanup = false
    table<entity, bool> retryTitanHealth
    float nextUIUpdate = 0.0
    bool verifyIO = false
    int uiSerial = 0
    int rewardSerial = 0
    int bankWaveEarnings = 0
    bool rewardCards = true
} file

void function FDRL_Init()
{
    if ( GAMETYPE != "fd" )
        return
    file.rewardCards=GetConVarBool("fd_rl_reward_cards")
    AddClientCommandCallback( "fd_rl", FDRL_Command )
    AddClientCommandCallback( "fd_shop", FDRL_ShopCommand )
    AddClientCommandCallback( "fd_rl_status", FDRL_StatusCommand )
    FDRL_ProfileServerInit()
    FDRL_CheckpointInit()
    FDRL_AugmentInit()
    FDRL_LifelinesInit()
    FDRL_PassivesInit()
    FDRL_ExpansionInit()
    FDRL_MissileInit()
    FDRL_CoreInit()
    FDRL_TitanAI_Init()
    FDRL_EvolutionInit()
    AddSoulDeathCallback(FDRL_TrialSoulDied)
    AddCallback_OnClientConnected( FDRL_Connected )
    AddCallback_OnClientDisconnected( FDRL_Disconnected )
    AddCallback_OnRoundEndCleanup( void function() { FDRL_Cleanup( false ) } )
    AddCallback_OnPlayerRespawned( FDRL_Respawned )
    AddCallback_GameStateEnter( eGameState.Playing, FDRL_Playing )
    thread FDRL_Manager()
    thread FDRL_BuffManager()
    print( "[FDRL] v0.7.0 ready. Verified saving=" + FDRL_RunStorageAvailable() + ". Shared points=" + FDRL_UpgradePrice() + "; augments=" + FDRL_ShopPrice(GetConVarInt("fd_rl_augment_price")) + "." )
}

table function FDRL_NewRun(bool rewardCards=true)
{
    table shared = { augments = [], ranks = { magazine = 0, sprint = 0, ability = 0, meter = 0, pilot = 0, fire_rate = 0 }, abilityKeys = {}, powerReady = {}, timers = {}, notified = {} }
    table builds
    foreach ( string type in FDRL_TYPES )
        builds[type] <- { augments = [], ranks = shared.ranks, free = [], abilityKeys = shared.abilityKeys, powerReady = shared.powerReady, lastStandUsed = false, coreCharge = 0.0, encoreReady = false }
    return { rewardCards=rewardCards, trial={}, completed = 0, nextWave = 0, prepared = -1, claimed = -1, seed = RandomIntRange( 1, 1000000 ),
        equipped = "ion", loadoutIndex = 0, loadout = {}, shared = shared, builds = builds, pilotAugments = [],
        reward = { cards = [], revisions = [ 0, 0, 0 ], used = [ false, false, false ], opening = 0, active = false },
        initialCoins = false, cash = 0, waveEarnings = 0, moneyAttached = false, reserve = 0, retries = 3,
        harvesterHealth = 0, harvesterShield = 0, unfinished = true, titanless = false,
        defender = "", customLoadout = {}, monarch = { count = 0, owned = [], scaling = 0, cores = 0 }, totalWaves = 0 }
}

void function FDRL_SetMatchRewardCards(bool enabled) { file.rewardCards=enabled }

void function FDRL_SyncBuilds( var run )
{
    if (!("evolutions" in run.shared)) run.shared.evolutions <- []
    int oldTripwire = expect int( run.shared.evolutions.find( "permanent_tripwire" ) )
    if ( oldTripwire >= 0 )
        run.shared.evolutions[oldTripwire] = "laser_core_mobility"
    if (!("fire_rate" in run.shared.ranks)) run.shared.ranks.fire_rate <- 0
    int oldSalvage = expect int( run.shared.augments.find( "salvage_drones" ) )
    if ( oldSalvage >= 0 )
    {
        if ( run.shared.augments.contains( "shield_breaker" ) ) run.shared.augments.remove( oldSalvage )
        else run.shared.augments[oldSalvage] = "shield_breaker"
    }
    // Move legacy Titanless ownership without changing saves on disk or paid records.
    int legacyTitanless = expect int( run.shared.augments.find( "titanless" ) )
    if ( legacyTitanless >= 0 )
    {
        run.shared.augments.remove( legacyTitanless )
        if ( !run.pilotAugments.contains( "titanless" ) ) run.pilotAugments.append( "titanless" )
        run.titanless = true
    }
    // Ownership order/ranks/timers are shared. Each chassis numbers its usable
    // borrowed powers in acquisition order without gaps.
    FDRL_RebuildAbilityKeys(run.shared)
    foreach ( string type in FDRL_TYPES )
    {
        local b = run.builds[type]
        b.augments = []
        foreach ( id in run.shared.augments )
            if ( FDRL_Usable( id, type, run.shared ) && (!FDRL_IsBorrowedPower(id) || id in run.shared.abilityKeys) ) b.augments.append( id )
        b.ranks = run.shared.ranks
        FDRL_RebuildAbilityKeys(b)
        b.powerReady = run.shared.powerReady
        b.free = run.reward.cards
    }
}

float function FDRL_CooldownScale( entity player, bool pilot = false )
{
    local run = FDRL_Run( player )
    return run == null ? 1.0 : 1.0 - 0.08 * expect int( run.shared.ranks[pilot ? "pilot" : "ability"] )
}

table function FDRL_SharedTimers( entity player )
{
    return expect table( FDRL_Run( player ).shared.timers )
}

int function FDRL_MagazineCapacity( int baseline, int rank, bool scorch = false )
{
    if ( scorch ) return baseline + ( rank >= 2 ? 1 : 0 ) + ( rank >= 4 ? 1 : 0 )
    return minint( baseline * 2, int( floor( baseline * ( 1.0 + 0.2 * rank ) + 0.5 ) ) )
}

int function FDRL_PilotCharges( int baseline, int rank )
{
    return baseline >= 3 ? baseline : int( floor( baseline + ( 3 - baseline ) * rank / 5.0 + 0.5 ) )
}


table function FDRL_NewDocument( var uid )
{
    return { version = FDRL_SAVE_VERSION, uid = uid, map = GetMapName(), playlist = GetCurrentPlaylistName(),
        generation = 0, profile = { pdata = {}, bestWave = 0, wins = 0, unlocks = [] }, run = FDRL_NewRun(file.rewardCards) }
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
    FDRL_MobilityAttach( player )
    if ( GetConVarBool( "fd_rl_local_progression" ) )
    {
        if ( FDRL_Document( player ) == null ) thread FDRL_ProfileRequest( player )
        return
    }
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

void function FDRL_ProfileLoaded( entity player, string identity )
{
    foreach ( entity connected, string other in file.uidByPlayer )
        if ( connected != player && IsValid( connected ) && other == identity )
            throw "Duplicate local profile identity on this run"
    file.uidByPlayer[player] <- identity
    if ( !( identity in file.stateByUID ) )
    {
        table doc = FDRL_NewDocument( identity )
        file.documents[identity] <- doc
        file.stateByUID[identity] <- doc
    }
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
    // The retired per-player writer stays disabled. Versioned storage is separate.
    if ( !FDRL_LOCAL_CHECKPOINTS_ENABLED ) return false
    return false
}




void function FDRL_Loaded( string uid, table doc )
{
    if ( !FDRL_LOCAL_CHECKPOINTS_ENABLED ) doc = FDRL_NewDocument( uid )
    file.documents[uid] <- doc
    // Deep-copy durable data: in-memory purchases must never mutate the previous checkpoint.
    local live = DecodeJSON( EncodeJSON( doc ), true )
    FDRL_SyncBuilds( live.run )
    if ( !live.run.unfinished || live.map != GetMapName() || live.playlist != GetCurrentPlaylistName() )
        live.run = FDRL_NewRun(file.rewardCards)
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
    return run != null && expect bool( run.builds[FDRL_Type( player )].augments.contains( id ) )
}

function FDRL_Run( entity player )
{
    local doc = FDRL_Document( player )
    return doc == null ? null : doc.run
}

entity function FDRL_PlayerForRun( var run )
{
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) ) if ( FDRL_Run( player ) == run ) return player
    return null
}

string function FDRL_PlayerIdentity( entity player ) { return FDRL_UID( player ) }
bool function FDRL_RetryRefillPending( entity player ) { return player in file.retryTitanHealth && file.retryTitanHealth[player] }
void function FDRL_ReplaceRun( entity player, table run, bool retryRefill )
{
    FDRL_SyncBuilds( run )
    FDRL_Document( player ).run = run
    file.retryTitanHealth[player] <- retryRefill
    file.teamDefender = expect string( run.defender )
    file.bankWaveEarnings = 0
}

table function FDRL_StatBaseline( entity titan )
{
    entity soul = titan.GetTitanSoul()
    return soul in file.soulBaselines ? clone file.soulBaselines[soul] : { health = titan.GetMaxHealth(), shield = IsValid(soul) ? soul.GetShieldHealthMax() : 0, superior = false }
}
void function FDRL_RestoreStatBaseline( entity titan, table data )
{
    file.soulBaselines[titan.GetTitanSoul()] <- clone data
    if ( titan in file.baselines ) delete file.baselines[titan]
}

void function FDRL_Disconnected( entity player )
{
    local run = FDRL_Run( player )
    if ( run != null ) run.reward.active = false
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
    FDRL_PilotPassivesReset(player)
    var dashRun=FDRL_Run(player)
    if(!player.IsTitan() && FDRL_PilotHasAugment(player,"pilot_dash") && dashRun!=null && "pilotDashPower" in dashRun)
        player.Server_SetDodgePower(FDRL_Number(dashRun.pilotDashPower))
    if ( player in file.baselines ) delete file.baselines[player]
    if ( FDRL_Titanless( player ) && !player.IsTitan() )
    {
        FDRL_Apply( player )
        player.SetHealth( player.GetMaxHealth() )
    }
}

void function FDRL_Cleanup( bool terminal = true )
{
    file.cleanup = true
    FDRL_EvolutionCleanup()
    FDRL_MortarClearAll()
    FDRL_InfantryClear( terminal )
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
    if ( r.moneyAttached ) SetMoneyForPlayer( player, expect int( r.cash ) )
    else { r.cash = GetPlayerMoney( player ); r.moneyAttached = true }
    if(file.matchReady) FDRL_InitialCoins(player,GetGlobalNetInt("FD_currentWave"))
    // A mid-wave joiner needs a Retry baseline now; others set theirs at combat start.
    if(file.matchReady && GetGlobalNetBool("FD_waveActive")) FDRL_RetryJoinBaseline(player)
}

void function FDRL_BeforeMatch()
{
    // Called before the FD loop reads its starting wave. Async load must finish first.
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
    {
        FDRL_Connected( player )
        float deadline = Time() + ( GetConVarBool( "fd_rl_local_progression" ) ? 100.0 : 15.0 )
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
            GiveTitanToPlayer( player )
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
    FDRL_CheckpointBeforeMatch()
    // Consume the explicit main-menu launch once; retries and Resume never reseed it.
    bool testRun = GetConVarBool("fd_solo_test_run") && GetConVarBool("fd_solo_active")
    SetConVarBool("fd_solo_test_run", false)
    bool finalWaveTest = FDRL_FINAL_WAVE_TEST_ENABLED && GetConVarBool("fd_rl_test_final_wave")
    if ( (testRun || finalWaveTest) && !GetConVarBool("fd_rl_resume") && !FDRL_IsResumedMatch() && WaveSpawnEvents.len() > 0 )
    {
        int wave = testRun ? minint(4, WaveSpawnEvents.len() - 1) : WaveSpawnEvents.len() - 1
        SetGlobalNetInt("FD_currentWave", wave)
        foreach ( entity player in GetPlayerArrayOfTeam(TEAM_MILITIA) )
        {
            local r = FDRL_Run(player)
            // Keep checkpoint wave metadata valid without paying skipped waves.
            r.completed = wave
            r.nextWave = wave
            r.totalWaves = WaveSpawnEvents.len()
            SetMoneyForPlayer(player, 5000)
            r.cash = GetPlayerMoney(player)
            r.moneyAttached = true
            r.waveEarnings = 0
            FDRL_Message(player, "Test run: wave " + (wave + 1) + " with 5000 coins.")
        }
        file.testFinalWaveStart = wave == WaveSpawnEvents.len() - 1
    }
    file.cleanup = false
    file.matchReady = true
}

bool function FDRL_TestFinalWaveStart() { return file.testFinalWaveStart }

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

bool function FDRL_Usable( var id, var type, var b )
{
    if ( FDRL_IsRetiredAugment(id) || FDRL_IsPilotAugment(id) ) return false
    switch ( id )
    {
        case "ion_flight": return type != "northstar"
        case "legion_wall": return true
        case "shield_gate":
        case "second_wind": return true
        // Timed Cores only: Laser, Flight, Sword, Smart and Barrage Core.
        case "overdrive":
        case "extended_operation": return [ "ion", "northstar", "ronin", "legion", "brute4" ].contains( expect string( type ) )
        case "multi_missiles":
        case "backup_xo16": return type != "vanguard"
        case "backup_leadwall": return type != "ronin"
        case "dash_reserve":
        case "combat_strafe":
        case "slipstream":
        case "vector_thrusters":
        case "titan_slide":
        case "clear_sight":
        case "core_guard":
        case "core_conduit":
        case "core_aftershock":
        case "melee_repair":
        case "blast_plating":
        case "reaper_salvage":
        case "shield_recovery":
        case "weakpoint_specialist":
        case "recharging_smoke":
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
        case "shield_breaker":
        case "battery_thief":
        case "encore":
            return true
        case "cash": return true
    }
    return false
}

bool function FDRL_PilotHasAugment( entity player, string id )
{
    if ( GAMETYPE != FD || !IsValid( player ) || !player.IsPlayer() || FDRL_IsRetiredAugment( id ) ) return false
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

string function FDRL_BuyBlocked( var run, string id )
{
    if ( !FDRL_POOL.contains(id) ) return "Unknown augment."
    if ( run.shared.augments.contains(id) || run.pilotAugments.contains(id) ) return "Owned"
    if ( FDRL_IsBorrowedPower(id) && FDRL_BorrowedPowerCount(run.shared)>=FDRL_POWER_LIMIT ) return "9 borrowed powers max."
    if ( id=="multi_missiles" && run.equipped=="vanguard" ) return "Inactive on Monarch."
    if ( FDRL_IsPilotCombo(id) )
        foreach ( owned in run.pilotAugments ) if ( FDRL_IsPilotCombo(owned) ) return "Pilot combo owned."
    return ""
}

bool function FDRL_OfferEligible( var r, var type, var id )
{
    if(FDRL_IsGold(id)) return FDRL_GoldWave(r) && !FDRL_GoldOwned(r.shared,expect string(id))
    if ( !FDRL_POOL.contains(expect string(id)) ) return false
    if(FDRL_IsBorrowedPower(id) && FDRL_BorrowedPowerCount(r.shared)>=FDRL_POWER_LIMIT) return false
    if ( FDRL_IsPilotAugment( id ) )
    {
        if ( r.pilotAugments.contains( id ) ) return false
        if ( FDRL_IsPilotCombo( id ) ) foreach ( owned in r.pilotAugments ) if ( FDRL_IsPilotCombo( owned ) ) return false
        return true
    }
    return !r.shared.augments.contains( id ) && FDRL_Usable( id, type, r.shared )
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
    r.reward.active = false
    r.reward.cards = []
    r.reward.revisions = [ 0, 0, 0 ]
    r.reward.used = [ false, false, false ]
    foreach ( string type in FDRL_TYPES ) FDRL_PrepareType( r, type )
    if(!FDRL_CardsEnabled(r)) r.claimed=wave
    FDRL_RefreshCards( r, expect string( r.equipped ) )
    FDRL_SyncBuilds( r )
}

void function FDRL_PrepareType( var r, string type )
{
    // Per-chassis builds are compatibility views; paid catalog has no offers.
}

array function FDRL_CardAlternatives( var r, string type, int index )
{
    array pool
    if(FDRL_GoldWave(r))
    {
        foreach(string id in FDRL_GOLD_BUNDLES)
            if(FDRL_OfferEligible(r,type,id) && !r.reward.cards.contains(id)) pool.append(id)
        if(pool.len()) return pool
        // Keep a unique gold card when no other gold choice can replace it.
        if(index<r.reward.cards.len() && FDRL_IsGold(r.reward.cards[index]) && FDRL_OfferEligible(r,type,r.reward.cards[index]))
        {
            int copies=0
            foreach(var card in r.reward.cards) if(card==r.reward.cards[index]) copies++
            if(copies==1) return pool
        }
    }
    foreach ( id in FDRL_Eligible( r, type ) )
        if ( !r.reward.cards.contains( id ) ) pool.append( id )
    // Excluding all three also excludes the outgoing card. Never recycle it.
    return pool
}

bool function FDRL_GoldWave(var run)
{
    int total=run.totalWaves>0 ? expect int(run.totalWaves) : WaveSpawnEvents.len()
    return total>0 && run.prepared>=maxint(0,total-2) && run.prepared<total
}

void function FDRL_RefreshCards( var r, string type )
{
    if ( !FDRL_PendingChoice( r ) ) return
    while ( r.reward.cards.len() < 3 ) r.reward.cards.append( "cash" )
    for ( int i = 0; i < 3; i++ )
    {
        string id = expect string( r.reward.cards[i] )
        local pool = FDRL_CardAlternatives( r, type, i )
        bool duplicate=false
        for(int previous=0;previous<i;previous++) if(r.reward.cards[previous]==id && id!="cash") duplicate=true
        bool promote=pool.len()>0 && FDRL_IsGold(pool[0]) && !FDRL_IsGold(id)
        if ( id != "cash" && !duplicate && !promote && FDRL_OfferEligible( r, type, id ) ) continue
        // A cash fallback can be filled if a newly owned prerequisite opens a pool.
        string replacement = pool.len() ? expect string( pool[FDRL_NextRandom( r, pool.len() )] ) : "cash"
        if ( replacement != id ) { r.reward.cards[i] = replacement; r.reward.revisions[i]++ }
    }
}

bool function FDRL_RewardToken( var r, array<string> args, string type )
{
    if ( args.len() != 7 || !r.reward.active || !FDRL_PendingChoice( r ) ) return false
    int index = args[2].tointeger()
    if ( args[1].tointeger() != r.prepared || index < 0 || index > 2 || args[3] != type ) return false
    return args[4].tointeger() == r.reward.opening && args[5].tointeger() == r.reward.revisions[index] && args[6] == r.reward.cards[index]
}

bool function FDRL_RerollCard( var r, string type, int index )
{
    if ( !r.reward.active || !FDRL_PendingChoice( r ) || index < 0 || index > 2 || r.reward.used[index] ) return false
    local pool = FDRL_CardAlternatives( r, type, index )
    if ( !pool.len() ) return false
    r.reward.used[index] = true
    r.reward.cards[index] = pool[FDRL_NextRandom( r, pool.len() )]
    r.reward.revisions[index]++
    return true
}




void function FDRL_PreWave( int wave, bool retry )
{
    FDRL_CheckpointIntermission()
    file.intermission = true
    file.cleanup = false
    file.retryTitanHealth.clear()
    foreach ( entity player in GetPlayerArrayOfTeam(TEAM_MILITIA) ) FDRL_RetryBegin(player,wave)
    if ( retry ) waitthread FDRL_RetryRestoreEquipment()
    FDRL_InfantryPreWave(wave,retry)
    OpenBoostStores()
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
    {
        local r = FDRL_Run( player )
        if ( r == null ) continue
        if ( retry ) file.retryTitanHealth[player] <- true
        FDRL_InitialCoins(player,wave)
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
    file.initialGrantClosed=true
    while ( FDRL_CheckpointBusy() ) WaitFrame()
    FDRL_AegisBegin()
    file.intermission = false
    FDRL_InfantryStartWave()
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
    {
        local r = FDRL_Run( player )
        if ( r == null ) continue
        r.nextWave = wave
        r.completed = wave
        FDRL_MortarStartWave(player,wave)
        FDRL_Apply( player )
        FDRL_PushUI( player, "update" )
    }
    FDRL_MortarStartWaveAway(wave)
    FDRL_RetryFreeze()
    FDRL_FreezeCheckpoint()
}

void function FDRL_WaveEnd( int wave, bool won )
{
    FDRL_CheckpointIntermission()
    FDRL_AegisWaveComplete()
    file.intermission = true
    // A cleared wave makes its earnings permanent, including disconnected players.
    foreach ( uid, live in file.stateByUID )
    {
        live.run.waveEarnings = 0
        if ("retry" in live.run) delete live.run.retry
    }
    file.bankWaveEarnings = 0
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
        // Retain live retry state. The versioned checkpoint flow uses separate hooks.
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
    if ( won ) { FDRL_ReportFinish(true); FDRL_MortarClearAll(); FDRL_InfantryClear(); FDRL_FinishCheckpoint() }
}

void function FDRL_MoneyChanged( entity player, int money )
{
    if ( GAMETYPE != "fd" || player.GetTeam() != TEAM_MILITIA ) return
    local r = FDRL_Run( player )
    // Native connection setup must not overwrite the saved live reconnect balance.
    if ( r == null || !r.moneyAttached || !( player in file.attached ) ) return
    r.cash = money
    // Purchases stay owned; spending beyond earlier funds cannot create cash debt.
}

void function FDRL_AddWaveMoney( entity player, int amount )
{
    // Late combat callbacks after failure/cleanup must not create permanent cash.
    if ( file.intermission || file.cleanup || amount <= 0 ) return
    int before = GetPlayerMoney( player )
    AddMoneyToPlayer( player, amount )
    local r = FDRL_Run( player )
    if ( r == null ) return
    // Record actual credited cash, so the native cash cap cannot inflate rollback.
    r.waveEarnings += maxint( 0, GetPlayerMoney( player ) - before )
}

void function FDRL_TransferWaveMoney( entity player, string action, int amount )
{
    if ( GAMETYPE != "fd" || amount <= 0 ) return
    local r = FDRL_Run( player )
    if ( r == null ) return
    // Move attempt earnings with bank transfers. Deposit is called before payment;
    // withdrawal is called after credit. Transfer these funds before earlier cash.
    if ( action == "deposit" )
    {
        int moved = minint( amount, expect int( r.waveEarnings ) )
        r.waveEarnings -= moved
        file.bankWaveEarnings += moved
    }
    else if ( action == "withdraw" )
    {
        int moved = minint( amount, file.bankWaveEarnings )
        file.bankWaveEarnings -= moved
        r.waveEarnings += moved
    }
}

void function FDRL_FailWave()
{
    FDRL_AegisFail()
    FDRL_InfantryFailWave()
    file.intermission = true
    FDRL_MortarClearAll()
    foreach ( uid, live in file.stateByUID )
    {
        local r = live.run
        int refund = FDRL_RetryRefundRun(r)
        r.cash = maxint( 0, expect int( r.cash ) - expect int( r.waveEarnings ) + refund )
        r.waveEarnings = 0
    }
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
    {
        local r = FDRL_Run( player )
        if ( r != null && r.moneyAttached ) SetMoneyForPlayer( player, expect int( r.cash ) )
    }
    UpdateTeamReserve( maxint( 0, GetTeamReserve() - file.bankWaveEarnings ) )
    file.bankWaveEarnings = 0
    foreach ( entity player in GetPlayerArray() )
        Remote_CallFunction_UI( player, "ServerCallback_UpdateTeamReserve", GetTeamReserve() )
}

void function FDRL_Defeat()
{
    FDRL_ReportFinish(false)
    FDRL_InfantryClear()
    FDRL_MortarClearAll()
    FDRL_FinishCheckpoint()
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
    foreach ( id in b.augments ) if ( !FDRL_IsRetiredAugment(id) && !FDRL_IsPilotAugment(id) && FDRL_Category( id ) == category ) count++
    return count >= 4 ? 4 : ( count >= 2 ? 2 : 0 )
}

float function FDRL_CategoryBonus( int step )
{
    return step >= 4 ? 0.30 : ( step >= 2 ? 0.15 : 0.0 )
}

float function FDRL_CoreRate( entity player )
{
    if ( GAMETYPE != "fd" || !IsValidPlayer( player ) || FDRL_Run( player ) == null ) return 1.0
    return 1.0 + 0.2 * expect int( FDRL_Run( player ).shared.ranks.meter )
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
        if ( IsValidPlayer( player ) ) FDRL_Message( player, "Run saved." )
    }
    else
    {
        print( "[FDRL] CHECKPOINT NOT VERIFIED; previous file retained" )
        if ( IsValidPlayer( player ) ) FDRL_Message( player, "Could not confirm the run was saved. Check the server log." )
    }
}

void function FDRL_Message( entity player, var message )
{
    print( "[FDRL] " + message )
    if ( IsValidPlayer(player) ) player.s.fdrlShopMessage <- message
    // Keep shop feedback and diagnostics without blue in-world notices.
}

bool function FDRL_CanBuy( entity player, bool allowTitan = false )
{
    return file.matchReady && IsValidPlayer( player ) && player.GetTeam() == TEAM_MILITIA && IsAlive( player ) && ( allowTitan || !player.IsTitan() ) && !player.IsPhaseShifted() && !player.ContextAction_IsActive() && GetGameState() == eGameState.Playing && FDRL_Run( player ) != null
}

bool function FDRL_CanBuySupport( entity player )
{
    return FDRL_CanBuy(player,true) && FDRL_Run(player).prepared>=0 && !FDRL_CheckpointBusy() && !FDRL_IsCleanup()
}

int function FDRL_ShopPrice( int normalPrice )
{
    // Testing uses the same payments, affordability and retry records as play.
    return maxint( 1, normalPrice )
}

int function FDRL_UpgradePrice()
{
    return FDRL_ShopPrice( 200 )
}


bool function FDRL_PayInfantry(entity player,int cost=-1) { return FDRL_Pay(player,cost<0?FDRL_INFANTRY_PRICE:cost) }

bool function FDRL_Pay( entity player, int cost )
{
    if ( cost < 1 || GetPlayerMoney( player ) < cost ) { FDRL_Message( player, "You do not have enough coins." ); return false }
    AddMoneyToPlayer( player, -cost )
    return true
}

bool function FDRL_Grant( entity player, var id, var type, bool paid = false )
{
    local r = FDRL_Run( player )
    if ( id == "cash" ) { AddMoneyToPlayer( player, FDRL_CASH_REWARD ); return true }
    if(FDRL_IsGold(id))
    {
        if(paid || !FDRL_OfferEligible(r,type,id)) return false
        foreach(string effect in FDRL_GoldEffects(expect string(id)))
            if(!r.shared.evolutions.contains(effect)) r.shared.evolutions.append(effect)
        FDRL_Apply(player)
        return true
    }
    local b = r.builds[type]
    if(id=="multi_missiles" && type=="vanguard") return false
    if ( paid ? FDRL_BuyBlocked(r,expect string(id)) != "" : !FDRL_OfferEligible( r, type, id ) ) return false
    if ( FDRL_IsPilotAugment( id ) )
    {
        if ( !FDRL_GrantPilotAugment( r, id ) ) return false
        FDRL_Apply( player )
        return true
    }
    r.shared.augments.append( id )
    FDRL_AssignAbilityKey( r.shared, id )
    FDRL_SyncBuilds( r )
    FDRL_Apply( player )
    return true
}

bool function FDRL_GrantPilotAugment( var run, var id )
{
    if ( !FDRL_IsPilotAugment( id ) || !FDRL_OfferEligible( run, run.equipped, id ) ) return false
    run.pilotAugments.append( id )
    if ( id == "titanless" ) run.titanless = true
    FDRL_SyncBuilds( run )
    // Replace now-ineligible shared cards in place and invalidate old commands.
    for ( int i = 0; i < run.reward.cards.len(); i++ )
        if ( !FDRL_OfferEligible( run, run.equipped, run.reward.cards[i] ) )
        { run.reward.cards[i] = "cash"; run.reward.revisions[i]++ }
    return true
}

bool function FDRL_PendingChoice( var run )
{
    return FDRL_CardsEnabled(run) && run.prepared >= 0 && run.claimed != run.prepared
}

void function FDRL_Acquired( entity player, var id, string action )
{
    // Free choices close the picker; paid purchases update the open catalog.
    FDRL_PushUI( player, action )
    string category = FDRL_Category( id )
    if(FDRL_IsGold(id))
    {
        NSSendAnnouncementMessageToPlayer(player,FDRL_Name(id),"",<1.0,0.65,0.05>,100,ANNOUNCEMENT_STYLE_FD_ITEM,FDRL_CategoryIconPath("Core"))
        return
    }
    NSSendAnnouncementMessageToPlayer( player, FDRL_Name( id ), "", FDRL_CategoryColor( category ), 100,
        ANNOUNCEMENT_STYLE_FD_ITEM, FDRL_CategoryIconPath( category ) )
    if ( [ "Defense", "Firepower", "Mobility", "Core" ].contains( category ) )
    {
        local run = FDRL_Run( player )
        int count = 0
        foreach ( owned in run.builds[FDRL_Type( player )].augments ) if ( FDRL_Category( owned ) == category ) count++
        string token = category + "_" + count
        if ( ( count == 2 || count == 4 ) && !( token in run.shared.notified ) )
        {
            run.shared.notified[token] <- true
            string bonus = FDRL_CategoryBonusText( category, count )
            NSSendAnnouncementMessageToPlayer( player, category + " Bonus", bonus, FDRL_CategoryColor( category ), 100,
                ANNOUNCEMENT_STYLE_FD_ITEM, FDRL_CategoryIconPath( category ) )
        }
    }

}

bool function FDRL_Command( entity player, array<string> args )
{
    try { return FDRL_HandleCommand( player, args ) }
    catch ( ex ) { print( "[FDRL] Rejected malformed command: " + ex ); return true }
}

bool function FDRL_HandleCommand( entity player, array<string> args )
{
    if ( FDRL_CheckpointBusy() || !IsValidPlayer( player ) || player.GetTeam() != TEAM_MILITIA || FDRL_Run( player ) == null ) return true
    local r = FDRL_Run( player )
    string type = FDRL_Type( player )
    r.equipped=type
    local b = r.builds[type]

    FDRL_RefreshCards( r, type )
    if ( args.len() && args[0] == "reward_close" )
    {
        if ( args.len() == 2 && args[1].tointeger() == r.reward.opening ) r.reward.active = false
        return true
    }
    if ( FDRL_PendingChoice( r ) && file.intermission && GetGameState() == eGameState.Playing && (!args.len() || !["buy","upgrade","mortar_hunter","militia_squad","open"].contains(args[0])) )
    {
        if ( args.len() == 1 && args[0] == "reward_open" )
        {
            if ( !r.reward.active )
            {
                r.reward.opening = ++file.rewardSerial
                r.reward.active = true
                r.reward.used = [ false, false, false ]
            }
            FDRL_PushUI( player, "update" )
            return true
        }
        if ( args.len() && [ "choose", "card_reroll" ].contains( args[0] ) && FDRL_RewardToken( r, args, type ) )
        {
            int index = args[2].tointeger()
            string chosen = expect string( r.reward.cards[index] )
            if ( args[0] == "card_reroll" ) FDRL_RerollCard( r, type, index )
            else if ( FDRL_Grant( player, chosen, type ) )
            {
                r.claimed = r.prepared
                r.reward.active = false
                FDRL_Acquired( player, chosen, "chosen" )
                return true
            }
            FDRL_PushUI( player, "update" )
        }
        else FDRL_PushUI( player, "reward" )
        return true
    }
    if ( !args.len() || args[0] == "open" ) { FDRL_PushUI( player, "shop" ); return true }
    if ( [ "choose", "card_reroll", "reward_open", "reward" ].contains( args[0] ) ) return true
    if ( args[0] == "militia_squad" )
    {
        if ( args.len() == 2 && args[1].tointeger() == r.prepared )
            FDRL_InfantryBuy( player )
        FDRL_PushUI( player, "update" )
        return true
    }
    if ( args[0] == "mortar_hunter" )
    {
        if ( !FDRL_CanBuySupport(player) ) FDRL_Message(player,"Mortar Hunters are available while alive on foot or piloting a Titan.")
        else if ( args.len() != 2 || args[1].tointeger() != r.prepared ) FDRL_Message(player,"The wave changed. Try buying again.")
        else if ( FDRL_MortarOwned(r) ) FDRL_Message(player,"Mortar Hunter squad already owned. Repair free near the Harvester.")
        else if ( FDRL_MortarTeamOwned() ) FDRL_Message(player,"Your team already has a Mortar Hunter squad. Anyone can repair it near the Harvester.")
        else if ( FDRL_Pay(player,FDRL_MORTAR_PRICE) )
        {
            // No yields between the ownership guard, charge and four-unit spawn.
            r.mortarHunter <- true
            try
            {
                FDRL_MortarAttach(player,FDRL_MortarCreate(player,player.GetOrigin()))
                FDRL_RecordPaid(player,"squad","mortar_hunter",FDRL_MORTAR_PRICE)
            }
            catch(ex)
            {
                FDRL_MortarDestroyRun(r)
                r.mortarHunter=false
                AddMoneyToPlayer(player,FDRL_MORTAR_PRICE)
                FDRL_Message(player,"Drone launch failed. Coins returned. Try again in an open area.")
                print("[FDRL-MORTAR] Purchase failed: "+ex)
            }
        }
        FDRL_PushUI( player, "update" )
        return true
    }
    if ( !FDRL_CanBuy( player ) ) { FDRL_Message( player, "You must be alive and on foot to buy." ); FDRL_PushUI(player,"update"); return true }
    if ( args[0] == "upgrade" && args.len() == 4 && args[3] == type )
    {
        bool pilot = args[1] == "pilot"
        string stat = args[2]
        local ranks = r.shared.ranks
        int cost = FDRL_UpgradePrice()
        if ( args[1] == "shared" && FDRL_STATS.contains( stat ) && ranks[stat] < 5 && FDRL_Pay( player, cost ) )
        {
            float previousTimeScale = 1.0 - 0.08 * expect int( ranks[stat] )
            ranks[stat]++
            FDRL_RecordPaid( player, "upgrade", stat, cost )
            if ( stat == "ability" || stat == "pilot" )
            {
                float ratio = ( 1.0 - 0.08 * expect int( ranks[stat] ) ) / previousTimeScale
                if ( stat == "ability" ) { FDRL_RescaleRemainingCooldowns( r.shared.powerReady, ratio ); FDRL_RescaleRemainingCooldowns( r.shared.timers, ratio ) }
                else if ( "pilotReady" in r ) FDRL_RescaleRemainingCooldowns( r.pilotReady, ratio )
            }
            FDRL_Apply( player )
            FDRL_Message( player, "Upgrade purchased." )
        }
    }
    else if ( args[0] == "buy" && args.len() == 4 && args[1].tointeger() == r.prepared && args[2] == type )
    {
        string id = args[3]
        string reason = FDRL_BuyBlocked( r, id )
        int cost = FDRL_AugmentPrice(r)
        if ( reason != "" ) FDRL_Message( player, reason )
        else if ( FDRL_Pay( player, cost ) )
        {
            if ( FDRL_Grant( player, id, type, true ) )
            {
                FDRL_RecordPaid( player, "augment", id, cost )
                FDRL_RefreshCards( r, type )
                FDRL_Message(player,"Bought " + FDRL_Name(id) + ".")
                FDRL_Acquired( player, id, "purchased" )
                return true
            }
            AddMoneyToPlayer( player, cost )
        }
    }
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
    FDRL_Message( player, type + " | completed " + r.completed + " | reward wave " + ( r.claimed + 1 ) + " | coins " + GetPlayerMoney( player ) )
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
    table catalog
    foreach ( string id in FDRL_POOL ) catalog[id] <- FDRL_BuyBlocked(r,id)
    FDRL_RefreshCards( r, type )
    // Native JSON encodes booleans inside arrays as strings. Use numeric flags.
    array<int> canCardReroll
    for ( int i = 0; i < 3; i++ ) canCardReroll.append( r.reward.active && !r.reward.used[i] && FDRL_CardAlternatives( r, type, i ).len() > 0 ? 1 : 0 )
    bool mustChoose = file.intermission && GetGameState() == eGameState.Playing && FDRL_PendingChoice( r )
    if ( !FDRL_PendingChoice( r ) && action == "reward" ) action = "update"
    table payload = { command = FDRL_CommandState(player), action = action, wave = r.prepared, total = WaveSpawnEvents.len(), type = type, cash = GetPlayerMoney( player ),
        augments = b.augments, pilotAugments = r.pilotAugments, abilityKeys = b.abilityKeys,
        coreMinimum = b.encoreReady ? 0.0 : 1.0,
        offers = b.free, claimed = r.claimed == r.prepared, mustChoose = mustChoose, ranks = b.ranks, ownedAugments = r.shared.augments, evolutions = FDRL_EffectiveEvolutions(player,r), trial=FDRL_TrialPacket(r), rewardCards=FDRL_CardsEnabled(r), opening = r.reward.opening, rewardActive = r.reward.active, revisions = r.reward.revisions, cardReroll = canCardReroll, counts = counts,
        catalog = catalog, titanless = r.titanless, mortarOwned = FDRL_MortarOwned(r) || FDRL_MortarTeamOwned(), infantryOwned = FDRL_InfantryPurchased(), infantryStatus = FDRL_InfantryStatus(), message = "fdrlShopMessage" in player.s ? player.s.fdrlShopMessage : "",
        magazineText = FDRL_MagazineText( player, r ), upgradePrice = FDRL_UpgradePrice(), augmentPrice = FDRL_AugmentPrice(r), canBuy = FDRL_CanBuy( player ) }
    // Native remote calls use fixed scalar arguments. Use Northstar's existing
    // string-command bridge for JSON, with short hex chunks that survive token splitting.
    FDRL_SendPayload( player, payload )
}

void function FDRL_RescaleRemainingCooldowns( var timers, float ratio )
{
    float now = Time()
    foreach ( id, ready in timers )
        if ( ready > now ) timers[id] = now + ( expect float( ready ) - now ) * ratio
}

string function FDRL_MagazineText( entity player, var r )
{
    entity titan = player.IsTitan() ? player : player.GetPetTitan()
    if ( !IsValid( titan ) || !IsAlive( titan ) ) return "Drop a Titan to inspect its kit/Aegis magazine."
    string text = ""
    table names = { mp_titanweapon_40mm = "40mm Tracker Cannon", mp_titanweapon_sticky_40mm = "40mm Tracker Cannon", mp_titanweapon_meteor = "T-203 Thermite Launcher", mp_titanweapon_particle_accelerator = "Splitter Rifle", mp_titanweapon_sniper = "Plasma Railgun", mp_titanweapon_leadwall = "Leadwall", mp_titanweapon_predator_cannon = "Predator Cannon", mp_titanweapon_xo16_vanguard = "XO-16", mp_titanweapon_xo16_shorty = "XO-16", mp_titanweapon_archon_arc_cannon = "Arc Cannon", mp_titanweapon_brute4_quad_rocket = "Quad Rocket" }
    foreach ( entity weapon in titan.GetMainWeapons() )
    {
        if ( !( "fdrlCapacityBaseline" in weapon.s ) || "fdrlCarrier" in weapon.s ) continue
        int current = weapon.GetWeaponSettingInt( eWeaponVar.ammo_clip_size )
        int next = FDRL_MagazineCapacity( expect int( weapon.s.fdrlCapacityBaseline ), minint( 5, expect int( r.shared.ranks.magazine ) + 1 ), weapon.GetWeaponClassName() == "mp_titanweapon_meteor" )
        string name = weapon.GetWeaponClassName()
        text += ( name in names ? expect string( names[name] ) : "Titan gun" ) + ": " + current + " -> " + next + " rounds\n"
    }
    return text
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
        FDRL_AegisMilestone()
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
    FDRL_PilotDashSnapshot(player)
    FDRL_TitanlessApply( player )
    if ( r.titanless && player.IsTitan() ) return
    string type = FDRL_Type( player )
    FDRL_SyncBuilds( r )
    local b = r.builds[type]
    FDPowers_SetBuild( player, expect bool( b.augments.contains( "legion_wall" ) ), false, expect bool( b.augments.contains( "ion_flight" ) ) )
    if ( player.IsTitan() )
    {
        FDRL_TrialAttach(player,r)
        FDRL_MonarchRestore( player, r )
        FDRL_LifelinesAttach( player, r )
        FDRL_PassiveTitanThink(player,b)
        FDRL_ExpansionApply( player, r )
        FDRL_CoreAttach( player )
    }
    else FDRL_PilotApply( player, r )
    FDRL_ApplyEntityStats( player, r.shared.ranks, "", player.IsTitan() ? b : null )
    if ( player.IsTitan() ) FDRL_EvolutionApply(player)
    if ( player.IsTitan() ) FDRL_RefillRetryTitan( player, player )
    entity pet = player.GetPetTitan()
    if ( !player.IsTitan() && IsValid( pet ) && IsAlive( pet ) )
    {
        string petType = FDRL_TitanType( pet )
        if ( petType in r.builds )
        {
            FDRL_TrialAttach(pet,r)
            FDRL_MonarchRestore( pet, r )
            FDRL_LifelinesAttach( pet, r )
            FDRL_PassiveTitanThink(pet,r.builds[petType])
            FDRL_ExpansionApply( pet, r )
            FDRL_CoreAttach( pet )
            FDRL_ApplyEntityStats( pet, r.builds[petType].ranks, "", r.builds[petType] )
            FDRL_EvolutionApply(pet)
            FDRL_RefillRetryTitan( player, pet )
            FDRL_TitanAI_Attach(pet)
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

void function FDRL_ApplyEntityStats( entity ent, var ranks, var legacy = "", var build = null )
{
    bool titan = ent.IsTitan()
    bool player = ent.IsPlayer()
    bool titanless = player && !titan && FDRL_Titanless( ent )
    entity monarchSoul = ent.GetTitanSoul()
    // Legacy Monarch flags are accepted in saves but never affect stats.
    int monarch = 0
    int defense = build == null ? 0 : FDRL_CategoryStep( build, "Defense" )
    int mobility = build == null ? 0 : FDRL_CategoryStep( build, "Mobility" )
    int arsenal = build == null ? 0 : FDRL_CategoryStep( build, "Firepower" )
    // Settings/weapon mods preserve native kits and Aegis; one generated rank mod replaces the old one.
    array<string> settingsMods
    if ( player ) settingsMods = UntypedArrayToStringArray( ent.GetPlayerSettingsMods() )
    string settings = player ? ent.GetPlayerSettings() : GetNPCTitanSettingFile( ent )
    array<string> cleanSettings
    // Legion's passive can remain in the active list after the engine stops
    // resolving its ClassMod. Preserve its recharge through the native scale.
    bool legionDashMod = settings == "titan_ogre_minigun" && settingsMods.contains( "pas_mobility_dash_capacity" )
    foreach ( string mod in settingsMods )
        if ( mod.find( "fdrl_" ) != 0 && !( legionDashMod && mod == "pas_mobility_dash_capacity" ) )
            cleanSettings.append( mod )
    entity entitySoul = ent.GetTitanSoul()
    bool slipstream = titan && IsValid( entitySoul ) && "fdrlSlipstreamUntil" in entitySoul.s && entitySoul.s.fdrlSlipstreamUntil > Time() && FDRL_Owns( build, "slipstream" )
    bool pilotDash=player && !titan && FDRL_PilotHasAugment(ent,"pilot_dash")
    bool grapple = player && !titan && FDRL_Run( ent ) != null && expect bool( FDRL_Run( ent ).pilotAugments.contains( "movement_demon" ) )
    array<string> standMods
    array<string> cleanStand
    if ( player )
    {
        standMods = UntypedArrayToStringArray( ent.GetPlayerModsForPos( PLAYERPOSE_STANDING ) )
        foreach ( string mod in standMods )
            if ( mod.find( "fdrl_pose_sprint_" ) != 0 && mod != "fdrl_slipstream" ) cleanStand.append( mod )
    }
    string signature = settings + "|" + EncodeJSON( ranks ) + "|" + ( build == null ? "" : EncodeJSON( { items = build.augments } ) ) + "|" + defense + "|" + mobility + "|" + arsenal + "|" + monarch + "|" + titanless + "|" + slipstream + "|" + grapple + "|" + pilotDash + "|" + EncodeJSON( { items = cleanSettings } ) + "|" + EncodeJSON( { items = cleanStand } )
    if ( player )
        foreach ( int bit in [1, 2, 4] )
            if ( ( expect int( ranks.sprint ) & bit ) != 0 ) cleanStand.append( "fdrl_pose_sprint_" + bit )
    bool staleMonarch = false
    foreach(string mod in settingsMods) if(mod.find("fdrl_monarch_")==0) staleMonarch=true
    bool standChanged = player && EncodeJSON( { items = standMods } ) != EncodeJSON( { items = cleanStand } )
    bool superior = cleanSettings.contains( "core_health_upgrade" ) || ( IsValid( entitySoul ) && "fdrlSuperiorNPC" in entitySoul.s )
    if ( titan && IsValid( entitySoul ) && !( entitySoul in file.soulBaselines ) )
    {
        // Assault Chip's extra half health bar is part of the soul's baseline, so it stays after embarking.
        float chip = BetterKits_HealthScale( ent )
        file.soulBaselines[entitySoul] <- { health = int( ent.GetMaxHealth() * chip ), shield = entitySoul.GetShieldHealthMax(), superior = superior, fill = chip > 1.0 }
    }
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
    float kitScale = settings == "titan_ogre_minigun" && player && PlayerHasPassive( ent, ePassives.PAS_MOBILITY_DASH_CAPACITY ) ? 2.0 : 1.0
    float mobilityScale = mobility >= 4 ? 2.0 : mobility >= 2 ? 1.0 / 0.75 : 1.0
    if ( player && titan && IsValid( entitySoul ) )
        entitySoul.s.fdrlDashRegenScale <- kitScale * mobilityScale * ( "dashRatio" in baseline ? FDRL_Number( baseline.dashRatio ) : 1.0 )
    if ( player && titan && !TitanCoreInUse( ent ) )
        ent.SetPowerRegenRateScale( ( legionDashMod ? 1.0 : kitScale ) * mobilityScale *
            ( "dashRatio" in baseline ? FDRL_Number( baseline.dashRatio ) : 1.0 ) )
    // A Pilot must not inherit a Titan's Core/mobility recharge multiplier.
    if(player && pilotDash) ent.SetPowerRegenRateScale(1.0)
    if ( ( baseline.signature != signature || standChanged || staleMonarch ) && !ent.ContextAction_IsActive() )
    {
        // SetPlayerSettingsWithMods can refill an entity. Snapshot first, including
        // native Monarch/Aegis health already granted before this custom update.
        int health = ent.GetHealth()
        int previousMaxHealth = ent.GetMaxHealth()
        bool doomed = titan && GetDoomedState( ent )
        int shield = titan && IsValid( entitySoul ) ? entitySoul.GetShieldHealth() : 0
        int energy = titan ? ent.GetSharedEnergyCount() : 0
        array ammo
        foreach ( entity weapon in ent.GetMainWeapons() )
            ammo.append( { weapon = weapon, clip = weapon.GetWeaponPrimaryClipCount(), reserve = weapon.GetWeaponPrimaryAmmoCount(), charged = weapon.IsChargeWeapon(), charge = weapon.IsChargeWeapon() ? weapon.GetWeaponChargeFraction() : 0.0 } )
        foreach ( entity weapon in ent.GetOffhandWeapons() )
            ammo.append( { weapon = weapon, clip = weapon.GetWeaponPrimaryClipCount(), reserve = weapon.GetWeaponPrimaryAmmoCount(), charged = weapon.IsChargeWeapon(), charge = weapon.IsChargeWeapon() ? weapon.GetWeaponChargeFraction() : 0.0 } )
        float dodge = player ? ent.GetDodgePower() : 0.0
        if(pilotDash && !settingsMods.contains("fdrl_pilot_dash"))
            dodge="pilotDashPower" in FDRL_Run(ent)?FDRL_Number(FDRL_Run(ent).pilotDashPower):100.0
        if(pilotDash) cleanSettings.append("fdrl_pilot_dash")
        if ( player && slipstream ) cleanSettings.append( "fdrl_slipstream" )
        if ( grapple ) cleanSettings.append( "fdrl_grapple" )
        if ( player && ranks.sprint > 0 ) cleanSettings.append( "fdrl_sprint_" + ranks.sprint )
        if ( player && titan )
        {
            table dash = FDRL_DashSettings( ent, baseline, build, "" )
            if ( dash.mod != "" ) cleanSettings.append( expect string( dash.mod ) )
            if ( FDRL_Owns( build, "vector_thrusters" ) ) cleanSettings.append( "fdrl_vector" )
            dodge *= FDRL_Number( dash.powerRatio )
            if ( IsValid( entitySoul ) ) entitySoul.s.fdrlDashRegenScale <- kitScale * mobilityScale * FDRL_Number( baseline.dashRatio )
        }
        if ( player && EncodeJSON( { items = settingsMods } ) != EncodeJSON( { items = cleanSettings } ) ) ent.SetPlayerSettingsWithMods( settings, cleanSettings )
        // Standing PoseMods have their own native mask. Global settings
        // markers alone do not change sprint speed. Preserve native pose mods.
        if ( player && EncodeJSON( { items = UntypedArrayToStringArray( ent.GetPlayerModsForPos( PLAYERPOSE_STANDING ) ) } ) != EncodeJSON( { items = cleanStand } ) )
            ent.SetPlayerSettingPosMods( PLAYERPOSE_STANDING, cleanStand )
        foreach ( saved in ammo )
        {
            entity weapon = expect entity( saved.weapon )
            if ( !IsValid( weapon ) ) continue
            if ( weapon.GetWeaponSettingInt( eWeaponVar.ammo_clip_size ) > 0 ) weapon.SetWeaponPrimaryClipCount( minint( expect int( saved.clip ), weapon.GetWeaponSettingInt( eWeaponVar.ammo_clip_size ) ) )
            weapon.SetWeaponPrimaryAmmoCount( expect int( saved.reserve ) )
            if ( saved.charged && weapon.GetWeaponChargeFraction() != saved.charge ) weapon.SetWeaponChargeFractionForced( expect float( saved.charge ) )
        }
        if ( titan && ent.GetSharedEnergyCount() > energy ) ent.TakeSharedEnergy( ent.GetSharedEnergyCount() - energy )
        if ( player && (titan || pilotDash) ) ent.Server_SetDodgePower( dodge )
        if ( player && titan && !TitanCoreInUse( ent ) )
            ent.SetPowerRegenRateScale( kitScale * mobilityScale * FDRL_Number( baseline.dashRatio ) )
        // Augment/rank refreshes must retain the native doomed health pool.
        int maxHealth = doomed ? previousMaxHealth : int( baseline.health * ( titanless ? 2.0 : 1.0 ) )
        ent.SetMaxHealth( maxHealth )
        ent.SetHealth( minint( health, maxHealth ) )
        // A full Titan that just gained Assault Chip's extra bar starts with it full.
        if ( titan && !doomed && IsValid( entitySoul ) && entitySoul in file.soulBaselines && "fill" in file.soulBaselines[entitySoul] && file.soulBaselines[entitySoul].fill )
        {
            file.soulBaselines[entitySoul].fill = false
            if ( health >= previousMaxHealth ) ent.SetHealth( maxHealth )
        }
        if ( titan && IsValid( ent.GetTitanSoul() ) )
        {
            entity soul = ent.GetTitanSoul()
            int maxShield = expect int( baseline.shield )
            soul.SetShieldHealthMax( maxShield )
            soul.SetShieldHealth( minint( shield, maxShield ) )
        }
        baseline.signature = signature
    }
    // Titan ordnance, tactical and defensive slots; pilot tactical only.
    array<int> slots = [ OFFHAND_LEFT ]
    if ( titan ) slots = [ OFFHAND_SPECIAL, OFFHAND_ORDNANCE, OFFHAND_ANTIRODEO ]
    int cooldownRank = titan ? expect int( ranks.ability ) : expect int( ranks.pilot )
    foreach ( int slot in slots )
    {
        entity offhand = ent.GetOffhandWeapon( slot )
        if ( !IsValid( offhand ) ) continue
        array<string> oldMods = offhand.GetMods()
        array<string> mods
        foreach ( string mod in oldMods ) if ( mod.find( "fdrl_cd_" ) != 0 && mod.find("fdrl_clip_")!=0 && mod != "fdrl_titanless_tactical" && mod!="fdrl_wingman_capacity" ) mods.append( mod )
        // Five points reduce time by 40%, with native recharge timing retained.
        int rank = cooldownRank
        if ( rank > 0 ) mods.append( ( titan ? "fdrl_cd_titan_" : "fdrl_cd_pilot_" ) + rank )
        if ( titanless ) mods.append( "fdrl_titanless_tactical" )
        if(titanless) FDRL_WingmanTacticalCapacity(offhand,mods)
        // Order-blind: Monarch upgrades append their own mods after this one,
        // and a reorder alone must not rebuild the weapon (it restarts regen).
        if ( !FDRL_SameMods( oldMods, mods ) )
        {
            int clip = offhand.GetWeaponPrimaryClipCount()
            int reserve = offhand.GetWeaponPrimaryAmmoCount()
            bool charged = offhand.IsChargeWeapon()
            float charge = charged ? offhand.GetWeaponChargeFraction() : 0.0
            offhand.SetMods( mods )
            if ( offhand.GetWeaponSettingInt( eWeaponVar.ammo_clip_size ) > 0 && offhand.GetWeaponPrimaryClipCount() != clip ) offhand.SetWeaponPrimaryClipCount( clip )
            if ( offhand.GetWeaponPrimaryAmmoCount() != reserve ) offhand.SetWeaponPrimaryAmmoCount( reserve )
            if ( charged && offhand.GetWeaponChargeFraction() != charge ) offhand.SetWeaponChargeFractionForced( charge )
        }
    }
    if ( !titan && player )
    {
        entity ordnance = ent.GetOffhandWeapon( OFFHAND_ORDNANCE )
        if ( IsValid( ordnance ) )
        {
            array<string> mods
            foreach ( string mod in ordnance.GetMods() ) if ( mod.find( "fdrl_clip_" ) != 0 ) mods.append( mod )
            FDRL_ApplyCapacity( ordnance, mods, expect int( ranks.pilot ), false, true )
        }
    }
    foreach ( entity weapon in ent.GetMainWeapons() )
    {
        if ( "fdrlCarrier" in weapon.s || [ "mp_titanweapon_barrage_core_launcher", "mp_titanweapon_flightcore_rockets" ].contains( weapon.GetWeaponClassName() ) ) continue
        array<string> oldMods = weapon.GetMods()
        array<string> mods
        foreach ( string mod in oldMods ) if ( mod.find( "fdrl_" ) != 0 ) mods.append( mod )
        if ( !titan && ranks.pilot > 0 ) mods.append( "fdrl_reload_" + ranks.pilot )
        if ( titan && "fire_rate" in ranks && ranks.fire_rate > 0 ) mods.append( "fdrl_fire_rate_" + ranks.fire_rate )
        if ( titanless )
        {
            mods.append( "fdrl_titanless_reload" )
            if(FDRL_WingmanFirearm(weapon.GetWeaponClassName())) mods.append("fdrl_wingman_ap")
        }
        bool atMagazine = !titan && player && FDRL_PilotHasAugment(ent,"at_magazines") && FDRL_AntiTitanWeapon(weapon.GetWeaponClassName())
        FDRL_ApplyCapacity( weapon, mods, titan ? expect int( ranks.magazine ) : 0, titan && weapon.GetWeaponClassName() == "mp_titanweapon_meteor", false, titan && FDRL_Owns( build, "combat_strafe" ), atMagazine )
    }
}

// Same mods in any order. Rebuilding an offhand restarts its ammo regen delay,
// so the twice-a-second refresh must not rebuild for a reorder.
bool function FDRL_SameMods( array<string> a, array<string> b )
{
    if ( a.len() != b.len() ) return false
    foreach ( string mod in a ) if ( !b.contains( mod ) ) return false
    return true
}

void function FDRL_ApplyCapacity( entity weapon, array<string> mods, int rank, bool scorch, bool ordnance = false, bool strafe = false, bool atMagazine = false )
{
    array<string> nativeMods
    foreach ( string mod in mods ) if ( mod.find( "fdrl_" ) != 0 ) nativeMods.append( mod )
    string signature = EncodeJSON( { mods = nativeMods } )
    int clip = weapon.GetWeaponPrimaryClipCount()
    int reserve = weapon.GetWeaponPrimaryAmmoCount()
    if ( !( "fdrlCapacitySignature" in weapon.s ) || weapon.s.fdrlCapacitySignature != signature )
    {
        // Measure the native kit/Aegis capacity only when that kit actually changes.
        try { weapon.SetMods( nativeMods ) }
        catch ( ex ) { throw "Capacity baseline " + weapon.GetWeaponClassName() + " " + EncodeJSON( { items = nativeMods } ) + ": " + ex }
        weapon.s.fdrlCapacityBaseline <- weapon.GetWeaponSettingInt( eWeaponVar.ammo_clip_size )
        weapon.s.fdrlNativeStrafe <- weapon.GetWeaponSettingFloat( eWeaponVar.ads_move_speed_scale )
        weapon.s.fdrlAmmoCost <- maxint( 1, weapon.GetWeaponSettingInt( eWeaponVar.ammo_per_shot ) )
        weapon.s.fdrlCapacitySignature <- signature
    }
    int baseline = expect int( weapon.s.fdrlCapacityBaseline )
    int target = baseline
    if ( ordnance && baseline > 0 )
    {
        int cost = expect int( weapon.s.fdrlAmmoCost )
        entity owner=weapon.GetWeaponOwner()
        target = (FDRL_PilotCharges( maxint( 1, baseline / cost ), rank )+(IsValidPlayer(owner)&&FDRL_Titanless(owner)?2:0)) * cost
    }
    else if ( weapon.GetWeaponClassName().find( "mp_titanweapon_" ) == 0 ) target = FDRL_MagazineCapacity( baseline, rank, scorch )
    else if ( atMagazine && baseline > 0 ) target = baseline * 2
    int extra = maxint( 0, target - baseline )
    for ( int bit = 0; bit < 12; bit++ ) if ( extra & ( 1 << bit ) ) mods.append( "fdrl_clip_" + bit )
    if ( strafe && weapon.s.fdrlNativeStrafe >= 0.0 && weapon.s.fdrlNativeStrafe < 1.0 )
        mods.append( "fdrl_strafe_" + int( floor( FDRL_Number( weapon.s.fdrlNativeStrafe ) * 100.0 + 0.5 ) ) )
    if ( EncodeJSON( { items = weapon.GetMods() } ) != EncodeJSON( { items = mods } ) )
    {
        try { weapon.SetMods( mods ) }
        catch ( ex ) { throw "Capacity modifiers " + weapon.GetWeaponClassName() + " " + EncodeJSON( { items = mods } ) + ": " + ex }
    }
    // Ordinary application never refills ammunition, including a capacity increase.
    if ( baseline > 0 && weapon.GetWeaponPrimaryClipCount() != minint( clip, target ) ) weapon.SetWeaponPrimaryClipCount( minint( clip, target ) )
    if ( weapon.GetWeaponPrimaryAmmoCount() != reserve ) weapon.SetWeaponPrimaryAmmoCount( reserve )
}

void function FDRL_TestAssets()
{
    array<entity> points = GetEntArrayByClass_Expensive( "info_spawnpoint_titan" )
    FDRL_Check( points.len() > 0, "Fixture spawn point" )
    entity titan = FDTitanTeam_CreateNPC( "titan_atlas_tracker", points[0].GetOrigin(), points[0].GetAngles(), "Shared upgrade fixture" )
    table run = FDRL_NewRun()
    entity gun = titan.GetMainWeapons()[0]
    int baseline = gun.GetWeaponSettingInt( eWeaponVar.ammo_clip_size )
    gun.SetWeaponPrimaryClipCount( 2 )
    run.shared.ranks.magazine = 5
    FDRL_ApplyEntityStats( titan, run.shared.ranks, "", run.builds.tone )
    FDRL_Check( gun.GetWeaponSettingInt( eWeaponVar.ammo_clip_size ) == baseline * 2 && gun.GetWeaponPrimaryClipCount() == 2, "Native doubled capacity preserves current ammo" )
    FDRL_ApplyEntityStats( titan, run.shared.ranks, "", run.builds.tone )
    FDRL_Check( gun.GetWeaponSettingInt( eWeaponVar.ammo_clip_size ) == baseline * 2 && gun.GetWeaponPrimaryClipCount() == 2, "Refresh does not compound or refill" )
    entity ability = titan.GetOffhandWeapon( OFFHAND_SPECIAL )
    float nativeRate = ability.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate )
    int abilityAmmo = ability.GetWeaponPrimaryClipCount()
    if ( ability.GetWeaponSettingInt( eWeaponVar.ammo_clip_size ) > 0 ) { ability.SetWeaponPrimaryClipCount( 0 ); abilityAmmo = 0 }
    bool chargeWeapon = ability.IsChargeWeapon()
    if ( chargeWeapon ) ability.SetWeaponChargeFractionForced( 0.25 )
    run.shared.ranks.ability = 5
    FDRL_ApplyEntityStats( titan, run.shared.ranks, "", run.builds.tone )
    FDRL_Check( ability.GetWeaponPrimaryClipCount() == abilityAmmo && ( !chargeWeapon || fabs( ability.GetWeaponChargeFraction() - 0.25 ) < 0.001 ), "Cooldown purchase preserves unready ability ammo/charge" )
    FDRL_Check( fabs( ability.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate ) - nativeRate / 0.6 ) < 0.01, "Native cooldown reciprocal rate" )
    titan.TakeOffhandWeapon( OFFHAND_SPECIAL )
    titan.GiveOffhandWeapon( "mp_weapon_frag_grenade", OFFHAND_SPECIAL )
    entity grenade = titan.GetOffhandWeapon( OFFHAND_SPECIAL )
    int cost = grenade.GetWeaponSettingInt( eWeaponVar.ammo_per_shot )
    int charges = grenade.GetWeaponSettingInt( eWeaponVar.ammo_clip_size ) / cost
    array<string> mods
    grenade.SetWeaponPrimaryClipCount( cost )
    FDRL_ApplyCapacity( grenade, mods, 5, false, true )
    FDRL_Check( grenade.GetWeaponSettingInt( eWeaponVar.ammo_clip_size ) == maxint( 3, charges ) * cost && grenade.GetWeaponPrimaryClipCount() == cost, "Native three throws uses ammo cost and preserves current charge" )
    titan.Destroy()
    titan = FDTitanTeam_CreateNPC( "titan_ogre_meteor", points[0].GetOrigin(), points[0].GetAngles(), "Scorch fixture" )
    gun = titan.GetMainWeapons()[0]
    baseline = gun.GetWeaponSettingInt( eWeaponVar.ammo_clip_size )
    gun.SetWeaponPrimaryClipCount( 0 )
    FDRL_ApplyEntityStats( titan, run.shared.ranks, "", run.builds.scorch )
    FDRL_Check( gun.GetWeaponSettingInt( eWeaponVar.ammo_clip_size ) == baseline + 2 && gun.GetWeaponPrimaryClipCount() == 0, "Native Scorch exception without free rounds" )
    titan.Destroy()
    foreach ( string type in FDRL_TYPES )
    {
        TitanLoadoutDef loadout
        if ( type == "archon" || type == "brute4" ) loadout = FDFW_DefaultLoadout( type == "archon" ? "#DEFAULT_TITAN_1" : "#DEFAULT_TITAN_6" ).loadout
        else { loadout.setFile = FDTitanGuard_Preset( type ); OverwriteLoadoutWithDefaultsForSetFile( loadout ) }
        entity fixture = CreateNPCTitan( loadout.setFile, TEAM_MILITIA, points[0].GetOrigin(), points[0].GetAngles() )
        SetSpawnOption_AISettings( fixture, "npc_" + ( type == "archon" ? "titan_atlas_stickybomb" : type == "brute4" ? "titan_stryder_sniper" : FDTitanGuard_Preset( type ) ) )
        fixture.ai.titanSpawnLoadout = loadout
        DispatchSpawn( fixture )
        FDRL_ApplyEntityStats( fixture, run.shared.ranks, "", run.builds[type] )
        FDRL_Check( fixture.GetMainWeapons().len() > 0, "Five-point native assets accepted " + type )
        fixture.Destroy()
    }
    print( "[FDRL-REWORK] ASSETS PASS nine chassis magazine/cooldown, Pilot grenade/Scorch, ammo/charge preservation" )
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
    print( "[FDRL-REWORK] Monarch fixture native attachment" )
    FDRL_MonarchRestore( titan, run )
    FDRL_ApplyEntityStats( titan, build.ranks, "", build )
    FDRL_Check( titan.GetMaxHealth() == nativeHealth && soul.GetShieldHealthMax() == nativeShield, "Monarch starts at native health/shield" )
    titan.SetHealth( 1234 )
    soul.SetShieldHealth( 123 )
    run.monarch = { count = 9, scaling = 6, owned = [ 1,2,3,4,5,6,7,8,9 ] }
    soul.s.fdrlMoveEffect <- StatusEffect_AddEndless(soul,eStatusEffect.speed_boost,0.3)
    print( "[FDRL-REWORK] Monarch fixture combined upgrades" )
    FDRL_MonarchRestore( titan, run )
    FDRL_ApplyEntityStats( titan, build.ranks, "", build )
    FDRL_Check( titan.GetMaxHealth() == nativeHealth + VANGUARD_CORE8_HEALTH_AMOUNT, "Only native Superior Chassis increases health" )
    FDRL_Check( soul.GetShieldHealthMax() == nativeShield, "Monarch shields keep native capacity" )
    // Superior Chassis adds its health once per Titan life, like the native
    // upgrade. Restore and stat scaling add nothing else and keep shields.
    FDRL_Check( titan.GetHealth() == 1234 + VANGUARD_CORE8_HEALTH_AMOUNT && soul.GetShieldHealth() == 123, "Restore/stat scaling heals only Superior Chassis' added health" )
    int healthAfterChassis = titan.GetHealth()
    FDRL_Check( primary.HasMod( "arc_rounds_with_battle_rifle" ) && primary.HasMod( "rapid_reload" ), "Arc Rounds/Battle Rifle compose without duplicates" )
    FDRL_Check( titan.GetOffhandWeapon( OFFHAND_RIGHT ).GetWeaponClassName() == "mp_titanweapon_shoulder_rockets" && titan.GetOffhandWeapon( OFFHAND_RIGHT ).HasMod( "upgradeCore_MissileRack_Vanguard" ), "Multi-target missiles compose with Missile Racks" )
    FDRL_Check( titan.GetOffhandWeapon( OFFHAND_LEFT ).HasMod( "energy_field_energy_transfer" ), "Energy Field/Transfer compose" )
    FDRL_Check( titan.GetOffhandWeapon( OFFHAND_ANTIRODEO ).HasMod( "rapid_rearm" ), "Native Rearm upgrade" )
    // NPC fixtures allow only one tactical ability; test Smoke separately.
    titan.TakeOffhandWeapon( OFFHAND_ANTIRODEO )
    titan.GiveOffhandWeapon( "mp_titanability_electric_smoke", OFFHAND_INVENTORY )
    FDRL_MonarchRestore( titan, run )
    FDRL_Check( titan.GetOffhandWeapon( OFFHAND_INVENTORY ).HasMod( "maelstrom" ), "Native Maelstrom upgrade" )
    string mods = EncodeJSON( { items = primary.GetMods() } )
    int maxHealth = titan.GetMaxHealth()
    FDRL_MonarchRestore( titan, run )
    FDRL_ApplyEntityStats( titan, build.ranks, "", build )
    FDRL_Check( mods == EncodeJSON( { items = primary.GetMods() } ) && maxHealth == titan.GetMaxHealth(), "Repeated restore does not duplicate mods or scale twice" )
    FDRL_Check( titan.GetHealth() == healthAfterChassis, "Repeated restore does not give Superior Chassis health again" )
    // Inject the legacy reload asset, then verify refresh strips only that custom step.
    print( "[FDRL-REWORK] Monarch fixture seventh reload step" )
    primary.SetMods( [ "fdrl_monarch_reload_7" ] )
    FDRL_Check( fabs( primary.GetWeaponSettingFloat( eWeaponVar.reload_time ) - reload / 1.7 ) < 0.01, "Final Monarch reload step is +70% baseline rate" )
    FDRL_ApplyEntityStats( titan, build.ranks, "", build )
    FDRL_MonarchRestore(titan,run)
    FDRL_ApplyEntityStats(titan,build.ranks,"",build)
    FDRL_Check(!primary.HasMod("fdrl_monarch_reload_7") && fabs(primary.GetWeaponSettingFloat(eWeaponVar.reload_time)-reload*0.75)<0.01,"Refresh removes old custom reload but keeps native Rapid Rearm")
    FDRL_Check(run.monarch.scaling==0,"Legacy Monarch scaling normalizes to zero")
    FDRL_Check(!("fdrlMoveEffect" in soul.s) && soul.s.fdrlMoveStep==0,"Legacy movement effect is removed")
    run.monarch.owned=[]
    FDRL_MonarchRestore(titan,run)
    int beforeSeed=expect int(run.seed)
    FDRL_Check(run.monarch.owned.len()==9 && FDRL_MonarchAdvance(run,0)==0 && run.seed==beforeSeed,"Pre-owned native/Aegis weapon upgrades are detected and never rolled twice")
    table legacyBody=DecodeJSON(EncodeJSON(FDRL_BodyData(titan)),true)
    legacyBody.flags.fdrlMonarchScaling <- 6
    legacyBody.maxHealth=int(float(titan.GetMaxHealth())*1.6)
    legacyBody.maxShield=int(float(soul.GetShieldHealthMax())*1.6)
    legacyBody.main[0].mods.append("fdrl_monarch_reload_7")
    FDRL_Check(FDRL_BodyDataValid(legacyBody),"Old scaled Monarch body record is supported")
    FDRL_RestoreBodyValues(titan,legacyBody)
    FDRL_Check(titan.GetMaxHealth()==nativeHealth+VANGUARD_CORE8_HEALTH_AMOUNT && soul.GetShieldHealthMax()==nativeShield && titan.GetHealth()==healthAfterChassis && soul.GetShieldHealth()==123,"Old body capacities normalize without healing")
    FDRL_Check(!titan.GetMainWeapons()[0].HasMod("fdrl_monarch_reload_7"),"Old weapon reload scaling never reactivates through body restore")
    FDRL_MonarchReset( run, true )
    FDRL_Check( run.monarch.count == 9, "Cleanup preserves attached run" )
    print( "[FDRL-VERIFY] MONARCH ASSETS PASS native nine upgrades, combined mods, fixed health/shield stats, native reload and idempotent restore" )
    titan.Destroy()
    // Native pilot weapon/tactical modifiers can be checked without spawning an AI player.
    entity fixture = FDTitanTeam_CreateNPC( "titan_atlas_stickybomb", origin, angles, "Pilot weapon fixture" )
    fixture.GiveWeapon( "mp_weapon_rspn101" )
    entity rifle
    foreach ( entity weapon in fixture.GetMainWeapons() ) if ( weapon.GetWeaponClassName() == "mp_weapon_rspn101" ) rifle = weapon
    float pilotReload = rifle.GetWeaponSettingFloat( eWeaponVar.reload_time )
    rifle.SetMods( [ "fdrl_titanless_reload" ] )
    FDRL_Check( fabs( rifle.GetWeaponSettingFloat( eWeaponVar.reload_time ) - pilotReload / 1.5 ) < 0.01, "Titanless +50% reload rate" )
    rifle.SetWeaponPrimaryAmmoCount( 0 )
    rifle.SetWeaponPrimaryClipCount( 3 )
    FDRL_TitanlessWeapon( rifle, false )
    FDRL_Check( rifle.GetWeaponPrimaryAmmoCount() == 0 && rifle.GetWeaponPrimaryClipCount() == 3, "Titanless lower difficulty retains reserve and clip counts" )
    FDRL_TitanlessWeapon( rifle, true )
    FDRL_Check( rifle.GetWeaponPrimaryAmmoCount() == rifle.GetWeaponSettingInt( eWeaponVar.ammo_stockpile_max ) && rifle.GetWeaponPrimaryClipCount() == 3, "Hard+ refills reserves without skipping reload" )
    foreach ( string mod in GetWeaponBurnMods( rifle.GetWeaponClassName() ) ) FDRL_Check( rifle.HasMod( mod ), "Titanless uses native Amped Weapons mods" )
    fixture.TakeOffhandWeapon( OFFHAND_LEFT )
    fixture.GiveOffhandWeapon( "mp_ability_grapple", OFFHAND_LEFT )
    entity tactical = fixture.GetOffhandWeapon( OFFHAND_LEFT )
    float recharge = tactical.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate )
    tactical.SetMods( [ "fdrl_titanless_tactical" ] )
    FDRL_Check( fabs( tactical.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate ) - recharge * 2.0 ) < 0.01, "Titanless twice tactical recharge" )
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
    FDRL_Check( !FDRL_PendingChoice( r ), "Fresh run has no prepared reward" )
    FDRL_Prepare( r, 0 )
    string before = EncodeJSON( r )
    FDRL_Prepare( r, 0 )
    FDRL_Check( before == EncodeJSON( r ), "Retry retains cards, seed, ranks and claims" )
    FDRL_Check( r.reward.cards.len() == 3 && !r.reward.cards.contains( "cash" ), "Three eligible first cards" )
    r.shared.augments = [ "ion_flight", "phase_dash", "dash_reserve", "backup_xo16", "backup_leadwall", "legion_wall" ]
    foreach ( id in r.shared.augments ) FDRL_AssignAbilityKey( r.shared, id )
    r.shared.ranks.magazine = 3
    r.shared.powerReady.ion_flight <- 123.0
    FDRL_SyncBuilds( r )
    FDRL_Check( r.builds.legion.ranks.magazine == 3 && !("ion_flight" in r.builds.northstar.abilityKeys) && r.builds.northstar.abilityKeys.phase_dash==1 && r.builds.ion.powerReady.ion_flight == 123.0, "Shared ranks/timers and compatible acquisition-order keys without gaps" )
    FDRL_Check( !r.builds.northstar.augments.contains( "ion_flight" ) && FDRL_CategoryStep( r.builds.northstar, "Mobility" ) == 2, "Northstar keeps two-only Mobility" )
    FDRL_Check( !r.builds.vanguard.augments.contains( "backup_xo16" ) && !r.builds.ronin.augments.contains( "backup_leadwall" ), "Native backup duplicates inactive" )
    FDRL_Check( FDRL_Usable( "ion_flight", "ion", r.shared ) && !FDRL_OfferEligible( r, "ion", "ion_flight" ), "Ownership and active compatibility are separate" )
    FDRL_Check( FDRL_OfferEligible( r, "legion", "last_stand" ), "Shared ownership leaves other Defense offers open" )
    FDRL_Check( FDRL_POOL.len() == 46 && !FDRL_POOL.contains( "core_reserve" ) && !FDRL_POOL.contains( "afterburner" ), "46 current augment IDs" )
    table totals = { Defense=0, Mobility=0, Firepower=0, Core=0, Pilot=0 }
    foreach ( string id in FDRL_POOL ) totals[FDRL_IsPilotAugment(id) ? "Pilot" : FDRL_Category(id)]++
    FDRL_Check(totals.Defense==10 && totals.Mobility==8 && totals.Firepower==12 && totals.Core==7 && totals.Pilot==9,"46 IDs: category totals 10/8/12/7 plus nine Pilot")
    table other = FDRL_NewRun()
    FDRL_Check( other.shared.augments.len() == 0 && other.shared.ranks.magazine == 0, "New runs and humans are independent" )
    foreach ( string type in FDRL_TYPES )
    {
        array reachable
        table audit = FDRL_NewRun()
        int mobilityCount=0
        foreach ( string id in FDRL_POOL ) if ( FDRL_Category(id)=="Mobility" && FDRL_Usable(id,type,audit.shared) ) mobilityCount++
        FDRL_Check(mobilityCount>=4,"At least four usable Mobility augments: "+type)
        for ( int pass = 0; pass < 3; pass++ )
        {
            foreach ( string id in FDRL_POOL )
            {
                if ( FDRL_OfferEligible( audit, type, id ) )
                {
                    if ( !reachable.contains( id ) ) reachable.append( id )
                    // Prerequisites only: leave mutually exclusive Pilot combos available.
                    if ( [ "legion_wall", "ion_flight" ].contains( id ) && !audit.shared.augments.contains( id ) ) audit.shared.augments.append( id )
                }
            }
        }
        int expected = type == "vanguard" ? 44 : (type == "northstar" || type == "ronin") ? 45 : 46
        // Overdrive and Extended Operation are timed-Core only.
        if ( ![ "ion", "northstar", "ronin", "legion", "brute4" ].contains( type ) ) expected -= 2
        FDRL_Check( reachable.len() == expected, "Eligible pool reachability " + type )
        print( "[FDRL-REWORK] POOL " + type + " reachable=" + reachable.len() + " incompatible=" + ( FDRL_POOL.len() - reachable.len() ) )
    }
    FDRL_Check( FDRL_UpgradePrice() == 200, "Shared point price stays normal during testing" )
    foreach ( int rank in [ 0,1,2,3,4,5 ] )
    {
        FDRL_Check( FDRL_MagazineCapacity( 5, rank ) == [ 5,6,7,8,9,10 ][rank], "Magazine baseline and rounding" )
        FDRL_Check( FDRL_MagazineCapacity( 1, rank, true ) == [ 1,1,2,2,3,3 ][rank], "Scorch points 2/4" )
        FDRL_Check( FDRL_PilotCharges( 1, rank ) == [ 1,1,2,2,3,3 ][rank] && FDRL_PilotCharges( 2, rank ) == [ 2,2,2,3,3,3 ][rank], "Pilot usable throws" )
    }
    FDRL_Check( FDRL_MagazineCapacity( 3, 1 ) == 4, "Nearest-whole half-up rounds" )
    table pick = FDRL_NewRun()
    FDRL_Prepare( pick, 0 )
    pick.reward.active = true
    pick.reward.opening = 99
    string left = expect string( pick.reward.cards[0] )
    string middle = expect string( pick.reward.cards[1] )
    string right = expect string( pick.reward.cards[2] )
    int revision = expect int( pick.reward.revisions[1] )
    FDRL_Check( FDRL_RerollCard( pick, "ion", 1 ), "One free card reroll" )
    FDRL_Check( left == pick.reward.cards[0] && right == pick.reward.cards[2] && middle != pick.reward.cards[1] && pick.reward.revisions[1] == revision + 1, "Only chosen card changes" )
    FDRL_Check( !FDRL_RerollCard( pick, "ion", 1 ), "Used card has no extra allowance" )
    array<string> stale = [ "choose", "0", "1", "ion", "99", "" + revision, middle ]
    FDRL_Check( !FDRL_RewardToken( pick, stale, "ion" ), "Old claims reject replacement revisions" )
    pick.claimed = 0
    FDRL_Check( !FDRL_RerollCard( pick, "ion", 0 ) && !FDRL_PendingChoice( pick ), "Claim closes every card and retry reward" )
    print( "[FDRL-REWORK] MODEL PASS shared state, pools, prices, rounding, card revisions and retry markers" )
}

void function FDRL_Check( var condition, string message )
{
    if ( !condition ) throw "[FDRL-REWORK] FAIL " + message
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
    r.shared.ranks.magazine = 2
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

void function FDRL_InitialCoins(entity player,int wave)
{
    var run=FDRL_Run(player)
    if(run==null || !("initialCoins" in run) || run.initialCoins) return
    // Consume eligibility even for test starts and first joins after wave 1.
    run.initialCoins=true
    if(file.testFinalWaveStart || FDRL_IsResumedMatch()) return
    if(wave!=0 || file.initialGrantClosed || GetGlobalNetBool("FD_waveActive"))
    {
        if(!FDRL_MultiplayerRun()) return
        // Late joiner: start coins plus half of each wave bonus already paid.
        // This replaces the native catch-up added when they connected.
        int coins=FDRL_StartCoins()+file.lateJoinCoins
        SetMoneyForPlayer(player,coins)
        run.cash=GetPlayerMoney(player)
        FDRL_Message(player,"You joined late and received "+coins+" coins to catch up.")
        return
    }
    SetMoneyForPlayer(player,GetPlayerMoney(player)+FDRL_StartCoins())
    run.cash=GetPlayerMoney(player)
}

// Start coins per player: 500 solo and duo, 450 for three, 400 for four.
int function FDRL_StartCoins()
{
    if(!FDRL_MultiplayerRun()) return 500
    int humans=0
    foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA)) if(!player.IsBot()) humans++
    return humans>=4?400:humans==3?450:500
}

// Runs kept on the server for players who left this match.
array function FDRL_AwayRuns()
{
    array runs
    foreach ( uid, live in file.stateByUID )
        if ( live.run != null && !IsValidPlayer( FDRL_PlayerForRun( live.run ) ) ) runs.append( live.run )
    return runs
}

void function FDRL_WavePayoutPaid(int perPlayer)
{
    file.lateJoinCoins+=maxint(0,perPlayer)/2
}
