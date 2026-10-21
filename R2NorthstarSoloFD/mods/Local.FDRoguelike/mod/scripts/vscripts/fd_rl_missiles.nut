untyped

global function OnWeaponPrimaryAttack_fdrl_missiles
global function OnWeaponChargeBegin_fdrl_missiles
global function OnWeaponPrimaryAttack_fdrl_monarch_missiles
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

int function FDRL_LockedMissileBudget(entity weapon,int capacity)
{
    int available=maxint(0,minint(capacity,int(floor((1.0-weapon.GetWeaponChargeFraction())*capacity+0.001))))
    int locks=0
    if(weapon.SmartAmmo_IsEnabled())
        foreach(var mark in weapon.SmartAmmo_GetTargets())
            if(IsValid(expect entity(mark.ent)) && mark.fraction>=1.0) locks+=int(floor(expect float(mark.fraction)))
    return locks>0?minint(available,locks):available
}

bool function FDRL_IsMonarchMissilePlayer(entity weapon)
{
    entity owner=weapon.GetWeaponOwner()
    return GAMETYPE=="fd" && IsValid(owner) && owner.IsPlayer() && owner.IsTitan() && GetTitanCharacterName(owner)=="vanguard"
}

#if SERVER
void function FDRL_FinishMonarchVolley(entity weapon,entity owner,int serial)
{
    weapon.EndSignal("OnDestroy")
    owner.EndSignal("OnDeath")
    owner.EndSignal("OnDestroy")
    owner.EndSignal("OnChangedPlayerClass")
    float deadline=Time()+3.0
    bool continuing=false
    while(Time()<deadline && weapon.s.fdrlNativeMissileSerial==serial)
    {
        wait 0.02
        if(weapon.s.fdrlNativeMissileSerial!=serial || weapon.s.fdrlNativeMissileShots>=weapon.s.fdrlNativeMissileBudget) return
        bool blocked=!IsAlive(owner) || !owner.IsTitan() || owner.GetOffhandWeapon(OFFHAND_RIGHT)!=weapon ||
            owner.ContextAction_IsActive() || owner.IsPhaseShifted() || FDRL_CoreControlsWeapons(owner) || FDRL_IsCleanup()
        if(blocked) return
        // Rearm or another external refill cancels this old volley.
        if(weapon.GetWeaponChargeFraction()<weapon.s.fdrlNativeMissileLastDebt-0.1) return
        float interval=continuing?1.0/weapon.GetWeaponSettingFloat(eWeaponVar.fire_rate):0.2
        if(Time()-weapon.s.fdrlNativeMissileLastShot<interval) continue
        // The native offhand can stop with committed shots still pending. Use
        // its original targeting/fire path for only those missing shot indexes.
        WeaponPrimaryAttackParams attack
        attack.burstIndex=expect int(weapon.s.fdrlNativeMissileShots)
        attack.pos=owner.EyePosition()
        attack.dir=owner.GetPlayerOrNPCViewVector()
        weapon.SetWeaponBurstFireCount(expect int(weapon.s.fdrlNativeMissileBudget))
        OnWeaponPrimaryAttack_fdrl_monarch_missiles(weapon,attack)
        continuing=true
        if(weapon.s.fdrlNativeMissileShots>=weapon.s.fdrlNativeMissileBudget)
        {
            weapon.SetWeaponBurstFireCount(0)
            return
        }
    }
}
#endif

var function OnWeaponPrimaryAttack_fdrl_monarch_missiles(entity weapon,WeaponPrimaryAttackParams attack)
{
    if(!FDRL_IsMonarchMissilePlayer(weapon))
        return OnWeaponPrimaryAttack_titanweapon_shoulder_rockets(weapon,attack)
    // Keep predicted burst state in sync even when this client does not spawn
    // predicted projectiles. The native callback handles that projectile guard.
    // This native offhand survives between casts. Reset only at a new burst,
    // and read its actual six/twelve capacity rather than the borrowed ten.
    if(attack.burstIndex==0)
    {
        weapon.s.fdrlNativeMissileBudget <- FDRL_LockedMissileBudget(weapon,weapon.GetWeaponSettingInt(eWeaponVar.smart_ammo_max_targeted_burst))
        weapon.s.fdrlNativeMissileShots <- 0
        #if SERVER
        weapon.s.fdrlNativeMissileSerial <- ("fdrlNativeMissileSerial" in weapon.s?weapon.s.fdrlNativeMissileSerial:0)+1
        weapon.s.fdrlNativeMissileLastShot <- Time()
        weapon.s.fdrlNativeMissileLastDebt <- weapon.GetWeaponChargeFraction()
        entity owner=weapon.GetWeaponOwner()
        thread FDRL_FinishMonarchVolley(weapon,owner,expect int(weapon.s.fdrlNativeMissileSerial))
        #endif
    }
    if(!("fdrlNativeMissileBudget" in weapon.s) || attack.burstIndex>=weapon.s.fdrlNativeMissileBudget) return 0
    #if SERVER
    if(attack.burstIndex<weapon.s.fdrlNativeMissileShots) return 1
    #endif
    var fired=OnWeaponPrimaryAttack_titanweapon_shoulder_rockets(weapon,attack)
    // Native fallback can replace the original total with a remaining count.
    // Restore the committed total even if locks change while targets stay alive.
    weapon.SetWeaponBurstFireCount(expect int(weapon.s.fdrlNativeMissileBudget))
    weapon.s.fdrlNativeMissileShots=attack.burstIndex+1
    #if SERVER
    weapon.s.fdrlNativeMissileLastShot=Time()
    weapon.s.fdrlNativeMissileLastDebt=weapon.GetWeaponChargeFraction()
    #endif
    return fired
}

var function OnWeaponPrimaryAttack_fdrl_missiles(entity weapon,WeaponPrimaryAttackParams attack)
{
    // The native controller may request another burst while the mouse is held.
    // Latch both charge and completed locks on the first shot. Later target
    // deaths must not reduce a volley that has already been committed.
    if(!("fdrlMissileBudget" in weapon.s))
    {
        weapon.s.fdrlMissileBudget <- FDRL_LockedMissileBudget(weapon,10)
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
