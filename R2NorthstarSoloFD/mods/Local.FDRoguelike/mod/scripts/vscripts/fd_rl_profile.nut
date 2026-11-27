untyped
globalize_all_functions

const array<string> FDRL_PROFILE_TYPES = [ "ion", "scorch", "northstar", "ronin", "tone", "legion", "vanguard", "archon", "brute4" ]
const float FDRL_PROFILE_COMBAT_INTERVAL = 30.0
const int FDRL_PROFILE_FIELDS_PER_FRAME = 128
array<string> fdrlProfilePaths

array<string> function FDRL_ProfilePaths()
{
    if ( fdrlProfilePaths.len() ) return fdrlProfilePaths
    array<string> paths = FDRL_ProgressionPaths()
    array<string> pilot = [ "name", "suit", "race", "execution", "primary", "primaryAttachment", "primaryMod1", "primaryMod2", "primaryMod3", "secondary", "secondaryMod1", "secondaryMod2", "secondaryMod3", "weapon3", "weapon3Mod1", "weapon3Mod2", "weapon3Mod3", "ordnance", "passive1", "passive2", "skinIndex", "camoIndex", "primarySkinIndex", "primaryCamoIndex", "secondarySkinIndex", "secondaryCamoIndex", "weapon3SkinIndex", "weapon3CamoIndex" ]
    array<string> titan = [ "name", "titanClass", "primaryMod", "special", "antirodeo", "passive1", "passive2", "passive3", "passive4", "passive5", "passive6", "titanExecution", "skinIndex", "camoIndex", "decalIndex", "primarySkinIndex", "primaryCamoIndex", "isPrime", "primeSkinIndex", "primeCamoIndex", "primeDecalIndex", "showArmBadge" ]
    for ( int i = 0; i < NUM_PERSISTENT_PILOT_LOADOUTS; i++ )
        foreach ( string key in pilot ) paths.append( "pilotLoadouts[" + i + "]." + key )
    for ( int i = 0; i < NUM_PERSISTENT_TITAN_LOADOUTS; i++ )
        foreach ( string key in titan ) paths.append( "titanLoadouts[" + i + "]." + key )
    paths.extend( [ "pilotSpawnLoadout.index", "titanSpawnLoadout.index", "factionChoice", "activeCallsignIconIndex", "activeCallingCardIndex" ] )
    fdrlProfilePaths = paths
    return fdrlProfilePaths
}

table function FDRL_EmptyProfile( string identity )
{
    table aegis
    foreach ( string type in FDRL_PROFILE_TYPES ) aegis[type] <- 0
    return { schema = 1, identity = identity, initialized = false, values = [], custom = {}, customXP = {}, selectedCustom = "", aegis = aegis }
}

bool function FDRL_ProfileValid( var data )
{
    try
    {
        if ( typeof data != "table" || data.schema != 1 || typeof data.identity != "string" || data.identity.len() < 1 || data.identity.len() > 80 || typeof data.initialized != "bool" || typeof data.values != "array" || typeof data.custom != "table" || typeof data.aegis != "table" ) return false
        if ( data.values.len() != ( data.initialized ? FDRL_ProfilePaths().len() : 0 ) ) return false
        // Wrap values: this VM incorrectly serializes bare booleans in arrays.
        array<string> paths = FDRL_ProfilePaths()
        foreach ( int index, item in data.values )
        {
            if ( typeof item != "table" || item.len() != 1 || !( "v" in item ) ) return false
            var value = item.v
            if ( !FDRL_ProfileFieldValid( paths[index], value ) ) return false
        }
        foreach ( string type in FDRL_PROFILE_TYPES )
            if ( !( type in data.aegis ) || !["int","float"].contains( typeof data.aegis[type] ) || data.aegis[type] < 0 || data.aegis[type] > 10000000 ) return false
        if ( typeof data.customXP != "table" || typeof data.selectedCustom != "string" ) return false
        if ( "creation" in data && (typeof data.creation!="string" || !["normal","maxed"].contains(expect string(data.creation))) ) return false
        if ( "runReport" in data && !FDRL_RunReportValid(data.runReport) ) return false
        foreach ( key, value in data.customXP ) if ( typeof key != "string" || typeof value != "int" || value < 0 ) return false
        foreach ( key, value in data.custom ) if ( !FDFW_ValidSnapshot( value ) || !value.len() || key != value.fileName ) return false
        if ( data.selectedCustom != "" && !( data.selectedCustom in data.custom ) ) return false
        if ("lobbyEdits" in data)
        {
            if (typeof data.lobbyEdits != "table") return false
            foreach (path, value in data.lobbyEdits)
                if (typeof path != "string" || !FDRL_LobbyLoadoutPath(expect string(path)) ||
                    !FDRL_ProfileFieldValid(expect string(path),value)) return false
        }
        return true
    }
    catch ( ex ) { return false }
}

bool function FDRL_ProfileFieldValid(string path, var value)
{
    string expected = FDRL_ProfileFieldType(path)
    return expected != "" && typeof value == expected && (expected != "string" || value.len() <= 256)
}

bool function FDRL_LobbyLoadoutPath(string path)
{
    return FDRL_ProfilePaths().contains(path) &&
        (path.find("pilotLoadouts[") == 0 || path.find("titanLoadouts[") == 0 ||
         path == "pilotSpawnLoadout.index" || path == "titanSpawnLoadout.index")
}

int function FDRL_ProfileInt( entity player, string path )
{
    #if UI
    if ( GetConVarBool("fd_rl_local_progression") && (!IsFullyConnected() || !fdrlProgressionUIReady) && path in fdrlProfileView )
        return expect int(fdrlProfileView[path])
    #endif
    return player.GetPersistentVarAsInt(path)
}

// Send only changes after an acknowledged full record. The receiver rebuilds
// the complete profile and still verifies the complete file before acknowledging.
table function FDRL_ProfileDelta(table snapshot, table baseline, int serial)
{
    table packet = { deltaBase=serial, identity=snapshot.identity, fields={}, values={} }
    foreach ( key, value in snapshot )
    {
        if ( key == "values" ) continue
        if ( !(key in baseline) || !FDRL_JSONEqual(value,baseline[key]) ) packet.fields[key] <- value
    }
    foreach ( index, value in snapshot.values )
        if ( !FDRL_JSONEqual(value,baseline.values[index]) ) packet.values[string(index)] <- value
    return packet
}

table function FDRL_ExpandProfileDelta(table packet, table baseline, int serial)
{
    if ( packet.deltaBase != serial || !FDRL_ProfileValid(baseline) || packet.identity != baseline.identity )
        throw "Profile delta base mismatch"
    table result = DecodeJSON(EncodeJSON(baseline),true)
    foreach ( key, value in packet.fields )
    {
        if ( key == "values" || key == "identity" || (!(key in result) && !["runReport","lobbyEdits"].contains(expect string(key))) ) throw "Invalid profile delta field"
        result[key] <- value
    }
    foreach ( key, value in packet.values )
    {
        int index = expect string(key).tointeger()
        if ( string(index)!=key || index<0 || index>=result.values.len() ) throw "Invalid profile delta index"
        result.values[index] = value
    }
    if ( !FDRL_ProfileValid(result) ) throw "Invalid rebuilt profile"
    return result
}

int function FDRL_ProfilePlayerLevel( entity player )
{
    #if UI
    if ( GetConVarBool("fd_rl_local_progression") && (!IsFullyConnected() || !fdrlProgressionUIReady) && "xp" in fdrlProfileView )
        return GetLevelForXP(expect int(fdrlProfileView.xp))
    #endif
    return player.GetLevel()
}

int function FDRL_ProfilePlayerGen( entity player )
{
    #if UI
    if ( GetConVarBool("fd_rl_local_progression") && (!IsFullyConnected() || !fdrlProgressionUIReady) && "gen" in fdrlProfileView )
        return expect int(fdrlProfileView.gen)
    #endif
    return player.GetGen()
}

#if SERVER
bool function FDRL_ImmediateCreditsEnabled()
{
    return GAMETYPE == "fd" && GetConVarBool("fd_rl_local_progression")
}

