untyped
globalize_all_functions

// Run ownership stays in the existing shared/Pilot collections. Only live,
// body-specific movement and recharge fractions belong on entities.
void function FDRL_PassivesInit()
{
    AddCallback_OnNPCKilled(FDRL_PassiveKill)
    AddCallback_OnPlayerKilled(FDRL_PassiveKill)
}

bool function FDRL_AntiTitanWeapon(string name)
{
    return ["mp_weapon_mgl","mp_weapon_rocket_launcher","mp_weapon_arc_launcher","mp_weapon_defender"].contains(name)
}

void function FDRL_PassiveTitanThink(entity titan,var build)
{
    entity soul=titan.GetTitanSoul()
    if(!IsValid(soul)) return
    if(!("fdrlLastDamageAt" in soul.s)) soul.s.fdrlLastDamageAt <- Time()
    float previous="fdrlShieldTickAt" in soul.s?FDRL_Number(soul.s.fdrlShieldTickAt):Time()
    soul.s.fdrlShieldTickAt <- Time()
    if(!build.augments.contains("shield_recovery") || FDRL_IsCleanup() || !IsAlive(titan) ||
        titan.ContextAction_IsActive() || Time()-FDRL_Number(soul.s.fdrlLastDamageAt)<5.0) return
    float elapsed=min(1.0,max(0.0,Time()-previous))
    int amount=int(floor(soul.GetShieldHealthMax()*0.10*elapsed))
    if(amount>0) soul.SetShieldHealth(minint(soul.GetShieldHealthMax(),soul.GetShieldHealth()+amount))
}

void function FDRL_PassiveKill(entity victim,entity attacker,var info)
{
    if(GAMETYPE!="fd" || FDRL_IsCleanup() || GetGameState()!=eGameState.Playing || !IsValid(victim) ||
        info==null || "fdrlPassiveKillDone" in victim.s || DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId.round_end) return
    var context=FDRL_DamageContext(DamageInfo_GetInflictor(info))
    if(context==null) context=FDRL_DamageContext(attacker)
    if(context==null) return
    entity player=FDRL_PlayerForRun(context.run)
    if(!IsValidPlayer(player) || !IsEnemyTeam(victim.GetTeam(),player.GetTeam())) return
    victim.s.fdrlPassiveKillDone <- true
    var run=context.run
    if(!run.titanless && context.type in run.builds)
    {
        var build=run.builds[context.type]
        if(victim.IsTitan() && build.augments.contains("execution_cover"))
            FDRL_KillSmoke(victim.GetOrigin(),player,attacker,context)
        if(victim.GetClassName()=="npc_super_spectre" && build.augments.contains("reaper_salvage"))
        {
            entity titan=player.IsTitan()?player:player.GetPetTitan()
            if(IsValid(titan) && IsAlive(titan) && titan.IsTitan())
            {
                entity soul=titan.GetTitanSoul()
                if(IsValid(soul)) soul.SetShieldHealth(minint(soul.GetShieldHealthMax(),soul.GetShieldHealth()+int(soul.GetShieldHealthMax()*0.25)))
            }
        }
    }
    // Benefits only apply to living Pilots on foot, including Titanless. Damage
    // from an Auto-Titan or another owned Titan source is not a Pilot kill.
    if(!context.pilot || !IsAlive(player) || player.IsTitan()) return
    if(run.pilotAugments.contains("ordnance_scavenger")) FDRL_OrdnanceScavenge(player)
    if(run.pilotAugments.contains("hit_and_run"))
    {
        if("fdrlHitRunEffect" in player.s) StatusEffect_Stop(player,expect int(player.s.fdrlHitRunEffect))
        player.s.fdrlHitRunEffect <- StatusEffect_AddTimed(player,eStatusEffect.speed_boost,0.25,3.0,0.0)
        player.s.fdrlHitRunUntil <- Time()+3.0
    }
}

