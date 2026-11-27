// Native component checks; player combat bodies are excluded from run saves.
void function FDRL_VerifyCheckpointPlayer(entity player)
{
    entity soul=player.GetTitanSoul()
    player.SetHealth(player.GetMaxHealth()-100)
    soul.SetShieldHealth(500)
    SoulTitanCore_SetNextAvailableTime(soul,0.35)
    player.Server_SetDodgePower(40.0)
    player.GetMainWeapons()[0].SetWeaponPrimaryClipCount(2)
    soul.s.fdrlCoreGuardUntil <- Time()+2.0
    table body=DecodeJSON(EncodeJSON(FDRL_BodyData(player)),true)
    FDRL_Check(FDRL_BodyDataValid(body),"Native Titan body validates after JSON round trip")
    table broken=DecodeJSON(EncodeJSON(body),true)
    broken.core=5.0
    FDRL_Check(!FDRL_BodyDataValid(broken),"Impossible Core storage is rejected")
    broken=DecodeJSON(EncodeJSON(body),true)
    broken.maxHealth=524288
    FDRL_Check(!FDRL_BodyDataValid(broken),"Health above the native engine limit is rejected")
    broken=DecodeJSON(EncodeJSON(body),true)
    broken.offhands["999"] <- broken.main[0]
    FDRL_Check(!FDRL_BodyDataValid(broken),"Unknown offhand slots are rejected")
    player.SetHealth(player.GetMaxHealth())
    soul.SetShieldHealth(soul.GetShieldHealthMax())
    SoulTitanCore_SetNextAvailableTime(soul,1.0)
    player.Server_SetDodgePower(100.0)
    FDRL_RestoreBodyValues(player,body)
    FDRL_Check(player.GetHealth()==body.health && soul.GetShieldHealth()==500,"Restoring retains spent health and shields")
    FDRL_Check(fabs(soul.GetNextCoreChargeAvailable()-0.35)<0.001 && fabs(player.GetDodgePower()-40.0)<0.001,"Restoring retains spent Core and dash resources")
    FDRL_Check(player.GetMainWeapons()[0].GetWeaponPrimaryClipCount()==2,"Restoring retains weapon ammo")
    FDRL_Check(soul.s.fdrlCoreGuardUntil>=Time()+1.8 && soul.s.fdrlCoreGuardUntil<=Time()+2.1,"Remaining effect time resumes on the new clock")
    entity sentry=CreateNPCFromAISettings("npc_turret_sentry_burn_card_ap_fd",TEAM_MILITIA,player.GetOrigin()+<0,250,0>,player.GetAngles())
    sentry.SetOwner(player)
    sentry.SetBossPlayer(player)
    sentry.e.burnReward="burnmeter_ap_turret_weapon_infinite"
    sentry.e.fd_roundDeployed=0
    DispatchSpawn(sentry)
    sentry.SetHealth(sentry.GetMaxHealth()-20)
    sentry.SetShieldHealthMax(1000)
    sentry.SetShieldHealth(123)
    sentry.kv.killCount=3
    array gear=FDRL_CaptureEquipment()
    FDRL_Check(gear.len()==1,"The native deployed sentry is captured")
    sentry.Destroy()
    FDRL_RestoreEquipment(gear)
    array returned=FDRL_CaptureEquipment()
    FDRL_Check(returned.len()==1 && FDRL_JSONEqual(returned[0],gear[0]),"Deployed sentry keeps owner, ammo, health, kills, reward and damage context")
    FDRL_VerifyCheckpointDrones( player )
    FDRL_VerifyCheckpointWalls( player )
    table checkpoint=FDRL_CaptureCheckpoint()
    string identity=FDRL_PlayerIdentity(player)
    local state=checkpoint.players[identity]
    print("[FDRL-CHECKPOINT] parts run="+FDRL_ValidateRunSnapshot(state.run)+" aegis="+FDRL_AegisStateValid(state.aegis)+" harvester="+EncodeJSON(checkpoint.harvester))
    FDRL_Check(FDRL_CheckpointValid(checkpoint),"Native player, Harvester, run, friendly slots and powers form a valid checkpoint")
    table frozen=DecodeJSON(EncodeJSON(checkpoint),true)
    FDRL_Check(FDRL_CheckpointValid(frozen),"Complete checkpoint validates after JSON round trip")
    FDTitanTeam_Restore(expect table(frozen.friendlies))
    table restored=FDTitanTeam_Capture()
    foreach(int i,var slot in frozen.friendlies.slots)
    {
        var actual=restored.slots[i]
        FDRL_Check(FDRL_BodyDataValid(actual.body) && actual.body.health==slot.body.health && actual.body.shield==slot.body.shield,"Friendly restoration keeps spent resources for slot "+i)
        FDRL_Check(FDRL_JSONEqual(actual.body.loadout,slot.body.loadout) && FDRL_JSONEqual(actual.body.main,slot.body.main),"Friendly restoration keeps saved kit and ammo for slot "+i)
        FDRL_Check(actual.drops==slot.drops,"Friendly restoration is not another initial drop")
    }
    frozen.players[identity].run.shared.ranks.magazine=6
    FDRL_Check(!FDRL_CheckpointValid(frozen),"Invalid run ranks are rejected")
    print("[FDRL-CHECKPOINT] PASS native JSON snapshot, corruption rejection, ammo, resources and remaining timers")
}

