untyped
globalize_all_functions

#if CLIENT
void function FDIonCore_ClientInit()
{
    if(GetConVarString("fd_next_mode")!="ion-core") return
    AddServerToClientStringCommandCallback("fd_ion_input",void function(array<string> args)
    {
        if(args.len()!=1) return
        RunUIScript("CloseAllInGameMenus")
        entity player=GetLocalClientPlayer()
        if(args[0]=="core") { player.ClientCommand("+ability 1"); thread FDIonCore_Release(player,1) }
        else if(args[0]=="dash") { player.ClientCommand("+forward -3"); player.ClientCommand("+ability 3 -3"); thread FDIonCore_Release(player,3) }
        else if(args[0]=="hover") FDRL_IonHoverKey(player)
        else if(args[0]=="tactical" || args[0]=="both_hover")
        {
            if(args[0]=="both_hover") FDRL_IonHoverKey(player)
            player.ClientCommand("+offhand2")
            thread FDIonCore_Release(player,2)
        }
        else if(["capture","reflection","double"].contains(args[0])) player.ClientCommand("jpeg fd_next_"+GetConVarString("fd_next_label")+"-"+args[0])
        else if(args[0]=="stop") { player.ClientCommand("-forward -3"); player.ClientCommand("-ability 3 -3") }
        else player.ClientCommand("fd_ability "+args[0])
    })
}
void function FDIonCore_Release(entity player,int button)
{
    wait 0.1
    if(IsValid(player)) player.ClientCommand(button==1?"-ability 1":button==2?"-offhand2":"-ability 3 -3")
}
#endif

