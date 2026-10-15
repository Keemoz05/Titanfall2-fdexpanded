// Appended to the isolated server fixture; exercises actual native entities.
void function FDRL_VerifyNextAugments( entity player )
{
    local r = FDRL_Run( player )
    array previous = clone expect array( r.shared.augments )
    table ranks = clone expect table( r.shared.ranks )
    entity soul = player.GetTitanSoul()
    r.shared.augments = []
    FDRL_Apply( player )
    float drain = FDRL_Number( GetSettingsForPlayer_DodgeTable( player )["dodgePowerDrain"] )
    player.Server_SetDodgePower( 40.0 )
    r.shared.augments = [ "dash_reserve", "combat_strafe", "slipstream", "vector_thrusters" ]
    FDRL_Apply( player )
    float extraDrain = FDRL_Number( GetSettingsForPlayer_DodgeTable( player )["dodgePowerDrain"] )
    FDRL_Check( int( floor( 100.0 / extraDrain ) ) == int( floor( 100.0 / drain ) ) + 1, "Native Dash Reserve adds one capacity: settings=" + player.GetPlayerSettings() + " type=" + FDRL_TitanType( player ) + " native=" + drain + " new=" + extraDrain + " mods=" + EncodeJSON( {items=player.GetPlayerSettingsMods()} ) )
    FDRL_Check( fabs( player.GetDodgePower() / extraDrain - 40.0 / drain ) < 0.001, "Dash acquisition retains charged amount" )
    float power = player.GetDodgePower()
    FDRL_Apply( player )
    FDRL_Check( fabs( player.GetDodgePower() - power ) < 0.001, "Dash refresh does not compound or refill" )
    FDRL_Check( player.GetPlayerSettingsMods().contains( "fdrl_vector" ), "Native vector modifier active" )
    FDRL_Dodged( player )
    FDRL_Check( soul.s.fdrlSlipstreamUntil > Time() + 2.9 && player.GetPlayerSettingsMods().contains( "fdrl_slipstream" ), "Successful dodge starts three-second sprint" )
    FDRL_Dodged( player )
    FDRL_Check( soul.s.fdrlSlipstreamUntil < Time() + 3.1, "Slipstream refresh does not stack" )
    soul.s.fdrlSlipstreamUntil = Time() - 0.1
    FDRL_Apply( player )
    FDRL_Check( !player.GetPlayerSettingsMods().contains( "fdrl_slipstream" ), "Expired sprint removes native modifier" )
    entity gun = player.GetMainWeapons()[0]
    gun.SetWeaponPrimaryClipCount( 2 )
    r.shared.augments = []
    FDRL_Apply( player )
    float nativeStrafe = gun.GetWeaponSettingFloat( eWeaponVar.ads_move_speed_scale )
    r.shared.augments = [ "combat_strafe" ]
    FDRL_Apply( player )
    FDRL_Check( fabs( gun.GetWeaponSettingFloat( eWeaponVar.ads_move_speed_scale ) - ( 1.0 - ( 1.0 - nativeStrafe ) * 0.5 ) ) < 0.001 && gun.GetWeaponPrimaryClipCount() == 2, "Native strafe penalty reduced by half without ammo refill" )
    r.shared.augments = [ "backup_xo16", "backup_leadwall" ]
    FDRL_Apply( player )
    array<entity> guns = player.GetMainWeapons()
    FDRL_Check( guns.len() == 3, "Fixture has three regular Titan guns" )
    player.SetActiveWeaponByName( guns[0].GetWeaponClassName() )
    wait 0.1
    foreach ( int i in [1,2,0] )
    {
        FDRL_CycleWeapon( player, ["1"] )
        float deadline = Time() + 2.0
        while ( player.GetActiveWeapon() != guns[i] && Time() < deadline ) WaitFrame()
        FDRL_Check( player.GetActiveWeapon() == guns[i], "Forward wheel: expected=" + guns[i].GetWeaponClassName() + " actual=" + player.GetActiveWeapon().GetWeaponClassName() + " core=" + FDRL_CoreControlsWeapons(player) + " context=" + player.ContextAction_IsActive() )
    }
    foreach ( int i in [2,1,0] )
    {
        FDRL_CycleWeapon( player, ["-1"] )
        float deadline = Time() + 2.0
        while ( player.GetActiveWeapon() != guns[i] && Time() < deadline ) WaitFrame()
        FDRL_Check( player.GetActiveWeapon() == guns[i], "Backward wheel visits every regular gun and wraps" )
    }
    FDRL_CycleWeapon(player,["1"])
    FDRL_CycleWeapon(player,["1"])
    float burstDeadline=Time()+2.0
    while(player.GetActiveWeapon()!=guns[2] && Time()<burstDeadline) WaitFrame()
    FDRL_Check(player.GetActiveWeapon()==guns[2],"Rapid forward steps retain the requested position")
    FDRL_CycleWeapon(player,["-1"])
    FDRL_CycleWeapon(player,["-1"])
    burstDeadline=Time()+2.0
    while(player.GetActiveWeapon()!=guns[0] && Time()<burstDeadline) WaitFrame()
    FDRL_Check(player.GetActiveWeapon()==guns[0],"Rapid reverse steps retain the requested position")
    foreach(int i in [2,1,0])
    {
        FDRL_CycleWeapon(player,["slot",string(i)])
        float directDeadline=Time()+2.0
        while(player.GetActiveWeapon()!=guns[i] && Time()<directDeadline) WaitFrame()
        FDRL_Check(player.GetActiveWeapon()==guns[i],"Direct Titan selection reaches slot "+i)
    }
    FDRL_CycleWeapon(player,["clear"])
    soul.s.fdrlCoreActive <- true
    FDRL_CycleWeapon( player, ["1"] )
    FDRL_CycleWeapon( player, ["slot","2"] )
    FDRL_Check( player.GetActiveWeapon() == guns[0], "Core lock rejects wheel switch" )
    soul.s.fdrlCoreActive = false
    guns[1].s.fdrlCarrier <- true
    FDRL_CycleWeapon( player, ["1"] )
    FDRL_CycleWeapon( player, ["slot","2"] )
    FDRL_Check( player.GetActiveWeapon() == guns[0], "Borrowed carrier rejects wheel switch" )
    delete guns[1].s.fdrlCarrier
    r.shared.augments = [ "core_conduit" ]
    FDRL_Apply( player )
    SoulTitanCore_SetNextAvailableTime( soul, 0.0 )
    AddCreditToTitanCoreBuilder( player, 0.1 )
    float multiplier = GetCurrentPlaylistVarFloat( "earn_meter_titan_multiplier", 1.0 )
    FDRL_Check( fabs( soul.GetNextCoreChargeAvailable() - 0.1 * multiplier * FDRL_CoreRate( player ) * 1.1 ) < 0.001, "Actual positive Core gain uses Conduit once" )
    SoulTitanCore_SetNextAvailableTime( soul, 0.2 )
    FDRL_Check( fabs( soul.GetNextCoreChargeAvailable() - 0.2 ) < 0.001, "Core restore does not use Conduit" )
    r.shared.augments = [ "core_guard", "core_aftershock", "overdrive", "extended_operation" ]
    FDRL_Apply( player )
    entity enemy = CreateNPCTitan( "titan_atlas_tracker", TEAM_IMC, player.GetOrigin() + <160,0,0>, player.GetAngles() )
    SetSpawnOption_AISettings( enemy, "npc_titan_atlas_tracker" )
    DispatchSpawn( enemy )
    enemy.SetMaxHealth( 30000 )
    enemy.SetHealth( 30000 )
    enemy.GetTitanSoul().SetShieldHealth( 0 )
    FDRL_CoreActivate( player, 1.0 )
    FDRL_CoreStarted( player )
    FDRL_Check( soul.s.fdrlCoreGuardUntil > Time() + 2.9, "Instant Core Guard starts three seconds" )
    FDRL_Check( enemy.GetHealth() == 29500, "Aftershock uses 500 base, ignoring Overdrive/Extended Operation" )
    FDRL_CoreStarted( player )
    FDRL_Check( enemy.GetHealth() == 29500, "Repeated successful-start callback does not pulse twice" )
    FDRL_CoreEnd( player )
    FDRL_Check( soul.s.fdrlCoreGuardUntil > Time(), "Instant protection survives immediate Core end" )
    WaitFrame()
    float slow=StatusEffect_Get(enemy.GetTitanSoul(),eStatusEffect.move_slow)
    FDRL_Check(fabs(slow-0.5)<1.0/255.0,"Aftershock starts native Arc movement slow: actual="+slow)
    r.builds[FDRL_Type(player)].encoreReady = true
    FDRL_CoreActivate( player, 0.0 )
    FDRL_CoreStarted( player )
    FDRL_Check( enemy.GetHealth() == 29250, "Encore Aftershock halves base once" )
    WaitFrame()
    FDRL_Check(fabs(StatusEffect_Get(enemy.GetTitanSoul(),eStatusEffect.move_slow)-0.5)<1.0/255.0,"Another pulse refreshes rather than stacks native slow: actual="+StatusEffect_Get(enemy.GetTitanSoul(),eStatusEffect.move_slow))
    FDRL_CoreEnd( player )
    r.shared.augments = [ "core_aftershock", "core_guard", "backup_xo16", "backup_leadwall" ]
    FDRL_Apply( player )
    FDRL_CoreActivate( player, 1.0 )
    FDRL_CoreStarted( player )
    FDRL_Check( enemy.GetHealth() == 28675, "Compatible Firepower boosts Aftershock once" )
    FDRL_CoreEnd( player )
    enemy.Destroy()
    r.shared.augments=[]
    FDRL_Apply(player)
    player.ClearInvulnerable()
    soul.SetShieldHealth(0)
    int health=player.GetHealth()
    player.TakeDamage(1000,svGlobal.worldspawn,svGlobal.worldspawn,{damageSourceId=eDamageSourceId.mp_titanweapon_40mm})
    float nativeDamage=float(health-player.GetHealth())
    FDRL_Check(nativeDamage>0.0,"Native incoming-damage baseline is measurable")
    player.SetHealth(health)
    r.shared.augments=["core_guard","shield_gate","last_stand","execution_cover","energy_siphon"]
    FDRL_Apply(player)
    soul.s.fdrlCoreGuardUntil <- Time()+3.0
    soul.s.fdrlGateUntil <- Time()+3.0
    player.TakeDamage(1000,svGlobal.worldspawn,svGlobal.worldspawn,{damageSourceId=eDamageSourceId.mp_titanweapon_40mm})
    FDRL_Check(fabs(float(health-player.GetHealth())-nativeDamage*0.7*0.2*0.8)<1.1,"Core Guard multiplies once with Defense and Gate")
    player.SetHealth(health)
    r.shared.augments = previous
    r.shared.ranks = ranks
    FDRL_Apply( player )
    print( "[FDRL-REWORK] PLAYER PASS new Mobility settings, charge preservation, sprint expiry, strafe, bidirectional wheel/locks, Conduit and instant/Encore Aftershock" )
}
