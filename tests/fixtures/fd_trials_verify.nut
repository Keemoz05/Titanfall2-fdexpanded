untyped
globalize_all_functions

void function FDCommand_Check(var ok,string message)
{
    if(!ok) throw message
    print("[FD-COMMAND] PASS "+message)
}
#if UI
bool fdTrialsStarted=false
void function FDCommand_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDTrials_Start() })
}
void function FDTrials_Start()
{
    if(fdTrialsStarted) return
    fdTrialsStarted=true
    wait 3.0
    try
    {
        if(FDRL_ProfileNeedsChoice())
        {
            FDRL_CreateProfileChoice(false)
            waitthread FDRL_ProfileSubmitName()
        }
        while(FDRL_ProfileChanging()) WaitFrame()
        CloseAllDialogs()
        FDSolo_Open(null)
        SetConVarBool("fd_rl_reward_cards",false)
        FDSolo_Draw()
        ClientCommand("jpeg fd_command_"+GetConVarString("fd_command_label")+"-setup")
        wait 0.4
        SetConVarInt("fd_solo_port",GetConVarInt("fd_command_port"))
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist","fd_easy")
        ClientCommand("fd_test_run")
        print("[FD-COMMAND] PASS UI test launch")
    }
    catch(ex) { print("[FD-COMMAND] FAIL UI "+ex); ClientCommand("quit") }
}
#endif
#if CLIENT
void function FDCommand_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_trials_test",void function(array<string> args)
    {
        RunUIScript("CloseAllDialogs")
        RunUIScript("CloseAllInGameMenus")
        if(args.len()==1 && args[0]=="tab")
        {
            GetLocalClientPlayer().ClientCommand("+showscores")
            thread FDTrials_Frame()
        }
        else if(args.len()==1 && args[0]=="notice")
            thread FDTrials_NoticeFrame()
        else GetLocalClientPlayer().ClientCommand("-showscores")
    })
    print("[FD-COMMAND] PASS CLIENT compile")
}
void function FDTrials_Frame()
{
    wait 0.2
    GetLocalClientPlayer().ClientCommand("jpeg fd_command_"+GetConVarString("fd_command_label")+"-trial")
}

