untyped
globalize_all_functions

#if CLIENT
void function FDEvolution_VerifyClientInit()
{
    if(GetConVarString("fd_next_mode")=="combat-fixes") thread FDEvolution_PodProbe()
    AddServerToClientStringCommandCallback("fd_evo_test_capture",void function(array<string> args)
    { if(args.len()==1) GetLocalClientPlayer().ClientCommand("jpeg "+args[0]) })
    AddServerToClientStringCommandCallback("fd_evo_test_motion",void function(array<string> args)
    { thread FDEvolution_PodMotion() })
    AddServerToClientStringCommandCallback("fd_evo_test_native_pose",void function(array<string> args)
    {
        entity player=GetLocalClientPlayer()
        entity vm=player.GetViewModelEntity()
        print("[FD-NEXT] native pod pose origin="+(vm.GetOrigin()-player.EyePosition())+" angles="+vm.GetAngles()+" eye="+player.EyeAngles())
        entity cockpit=player.GetCockpit()
        print("[FD-NEXT] cockpit camera-base angles="+cockpit.GetAttachmentAngles(cockpit.LookupAttachment("CAMERA_BASE")))
    })
    AddServerToClientStringCommandCallback("fd_evo_test_input",void function(array<string> args)
    {
        if(args.len()==1)
        {
            RunUIScript("FDAbility_CloseMenus")
            GetLocalClientPlayer().ClientCommand(args[0]=="+ability"?"+ability 1":args[0]=="-ability"?"-ability 1":args[0])
        }
    })
    AddServerToClientStringCommandCallback("fd_evo_test_primary",void function(array<string> args)
    {
        entity player=GetLocalClientPlayer()
        if(args.len()!=1) return
        RunUIScript("FDAbility_CloseMenus")
        player.ClientCommand(args[0]=="on"?"+zoom":"-zoom")
        player.ClientCommand(args[0]=="on"?"+attack -8":"-attack -8")
    })
}

void function FDEvolution_PodMotion()
{
    entity player=GetLocalClientPlayer()
    float deadline=Time()+2.0
    int samples=0
    float speed=0.0
    while(Time()<deadline)
    {
        if("fdEvoTestPod" in player.s && IsValid(player.s.fdEvoTestPod))
        {
            entity pod=expect entity(player.s.fdEvoTestPod)
            entity viewmodel=player.GetViewModelEntity()
            FDNext_Check(pod.GetParent()==viewmodel,"Pod lost its native viewmodel parent")
            vector angles=viewmodel.GetAngles()
            vector expected=viewmodel.GetOrigin()+AnglesToForward(angles)*FDRL_TONE_POD_OFFSET.x-AnglesToRight(angles)*FDRL_TONE_POD_OFFSET.y+AnglesToUp(angles)*FDRL_TONE_POD_OFFSET.z
            FDNext_Check(Distance(pod.GetOrigin(),expected)<1.0,"Pod lagged behind the moving viewmodel")
            FDNext_Check(DotProduct(AnglesToForward(pod.GetAngles()),AnglesToForward(angles))>0.999 && DotProduct(AnglesToUp(pod.GetAngles()),AnglesToUp(angles))>0.999,"Pod rotation did not follow the turning viewmodel")
            FDNext_Check(DotProduct(AnglesToForward(pod.GetAngles()),AnglesToForward(player.EyeAngles()))>0.995,"Pod did not follow the player's actual aim")
            if(samples==0)
            {
                vector muzzle=pod.GetAttachmentOrigin(pod.LookupAttachment("muzzle_flash"))-viewmodel.GetOrigin()
                print("[FD-NEXT] Pod muzzle local="+<DotProduct(muzzle,AnglesToForward(angles)),-DotProduct(muzzle,AnglesToRight(angles)),DotProduct(muzzle,AnglesToUp(angles))>)
            }
            speed=max(speed,Length(player.GetVelocity()))
            samples++
            if(samples==60)
            {
                vector muzzle=pod.GetAttachmentOrigin(pod.LookupAttachment("muzzle_flash"))-viewmodel.GetOrigin()
                print("[FD-NEXT] Firing pod muzzle local="+<DotProduct(muzzle,AnglesToForward(angles)),-DotProduct(muzzle,AnglesToRight(angles)),DotProduct(muzzle,AnglesToUp(angles))>)
                player.ClientCommand("jpeg fd_next_"+GetConVarString("fd_next_label")+"-tone-moving")
            }
        }
        WaitFrame()
    }
    FDNext_Check(samples>=3 && speed>1200.0,"Pod movement check did not observe high speed; samples="+samples+" speed="+speed)
    print("[FD-NEXT] PASS render-camera pod attachment through movement/turns; samples="+samples+" speed="+speed)
    player.ClientCommand("fd_evo_motion_ack")
}

void function FDEvolution_PodProbe()
{
    wait 1.0
    entity pod=CreateClientSidePropDynamic(<0,0,0>,<0,0,0>,$"models/weapons/titan_bt_rocket_pod/atpov_titan_bt_rocket_pod_right.mdl")
    OnThreadEnd(void function() : (pod) { if(IsValid(pod)) pod.Destroy() })
    pod.RenderWithViewModels(true)
    foreach(string anim in ["draw_seq","attack_seq","holster_seq"])
    {
        print("[FD-NEXT] Native pod animation probe "+anim+" available="+pod.Anim_HasSequence(anim))
        pod.Anim_NonScriptedPlay(anim)
        wait 0.3
    }
    print("[FD-NEXT] PASS native pod sequence playback (asset component only)")
}
#endif

#if SERVER
void function FDEvolution_Check(var ok,string message)
{
    if(!ok) throw "Evolution: "+message
}

entity function FDEvolution_Titan(entity player,string type)
{
    if(player.IsTitan())
    {
        entity previous=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
        DispatchSpawn(previous)
        TitanBecomesPilot(player,previous)
        wait 1.0
        previous.Destroy()
        wait 0.3
    }
    entity old=player.GetPetTitan()
    if(IsValid(old)) old.Destroy()
    vector spawn=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist(type),spawn,<0,0,0>)
    DispatchSpawn(npc)
    wait 0.3
    PilotBecomesTitan(player,npc)
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    FDRL_Apply(player)
    return player
}

void function FDEvolution_Verify(entity player)
{
    if(GetConVarString("fd_next_mode")=="combat-fixes")
    {
        AddClientCommandCallback("fd_evo_motion_ack",bool function(entity p,array<string> args) { p.s.fdEvoMotionPassed <- true; return true })
        FDRL_EvolutionCommand(player,["all"])
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        if(!GetConVarBool("fd_evo_legion_only"))
        {
            waitthread FDEvolution_Tone(player)
            FDEvolution_Check("fdEvoTonePassed" in player.s && player.s.fdEvoTonePassed,"Tone child check failed")
        }
        if(!GetConVarBool("fd_evo_tone_only"))
        {
            waitthread FDEvolution_Legion(player)
            FDEvolution_Check("fdEvoLegionPassed" in player.s && player.s.fdEvoLegionPassed,"Legion child check failed")
        }
        player.s.fdEvoVerifyPassed <- true
        return
    }
    waitthread FDEvolution_NPCLegion(player)
    FDEvolution_Check("fdEvoNPCLegionPassed" in player.s && player.s.fdEvoNPCLegionPassed,"NPC Legion child check did not complete")
    var run=FDRL_Run(player)
    FDEvolution_Check(FDRL_EvolutionDataValid(run.shared),"old run rejected")
    FDRL_EvolutionCommand(player,["all"])
    FDEvolution_Check(run.shared.evolutions.len()==12 && run.shared.augments.len()==0,"development activation changed augment pool")
    FDEvolution_Check(FDRL_EvolutionDataValid(run.shared),"new ownership rejected")
    table invalid={evolutions=["laser_charge","laser_charge"]}
    FDEvolution_Check(!FDRL_EvolutionDataValid(invalid),"duplicate evolution accepted")
    table fresh=FDRL_NewRun()
    FDEvolution_Check(!("evolutions" in fresh.shared) || fresh.shared.evolutions.len()==0,"new start inherited evolutions")
    print("[FD-NEXT] PASS evolution ownership, old records, duplicate guards and fresh run")
    vector location=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    table record={kind="evo_trip",id="evolution_fixture_1",owner=FDRL_PlayerIdentity(player),type="ion",
        points=[FDRL_VectorData(location),FDRL_VectorData(location+<140,0,0>),FDRL_VectorData(location+<140,140,0>)],health=[200,250,300],remaining=9.0}
    FDRL_EvolutionTripRestore(player,record)
    FDRL_EvolutionTripRestore(player,record)
    array traps=FDRL_EvolutionTripCapture()
    FDEvolution_Check(traps.len()==1 && traps[0].health[0]==200,"trap restore lost health or duplicated a set")
    table snapshot=FDRL_CaptureCheckpoint()
    FDEvolution_Check(FDRL_CheckpointValid(snapshot),"evolution checkpoint rejected")
    FDEvolution_Check(FDRL_StoreSave("run",expect string(snapshot.identity),snapshot),"evolution checkpoint write failed")
    table saved=FDRL_StoreLoad("run",true)
    FDEvolution_Check(saved.ok && FDRL_JSONEqual(saved.payload,snapshot),"evolution checkpoint read changed data")
    FDRL_EvolutionTripClear()
    FDRL_RestoreEquipment(expect array(saved.payload.equipment))
    traps=FDRL_EvolutionTripCapture()
    FDEvolution_Check(traps.len()==1 && traps[0].health[0]==200 && traps[0].remaining>0.0,"trap checkpoint restore lost rearm or health")
    FDRL_EvolutionTripClear()
    print("[FD-NEXT] PASS evolution checkpoint disk read/write, native trap health/timer and duplicate-free reconstruction")
    FDEvolution_Check(FDRL_RunStorageAvailable(),"saving disabled")
    GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
    if(!GetConVarBool("fd_evo_world_only"))
    {
    waitthread FDEvolution_Legion(player)
    FDEvolution_Check("fdEvoLegionPassed" in player.s && player.s.fdEvoLegionPassed,"Legion child check did not complete")
    if(GetConVarBool("fd_evo_legion_only"))
    {
        player.s.fdEvoVerifyPassed <- true
        return
    }
    waitthread FDEvolution_Laser(player)
    FDEvolution_Check("fdEvoLaserPassed" in player.s && player.s.fdEvoLaserPassed,"Laser child check did not complete")
    waitthread FDEvolution_Scorch(player)
    FDEvolution_Check("fdEvoScorchPassed" in player.s && player.s.fdEvoScorchPassed,"Scorch child check did not complete")
    waitthread FDEvolution_Tone(player)
    FDEvolution_Check("fdEvoTonePassed" in player.s && player.s.fdEvoTonePassed,"Tone child check did not complete")
    }
    waitthread FDEvolution_World(player)
    FDEvolution_Check("fdEvoWorldPassed" in player.s && player.s.fdEvoWorldPassed,"world-effect child check did not complete")
    player.s.fdEvoVerifyPassed <- true
}

