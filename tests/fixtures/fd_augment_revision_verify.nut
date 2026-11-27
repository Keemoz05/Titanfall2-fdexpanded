untyped
globalize_all_functions

#if CLIENT
void function FDRevision_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_revision_input",void function(array<string> args)
    {
        if(args.len()!=1) return
        RunUIScript("FDAbility_CloseMenus")
        string command=args[0]=="+jump"?"+ability 3":args[0]=="-jump"?"-ability 3":args[0]
        GetLocalClientPlayer().ClientCommand(command)
    })
}
#endif

#if SERVER
void function FDRevision_Check(var ok,string message)
{
    if(!ok) throw "Augment revision: "+message
}

void function FDRevision_Server(entity player)
{
    FDRL_TestModel()
    table legacy=FDRL_NewRun()
    FDRL_Prepare(legacy,0)
    legacy.defender="ion"
    legacy.shared.augments=["vortex_shield","phase_dash","tripwire","afterburner","energy_siphon"]
    legacy.shared.abilityKeys={vortex_shield=1,phase_dash=2,tripwire=3,energy_siphon=4}
    legacy.reward.cards=["tripwire","vortex_shield","afterburner"]
    legacy.reward.used=[0,0,0]
    FDRevision_Check(FDRL_ValidateRunSnapshot(legacy),"old removed-power keys/ownership/cards rejected")
    FDRL_SyncBuilds(legacy)
    FDRevision_Check(legacy.shared.augments.len()==5 && legacy.shared.abilityKeys.len()==2 &&
        legacy.shared.abilityKeys.phase_dash==1 && legacy.shared.abilityKeys.energy_siphon==2,"legacy ownership lost or active keys not compact")
    foreach(string id in ["tripwire","vortex_shield","afterburner"])
        FDRevision_Check(!FDRL_POOL.contains(id) && !legacy.builds.ion.augments.contains(id) && FDRL_BuyBlocked(legacy,id)!="" && !FDRL_OfferEligible(legacy,"ion",id),"removed ID still usable/offered: "+id)
    legacy.retry <- FDRL_NewRetryRecord(0)
    legacy.retry.paid=[{kind="augment",ref="tripwire",cost=750},{kind="augment",ref="afterburner",cost=500}]
    FDRevision_Check(FDRL_RetryRefundRun(legacy)==1250 && FDRL_RetryRefundRun(legacy)==0 &&
        legacy.shared.augments.contains("vortex_shield"),"legacy actual-price refund/earlier ownership failed")
    FDRevision_Check(FDRL_Category("execution_cover")=="Firepower","smoke category not moved")
    table pilot=FDRL_NewRun()
    FDRevision_Check(FDRL_GrantPilotAugment(pilot,"movement_demon"),"first combo rejected")
    foreach(string id in ["triple_jump","soft_landing","at_magazines"])
        FDRevision_Check(FDRL_GrantPilotAugment(pilot,id),"passive consumed combo slot: "+id)
    FDRevision_Check(!FDRL_GrantPilotAugment(pilot,"cloak_phase") && FDRL_NewRun().pilotAugments.len()==0,"combo/fresh-run rule failed")
    foreach(string id in ["ordnance_scavenger","hit_and_run"])
        FDRevision_Check(FDRL_IsRetiredAugment(id) && !FDRL_GrantPilotAugment(pilot,id) && !FDRL_OfferEligible(pilot,"ion",id),
            "retired Pilot augment remains obtainable: "+id)
    legacy.pilotAugments=["ordnance_scavenger","hit_and_run"]
    FDRevision_Check(FDRL_ValidateRunSnapshot(legacy),"retired Pilot ownership rejected on load")
    legacy.retry=FDRL_NewRetryRecord(0)
    legacy.retry.paid=[{kind="augment",ref="ordnance_scavenger",cost=350}]
    FDRevision_Check(FDRL_RetryRefundRun(legacy)==350 && legacy.pilotAugments.len()==1 && legacy.pilotAugments[0]=="hit_and_run",
        "Retry did not refund a retired Pilot purchase while preserving earlier ownership")
    print("[FD-NEXT] PASS 44 IDs, category totals/cap, retired keys/saves/refunds, passive/combo ownership and fresh runs")

    var run=FDRL_Run(player)
    run.pilotAugments=["ordnance_scavenger","hit_and_run","triple_jump","soft_landing","at_magazines"]
    player.TakeOffhandWeapon(OFFHAND_ORDNANCE)
    player.GiveOffhandWeapon("mp_weapon_frag_grenade",OFFHAND_ORDNANCE)
    foreach(string name in ["mp_weapon_mgl","mp_weapon_rocket_launcher","mp_weapon_arc_launcher","mp_weapon_defender"])
    {
        foreach(entity old in player.GetMainWeapons()) player.TakeWeaponNow(old.GetWeaponClassName())
        player.GiveWeapon(name)
        entity gun=player.GetMainWeapons()[0]
        int normal=gun.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)
        int rounds=normal>0?maxint(0,normal-1):0
        if(normal>0) gun.SetWeaponPrimaryClipCount(rounds)
        int reserve=gun.GetWeaponPrimaryAmmoCount()
        FDRL_Apply(player)
        FDRevision_Check(gun.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)==(normal>0?normal*2:normal),"wrong AT capacity: "+name)
        if(normal>0) FDRevision_Check(gun.GetWeaponPrimaryClipCount()==rounds,"capacity purchase refilled ammo: "+name)
        FDRevision_Check(gun.GetWeaponPrimaryAmmoCount()==reserve,"reserve ammo changed: "+name)
        FDRL_Apply(player)
        FDRevision_Check(gun.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)==(normal>0?normal*2:normal),"capacity compounded: "+name)
        run.pilotAugments.fastremovebyvalue("at_magazines")
        FDRL_Apply(player)
        FDRevision_Check(gun.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)==normal,"capacity removal did not restore baseline: "+name)
        run.pilotAugments.append("at_magazines")
    }
    foreach(entity old in player.GetMainWeapons()) player.TakeWeaponNow(old.GetWeaponClassName())
    player.GiveWeapon("mp_weapon_mgl",["extended_ammo"])
    entity mgl=player.GetMainWeapons()[0]
    FDRL_Apply(player)
    FDRevision_Check(mgl.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)==16,"extended MGL capacity should be 8 -> 16")
    player.GiveWeapon("mp_weapon_rspn101")
    entity primary=null
    foreach(entity candidate in player.GetMainWeapons()) if(candidate.GetWeaponClassName()=="mp_weapon_rspn101") primary=candidate
    FDRevision_Check(IsValid(primary),"ordinary primary fixture missing")
    int rifleCapacity=primary.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)
    FDRL_Apply(player)
    FDRevision_Check(primary.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)==rifleCapacity,"ordinary primary magazine changed")
    print("[FD-NEXT] PASS native four AT weapons, extended MGL 16 rounds, ordinary primary exclusion, no compounding/refill/reserve changes")

    entity grenade=player.GetOffhandWeapon(OFFHAND_ORDNANCE)
    grenade.SetWeaponPrimaryClipCount(0)
    for(int i=0;i<5;i++)
    {
        entity enemy=CreateSoldier(TEAM_IMC,player.GetOrigin()+<500,0,0>,<0,180,0>)
        DispatchSpawn(enemy)
        enemy.EnableNPCFlag(NPC_IGNORE_ALL)
        enemy.TakeDamage(100000,player,primary,{weapon=primary,scriptType=DF_BULLET,damageSourceId=eDamageSourceId.mp_weapon_rspn101})
    }
    FDRevision_Check(grenade.GetWeaponPrimaryClipCount()==0 && StatusEffect_Get(player,eStatusEffect.speed_boost)<0.01,
        "retired Pilot augments still activate on kills")
    FDRL_PilotPassivesReset(player)
    print("[FD-NEXT] PASS legacy Pilot ownership no longer restores ordnance or increases speed on kills")

    // Direct callbacks test impulse budgeting. The later native input sequence
    // checks that the same callbacks are reached from actual jump commands.
    vector ground=player.GetOrigin()
    player.SetOrigin(ground+<0,0,220>)
    player.SetVelocity(<100,0,0>)
    wait 0.05
    FDRL_PilotDoubleJump(player)
    FDRL_PilotJumpReleased(player)
    wait 0.07
    FDRL_PilotJumpPressed(player)
    FDRevision_Check(player.s.fdrlTripleUsed && player.GetVelocity().z>250.0,"third-jump impulse missing")
    player.SetVelocity(<100,0,0>)
    FDRL_PilotJumpPressed(player)
    FDRevision_Check(fabs(player.GetVelocity().z)<0.01,"fourth jump accepted")
    FDRL_PilotLanded(player)
    FDRevision_Check(!player.s.fdrlTripleUsed,"landing did not reset extra jump")
    player.SetOrigin(ground)
    player.SetVelocity(<0,0,0>)
    wait 0.5
    ServerToClientStringCommand(player,"fd_revision_input +jump")
    wait 0.08
    ServerToClientStringCommand(player,"fd_revision_input -jump")
    wait 0.18
    ServerToClientStringCommand(player,"fd_revision_input +jump")
    wait 0.08
    ServerToClientStringCommand(player,"fd_revision_input -jump")
    wait 0.18
    ServerToClientStringCommand(player,"fd_revision_input +jump")
    wait 0.08
    ServerToClientStringCommand(player,"fd_revision_input -jump")
    FDRevision_Check(player.s.fdrlTripleUsed,"native third jump input did not reach the extra-jump callback")
    wait 2.0
    FDRevision_Check(player.IsOnGround() && !player.s.fdrlTripleUsed,"native landing failed to reset jump budget")
    print("[FD-NEXT] PASS native jump input, one extra jump, fourth-jump rejection and landing reset")

    player.s.fdrlAirVelocity <- <350,0,-200>
    player.s.fdrlAirOrigin <- player.GetOrigin()
    player.s.fdrlAirSampleAt <- Time()
    player.SetVelocity(<50,0,0>)
    FDRL_PilotLanded(player)
    FDRevision_Check(fabs(player.GetVelocity().x-315.0)<0.1,"Soft Landing failed to restore 90% horizontal momentum")
    FDRevision_Check(fabs(player.GetVelocity().z)<0.1,"Soft Landing added vertical velocity")
    player.SetVelocity(<400,0,0>)
    FDRL_PilotLanded(player)
    FDRevision_Check(fabs(player.GetVelocity().x-400.0)<0.1,"Soft Landing removed existing faster movement")
    player.SetVelocity(<0,0,0>)
    print("[FD-NEXT] PASS native landing callback restores 90% horizontal momentum without vertical boost or reducing faster motion")

    waitthread FDRevision_Titan(player,"tone")
    waitthread FDRevision_DefenseDamage(player)
    FDRevision_Check("fdRevisionDefensePassed" in player.s && player.s.fdRevisionDefensePassed,"damage child did not finish")
    entity soul=player.GetTitanSoul()
    run.shared.augments=["shield_recovery"]
    FDRL_Apply(player)
    soul.SetShieldHealth(0)
    soul.s.fdrlLastDamageAt <- Time()
    wait 1.0
    FDRevision_Check(soul.GetShieldHealth()==0,"shield recovery ignored ten-second damage delay")
    wait 10.2
    FDRevision_Check(soul.GetShieldHealth()>0 && soul.GetShieldHealth()<=soul.GetShieldHealthMax(),"shield recovery did not start/cap")
    run.shared.augments=["reaper_salvage"]
    FDRL_Apply(player)
    soul.SetShieldHealth(0)
    entity reaper=CreateSuperSpectre(TEAM_IMC,player.GetOrigin()+<800,0,0>,<0,180,0>)
    DispatchSpawn(reaper)
    reaper.EnableNPCFlag(NPC_IGNORE_ALL)
    reaper.TakeDamage(100000,player,player.GetMainWeapons()[0],{scriptType=DF_BULLET,damageSourceId=eDamageSourceId.mp_titanweapon_sticky_40mm})
    FDRevision_Check(soul.GetShieldHealth()==int(soul.GetShieldHealthMax()*0.25),"Reaper kill shield return missing/duplicated")
    print("[FD-NEXT] PASS timed shield recovery and real Reaper kill shield salvage")
    waitthread FDRevision_Ronin(player)
    FDRevision_Check("fdRevisionRoninPassed" in player.s && player.s.fdRevisionRoninPassed,"Ronin child did not finish")
    waitthread FDRevision_Weakpoints(player)
    FDRevision_Check("fdRevisionWeakpointsPassed" in player.s && player.s.fdRevisionWeakpointsPassed,"weak-point child did not finish")
    waitthread FDRevision_Smoke(player)
    FDRevision_Check("fdRevisionSmokePassed" in player.s && player.s.fdRevisionSmokePassed,"smoke child did not finish")
    waitthread FDRevision_GroundRespawn(player)
    FDRevision_Check("fdRevisionRespawnPassed" in player.s && player.s.fdRevisionRespawnPassed,"respawn child did not finish")

    run.pilotAugments=["ordnance_scavenger","hit_and_run","triple_jump","soft_landing","at_magazines"]
    run.shared.augments=["blast_plating","reaper_salvage","shield_recovery","weakpoint_specialist","execution_cover","tripwire","vortex_shield","afterburner"]
    FDRL_SyncBuilds(run)
    table checkpoint=FDRL_CaptureCheckpoint()
    FDRevision_Check(FDRL_CheckpointValid(checkpoint),"new/legacy ownership checkpoint rejected")
    FDRevision_Check(FDRL_StoreSave("run",expect string(checkpoint.identity),checkpoint),"checkpoint write failed")
    table loaded=FDRL_StoreLoad("run",true)
    FDRevision_Check(loaded.ok && FDRL_JSONEqual(loaded.payload,checkpoint),"checkpoint read-back changed ownership")
    print("[FD-NEXT] PASS native checkpoint disk round trip with new passives and retained removed ownership")
    SetConVarInt("fd_next_done",1)
}