void function FDRL_VerifyCheckpointDrones( entity player )
{
    local run = FDRL_Run( player )
    // Salvage Drones left the augment pool; restore still accepts saved drone records.
    for ( int i = 0; i < 5; i++ )
    {
        entity drone = CreateRocketDrone( TEAM_MILITIA, player.GetOrigin() + <i * 60, 0, 300>, <0,0,0> )
        drone.s.fdrlDamageContext <- { run = run, type = "tone", pilot = false }
        drone.s.fdrlSalvageExpires <- Time() + 30.0
        DispatchSpawn( drone )
        thread FDRL_SalvageDroneLifetime( drone )
    }
    array saved = []
    foreach ( record in FDRL_CaptureEquipment() ) if ( record.kind == "drone" ) saved.append( record )
    FDRL_Check( saved.len() == 5, "All five saved drones carry a durable lifetime and original damage context" )
    foreach ( entity drone in GetNPCArrayByClass( "npc_drone" ) ) if ( "fdrlSalvageExpires" in drone.s ) drone.Destroy()
    foreach ( record in saved ) record.remaining = 1.4
    saved[0].remaining = 0.6
    saved[0].body.health = saved[0].body.maxHealth - 10
    FDRL_RestoreEquipment( saved )
    array restored = []
    foreach ( record in FDRL_CaptureEquipment() ) if ( record.kind == "drone" ) restored.append( record )
    FDRL_Check( restored.len() == 5, "Restoring drones creates exactly the five saved units" )
    FDRL_Check( FDRL_JSONEqual( restored[0].body, saved[0].body ) && FDRL_JSONEqual( restored[0].context, saved[0].context ), "Drone health, ammo, position and chassis damage ownership survive" )
    FDRL_Check( restored[0].remaining <= 0.6 && restored[0].remaining > 0.5, "Resume does not grant a new 30-second drone life" )
    wait 0.8
    restored = []
    foreach ( record in FDRL_CaptureEquipment() ) if ( record.kind == "drone" ) restored.append( record )
    FDRL_Check( restored.len() == 4, "Each restored drone expires independently" )
    wait 0.8
    foreach ( record in FDRL_CaptureEquipment() ) FDRL_Check( record.kind != "drone", "All restored drones expire at their remaining deadline" )
}

