untyped

global function OnWeaponPrimaryAttack_fdrl_missiles
global function OnWeaponChargeBegin_fdrl_missiles
#if SERVER
global function FDRL_MissileCast
global function FDRL_MissileRelease
global function FDRL_MissileDebt
global function FDRL_MissileCapacity
global function FDRL_MissileTimes

int fdrlMissileSerial = 0

table function FDRL_MissileTimes(var build)
{
    float scale=1.0-0.08*expect int(build.ranks.ability)
    return {recharge=9.0*scale,delay=1.0*scale}
}

float function FDRL_MissileDebt(var build)
{
    if(!("multi_missiles" in build.powerReady)) return 0.0
    float delay="missile_delay" in build.timers ? max(Time(),expect float(build.timers.missile_delay)) : Time()
    return clamp((expect float(build.powerReady.multi_missiles)-delay)/expect float(FDRL_MissileTimes(build).recharge),0.0,1.0)
}

int function FDRL_MissileCapacity(float debt)
{
    return maxint(0,minint(10,int(floor((1.0-debt)*10.0+0.001))))
}

void function FDRL_MissileRelease(entity player)
{
    if("fdrlMissileSerial" in player.s)
    {
        player.s.fdrlMissileReleased <- true
        ServerToClientStringCommand(player,"fd_rl_missile_release "+player.s.fdrlMissileSerial)
    }
}

void function FDRL_MissileCast(entity player,entity primary)
{
    player.EndSignal("OnDestroy")
    player.EndSignal("OnDeath")
    player.EndSignal("OnChangedPlayerClass")
    var run=FDRL_Run(player)
    var build=run.builds[FDRL_TitanType(player)]
    entity weapon=null
    int serial=++fdrlMissileSerial
    player.s.fdrlMissileSerial <- serial
    player.s.fdrlMissileReleased <- false
    OnThreadEnd(void function() : (player,serial)
    {
        if(IsValid(player)) ServerToClientStringCommand(player,"fd_rl_missile_release "+serial)
    })
    weapon=FDRL_NativeCarrier(player,"mp_titanweapon_fdrl_multi_missiles")
    // Register cleanup after creation too: closure values are captured by value.
    weapon.EndSignal("OnDestroy")
    OnThreadEnd(void function() : (weapon) { if(IsValid(weapon)) thread FDRL_RemoveCarrier(weapon) })
    weapon.s.fdrlReturnWeapon <- primary
    weapon.s.fdrlMissileRun <- run
    array<string> mods=["fdrl_addon","fd_balance"]
    if(build.ranks.ability>0) mods.append("fdrl_cd_titan_"+build.ranks.ability)
    weapon.SetMods(mods)
    weapon.SetWeaponChargeFractionForced(FDRL_MissileDebt(run.shared))
    weapon.AllowUse(true)
    player.SetActiveWeaponByName(weapon.GetWeaponClassName())
    player.DeployWeapon()
    float deadline=Time()+1.5
    while(player.GetActiveWeapon()!=weapon && Time()<deadline) WaitFrame()
    if(player.GetActiveWeapon()!=weapon) return
    ServerToClientStringCommand(player,"fd_rl_missile_hold "+serial)
    while(!player.s.fdrlMissileReleased && !("fdrlMissileShots" in weapon.s) &&
        player.GetActiveWeapon()==weapon && !player.IsPhaseShifted() && !FDRL_CoreControlsWeapons(player) && !FDRL_IsCleanup()) WaitFrame()
    FDRL_MissileRelease(player)
    // Keep the carrier until its planned volley finishes, including a target
    // disappearing during fire. Death/body changes still stop this thread.
    deadline=Time()+5.0
    while(Time()<deadline && player.GetActiveWeapon()==weapon && !FDRL_CoreControlsWeapons(player) && !FDRL_IsCleanup())
    {
        if("fdrlMissileShots" in weapon.s && weapon.s.fdrlMissileShots>=weapon.s.fdrlMissileBudget)
        {
            wait 0.15
            break
        }
        WaitFrame()
    }
}
#endif

bool function OnWeaponChargeBegin_fdrl_missiles(entity weapon)
{
    return OnWeaponChargeBegin_titanweapon_shoulder_rockets(weapon)
}

var function OnWeaponPrimaryAttack_fdrl_missiles(entity weapon,WeaponPrimaryAttackParams attack)
{
    // The native controller may request another burst while the mouse is held.
    // Latch both charge and completed locks on the first shot. Later target
    // deaths must not reduce a volley that has already been committed.
    if(!("fdrlMissileBudget" in weapon.s))
    {
        int available=maxint(0,minint(10,int(floor((1.0-weapon.GetWeaponChargeFraction())*10.0+0.001))))
        int locks=0
        if(weapon.SmartAmmo_IsEnabled())
            foreach(var mark in weapon.SmartAmmo_GetTargets())
                if(IsValid(expect entity(mark.ent)) && mark.fraction>=1.0) locks+=int(floor(expect float(mark.fraction)))
        weapon.s.fdrlMissileBudget <- locks>0?minint(available,locks):available
        weapon.s.fdrlMissileShots <- 0
    }
    else if(attack.burstIndex==0) return 0
    if(weapon.s.fdrlMissileShots>=weapon.s.fdrlMissileBudget) return 0
    var fired=OnWeaponPrimaryAttack_titanweapon_shoulder_rockets(weapon,attack)
    // The native invalid-target/unlocked fallback resets the burst length from
    // current charge. Main-weapon bursts need the original total on every shot.
    weapon.SetWeaponBurstFireCount(expect int(weapon.s.fdrlMissileBudget))
    weapon.s.fdrlMissileShots++
    #if SERVER
    entity owner=weapon.GetWeaponOwner()
    if(IsValidPlayer(owner) && "fdrlMissileRun" in weapon.s && FDRL_Run(owner)==weapon.s.fdrlMissileRun)
    {
        var build=weapon.s.fdrlMissileRun.shared
        table times=FDRL_MissileTimes(build)
        float debt=clamp(weapon.GetWeaponChargeFraction(),0.0,1.0)
        build.timers.missile_delay <- Time()+expect float(times.delay)
        build.powerReady.multi_missiles <- Time()+expect float(times.delay)+debt*expect float(times.recharge)
    }
    #endif
    return fired
}