void function FDEvolution_NPCLegion(entity player)
{
    foreach(int team in [TEAM_MILITIA,TEAM_IMC])
    {
        entity npc=CreateNPCTitan("titan_ogre_minigun",team,player.GetOrigin()+<0,2000,0>,<0,0,0>)
        SetSpawnOption_AISettings(npc,"npc_titan_ogre_minigun")
        npc.ai.titanSpawnLoadout.setFile="titan_ogre_minigun"
        npc.ai.titanSpawnLoadout.titanClass=GetTitanClassFromSetFile("titan_ogre_minigun")
        OverwriteLoadoutWithDefaultsForSetFile(npc.ai.titanSpawnLoadout)
        DispatchSpawn(npc)
        npc.EnableNPCFlag(NPC_IGNORE_ALL)
        entity target=CreateNPCTitan("titan_atlas",team==TEAM_MILITIA?TEAM_IMC:TEAM_MILITIA,player.GetOrigin()+<800,2000,0>,<0,180,0>)
        SetSpawnOption_AISettings(target,"npc_titan_atlas_tracker")
        DispatchSpawn(target)
        target.EnableNPCFlag(NPC_IGNORE_ALL)
        target.SetMaxHealth(500000)
        target.SetHealth(500000)
        target.GetTitanSoul().SetShieldHealth(0)
        wait 1.0
        entity gun=npc.GetMainWeapons()[0]
        FDEvolution_Check(gun.GetWeaponClassName()=="mp_titanweapon_predator_cannon","NPC Legion gun missing")
        WeaponPrimaryAttackParams attack
        attack.pos=target.GetWorldSpaceCenter()+< -300,0,0>
        attack.dir=<1,0,0>
        attack.burstIndex=0
        int hp=target.GetHealth()
        for(int shot=0;shot<3;shot++)
        {
            var fired=OnWeaponNpcPrimaryAttack_titanweapon_predator_cannon(gun,attack)
            FDEvolution_Check(fired==null,"NPC callback changed its native return")
            WaitFrame()
        }
        FDEvolution_Check(target.GetHealth()<hp,"NPC Legion callback did not deal bullet damage")
        FDEvolution_Check(!gun.HasMod("fd_evo_shotgun") && !FDRL_EvolutionHas(npc,"smart_ramp"),"NPC inherited player evolution")
        npc.Destroy()
        target.Destroy()
        WaitFrame()
    }
    print("[FD-NEXT] PASS friendly and enemy NPC Legion callbacks: native null return, repeated bullet damage and no player evolution")
    player.s.fdEvoNPCLegionPassed <- true
}

entity function FDEvolution_Enemy(entity player,vector offset)
{
    foreach(entity ally in GetNPCArrayOfTeam(TEAM_MILITIA))
        if(ally.IsTitan() && ally.GetTitanSoul()!=player.GetTitanSoul()) ally.Destroy()
    entity target=CreateNPCTitan("titan_atlas",TEAM_IMC,player.GetOrigin()+offset,<0,180,0>)
    SetSpawnOption_AISettings(target,"npc_titan_atlas_tracker")
    DispatchSpawn(target)
    target.EnableNPCFlag(NPC_IGNORE_ALL)
    target.SetMaxHealth(500000)
    target.SetHealth(500000)
    target.GetTitanSoul().SetShieldHealthMax(2500)
    target.GetTitanSoul().SetShieldHealth(0)
    return target
}