void function FDRL_VerifyCheckpointWalls( entity player )
{
    local run = FDRL_Run( player )
    array previous = clone expect array( run.shared.augments )
    run.shared.augments = [ "legion_wall", "field_repair", "ion_flight" ]
    FDRL_Apply( player )
    entity soul = player.GetTitanSoul()
    soul.SetShieldHealth( 111 )
    table powers = { flight = 0.0, flightElapsed = 0.0, dash = 0.0, walls = [ { origin = FDRL_VectorData( player.GetOrigin() + <0,400,0> ), angles = [0,0,0], duration = 0.8, health = 700 } ] }
    FDPowers_Restore( player, powers )
    table restored = FDPowers_Capture( player )
    FDRL_Check( restored.walls.len() == 1 && restored.walls[0].health <= 700, "Wall restore keeps remaining health and creates one shield" )
    FDRL_Check( soul.GetShieldHealth() == 111, "Restoring a wall does not replay Field Repair" )
    wait 1.0
    FDRL_Check( FDPowers_Capture( player ).walls.len() == 0, "Restored wall expires after the saved remaining duration" )
    powers.walls = []
    powers.flight = 0.6
    powers.flightElapsed = 5.4
    FDPowers_Restore( player, powers )
    wait 0.1
    FDRL_Check( FDPowers_Capture( player ).flight > 0.4, "Remaining flight controller resumes: remaining=" + FDPowers_Capture( player ).flight )
    FDRL_Check( fabs( player.GetVelocity().z ) < 1.0 && FDPowers_Capture( player ).flightElapsed > 5.4, "Resumed flight keeps its elapsed phase without replaying lift-off thrust" )
    wait 0.9
    FDRL_Check( FDPowers_Capture( player ).flight == 0.0, "Resumed flight ends at its remaining deadline" )
    run.shared.augments = previous
    FDRL_Apply( player )
}

void function FDRL_VerifyCheckpointPilotEffects( entity player )
{
    entity titan = CreateAutoTitanForPlayer_ForTitanBecomesPilot( player )
    DispatchSpawn( titan )
    TitanBecomesPilot( player, titan )
    wait 1.0
    while ( player.ContextAction_IsActive() || player.GetParent() != null ) WaitFrame()
    local run = FDRL_Run( player )
    run.pilotAugments = [ "movement_demon" ]
    run.pilotReady <- { ["4"] = Time() + 5.0 }
    FDRL_PilotPower( player, 4, false )
    FDRL_Check( StatusEffect_Get( player, eStatusEffect.speed_boost ) == 0.0, "JSON string-key cooldown blocks the added Pilot cast" )
    run.pilotReady["4"] = Time() - 0.1
    FDRL_PilotPower( player, 4, false )
    wait 0.1
    table effects = FDRL_CaptureBodyEffects( player )
    FDRL_Check( effects.stim > 5.0 && effects.severity == STIM_EFFECT_SEVERITY, "Native Stim duration and strength are captured" )
    wait 6.0
    effects.stim = 0.6
    FDRL_RestoreBodyEffects( player, effects )
    wait 0.1
    FDRL_Check( StatusEffect_Get( player, eStatusEffect.speed_boost ) > 0.0, "Short remaining Stim restores native speed and visuals" )
    wait 0.8
    FDRL_Check( StatusEffect_Get( player, eStatusEffect.speed_boost ) == 0.0, "Short Stim expires without negative waits or a new full duration" )
    EnableCloak( player, 3.0 )
    wait 1.1
    effects = FDRL_CaptureBodyEffects( player )
    FDRL_Check( effects.cloak > 0.0, "Native cloak end time is captured" )
    DisableCloak( player, 0.0 )
    effects.cloak = 0.6
    FDRL_RestoreBodyEffects( player, effects )
    wait 0.1
    FDRL_Check( IsCloaked( player ), "Short cloak resumes without restarting its fade-in" )
    wait 1.8
    FDRL_Check( !IsCloaked( player ), "Restored cloak expires including its native fade-out" )
    PhaseShift( player, 0.0, 1.0 )
    wait 0.1
    effects = FDRL_CaptureBodyEffects( player )
    FDRL_Check( effects.phase > 0.0 && effects.phase <= 1.0, "Native Phase Shift remaining time is captured" )
    wait 1.1
    effects.phase = 0.6
    FDRL_RestoreBodyEffects( player, effects )
    wait 0.1
    FDRL_Check( player.IsPhaseShifted(), "Remaining Phase Shift controller resumes" )
    wait 0.9
    FDRL_Check( !player.IsPhaseShifted(), "Resumed Phase Shift ends at its saved deadline" )
    print( "[FDRL-CHECKPOINT] EFFECTS PASS drones, sentry shields, walls, flight, Pilot cooldown, Stim, cloak and phase expiry" )
}