void function FDRevision_Titan(entity player,string type)
{
    if(player.IsTitan())
    {
        entity old=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
        DispatchSpawn(old)
        TitanBecomesPilot(player,old)
        wait 1.0
        old.Destroy()
        wait 0.3
    }
    entity pet=player.GetPetTitan()
    if(IsValid(pet)) pet.Destroy()
    vector spawn=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist(type),spawn,<0,0,0>)
    DispatchSpawn(npc)
    wait 0.3
    PilotBecomesTitan(player,npc)
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    FDRL_Apply(player)
}

void function FDRevision_Ronin(entity player)
{
    waitthread FDRevision_Titan(player,"ronin")
    entity soul=player.GetTitanSoul()
    var run=FDRL_Run(player)
    run.shared.augments=["backup_xo16"]
    FDRL_EvolutionCommand(player,["sword_arc","on"])
    FDRL_Apply(player)
    entity nativeArc=player.GetOffhandWeapon(OFFHAND_RIGHT)
    FDRevision_Check(nativeArc.GetWeaponClassName()=="mp_titanweapon_arc_wave","native Ronin Q missing")
    // Use the native Core entry directly; this avoids relying on a user bind.
    player.GetTitanSoul().SetCoreChargeStartTime(Time()-1.0)
    player.GetTitanSoul().SetCoreChargeExpireTime(Time()+30.0)
    entity core=player.GetOffhandWeapon(OFFHAND_EQUIPMENT)
    WeaponPrimaryAttackParams attack
    attack.pos=player.EyePosition();attack.dir=player.GetViewVector();attack.burstIndex=0
    OnAbilityStart_Shift_Core(core,attack)
    wait 0.5
    entity sword=player.GetMeleeWeapon()
    int count=player.GetMainWeapons().len()
    int ammo=nativeArc.GetWeaponPrimaryClipCount()
    entity target=FDRevision_Enemy(player,<600,0,0>)
    table waves={hits=0}
    AddEntityCallback_OnPostDamaged(target,void function(entity victim,var info) : (waves)
    {if(DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId.mp_titanweapon_arc_wave && DamageInfo_GetDamage(info)>0.0) waves.hits++})
    player.SnapEyeAngles(VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition()))
    TitanUnsyncedMelee(player)
    float begin=Time()
    float deadline=Time()+1.5
    while(Time()<deadline && "fdEvoSwordArmed" in player.GetTitanSoul().s) WaitFrame()
    FDRevision_Check(!("fdEvoSwordArmed" in player.GetTitanSoul().s) && Time()-begin<0.65,"wave did not release at native cut event")
    FDRevision_Check(player.GetMainWeapons().len()==count && nativeArc.GetWeaponPrimaryClipCount()==ammo &&
        PlayerHasPassive(player,ePassives.PAS_SHIFT_CORE),"automatic wave changed inventory/ammo or ended native Sword Core")
    wait 1.0
    FDRevision_Check(waves.hits==1,"missed sword swing did not emit exactly one damaging Arc Wave")
    int beforeQ=nativeArc.GetWeaponPrimaryClipCount()
    ServerToClientStringCommand(player,"fd_revision_input +offhand0")
    wait 0.1
    ServerToClientStringCommand(player,"fd_revision_input -offhand0")
    wait 1.5
    FDRevision_Check(PlayerHasPassive(player,ePassives.PAS_SHIFT_CORE) && player.GetActiveWeapon()==sword,"native Q did not return to Sword Core sword")
    FDRevision_Check(nativeArc.GetWeaponPrimaryClipCount()<beforeQ && waves.hits==2,"native Q did not actually fire its own Arc Wave")
    FDRevision_Check(player.GetMainWeapons().len()==count,"Q lost a backup gun")
    int before=expect int(waves.hits)
    TitanUnsyncedMelee(player)
    soul.SetCoreChargeExpireTime(Time()-1.0)
    wait 1.0
    FDRevision_Check(waves.hits==before,"cancelled Sword Core swing emitted a wave")
    target.Destroy()
    print("[FD-NEXT] PASS native Sword Core cut timing and real wave damage, cancellation, no inventory/ammo changes, Q returns to sword with XO-16 retained")
    player.s.fdRevisionRoninPassed <- true
}