void function FDRL_AwardXPCredits(entity player, int before, int after)
{
    // Restoring persistence never calls this. Pay only XP actually added,
    // including the capped final increment, and save both in the same profile.
    if (!FDRL_ImmediateCreditsEnabled() || !(player in fdrlProfiles.profiles)) return
    int earned = maxint(0, after - before)
    if (earned > 0) { Player_GiveCredits(player, earned); FDRL_ReportEarn(player,"",0,0.0,earned) }
}

void function FDRL_PayMatchCredits()
{
    // Other modes keep their normal payout. FD already paid each XP increment.
    if (!FDRL_ImmediateCreditsEnabled()) AddCreditsForXPGained()
}

var function FDRL_ProfileValue( entity player, string path )
{
    var value = player.GetPersistentVar(path)
    // Native persistence exposes an unset string as null. JSON cannot encode it.
    return value == null ? "" : value
}

struct
{
    table<entity, table> incoming
    table<entity, table> profiles
    table<entity, int> pendingAck
    table<entity, bool> verified
    table<entity, table> committed
    table<entity, int> committedSerial
    table<entity, int> flushing
    table<entity, table> queued
    table<entity, float> nextRoutine
    table<entity, bool> ready
    int serial = 0
} fdrlProfiles

void function FDRL_ProfileServerInit()
{
    AddClientCommandCallback( "fd_rl_profile", FDRL_ProfileReceive )
    AddClientCommandCallback( "fd_rl_profile_missing", FDRL_ProfileMissing )
    AddClientCommandCallback( "fd_rl_profile_ack", FDRL_ProfileAck )
    thread FDRL_ProfileManager()
}

void function FDRL_ProfileRequest( entity player )
{
    if ( player in fdrlProfiles.incoming || player in fdrlProfiles.profiles ) return
    player.EndSignal( "OnDestroy" )
    int token = ++fdrlProfiles.serial
    fdrlProfiles.incoming[player] <- { token = token, chunks = {}, total = 0, complete = false }
    float deadline = Time() + 90.0
    while ( !( player in fdrlProfiles.profiles ) && Time() < deadline )
    {
        ServerToClientStringCommand( player, "fd_rl_profile_request " + token )
        wait 2.0
    }
    if ( !( player in fdrlProfiles.profiles ) )
    {
        print( "[FDRL-PROFILE] LOAD FAILED; player=" + player.GetPlayerName() )
        FDRL_ProfileRefuse( player )
    }
}

// Every player needs a loaded profile before playing. The client reports a
// missing or unreadable profile at once; the 90-second wait is the fallback.
bool function FDRL_ProfileMissing( entity player, array<string> args )
{
    if ( args.len() != 1 || !( player in fdrlProfiles.incoming ) || player in fdrlProfiles.profiles ) return true
    if ( args[0] != string( fdrlProfiles.incoming[player].token ) ) return true
    print( "[FDRL-PROFILE] No profile loaded; player=" + player.GetPlayerName() )
    FDRL_ProfileRefuse( player )
    return true
}

void function FDRL_ProfileRefuse( entity player )
{
    if ( !IsValidPlayer( player ) || player in fdrlProfiles.profiles ) return
    if ( NSIsPlayerLocalPlayer( player ) )
    {
        // The host leaves its own match and is told why in the menu.
        ServerToClientStringCommand( player, "fd_rl_profile_required" )
        return
    }
    NSDisconnectPlayer( player, "Load a profile in Frontier Defense Expanded before joining." )
}

bool function FDRL_ProfileReceive( entity player, array<string> args )
{
    if ( args.len() != 4 || !( player in fdrlProfiles.incoming ) || player in fdrlProfiles.profiles ) return true
    try
    {
        local transfer = fdrlProfiles.incoming[player]
        if(transfer.complete) return true
        int token = args[0].tointeger(), index = args[1].tointeger(), total = args[2].tointeger()
        if ( token != transfer.token || total < 1 || total > 1024 || index < 0 || index >= total || args[3].len() > 400 ) return true
        if ( transfer.total != 0 && transfer.total != total ) return true
        transfer.total = total
        transfer.chunks[index] <- args[3]
        if ( transfer.chunks.len() != total ) return true
        transfer.complete=true
        thread FDRL_ProfileComplete(player,expect table(transfer))
    }
    catch ( ex ) { print("[FDRL-PROFILE] Packet rejected: "+ex) }
    return true
}

void function FDRL_ProfileComplete(entity player, table transfer)
{
    player.EndSignal("OnDestroy")
    // Threads run until their first wait. Yield before heavy work so it does
    // not count against Northstar's per-client network-processing allowance.
    WaitFrame()
    try
    {
        string encoded = ""
        for ( int i = 0; i < transfer.total; i++ ) encoded += expect string( transfer.chunks[i] )
        table profile = DecodeJSON( FDRL_HexDecode( encoded ), true )
        if ( !FDRL_ProfileValid( profile ) ) throw "Invalid local profile payload"
        if ( profile.initialized )
        {
            array<string> paths = FDRL_ProfilePaths()
            for ( int i = 0; i < paths.len(); i++ )
                if ( typeof profile.values[i].v != typeof FDRL_ProfileValue( player, paths[i] ) ) throw "Profile field type mismatch: " + paths[i]
        }
        fdrlProfiles.profiles[player] <- profile
        FDRL_ProfileAttach( player, profile )
    }
    catch ( ex )
    {
        if ( player in fdrlProfiles.profiles ) delete fdrlProfiles.profiles[player]
        print( "[FDRL-PROFILE] REJECTED: " + ex )
        FDRL_Message( player, "Could not load your saved progress. Your saved files were kept." )
    }
}

void function FDRL_ProfileAttach( entity player, table profile )
{
    if ( !profile.initialized )
    {
        // Retain the cosmetic bits while initializing earned gameplay progress.
        table cosmetics
        foreach ( string path in FDRL_ProgressionPaths() )
            if ( FDRL_CosmeticPath( path ) ) cosmetics[path] <- player.GetPersistentVar( path )
        SetPersistentLoadoutsToDefaults( player )
        ResetPlayerProgression( player )
        foreach ( string type in [ "ion", "scorch", "northstar", "ronin", "tone", "legion", "vanguard" ] )
        {
            player.SetPersistentVar( "titanXP[" + type + "]", 0 )
            player.SetPersistentVar( "fdTitanXP[" + type + "]", 0 )
            player.SetPersistentVar( "titanFDUnlockPoints[" + type + "]", 0 )
        }
        foreach ( string path, value in cosmetics ) player.SetPersistentVar( path, value )
        if ("creation" in profile)
        {
            foreach (string path,var value in FDRL_FreshProgression(FDRL_ProfileIsMaxed(profile))) player.SetPersistentVar(path,value)
            player.SetPersistentVar("pilotSpawnLoadout.index",0)
            player.SetPersistentVar("titanSpawnLoadout.index",0)
        }
        player.SetPersistentVar( "unlockedTitanChassis", 127 )
        // Before the first match, save menu edits without initializing earned
        // progression from the native frontend's old/default persistence.
        if ("lobbyEdits" in profile) foreach (path, value in profile.lobbyEdits)
        {
            if (typeof value != typeof FDRL_ProfileValue(player,expect string(path))) throw "First-boot loadout field type mismatch"
            player.SetPersistentVar(expect string(path),value)
        }
    }
    else
    {
        array<string> paths = FDRL_ProfilePaths()
        for ( int i = 0; i < paths.len(); i++ )
        {
            var value = profile.values[i].v
            if ( typeof value != typeof FDRL_ProfileValue( player, paths[i] ) ) throw "Profile field type mismatch: " + paths[i]
            player.SetPersistentVar( paths[i], value )
        }
    }
    // Pilot persistence is complete here. Titan library/spawn setup may yield;
    // notify menus before that work so the editor does not wait for a live spawn.
    thread FDRL_RefreshProfileMenus(player)
    // The local profile owns the whole library, including unselected custom kits.
    // Old framework files remain on disk, but cannot replace this in-memory view.
    if ( !profile.initialized && !profile.custom.len() ) profile.custom = FDRL_DefaultCustomLibrary()
    frameworkPlayerLoadouts.playerLoadouts[player] <- {}
    foreach ( key, value in profile.custom )
    {
        frameworkPersistentTitanLoadout loadout = FDFW_FromSnapshot( value )
        loadout.loadout.ownerPlayer = player
        frameworkPlayerLoadouts.playerLoadouts[player][expect string( key )] <- loadout
    }
    FDFW_RestoreServer( player, profile.selectedCustom == "" ? {} : profile.custom[profile.selectedCustom] )
    SetActivePilotLoadoutIndex(player,GetPersistentSpawnLoadoutIndex(player,"pilot"))
    SetActivePilotLoadout(player)
    SetActiveTitanLoadoutIndex( player, GetPersistentSpawnLoadoutIndex( player, "titan" ) )
    SetActiveTitanLoadout( player )
    player.XPChanged()
    RecalculateHighestTitanFDLevel( player )
    FDRL_ProfileLoaded( player, expect string( profile.identity ) )
    fdrlProfiles.ready[player] <- true
    thread FDRL_ProfileFlush( player )
}