void function FDRL_OrdnanceScavenge(entity player)
{
    entity weapon=player.GetOffhandWeapon(OFFHAND_ORDNANCE)
    if(!IsValid(weapon)) return
    int capacity=weapon.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)
    if(capacity<=0) return
    int clip=weapon.GetWeaponPrimaryClipCount()
    if(!("fdrlScavengeWeapon" in player.s) || player.s.fdrlScavengeWeapon!=weapon)
    {
        player.s.fdrlScavengeWeapon <- weapon
        player.s.fdrlScavengeFraction <- 0.0
    }
    if(clip>=capacity) { player.s.fdrlScavengeFraction=0.0; return }
    float progress=FDRL_Number(player.s.fdrlScavengeFraction)+maxint(1,weapon.GetWeaponSettingInt(eWeaponVar.ammo_per_shot))*0.20
    int restored=int(floor(progress+0.0001))
    weapon.SetWeaponPrimaryClipCount(minint(capacity,clip+restored))
    player.s.fdrlScavengeFraction=clip+restored>=capacity?0.0:progress-restored
}

void function FDRL_KillSmoke(vector origin,entity player,entity attacker,var context)
{
    entity source=CreateOncePerTickDamageInflictorHelper(6.0)
    source.s.fdrlDamageContext <- context
    source.SetOwner(player)
    SmokescreenStruct smoke
    smoke.isElectric=true
    smoke.ownerTeam=player.GetTeam()
    smoke.attacker=IsValid(attacker)?attacker:player
    smoke.inflictor=source
    smoke.weaponOrProjectile=source
    smoke.origin=origin
    smoke.angles=<0,0,0>
    smoke.lifetime=5.0
    smoke.damageInnerRadius=320.0
    smoke.damageOuterRadius=375.0
    smoke.dpsPilot=45
    smoke.dpsTitan=450
    smoke.damageDelay=1.0
    smoke.fxOffsets=[< -200,0,20>,<0,200,20>,<0,-200,20>,<0,0,148>,< -200,0,148>]
    Smokescreen(smoke)
}

void function FDRL_PilotPassivesReset(entity player)
{
    if("fdrlHitRunEffect" in player.s)
    {
        StatusEffect_Stop(player,expect int(player.s.fdrlHitRunEffect))
        delete player.s.fdrlHitRunEffect
    }
    foreach(string key in ["fdrlHitRunUntil","fdrlScavengeWeapon","fdrlScavengeFraction","fdrlPassiveKillDone"])
        if(key in player.s) delete player.s[key]
    player.s.fdrlTripleUsed <- false
    player.s.fdrlTripleArmed <- false
    player.s.fdrlDoubleJumpAt <- -1.0
    player.s.fdrlAirSampleAt <- -1.0
}

void function FDRL_PilotPassivesAttach(entity player)
{
    AddPlayerMovementEventCallback(player,ePlayerMovementEvents.DOUBLE_JUMP,FDRL_PilotDoubleJump)
    AddPlayerMovementEventCallback(player,ePlayerMovementEvents.TOUCH_GROUND,FDRL_PilotLanded)
    AddPlayerMovementEventCallback(player,ePlayerMovementEvents.JUMP,FDRL_PilotNativeJump)
    AddPlayerMovementEventCallback(player,ePlayerMovementEvents.BEGIN_WALLRUN,FDRL_PilotNativeJump)
    AddButtonPressedPlayerInputCallback(player,IN_JUMP,FDRL_PilotJumpPressed)
    AddButtonReleasedPlayerInputCallback(player,IN_JUMP,FDRL_PilotJumpReleased)
    FDRL_PilotPassivesReset(player)
    thread FDRL_PilotMomentumSamples(player)
}

void function FDRL_PilotDoubleJump(entity player)
{
    if(!player.IsTitan())
    {
        player.s.fdrlDoubleJumpAt <- Time()
        player.s.fdrlTripleArmed <- false
    }
}

void function FDRL_PilotNativeJump(entity player)
{
    // A wall jump can restore the native double jump. Let that jump run first;
    // wall contact alone must not refill the extra jump's landing-only budget.
    player.s.fdrlDoubleJumpAt <- -1.0
    player.s.fdrlTripleArmed <- false
}