void function FDEvolution_Legion(entity player)
{
    waitthread FDEvolution_Titan(player,"legion")
    entity gun=player.GetMainWeapons()[0]
    FDEvolution_Check(gun.GetWeaponClassName()=="mp_titanweapon_predator_cannon","Legion gun missing")
    waitthread FDEvolution_LegionShotgunDamage(player,gun)
    FDEvolution_Check("fdEvoShotgunDamagePassed" in player.s && player.s.fdEvoShotgunDamagePassed,"full Power Shot damage/knockback check did not finish")
    gun.SetWeaponPrimaryClipCount(100)
    FDRL_EvolutionShotgunCommand(player,[])
    FDEvolution_Check(gun.HasMod("fd_evo_shotgun") && fabs(gun.GetWeaponSettingFloat(eWeaponVar.charge_time)-0.2)<0.001 && fabs(0.2+1.0/gun.GetWeaponSettingFloat(eWeaponVar.fire_rate)-0.5)<0.001,"shotgun settings missing")
    player.SnapEyeAngles(< -70,0,0>)
    ServerToClientStringCommand(player,"fd_evo_test_primary on")
    wait 2.5
    ServerToClientStringCommand(player,"fd_evo_test_primary off")
    wait 0.3
    int spent=100-gun.GetWeaponPrimaryClipCount()
    FDEvolution_Check(spent==70 && gun.GetWeaponPrimaryClipCount()==30,"native shotgun must spend 35 per blast and stop below 35; spent="+spent)
    FDRL_EvolutionShotgunCommand(player,[])
    FDRL_EvolutionMod(gun,"LongRangeAmmo",true)
    FDRL_EvolutionShotgunCommand(player,[])
    FDEvolution_Check("fdEvoReturnLong" in gun.s && gun.s.fdEvoReturnLong && !gun.HasMod("LongRangeAmmo"),"shotgun did not preserve long-range selection separately")
    WeaponPrimaryAttackParams attack
    attack.pos=player.EyePosition()
    attack.dir=<0,0,1>
    attack.burstIndex=0
    OnWeaponPrimaryAttack_power_shot(player.GetOffhandWeapon(OFFHAND_RIGHT),attack)
    FDEvolution_Check(gun.HasMod("LongRangePowerShot") && !gun.HasMod("fd_evo_shotgun") && !gun.HasMod("fd_evo_shotgun_cost") && gun.GetWeaponSettingInt(eWeaponVar.ammo_min_to_fire)==1,"normal long Power Shot lost in shotgun mode or kept its 35-round requirement")
    wait 2.0
    FDEvolution_Check(gun.HasMod("fd_evo_shotgun") && !gun.HasMod("LongRangePowerShot"),"Power Shot failed to return shotgun mode")
    FDRL_EvolutionShotgunCommand(player,[])
    FDEvolution_Check(gun.HasMod("LongRangeAmmo") && !gun.HasMod("fd_evo_shotgun"),"shotgun exit did not restore long-range mode")
    print("[FD-NEXT] PASS native Legion shotgun firing, 35-round ammo, low-ammo block, long-mode return and normal Power Shot")
    FDRL_EvolutionMod(gun,"LongRangeAmmo",false)
    FDRL_EvolutionShotgunCommand(player,[])
    entity soul=player.GetTitanSoul()
    FDRL_CoreActivate(player,1.0)
    FDEvolution_Check(!gun.s.fdEvoShotgun && !gun.HasMod("fd_evo_shotgun") && !gun.HasMod("fd_evo_shotgun_cost") && !gun.HasMod("LongRangeAmmo"),"Core activation did not immediately exit shotgun into close range")
    FDRL_EvolutionShotgunCommand(player,[])
    FDEvolution_Check(!gun.s.fdEvoShotgun,"Shotgun toggle bypassed the Core startup lock")
    FDRL_CoreStarted(player)
    soul.SetCoreChargeStartTime(Time())
    soul.SetCoreChargeExpireTime(Time()+20.0)
    FDRL_EvolutionMod(gun,"Smart_Core",true)
    gun.SetWeaponPrimaryClipCount(100)
    ServerToClientStringCommand(player,"fd_evo_test_primary on")
    wait 7.0
    ServerToClientStringCommand(player,"fd_evo_test_primary off")
    wait 0.3
    FDEvolution_Check(fabs(FDRL_Number(soul.s.fdEvoFiring)-5.0)<0.001 && gun.GetWeaponPrimaryClipCount()==100,"Smart Core firing ramp or native free ammo failed; ramp="+soul.s.fdEvoFiring)
    wait 0.4
    FDEvolution_Check(soul.s.fdEvoFiring==5.0,"ramp changed during a pause")
    entity target=FDEvolution_Enemy(player,<1000,0,0>)
    int hp=target.GetHealth()
    target.TakeDamage(100,player,gun,{damageSourceId=eDamageSourceId.mp_titanweapon_predator_cannon})
    int doubled=hp-target.GetHealth()
    soul.s.fdEvoFiring=0.0
    hp=target.GetHealth()
    target.TakeDamage(100,player,gun,{damageSourceId=eDamageSourceId.mp_titanweapon_predator_cannon})
    int normal=hp-target.GetHealth()
    FDEvolution_Check(normal>0 && abs(doubled-2*normal)<=1,"ramp damage did not double")
    target.Destroy()
    FDRL_CoreEnd(player)
    soul.SetCoreChargeExpireTime(Time()-1.0)
    FDRL_EvolutionMod(gun,"Smart_Core",false)
    FDRL_EvolutionShotgunOff(gun)
    FDEvolution_Check(soul.s.fdEvoFiring==0.0,"Core end did not reset ramp")
    print("[FD-NEXT] PASS Smart Core close-range ammo, five-second firing ramp, pause, 2x damage and cleanup")
    if(GetConVarString("fd_next_mode")=="combat-fixes")
    {
        var run=FDRL_Run(player)
        if(!run.shared.augments.contains("phase_dash")) run.shared.augments.append("phase_dash")
        FDRL_Apply(player)
        entity core=player.GetOffhandWeapon(OFFHAND_EQUIPMENT)
        for(int activation=0;activation<2;activation++)
        {
            run.shared.powerReady.clear()
            soul.SetNextCoreChargeAvailable(1.0)
            soul.SetCoreChargeExpireTime(0.0)
            gun.SetWeaponPrimaryClipCount(30)
            FDEvolution_Check(gun.GetWeaponPrimaryClipCount()==30,"Low-ammo Core setup failed")
            // Cover shotgun entered from long range, then native long range.
            FDRL_EvolutionMod(gun,"LongRangeAmmo",true)
            foreach(entity offhand in player.GetOffhandWeapons())
            {
                if(offhand.GetWeaponClassName()=="mp_titanability_ammo_swap") FDRL_EvolutionMod(offhand,"ammo_swap_ranged_mode",true)
                if(offhand.GetWeaponClassName()=="mp_titanability_power_shot") FDRL_EvolutionMod(offhand,"power_shot_ranged_mode",true)
            }
            if(activation==0) FDRL_EvolutionShotgunCommand(player,[])
            FDEvolution_Check(activation==0?gun.HasMod("fd_evo_shotgun"):gun.HasMod("LongRangeAmmo"),"Core entry mode setup failed")
            WeaponPrimaryAttackParams useCore
            useCore.pos=player.EyePosition()
            useCore.dir=player.GetPlayerOrNPCViewVector()
            FDEvolution_Check(OnWeaponPrimaryAttack_titancore_siege_mode(core,useCore)>0,"Native Smart Core rejected")
            FDEvolution_Check(!gun.s.fdEvoShotgun && !gun.s.fdEvoReturnLong && !gun.HasMod("fd_evo_shotgun") && !gun.HasMod("fd_evo_shotgun_cost") && !gun.HasMod("LongRangeAmmo") && !player.GetPlayerNetBool("fdrlShotgunLong"),"Native Core did not immediately select close range and clear shotgun state")
            foreach(entity offhand in player.GetOffhandWeapons())
            {
                if(offhand.GetWeaponClassName()=="mp_titanability_ammo_swap") FDEvolution_Check(!offhand.HasMod("ammo_swap_ranged_mode"),"Core left the long-range mode icon")
                if(offhand.GetWeaponClassName()=="mp_titanability_power_shot") FDEvolution_Check(!offhand.HasMod("power_shot_ranged_mode"),"Core left the long-range Power Shot icon")
            }
            wait 0.3
            FDEvolution_Check(gun.HasMod("Smart_Core") && FDRL_CoreControlsWeapons(player),"Active Smart Core lost its borrowed-power lock")
            FDRL_EvolutionShotgunCommand(player,[])
            FDEvolution_Check(!gun.s.fdEvoShotgun && !gun.HasMod("fd_evo_shotgun") && !gun.HasMod("fd_evo_shotgun_cost"),"Shotgun toggle was accepted during real Smart Core")
            wait 0.2
            int coreAmmo=gun.GetWeaponPrimaryClipCount()
            FDEvolution_Check(coreAmmo==30 && !gun.IsChargeWeapon(),"Close-range Core did not retain its low magazine or kept shotgun charging; clip="+coreAmmo)
            int shots="fdEvoTestShots" in gun.s ? expect int(gun.s.fdEvoTestShots.len()) : 0
            ServerToClientStringCommand(player,"fd_evo_test_primary on")
            // Normal minigun fire needs its full native ADS spin-up first.
            wait 3.0
            ServerToClientStringCommand(player,"fd_evo_test_primary off")
            wait 0.3
            FDEvolution_Check(gun.GetWeaponPrimaryClipCount()==coreAmmo && gun.s.fdEvoTestShots.len()>shots && !gun.HasMod("fd_evo_shotgun"),"Close-range Smart Core failed to fire or spent ammo; clip="+gun.GetWeaponPrimaryClipCount()+" shots="+gun.s.fdEvoTestShots.len()+" before="+shots)
            FDRL_EvolutionShotgunCommand(player,[])
            FDRL_ExpansionPower(player,"phase_dash",false)
            FDEvolution_Check(!("phase_dash" in run.shared.powerReady),"Borrowed power bypassed active Smart Core")
            float deadline=Time()+core.GetCoreDuration()+3.0
            while((gun.HasMod("Smart_Core") || IsTitanCoreFiring(player)) && Time()<deadline) wait 0.1
            FDEvolution_Check(!gun.HasMod("Smart_Core") && !soul.s.fdrlCoreActive && !FDRL_CoreControlsWeapons(player),"Smart Core expiry left the reported stuck lock")
            FDEvolution_Check(!gun.s.fdEvoShotgun && !gun.HasMod("fd_evo_shotgun") && !gun.HasMod("LongRangeAmmo"),"Core expiry restored shotgun or long range")
            FDRL_EvolutionShotgunCommand(player,[])
            FDEvolution_Check(gun.HasMod("fd_evo_shotgun") && gun.HasMod("fd_evo_shotgun_cost"),"Shotgun toggle did not unlock after Core")
            FDRL_EvolutionShotgunCommand(player,[])
            int slot=FDRL_AbilityKey(player,"phase_dash")
            FDEvolution_Check(slot>0,"Borrowed Phase Dash key missing")
            ServerToClientStringCommand(player,"fd_legion_cast "+slot+" down")
            deadline=Time()+3.0
            while(Time()<deadline && !("phase_dash" in run.shared.powerReady && player.IsPhaseShifted())) wait 0.01
            FDEvolution_Check("phase_dash" in run.shared.powerReady && player.IsPhaseShifted(),"Real numbered borrowed key failed after native Smart Core")
            ServerToClientStringCommand(player,"fd_legion_cast "+slot+" up")
            wait 1.2
        }
        print("[FD-NEXT] PASS two real Smart Cores from shotgun/long range, close-range icons/free ammo, blocked shotgun, expiry toggle unlock and numbered borrowed powers")
        // The separate ammo modifier uses the last available weapon-mod slot.
        // Check the highest fire-rate rank still resolves with all 31 names.
        var ranks=run.shared.ranks
        int previousRate=expect int(ranks.fire_rate)
        ranks.fire_rate=5
        FDRL_Apply(player)
        FDRL_EvolutionShotgunCommand(player,[])
        FDEvolution_Check(gun.HasMod("fdrl_fire_rate_5") && gun.HasMod("fd_evo_shotgun_cost") && fabs(gun.GetWeaponSettingFloat(eWeaponVar.fire_rate)-5.0)<0.001,"31-name modifier set lost the highest fire-rate rank or shotgun ammo")
        FDRL_EvolutionShotgunCommand(player,[])
        ranks.fire_rate=previousRate
        FDRL_Apply(player)
        int previousMagazine=expect int(ranks.magazine)
        bool hadKit=gun.HasMod("pas_legion_weapon")
        foreach(bool kit in [false,true])
        {
            FDRL_EvolutionMod(gun,"pas_legion_weapon",kit)
            for(int rank=0;rank<=5;rank++)
            {
                ranks.magazine=rank
                FDRL_Apply(player)
                FDEvolution_Check(gun.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)==FDRL_MagazineCapacity(kit?140:100,rank,false),"Legion lost an FD magazine rank after freeing a modifier slot")
            }
        }
        FDRL_EvolutionMod(gun,"pas_legion_weapon",hadKit)
        ranks.magazine=previousMagazine
        FDRL_Apply(player)
        print("[FD-NEXT] PASS 31-name Legion modifiers, maximum fire-rate rank and all normal/extended magazine ranks")
    }
    player.s.fdEvoLegionPassed <- true
}

