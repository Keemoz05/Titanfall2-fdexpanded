untyped
globalize_all_functions

#if SERVER
struct
{
    string identity = ""
    bool combat = false
    bool restoring = false
    bool resumed = false
    bool skipWaveIntro = false
    bool leaving = false
    bool ready = false
    bool terminal = false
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
    if("fdrlCommandKit" in body.s) data.commandKit <- body.s.fdrlCommandKit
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
    FDRL_PilotDashSnapshot(player)
    local live = FDRL_Run( player )
    table source = clone expect table( live )
    source.reward = clone expect table( live.reward )
    source.reward.used = []
    foreach ( value in live.reward.used ) source.reward.used.append( value ? 1 : 0 )
    table run = DecodeJSON( EncodeJSON( source ), true )
    run.shared.powerReady = FDRL_DurationTable( run.shared.powerReady, false )
    // New Pilot life: do not persist bodies, ammo, pets or active controllers.
    run.shared.timers = {}
    if("missile_delay" in live.shared.timers) run.shared.timers.missile_delay <- max(0.0,expect float(live.shared.timers.missile_delay)-Time())
    if ( "pilotReady" in run ) run.pilotReady = FDRL_DurationTable( run.pilotReady, false )
    if ( "pilotActive" in run ) run.pilotActive = {}
    run.monarch = { count = 0, owned = [], scaling = 0, cores = 0 }
    foreach ( type, build in run.builds )
    {
        build.lastStandUsed = false
        build.encoreReady = false
        build.coreCharge = 0.0
        build.powerReady = run.shared.powerReady
    }
    run.reserve = GetTeamReserve()
    run.retries = FD_GetNumRestartsLeft()
    run.cash = GetPlayerMoney( player )
    run.moneyAttached = true
    run.reward.active = false
    return { run = run, aegis = FDRL_AegisPlayerState( player ), inventory = FDRL_CapturePurchasedInventory(player),
        shields = player.GetPlayerNetInt("numHarvesterShieldBoost"), rodeo = player.GetPlayerNetInt("numSuperRodeoGrenades"), inventoryState = FDRL_CaptureInventoryState(player), mortar = FDRL_MortarCheckpoint(player,live) }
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
    int wave = GetGlobalNetInt( "FD_currentWave" )
    if ( !fdrlCheckpoint.combat ) foreach ( identity, snapshot in players ) wave = expect int( snapshot.run.nextWave )
    table checkpoint={ schema = 2, spawn = "fresh_pilot", phase = fdrlCheckpoint.combat ? "combat" : "intermission", identity = fdrlCheckpoint.identity, unfinished = true, map = GetMapName(), playlist = GetCurrentPlaylistName(),
        wave = wave, retries = FD_GetNumRestartsLeft(), reserve = GetTeamReserve(),
        harvester = harvesterData,
        players = players, friendlies = FDTitanTeam_Capture(), equipment = FDRL_CaptureEquipment() }
    // Native JSON drops null fields. Omit this optional field when no squad exists
    // so the verified read-back still matches the captured checkpoint.
    var infantry=FDRL_InfantryCapture()
    if(infantry!=null) checkpoint.infantry <- infantry
    return checkpoint
}