void function FDRL_RefreshProfileMenus(entity player)
{
    player.EndSignal("OnDestroy")
    // The initial native refresh can precede the local-profile import.
    wait 0.5
    Remote_CallFunction_NonReplay(player,"UpdateAllCachedPilotLoadouts")
    Remote_CallFunction_NonReplay(player,"UpdateAllCachedTitanLoadouts")
    ServerToClientStringCommand(player,"fd_rl_profile_ready 1")
}

bool function FDRL_CosmeticPath( string path )
{
    foreach ( string part in [ "Skins", "Decals", "CallingCards", "Callsign", "Executions", "Prime", "Suits" ] ) if ( path.find( part ) != null ) return true
    return false
}

table function FDRL_ProfileCapture( entity player, bool spread = false )
{
    local profile = fdrlProfiles.profiles[player]
    table result = FDRL_EmptyProfile( expect string( profile.identity ) )
    result.initialized = true
    if ("creation" in profile) result.creation <- profile.creation
    foreach ( int index, string path in FDRL_ProfilePaths() )
    {
        if ( spread && index > 0 && index % FDRL_PROFILE_FIELDS_PER_FRAME == 0 ) WaitFrame()
        result.values.append( { v = FDRL_ProfileValue( player, path ) } )
    }
    foreach ( string type in FDRL_PROFILE_TYPES ) result.aegis[type] = profile.aegis[type]
    result.customXP = clone expect table( profile.customXP )
    if("runReport" in profile) result.runReport <- DecodeJSON(EncodeJSON(profile.runReport),true)
    if ( player in frameworkPlayerLoadouts.playerLoadouts )
        foreach ( string key, frameworkPersistentTitanLoadout loadout in frameworkPlayerLoadouts.playerLoadouts[player] ) result.custom[key] <- FDFW_Snapshot( loadout )
    if ( PlayerHasModdedTitanLoadout( player ) ) result.selectedCustom = GetPlayerActiveModdedLoadout( player ).fileName
    return result
}

bool function FDRL_ProfileFlush( entity player, bool spread = false )
{
    if ( !IsValidPlayer( player ) || !( player in fdrlProfiles.profiles ) ) return false
    player.EndSignal( "OnDestroy" )
    // Reserve before collection yields, so routine and boundary requests cannot
    // capture/transfer the same player concurrently.
    while ( player in fdrlProfiles.flushing ) WaitFrame()
    int reservation = ++fdrlProfiles.serial
    fdrlProfiles.flushing[player] <- reservation
    OnThreadEnd( void function() : ( player, reservation )
    { if ( player in fdrlProfiles.flushing && fdrlProfiles.flushing[player] == reservation ) delete fdrlProfiles.flushing[player] } )
    fdrlProfiles.nextRoutine[player] <- Time() + FDRL_PROFILE_COMBAT_INTERVAL
    table snapshot = FDRL_ProfileCapture( player, spread )
    // Reuse this snapshot for the comparison, delta and acknowledged baseline.
    if ( player in fdrlProfiles.committed && player in fdrlProfiles.verified && fdrlProfiles.verified[player] &&
        FDRL_JSONEqual( snapshot, fdrlProfiles.committed[player] ) )
    {
        delete fdrlProfiles.flushing[player]
        return true
    }
    int serial = ++fdrlProfiles.serial
    fdrlProfiles.pendingAck[player] <- serial
    OnThreadEnd( void function() : ( player, serial )
    {
        if ( player in fdrlProfiles.pendingAck && fdrlProfiles.pendingAck[player] == serial ) delete fdrlProfiles.pendingAck[player]
    } )
    fdrlProfiles.verified[player] <- false
    table packet = snapshot
    if ( player in fdrlProfiles.committedSerial )
        packet = FDRL_ProfileDelta(snapshot, fdrlProfiles.committed[player], fdrlProfiles.committedSerial[player])
    string encoded = FDRL_HexEncode( EncodeJSON( packet ) )
    int total = int( ceil( encoded.len() / 400.0 ) )
    for ( int i = 0; i < total; i++ )
    {
        if ( !IsValidPlayer( player ) ) return false
        ServerToClientStringCommand( player, "fd_rl_profile_store " + serial + " " + i + " " + total + " " + encoded.slice( i * 400, minint( encoded.len(), ( i + 1 ) * 400 ) ) )
        // Share the reliable command channel with the HUD/state streams.
        wait 0.05
    }
    float deadline = Time() + 30.0
    while ( IsValidPlayer( player ) && player in fdrlProfiles.pendingAck && Time() < deadline ) WaitFrame()
    if ( player in fdrlProfiles.pendingAck ) delete fdrlProfiles.pendingAck[player]
    bool ok = player in fdrlProfiles.verified && fdrlProfiles.verified[player]
    if ( ok )
    {
        fdrlProfiles.committed[player] <- snapshot
        fdrlProfiles.committedSerial[player] <- serial
    }
    else
    {
        // The receiver may have rejected a stale base. Retry with a full record.
        if ( player in fdrlProfiles.committedSerial ) delete fdrlProfiles.committedSerial[player]
        print("[FDRL-PROFILE] TRANSFER FAILED serial="+serial+"; last verified profile preserved")
        if(IsValidPlayer(player)) FDRL_Message(player,"Permanent progress could not be saved. Stay in the match and retry saving.")
    }
    delete fdrlProfiles.flushing[player]
    return ok
}

bool function FDRL_ProfileFlushCurrent( entity player )
{
    // Native combat/summary callbacks may earn XP while a paced write is in
    // flight. Exit only when the latest state matches an acknowledged record.
    for ( int attempt = 0; attempt < 4; attempt++ )
    {
        if ( !IsValidPlayer(player) || !(player in fdrlProfiles.profiles) ) return false
        if ( !FDRL_ProfileFlush(player) ) return false
        // Exit alone needs a coherent fresh check after transport. Routine saves
        // use the paced collection and leave newer earnings for the next batch.
        if ( player in fdrlProfiles.committed && player in fdrlProfiles.verified && fdrlProfiles.verified[player] &&
            FDRL_JSONEqual(FDRL_ProfileCapture(player),fdrlProfiles.committed[player]) ) return true
    }
    return false
}

bool function FDRL_ProfileAck( entity player, array<string> args )
{
    if ( args.len() != 2 || !( player in fdrlProfiles.pendingAck ) ) return true
    if ( args[0] != string( fdrlProfiles.pendingAck[player] ) ) return true
    fdrlProfiles.verified[player] <- args[1] == "1"
    delete fdrlProfiles.pendingAck[player]
    return true
}

void function FDRL_ProfileManager()
{
    while ( true )
    {
        wait 0.5
        foreach ( entity player, profile in clone fdrlProfiles.profiles )
        {
            if ( !IsValidPlayer( player ) )
            {
                delete fdrlProfiles.profiles[player]
                if ( player in fdrlProfiles.ready ) delete fdrlProfiles.ready[player]
                if ( player in fdrlProfiles.nextRoutine ) delete fdrlProfiles.nextRoutine[player]
                continue
            }
            if ( player in fdrlProfiles.flushing || player in fdrlProfiles.queued ) continue
            if ( !( player in fdrlProfiles.nextRoutine ) || Time() >= fdrlProfiles.nextRoutine[player] )
                FDRL_ProfileQueue( player, true )
        }
    }
}