void function FDEvolution_LegionShotgunDamage(entity player,entity gun)
{
    array<float> powerSettings
    array<int> damageSettings=[eWeaponVar.damage_near_value,eWeaponVar.damage_far_value,eWeaponVar.damage_near_value_titanarmor,eWeaponVar.damage_far_value_titanarmor]
    table hit={damage=0.0,knockback=false}
    foreach(bool shotgun in [false,true])
    {
        if(shotgun) FDRL_EvolutionShotgunCommand(player,[])
        else
        {
            FDRL_EvolutionMod(gun,"fd_powershot_common",true)
            FDRL_EvolutionMod(gun,"CloseRangePowerShot",true)
        }
        foreach(int setting in damageSettings)
        {
            float value=float(gun.GetWeaponSettingInt(setting))
            if(!shotgun) powerSettings.append(value)
            else FDEvolution_Check(value==powerSettings[damageSettings.find(setting)],"Shotgun base damage differs from close-range Power Shot")
        }
        gun.SetForcedADS()
        float zoomDeadline=Time()+5.0
        while(player.GetZoomFrac()<1.0 && Time()<zoomDeadline) wait 0.05
        FDEvolution_Check(player.GetZoomFrac()>=1.0,"Power Shot comparison did not finish native spin-up")
        entity target=FDEvolution_Enemy(player,<1000,0,0>)
        target.SetNPCMoveSpeedScale(0.01)
        hit.damage=0.0;hit.knockback=false
        AddEntityCallback_OnPostDamaged(target,void function(entity victim,var info) : (hit)
        {
            if(DamageInfo_GetDamageSourceIdentifier(info)!=eDamageSourceId.mp_titanweapon_predator_cannon) return
            hit.damage+=DamageInfo_GetDamage(info)
            if(DamageInfo_GetCustomDamageType(info)&DF_KNOCK_BACK) hit.knockback=true
        })
        wait 0.5
        WeaponPrimaryAttackParams attack
        attack.pos=target.GetOrigin()+< -100,0,150>
        attack.dir=<1,0,0>
        attack.burstIndex=0
        var fired=OnWeaponPrimaryAttack_titanweapon_predator_cannon(gun,attack)
        wait 0.3
        FDEvolution_Check(fired>0 && hit.damage>0.0 && hit.knockback,"Actual Power Shot/shotgun hit lost damage or native knockback; shotgun="+shotgun+" fired="+fired+" damage="+hit.damage+" knockback="+hit.knockback)
        print("[FD-NEXT] Power Shot comparison shotgun="+shotgun+" damage="+hit.damage+" knockback="+hit.knockback)
        target.Destroy()
    }
    FDRL_EvolutionShotgunCommand(player,[])
    while(gun.GetForcedADS()) gun.ClearForcedADS()
    player.s.fdEvoShotgunDamagePassed <- true
    print("[FD-NEXT] PASS shotgun matches all four close-range Power Shot base damage values and actual hits carry native knockback")
}

void function FDEvolution_Laser(entity player)
{
    waitthread FDEvolution_Titan(player,"ion")
    var run=FDRL_Run(player)
    run.shared.ranks.meter=5
    run.shared.augments=["core_conduit","core_guard","core_aftershock","overdrive"]
    FDRL_Apply(player)
    entity laser=player.GetOffhandWeapon(OFFHAND_RIGHT)
    FDEvolution_Check(laser.GetWeaponClassName()=="mp_titanweapon_laser_lite","native Laser Shot missing")
    entity target=FDEvolution_Enemy(player,<1000,0,0>)
    wait 1.0
    player.SnapEyeAngles(<0,0,0>)
    WeaponPrimaryAttackParams attack
    // Keep the controlled hitscan clear of terrain and friendly drop shields.
    attack.pos=target.GetWorldSpaceCenter()+< -300,0,0>
    attack.dir=Normalize(target.GetWorldSpaceCenter()-attack.pos)
    attack.burstIndex=0
    entity soul=player.GetTitanSoul()
    FDRL_EvolutionCommand(player,["laser_charge","off"])
    SoulTitanCore_SetNextAvailableTime(soul,0.0)
    OnWeaponPrimaryAttack_titanweapon_laser_lite(laser,attack)
    float base=soul.GetNextCoreChargeAvailable()
    FDRL_EvolutionCommand(player,["laser_charge","on"])
    SoulTitanCore_SetNextAvailableTime(soul,0.0)
    OnWeaponPrimaryAttack_titanweapon_laser_lite(laser,attack)
    float evolved=soul.GetNextCoreChargeAvailable()
    FDEvolution_Check(fabs(evolved-base-0.5)<0.001,"gold Laser bonus was not flat 50%; base="+base+" evolved="+evolved)
    SoulTitanCore_SetNextAvailableTime(soul,0.0)
    attack.dir=<0,0,1>
    OnWeaponPrimaryAttack_titanweapon_laser_lite(laser,attack)
    FDEvolution_Check(soul.GetNextCoreChargeAvailable()==0.0,"miss granted Core charge")
    entity borrowed=FDRL_NativeCarrier(player,"mp_titanweapon_fdrl_laser_lite")
    attack.dir=Normalize(target.GetWorldSpaceCenter()-attack.pos)
    FDRL_EvolutionCommand(player,["laser_charge","off"])
    SoulTitanCore_SetNextAvailableTime(soul,0.0)
    OnWeaponPrimaryAttack_titanweapon_laser_lite(borrowed,attack)
    float normalBorrowed=soul.GetNextCoreChargeAvailable()
    FDEvolution_Check(normalBorrowed>=0.75,"normal borrowed Laser Shot did not grant 25 points with 3x gain")
    FDRL_EvolutionCommand(player,["laser_charge","on"])
    SoulTitanCore_SetNextAvailableTime(soul,0.0)
    OnWeaponPrimaryAttack_titanweapon_laser_lite(borrowed,attack)
    FDEvolution_Check(fabs(soul.GetNextCoreChargeAvailable()-normalBorrowed+0.25)<0.002,"gold borrowed Laser did not replace multiplied 25% with flat 50%")
    foreach(int rank in [0,5])
    {
        foreach(bool conduit in [false,true])
        {
            run.shared.ranks.meter=rank
            run.shared.augments=["core_guard","core_aftershock","overdrive","encore"]
            if(conduit) run.shared.augments.append("core_conduit")
            FDRL_Apply(player)
            foreach(entity gun in [laser,borrowed])
            {
                FDRL_EvolutionCommand(player,["laser_charge","off"])
                SoulTitanCore_SetNextAvailableTime(soul,0.0)
                OnWeaponPrimaryAttack_titanweapon_laser_lite(gun,attack)
                float withoutGold=soul.GetNextCoreChargeAvailable()
                FDRL_EvolutionCommand(player,["laser_charge","on"])
                SoulTitanCore_SetNextAvailableTime(soul,0.0)
                OnWeaponPrimaryAttack_titanweapon_laser_lite(gun,attack)
                float replaced=gun==borrowed?0.25*FDRL_CoreGainRate(player):0.0
                float withGold=soul.GetNextCoreChargeAvailable()
                print("[FD-NEXT] Laser rank="+rank+" conduit="+conduit+" gun="+gun.GetWeaponClassName()+" withoutGold="+withoutGold+" withGold="+withGold+" replaced="+replaced)
                FDEvolution_Check(fabs(withGold-withoutGold+replaced-0.5)<0.002,
                    "gold Laser scaled or stacked at rank="+rank+" conduit="+conduit+" gun="+gun.GetWeaponClassName()+" withoutGold="+withoutGold+" withGold="+withGold)
            }
        }
    }
    SoulTitanCore_SetNextAvailableTime(soul,3.8)
    FDRL_AddEvolutionCoreCredit(player,0.5,true)
    FDEvolution_Check(fabs(soul.GetNextCoreChargeAvailable()-4.0)<0.001,"flat grant exceeded Core storage cap")
    SoulTitanCore_SetNextAvailableTime(soul,0.25)
    FDRL_AddEvolutionCoreCredit(player,0.5,true)
    FDEvolution_Check(fabs(soul.GetNextCoreChargeAvailable()-0.75)<0.001,"flat grant multiplied existing stored charge")
    FDRL_StopCarriers(player)
    target.Destroy()
    run.shared.augments=[]
    run.shared.ranks.meter=0
    FDRL_Apply(player)
    print("[FD-NEXT] PASS native/borrowed Laser Shot: normal borrowed multiplied 25, gold flat 50, hits only and replacement")
    player.s.fdEvoLaserPassed <- true
}