#if SERVER
void function FDIonCore_Verify(entity player)
{
    try
    {
        FDNext_Check(!FDRL_DEVELOPMENT_ENABLED && !FDRL_TestFinalWaveStart(),"Ion Core test must keep normal live starts/helpers")
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        waitthread FDIonCore_CommandAfterResume(player)
        FDNext_Check("fdIonResumeCommandsPassed" in player.s && player.s.fdIonResumeCommandsPassed,"Reinforcement Resume check did not finish")
        TitanLoadoutDef kit=GetBaseTitanByClassNoPersist("ion")
        vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,origin,<0,0,0>)
        DispatchSpawn(npc)
        PilotBecomesTitan(player,npc)
        wait 3.0
        while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
        FDNext_Check(player.IsTitan() && FDRL_TitanType(player)=="ion","Ion transfer failed")
        var run=FDRL_Run(player)
        run.shared.augments=["ion_flight","energy_siphon","extended_operation"]
        run.shared.abilityKeys={ion_flight=1,energy_siphon=2}
        FDRL_Apply(player)
        FDNext_Check(!FDRL_HasAugment(player,"afterburner"),"Core air dash must work without Afterburner")
        entity soul=player.GetTitanSoul()
        entity core=player.GetOffhandWeapon(OFFHAND_EQUIPMENT)
        FDNext_Check(core.GetWeaponClassName()=="mp_titancore_laser_cannon","Laser Core missing")
        entity primary=player.GetMainWeapons()[0]
        int ammo=primary.GetWeaponPrimaryClipCount()
        float gravity=expect float(player.GetPlayerSettingsField("gravityScale"))

        waitthread FDIonCore_Start(player,core)
        FDNext_Check(FDRL_IonLaserCoreActive(player) && !expect bool(core.s.fdrlLaserOwnsDodgeLock),"Ion Laser Core still owns a dash lock")
        float expires=soul.GetCoreChargeExpireTime()
        waitthread FDIonCore_Dash(player)
        FDNext_Check("fdIonDashPassed" in player.s && player.s.fdIonDashPassed,"Ground dash failed")
        ServerToClientStringCommand(player,"fd_ion_input 2")
        wait 0.15
        FDNext_Check(!("energy_siphon" in run.shared.powerReady),"Unrelated borrowed attack bypassed the Core lock")
        ServerToClientStringCommand(player,"fd_ion_input 1")
        wait 0.25
        FDNext_Check(FDPowers_BuffState(player).flight>Time(),"Numbered Borrowed Flight did not start during Laser Core")
        FDNext_Check(player.GetVelocity().z>0.0,"Flight did not lift Ion")
        player.Server_SetDodgePower(100.0)
        waitthread FDIonCore_Dash(player)
        FDNext_Check(player.s.fdIonDashPassed,"Air dash failed")
        FDNext_Check(FDRL_IonLaserCoreActive(player) && fabs(soul.GetCoreChargeExpireTime()-expires)<0.05,"Dash/Flight canceled or extended Laser Core")
        FDNext_Check(primary.GetWeaponPrimaryClipCount()==ammo,"Movement changed primary ammunition")
        ServerToClientStringCommand(player,"fd_ion_input 1")
        wait 0.2
        FDNext_Check(FDPowers_BuffState(player).flight==0.0 && "flight" in run.shared.timers && run.shared.timers.flight>Time()+17.0,"Flight cancel lost normal cooldown")
        FDNext_Check(fabs(string(player.kv.gravity).tofloat()-gravity)<0.01,"Flight cancel did not restore gravity")
        print("[FD-NEXT] PASS native Laser Core ground/air dash, numbered Flight start/cancel, normal cooldown, blocked borrowed attack and unchanged Core expiry/ammo")
        while(FDRL_CoreControlsWeapons(player)) wait 0.1
        FDNext_Check(!FDRL_IonLaserCoreActive(player),"Laser Core exception survived its end")
        player.Server_SetDodgePower(100.0)
        waitthread FDIonCore_Dash(player)
        FDNext_Check(player.s.fdIonDashPassed,"Dash stayed locked after Core end")

        // Use the real cooldown before testing flight-before-Core order.
        wait max(0.1,expect float(run.shared.timers.flight)-Time()+0.2)
        ServerToClientStringCommand(player,"fd_ion_input 1")
        wait 0.25
        FDNext_Check(FDPowers_BuffState(player).flight>Time(),"Ready Flight did not restart")
        if("fdrlLaserOwnsDodgeLock" in core.s) delete core.s.fdrlLaserOwnsDodgeLock
        waitthread FDIonCore_Start(player,core)
        FDNext_Check(FDPowers_BuffState(player).flight>Time() && FDRL_IonLaserCoreActive(player),"Starting Laser Core canceled existing Flight")
        ServerToClientStringCommand(player,"fd_ion_input 1")
        wait 0.2
        FDNext_Check(FDPowers_BuffState(player).flight==0.0 && FDRL_IonLaserCoreActive(player),"Flight cancel stopped Laser Core")
        while(FDRL_CoreControlsWeapons(player)) wait 0.1
        FDNext_Check(FDRL_RunStorageAvailable(),"Saving disabled")
        print("[FD-NEXT] PASS Flight-before-Core order, normal Core end, post-Core dash, movement cleanup and enabled saving")
        waitthread FDIonCore_Evolved(player,core,gravity)
        FDNext_Check("fdIonEvolvedPassed" in player.s && player.s.fdIonEvolvedPassed,"Evolved Core checks did not finish")
        waitthread FDIonCore_Reflect(player,core)
        FDNext_Check("fdIonReflectionPassed" in player.s && player.s.fdIonReflectionPassed,"Continuous reflection checks did not finish")
        waitthread FDIonCore_ReflectTwice(player,core)
        FDNext_Check("fdIonDoubleReflectionPassed" in player.s && player.s.fdIonDoubleReflectionPassed,"Second reflection did not finish")
        waitthread FDIonCore_CancelWindup(player,core)
        FDNext_Check("fdIonWindupCancelled" in player.s && player.s.fdIonWindupCancelled,"Windup cancellation checks did not finish")
        SetConVarInt("fd_next_done",1)
    }
    catch(ex) { print("[FD-NEXT] FAIL Ion Core "+ex) }
}