void function FDRL_ProfileQueue( entity player, bool spread = false )
{
    if ( !IsValidPlayer( player ) || !( player in fdrlProfiles.profiles ) ) return
    if ( player in fdrlProfiles.queued )
    {
        // A wave result during paced collection must get a fresh coherent save.
        if ( !spread ) { fdrlProfiles.queued[player].revision++; fdrlProfiles.queued[player].spread = false }
        return
    }
    table request = { revision = 0, spread = spread }
    fdrlProfiles.queued[player] <- request
    thread FDRL_ProfileQueuedWrite( player, request )
}

// Native setters call this only after validation and child-property resets.
// Loadout edits must not wait for the routine statistics batch.
void function FDRL_ProfileLoadoutChanged(entity player)
{
    if (GAMETYPE != "fd" || !GetConVarBool("fd_rl_local_progression") || !(player in fdrlProfiles.ready)) return
    FDRL_ProfileQueue(player)
}

void function FDRL_ProfileQueuedWrite( entity player, table request )
{
    player.EndSignal( "OnDestroy" )
    OnThreadEnd( void function() : ( player )
    { if ( player in fdrlProfiles.queued ) delete fdrlProfiles.queued[player] } )
    // Combine same-frame wave/summary requests. If a write is already active,
    // the flush waits and then captures the latest state once.
    WaitFrame()
    int failures = 0
    while ( true )
    {
        int revision = expect int( request.revision )
        if (!FDRL_ProfileFlush(player,expect bool(request.spread)))
        {
            if (request.spread || ++failures >= 3) return
            wait 1.0
            continue
        }
        failures = 0
        if (revision == request.revision) return
    }
}

int function FDRL_EarnedAegisRank( entity player, string type )
{
    if ( !( player in fdrlProfiles.profiles ) ) return 1
    return FD_TitanGetLevelForXP( "ion", int( floor( FDRL_Number( fdrlProfiles.profiles[player].aegis[type] ) + 0.00001 ) ) )
}

int function FDRL_ServerAegisXP( entity player, string type )
{
    return int( floor( FDRL_ServerAegisExactXP( player, type ) + 0.00001 ) )
}

float function FDRL_ServerAegisExactXP( entity player, string type )
{
    if ( !( player in fdrlProfiles.profiles ) || !( type in fdrlProfiles.profiles[player].aegis ) ) return 0.0
    return FDRL_Number( fdrlProfiles.profiles[player].aegis[type] )
}

void function FDRL_AddAegisXP( entity player, string type, float amount )
{
    if ( amount <= 0.0 || !( player in fdrlProfiles.profiles ) ) return
    local profile = fdrlProfiles.profiles[player]
    float previous = FDRL_Number( profile.aegis[type] )
    int before = FD_TitanGetLevelForXP( "ion", int( floor( previous + 0.00001 ) ) )
    profile.aegis[type] = min( FDRL_Number( FD_TitanGetMaxXP( "ion" ) ), previous + amount )
    int after = FDRL_EarnedAegisRank( player, type )
    FDRL_ReportEarn(player,type,0,FDRL_Number(profile.aegis[type])-previous)
    if ( !["archon","brute4"].contains( type ) )
    {
        player.SetPersistentVar( "fdTitanXP[" + type + "]", FDRL_ServerAegisXP( player, type ) )
        if ( after > before && ProgressionEnabledForPlayer( player ) ) AwardRandomItemsForFDTitanLevels( player, type, before, after )
    }
    if ( after > before ) FDRL_Message( player, type + " earned Aegis rank " + after + ". Applies to new drops." )
}
#endif

#if CLIENT
struct
{
    bool exporting = false
    int storeSerial = -1
    int storeTotal = 0
    table chunks
    int committedSerial = -1
    table committed
} fdrlLocalProfile

void function FDRL_ProfileClientInit()
{
    AddServerToClientStringCommandCallback( "fd_rl_profile_request", FDRL_LocalProfileRequest )
    AddServerToClientStringCommandCallback( "fd_rl_profile_required", void function( array<string> args ) { RunUIScript( "FDRL_ProfileRequiredReturn" ) } )
    AddServerToClientStringCommandCallback( "fd_rl_profile_store", FDRL_LocalProfileStore )
    AddServerToClientStringCommandCallback( "fd_rl_profile_ready", FDRL_ProfileReadyCommand )
}

void function FDRL_ProfileReadyCommand(array<string> args)
{
    if(args.len()!=1 || args[0]!="1") return
    print("[FDRL-PROFILE] Pilot cache replication refresh requested")
    FDRL_ProfileMenusReady()
    RunUIScript("FDRL_ProfileMenusReady")
}

void function FDRL_LocalProfileRequest( array<string> args )
{
    if ( args.len() != 1 || fdrlLocalProfile.exporting ) return
    thread FDRL_LocalProfileExport( args[0] )
}

void function FDRL_LocalProfileExport( string token )
{
    fdrlLocalProfile.exporting = true
    OnThreadEnd( void function() { fdrlLocalProfile.exporting = false } )
    if (!FDRL_ProfileSlotValid(GetConVarString("fd_rl_profile_slot"))) { FDRL_LocalProfileUnavailable(token,"Choose a profile before joining"); return }
    table loaded = FDRL_StoreLoad( "profile" )
    if ( !loaded.ok ) { FDRL_LocalProfileUnavailable(token,"Local file load failed; no reset"); return }
    if ( loaded.absent )
    {
        FDRL_LocalProfileUnavailable(token,"Selected profile is missing; choose a profile in the FD menu")
        return
    }
    if ( !FDRL_ProfileValid( loaded.payload ) ) { FDRL_LocalProfileUnavailable(token,"Invalid existing profile; preserved"); return }
    if ( !loaded.payload.initialized && !loaded.payload.custom.len() ) loaded.payload.custom = FDRL_DefaultCustomLibrary()
    waitthread FDRL_ApplyLocalLoadouts(FDRL_HexEncode(EncodeJSON(loaded.payload)))
    RunUIScript("FDRL_ApplyProfileUI",FDRL_HexEncode(EncodeJSON(loaded.payload)))
    FDRL_SetLocalAegis( FDRL_HexEncode( EncodeJSON( loaded.payload.aegis ) ) )
    FDRL_ApplyLocalCustomXP( FDRL_HexEncode( EncodeJSON( loaded.payload.customXP ) ) )
    RunUIScript( "FDRL_ApplyLocalCustomXP", FDRL_HexEncode( EncodeJSON( loaded.payload.customXP ) ) )
    RunUIScript( "FDRL_SetLocalAegis", FDRL_HexEncode( EncodeJSON( loaded.payload.aegis ) ) )
    string encoded = FDRL_HexEncode( EncodeJSON( loaded.payload ) )
    int total = int( ceil( encoded.len() / 400.0 ) )
    entity player = GetLocalClientPlayer()
    if ( !IsValid( player ) ) return
    bool progression=!FDRL_ProfileIsMaxed(expect table(loaded.payload))
    player.ClientCommand( "ns_progression " + (progression ? "1" : "0") )
    Progression_SetPreference( progression )
    for ( int i = 0; i < total; i++ )
    {
        if ( !IsValid( player ) ) return
        player.ClientCommand( "fd_rl_profile " + token + " " + i + " " + total + " " + encoded.slice( i * 400, minint( encoded.len(), ( i + 1 ) * 400 ) ) )
        // A restored profile is much larger than the first-boot request. Stay
        // below Northstar's client string-command limit, including normal input.
        wait 0.05
    }
}

// No profile is loaded, so this player cannot play. Saved files are never changed.
void function FDRL_LocalProfileUnavailable( string token, string reason )
{
    print( "[FDRL-PROFILE] " + reason )
    entity player = GetLocalClientPlayer()
    if ( IsValid( player ) ) player.ClientCommand( "fd_rl_profile_missing " + token )
}