bool function FDRL_CheckpointValid( var data )
{
    try
    {
        if ( typeof data != "table" || data.schema != 2 || data.spawn != "fresh_pilot" || !["combat","intermission"].contains(expect string(data.phase)) || typeof data.identity != "string" || data.identity.len()<1 || data.identity.len()>80 || typeof data.unfinished != "bool" || !FDSolo_ValidPair( expect string( data.map ), expect string( data.playlist ) ) ) return false
        if ( typeof data.wave != "int" || data.wave < 0 || data.wave >= 20 || typeof data.retries != "int" || data.retries < 0 || data.retries > 3 || typeof data.reserve != "int" || data.reserve < 0 || typeof data.players != "table" || data.players.len() < 1 || data.players.len() > 4 ) return false
        if("infantry" in data && data.infantry!=null && !FDRL_InfantryStateValid(data.infantry)) return false
        foreach ( identity, snapshot in data.players )
        {
            if ( typeof identity != "string" || identity.len()<1 || identity.len()>80 || typeof snapshot != "table" || snapshot.len()<5 || snapshot.len()>7 || !FDRL_ValidateRunSnapshot( snapshot.run ) || !FDRL_AegisStateValid(snapshot.aegis) || !FDRL_MortarCheckpointValid(snapshot,expect string(identity)) ) return false
            if ( "inventoryState" in snapshot && !FDRL_InventoryStateValid(snapshot.inventoryState) ) return false
            if ( "retry" in snapshot.run && !FDRL_RetryDataValid(snapshot.run.retry,expect table(data.players)) ) return false
            if ( typeof snapshot.inventory!="array" || snapshot.inventory.len()>100 || typeof snapshot.shields!="int" || snapshot.shields<0 || snapshot.shields>100 || typeof snapshot.rodeo!="int" || snapshot.rodeo<0 || snapshot.rodeo>100 ) return false
            foreach ( ref in snapshot.inventory ) if ( typeof ref!="string" || ref.len()>100 || BurnReward_GetByRef(expect string(ref)).ref!=ref ) return false
            if ( snapshot.run.nextWave != data.wave || snapshot.run.completed != data.wave || !snapshot.run.unfinished ) return false
        }
        if(typeof data.friendlies!="table" || !FDRL_TYPES.contains(expect string(data.friendlies.defenderType)) || !FDRL_VectorValid(data.friendlies.home) || typeof data.friendlies.slots!="array" || data.friendlies.slots.len()!=3) return false
        if("names" in data.friendlies && !FDTitanTeam_NamesValid(UntypedArrayToStringArray(expect array(data.friendlies.names)))) return false
        foreach(slot in data.friendlies.slots)
            if(typeof slot!="table" || !FDTitanTeam_CommandValid(expect table(slot)) || !FDRL_BodyDataValid(slot.body) || !FDRL_SnapshotNumber(slot.remaining,0.0,60.0) || typeof slot.drops!="int" || slot.drops<0) return false
        if(!FDRL_EquipmentDataValid(data.equipment,expect table(data.players)) || typeof data.harvester!="table") return false
        return typeof data.harvester.health=="int" && data.harvester.health>0 && data.harvester.health<=524287 && typeof data.harvester.shield=="int" && data.harvester.shield>=0 && data.harvester.shield<=524287
    }
    catch ( ex ) { return false }
}

void function FDRL_CheckpointInit()
{
    AddClientCommandCallback( "fd_rl_leave", FDRL_LeaveCommand )
    if ( FDRL_RunSavingActive() && GetConVarBool("fd_rl_resume") )
        ClassicMP_SetCustomIntro( ClassicMP_DefaultNoIntro_Setup, ClassicMP_DefaultNoIntro_GetLength() )
    fdrlCheckpoint.identity = "run_" + RandomIntRange( 1, 1000000000 ) + "_" + RandomIntRange( 1, 1000000000 )
}

void function FDRL_CheckpointBeforeMatch()
{
    fdrlCheckpoint.ready = true
    if ( !FDRL_RunSavingActive() || !GetConVarBool( "fd_rl_resume" ) )
    {
        foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA)) FDRL_ReportBegin(player,fdrlCheckpoint.identity,false)
        return
    }
    table loaded = FDRL_StoreLoad( "run", true )
    if ( !loaded.ok || loaded.absent || !FDRL_CheckpointValid( loaded.payload ) || !loaded.payload.unfinished || loaded.payload.map != GetMapName() || loaded.payload.playlist != GetCurrentPlaylistName() || loaded.payload.wave >= WaveSpawnEvents.len() )
        throw "Saved run could not be validated; existing files were preserved"
    fdrlCheckpoint.resume = expect table( loaded.payload )
    // Late LAN joins use the saved match mode, regardless of the menu's next-run setting.
    foreach(identity,snapshot in loaded.payload.players)
    {
        FDRL_SetMatchRewardCards(FDRL_CardsEnabled(snapshot.run))
        break
    }
    fdrlCheckpoint.identity = expect string( loaded.identity )
    fdrlCheckpoint.restoring = true
    fdrlCheckpoint.resumed = true
    fdrlCheckpoint.skipWaveIntro = true
    SetGlobalNetInt( "FD_currentWave", expect int( loaded.payload.wave ) )
    SetGlobalNetInt( "FD_restartsRemaining", expect int( loaded.payload.retries ) )
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
    {
        if ( !(FDRL_PlayerIdentity(player) in loaded.payload.players) ) throw "Saved run belongs to another local profile"
        FDRL_ResumePlayerState( player )
        FDRL_ReportBegin(player,fdrlCheckpoint.identity,true)
    }
}