void function FDTrials_NoticeFrame()
{
    wait 0.2
    GetLocalClientPlayer().ClientCommand("jpeg fd_command_"+GetConVarString("fd_command_label")+"-notice")
}
#endif
#if SERVER
bool function FDTrials_Diff(var a,var b,string path)
{
    if(typeof a!=typeof b) { print("[FD-TRIAL-DIFF] "+path+" "+typeof a+" / "+typeof b); return false }
    if(typeof a=="table" || typeof a=="array")
    {
        if(a.len()!=b.len()) { print("[FD-TRIAL-DIFF] "+path+" length"); return false }
        foreach(key,value in a)
        {
            if(typeof a=="table" && !(key in b)) { print("[FD-TRIAL-DIFF] "+path+" missing key"); return false }
            if(!FDTrials_Diff(value,b[key],path+"."+key)) return false
        }
        return true
    }
    if(a!=b) { print("[FD-TRIAL-DIFF] "+path+" different scalar"); return false }
    return true
}
void function FDCommand_ServerInit()
{
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddCallback_EntitiesDidLoad(void function() { thread FDTrials_Run() })
}
entity function FDTrials_Titan(entity player,string type,vector point)
{
    if(player.IsTitan())
    {
        entity previous=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
        DispatchSpawn(previous)
        TitanBecomesPilot(player,previous)
        wait 0.5
    }
    entity old=player.GetPetTitan()
    if(IsValid(old)) old.Destroy()
    entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist(type),point,<0,0,0>)
    DispatchSpawn(npc)
    wait 0.3
    PilotBecomesTitan(player,npc)
    wait 2.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    player.SetInvulnerable()
    FDRL_Apply(player)
    return player
}
entity function FDTrials_Target(vector point,int team=TEAM_IMC)
{
    entity target=CreateNPCTitan("titan_atlas",team,point,<0,180,0>)
    SetSpawnOption_AISettings(target,"npc_titan_atlas_tracker")
    DispatchSpawn(target)
    target.EnableNPCFlag(NPC_IGNORE_ALL | NPC_NO_PAIN | NPC_NO_GESTURE_PAIN)
    target.SetNPCMoveSpeedScale(0.01)
    target.SetVelocity(<0,0,0>)
    TakeAllWeapons(target)
    target.SetMaxHealth(100000)
    target.SetHealth(100000)
    target.GetTitanSoul().SetShieldHealthMax(2500)
    target.GetTitanSoul().SetShieldHealth(0)
    return target
}
void function FDTrials_Hit(entity victim,entity attacker,entity weapon,float damage,int source,int flags=0)
{
    victim.TakeDamage(damage,attacker,attacker,{origin=victim.GetWorldSpaceCenter(),weapon=weapon,damageSourceId=source,scriptType=flags})
}
void function FDTrials_Run()
{
    array<entity> targets
    try
    {
        float deadline=Time()+100.0
        while((GetGameState()!=eGameState.Playing || !GetPlayerArrayOfTeam(TEAM_MILITIA).len()) && Time()<deadline) wait 0.1
        entity player=GetPlayerArrayOfTeam(TEAM_MILITIA)[0]
        while((!IsAlive(player) || FDRL_Run(player)==null || FDRL_Run(player).prepared!=4) && Time()<deadline) wait 0.1
        var run=FDRL_Run(player)
        FDCommand_Check(GetConVarInt("fd_rl_trial_damage_override")==0,"live Evolution trials use the low gameplay targets")
        // Easy, Regular, Hard, Master, Insane. One-hit attacks count Titan hits.
        table goals={
            ronin=[[500,3200,4800,6400,8000],[300,4000,6000,8000,10000]],
            legion=[[800,3200,4800,6400,8000],[500,4000,6000,8000,10000]],
            ion=[[400,6000,9000,12000,15000],[600,2400,3600,4800,6000]],
            northstar=[[500,2000,3000,4000,5000],[350,1400,2100,2800,3500]],
            tone=[[600,2400,3600,4800,6000],[500,2000,3000,4000,5000]],
            scorch=[[600,3200,4800,6400,8000],[300,1200,1800,2400,3000]]}
        FDCommand_Check(difficultyLevel==eFDDifficultyLevel.EASY,"trial fixture runs on Easy")
        foreach(string type,var pair in goals) for(int choice=0;choice<2;choice++)
        {
            FDCommand_Check(FDRL_TrialSpec(type,choice).damage==pair[choice][0],"live Easy trial target: "+type+" / "+choice)
            for(int level=0;level<5;level++)
                FDCommand_Check(FDRL_TrialSpecFor(type,choice,level).damage==pair[choice][level],"difficulty trial target: "+type+" / "+choice+" / "+level)
        }
        FDCommand_Check(FDRL_TrialNormalSpec("vanguard",0).name=="" && FDRL_TrialNormalSpec("vanguard",1).name=="","Monarch has no damage trial")
        FDCommand_Check(!FDRL_CardsEnabled(run) && run.claimed==4 && run.reward.cards.len()==0,"new Cards Off run has no wave cards or choice gate")
        FDCommand_Check(FDRL_AugmentPrice(run)==350,"Cards Off augment price is 350")
        SetConVarBool("fd_rl_reward_cards",true)
        FDCommand_Check(!FDRL_CardsEnabled(run),"changing console setting does not change an active run")
        table classic=FDRL_NewRun()
        FDRL_Prepare(classic,0)
        FDCommand_Check(FDRL_CardsEnabled(classic) && classic.reward.cards.len()==3 && FDRL_PendingChoice(classic) && FDRL_AugmentPrice(classic)==350,"Cards On keeps original cards and 350 price")
        delete classic.rewardCards
        delete classic.trial
        FDCommand_Check(FDRL_CardsEnabled(classic),"older missing-mode run keeps cards")
        FDRL_MonarchTest()
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        vector point=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        waitthread FDTrials_Titan(player,"ion",point)
        FDCommand_Check(run.trial.len()==5 && FDRL_TrialValid(run.trial),"personal Titan automatically receives one valid trial")
        int roll=expect int(run.trial.choice)
        entity soul=player.GetTitanSoul()
        FDRL_TrialAttach(player,run)
        FDCommand_Check(roll==run.trial.choice,"repeated attachment keeps the same roll")
        entity enemy=FDTrials_Target(point+<600,0,0>)
        targets.append(enemy)
        entity friendly=FDTrials_Target(point+<900,0,0>,TEAM_MILITIA)
        targets.append(friendly)
        int source=roll==0?eDamageSourceId.mp_titanweapon_laser_lite:eDamageSourceId.mp_titanweapon_particle_accelerator
        entity weapon=roll==0?player.GetOffhandWeapon(OFFHAND_LEFT):player.GetMainWeapons()[0]
        FDTrials_Hit(enemy,player,weapon,100.0,source)
        FDCommand_Check(run.trial.progress>0.0 && !run.trial.complete,"native enemy damage advances only the assigned trial")
        table progressText=FDRL_TrialPacket(run)
        FDCommand_Check(progressText.name==FDRL_TrialNormalSpec("ion",roll).name && progressText.text.find("enemy damage.")!=null,"Tab shows the attack and damage progress")
        float progress=FDRL_Number(run.trial.progress)
        FDTrials_Hit(enemy,player,weapon,100.0,eDamageSourceId.mp_titanweapon_sticky_40mm)
        FDTrials_Hit(friendly,player,weapon,100.0,source)
        FDCommand_Check(run.trial.progress==progress,"wrong source and friendly damage do not advance trial")
        enemy.GetTitanSoul().SetShieldHealth(500)
        FDTrials_Hit(enemy,player,weapon,100.0,source)
        FDCommand_Check(run.trial.progress>progress,"absorbed shield damage counts")
        enemy.GetTitanSoul().SetShieldHealth(0)
        enemy.SetHealth(100)
        progress=FDRL_Number(run.trial.progress)
        FDTrials_Hit(enemy,player,weapon,1000.0,source)
        FDCommand_Check(run.trial.progress-progress<=100.01,"overkill is excluded")
        var record=run.trial
        entity disembarked=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
        DispatchSpawn(disembarked)
        TitanBecomesPilot(player,disembarked)
        wait 1.0
        entity pet=player.GetPetTitan()
        FDRL_Apply(player)
        FDCommand_Check(run.trial==record && pet.GetTitanSoul().s.fdrlTrial==record,"disembark keeps the living Titan trial")
        enemy=FDTrials_Target(point+<650,0,0>); targets.append(enemy)
        progress=FDRL_Number(run.trial.progress)
        FDTrials_Hit(enemy,pet,pet.GetMainWeapons()[0],100.0,source)
        FDCommand_Check(run.trial.progress==progress,"Auto-Titan damage does not progress the trial")
        PilotBecomesTitan(player,pet)
        wait 2.0
        while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
        FDRL_Apply(player)
        run.trial.progress=float(run.trial.target)-10.0
        weapon=roll==0?player.GetOffhandWeapon(OFFHAND_LEFT):player.GetMainWeapons()[0]
        FDTrials_Hit(enemy,player,weapon,100.0,source)
        FDCommand_Check(run.trial.complete && FDRL_EvolutionHas(player,"laser_charge") && FDRL_EvolutionHas(player,"laser_core_mobility"),"completion immediately grants the complete Ion bundle")
        FDCommand_Check(FDRL_TrialPacket(run).len()==0,"completed trial leaves only the earned power-up in Tab")
        ServerToClientStringCommand(player,"fd_trials_test notice")
        table across=DecodeJSON(EncodeJSON(run),true)
        FDRL_Prepare(across,expect int(run.prepared)+1)
        FDCommand_Check(across.trial.complete && across.trial.choice==roll && across.claimed==across.prepared,"wave preparation keeps trial state without creating reward cards")
        FDCommand_Check(run.shared.evolutions.len()==0,"trial reward never becomes permanent shared ownership")
        table checkpoint=FDRL_PlayerCheckpoint(player)
        FDCommand_Check(checkpoint.run.trial.complete && !checkpoint.run.rewardCards && FDRL_TrialValid(checkpoint.run.trial),"fresh-Pilot checkpoint preserves mode, roll and temporary Evolution")
        var copy=DecodeJSON(EncodeJSON(checkpoint.run),true)
        FDCommand_Check(FDRL_ValidateRunSnapshot(copy),"new-mode run passes native save validation")
        delete copy.rewardCards; delete copy.trial
        copy.shared.evolutions.append("laser_charge")
        FDCommand_Check(FDRL_ValidateRunSnapshot(copy) && FDRL_CardsEnabled(copy) && copy.shared.evolutions.contains("laser_charge"),"legacy save fields and earned Evolution remain valid")
        table disk=FDRL_CaptureCheckpoint()
        NSSaveJSONFile("fd_trials_probe.json",disk)
        wait 0.5
        table probe=FDRL_ReadRecord("fd_trials_probe.json")
        FDCommand_Check(probe.ok && FDTrials_Diff(disk,probe.data,"checkpoint"),"checkpoint JSON round trip preserves field types")
        FDCommand_Check(FDRL_CheckpointValid(disk) && FDRL_StoreSave("run",expect string(disk.identity),disk),"trial checkpoint writes through verified disk storage")
        table loaded=FDRL_StoreLoad("run",true)
        FDCommand_Check(loaded.ok && !loaded.absent && !loaded.payload.players[FDRL_PlayerIdentity(player)].run.rewardCards,"disk load retains the saved reward mode despite next-run setting")
        run.retry.trial <- clone expect table(run.trial)
        run.retry.trialSeed <- run.seed
        run.retry.refunded=false
        run.trial={}
        FDRL_RetryRefundRun(run)
        FDCommand_Check(run.trial.complete,"retry restores checkpoint trial instead of rerolling")
        FDRL_TrialAttach(player,run)
        FDRL_PushUI(player,"update")
        ServerToClientStringCommand(player,"fd_trials_test tab")
        wait 0.6
        entity doomed=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
        DispatchSpawn(doomed)
        TitanBecomesPilot(player,doomed)
        wait 1.0
        FDRL_Apply(player)
        doomed.Die(svGlobal.worldspawn,svGlobal.worldspawn,{scriptType=DF_SKIP_DAMAGE_PROT|DF_SKIPS_DOOMED_STATE|DF_GIB,damageSourceId=eDamageSourceId.damagedef_suicide})
        wait 0.3
        FDCommand_Check(run.trial.len()==0,"real Titan destruction clears its trial and reward")
        waitthread FDRL_TrialsResume(player,expect table(loaded.payload))
        run=FDRL_Run(player)
        FDCommand_Check(run.trial.complete && run.trial.choice==roll && !FDRL_CardsEnabled(run),"native Resume path restores saved trial and mode")
        waitthread FDTrials_Titan(player,"ion",point)
        FDCommand_Check(FDRL_EvolutionHas(player,"laser_charge") && FDRL_EvolutionHas(player,"laser_core_mobility") && run.trial.choice==roll,"matching Titan after Resume regains saved Evolution without reroll")
        // Monarch earns its Evolution from Core 6, so its Titanfall clears the trial.
        waitthread FDTrials_Titan(player,"vanguard",point)
        FDCommand_Check(!run.trial.len() && FDRL_TrialPacket(run).name=="Monarch Upgrade Cores","Monarch replaces the trial with Core progress")
        entity siphon=player.GetOffhandWeapon(OFFHAND_LEFT)
        enemy=FDTrials_Target(point+<700,0,0>); targets.append(enemy)
        FDTrials_Hit(enemy,player,siphon,100.0,eDamageSourceId.mp_titanweapon_stun_laser)
        FDCommand_Check(!("fdrlSiphonMark" in enemy.s),"Energy Siphon no longer marks enemies")
        entity gun=player.GetMainWeapons()[0]
        // Exercise source routing with native damage-info objects, including
        // thermite's separate tick source and Power Shot's explosion flags.
        table mapping={type="",choice=0,matched=false}
        enemy.SetOrigin(player.GetOrigin()+<120,0,0>)
        AddEntityCallback_OnPostDamaged(enemy,void function(entity victim,var info) : (mapping,player)
        { mapping.matched=FDRL_TrialSource(expect string(mapping.type),expect int(mapping.choice),player,victim,info) })
        // The last value says whether the source should count for that trial.
        array routes=[
            ["ronin",0,"melee_titan_sword",DF_MELEE,true], ["ronin",1,"mp_titanweapon_arc_wave",0,true],
            ["legion",0,"mp_titanweapon_predator_cannon",0,true], ["legion",1,"mp_titanweapon_predator_cannon",DF_EXPLOSION,true],
            ["ion",0,"mp_titanweapon_laser_lite",0,true], ["ion",1,"mp_titanweapon_particle_accelerator",0,true],
            ["northstar",1,"mp_titanweapon_dumbfire_rockets",0,true],
            ["tone",0,"mp_titanweapon_sticky_40mm",0,true], ["tone",1,"mp_titanweapon_tracker_rockets",0,true],
            ["scorch",0,"mp_titanweapon_meteor",0,true], ["scorch",0,"mp_titanweapon_meteor_thermite",0,true],
            ["scorch",0,"mp_titanweapon_flame_wall",0,false], ["scorch",0,"mp_titanability_slow_trap",0,false],
            ["scorch",1,"mp_titanweapon_heat_shield",0,true]]
        foreach(var route in routes)
        {
            mapping.type=route[0];mapping.choice=route[1];mapping.matched=false
            string id=expect string(route[2])
            FDCommand_Check(id in eDamageSourceId,"native trial damage source exists: "+id)
            FDTrials_Hit(enemy,player,gun,10.0,eDamageSourceId[id],expect int(route[3]))
            FDCommand_Check(mapping.matched==route[4],"native trial source "+(route[4]?"routes":"is excluded")+": "+id+" / "+route[1])
        }
        waitthread FDTrials_Titan(player,"ion",point)
        run.trial={type="ion",choice=0,target=10000,progress=100.0,complete=false}
        FDRL_Apply(player)
        FDCommand_Check(run.trial.target==400 && run.trial.progress==100.0 && !run.trial.complete,"unfinished saved trial keeps progress at its lower target")
        run.trial={type="ion",choice=0,target=10000,progress=500.0,complete=false}
        FDRL_Apply(player)
        FDCommand_Check(run.trial.target==400 && run.trial.progress==400.0 && run.trial.complete && FDRL_EvolutionHas(player,"laser_charge"),"saved damage above the new target earns the Evolution")
        SetConVarInt("fd_rl_trial_damage_override",1)
        run.trial={type="ion",choice=0,target=10000,progress=0.0,complete=false}
        FDRL_Apply(player)
        FDCommand_Check(run.trial.target==1 && !run.trial.complete,"unfinished saved trial adopts one-damage test target")
        enemy=FDTrials_Target(point+<700,0,0>);targets.append(enemy)
        FDTrials_Hit(enemy,player,player.GetOffhandWeapon(OFFHAND_LEFT),1.0,eDamageSourceId.mp_titanweapon_laser_lite)
        FDCommand_Check(run.trial.complete && FDRL_EvolutionHas(player,"laser_charge"),"one native enemy damage completes Evolution test trial")
        SetConVarInt("fd_rl_trial_damage_override",0)
        FDRL_Apply(player)
        FDCommand_Check(run.trial.complete && run.trial.target==1,"disabling test override preserves earned Evolution")
        waitthread FDTrials_Titan(player,"northstar",point)
        ServerToClientStringCommand(player,"fd_trials_test close")
        run.trial.choice=0;run.trial.target=FDRL_TrialSpec("northstar",0).damage;run.trial.progress=0.0;run.trial.complete=false
        gun=player.GetMainWeapons()[0]
        player.SetActiveWeaponByName(gun.GetWeaponClassName())
        deadline=Time()+8.0
        while(!gun.IsReadyToFire() && Time()<deadline) wait 0.1
        FDCommand_Check(gun.IsReadyToFire(),"native Railgun deployed and ready after closing trial scoreboard")
        table hit={critical=false}
        vector ornull weakPoint=null
        foreach(entity spawn in GetEntArrayByClass_Expensive("info_spawnpoint_titan"))
        {
            vector ornull ground=NavMesh_ClampPointForHullWithExtents(spawn.GetOrigin(),HULL_TITAN,<128,128,256>)
            if(ground==null || Distance(expect vector(ground),player.GetOrigin())<600.0) continue
            vector candidate=expect vector(ground)
            TraceResults hull=TraceHull(candidate+<0,0,8>,candidate+<0,0,8>,< -80,-80,0>,<80,80,260>,[],TRACE_MASK_TITANSOLID,TRACE_COLLISION_GROUP_NONE)
            TraceResults shooterHull=TraceHull(candidate+< -300,0,8>,candidate+< -300,0,8>,< -80,-80,0>,<80,80,260>,[],TRACE_MASK_TITANSOLID,TRACE_COLLISION_GROUP_NONE)
            TraceResults ray=TraceLine(candidate+< -300,0,190>,candidate+<0,0,190>,[],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
            if(hull.startSolid || hull.allSolid || shooterHull.startSolid || shooterHull.allSolid || ray.startSolid || ray.fraction<0.999) continue
            weakPoint=candidate; break
        }
        FDCommand_Check(weakPoint!=null,"clear native Titan ground and shooting ray for weak-spot test")
        entity weak=FDTrials_Target(expect vector(weakPoint));targets.append(weak)
        weak.SetAngles(<0,180,0>)
        player.SetOrigin(weak.GetOrigin()+< -300,0,0>)
        wait 1.0
        AddEntityCallback_OnPostDamaged(weak,void function(entity victim,var info) : (hit)
        { if(DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId.mp_titanweapon_sniper) { hit.critical=hit.critical || (DamageInfo_GetCustomDamageType(info)&DF_CRITICAL)!=0; print("[FD-COMMAND] Railgun hitbox="+DamageInfo_GetHitBox(info)+" critical="+hit.critical) } })
        bool found=false
        foreach(float side in [0.0,-32.0,32.0,-48.0,48.0,-16.0,16.0])
        {
        if(found) break
        foreach(float height in [190.0,170.0,210.0,150.0,130.0,110.0,90.0,70.0])
        {
            run.trial.progress=0.0;hit.critical=false
            gun.SetWeaponPrimaryClipCount(6)
            gun.SetWeaponChargeFractionForced(0.0)
            WeaponPrimaryAttackParams shot
            shot.pos=weak.GetOrigin()+< -300,0,190>
            shot.dir=Normalize(weak.GetOrigin()+<0,side,height>-shot.pos)
            print("[FD-COMMAND] Railgun probe class="+gun.GetWeaponClassName()+" ready="+gun.IsReadyToFire()+" charge="+gun.GetWeaponChargeLevel())
            var fired=OnWeaponNpcPrimaryAttack_titanweapon_sniper(gun,shot)
            print("[FD-COMMAND] Railgun probe fired="+fired)
            wait 0.5
            if(hit.critical) { found=run.trial.progress>0.0; break }
            FDCommand_Check(run.trial.progress==0.0,"Railgun body hits do not advance the weak-spot trial")
        }
        }
        FDCommand_Check(found,"real Railgun weak-spot projectile advances the Northstar trial")
        waitthread FDTrials_Titan(player,"tone",point)
        entity salvo=player.GetOffhandWeapon(OFFHAND_EQUIPMENT)
        float baseRadius=salvo.GetWeaponSettingFloat(eWeaponVar.explosionradius)
        int baseDamage=salvo.GetWeaponSettingInt(eWeaponVar.explosion_damage_heavy_armor)
        run.trial.progress=float(run.trial.target)
        run.trial.complete=true
        FDRL_Apply(player)
        FDCommand_Check(salvo.HasMod("fd_evo_salvo") &&
            fabs(salvo.GetWeaponSettingFloat(eWeaponVar.explosionradius)-baseRadius*1.5)<0.001 &&
            abs(salvo.GetWeaponSettingInt(eWeaponVar.explosion_damage_heavy_armor)-int(baseDamage*1.5))<=1,
            "Evolved Salvo keeps 1.5x damage and blast radius")
        print("[FD-COMMAND] PASS SERVER finished")
    }
    catch(ex) { print("[FD-COMMAND] FAIL SERVER "+ex) }
    foreach(entity target in targets) if(IsValid(target)) target.Destroy()
    wait 0.5
    ServerCommand("quit")
}
#endif