void function FDIonCore_CommandAfterResume(entity player)
{
    array rows=FDTitanTeam_Status()
    FDRL_CommandRequest(player,["chassis","0",string(rows[0].revision),"ion"])
    rows=FDTitanTeam_Status()
    FDRL_CommandRequest(player,["kit","0",string(rows[0].revision),"arc"])
    rows=FDTitanTeam_Status()
    int startMoney=GetPlayerMoney(player)
    FDRL_CommandRequest(player,["call","0",string(rows[0].revision),"-"])
    float deadline=Time()+12.0
    while(FDTitanTeam_Status()[0].health<=0 && Time()<deadline) wait 0.1
    FDNext_Check(FDTitanTeam_Status()[0].health>0,"Initial friendly Ion did not deploy")
    int paidMoney=GetPlayerMoney(player)
    FDNext_Check(paidMoney==startMoney-FDRL_COMMAND_TITAN_PRICE,"Initial friendly Titan purchase failed")

    table save=FDRL_CaptureCheckpoint()
    FDNext_Check(FDRL_CheckpointValid(save) && FDRL_StoreSave("run",expect string(save.identity),save),"Could not write the Resume test checkpoint")
    SetConVarBool("fd_rl_resume",true)
    FDRL_CheckpointBeforeMatch()
    FDRL_RestoreWorld()
    FDNext_Check(FDRL_IsResumedMatch() && GetPlayerMoney(player)==paidMoney,"Resume dropped the friendly Titan purchase or cash")

    rows=FDTitanTeam_Status()
    FDNext_Check(rows[0].called && rows[0].type=="ion" && rows[0].health>0,"Resume did not restore the deployed Ion")
    FDRL_CommandRequest(player,["order","0",string(rows[0].revision),"attack"])
    rows=FDTitanTeam_Status()
    FDNext_Check(rows[0].order=="attack","Resume rejected Attack on the deployed Ion")
    FDRL_CommandRequest(player,["chassis","0",string(rows[0].revision),"scorch"])
    rows=FDTitanTeam_Status()
    FDNext_Check(rows[0].nextType=="scorch" && rows[0].type=="ion","Resume rejected the queued chassis change or replaced the living Ion early")
    FDRL_CommandRequest(player,["order","0",string(rows[0].revision),"defend"])
    rows=FDTitanTeam_Status()
    FDNext_Check(rows[0].order=="defend" && GetPlayerMoney(player)==paidMoney,"Resume rejected Defend or charged for the selections")
    player.s.fdIonResumeCommandsPassed <- true
    print("[FD-NEXT] PASS disk Resume restored the friendly purchase and accepted Attack, Defend and a queued chassis change")
}

void function FDIonCore_Evolved(entity player,entity core,float gravity)
{
    var run=FDRL_Run(player)
    run.shared.augments=["extended_operation"]
    run.shared.abilityKeys={}
    run.shared.evolutions=["laser_charge","permanent_tripwire"]
    FDNext_Check(FDRL_EvolutionDataValid(run.shared),"Old Ion reward failed validation")
    FDRL_Apply(player)
    FDNext_Check(FDRL_GoldOwned(run.shared,"gold_ion") && !run.shared.evolutions.contains("permanent_tripwire"),"Old Ion reward did not migrate")
    FDNext_Check(FDRL_EvolutionHas(player,"laser_core_mobility") && !FDRL_HasAugment(player,"ion_flight"),"Built-in hover still needs Borrowed Flight")
    float borrowedReady=FDRL_Number(run.shared.timers.flight)
    player.Server_SetDodgePower(0.0)
    delete core.s.fdrlLaserOwnsDodgeLock
    waitthread FDIonCore_Start(player,core)
    FDNext_Check(player.GetDodgePower()>99.0 && !PlayerHasPassive(player,ePassives.PAS_SHIFT_CORE),
        "Evolved Core did not refill the dash meter or altered Ion's melee")
    ServerToClientStringCommand(player,"fd_ion_input capture")
    float expires=player.GetTitanSoul().GetCoreChargeExpireTime()
    waitthread FDIonCore_Dash(player)
    float spent=player.GetDodgePower()
    wait 0.35
    FDNext_Check(player.GetDodgePower()>spent+25.0,"Sword Core recharge did not replenish dash power quickly")

    float ground=player.GetOrigin().z
    ServerToClientStringCommand(player,"fd_ion_input both_hover")
    wait 0.32
    FDNext_Check(player.GetVelocity().z>120.0 && player.GetOrigin().z>ground+25.0 &&
        fabs(string(player.kv.gravity).tofloat())<0.01,"G bound to Tactical did not toggle hover exactly once")
    FDNext_Check(string(player.kv.airSpeed).tofloat()==450.0 && string(player.kv.airAcceleration).tofloat()==1350.0,
        "Core hover failed to apply the faster air movement")
    wait 1.05
    float altitude=player.GetOrigin().z
    wait 0.15
    FDNext_Check(fabs(player.GetOrigin().z-altitude)<20.0,"Core hover did not hold altitude")
    waitthread FDIonCore_Dash(player)
    ServerToClientStringCommand(player,"fd_ion_input tactical")
    wait 0.2
    FDNext_Check(fabs(string(player.kv.gravity).tofloat()-gravity)<0.01 && player.GetVelocity().z<0.0 &&
        IsTitanCoreFiring(player),"Bound Tactical did not descend while keeping the beam")
    ServerToClientStringCommand(player,"fd_ion_input hover")
    wait 0.2
    FDNext_Check(fabs(string(player.kv.gravity).tofloat())<0.01 && fabs(player.GetTitanSoul().GetCoreChargeExpireTime()-expires)<0.05,
        "Relaunch failed or changed Core duration")
    while(FDRL_CoreControlsWeapons(player)) WaitFrame()
    FDNext_Check(fabs(string(player.kv.gravity).tofloat()-gravity)<0.01 &&
        run.shared.timers.flight==borrowedReady,"Core end left movement or Borrowed Flight changes")
    print("[FD-NEXT] PASS evolved Ion reward migration, quick dash recharge, G and Tactical hover, single toggle for shared binding and Core end cleanup")
    player.s.fdIonEvolvedPassed <- true
}