void function FDRL_ResumePlayerState( entity player )
{
    string identity = FDRL_PlayerIdentity( player )
    if ( !( identity in fdrlCheckpoint.resume.players ) ) return
    local snapshot = fdrlCheckpoint.resume.players[identity]
    table run = DecodeJSON( EncodeJSON( snapshot.run ), true )
    // Ignore obsolete penalties without rewriting the original record.
    FDRL_ClearRetiredRunState(run)
    for ( int i = 0; i < run.reward.used.len(); i++ ) run.reward.used[i] = run.reward.used[i] == 1
    run.shared.powerReady = FDRL_DurationTable( run.shared.powerReady, true )
    run.shared.timers = FDRL_DurationTable( run.shared.timers, true )
    if ( "pilotReady" in run ) run.pilotReady = FDRL_DurationTable( run.pilotReady, true )
    if ( "pilotActive" in run ) run.pilotActive = {}
    // A resumed run starts a new Titan life, including old saves with float zero.
    FDRL_MonarchReset( run, false )
    FDRL_MortarDestroyRun(FDRL_Run(player))
    FDRL_ReplaceRun( player, run, false )
    FDRL_RestoreAegisState(player,expect table(snapshot.aegis))
    SetMoneyForPlayer( player, expect int( run.cash ) )
    // Permanent profile supplies the latest selected Pilot and Titan loadouts.
    player.SetPersistentVar( "spawnAsTitan", false )
    GivePilotLoadout( player, GetActivePilotLoadout(player) )
    ResetPlayerCooldowns( player )
    PlayerEarnMeter_Reset( player )
    FDRL_PilotDashRestore(player)
    FDRL_Apply( player )
    player.SetPlayerNetInt("numHarvesterShieldBoost",expect int(snapshot.shields))
    player.SetPlayerNetInt("numSuperRodeoGrenades",expect int(snapshot.rodeo))
    if ( "inventoryState" in snapshot ) waitthread FDRL_RestoreInventoryState(player,expect array(snapshot.inventoryState))
    else waitthread FDRL_RestorePurchasedInventory(player,UntypedArrayToStringArray(expect array(snapshot.inventory)))
    if("mortar" in snapshot) FDRL_MortarResume(player,expect table(snapshot.mortar))
    FDRL_Message( player, "Resumed wave " + (run.nextWave+1) + ". Fresh Pilot; Titan meter starts at zero." )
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
    // The restore lock is released when its own thread ends.
    waitthread FDTitanTeam_Restore( expect table( data.friendlies ) )
    FDRL_RestoreEquipment( expect array( data.equipment ) )
    FDRL_InfantryRestore("infantry" in data?data.infantry:null)
    fdrlCheckpoint.restoring = false
    SetConVarBool( "fd_rl_resume", false )
}

void function FDRL_FreezeCheckpoint()
{
    if ( !FDRL_RunSavingActive() ) return
    fdrlCheckpoint.combat = true
    fdrlCheckpoint.start = FDRL_CaptureCheckpoint()
    fdrlCheckpoint.skipWaveIntro = false
}

void function FDRL_CheckpointIntermission() { fdrlCheckpoint.combat = false }

bool function FDRL_CheckpointBusy() { return fdrlCheckpoint.leaving }
bool function FDRL_IsResumedMatch() { return fdrlCheckpoint.resumed }
bool function FDRL_SkipResumeIntro() { return fdrlCheckpoint.skipWaveIntro }
bool function FDRL_ResumeIntermission() { return fdrlCheckpoint.resumed && fdrlCheckpoint.resume.phase == "intermission" }

bool function FDRL_LeaveCommand( entity player, array<string> args )
{
    if ( args.len() != 1 || ![ "save", "abandon", "setup" ].contains( args[0] ) || fdrlCheckpoint.leaving ) return true
    if ( args[0] == "save" && FDRL_MultiplayerRun() ) { FDRL_LeaveFailed(player,"Multiplayer runs are not saved. Use End match to leave."); return true }
    if ( args[0] == "save" && !FDRL_RunStorageAvailable() ) { FDRL_LeaveFailed(player,"Run saving is disabled in settings. Use Leave and abandon to keep permanent progress and exit."); return true }
    if ( !NSIsPlayerLocalPlayer(player) || (args[0]=="save" && GetPlayerArrayOfTeam(TEAM_MILITIA).len()!=1) )
    { FDRL_LeaveFailed(player,"Save/resume currently supports a solo local match."); return true }
    if ( args[0] == "setup" )
    {
        if ( GetGameState() >= eGameState.Playing )
            FDRL_LeaveFailed(player,"The match has started. Use Leave Match from the pause menu.")
        else
            thread FDRL_LeaveSetup(player)
        return true
    }
    if ( !GetConVarBool("fd_rl_local_progression") ) { FDSolo_EndLocalMatch(); return true }
    if ( !fdrlCheckpoint.ready || fdrlCheckpoint.restoring ) { FDRL_LeaveFailed(player,"Wait for the match to finish loading before leaving."); return true }
    thread FDRL_VerifiedLeave( player, args[0] == "save" )
    return true
}

void function FDRL_LeaveFailed(entity player, string message)
{
    FDRL_Message(player,message)
    if ( IsValidPlayer(player) ) ServerToClientStringCommand(player,"FDSoloLeaveFailed " + FDRL_HexEncode(message))
}