void function FDRL_PilotJumpReleased(entity player)
{
    // Arm on release after the native double jump, not an arbitrary time delay.
    player.s.fdrlTripleArmed <- player.s.fdrlDoubleJumpAt>=0.0 && !player.s.fdrlTripleUsed
}

void function FDRL_PilotJumpPressed(entity player)
{
    if(!IsAlive(player) || player.IsTitan() || player.IsOnGround() || player.IsPhaseShifted() ||
        player.GetParent()!=null || player.ContextAction_IsActive() || player.IsWallRunning() || player.IsWallHanging() || FDRL_IsCleanup() ||
        !FDRL_PilotHasAugment(player,"triple_jump") || player.s.fdrlTripleUsed ||
        !player.s.fdrlTripleArmed || player.s.fdrlDoubleJumpAt<0.0) return
    player.s.fdrlTripleUsed=true
    player.s.fdrlTripleArmed=false
    vector velocity=player.GetVelocity()
    player.SetVelocity(<velocity.x,velocity.y,270.0>)
    EmitSoundOnEntityOnlyToPlayer(player,player,"Jumpjet_Jet_Start_1P")
    EmitSoundOnEntityExceptToPlayer(player,player,"Jumpjet_Jet_Start_3P")
}

void function FDRL_PilotMomentumSamples(entity player)
{
    player.EndSignal("OnDestroy")
    while(true)
    {
        if(FDRL_IsCleanup() || !FDRL_PilotHasAugment(player,"ordnance_scavenger"))
            foreach(string key in ["fdrlScavengeWeapon","fdrlScavengeFraction"])
                if(key in player.s) delete player.s[key]
        if(IsAlive(player) && !player.IsTitan() && !player.IsOnGround() && player.GetParent()==null && !player.ContextAction_IsActive())
        {
            player.s.fdrlAirVelocity <- player.GetVelocity()
            player.s.fdrlAirOrigin <- player.GetOrigin()
            player.s.fdrlAirSampleAt <- Time()
        }
        if((!IsAlive(player) || player.IsTitan() || !FDRL_PilotHasAugment(player,"hit_and_run") || FDRL_IsCleanup()) && "fdrlHitRunEffect" in player.s)
        {
            StatusEffect_Stop(player,expect int(player.s.fdrlHitRunEffect))
            delete player.s.fdrlHitRunEffect
            if("fdrlHitRunUntil" in player.s) delete player.s.fdrlHitRunUntil
        }
        WaitFrame()
    }
}

void function FDRL_PilotLanded(entity player)
{
    player.s.fdrlTripleUsed <- false
    player.s.fdrlTripleArmed <- false
    player.s.fdrlDoubleJumpAt <- -1.0
    if(!IsAlive(player) || player.IsTitan() || player.GetParent()!=null || player.ContextAction_IsActive() ||
        FDRL_IsCleanup() || !FDRL_PilotHasAugment(player,"soft_landing") ||
        !("fdrlAirVelocity" in player.s) || Time()-FDRL_Number(player.s.fdrlAirSampleAt)>0.1 ||
        Distance(player.GetOrigin(),expect vector(player.s.fdrlAirOrigin))>128.0) return
    vector before=expect vector(player.s.fdrlAirVelocity)
    if(before.z>= -100.0) return
    vector horizontal=<before.x,before.y,0>
    if(Length(horizontal)<100.0) return
    vector origin=player.GetOrigin()+<0,0,8>
    TraceResults room=TraceHull(origin,origin+Normalize(horizontal)*24.0,< -16,-16,0>,<16,16,52>,[player],player.GetPhysicsSolidMask(),TRACE_COLLISION_GROUP_NONE)
    if(room.fraction<1.0 || room.startSolid) return
    vector current=player.GetVelocity()
    if(Length(<current.x,current.y,0>)<Length(horizontal)*0.90)
        player.SetVelocity(<horizontal.x*0.90,horizontal.y*0.90,current.z>)
}