entity function FDRevision_Enemy(entity player,vector offset)
{
    foreach(entity ally in GetNPCArrayOfTeam(TEAM_MILITIA))
        if(ally.IsTitan() && ally.GetTitanSoul()!=player.GetTitanSoul()) ally.Destroy()
    entity target=CreateNPCTitan("titan_atlas",TEAM_IMC,player.GetOrigin()+offset,<0,180,0>)
    SetSpawnOption_AISettings(target,"npc_titan_atlas_tracker")
    DispatchSpawn(target)
    target.EnableNPCFlag(NPC_IGNORE_ALL)
    target.SetMaxHealth(500000)
    target.SetHealth(500000)
    target.GetTitanSoul().SetShieldHealth(0)
    return target
}

void function FDRevision_DefenseDamage(entity player)
{
    var run=FDRL_Run(player)
    entity source=FDRevision_Enemy(player,<700,400,0>)
    entity gun=source.GetMainWeapons()[0]
    entity soul=player.GetTitanSoul()
    player.ClearInvulnerable()
    player.SetNoTarget(true)
    array<int> amounts
    foreach(array ownership in [[],["blast_plating"],["blast_plating","core_guard"]])
    {
        run.shared.augments=ownership
        FDRL_Apply(player)
        soul.s.fdrlCoreGuardUntil <- ownership.contains("core_guard")?Time()+3.0:0.0
        soul.SetShieldHealth(0)
        player.SetHealth(player.GetMaxHealth())
        int before=player.GetHealth()
        player.TakeDamage(1000,source,gun,{weapon=gun,scriptType=DF_EXPLOSION,damageSourceId=eDamageSourceId.mp_titanweapon_sticky_40mm})
        amounts.append(before-player.GetHealth())
    }
    FDRevision_Check(amounts[0]>0 && abs(amounts[1]-int(amounts[0]*0.70))<=1 &&
        abs(amounts[2]-int(amounts[0]*0.49))<=1,"30% Blast Plating/Core Guard reductions failed: "+EncodeJSON({damage=amounts}))
    player.SetInvulnerable()
    source.Destroy()
    print("[FD-NEXT] PASS real incoming explosions: Blast Plating 30%, Core Guard 30%, multiplicative 49% remaining damage")
    player.s.fdRevisionDefensePassed <- true
}