void function FDRL_LocalProfileStore( array<string> args )
{
    if ( args.len() != 4 ) return
    try
    {
        int serial = args[0].tointeger(), index = args[1].tointeger(), total = args[2].tointeger()
        if ( serial < fdrlLocalProfile.storeSerial || total < 1 || total > 1024 || index < 0 || index >= total || args[3].len() > 400 ) return
        if ( serial != fdrlLocalProfile.storeSerial ) { fdrlLocalProfile.storeSerial = serial; fdrlLocalProfile.storeTotal = total; fdrlLocalProfile.chunks.clear() }
        if ( total != fdrlLocalProfile.storeTotal ) return
        fdrlLocalProfile.chunks[index] <- args[3]
        if ( fdrlLocalProfile.chunks.len() != total ) return
        string encoded = ""
        for ( int i = 0; i < total; i++ ) encoded += expect string( fdrlLocalProfile.chunks[i] )
        fdrlLocalProfile.chunks.clear()
        thread FDRL_LocalProfileCommitEncoded( serial, encoded )
    }
    catch ( ex ) { print( "[FDRL-PROFILE] Store packet rejected: " + ex ) }
}

void function FDRL_LocalProfileCommitEncoded(int serial, string encoded)
{
    WaitFrame()
    try { waitthread FDRL_LocalProfileCommit(serial,DecodeJSON(FDRL_HexDecode(encoded),true)) }
    catch(ex)
    {
        print("[FDRL-PROFILE] Received profile rejected: "+ex)
        entity player=GetLocalClientPlayer()
        if(IsValid(player)) player.ClientCommand("fd_rl_profile_ack "+serial+" 0")
    }
}

void function FDRL_LocalProfileCommit( int serial, table snapshot )
{
    if ( "deltaBase" in snapshot )
        snapshot = FDRL_ExpandProfileDelta(snapshot,fdrlLocalProfile.committed,fdrlLocalProfile.committedSerial)
    if ( !FDRL_ProfileValid(snapshot) ) throw "Invalid received profile"
    table baseline = DecodeJSON(EncodeJSON(snapshot),true)
    snapshot.customXP = clone FrameworkModdedXP.xpTable
    bool ok = FDRL_ProfileValid( snapshot ) && FDRL_StoreSave( "profile", expect string( snapshot.identity ), snapshot )
    if ( ok )
    {
        fdrlLocalProfile.committed = baseline
        fdrlLocalProfile.committedSerial = serial
        FDRL_SetLocalAegis( FDRL_HexEncode( EncodeJSON( snapshot.aegis ) ) )
        RunUIScript( "FDRL_SetLocalAegis", FDRL_HexEncode( EncodeJSON( snapshot.aegis ) ) )
        RunUIScript("FDRL_SetProfileView",FDRL_HexEncode(EncodeJSON(snapshot)))
    }
    entity player = GetLocalClientPlayer()
    if ( IsValid( player ) ) player.ClientCommand( "fd_rl_profile_ack " + serial + " " + ( ok ? "1" : "0" ) )
}
#endif

#if UI
struct
{
    bool committing = false
    bool applying = false
    array<string> slots
    table revisions
    int serial = 0
    bool ready = false
    string error = ""
} fdrlLobbyProfile

bool function FDRL_LobbySavePending() { return fdrlLobbyProfile.committing || fdrlLobbyProfile.slots.len() > 0 }
bool function FDRL_LobbyApplying() { return fdrlLobbyProfile.applying }
void function FDRL_ApplySelectedProfile(table profile)
{
    fdrlLobbyProfile.ready=false
    fdrlProgressionUIReady=false
    fdrlPilotUIReady=false
    fdrlTitanUIReady=false
    fdrlPilotCacheReady=null
    fdrlTitanCacheReady=null
    fdrlPilotCacheSerial++
    FDRL_ClearSessionUI()
    waitthread FDRL_ApplyLocalLoadouts(FDRL_HexEncode(EncodeJSON(profile)))
    FDRL_ApplyLocalCustomXP(FDRL_HexEncode(EncodeJSON(profile.customXP)))
    fdrlLobbyProfile.error=""
    fdrlLobbyProfile.ready=true
}
bool function FDRL_LobbyProfileReady() { return fdrlLobbyProfile.ready && !fdrlLobbyProfile.applying }
bool function FDRL_LobbySaveRetryAvailable() { return fdrlLobbyProfile.error!="" && fdrlLobbyProfile.slots.len()>0 && !fdrlLobbyProfile.committing }
int function FDRL_ProfileViewInt(string path) { return path in fdrlProfileView ? expect int(fdrlProfileView[path]) : 0 }
string function FDRL_LobbySaveStatus()
{
    if ( fdrlLobbyProfile.error != "" ) return fdrlLobbyProfile.error
    if ( !FDRL_LobbyProfileReady() ) return "Reading saved loadouts..."
    if ( FDRL_LobbySavePending() ) return "Saving loadouts..."
    return "Loadouts saved"
}
void function FDRL_RetryLobbySave()
{
    if ( !fdrlLobbyProfile.committing && fdrlLobbyProfile.slots.len() ) thread FDRL_CommitLobbyEdits()
}

void function FDRL_ProfileUIInit() { thread FDRL_LoadProfileAegisUI(); thread FDRL_PilotConnectionWatch() }

bool fdrlProfileRequiredShown = false
// No profile is loaded: leave the match, then explain in the menu.
void function FDRL_ProfileRequiredReturn()
{
    // RunUIScript arrives without the UI environment that menus and dialogs need.
    var returnUI = FDRL_ProfileRequiredReturnUI.bindenv( getroottable() )
    returnUI()
}

void function FDRL_ProfileRequiredReturnUI()
{
    if ( fdrlProfileRequiredShown ) return
    fdrlProfileRequiredShown = true
    FDSolo_ReturnToMainMenu()
    thread FDRL_ProfileRequiredNotice()
}

void function FDRL_ProfileRequiredNotice()
{
    while ( IsConnected() ) WaitFrame()
    wait 1.0
    fdrlProfileRequiredShown = false
    DialogData data
    data.header = "PROFILE NEEDED"
    data.message = "Load or create a profile in Frontier Defense Expanded before playing."
    AddDialogButton( data, "#OK" )
    OpenDialog( data )
}
void function FDRL_PilotConnectionWatch()
{
    bool connected=false
    while(true)
    {
        bool current=IsFullyConnected()
        if(connected && !current) { fdrlProgressionUIReady=false; fdrlPilotCacheReady=null; fdrlPilotUIReady=false; fdrlTitanCacheReady=null; fdrlTitanUIReady=false; fdrlPilotCacheSerial++ }
        connected=current
        wait 0.1
    }
}
void function FDRL_LoadProfileAegisUI()
{
    WaitFrame()
    if ( !GetConVarBool( "fd_rl_local_progression" ) ) return
    OnThreadEnd(void function()
    {
        if(!fdrlLobbyProfile.ready && fdrlLobbyProfile.error=="")
            fdrlLobbyProfile.error="Could not load your saved loadouts. Restart and try again; your saved files were kept."
    })
    if (!FDRL_ProfilesInitialize()) { fdrlLobbyProfile.error=FDRL_ProfileSelectionError(); return }
    if (FDRL_ProfileNeedsChoice())
    {
        waitthread FDRL_ApplyLocalLoadouts(FDRL_HexEncode(EncodeJSON(FDRL_EmptyProfile("lobby_defaults"))))
        fdrlLobbyProfile.ready=true
        thread FDRL_FirstProfileChoice()
        return
    }
    table loaded = FDRL_StoreLoad( "profile" )
    if ( !loaded.ok ) { fdrlLobbyProfile.error = "Saved loadouts could not be read. Existing files were kept."; return }
    if ( loaded.ok && !loaded.absent )
    {
        waitthread FDRL_ApplyLocalLoadouts(FDRL_HexEncode(EncodeJSON(loaded.payload)))
        FDRL_SetLocalAegis( FDRL_HexEncode( EncodeJSON( loaded.payload.aegis ) ) )
        FDRL_ApplyLocalCustomXP( FDRL_HexEncode( EncodeJSON( loaded.payload.customXP ) ) )
    }
    else if (loaded.ok && loaded.absent)
    { fdrlLobbyProfile.error="Your selected profile is missing. Choose another profile; your saved files were kept."; return }
    fdrlLobbyProfile.ready = true
}

