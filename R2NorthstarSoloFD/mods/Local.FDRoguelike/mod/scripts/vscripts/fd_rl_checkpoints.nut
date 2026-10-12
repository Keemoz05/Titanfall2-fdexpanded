untyped
globalize_all_functions

#if SERVER
struct
{
    string identity = ""
    bool combat = false
    bool restoring = false
    bool leaving = false
    table start
    table resume
} fdrlCheckpoint

array function FDRL_VectorData( vector value ) { return [ value.x, value.y, value.z ] }
vector function FDRL_DataVector( var value ) { return <FDRL_Number( value[0] ),FDRL_Number( value[1] ),FDRL_Number( value[2] )> }

table function FDRL_WeaponData( entity weapon )
{
    return { name = weapon.GetWeaponClassName(), mods = weapon.GetMods(), clip = weapon.GetWeaponPrimaryClipCount(), reserve = weapon.GetWeaponPrimaryAmmoCount(),
        charge = weapon.IsChargeWeapon() ? weapon.GetWeaponChargeFraction() : -1.0 }
}

table function FDRL_BodyData( entity body )
{
    if ( !IsValid( body ) || !IsAlive( body ) ) return { alive = false }
    table data = { alive = true, origin = FDRL_VectorData( body.GetOrigin() ), angles = FDRL_VectorData( body.GetAngles() ), velocity = FDRL_VectorData(body.GetVelocity()),
        health = body.GetHealth(), maxHealth = body.GetMaxHealth(), titan = body.IsTitan(), main = [], offhands = {}, active = "", flags = {}, remaining = {} }
    entity active = body.GetActiveWeapon()
    if ( IsValid( active ) ) data.active = active.GetWeaponClassName()
    foreach ( entity weapon in body.GetMainWeapons() )
    {
        if ( "fdrlCarrier" in weapon.s )
        {
            if ( "fdrlDisplaced" in weapon.s && IsValid( expect entity( weapon.s.fdrlDisplaced ) ) ) data.main.append( FDRL_WeaponData( expect entity( weapon.s.fdrlDisplaced ) ) )
            if ( "fdrlReturnWeapon" in weapon.s && IsValid( expect entity( weapon.s.fdrlReturnWeapon ) ) ) data.active = expect entity( weapon.s.fdrlReturnWeapon ).GetWeaponClassName()
        }
        else if ( ![ "mp_titanweapon_barrage_core_launcher", "mp_titanweapon_flightcore_rockets" ].contains( weapon.GetWeaponClassName() ) ) data.main.append( FDRL_WeaponData( weapon ) )
    }
    foreach ( int slot in [ OFFHAND_LEFT, OFFHAND_SPECIAL, OFFHAND_ORDNANCE, OFFHAND_ANTIRODEO, OFFHAND_EQUIPMENT, OFFHAND_TITAN_CENTER, OFFHAND_INVENTORY, OFFHAND_MELEE ] )
    {
        entity weapon = body.GetOffhandWeapon( slot )
        if ( IsValid( weapon ) ) data.offhands[string( slot )] <- FDRL_WeaponData( weapon )
    }
    if ( body.IsPlayer() ) data.effects <- FDRL_CaptureBodyEffects( body )
    if ( body.GetClassName() == "npc_turret_sentry" )
    {
        data.shield <- body.GetShieldHealth()
        data.maxShield <- body.GetShieldHealthMax()
    }
    if ( body.IsTitan() )
    {
        entity soul = body.GetTitanSoul()
        data.loadout <- TitanLoadoutDefToTable( soul.soul.titanLoadout )
        data.statBaseline <- FDRL_StatBaseline( body )
        data.aegisRank <- FDRL_CustomAegisRank( body, FDRL_TitanType(body) )
        array settingMods
        foreach ( string mod in soul.soul.titanLoadout.setFileMods ) settingMods.append(mod)
        data.setFileMods <- settingMods
        data.shield <- soul.GetShieldHealth()
        data.maxShield <- soul.GetShieldHealthMax()
        data.doomed <- GetDoomedState( body )
        data.energy <- body.GetSharedEnergyCount()
        data.core <- soul.GetNextCoreChargeAvailable()
        data.dodge <- body.IsPlayer() ? body.GetDodgePower() : 0.0
        data.passives <- []
        foreach ( passive, owned in soul.passives ) if ( owned ) data.passives.append( passive )
        foreach ( string key in [ "fdrlLastStandUsed", "fdrlGateArmed", "fdrlThrustersTriggered", "fdrlEncoreReady", "fdrlCoreEncore", "fdrlCoreStarted", "fdrlCoreActive", "fdrlCoreSerial", "fdrlAftershockSerial", "fdrlCoreRemainder", "fdrlCoreDamageScale", "fdrlLastRepairSerial", "fdrlMonarchScaling", "fdrlSuperiorNPC" ] )
            if ( key in soul.s ) data.flags[key] <- soul.s[key]
        foreach ( string key in [ "fdrlGateUntil", "fdrlCoreGuardUntil", "fdrlSlipstreamUntil", "fdrlCoreNaturalEnd" ] )
            if ( key in soul.s ) data.remaining[key] <- max( 0.0, expect float( soul.s[key] ) - Time() )
    }
    return data
}