void function FDRevision_Weakpoints(entity player)
{
    waitthread FDRevision_Titan(player,"northstar")
    var run=FDRL_Run(player)
    entity gun=player.GetMainWeapons()[0]
    foreach(bool reaper in [false,true]) foreach(float charge in [0.0,1.0])
    {
        table hit={damage=0.0,critical=false}
        float normal=0.0
        float heightFound=0.0
        foreach(float height in [190.0,170.0,210.0,150.0,130.0,110.0,90.0,70.0])
        {
            run.shared.augments=[]
            FDRL_Apply(player)
            entity target=FDRevision_WeakpointTarget(player,reaper,hit)
            wait 1.0
            hit.damage=0.0;hit.critical=false
            gun.SetWeaponChargeFractionForced(charge)
            WeaponPrimaryAttackParams attack
            attack.pos=target.GetOrigin()+< -300,0,190>
            attack.dir=Normalize(target.GetOrigin()+<0,0,height>-attack.pos)
            attack.burstIndex=0
            OnWeaponNpcPrimaryAttack_titanweapon_sniper(gun,attack)
            wait 0.8
            target.Destroy()
            if(hit.critical && hit.damage>0.0) { normal=FDRL_Number(hit.damage);heightFound=height;break }
        }
        FDRevision_Check(normal>0.0,"no real weak-point baseline; reaper="+reaper+" charge="+charge)
        run.shared.augments=["weakpoint_specialist"]
        FDRL_Apply(player)
        foreach(float height in [heightFound,190.0,170.0,210.0,150.0,130.0,110.0,90.0,70.0])
        {
            entity target=FDRevision_WeakpointTarget(player,reaper,hit)
            wait 1.0
            hit.damage=0.0;hit.critical=false
            gun.SetWeaponChargeFractionForced(charge)
            WeaponPrimaryAttackParams attack
            attack.pos=target.GetOrigin()+< -300,0,190>
            attack.dir=Normalize(target.GetOrigin()+<0,0,height>-attack.pos)
            attack.burstIndex=0
            OnWeaponNpcPrimaryAttack_titanweapon_sniper(gun,attack)
            wait 0.8
            target.Destroy()
            if(hit.critical && hit.damage>0.0) break
        }
        print("[FD-NEXT] Weakpoint comparison reaper="+reaper+" charge="+charge+" baseline="+normal+" actual="+hit.damage+" critical="+hit.critical)
        FDRevision_Check(hit.critical && fabs(FDRL_Number(hit.damage)-normal*1.25)<=2.0,
            "weak-point damage is not 25%; reaper="+reaper+" charge="+charge+" base="+normal+" actual="+hit.damage)
    }
    print("[FD-NEXT] PASS real Railgun weak-point projectiles +25% on Titans/Reapers at zero and full charge")
    player.s.fdRevisionWeakpointsPassed <- true
}