void function FDEvolution_Scorch(entity player)
{
    waitthread FDEvolution_Titan(player,"scorch")
    player.ClearInvulnerable()
    entity soul=player.GetTitanSoul()
    int health=player.GetHealth()
    soul.SetShieldHealth(0)
    entity source=CreateOncePerTickDamageInflictorHelper(3.0)
    CreateThermiteTrail(player.GetOrigin(),<0,0,0>,player,source,1.3)
    wait 1.1
    float shields=float(soul.GetShieldHealth())/float(soul.GetShieldHealthMax())
    FDEvolution_Check(player.GetHealth()==health && shields>=0.07 && shields<=0.15,"own thermite immunity/shield rate failed; fraction="+shields)
    GivePassive(soul,ePassives.PAS_SCORCH_SELFDMG)
    soul.SetShieldHealth(0)
    wait 0.4
    CreateThermiteTrail(player.GetOrigin(),<0,0,0>,player,source,1.3)
    wait 1.1
    FDEvolution_Check(soul.GetShieldHealth()>0 && player.GetHealth()==health,"Tempered Plating blocked shield recovery")
    player.SetInvulnerable()
    entity target=FDEvolution_Enemy(player,<100,0,0>)
    player.SnapEyeAngles(VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition()))
    player.SetHealth(player.GetMaxHealth()-2000)
    int before=player.GetHealth()
    for(int i=0;i<8;i++) target.TakeDamage(1000,player,player,{damageSourceId=eDamageSourceId.mp_titanweapon_heat_shield})
    int healed=player.GetHealth()-before
    int cap=int(player.GetMaxHealth()*0.05)
    FDEvolution_Check(healed>0 && healed<=cap,"Heat Shield healing or shared per-second cap failed; heal="+healed+" cap="+cap)
    target.Destroy()
    print("[FD-NEXT] PASS actual thermite contact/immunity, 10% shields per second, Tempered Plating and Heat Shield healing cap")
    player.s.fdEvoScorchPassed <- true
}

void function FDEvolution_Tone(entity player)
{
    waitthread FDEvolution_Titan(player,"tone")
    entity primary=player.GetMainWeapons()[0]
    entity rockets=player.GetOffhandWeapon(OFFHAND_RIGHT)
    FDEvolution_Check(primary.HasMod("fd_evo_tone") && rockets.HasMod("fd_evo_tone") && fabs(rockets.GetWeaponSettingFloat(eWeaponVar.fire_rate)-21.0)<0.001,"Tone fire rate modifiers missing")
    OnWeaponActivate_titanweapon_tracker_rockets(rockets)
    if(GetConVarString("fd_next_mode")=="combat-fixes")
    {
        entity reaper=CreateNPCFromAISettings("npc_super_spectre",TEAM_IMC,player.GetOrigin()+<900,0,0>,<0,180,0>)
        DispatchSpawn(reaper)
        reaper.EnableNPCFlag(NPC_IGNORE_ALL)
        reaper.SetMaxHealth(500000)
        reaper.SetHealth(500000)
        reaper.SetNPCMoveSpeedScale(0.01)
        wait 1.0
        WeaponPrimaryAttackParams hit
        hit.burstIndex=0
        int health=reaper.GetHealth()
        // The native NPC entry point creates the same real primary projectile
        // without requesting client prediction from a server test thread.
        foreach(float height in [150.0,100.0,190.0])
        {
            hit.pos=reaper.GetOrigin()+< -300,0,height>
            hit.dir=Normalize(reaper.GetOrigin()+<0,0,height>-hit.pos)
            OnWeaponNpcPrimaryAttack_titanweapon_40mm(primary,hit)
            wait 0.5
            if(reaper.GetHealth()<health) break
        }
        print("[FD-NEXT] Reaper 40mm hit health="+reaper.GetHealth()+" marks="+rockets.SmartAmmo_GetNumTrackersOnEntity(reaper))
        FDEvolution_Check(reaper.GetHealth()<health && rockets.SmartAmmo_GetNumTrackersOnEntity(reaper)>0,"Actual 40mm hit failed to tag a Reaper")
        wait 15.5
        FDEvolution_Check(rockets.SmartAmmo_GetNumTrackersOnEntity(reaper)==0,"Normal Reaper mark expiry changed")
        reaper.Destroy()
        print("[FD-NEXT] PASS actual Reaper primary projectile tagging and normal 15-second expiry")
    }
    if(GetConVarBool("fd_evo_tone_only"))
    {
        FDRL_EvolutionCommand(player,["tone_barrage","off"])
        entity nativeTarget=FDEvolution_Enemy(player,<1500,0,0>)
        player.SnapEyeAngles(VectorToAngles(nativeTarget.GetWorldSpaceCenter()-player.EyePosition()))
        for(int i=0;i<3;i++) rockets.SmartAmmo_TrackEntity(nativeTarget,60.0)
        wait 0.4
        ServerToClientStringCommand(player,"fd_evo_test_input +offhand0")
        wait 0.35
        ServerToClientStringCommand(player,"fd_evo_test_native_pose")
        ServerToClientStringCommand(player,"fd_evo_test_capture fd_next_"+GetConVarString("fd_next_label")+"-tone-stock")
        wait 0.7
        ServerToClientStringCommand(player,"fd_evo_test_input -offhand0")
        nativeTarget.Destroy()
        FDRL_EvolutionCommand(player,["tone_barrage","on"])
        rockets.SetWeaponPrimaryClipCount(200)
        rockets.SetWeaponChargeFractionForced(0.0)
        wait 0.4
    }
    WeaponPrimaryAttackParams emptyAttack
    emptyAttack.pos=player.EyePosition()
    emptyAttack.dir=player.GetPlayerOrNPCViewVector()
    emptyAttack.burstIndex=0
    FDEvolution_Check(!OnWeaponAttemptOffhandSwitch_titanweapon_tracker_rockets(rockets) && FDRL_EvolutionToneAttack(rockets,emptyAttack)==0,"Tone fired without marks")
    int readyAmmo=rockets.GetWeaponPrimaryClipCount()
    ServerToClientStringCommand(player,"fd_evo_test_input +offhand0")
    wait 0.2
    ServerToClientStringCommand(player,"fd_evo_test_input -offhand0")
    wait 0.3
    FDEvolution_Check(!("fdEvoToneVolley" in rockets.s) && rockets.GetWeaponPrimaryClipCount()==readyAmmo,"Empty native Q press started a volley or spent charge")
    entity target=FDEvolution_Enemy(player,<1500,0,0>)
    player.SnapEyeAngles(VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition()))
    OnWeaponActivate_titanweapon_tracker_rockets(rockets)
    rockets.SmartAmmo_TrackEntity(target,60.0)
    wait 0.3
    FDEvolution_Check(!OnWeaponAttemptOffhandSwitch_titanweapon_tracker_rockets(rockets) && FDRL_EvolutionToneAttack(rockets,emptyAttack)==0 && rockets.SmartAmmo_GetNumTrackersOnEntity(target)==1,"Partial Tone marks allowed a volley or were consumed")
    // Hold a failed Q press and primary while actual 40mm projectiles create
    // the rest of a lock. That must never turn into a delayed rocket launch.
    ServerToClientStringCommand(player,"fd_evo_test_input +offhand0")
    ServerToClientStringCommand(player,"fd_evo_test_primary on")
    WeaponPrimaryAttackParams markHit
    markHit.burstIndex=0
    for(int i=0;i<3;i++)
    {
        markHit.pos=target.GetWorldSpaceCenter()-<300,0,0>
        markHit.dir=<1,0,0>
        OnWeaponNpcPrimaryAttack_titanweapon_40mm(primary,markHit)
        wait 0.25
    }
    wait 0.5
    ServerToClientStringCommand(player,"fd_evo_test_primary off")
    FDEvolution_Check(SmartAmmo_EntHasEnoughTrackedMarks(rockets,target),"Actual primary projectiles did not create a full lock")
    FDEvolution_Check(!("fdEvoToneVolley" in rockets.s) && !("fdEvoTestToneShots" in rockets.s),"A full lock fired without a fresh ordnance press")
    ServerToClientStringCommand(player,"fd_evo_test_input -offhand0")
    wait 0.25
    array<entity> existing=GetProjectileArray()
    array<entity> launched
    int ammo=primary.GetWeaponPrimaryClipCount()
    ServerToClientStringCommand(player,"fd_evo_test_input +offhand0")
    float deadline=Time()+2.0
    while(Time()<deadline && !("fdEvoToneVolley" in rockets.s)) wait 0.01
    FDEvolution_Check("fdEvoToneVolley" in rockets.s,"native Tone missile input did not start evolved volley")
    bool primaryDuring=false
    bool removed=false
    bool reset=false
    bool newMark=false
    deadline=Time()+2.0
    while(Time()<deadline)
    {
        foreach(entity missile in GetProjectileArray())
            if(missile.GetOwner()==player && missile.ProjectileGetWeaponClassName()=="mp_titanweapon_tracker_rockets" && !existing.contains(missile) && !launched.contains(missile)) launched.append(missile)
        if("fdEvoToneVolley" in rockets.s && primary.GetWeaponPrimaryClipCount()<ammo) primaryDuring=true
        if(!reset && launched.len()>=1)
        {
            FDEvolution_Check(rockets.SmartAmmo_GetNumTrackersOnEntity(target)==0,"First Tone rocket did not consume its target's marks")
            reset=true
            ApplyTrackerMark(player,target)
            newMark=true
            // Press primary after a rocket exists, proving overlap with the
            // missile burst rather than only the pod-opening animation.
            ServerToClientStringCommand(player,"fd_evo_test_primary on")
            ServerToClientStringCommand(player,"fd_evo_test_capture fd_next_"+GetConVarString("fd_next_label")+"-tone")
        }
        if(!removed && launched.len()>=3)
        {
            FDEvolution_Check(rockets.SmartAmmo_GetNumTrackersOnEntity(target)>=1,"Tone volley erased new marks")
            target.Destroy();removed=true
        }
        wait 0.01
    }
    ServerToClientStringCommand(player,"fd_evo_test_primary off")
    ServerToClientStringCommand(player,"fd_evo_test_input -offhand0")
    FDEvolution_Check(primaryDuring,"Tone primary did not fire during rocket volley")
    int spawned="fdEvoTestToneShots" in rockets.s ? expect int(rockets.s.fdEvoTestToneShots) : 0
    FDEvolution_Check(spawned==6 && removed && reset && newMark,"Tone committed six-rocket volley lost shots or failed mark reset; spawned="+spawned+" observed="+launched.len())
    FDEvolution_Check(player.GetActiveWeapon()==primary && !("fdEvoToneVolley" in rockets.s),"Tone failed to finish with its original primary")
    print("[FD-NEXT] PASS Tone native offhand input, simultaneous primary firing, faster six-rocket volley, target-loss completion and cleanup")
    if(GetConVarBool("fd_evo_tone_only"))
    {
        // A second, longer volley covers high-speed travel, elevation and
        // changing aim. Use native kit size and several committed targets.
        rockets.AddMod("pas_tone_rockets")
        array<entity> targets
        for(int i=0;i<4;i++)
        {
            entity enemy=FDEvolution_Enemy(player,<1000,i*55.0,0>)
            targets.append(enemy)
            for(int mark=0;mark<3;mark++) rockets.SmartAmmo_TrackEntity(enemy,60.0)
        }
        rockets.SetWeaponPrimaryClipCount(200)
        rockets.SetWeaponChargeFractionForced(0.0)
        player.SnapEyeAngles(VectorToAngles(targets[1].GetWorldSpaceCenter()-player.EyePosition()))
        wait 0.6
        ServerToClientStringCommand(player,"fd_evo_test_input +offhand0")
        float volleyDeadline=Time()+2.0
        while(!("fdEvoToneVolley" in rockets.s) && Time()<volleyDeadline) wait 0.01
        FDEvolution_Check("fdEvoToneVolley" in rockets.s,"Repeated native Q input did not commit the moving volley")
        player.SetOrigin(player.GetOrigin()+<0,0,600>)
        ServerToClientStringCommand(player,"fd_evo_test_motion")
        float movingUntil=Time()+2.2
        while(Time()<movingUntil)
        {
            player.SetVelocity(<0,1600,100>)
            player.SnapEyeAngles(<sin(Time()*3)*15,Time()*35,0>)
            wait 0.02
        }
        ServerToClientStringCommand(player,"fd_evo_test_input -offhand0")
        player.SetVelocity(<0,0,0>)
        volleyDeadline=Time()+10.0
        while("fdEvoToneVolley" in rockets.s && Time()<volleyDeadline) wait 0.05
        FDEvolution_Check("fdEvoMotionPassed" in player.s && player.s.fdEvoMotionPassed,"Client movement/attachment check did not finish")
        FDEvolution_Check(rockets.s.fdEvoTestToneShots==38,"Eight-rocket kit / multiple-target volley lost or added rockets")
        foreach(entity enemy in targets) if(IsValid(enemy)) enemy.Destroy()
    }
    player.s.fdEvoTonePassed <- true
}