// Search a real map for an angled wall and space for an off-axis target.
table function FDIonCore_ReflectionLane(entity player)
{
    array<vector> origins=[player.GetOrigin()]
    foreach(entity spawn in GetEntArrayByClass_Expensive("info_spawnpoint_titan"))
        origins.append(spawn.GetOrigin())
    vector eyeOffset=player.EyePosition()-player.GetOrigin()
    foreach(vector origin in origins)
    {
        vector eye=origin+eyeOffset
        for(int yaw=0;yaw<360;yaw+=10)
        {
            vector angles=<0,yaw,0>
            vector dir=AnglesToForward(angles)
            TraceResults wall=TraceLine(eye,eye+dir*1200.0,[player],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
            if(wall.startSolid || wall.fraction<0.16 || wall.fraction>=1.0 || !IsValid(wall.hitEnt) || !wall.hitEnt.IsWorld()) continue
            float incidence=DotProduct(dir,wall.surfaceNormal)
            if(fabs(wall.surfaceNormal.z)>0.05 || incidence < -0.85 || incidence > -0.35) continue
            vector bounce=Normalize(dir-2.0*incidence*wall.surfaceNormal)
            vector reflectedStart=wall.endPos+wall.surfaceNormal*2.0
            vector target=reflectedStart+bounce*375.0
            TraceResults clear=TraceLine(reflectedStart,target,[player],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
            if(clear.startSolid || clear.fraction<1.0) continue
            TraceResults floor=TraceLine(target,target-<0,0,165>,[player],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
            if(floor.startSolid || floor.fraction<0.35 || floor.fraction>0.85 || floor.surfaceNormal.z<0.9) continue
            return { origin=origin, angles=angles }
        }
    }
    throw "No angled wall and clear return path found for the reflection check"
    unreachable
}

void function FDIonCore_Reflect(entity player,entity core)
{
    while(!player.IsOnGround()) WaitFrame()
    table lane=FDIonCore_ReflectionLane(player)
    player.SetOrigin(expect vector(lane.origin))
    player.SetVelocity(<0,0,0>)
    player.SnapEyeAngles(expect vector(lane.angles))
    delete core.s.fdrlLaserOwnsDodgeLock
    waitthread FDIonCore_Start(player,core)
    vector eye=player.EyePosition()
    vector incident=player.GetViewVector()
    TraceResults wall=TraceLine(eye,eye+incident*1200.0,[player],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_BLOCK_WEAPONS)
    FDNext_Check(!wall.startSolid && wall.fraction<1.0 && IsValid(wall.hitEnt) && wall.hitEnt.IsWorld(),
        "Live beam aim did not reach the test wall")
    vector bounce=Normalize(incident-2.0*DotProduct(incident,wall.surfaceNormal)*wall.surfaceNormal)
    vector start=wall.endPos+wall.surfaceNormal*2.0
    vector targetCenter=start+bounce*375.0
    entity target=CreateNPCTitan("titan_atlas",TEAM_IMC,targetCenter-<0,0,100>,<0,0,0>)
    SetSpawnOption_AISettings(target,"npc_titan_atlas_tracker")
    DispatchSpawn(target)
    target.EnableNPCFlag(NPC_IGNORE_ALL)
    target.SetNPCMoveSpeedScale(0.01)
    target.GetTitanSoul().SetShieldHealth(0)
    target.SetMaxHealth(20000)
    target.SetHealth(20000)
    vector centerOffset=target.GetWorldSpaceCenter()-target.GetOrigin()
    target.SetOrigin(targetCenter-centerOffset)
    FDNext_Check(DotProduct(incident,Normalize(targetCenter-eye))<0.985,"Bank-shot target is on the direct beam path")
    table hits={count=0,damage=0.0}
    AddEntityCallback_OnPostDamaged(target,void function(entity victim,var info) : (hits)
    {
        if(DamageInfo_GetDamageSourceIdentifier(info)!=eDamageSourceId.mp_titancore_laser_cannon) return
        hits.count++
        hits.damage=DamageInfo_GetDamage(info)
    })
    wait 0.45
    int baseDamage=core.GetWeaponSettingInt(eWeaponVar.damage_near_value_titanarmor)
    FDNext_Check(hits.count>=2 && hits.damage==baseDamage,"Expected repeated full reflected hits; hits="+hits.count+" last="+hits.damage)
    entity endpoint=FDIonCore_ReflectionEndpoint()
    FDNext_Check(IsValid(endpoint) && Distance(eye,wall.endPos)+Distance(start,endpoint.GetOrigin())<=6000.0,
        "Reflected segment is missing or exceeded the shared beam range")
    vector oldOrigin=target.GetOrigin()
    vector widerOrigin=FDIonCore_OutsideOldWidth(player,target,start,bounce,endpoint.GetOrigin(),core)
    int oldHitCount=expect int(hits.count)
    target.SetOrigin(widerOrigin)
    wait 0.28
    FDNext_Check(hits.count>oldHitCount && hits.damage==baseDamage,"Target outside the original beam width did not take full reflected damage")
    target.SetOrigin(oldOrigin)
    print("[FD-NEXT] PASS wider reflection hits a target outside the original beam width")
    ServerToClientStringCommand(player,"fd_ion_input reflection")
    wait 0.2
    vector aim=expect vector(lane.angles)
    player.SnapEyeAngles(< -80,aim.y,0>)
    wait 0.2
    FDNext_Check(IsTitanCoreFiring(player) && !IsValid(endpoint) && !IsValid(FDIonCore_ReflectionEndpoint()),
        "Reflected beam stayed visible after aiming away from the wall")
    int previousHits=expect int(hits.count)
    player.SnapEyeAngles(aim)
    wait 0.37
    endpoint=FDIonCore_ReflectionEndpoint()
    FDNext_Check(IsValid(endpoint) && hits.count>previousHits,"Reflection did not return when aiming back at the wall")
    ServerToClientStringCommand(player,"fd_ion_input hover")
    wait 0.25
    FDNext_Check(string(player.kv.gravity).tofloat()==0.0,"Could not hover before manually stopping Laser Core")
    FDNext_Check(IsTitanCoreFiring(player),"Laser Core expired before the manual stop check")
    ServerToClientStringCommand(player,"fd_ion_input core")
    wait 0.25
    FDNext_Check(!core.IsDischarging() && !FDRL_CoreControlsWeapons(player) && !IsValid(endpoint) &&
        string(player.kv.gravity).tofloat()>0.0,"Second Core press left the beam or hover active")
    int health=target.GetHealth()
    wait 0.2
    FDNext_Check(target.GetHealth()==health,"Reflected damage continued after the beam stopped")
    print("[FD-NEXT] PASS continuous wall reflection dealt "+hits.damage+" damage per hit, shared range, tracked aim changes, and stopped with the Core and hover")
    target.Destroy()
    player.s.fdIonReflectionPassed <- true
}

vector function FDIonCore_OutsideOldWidth(entity player,entity target,vector start,vector direction,vector endpoint,entity core)
{
    float radius=core.GetWeaponSettingFloat(eWeaponVar.sustained_laser_radius)
    float length=DotProduct(endpoint-start,direction)
    vector angles=VectorToAngles(direction)
    vector side=AnglesToRight(angles)
    vector mins=target.GetBoundingMins()
    vector maxs=target.GetBoundingMaxs()
    vector centerOffset=target.GetWorldSpaceCenter()-target.GetOrigin()
    vector oldOrigin=target.GetOrigin()
    for(float offset=24.0;offset<140.0;offset+=4.0)
    {
        foreach(float sign in [-1.0,1.0])
        {
            vector origin=oldOrigin+side*offset*sign
            bool oldHit=OBBIntersectsOBB(start,angles,<0,-radius,-radius>,<length,radius,radius>,origin,<0,0,0>,mins,maxs,0.0)
            float wide=2.0*radius
            bool newHit=OBBIntersectsOBB(start,angles,<0,-wide,-wide>,<length,wide,wide>,origin,<0,0,0>,mins,maxs,0.0)
            if(oldHit || !newHit) continue
            TraceResults cover=TraceLine(start,origin+centerOffset,[player,core,target],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_BLOCK_WEAPONS)
            if(!cover.startSolid && cover.fraction>=1.0) return origin
        }
    }
    throw "No wider hit position outside the original reflected beam"
    unreachable
}

entity function FDIonCore_ReflectionEndpoint(int number=1)
{
    foreach(entity helper in GetEntArrayByClass_Expensive("info_placement_helper"))
        if(helper.GetTargetName().find("fd_laser_reflection_end"+number)==0) return helper
    return null
}

bool function FDIonCore_TestWall(TraceResults trace)
{
    return !trace.startSolid && trace.fraction<1.0 && IsValid(trace.hitEnt) && trace.hitEnt.IsWorld() && fabs(trace.surfaceNormal.z)<0.7
}

table function FDIonCore_DoubleLane(entity player)
{
    array<vector> origins=[player.GetOrigin()]
    foreach(entity spawn in GetEntArrayByClass_Expensive("info_spawnpoint_titan"))
        origins.append(spawn.GetOrigin())
    vector eyeOffset=player.EyePosition()-player.GetOrigin()
    foreach(vector origin in origins)
    {
        vector eye=origin+eyeOffset
        for(int yaw=0;yaw<360;yaw+=5)
        {
            vector aim=<0,yaw,0>
            vector first=AnglesToForward(aim)
            TraceResults wall1=TraceLine(eye,eye+first*1800.0,[player],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_BLOCK_WEAPONS)
            if(!FDIonCore_TestWall(wall1) || Distance(eye,wall1.endPos)<200.0) continue
            vector second=Normalize(first-2.0*DotProduct(first,wall1.surfaceNormal)*wall1.surfaceNormal)
            vector start2=wall1.endPos+wall1.surfaceNormal*2.0
            TraceResults wall2=TraceLine(start2,start2+second*2600.0,[player],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_BLOCK_WEAPONS)
            if(!FDIonCore_TestWall(wall2) || Distance(start2,wall2.endPos)<250.0) continue
            vector third=Normalize(second-2.0*DotProduct(second,wall2.surfaceNormal)*wall2.surfaceNormal)
            vector start3=wall2.endPos+wall2.surfaceNormal*2.0
            vector target=start3+third*350.0
            TraceResults clear=TraceLine(start3,target,[player],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_BLOCK_WEAPONS)
            if(clear.startSolid || clear.fraction<1.0 || DotProduct(first,Normalize(target-eye))>0.95 ||
                DotProduct(second,Normalize(target-start2))>0.95) continue
            TraceResults floor=TraceLine(target,target-<0,0,180>,[player],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
            if(!floor.startSolid && floor.fraction>0.35 && floor.fraction<0.85) return {origin=origin,aim=aim}
        }
    }
    throw "No clear two-wall shot found"
    unreachable
}

void function FDIonCore_ReflectTwice(entity player,entity core)
{
    while(!player.IsOnGround()) WaitFrame()
    table lane=FDIonCore_DoubleLane(player)
    player.SetOrigin(expect vector(lane.origin))
    player.SetVelocity(<0,0,0>)
    player.SnapEyeAngles(expect vector(lane.aim))
    delete core.s.fdrlLaserOwnsDodgeLock
    waitthread FDIonCore_Start(player,core)
    vector eye=player.EyePosition()
    vector first=player.GetViewVector()
    TraceResults wall1=TraceLine(eye,eye+first*6000.0,[player],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_BLOCK_WEAPONS)
    FDNext_Check(FDIonCore_TestWall(wall1),"First wall missing from the two-bounce lane")
    vector second=Normalize(first-2.0*DotProduct(first,wall1.surfaceNormal)*wall1.surfaceNormal)
    vector start2=wall1.endPos+wall1.surfaceNormal*2.0
    TraceResults wall2=TraceLine(start2,start2+second*4000.0,[player],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_BLOCK_WEAPONS)
    FDNext_Check(FDIonCore_TestWall(wall2),"Second wall missing from the two-bounce lane")
    vector third=Normalize(second-2.0*DotProduct(second,wall2.surfaceNormal)*wall2.surfaceNormal)
    vector start3=wall2.endPos+wall2.surfaceNormal*2.0
    vector center=start3+third*350.0
    entity target=CreateNPCTitan("titan_atlas",TEAM_IMC,center-<0,0,100>,<0,0,0>)
    SetSpawnOption_AISettings(target,"npc_titan_atlas_tracker")
    DispatchSpawn(target)
    target.EnableNPCFlag(NPC_IGNORE_ALL)
    target.SetNPCMoveSpeedScale(0.01)
    target.GetTitanSoul().SetShieldHealth(0)
    target.SetMaxHealth(20000)
    target.SetHealth(20000)
    target.SetOrigin(center-(target.GetWorldSpaceCenter()-target.GetOrigin()))
    wait 0.45
    entity firstEndpoint=FDIonCore_ReflectionEndpoint(1)
    entity secondEndpoint=FDIonCore_ReflectionEndpoint(2)
    FDNext_Check(IsValid(firstEndpoint) && IsValid(secondEndpoint) && !IsValid(FDIonCore_ReflectionEndpoint(3)),
        "Expected two reflected beam segments")
    FDNext_Check(Distance(eye,wall1.endPos)+Distance(wall1.endPos,firstEndpoint.GetOrigin())+
        Distance(firstEndpoint.GetOrigin(),secondEndpoint.GetOrigin())<=6001.0,"Two bounces exceeded the shared range")
    FDNext_Check(20000-target.GetHealth()>=2*core.GetWeaponSettingInt(eWeaponVar.damage_near_value_titanarmor),
        "Second reflection did not deal repeated Core damage")
    ServerToClientStringCommand(player,"fd_ion_input double")
    wait 0.2
    ServerToClientStringCommand(player,"fd_ion_input core")
    wait 0.3
    FDNext_Check(!core.IsDischarging() && !IsValid(firstEndpoint) && !IsValid(secondEndpoint),"Second reflection did not stop with the Core")
    target.Destroy()
    player.s.fdIonDoubleReflectionPassed <- true
    print("[FD-NEXT] PASS two live reflections, full-damage hits after the second wall, shared range and cleanup")
}

void function FDIonCore_CancelWindup(entity player,entity core)
{
    SoulTitanCore_SetNextAvailableTime(player.GetTitanSoul(),1.0)
    ServerToClientStringCommand(player,"fd_ion_input core")
    wait 0.36
    FDNext_Check(FDRL_IonLaserCoreActive(player) && !core.IsDischarging(),"Laser Core did not enter windup")
    ServerToClientStringCommand(player,"fd_ion_input core")
    wait 1.2
    FDNext_Check(!core.IsDischarging() && !FDRL_CoreControlsWeapons(player),"Second Core press did not cancel windup")
    player.s.fdIonWindupCancelled <- true
    print("[FD-NEXT] PASS Core button cancels Laser Core windup")
}

void function FDIonCore_Start(entity player,entity core)
{
    SoulTitanCore_SetNextAvailableTime(player.GetTitanSoul(),1.0)
    ServerToClientStringCommand(player,"fd_ion_input core")
    float deadline=Time()+5.0
    while(Time()<deadline && !("fdrlLaserOwnsDodgeLock" in core.s)) wait 0.01
    FDNext_Check("fdrlLaserOwnsDodgeLock" in core.s && IsTitanCoreFiring(player),"Native Laser Core input did not reach sustained firing")
}

void function FDIonCore_Dash(entity player)
{
    player.s.fdIonDashPassed <- false
    float before=player.GetDodgePower()
    ServerToClientStringCommand(player,"fd_ion_input dash")
    float deadline=Time()+0.35
    float fastest=0.0
    while(Time()<deadline)
    {
        vector velocity=player.GetVelocity()
        fastest=max(fastest,Length(<velocity.x,velocity.y,0>))
        if(player.GetDodgePower()<before-10.0) player.s.fdIonDashPassed=true
        WaitFrame()
    }
    ServerToClientStringCommand(player,"fd_ion_input stop")
    print("[FD-NEXT] Ion dash charge="+before+" -> "+player.GetDodgePower()+" horizontal peak="+fastest)
    FDNext_Check(player.s.fdIonDashPassed && fastest>250.0,"Native dash input did not spend charge or preserve burst speed")
}
#endif