// Lobby edits commit separately from the team run. Match edits are captured by
// the server's verified save-on-change queue.
void function FDRL_ProfileLoadoutEdited( string type, int index, string property, string value )
{
    if ( !GetConVarBool( "fd_rl_local_progression" ) || IsFullyConnected() || fdrlLobbyProfile.applying || !FDRL_ProfilesReady() ) return
    if ( ![ "pilot", "titan" ].contains(type) || index < 0 || index >= 10 ) return
    string slot = type + "Loadouts[" + index + "]."
    FDRL_QueueLobbySlot(slot)
}

void function FDRL_ProfileLibraryEdited()
{
    if ( !GetConVarBool("fd_rl_local_progression") || IsFullyConnected() || fdrlLobbyProfile.applying || !FDRL_ProfilesReady() ) return
    FDRL_QueueLobbySlot("library")
}

void function FDRL_QueueLobbySlot(string slot)
{
    if (!fdrlLobbyProfile.slots.contains(slot)) fdrlLobbyProfile.slots.append(slot)
    fdrlLobbyProfile.revisions[slot] <- ++fdrlLobbyProfile.serial
    if (!fdrlLobbyProfile.committing) thread FDRL_CommitLobbyEdits()
}

void function FDRL_CommitLobbyEdits()
{
    fdrlLobbyProfile.committing = true
    fdrlLobbyProfile.error = ""
    OnThreadEnd(void function()
    {
        fdrlLobbyProfile.committing = false
        if (fdrlLobbyProfile.slots.len() && !IsConnected() && fdrlLobbyProfile.error=="")
            fdrlLobbyProfile.error="Your loadout changes are not saved yet. Choose Retry Save."
    })
    int failures = 0
    while ( fdrlLobbyProfile.slots.len() && !IsFullyConnected() )
    {
        // Read after native validation and child-property resets have finished.
        WaitFrame()
        table loaded = FDRL_StoreLoad( "profile" )
        if (!loaded.ok)
        {
            fdrlLobbyProfile.error = "Could not read your saved loadouts. Choose Retry Save."
            print("[FDRL-PROFILE] LOBBY READ FAILED; edits remain pending")
            return
        }
        // Keep dirty slots protected while the asynchronous read yields.
        array<string> slots = clone fdrlLobbyProfile.slots
        table revisions = clone fdrlLobbyProfile.revisions
        if (loaded.absent) { fdrlLobbyProfile.error="Your selected profile is missing. Choose another profile; your saved files were kept."; return }
        local profile = loaded.payload
        if (!profile.initialized && !("lobbyEdits" in profile)) profile.lobbyEdits <- {}
        array<string> paths = FDRL_ProfilePaths()
        foreach ( string slot in slots )
        {
            if ( slot == "library" ) continue
            int loadoutIndex = slot.slice(slot.find("[")+1,slot.find("]")).tointeger()
            foreach ( int index, string path in paths )
            {
                if ( path.find(slot) != 0 ) continue
                string property = path.slice(slot.len())
                string value = slot.find("pilot") == 0 ? GetPilotLoadoutValue(GetCachedPilotLoadout(loadoutIndex),property) : FDRL_TitanProfileField(GetCachedTitanLoadout(loadoutIndex),property)
                // Some frontend defaults (notably execution) are unset until
                // native persistence initializes. Keep the server's valid default.
                if (!profile.initialized && value == "" && ["execution","titanExecution"].contains(property)) continue
                string fieldType = FDRL_ProfileFieldType(path)
                var stored = fieldType == "int" ? value.tointeger() : fieldType == "bool" ? value == "1" || value == "true" : value
                if (profile.initialized) profile.values[index].v = stored
                else profile.lobbyEdits[path] <- stored
            }
        }
        profile.custom.clear()
        foreach ( string key, frameworkPersistentTitanLoadout loadout in clientframeworkPersistentTitanLoadouts.loadouts ) profile.custom[key] <- FDFW_Snapshot( loadout )
        profile.selectedCustom = clientframeworkPersistentTitanLoadouts.moddedLoadoutIndex
        if (profile.initialized)
        {
            profile.values[paths.find("pilotSpawnLoadout.index")].v=uiGlobal.pilotSpawnLoadoutIndex
            profile.values[paths.find("titanSpawnLoadout.index")].v=uiGlobal.titanSpawnLoadoutIndex
        }
        else
        {
            profile.lobbyEdits["pilotSpawnLoadout.index"] <- uiGlobal.pilotSpawnLoadoutIndex
            profile.lobbyEdits["titanSpawnLoadout.index"] <- uiGlobal.titanSpawnLoadoutIndex
        }
        if (profile.initialized) profile.customXP = clone FrameworkModdedXP.xpTable
        else if (!FDRL_ProfileIsMaxed(expect table(profile))) profile.customXP = {}
        if ( !FDRL_ProfileValid( profile ) || !FDRL_StoreSave( "profile", expect string( profile.identity ), expect table( profile ) ) )
        {
            fdrlLobbyProfile.error = "Your loadout changes are not saved yet. Choose Retry Save before starting a match."
            print( "[FDRL-PROFILE] LOBBY EDIT SAVE FAILED; edits remain pending; existing backup preserved" )
            if (++failures < 3) { wait 1.0; continue }
            DialogData dialog
            dialog.header = "LOADOUT SAVE FAILED"
            dialog.message = "Your changes are not saved yet. Choose Retry Save; your previous save was kept."
            AddDialogButton(dialog,"#OK")
            OpenDialog(dialog)
            return
        }
        failures = 0
        fdrlLobbyProfile.error = ""
        // A newer edit made during the disk write still needs another snapshot.
        foreach ( string slot in slots )
            if ( slot in fdrlLobbyProfile.revisions && slot in revisions && fdrlLobbyProfile.revisions[slot] == revisions[slot] )
            {
                fdrlLobbyProfile.slots.fastremovebyvalue(slot)
                delete fdrlLobbyProfile.revisions[slot]
            }
        FDRL_SetProfileView(FDRL_HexEncode(EncodeJSON(profile)))
    }
}

void function FDRL_ApplyProfileUI(string encoded) { thread FDRL_ApplyLocalLoadouts(encoded) }
#endif

table function FDRL_DefaultCustomLibrary()
{
    table result
    foreach ( int index, string type in ["#DEFAULT_TITAN_1","#DEFAULT_TITAN_6"] )
    {
        frameworkPersistentTitanLoadout loadout=FDFW_DefaultLoadout(type)
        loadout.fileName="T_LOADOUT_"+index+".json"
        loadout.loadout.frameworkLoadoutRef=loadout.fileName
        loadout.loadoutName=index==0?"Archon":"Brute4"
        result[loadout.fileName] <- FDFW_Snapshot(loadout)
    }
    return result
}

#if CLIENT || UI
table fdrlProfileView
entity fdrlPilotCacheReady = null
bool fdrlPilotUIReady = false
entity fdrlTitanCacheReady = null
bool fdrlTitanUIReady = false
bool fdrlProgressionUIReady = false

int fdrlPilotCacheSerial = 0
string fdrlPilotCacheMismatch = ""

bool function FDRL_PilotMenuReady(entity player)
{
    #if UI
        return IsFullyConnected() && fdrlPilotUIReady
    #else
        return IsValid(player) && fdrlPilotCacheReady==player
    #endif
}

string function FDRL_PilotMenuPendingField() { return fdrlPilotCacheMismatch }

void function FDRL_ProfileMenusReady()
{
    fdrlPilotCacheReady = null
    fdrlPilotUIReady = false
    fdrlTitanCacheReady = null
    fdrlTitanUIReady = false
    fdrlPilotCacheMismatch = ""
    fdrlPilotCacheSerial++
    thread FDRL_WaitProgressionReplication(fdrlPilotCacheSerial)
    thread FDRL_WaitPilotMenuReplication(fdrlPilotCacheSerial)
}