void function FDEvolution_World(entity player)
{
    waitthread FDEvolution_Titan(player,"ronin")
    entity soul=player.GetTitanSoul()
    entity sword=player.GetMeleeWeapon()
    FDRL_EvolutionCommand(player,["sword_arc","off"])
    float normalSwing=sword.GetWeaponSettingFloat(eWeaponVar.melee_attack_animtime)
    FDRL_EvolutionCommand(player,["sword_arc","on"])
    float fasterSwing=sword.GetWeaponSettingFloat(eWeaponVar.melee_attack_animtime)
    FDEvolution_Check(fabs(fasterSwing-normalSwing/1.25)<0.001,"25% sword speed missing outside Sword Core")
    var roninRun=FDRL_Run(player)
    roninRun.shared.augments=["overdrive","extended_operation"]
    FDRL_Apply(player)
    entity coreWeapon=player.GetOffhandWeapon(OFFHAND_EQUIPMENT)
    float normalCore=coreWeapon.GetCoreDuration()
    FDRL_CoreActivate(player,1.0)
    FDEvolution_Check(fabs(coreWeapon.GetCoreDuration()-normalCore*1.5)<0.01 && fabs(FDRL_Number(soul.s.fdrlCoreDamageScale)-1.5)<0.001,"Overdrive/Extended Operation still have a drawback")
    FDRL_CoreEnd(player)
    roninRun.shared.augments=[]
    FDRL_Apply(player)
    FDRL_CoreActivate(player,1.0)
    FDRL_CoreStarted(player)
    soul.SetCoreChargeStartTime(Time())
    soul.SetCoreChargeExpireTime(Time()+20.0)
    entity target=FDEvolution_Enemy(player,<600,0,0>)
    table wave={hits=0}
    AddEntityCallback_OnPostDamaged(target,void function(entity victim,var info) : (wave)
    {if(DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId.mp_titanweapon_arc_wave && DamageInfo_GetDamage(info)>0.0) wave.hits++})
    player.SnapEyeAngles(VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition()))
    TitanUnsyncedMelee(player)
    wait 0.1
    FDEvolution_Check(wave.hits==0,"Sword Core wave spawned at the start of the swing")
    wait 1.3
    FDEvolution_Check(wave.hits==1,"a missed Sword Core swing did not emit exactly one damaging Arc Wave; hits="+wave.hits)
    TitanUnsyncedMelee(player)
    FDRL_CoreEnd(player)
    soul.SetCoreChargeExpireTime(Time()-1.0)
    wait 1.0
    FDEvolution_Check(wave.hits==1,"a delayed Arc Wave survived Core cancellation")
    target.Destroy()
    WeaponPrimaryAttackParams attack
    attack.pos=player.EyePosition()
    attack.dir=<1,0,0>
    attack.burstIndex=0
    int trails=FDEvolution_TestTrailCount()
    for(int angle=0;angle<16;angle++)
    {
        vector direction=AnglesToForward(<0,angle*22.5,0>)
        TraceResults space=TraceLine(player.GetOrigin()+<0,0,80>,player.GetOrigin()+direction*900.0+<0,0,80>,[player],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
        if(space.fraction>0.95) {player.SnapEyeAngles(<0,angle*22.5,0>);break}
    }
    foreach(entity weapon in player.GetOffhandWeapons()) print("[FD-NEXT] Ronin offhand="+weapon.GetWeaponClassName())
    ServerToClientStringCommand(player,"fd_evo_test_input +forward")
    wait 0.2
    ServerToClientStringCommand(player,"fd_evo_test_input +offhand2")
    wait 0.1
    ServerToClientStringCommand(player,"fd_evo_test_input -offhand2")
    wait 0.9
    ServerToClientStringCommand(player,"fd_evo_test_input -forward")
    wait 0.1
    wait 1.3
    FDEvolution_Check(FDEvolution_TestTrailCount()>trails,"native Phase Dash did not place fire on its actual path")
    wait 6.2
    FDEvolution_Check(FDEvolution_TestTrailCount()==0,"Phase Dash fire did not expire")
    print("[FD-NEXT] PASS missed native Sword Core melee emits one damaging Arc Wave; native Phase Dash creates and expires ground fire")

    waitthread FDEvolution_Titan(player,"northstar")
    waitthread FDEvolution_WeakpointBonus(player)
    FDEvolution_Check("fdEvoWeakpointPassed" in player.s && player.s.fdEvoWeakpointPassed,"weak-point damage check did not finish")
    target=FDEvolution_Enemy(player,<1000,0,0>)
    table cluster={hits=0}
    AddEntityCallback_OnPostDamaged(target,void function(entity victim,var info) : (cluster)
    {print("[FD-NEXT] Flight target damage source="+DamageInfo_GetDamageSourceIdentifier(info)+" wanted="+eDamageSourceId["fd_evo_cluster"]+" amount="+DamageInfo_GetDamage(info));if(DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId["fd_evo_cluster"] && DamageInfo_GetDamage(info)>0.0) cluster.hits++})
    entity flight=CreateWeaponEntityByName("mp_titanweapon_flightcore_rockets",player.EyePosition(),player.GetAngles())
    flight.AllowUse(false)
    player.GiveExistingWeapon(flight)
    attack.pos=player.EyePosition()
    attack.dir=Normalize(target.GetWorldSpaceCenter()-attack.pos)
    player.SnapEyeAngles(VectorToAngles(attack.dir))
    array<entity> before=GetProjectileArray()
    OnWeaponPrimaryAttack_titanweapon_flightcore_rockets(flight,attack)
    foreach(entity missile in GetProjectileArray())
        if(!before.contains(missile) && missile.GetOwner()==player) print("[FD-NEXT] Flight actual projectile="+missile+" pos="+missile.GetOrigin()+" target="+target.GetOrigin())
    float impactDeadline=Time()+8.0
    while(Time()<impactDeadline && !("fdEvoTestFlightImpact" in player.s)) wait 0.01
    FDEvolution_Check("fdEvoTestFlightImpact" in player.s,"native Flight Core missile did not collide")
    // The missile has native spread. Place the controlled target in the actual
    // impact field instead of assuming a single missile hits the aiming point.
    target.SetOrigin(expect vector(player.s.fdEvoTestFlightImpact))
    wait 1.2
    FDEvolution_Check(cluster.hits>0,"an actual Flight Core missile impact did not create damaging clusters")
    player.TakeWeapon_NoDelete(flight.GetWeaponClassName())
    flight.Destroy()
    target.Destroy()
    print("[FD-NEXT] PASS actual Flight Core missile collision creates damaging clusters")

    waitthread FDEvolution_Titan(player,"tone")
    entity core=player.GetOffhandWeapon(OFFHAND_EQUIPMENT)
    FDRL_EvolutionCommand(player,["super_salvo","off"])
    float radius=core.GetWeaponSettingFloat(eWeaponVar.explosionradius)
    int damage=core.GetWeaponSettingInt(eWeaponVar.explosion_damage_heavy_armor)
    FDRL_EvolutionCommand(player,["super_salvo","on"])
    FDEvolution_Check(fabs(core.GetWeaponSettingFloat(eWeaponVar.explosionradius)-radius*1.5)<0.001 && abs(core.GetWeaponSettingInt(eWeaponVar.explosion_damage_heavy_armor)-int(damage*1.5))<=1,"Salvo Core native damage/radius did not scale 1.5x")
    SoulTitanCore_SetNextAvailableTime(player.GetTitanSoul(),1.0)
    player.SnapEyeAngles(<45,0,0>)
    ServerToClientStringCommand(player,"fd_evo_test_input +ability")
    wait 0.2
    ServerToClientStringCommand(player,"fd_evo_test_input -ability")
    wait 8.0
    FDEvolution_Check("fdEvoTestSalvoImpact" in player.s && player.s.fdEvoTestSalvoImpact>0,"native Salvo Core input produced no evolved collision effects")
    FDEvolution_Check("fdEvoTestSalvoScale" in player.s && fabs(FDRL_Number(player.s.fdEvoTestSalvoScale)-1.5)<0.001,"native Salvo rocket model scale was not 1.5x")
    FDEvolution_Check("fdEvoTestSalvoBounds" in player.s && player.s.fdEvoTestSalvoBounds,"visual Salvo scale changed native projectile collision bounds")
    print("[FD-NEXT] PASS native Salvo Core 1.5x explosion damage and radius with normal Core retained")
    waitthread FDEvolution_Tripwire(player)
    FDEvolution_Check("fdEvoTripPassed" in player.s && player.s.fdEvoTripPassed,"Tripwire child check did not complete")
    waitthread FDEvolution_Titan(player,"northstar")
    target=FDEvolution_Enemy(player,<1000,0,0>)
    entity railgun=player.GetMainWeapons()[0]
    target.SetMaxHealth(10000)
    target.SetHealth(10000)
    target.GetTitanSoul().soul.skipDoomState=true
    wait 1.0
    table weak={critical=false,nuclear=false,payload=0}
    // Keep ordinary body hits nonlethal. Make a real native weak-point hit
    // lethal in this controlled test without forging its critical flag.
    AddEntityCallback_OnDamaged(target,void function(entity victim,var info)
    {
        if(DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId.mp_titanweapon_sniper &&
            IsCriticalHit(DamageInfo_GetAttacker(info),victim,DamageInfo_GetHitBox(info),DamageInfo_GetDamage(info),DamageInfo_GetDamageType(info)))
            DamageInfo_SetDamage(info,float(victim.GetHealth())+1000.0)
    })
    AddEntityCallback_OnPostDamaged(target,void function(entity victim,var info) : (weak)
    {
        print("[FD-NEXT] Railgun hit box="+DamageInfo_GetHitBox(info)+" type="+DamageInfo_GetDamageType(info)+" flags="+DamageInfo_GetCustomDamageType(info))
        if(DamageInfo_GetCustomDamageType(info) & DF_CRITICAL) weak.critical=true
        entity soul=victim.GetTitanSoul()
        if(IsValid(soul) && "fdEvoNuclear" in soul.s)
        {weak.nuclear=true;weak.payload=NPC_GetNuclearPayload(victim)}
    })
    int kills=player.GetPlayerGameStat(PGS_TITAN_KILLS)
    foreach(float height in [190.0,170.0,210.0,150.0,130.0,110.0,90.0])
    {
        // Use a clear firing line in front of the controlled Titan. Terrain
        // between the player's spawn and this target can hide its cockpit.
        target.SetAngles(<0,180,0>)
        attack.pos=target.GetOrigin()+< -300,0,190>
        attack.dir=Normalize(target.GetOrigin()+<0,0,height>-attack.pos)
        // The NPC entry point uses the same bolt and damage code without
        // requesting client prediction from this server-only test thread.
        OnWeaponNpcPrimaryAttack_titanweapon_sniper(railgun,attack)
        wait 1.0
        if(weak.nuclear) break
    }
    FDEvolution_Check(weak.critical && weak.nuclear && weak.payload>0,"real lethal Railgun weak-point projectile did not trigger native nuclear ejection")
    float nuclearDeadline=Time()+10.0
    while(IsAlive(target) && Time()<nuclearDeadline) wait 0.1
    FDEvolution_Check(!IsAlive(target),"nuclear ejection did not finish")
    wait 0.2
    FDEvolution_Check(player.GetPlayerGameStat(PGS_TITAN_KILLS)==kills+1,"nuclear ejection lost or duplicated the Titan kill credit")
    print("[FD-NEXT] PASS real lethal Railgun weak-point projectile triggers native nuclear ejection")

    target=FDEvolution_Enemy(player,<1000,400,0>)
    soul=target.GetTitanSoul()
    soul.soul.skipDoomState=true
    target.SetHealth(500)
    target.TakeDamage(1000,player,railgun,{weapon=railgun,hitbox=0,scriptType=DF_BULLET,damageSourceId=eDamageSourceId.mp_titanweapon_sniper})
    FDEvolution_Check(!IsAlive(target) && (!IsValid(soul) || !("fdEvoNuclear" in soul.s)),"ordinary body kill incorrectly triggered nuclear ejection")
    target=FDEvolution_Enemy(player,<1000,-400,0>)
    soul=target.GetTitanSoul()
    soul.soul.skipDoomState=false
    target.SetHealth(500)
    target.TakeDamage(1000,player,railgun,{weapon=railgun,hitbox=0,scriptType=DF_BULLET|DF_CRITICAL,damageSourceId=eDamageSourceId.mp_titanweapon_sniper})
    wait 0.1
    FDEvolution_Check(GetDoomedState(target) && !("fdEvoNuclear" in soul.s),"merely dooming a Titan incorrectly triggered nuclear ejection")
    target.Destroy()
    print("[FD-NEXT] PASS nuclear kill credit once, body-kill exclusion and doom-only exclusion")

    player.s.fdEvoWorldPassed <- true
}