entity function FDRevision_WeakpointTarget(entity player,bool reaper,table hit)
{
    entity target
    if(reaper)
    {
        target=CreateSuperSpectre(TEAM_IMC,player.GetOrigin()+<1000,0,0>,<0,180,0>)
        DispatchSpawn(target)
        target.EnableNPCFlag(NPC_IGNORE_ALL)
        target.SetMaxHealth(500000)
        target.SetHealth(500000)
    }
    else target=FDRevision_Enemy(player,<1000,0,0>)
    target.SetNPCMoveSpeedScale(0.01)
    target.SetVelocity(<0,0,0>)
    AddEntityCallback_OnPostDamaged(target,void function(entity victim,var info) : (hit)
    {
        if(DamageInfo_GetDamageSourceIdentifier(info)!=eDamageSourceId.mp_titanweapon_sniper) return
        hit.damage=DamageInfo_GetDamage(info)
        hit.critical=(DamageInfo_GetCustomDamageType(info)&DF_CRITICAL)!=0
    })
    return target
}

void function FDRevision_Smoke(entity player)
{
    var run=FDRL_Run(player)
    run.shared.augments=["execution_cover"]
    FDRL_Apply(player)
    entity victim=FDRevision_Enemy(player,<700,0,0>)
    entity survivor=FDRevision_Enemy(player,<800,0,0>)
    victim.GetTitanSoul().soul.skipDoomState=true
    victim.SetHealth(100)
    int health=survivor.GetHealth()
    player.s.fdRevisionSmokeCount <- 0
    victim.TakeDamage(10000,player,player.GetMainWeapons()[0],{scriptType=DF_BULLET,damageSourceId=eDamageSourceId.mp_titanweapon_sniper})
    wait 2.2
    FDRevision_Check(!IsAlive(victim) && player.s.fdRevisionSmokeCount==1,"ordinary Titan kill did not make exactly one smoke cloud")
    FDRevision_Check(survivor.GetHealth()<health,"kill smoke did not damage the nearby enemy")
    survivor.Destroy()
    print("[FD-NEXT] PASS ordinary non-execution Titan kill creates one damaging Electric Smoke")
    player.s.fdRevisionSmokePassed <- true
}