table function FDRL_DurationTable( var timers, bool restore )
{
    table result
    foreach ( key, value in timers ) result[key] <- restore ? Time() + FDRL_Number( value ) : max( 0.0, FDRL_Number( value ) - Time() )
    return result
}

table function FDRL_PlayerCheckpoint( entity player )
{
    local live = FDRL_Run( player )
    table source = clone expect table( live )
    source.reward = clone expect table( live.reward )
    source.reward.used = []
    foreach ( value in live.reward.used ) source.reward.used.append( value ? 1 : 0 )
    table run = DecodeJSON( EncodeJSON( source ), true )
    run.shared.powerReady = FDRL_DurationTable( run.shared.powerReady, false )
    run.shared.timers = FDRL_DurationTable( run.shared.timers, false )
    if ( "pilotReady" in run ) run.pilotReady = FDRL_DurationTable( run.pilotReady, false )
    if ( "pilotActive" in run ) run.pilotActive = FDRL_DurationTable( run.pilotActive, false )
    run.cash = GetPlayerMoney( player )
    run.reward.active = false
    table pet = { alive = false }
    if ( !player.IsTitan() ) pet = FDRL_BodyData(player.GetPetTitan())
    return { run = run, body = FDRL_BodyData( player ), pet = pet,
        aegis=FDRL_AegisPlayerState(player),
        meter = PlayerEarnMeter_GetOwnedFrac( player ), nextLoadout = TitanLoadoutDefToTable( GetActiveTitanLoadout( player ) ),
        nextCustom = FDFW_CaptureServer( player ), retryRefill = FDRL_RetryRefillPending( player ), powers = FDPowers_Capture( player ) }
}

table function FDRL_CaptureCheckpoint()
{
    if(fdrlCheckpoint.identity=="") fdrlCheckpoint.identity="run_"+RandomIntRange(1,1000000000)+"_"+RandomIntRange(1,1000000000)
    table players
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
        if ( FDRL_Run( player ) != null ) players[FDRL_PlayerIdentity( player )] <- FDRL_PlayerCheckpoint( player )
    entity harvester = GetGlobalNetEnt( "FD_activeHarvester" )
    table harvesterData
    if ( IsValid(harvester) ) harvesterData = { health=harvester.GetHealth(), shield=harvester.GetShieldHealth() }
    return { schema = 1, identity = fdrlCheckpoint.identity, unfinished = true, map = GetMapName(), playlist = GetCurrentPlaylistName(),
        wave = GetGlobalNetInt( "FD_currentWave" ), retries = FD_GetNumRestartsLeft(), reserve = GetTeamReserve(),
        harvester = harvesterData,
        players = players, friendlies = FDTitanTeam_Capture(), equipment = FDRL_CaptureEquipment() }
}

