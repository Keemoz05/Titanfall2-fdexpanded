// Appended only to an isolated fd_rl_server.nut, with access to its private rules.
global function FDRL_VerifySharedPlayer
void function FDRL_VerifySharedPlayer( entity player )
{
    local r = FDRL_Run( player )
    string type = FDRL_Type( player )
    r.reward.cards = [ "legion_wall", "energy_siphon", "phase_dash" ]
    r.reward.revisions = [ 10,10,10 ]
    FDRL_SyncBuilds( r )
    FDRL_HandleCommand( player, [ "reward_open" ] )
    int opening = expect int( r.reward.opening )
    array<string> roll = [ "card_reroll", ""+r.prepared, "1", type, ""+opening, "10", "energy_siphon" ]
    FDRL_HandleCommand( player, roll )
    string afterRoll = EncodeJSON( r.reward )
    FDRL_HandleCommand( player, roll )
    FDRL_Check( r.reward.used[1] && afterRoll == EncodeJSON( r.reward ), "Atomic reroll/repeated click on server" )
    FDRL_HandleCommand( player, [ "reward_close", ""+opening ] )
    FDRL_HandleCommand( player, [ "reward_open" ] )
    FDRL_Check( r.reward.opening != opening && !r.reward.used[1], "Real close/reopen gives fresh allowances" )
    FDRL_HandleCommand( player, [ "choose", ""+r.prepared, "0", type, ""+opening, "10", "legion_wall" ] )
    FDRL_Check( r.claimed != r.prepared, "Stale opening cannot grant a reward" )
    array<string> choice = [ "choose", ""+r.prepared, "0", type, ""+r.reward.opening, ""+r.reward.revisions[0], "legion_wall" ]
    FDRL_HandleCommand( player, choice )
    FDRL_HandleCommand( player, choice )
    FDRL_Check( r.shared.augments.len() == 1 && r.claimed == r.prepared && !r.reward.active, "Only one reward across repeat claims/openings" )
    AddMoneyToPlayer( player, 10000 - GetPlayerMoney( player ) )
    int funded = GetPlayerMoney( player )
    for ( int i = 0; i < 5; i++ ) FDRL_HandleCommand( player, [ "upgrade", "shared", "meter", type ] )
    FDRL_Check( r.shared.ranks.meter == 5 && GetPlayerMoney( player ) == funded - 2000, "Exactly five points cost 2000 coins; funded=" + funded + " remaining=" + GetPlayerMoney( player ) )
    FDRL_HandleCommand( player, [ "upgrade", "shared", "meter", type ] )
    FDRL_HandleCommand( player, [ "upgrade", "shared", "health", type ] )
    FDRL_Check( GetPlayerMoney( player ) == funded - 2000, "Full/removed rows reject payment" )
    AddMoneyToPlayer( player, 399 - GetPlayerMoney( player ) )
    FDRL_HandleCommand( player, [ "upgrade", "shared", "pilot", type ] )
    FDRL_Check( r.shared.ranks.pilot == 0 && GetPlayerMoney( player ) == 399, "Insufficient funds reject server purchase" )
    print( "[FDRL-REWORK] PLAYER PASS server prices/caps/invalid rows, atomic rerolls, reopen, stale claims and once-only grant" )
    AddMoneyToPlayer( player, 3000 - GetPlayerMoney( player ) )
    r.shared.powerReady.laser_shot <- Time() + 10.0
    r.shared.timers.wall <- Time() + 10.0
    FDRL_HandleCommand( player, [ "upgrade", "shared", "ability", type ] )
    FDRL_Check( fabs( r.shared.powerReady.laser_shot - Time() - 9.2 ) < 0.01 && fabs( r.shared.timers.wall - Time() - 9.2 ) < 0.01, "Added Titan/Wall cooldowns shorten immediately without resetting" )
    if ( !( "pilotReady" in r ) ) r.pilotReady <- {}
    r.pilotReady[0] <- Time() + 10.0
    FDRL_HandleCommand( player, [ "upgrade", "shared", "pilot", type ] )
    FDRL_Check( fabs( r.pilotReady[0] - Time() - 9.2 ) < 0.01, "Pilot package shortens the remaining independent added timer" )
    print( "[FDRL-REWORK] PLAYER PASS immediate remaining Titan/Wall/Pilot cooldown scaling" )
    PlayerEarnMeter_SetEnabled( true )
    PlayerEarnMeter_SetMode( player, eEarnMeterMode.DEFAULT )
    ClearTitanAvailable( player )
    // All actual score gains, with no restored-charge multiplication.
    r.shared.ranks.meter = 0
    PlayerEarnMeter_SetOwnedFrac( player, 0.0 )
    AddPlayerScore( player, "FDGruntKilled" )
    FDRL_Check( fabs( PlayerEarnMeter_GetOwnedFrac( player ) - 0.025 ) < 0.0001, "Native Pilot grunt baseline 2.5%" )
    r.shared.ranks.meter = 5
    PlayerEarnMeter_SetOwnedFrac( player, 0.0 )
    AddPlayerScore( player, "FDGruntKilled" )
    FDRL_Check( fabs( PlayerEarnMeter_GetOwnedFrac( player ) - 0.05 ) < 0.0001, "Native Pilot grunt with shop 2x" )
    PlayerEarnMeter_SetOwnedFrac( player, 0.0 )
    PlayerEarnMeter_AddOwnedFrac( player, 0.05 / GetCurrentPlaylistVarFloat( "earn_meter_pilot_multiplier", 1.0 ) )
    FDRL_Check( fabs( PlayerEarnMeter_GetOwnedFrac( player ) - 0.1 ) < 0.0001, "Pilot separate 2x and shop 2x multiply once each" )
    PlayerEarnMeter_SetOwnedFrac( player, 0.2 )
    FDRL_Check( fabs( PlayerEarnMeter_GetOwnedFrac( player ) - 0.2 ) < 0.0001, "Restored Pilot meter is not multiplied" )
    r.shared.ranks.sprint = 0
    FDRL_Apply( player )
    var nativeSprint = player.GetPlayerSettingsField( "sprintspeed" )
    var nativeWalk = player.GetPlayerSettingsField( "speed" )
    r.shared.ranks.sprint = 5
    FDRL_Apply( player )
    FDRL_Check( player.GetPlayerSettingsMods().contains( "fdrl_sprint_5" ), "Engine accepts Pilot sprint rank modifier" )
    if ( nativeSprint != null && nativeWalk != null )
        FDRL_Check( fabs( float( player.GetPlayerSettingsField( "sprintspeed" ) ) - float( nativeSprint ) * 1.5 ) < 0.1 && player.GetPlayerSettingsField( "speed" ) == nativeWalk, "Native Pilot sprint only +50%" )
    else print( "[FDRL-REWORK] LIMIT native API does not expose stance speeds; physical sprint/walk/dash checks remain manual" )
    print( "[FDRL-REWORK] PLAYER PASS Pilot 2.5/5/10% grunt/gain, restores, accepted sprint modifier" )
    // Capture an owned attack while Pilot; changing next selection must not
    // change its source chassis later. Other friendly NPCs stay unowned.
    entity probe = CreateEntity( "info_target" )
    FDRL_CaptureDamageSource( probe, player )
    DispatchSpawn( probe )
    FDRL_Check( probe.s.fdrlDamageContext.type == type, "Spawned attack source captures selected chassis" )
    probe.Destroy()
    entity npc = FDSharedFixtureTitan( player.GetOrigin() + <800,0,0>, TEAM_MILITIA )
    PilotBecomesTitan( player, npc )
    wait 3.0
    FDRL_Check( player.IsTitan(), "Native Titan transfer" )
    r.shared.augments = [ "legion_wall", "shield_gate", "field_repair", "energy_siphon", "backup_xo16", "backup_leadwall", "arc_wave", "fire_wall", "overdrive", "extended_operation", "encore", "second_wind", "phase_dash", "emergency_thrusters", "ion_flight", "afterburner" ]
    foreach ( id in r.shared.augments ) FDRL_AssignAbilityKey( r.shared, id )
    FDRL_Apply( player )
    entity soul = player.GetTitanSoul()
    SoulTitanCore_SetNextAvailableTime( soul, 0.0 )
    r.shared.ranks.meter = 0
    AddPlayerScore( player, "FDGruntKilled" )
    FDRL_Check( fabs( soul.GetNextCoreChargeAvailable() - 0.025 ) < 0.0001, "Native Titan grunt baseline 2.5%" )
    r.shared.ranks.meter = 5
    SoulTitanCore_SetNextAvailableTime( soul, 0.0 )
    AddPlayerScore( player, "FDGruntKilled" )
    FDRL_Check( fabs( soul.GetNextCoreChargeAvailable() - 0.05 ) < 0.0001, "Native Titan grunt with shop 2x" )
    ScoreEvent grunt = GetScoreEvent( "FDGruntKilled" )
    float originalScalar = grunt.coreMeterScalar
    grunt.coreMeterScalar = 2.0
    SoulTitanCore_SetNextAvailableTime( soul, 0.0 )
    AddPlayerScore( player, "FDGruntKilled" )
    grunt.coreMeterScalar = originalScalar
    FDRL_Check( fabs( soul.GetNextCoreChargeAvailable() - 0.1 ) < 0.0001, "Titan separate score 2x and shop 2x, no repeated scalar" )
    SoulTitanCore_SetNextAvailableTime( soul, 0.0 )
    AddCreditToTitanCoreBuilder( player, 0.2 )
    float nativeMultiplier = GetCurrentPlaylistVarFloat( "earn_meter_titan_multiplier", 1.0 )
    FDRL_Check( fabs( soul.GetNextCoreChargeAvailable() - 0.4 * nativeMultiplier ) < 0.0001, "Direct Core gain has exactly one shop multiplier" )
    FDRL_Check( FDRL_CoreCap( player ) == 4.0, "Four Core augments store 400%" )
    SoulTitanCore_SetNextAvailableTime( soul, 4.0 )
    FDRL_Check( soul.GetNextCoreChargeAvailable() == 4.0, "Stored charge retains 400%" )
    float remaining = FDRL_CoreActivate( player, 4.0 )
    FDRL_Check( remaining == 3.0, "Instant Core spends only 100%" )
    FDRL_CoreStarted( player )
    FDRL_CoreEnd( player )
    FDRL_Check( r.builds.tone.encoreReady, "Successful activation earns Encore" )
    remaining = FDRL_CoreActivate( player, 3.0 )
    FDRL_Check( remaining == 3.0 && soul.s.fdrlCoreDamageScale == 0.5625, "Encore is free and half normal instant strength with other modifiers" )
    FDRL_CoreStarted( player )
    FDRL_CoreEnd( player )
    FDRL_Check( !r.builds.tone.encoreReady, "Encore cannot chain" )
    soul.s.fdrlCoreDamageScale = 1.0
    print( "[FDRL-REWORK] PLAYER PASS Core grunt/gain, 400% storage, instant spending/free Encore/no chain" )
    // Use the native duration weapon and native timer modifiers without firing it.
    entity instantCore = player.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    string instantName = instantCore.GetWeaponClassName()
    array<string> instantMods = instantCore.GetMods()
    player.TakeOffhandWeapon( OFFHAND_EQUIPMENT )
    player.GiveOffhandWeapon( "mp_titancore_laser_cannon", OFFHAND_EQUIPMENT )
    entity durationCore = player.GetOffhandWeapon( OFFHAND_EQUIPMENT )
    float normalDuration = durationCore.GetCoreDuration()
    FDRL_Check( durationCore.GetWeaponClassName() == "mp_titancore_laser_cannon", "Native Laser duration Core" )
    FDRL_Check( FDRL_CoreActivate( player, 4.0 ) == 0.0 && fabs( durationCore.GetCoreDuration() - normalDuration * 4.5 ) < 0.02, "400% spends all and multiplies duration, with Overdrive/Extended" )
    FDRL_CoreStarted( player )
    FDRL_CoreEnd( player )
    FDRL_Check( FDRL_CoreActivate( player, 0.0 ) == 0.0 && fabs( durationCore.GetCoreDuration() - normalDuration * 0.5625 ) < 0.02, "Encore is half normal, not half previous 400% extension" )
    FDRL_CoreStarted( player )
    FDRL_CoreEnd( player )
    FDRL_Check( !r.builds.tone.encoreReady && fabs( durationCore.GetCoreDuration() - normalDuration ) < 0.01, "Duration Encore cannot chain and restores native timer" )
    player.TakeOffhandWeapon( OFFHAND_EQUIPMENT )
    player.GiveOffhandWeapon( instantName, OFFHAND_EQUIPMENT, instantMods )
    soul.s.fdrlCoreDamageScale = 1.0
    print( "[FDRL-REWORK] PLAYER PASS native duration 400% spending, modifiers, half-normal Encore and timer restoration" )
    // Synthetic damage events check native callback routing; actual firing remains manual.
    entity target = FDSharedFixtureTitan( player.GetOrigin() + <1200,0,0>, TEAM_IMC )
    target.GetTitanSoul().SetShieldHealth( 0 )
    int health = target.GetHealth()
    target.TakeDamage( 100, player, player, { damageSourceId = eDamageSourceId.mp_titanweapon_40mm } )
    FDRL_Check( health - target.GetHealth() == 130, "Firepower 30% applies once to a gun hit" )
    target.SetHealth( health )
    target.TakeDamage( 100, player, player, { damageSourceId = eDamageSourceId.melee_titan_punch, scriptType = DF_MELEE } )
    FDRL_Check( health - target.GetHealth() == 130, "Firepower covers melee" )
    entity ownedSource = CreateEntity( "info_target" )
    ownedSource.SetOwner( player )
    FDRL_CaptureDamageSource( ownedSource, player )
    DispatchSpawn( ownedSource )
    FDRL_Check( ownedSource.s.fdrlDamageContext.type == "tone", "Spawned source uses actual Titan, not selected next Brute" )
    foreach ( int source in [ eDamageSourceId.mp_titancore_laser_cannon, eDamageSourceId.mp_titanability_smoke, eDamageSourceId.mp_weapon_arc_trap, eDamageSourceId.mp_weapon_grenade_electric_smoke ] )
    {
        target.SetHealth( health )
        target.TakeDamage( 100, player, ownedSource, { damageSourceId = source, scriptType = DF_EXPLOSION } )
        FDRL_Check( health - target.GetHealth() == 130, "Captured owned Core/smoke/trap/explosion Firepower " + DamageSourceIDToString( source ) + " actual=" + ( health - target.GetHealth() ) )
    }
    target.SetHealth( health )
    entity unowned = FDSharedFixtureTitan( player.GetOrigin() + <1500,0,0>, TEAM_MILITIA )
    target.TakeDamage( 100, unowned, unowned, { damageSourceId = eDamageSourceId.mp_titanweapon_40mm } )
    FDRL_Check( health - target.GetHealth() == 100, "Ownerless friendly damage receives no player bonus" )
    unowned.Destroy()
    r.titanless = true
    target.SetHealth( health )
    target.TakeDamage( 100, player, ownedSource, { damageSourceId = eDamageSourceId.mp_titanweapon_40mm } )
    FDRL_Check( health - target.GetHealth() == 100, "Titanless leaves stored Titan category effects inactive" )
    r.titanless = false
    ownedSource.Destroy()
    target.Destroy()
    player.ClearInvulnerable()
    soul.SetShieldHealth( 0 )
    local owned = clone r.shared.augments
    r.shared.augments = []
    FDRL_SyncBuilds( r )
    health = player.GetHealth()
    player.TakeDamage( 1000, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_40mm } )
    int nativeDamage = health - player.GetHealth()
    player.SetHealth( health )
    r.shared.augments = owned
    FDRL_SyncBuilds( r )
    soul.s.fdrlGateUntil <- Time() + 3.0
    player.TakeDamage( 1000, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_40mm } )
    FDRL_Check( fabs( ( health - player.GetHealth() ) - nativeDamage * 0.14 ) < 1.1, "Defense/Gate leave 14% of native difficulty damage; baseline=" + nativeDamage + " actual=" + ( health - player.GetHealth() ) )
    player.SetInvulnerable()
    print( "[FDRL-REWORK] PLAYER PASS real gun/melee Firepower and 14% Defense/Gate damage" )
    SetConVarInt( "fd_shared_player_done", 1 )
}

entity function FDSharedFixtureTitan( vector origin, int team )
{
    string preset = "titan_atlas_tracker"
    entity titan = CreateNPCTitan( preset, team, origin, <0,0,0> )
    SetSpawnOption_AISettings( titan, "npc_" + preset )
    titan.ai.titanSpawnLoadout.setFile = preset
    OverwriteLoadoutWithDefaultsForSetFile( titan.ai.titanSpawnLoadout )
    DispatchSpawn( titan )
    return titan
}