void function FDEvolution_WeakpointBonus(entity player)
{
    entity gun=player.GetMainWeapons()[0]
    foreach(bool reaper in [false,true])
    {
        table hit={damage=0.0,critical=false}
        WeaponPrimaryAttackParams shot
        float baseline=0.0
        float chosenHeight=0.0
        FDRL_EvolutionCommand(player,["railgun_nuke","off"])
        foreach(float height in [190.0,170.0,210.0,150.0,130.0,110.0,90.0,70.0])
        {
            entity target=FDEvolution_WeakpointTarget(player,reaper,hit)
            wait 1.0
            hit.damage=0.0; hit.critical=false
            gun.SetWeaponChargeFractionForced(0.0)
            shot.pos=target.GetOrigin()+< -300,0,190>
            shot.dir=Normalize(target.GetOrigin()+<0,0,height>-shot.pos)
            OnWeaponNpcPrimaryAttack_titanweapon_sniper(gun,shot)
            wait 0.8
            target.Destroy()
            if(hit.critical && hit.damage>0.0) { baseline=expect float(hit.damage);chosenHeight=height;break }
        }
        FDEvolution_Check(baseline>0.0,"no real Railgun weak-point hit; reaper="+reaper)
        FDRL_EvolutionCommand(player,["railgun_nuke","on"])
        foreach(float height in [chosenHeight,190.0,170.0,210.0,150.0,130.0,110.0,90.0,70.0])
        {
            entity target=FDEvolution_WeakpointTarget(player,reaper,hit)
            wait 1.0
            hit.damage=0.0;hit.critical=false
            gun.SetWeaponChargeFractionForced(0.0)
            shot.pos=target.GetOrigin()+< -300,0,190>
            shot.dir=Normalize(target.GetOrigin()+<0,0,height>-shot.pos)
            OnWeaponNpcPrimaryAttack_titanweapon_sniper(gun,shot)
            wait 0.8
            target.Destroy()
            if(hit.critical && hit.damage>0.0) break
        }
        print("[FD-NEXT] Weak-point bonus reaper="+reaper+" baseline="+baseline+" stronger="+hit.damage)
        FDEvolution_Check(hit.critical && fabs(FDRL_Number(hit.damage)-baseline*1.3)<=2.0,"Railgun weak-point bonus is not 30%; reaper="+reaper)
    }
    print("[FD-NEXT] PASS real Railgun projectiles deal 30% more weak-point damage to Titans and Reapers")
    player.s.fdEvoWeakpointPassed <- true
}