bool function FDRL_CheckpointValid( var data )
{
    try
    {
        if ( typeof data != "table" || data.schema != 1 || typeof data.identity != "string" || data.identity.len()<1 || data.identity.len()>80 || typeof data.unfinished != "bool" || !FDSolo_ValidPair( expect string( data.map ), expect string( data.playlist ) ) ) return false
        if ( typeof data.wave != "int" || data.wave < 0 || data.wave >= 20 || typeof data.retries != "int" || data.retries < 0 || data.retries > 3 || typeof data.reserve != "int" || data.reserve < 0 || typeof data.players != "table" || data.players.len() < 1 || data.players.len() > 4 ) return false
        foreach ( identity, snapshot in data.players )
        {
            if ( typeof identity != "string" || identity.len()<1 || identity.len()>80 || typeof snapshot != "table" || !FDRL_ValidateRunSnapshot( snapshot.run ) || !FDRL_BodyDataValid(snapshot.body) || !FDRL_BodyDataValid(snapshot.pet) || !FDRL_PowersDataValid(snapshot.powers) || !FDFW_ValidSnapshot( snapshot.nextCustom ) || !FDRL_LoadoutDataValid(snapshot.nextLoadout) || !FDRL_AegisStateValid(snapshot.aegis) || !FDRL_SnapshotNumber(snapshot.meter,0.0,1.0) || typeof snapshot.retryRefill!="bool" ) return false
        }
        if(typeof data.friendlies!="table" || !FDRL_TYPES.contains(expect string(data.friendlies.defenderType)) || !FDRL_VectorValid(data.friendlies.home) || typeof data.friendlies.slots!="array" || data.friendlies.slots.len()!=3) return false
        foreach(slot in data.friendlies.slots)
            if(typeof slot!="table" || !FDRL_BodyDataValid(slot.body) || !FDRL_SnapshotNumber(slot.remaining,0.0,60.0) || typeof slot.drops!="int" || slot.drops<0) return false
        if(!FDRL_EquipmentDataValid(data.equipment,expect table(data.players)) || typeof data.harvester!="table") return false
        return typeof data.harvester.health=="int" && data.harvester.health>0 && data.harvester.health<=524287 && typeof data.harvester.shield=="int" && data.harvester.shield>=0 && data.harvester.shield<=524287
    }
    catch ( ex ) { return false }
}

void function FDRL_CheckpointInit()
{
    AddClientCommandCallback( "fd_rl_leave", FDRL_LeaveCommand )
    fdrlCheckpoint.identity = "run_" + RandomIntRange( 1, 1000000000 ) + "_" + RandomIntRange( 1, 1000000000 )
}

void function FDRL_CheckpointBeforeMatch()
{
    if ( !GetConVarBool( "fd_rl_local_progression" ) || !GetConVarBool( "fd_rl_resume" ) ) return
    table loaded = FDRL_StoreLoad( "run" )
    if ( !loaded.ok || loaded.absent || !FDRL_CheckpointValid( loaded.payload ) || !loaded.payload.unfinished || loaded.payload.map != GetMapName() || loaded.payload.playlist != GetCurrentPlaylistName() )
        throw "Saved run could not be validated; existing files were preserved"
    fdrlCheckpoint.resume = expect table( loaded.payload )
    fdrlCheckpoint.identity = expect string( loaded.identity )
    fdrlCheckpoint.restoring = true
    SetGlobalNetInt( "FD_currentWave", expect int( loaded.payload.wave ) )
    SetGlobalNetInt( "FD_restartsRemaining", expect int( loaded.payload.retries ) )
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) ) FDRL_ResumePlayerState( player )
}