void function FDRevision_GroundRespawn(entity player)
{
    entity old=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
    DispatchSpawn(old)
    TitanBecomesPilot(player,old)
    wait 1.0
    old.Destroy()
    wait 0.5
    entity enemy=CreateSoldier(TEAM_IMC,player.GetOrigin()+<700,0,0>,<0,180,0>)
    DispatchSpawn(enemy)
    enemy.EnableNPCFlag(NPC_IGNORE_ALL)
    player.ClearInvulnerable()
    player.TakeDamage(100000,enemy,enemy,{scriptType=DF_SKIP_DAMAGE_PROT,damageSourceId=eDamageSourceId.mp_weapon_rspn101})
    FDRevision_Check(!IsAlive(player),"Pilot death fixture failed")
    float deadline=Time()+40.0
    while(Time()<deadline && !IsAlive(player)) wait 0.05
    FDRevision_Check(IsAlive(player) && !player.IsTitan(),"normal delayed Pilot respawn did not occur")
    for(int i=0;i<30;i++)
    {
        FDRevision_Check(player.GetParent()==null && !player.ContextAction_IsActive(),"respawn entered a ship/pod/context sequence")
        WaitFrame()
    }
    FDRevision_Check(player.IsOnGround(),"respawn did not land at normal ground location")
    wait 5.3
    int health=player.GetHealth()
    player.TakeDamage(10,enemy,enemy,{damageSourceId=eDamageSourceId.mp_weapon_rspn101})
    FDRevision_Check(player.GetHealth()<health,"spawn protection did not clean up")
    enemy.Destroy()
    print("[FD-NEXT] PASS actual Pilot death, normal respawn wait, ground spawn without ship/pod and protection cleanup")
    player.s.fdRevisionRespawnPassed <- true
}
#endif