entity function FDEvolution_WeakpointTarget(entity player,bool reaper,table hit)
{
    entity target
    if(reaper)
    {
        target=CreateNPCFromAISettings("npc_super_spectre",TEAM_IMC,player.GetOrigin()+<1000,0,0>,<0,180,0>)
        DispatchSpawn(target)
        target.EnableNPCFlag(NPC_IGNORE_ALL)
        target.SetMaxHealth(500000)
        target.SetHealth(500000)
    }
    else target=FDEvolution_Enemy(player,<1000,0,0>)
    target.SetNPCMoveSpeedScale(0.01)
    target.SetVelocity(<0,0,0>)
    AddEntityCallback_OnPostDamaged(target,void function(entity victim,var info) : (hit)
    {
        if(DamageInfo_GetDamageSourceIdentifier(info)!=eDamageSourceId.mp_titanweapon_sniper) return
        hit.damage=DamageInfo_GetDamage(info)
        hit.critical=(DamageInfo_GetCustomDamageType(info)&DF_CRITICAL)!=0
        print("[FD-NEXT] Railgun comparison hit="+DamageInfo_GetHitBox(info)+" critical="+hit.critical+" damage="+hit.damage)
    })
    return target
}

void function FDEvolution_Tripwire(entity player)
{
    vector origin=player.GetOrigin()+<1800,0,0>
    array points
    foreach(vector offset in [<0,0,0>,<140,0,0>,<140,140,0>])
    {
        TraceResults ground=TraceLine(origin+offset+<0,0,500>,origin+offset-<0,0,1000>,[player],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
        FDEvolution_Check(!ground.startSolid && ground.fraction<1.0,"no ground for controlled Tripwire set")
        points.append(FDRL_VectorData(ground.endPos+<0,0,2>))
    }
    origin=FDRL_DataVector(points[0])
    table record={kind="evo_trip",id="evolution_trigger",owner=FDRL_PlayerIdentity(player),type="ion",points=points,health=[300,300,300],remaining=0.0}
    FDRL_EvolutionTripRestore(player,record)
    entity target=FDEvolution_Enemy(player,origin+<70,0,0>-player.GetOrigin())
    int health=target.GetHealth()
    wait 0.3
    array sets=FDRL_EvolutionTripCapture()
    print("[FD-NEXT] Tripwire first crossing sets="+sets.len()+" damage="+(health-target.GetHealth()))
    FDEvolution_Check(sets.len()==1 && sets[0].remaining>9.0 && target.GetHealth()<health,"permanent Tripwire failed to trigger and start rearm")
    FDEvolution_Check(health-target.GetHealth()==1500,"Tripwire multiplied native damage across its three pylons")
    health=target.GetHealth()
    target.SetOrigin(origin+<70,800,0>)
    wait 1.0
    FDEvolution_Check(target.GetHealth()==health,"Tripwire damaged during rearm")
    print("[FD-NEXT] Tripwire waiting for second activation")
    wait 9.1
    sets=FDRL_EvolutionTripCapture()
    FDEvolution_Check(sets.len()==1 && sets[0].remaining<=0.1,"Tripwire did not finish its ten-second rearm")
    target.SetOrigin(origin+<70,0,0>)
    wait 0.3
    FDEvolution_Check(target.GetHealth()<health && FDRL_EvolutionTripCapture().len()==1,"Tripwire did not rearm after 10 seconds")
    FDEvolution_Check(health-target.GetHealth()==1500,"Tripwire second activation lost native per-victim damage limits")
    target.Destroy()
    FDRL_EvolutionTripClear()
    print("[FD-NEXT] PASS native enemy crossing triggers persistent Tripwire, 10-second non-damaging rearm and a second activation")
    for(int i=0;i<3;i++)
    {
        record.id="evolution_limit_"+i
        FDRL_EvolutionTripRestore(player,record)
    }
    entity carrier=FDRL_NativeCarrier(player,"mp_titanability_laser_trip")
    WeaponPrimaryAttackParams attack
    attack.pos=player.GetOrigin()+<0,0,180>
    attack.dir=<0,0,-1>
    attack.burstIndex=0
    FDEvolution_Check(FDRL_EvolutionTripCast(carrier,attack)>0,"native evolved Tripwire placement failed")
    carrier.Destroy()
    sets=FDRL_EvolutionTripCapture()
    bool oldest=false
    foreach(var set in sets) if(set.id=="evolution_limit_0") oldest=true
    FDEvolution_Check(sets.len()==3 && !oldest,"fourth placement did not replace the oldest of three sets")
    entity pylon=null
    foreach(entity prop in GetEntArrayByClass_Expensive("prop_dynamic"))
        if("fdEvoTrip" in prop.s && DistanceSqr(prop.GetOrigin(),origin)<1.0) {pylon=prop;break}
    if(!IsValid(pylon)) foreach(entity prop in GetEntArrayByClass_Expensive("prop_script"))
        if("fdEvoTrip" in prop.s && DistanceSqr(prop.GetOrigin(),origin)<1.0) {pylon=prop;break}
    FDEvolution_Check(IsValid(pylon),"restored pylon missing")
    int pylonHealth=pylon.GetHealth()
    pylon.TakeDamage(1000,player,player,{damageSourceId=eDamageSourceId.mp_titanweapon_sticky_40mm})
    FDEvolution_Check(IsValid(pylon) && pylon.GetHealth()==pylonHealth,"friendly damage destroyed an evolved set")
    target=FDEvolution_Enemy(player,<2500,0,0>)
    wait 1.0
    entity enemyGun=target.GetMainWeapons()[0]
    print("[FD-NEXT] Pylon before enemy hit invulnerable="+pylon.IsInvulnerable()+" team="+pylon.GetTeam()+" enemy="+IsEnemyTeam(pylon.GetTeam(),target.GetTeam()))
    AddEntityCallback_OnDamaged(pylon,void function(entity victim,var info)
    {print("[FD-NEXT] Pylon permitted damage="+DamageInfo_GetDamage(info)+" attacker="+DamageInfo_GetAttacker(info))})
    AddEntityCallback_OnPostDamaged(pylon,void function(entity victim,var info)
    {print("[FD-NEXT] Pylon final damage="+DamageInfo_GetDamage(info))})
    pylon.TakeDamage(1000,target,enemyGun,{weapon=enemyGun,scriptType=DF_BULLET,damageSourceId=eDamageSourceId.mp_titanweapon_sticky_40mm})
    wait 0.2
    print("[FD-NEXT] Tripwire enemy destruction remaining="+FDRL_EvolutionTripCapture().len()+" pylon="+pylon+" health="+(IsValid(pylon)?pylon.GetHealth():-1)+" attacker team="+target.GetTeam())
    FDEvolution_Check(FDRL_EvolutionTripCapture().len()==2,"enemy pylon destruction did not remove its set")
    target.Destroy()
    waitthread FDEvolution_Titan(player,"ion")
    FDEvolution_Check(FDRL_EvolutionTripCapture().len()==2,"Titan replacement removed permanent sets")
    var run=FDRL_Run(player)
    FDRL_RetryFreeze()
    array checkpoint=clone expect array(run.retry.equipment)
    FDRL_EvolutionTripClear()
    FDRL_RetryRefundRun(run)
    waitthread FDRL_RetryRestoreEquipment()
    sets=FDRL_EvolutionTripCapture()
    FDEvolution_Check(sets.len()==2 && checkpoint.len()==2,"retry failed to reconstruct combat-start sets")
    foreach(var set in sets)
    {
        bool found=false
        foreach(var saved in checkpoint) if(set.id==saved.id) found=true
        FDEvolution_Check(found,"retry changed a permanent set ID")
    }
    FDRL_EvolutionTripClear()
    print("[FD-NEXT] PASS fourth-set replacement, friendly immunity, enemy destruction, Titan replacement and retry reconstruction")
    player.s.fdEvoTripPassed <- true
}
#endif