void function FDRL_ResumePlayerState( entity player )
{
    string identity = FDRL_PlayerIdentity( player )
    if ( !( identity in fdrlCheckpoint.resume.players ) ) return
    local snapshot = fdrlCheckpoint.resume.players[identity]
    table run = DecodeJSON( EncodeJSON( snapshot.run ), true )
    for ( int i = 0; i < run.reward.used.len(); i++ ) run.reward.used[i] = run.reward.used[i] == 1
    run.shared.powerReady = FDRL_DurationTable( run.shared.powerReady, true )
    run.shared.timers = FDRL_DurationTable( run.shared.timers, true )
    if ( "pilotReady" in run ) run.pilotReady = FDRL_DurationTable( run.pilotReady, true )
    if ( "pilotActive" in run ) run.pilotActive = FDRL_DurationTable( run.pilotActive, true )
    FDRL_ReplaceRun( player, run, expect bool( snapshot.retryRefill ) )
    FDRL_RestoreAegisState(player,expect table(snapshot.aegis))
    SetMoneyForPlayer( player, expect int( run.cash ) )
    FDFW_RestoreServer( player, snapshot.nextCustom )
    if ( !snapshot.nextCustom.len() )
        foreach ( string field in FDRL_LOADOUT_FIELDS ) player.SetPersistentVar( "activeTitanLoadout." + field, snapshot.nextLoadout[field] )
    thread FDRL_RestorePlayerBody( player, expect table( snapshot ) )
}

void function FDRL_RestoreWorld()
{
    if ( !fdrlCheckpoint.restoring ) return
    local data = fdrlCheckpoint.resume
    entity harvester = GetGlobalNetEnt( "FD_activeHarvester" )
    if ( IsValid( harvester ) && data.harvester.len() )
    {
        harvester.SetHealth( expect int( data.harvester.health ) )
        harvester.SetShieldHealth( expect int( data.harvester.shield ) )
    }
    UpdateTeamReserve( expect int( data.reserve ) )
    FDTitanTeam_Restore( expect table( data.friendlies ) )
    FDRL_RestoreEquipment( expect array( data.equipment ) )
    fdrlCheckpoint.restoring = false
    SetConVarBool( "fd_rl_resume", false )
}

void function FDRL_FreezeCheckpoint()
{
    if ( !GetConVarBool( "fd_rl_local_progression" ) ) return
    fdrlCheckpoint.start = FDRL_CaptureCheckpoint()
    fdrlCheckpoint.combat = true
}

void function FDRL_CheckpointIntermission() { fdrlCheckpoint.combat = false }

bool function FDRL_LeaveCommand( entity player, array<string> args )
{
    if ( args.len() != 1 || ![ "save", "abandon" ].contains( args[0] ) || fdrlCheckpoint.leaving || !GetConVarBool( "fd_rl_local_progression" ) ) return true
    thread FDRL_VerifiedLeave( player, args[0] == "save" )
    return true
}

void function FDRL_VerifiedLeave( entity player, bool save )
{
    fdrlCheckpoint.leaving = true
    OnThreadEnd( void function() { fdrlCheckpoint.leaving = false } )
    bool host = NSIsPlayerLocalPlayer( player )
    bool ok = true
    foreach ( entity human in host ? GetPlayerArrayOfTeam( TEAM_MILITIA ) : [ player ] )
        if ( !FDRL_ProfileFlush( human ) ) ok = false
    if ( ok && host )
    {
        if ( save )
        {
            table snapshot = fdrlCheckpoint.combat ? DecodeJSON( EncodeJSON( fdrlCheckpoint.start ), true ) : FDRL_CaptureCheckpoint()
            ok = FDRL_CheckpointValid( snapshot ) && FDRL_StoreSave( "run", fdrlCheckpoint.identity, snapshot )
        }
        else ok = FDRL_StoreFinish( fdrlCheckpoint.identity )
    }
    if ( !ok ) { FDRL_Message( player, "Save failed. Stay in the match; the last valid files were kept." ); return }
    if ( host ) FDSolo_EndLocalMatch()
    else ServerToClientStringCommand( player, "FDSoloReturn" )
}

void function FDRL_FinishCheckpoint()
{
    if ( GetConVarBool( "fd_rl_local_progression" ) )
    {
        if ( !FDRL_StoreFinish( fdrlCheckpoint.identity ) ) print( "[FDRL-STORAGE] FINISH FAILED; automatic exit must wait" )
        foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) ) thread FDRL_ProfileFlush( player )
    }
}
#endif