void function FDRL_LeaveSetup( entity player )
{
    player.EndSignal("OnDestroy")
    fdrlCheckpoint.leaving = true
    OnThreadEnd( void function() { fdrlCheckpoint.leaving = false } )
    try
    {
        if ( FDRL_ServerProfileReady(player) && !FDRL_ProfileFlushCurrent(player) )
        {
            FDRL_LeaveFailed(player,"Could not save your profile changes. Try leaving again.")
            return
        }
        if ( GetGameState() >= eGameState.Playing )
        {
            FDRL_LeaveFailed(player,"The match has started. Use Leave Match from the pause menu.")
            return
        }
        // No wave checkpoint belongs to this setup. Keep any saved run intact.
        FDRL_Cleanup()
        print("[FDRL-CHECKPOINT] VERIFIED LEAVE setup")
        FDSolo_EndLocalMatch()
    }
    catch(ex)
    {
        print("[FDRL-CHECKPOINT] SETUP LEAVE FAILED " + ex)
        FDRL_LeaveFailed(player,"Could not leave the match. Try again.")
    }
}

void function FDRL_VerifiedLeave( entity player, bool save )
{
    if ( fdrlCheckpoint.leaving ) return
    player.EndSignal("OnDestroy")
    if ( save && !FDRL_RunSavingActive() ) { FDRL_LeaveFailed(player,FDRL_MultiplayerRun() ? "Multiplayer runs are not saved. Use End match to leave." : "Run saving is disabled in settings. Use Leave and abandon to keep permanent progress and exit."); return }
    fdrlCheckpoint.leaving = true
    OnThreadEnd( void function() { fdrlCheckpoint.leaving = false } )
    try
    {
        print("[FDRL-CHECKPOINT] LEAVE capture; save="+save+"; combat="+fdrlCheckpoint.combat)
        // Capture before profile transport yields, so a wave transition cannot mix states.
        table snapshot
        if ( save && !fdrlCheckpoint.terminal )
            snapshot = fdrlCheckpoint.combat ? DecodeJSON( EncodeJSON( fdrlCheckpoint.start ), true ) : FDRL_CaptureCheckpoint()
        bool ok = true
        print("[FDRL-CHECKPOINT] LEAVE permanent progress")
        foreach ( entity human in GetPlayerArrayOfTeam(TEAM_MILITIA) )
            if ( !FDRL_ProfileFlushCurrent(human) ) ok = false
        if ( ok )
        {
            print("[FDRL-CHECKPOINT] LEAVE run record")
            if ( save && !fdrlCheckpoint.terminal )
                ok = FDRL_CheckpointValid(snapshot) && FDRL_StoreSave("run",fdrlCheckpoint.identity,snapshot)
            // Multiplayer never touches run records, so the solo save stays as it was.
            else if ( FDRL_RunSavingActive() ) ok = FDRL_StoreFinish(fdrlCheckpoint.identity)
        }
        // Keep XP earned during the run write too. This check is immediate when
        // the already verified permanent record is current.
        if ( ok ) foreach ( entity human in GetPlayerArrayOfTeam(TEAM_MILITIA) )
            if ( !FDRL_ProfileFlushCurrent(human) ) ok = false
        if ( !ok ) { FDRL_LeaveFailed(player,"Save failed. You are still in the match; the last valid files were kept."); return }
        print("[FDRL-CHECKPOINT] VERIFIED LEAVE " + (save && !fdrlCheckpoint.terminal ? "save" : "finish"))
        // Save first, then stop custom effects before native entity teardown.
        FDRL_Cleanup()
        print("[FDRL-CHECKPOINT] LEAVE effects cleared; disconnect")
        FDSolo_EndLocalMatch()
    }
    catch(ex) { print("[FDRL-CHECKPOINT] LEAVE FAILED " + ex); FDRL_LeaveFailed(player,"Save failed. You are still in the match; your saved files were kept.") }
}

void function FDRL_FinishCheckpoint()
{
    fdrlCheckpoint.terminal = true
    fdrlCheckpoint.combat = false
    if ( GetConVarBool("fd_rl_local_progression") ) thread FDRL_VerifyTerminalCheckpoint()
}

bool function FDRL_VerifyTerminalCheckpoint()
{
    if ( !GetConVarBool("fd_rl_local_progression") ) return true
    bool ok = true
    try
    {
        if ( FDRL_RunSavingActive() ) ok = FDRL_StoreFinish(fdrlCheckpoint.identity)
        foreach ( entity player in GetPlayerArrayOfTeam(TEAM_MILITIA) )
            if ( !FDRL_ProfileFlushCurrent(player) ) ok = false
    }
    catch(ex) { ok = false; print("[FDRL-CHECKPOINT] FINISH FAILED " + ex) }
    if ( !ok ) foreach ( entity player in GetPlayerArrayOfTeam(TEAM_MILITIA) )
        FDRL_Message(player,"Finished-run save failed. Automatic exit was stopped; use Leave to try again.")
    return ok
}

bool function FDRL_CanFinishExit()
{
    return FDRL_VerifyTerminalCheckpoint()
}
#endif