bool function FDRL_PilotProfileReplicated(entity player)
{
    if(player.GetPersistentVar("pilotLoadouts[0].primary") == null) return false
    int fields = 0
    foreach(string path, var value in fdrlProfileView)
    {
        if(path.find("pilotLoadouts[") != 0 && path != "pilotSpawnLoadout.index") continue
        // Native validation can normalize invalid/unused child mod slots. Match
        // the imported loadout identity and equipment, then let native caches
        // supply the complete validated loadout, including those child fields.
        if(path.find("pilotLoadouts[")==0 && !["name","suit","primary","secondary","weapon3","ordnance","passive1","passive2"].contains(path.slice(path.find("]")+2))) continue
        if(string(player.GetPersistentVar(path)) != string(value)) { fdrlPilotCacheMismatch=path; return false }
        if(++fields % 64 == 0) WaitFrame()
        if(!IsValid(player)) return false
    }
    return true
}

bool function FDRL_TitanProfileReplicated(entity player)
{
    if(player.GetPersistentVar("titanLoadouts[0].titanClass") == null) return false
    foreach(string path, var value in fdrlProfileView)
    {
        if(path.find("titanLoadouts[") != 0 && path != "titanSpawnLoadout.index") continue
        // Ignore native-normalized cosmetic/unused children when releasing the cache.
        if(path.find("titanLoadouts[")==0 && !["name","titanClass","passive1","passive2","passive3","passive4","passive5","passive6"].contains(path.slice(path.find("]")+2))) continue
        if(string(player.GetPersistentVar(path)) != string(value)) return false
    }
    return true
}

void function FDRL_WaitPilotMenuReplication(int serial)
{
    #if UI
        entity player = GetUIPlayer()
    #else
        entity player = GetLocalClientPlayer()
    #endif
    if(!IsValid(player)) return
    #if CLIENT
        player.EndSignal("OnDestroy")
    #endif
    float deadline = Time()+30.0
    while(serial == fdrlPilotCacheSerial && Time()<deadline)
    {
        #if UI
            player=GetUIPlayer()
            if(!IsFullyConnected() || !IsValid(player)) { wait 0.2; continue }
        #endif
        if(!IsValid(player)) return
        if(!fdrlPilotUIReady && FDRL_PilotProfileReplicated(player))
        {
            if(serial != fdrlPilotCacheSerial) return
            fdrlPilotCacheReady = player
            fdrlPilotUIReady = true
            UpdateAllCachedPilotLoadouts()
            #if UI
                uiGlobal.pilotSpawnLoadoutIndex = GetPersistentSpawnLoadoutIndex(player,"pilot")
                FDRL_RepaintPilotMenu()
            #endif
            print("[FDRL-PROFILE] Pilot cache replication ready")
        }
        if(!fdrlTitanUIReady && FDRL_TitanProfileReplicated(player))
        {
            fdrlTitanCacheReady = player
            fdrlTitanUIReady = true
            UpdateAllCachedTitanLoadouts()
            #if UI
                uiGlobal.titanSpawnLoadoutIndex = GetPersistentSpawnLoadoutIndex(player,"titan")
                UpdateEditTitanLoadoutsMenu()
                UpdateTitanLoadoutsMenu()
            #endif
            print("[FDRL-PROFILE] Titan cache replication ready")
        }
        if(fdrlPilotUIReady && fdrlTitanUIReady) return
        wait 0.2
    }
    if(serial == fdrlPilotCacheSerial) print("[FDRL-PROFILE] Loadout cache replication timed out; pilot="+fdrlPilotUIReady+" titan="+fdrlTitanUIReady+" field="+fdrlPilotCacheMismatch+"; saved cache retained")
}

#if UI
int function FDRL_PilotMenuIndex(entity player)
{
    if (GetConVarBool("fd_rl_local_progression") && (!IsFullyConnected() || !fdrlPilotUIReady) && "pilotSpawnLoadout.index" in fdrlProfileView)
        return expect int(fdrlProfileView["pilotSpawnLoadout.index"])
    return GetPersistentSpawnLoadoutIndex(player,"pilot")
}

int function FDRL_TitanMenuIndex(entity player)
{
    if(GetConVarBool("fd_rl_local_progression") && (!IsFullyConnected() || !fdrlTitanUIReady))
    {
        if(PlayerHasModdedTitanLoadout()) return GetModdedLoadoutNameIndex(GetCurrentModdedPersistentTitanLoadoutIndex())+FRAMEWORK_TITAN_OFFSET
        if("titanSpawnLoadout.index" in fdrlProfileView) return expect int(fdrlProfileView["titanSpawnLoadout.index"])
    }
    return GetPersistentSpawnLoadoutIndex(player,"titan")
}
#endif

bool function FDRL_RestorePilotMenuCache(int index)
{
    if (!GetConVarBool("fd_rl_local_progression")) return false
    #if UI
        if (IsFullyConnected() && fdrlPilotUIReady) return false
    #elseif CLIENT
        if (IsConnected() && fdrlPilotCacheReady == GetLocalClientPlayer()) return false
    #endif
    string slot = "pilotLoadouts[" + index + "]."
    #if UI
        // A native refresh must not erase a menu edit waiting for its save.
        if (fdrlLobbyProfile.slots.contains(slot))
        {
            if (!IsFullyConnected() && !fdrlLobbyProfile.committing) thread FDRL_CommitLobbyEdits()
            return true
        }
    #endif
    if (!(slot + "primary" in fdrlProfileView)) return false
    foreach (string path, var value in fdrlProfileView)
        if (path.find(slot) == 0)
            SetPilotLoadoutValue(shGlobal.cachedPilotLoadouts[index],path.slice(slot.len()),string(value))
    UpdateDerivedPilotLoadoutData(shGlobal.cachedPilotLoadouts[index])
    return true
}

bool function FDRL_RestoreTitanMenuCache(int index)
{
    if(!GetConVarBool("fd_rl_local_progression")) return false
    #if UI
        if(IsFullyConnected() && fdrlTitanUIReady) return false
    #elseif CLIENT
        if(IsConnected() && fdrlTitanCacheReady==GetLocalClientPlayer()) return false
    #endif
    string slot="titanLoadouts["+index+"]."
    #if UI
        if(fdrlLobbyProfile.slots.contains(slot))
        {
            if(!IsFullyConnected() && !fdrlLobbyProfile.committing) thread FDRL_CommitLobbyEdits()
            return true
        }
    #endif
    if(!(slot+"titanClass" in fdrlProfileView)) return false
    foreach(string path,var value in fdrlProfileView)
        if(path.find(slot)==0) FDRL_SetTitanProfileField(shGlobal.cachedTitanLoadouts[index],path.slice(slot.len()),typeof value=="bool"?(value?"1":"0"):string(value))
    FDRL_DeriveLocalTitan(shGlobal.cachedTitanLoadouts[index])
    return true
}

string function FDRL_TitanProfileField(TitanLoadoutDef loadout, string property)
{
    // The upstream string getter omits this native integer field.
    return property == "showArmBadge" ? string(loadout.showArmBadge) : GetTitanLoadoutValue(loadout,property)
}

void function FDRL_SetTitanProfileField(TitanLoadoutDef loadout, string property, string value)
{
    // Chassis is read-only in the native editor's setter, but restore owns it.
    if(property=="titanClass") loadout.titanClass=value
    else SetTitanLoadoutValue(loadout,property,value)
}

void function FDRL_DeriveLocalTitan(TitanLoadoutDef loadout)
{
    // Frontend restoration runs before player settings are precached. Derive
    // from the same native table rather than querying an unloaded set file.
    TitanLoadoutDef ornull base = GetTitanLoadoutForColumn("titanRef",loadout.titanClass)
    if(base==null) throw "Unknown native Titan class in local profile"
    expect TitanLoadoutDef(base)
    loadout.setFile=(["titan_is_prime","1","true"].contains(loadout.isPrime)) ? GetPrimeTitanSetFileFromNonPrimeSetFile(base.setFile) : base.setFile
    loadout.primeTitanRef=base.primeTitanRef
    loadout.primary=base.primary
    loadout.melee=base.melee
    loadout.ordnance=base.ordnance
    loadout.coreAbility=base.coreAbility
    loadout.primaryMods=[loadout.primaryMod]
    loadout.setFileMods=GetSetFileModsForSettingType("titan",[loadout.passive1,loadout.passive2,loadout.passive3,loadout.passive4,loadout.passive5,loadout.passive6])
}

void function FDRL_WaitProgressionReplication(int serial)
{
    #if UI
    fdrlProgressionUIReady=false
    while(serial==fdrlPilotCacheSerial)
    {
        entity player=GetUIPlayer()
        if(IsFullyConnected() && IsValid(player))
        {
            bool ready=true
            foreach(string field in ["xp","credits","gen"])
                if(field in fdrlProfileView && player.GetPersistentVarAsInt(field)!=fdrlProfileView[field]) ready=false
            if(ready) { fdrlProgressionUIReady=true; RefreshCreditsAvailable(); return }
        }
        wait 0.1
    }
    #endif
}

void function FDRL_SetProfileView(string encoded)
{
    table profile=DecodeJSON(FDRL_HexDecode(encoded),true)
    if(!FDRL_ProfileValid(profile)) return
    FDRL_SetLocalAegis(FDRL_HexEncode(EncodeJSON(profile.aegis)))
    fdrlProfileView.clear()
    bool progression=!FDRL_ProfileIsMaxed(profile)
    if (GetConVarBool("ns_progression_enabled")!=progression) Progression_SetPreference(progression)
    if (!profile.initialized && "creation" in profile)
        foreach (string path,var value in FDRL_FreshProgression(FDRL_ProfileIsMaxed(profile))) fdrlProfileView[path] <- value
    if(profile.initialized)
    {
        array<string> paths=FDRL_ProfilePaths()
        foreach(int index,string path in paths) fdrlProfileView[path] <- profile.values[index].v
    }
    else if ("lobbyEdits" in profile)
        foreach (path, value in profile.lobbyEdits) fdrlProfileView[expect string(path)] <- value
    #if UI
        UpdateAllCachedPilotLoadouts()
        UpdateAllCachedTitanLoadouts()
        FDRL_RepaintPilotMenu()
    #endif
}

void function FDRL_ApplyLocalLoadouts(string encoded)
{
    table profile=DecodeJSON(FDRL_HexDecode(encoded),true)
    if(!FDRL_ProfileValid(profile)) throw "Invalid local profile; no loadouts replaced"
    float deadline=Time()+30.0
    while(clientframeworkPersistentTitanLoadouts.filesToLoad.len() || clientframeworkPersistentPilotLoadouts.filesToLoad.len())
    { if(Time()>deadline) throw "Framework loadout read timed out; existing files kept"; WaitFrame() }
    #if UI
    fdrlLobbyProfile.applying=true
    OnThreadEnd(void function() { fdrlLobbyProfile.applying=false })
    #endif
    FDRL_SetProfileView(encoded)
    if (GetDefaultPilotLoadout(0).suit == "") PopulateDefaultPilotLoadouts(shGlobal.defaultPilotLoadouts)
    #if UI
    if (!IsFullyConnected()) FDRL_OfflineTitanDefaults()
    #endif
    bool nativeTitanDefaultsReady = GetDefaultTitanLoadout(0).titanClass != ""
    clientframeworkPersistentTitanLoadouts.loadouts.clear()
    table library=profile.custom.len() ? expect table(profile.custom) : FDRL_DefaultCustomLibrary()
    foreach(key,data in library) clientframeworkPersistentTitanLoadouts.loadouts[expect string(key)] <- FDFW_FromSnapshot(data)
    clientframeworkPersistentTitanLoadouts.moddedLoadoutIndex=expect string(profile.selectedCustom)
    for(int index=0;index<NUM_PERSISTENT_PILOT_LOADOUTS;index++)
    {
        if(!profile.initialized)
        {
            foreach(string path in FDRL_ProfilePaths())
            {
                string pilot="pilotLoadouts["+index+"].", titan="titanLoadouts["+index+"]."
                if(path.find(pilot)==0) SetPilotLoadoutValue(shGlobal.cachedPilotLoadouts[index],path.slice(pilot.len()),GetPilotLoadoutValue(GetDefaultPilotLoadout(index),path.slice(pilot.len())))
                if(nativeTitanDefaultsReady && index<NUM_PERSISTENT_TITAN_LOADOUTS && path.find(titan)==0) FDRL_SetTitanProfileField(shGlobal.cachedTitanLoadouts[index],path.slice(titan.len()),FDRL_TitanProfileField(GetDefaultTitanLoadout(index),path.slice(titan.len())))
            }
            foreach(string path,var value in fdrlProfileView)
            {
                string pilot="pilotLoadouts["+index+"].", titan="titanLoadouts["+index+"]."
                if(path.find(pilot)==0) SetPilotLoadoutValue(shGlobal.cachedPilotLoadouts[index],path.slice(pilot.len()),string(value))
                if(nativeTitanDefaultsReady && index<NUM_PERSISTENT_TITAN_LOADOUTS && path.find(titan)==0) FDRL_SetTitanProfileField(shGlobal.cachedTitanLoadouts[index],path.slice(titan.len()),string(value))
            }
            UpdateDerivedPilotLoadoutData(shGlobal.cachedPilotLoadouts[index])
            if(nativeTitanDefaultsReady && index<NUM_PERSISTENT_TITAN_LOADOUTS)
            {
                FDRL_DeriveLocalTitan(shGlobal.cachedTitanLoadouts[index])
            }
            continue
        }
        foreach(string path,var value in fdrlProfileView)
        {
            string pilot="pilotLoadouts["+index+"].", titan="titanLoadouts["+index+"]."
            string text=typeof value=="bool"?(value?"1":"0"):string(value)
            if(path.find(pilot)==0) SetPilotLoadoutValue(shGlobal.cachedPilotLoadouts[index],path.slice(pilot.len()),text)
            if(index<NUM_PERSISTENT_TITAN_LOADOUTS && path.find(titan)==0) FDRL_SetTitanProfileField(shGlobal.cachedTitanLoadouts[index],path.slice(titan.len()),text)
        }
        UpdateDerivedPilotLoadoutData(shGlobal.cachedPilotLoadouts[index])
        if(index<NUM_PERSISTENT_TITAN_LOADOUTS)
        {
            FDRL_DeriveLocalTitan(shGlobal.cachedTitanLoadouts[index])
        }
    }
    #if UI
    uiGlobal.pilotSpawnLoadoutIndex="pilotSpawnLoadout.index" in fdrlProfileView?expect int(fdrlProfileView["pilotSpawnLoadout.index"]):0
    uiGlobal.titanSpawnLoadoutIndex=profile.selectedCustom!=""?GetModdedLoadoutNameIndex(expect string(profile.selectedCustom))+FRAMEWORK_TITAN_OFFSET:"titanSpawnLoadout.index" in fdrlProfileView?expect int(fdrlProfileView["titanSpawnLoadout.index"]):0
    fdrlLobbyProfile.applying=false
    #endif
}

void function FDRL_ApplyLocalCustomXP( string encoded )
{
    table data = DecodeJSON( FDRL_HexDecode( encoded ), true )
    FrameworkModdedXP.xpTable.clear()
    foreach ( key, value in data ) FrameworkModdedXP.xpTable[expect string( key )] <- expect int( value )
}
#endif

#if SERVER
table function FDRL_ProfileRunReport(entity player)
{
    if(!(player in fdrlProfiles.profiles) || !("runReport" in fdrlProfiles.profiles[player])) return {}
    return expect table(fdrlProfiles.profiles[player].runReport)
}
void function FDRL_SetProfileRunReport(entity player,table report)
{
    if(player in fdrlProfiles.profiles) fdrlProfiles.profiles[player].runReport <- report
}
int function FDRL_ReportCurrentTitanXP(entity player,string type)
{
    if(["archon","brute4"].contains(type))
        return player in fdrlProfiles.profiles && (type=="archon" ? "#DEFAULT_TITAN_1" : "#DEFAULT_TITAN_6") in fdrlProfiles.profiles[player].customXP ? expect int(fdrlProfiles.profiles[player].customXP[type=="archon" ? "#DEFAULT_TITAN_1" : "#DEFAULT_TITAN_6"]) : 0
    return player.GetPersistentVarAsInt("titanXP["+type+"]")
}
#endif

#if SERVER
bool function FDRL_ServerProfileReady(entity player) { return player in fdrlProfiles.ready && fdrlProfiles.ready[player] }
#endif
