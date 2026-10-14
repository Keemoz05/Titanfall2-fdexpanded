// Diagnostic functions appended only to isolated test files.
#if CLIENT
void function FDProbe_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_probe_input",FDProbe_Input)
}
void function FDProbe_Input(array<string> args)
{
    entity player=GetLocalClientPlayer()
    if(!IsValid(player) || args.len()!=1) return
    if(args[0]=="walk") { player.ClientCommand("-speed -3"); player.ClientCommand("+forward -3") }
    if(args[0]=="sprint") { RunUIScript("CloseAllMenus"); player.ClientCommand("+forward -3"); player.ClientCommand("+speed -3") }
    if(args[0]=="dash") { player.ClientCommand("+ability 3 -3"); thread FDProbe_ReleaseJump(player) }
    if(args[0]=="stop") { player.ClientCommand("-forward -3"); player.ClientCommand("-speed -3"); player.ClientCommand("-ability 3 -3") }
}
void function FDProbe_ReleaseJump(entity player) { wait 0.1; if(IsValid(player)) player.ClientCommand("-ability 3 -3") }
#endif

#if SERVER
float function FDProbe_Speed(entity player,float seconds)
{
    float result=0.0
    int samples=0
    float deadline=Time()+seconds
    float settled=deadline-min(seconds,0.4)
    vector segmentStart=player.GetOrigin()
    float nextClear=0.0
    while(Time()<deadline)
    {
        if(Time()>=nextClear)
        {
            foreach(entity npc in GetNPCArray()) if(IsValid(npc)) npc.NotSolid()
            nextClear=Time()+0.2
        }
        // Keep long/high-speed samples inside the traced flat segment.
        // Position resets retain velocity; native movement still determines speed.
        if(Distance(player.GetOrigin(),segmentStart)>900.0) player.SetOrigin(segmentStart)
        vector velocity=player.GetVelocity()
        // Native dash momentum exceeds sprint speed briefly; measure the settled tail.
        if(Time()>=settled) { result+=sqrt(velocity.x*velocity.x+velocity.y*velocity.y); samples++ }
        WaitFrame()
    }
    return samples?result/samples:0.0
}
void function FDProbe_Movement(entity player)
{
    local run=FDRL_Run(player)
    entity soul=player.GetTitanSoul()
    run.shared.augments=[]
    run.shared.ranks.sprint=0
    FDRL_Apply(player)
    vector start=player.GetOrigin()
    vector angles=<0,0,0>
    bool found=false
    foreach(entity spawn in GetEntArrayByClass_Expensive("info_spawnpoint_titan"))
    {
        foreach(float yaw in [0.0,45.0,90.0,135.0,180.0,225.0,270.0,315.0])
        {
            vector candidate=spawn.GetOrigin()
            TraceResults floor=TraceLine(candidate+<0,0,256>,candidate-<0,0,512>,player,TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
            if(floor.fraction==1.0) continue
            vector origin=floor.endPos+<0,0,8>
            vector end=origin+AnglesToForward(<0,yaw,0>)*1300.0
            TraceResults clear=TraceHull(origin+<0,0,32>,end+<0,0,32>,< -80,-80,0>,<80,80,300>,player,TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
            TraceResults ground=TraceLine(end+<0,0,150>,end-<0,0,180>,player,TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
            if(clear.fraction==1.0 && ground.fraction<1.0 && fabs(ground.endPos.z-origin.z)<80.0)
            { start=origin; angles=<0,yaw,0>; found=true; break }
        }
        if(found) break
    }
    FDRL_Check(found,"Native movement probe has a clear flat Titan corridor")
    player.SetOrigin(start)
    player.SnapEyeAngles(angles)
    player.SetVelocity(<0,0,0>)
    ServerToClientStringCommand(player,"fd_probe_input sprint")
    float baseline=FDProbe_Speed(player,1.8)
    ServerToClientStringCommand(player,"fd_probe_input stop")
    wait 0.3
    print("[FD-PROBE] baseline sprint="+baseline+" field="+player.GetPlayerSettingsField("sprintspeed")+" grounded="+player.IsOnGround())
    run.shared.augments=["slipstream"]
    FDRL_Apply(player)
    player.SetOrigin(start)
    player.SetVelocity(<0,0,0>)
    ServerToClientStringCommand(player,"fd_probe_input sprint")
    wait 0.8
    ServerToClientStringCommand(player,"fd_probe_input dash")
    wait 0.5
    FDRL_Check("fdrlSlipstreamUntil" in soul.s && soul.s.fdrlSlipstreamUntil>Time(),"Actual native dash triggers Slipstream callback")
    // Restart the measured segment after native dash momentum has finished.
    player.SetOrigin(start)
    float boosted=FDProbe_Speed(player,1.8)
    float expiry=expect float(soul.s.fdrlSlipstreamUntil)
    print("[FD-PROBE] boost sprint="+boosted+" ratio="+(boosted/baseline)+" effect="+StatusEffect_Get(soul,eStatusEffect.speed_boost)+" mods="+EncodeJSON({items=player.GetPlayerSettingsMods()}))
    player.SetOrigin(start)
    ServerToClientStringCommand(player,"fd_probe_input dash")
    wait 0.5
    FDRL_Check(soul.s.fdrlSlipstreamUntil>expiry+1.0,"Another actual dash refreshes Slipstream duration")
    player.SetOrigin(start)
    float refreshed=FDProbe_Speed(player,1.8)
    print("[FD-PROBE] refreshed sprint="+refreshed)
    FDRL_Check(fabs(refreshed/boosted-1.0)<0.04,"Actual refreshed boost does not stack")
    expiry=expect float(soul.s.fdrlSlipstreamUntil)
    ServerToClientStringCommand(player,"fd_probe_input stop")
    while(Time()<expiry+0.65) WaitFrame()
    FDRL_Check(!player.GetPlayerSettingsMods().contains("fdrl_slipstream"),"Natural expiry removes Slipstream modifier")
    FDRL_Check(!player.GetPlayerModsForPos(PLAYERPOSE_STANDING).contains("fdrl_slipstream"),"Natural expiry removes the active sprint pose modifier")
    FDRL_Check(baseline>300.0 && fabs(boosted/baseline-GetConVarFloat("fd_probe_sprint_factor"))<0.04,"Slipstream produces the requested actual sprint multiplier")
    // Paid sprint ranks use additive pose bits, retaining the exact 10% per rank.
    foreach(int rank in [1,2,3,4,5])
    {
        run.shared.ranks.sprint=rank
        FDRL_Apply(player)
        player.SetOrigin(start)
        player.SetVelocity(<0,0,0>)
        ServerToClientStringCommand(player,"fd_probe_input sprint")
        float paid=FDProbe_Speed(player,3.5)
        ServerToClientStringCommand(player,"fd_probe_input stop")
        wait 0.3
        print("[FD-PROBE] paid rank="+rank+" sprint="+paid)
        FDRL_Check(fabs(paid/(400.0*(1.0+0.1*rank))-1.0)<0.04,"Paid sprint rank matches its native movement")
    }
    player.SetOrigin(start)
    player.SetVelocity(<0,0,0>)
    ServerToClientStringCommand(player,"fd_probe_input sprint")
    wait 0.8
    ServerToClientStringCommand(player,"fd_probe_input dash")
    wait 0.5
    player.SetOrigin(start)
    float combined=FDProbe_Speed(player,1.5)
    print("[FD-PROBE] paid rank5 plus Slipstream sprint="+combined)
    FDRL_Check(fabs(combined/(600.0*GetConVarFloat("fd_probe_sprint_factor"))-1.0)<0.04,"Slipstream multiplies the paid sprint bonus")
    ServerToClientStringCommand(player,"fd_probe_input dash")
    wait 0.5
    ServerToClientStringCommand(player,"fd_probe_input stop")
    player.SetOrigin(start)
    player.SetVelocity(<0,0,0>)
    ServerToClientStringCommand(player,"fd_probe_input walk")
    float walking=FDProbe_Speed(player,0.9)
    FDRL_Check(soul.s.fdrlSlipstreamUntil>Time(),"Walking check occurs while Slipstream duration remains active")
    FDRL_Check(fabs(walking/270.0-1.0)<0.04 && StatusEffect_Get(soul,eStatusEffect.speed_boost)==0.0,"Slipstream leaves walking speed unchanged and stops its effect")
    int other=StatusEffect_AddEndless(soul,eStatusEffect.speed_boost,0.1)
    float otherAmount=StatusEffect_Get(soul,eStatusEffect.speed_boost)
    ServerToClientStringCommand(player,"fd_probe_input sprint")
    wait 0.2
    FDRL_Check(StatusEffect_Get(soul,eStatusEffect.speed_boost)>0.1,"Sprinting resumes the remaining boost")
    ServerToClientStringCommand(player,"fd_probe_input stop")
    wait 0.2
    FDRL_Check(fabs(StatusEffect_Get(soul,eStatusEffect.speed_boost)-otherAmount)<0.001,"Stopping Slipstream preserves an unrelated native speed effect")
    StatusEffect_Stop(soul,other)
    print("[FD-PROBE] walking="+walking+" own-effect cleanup preserves other buffs")
    print("[FD-PROBE] PASS movement native dash, sprint boost, refresh without stacking and expiry")
}
#endif

#if UI
void function FDProbe_LogMenu(string phase)
{
    entity player=GetUIPlayer()
    PilotLoadoutDef cached=GetCachedPilotLoadout(0)
    print("[FD-PROBE] "+phase+" connected="+IsFullyConnected()+" cached name="+cached.name+" primary="+cached.primary+" suit="+cached.suit+" persistent name="+(IsValid(player)?string(player.GetPersistentVar("pilotLoadouts[0].name")):"no-player")+" persistent primary="+(IsValid(player)?string(player.GetPersistentVar("pilotLoadouts[0].primary")):"no-player"))
}
void function FDProbe_MenuLifecycle()
{
    FDProbe_LogMenu("first-connected-before-refresh")
    UpdateAllCachedPilotLoadouts()
    FDProbe_LogMenu("first-connected-after-refresh")
    if(GetConVarBool("fd_probe_pilot_fix") && GetCachedPilotLoadout(0).name != "MyLadout") throw "[FD-PROBE] FAIL early native refresh erased saved Pilot cache"
    if(GetConVarBool("fd_probe_pilot_fix")) AdvanceMenu(GetMenu("EditPilotLoadoutsMenu"))
    wait 35.0
    FDProbe_LogMenu("first-run-after-profile-import")
    if(GetConVarBool("fd_probe_pilot_fix")) FDProbe_CheckPilotMenu()
    UpdateAllCachedPilotLoadouts()
    FDProbe_LogMenu("first-run-after-late-refresh")
    while(GetConVarInt("fd_probe_stage")!=5) WaitFrame()
    CloseAllMenus()
    ClientCommand("disconnect")
    while(IsFullyConnected()) WaitFrame()
    wait 2.0
    FDProbe_LogMenu("frontend-after-disconnect")
    UpdateAllCachedPilotLoadouts()
    FDProbe_LogMenu("frontend-after-refresh")
    FDSolo_Open(null)
    FDSolo_Start()
    while(!IsFullyConnected()) WaitFrame()
    wait 35.0
    FDProbe_LogMenu("second-run-after-profile-import")
    if(GetConVarBool("fd_probe_pilot_fix")) FDProbe_CheckPilotMenu()
    UpdateAllCachedPilotLoadouts()
    FDProbe_LogMenu("second-run-after-refresh")
    if(GetConVarBool("fd_probe_pilot_fix"))
    {
        SetCachedLoadoutValue(GetUIPlayer(),"pilot",0,"name","CacheEditProbe")
        wait 1.0
        UpdateAllCachedPilotLoadouts()
        if(GetCachedPilotLoadout(0).name!="CacheEditProbe") throw "[FD-PROBE] FAIL connected edit overwritten by saved profile"
        SetCachedLoadoutValue(GetUIPlayer(),"pilot",0,"name","MyLadout")
        wait 1.0
        UpdateAllCachedPilotLoadouts()
        if(GetCachedPilotLoadout(0).name!="MyLadout") throw "[FD-PROBE] FAIL connected edit restoration"
        print("[FD-PROBE] PASS connected native edits survive cache refresh")
    }
    print("[FD-PROBE] PASS menu lifecycle trace completed")
    for(int i=0;i<80;i++) print("[FD-PROBE] flush "+i)
}

void function FDProbe_CheckPilotMenu()
{
    PilotLoadoutDef cached=GetCachedPilotLoadout(0)
    if(cached.name!="MyLadout" || cached.primary!="mp_weapon_smr" || cached.secondary!="mp_weapon_mgl" || cached.weapon3!="mp_weapon_autopistol") throw "[FD-PROBE] FAIL automatic Pilot menu restoration"
    float deadline=Time()+15.0
    while(!FDRL_PilotMenuReady(GetUIPlayer()) && Time()<deadline) WaitFrame()
    if(!FDRL_PilotMenuReady(GetUIPlayer())) throw "[FD-PROBE] FAIL Pilot cache never handed back at "+FDRL_PilotMenuPendingField()
    for(int index=0;index<NUM_PERSISTENT_PILOT_LOADOUTS;index++)
    {
        PilotLoadoutDef native
        PopulatePilotLoadoutFromPersistentData(GetUIPlayer(),native,index)
        string prefix="pilotLoadouts["+index+"]."
        foreach(string path in FDRL_ProfilePaths())
            if(path.find(prefix)==0)
            {
                string property=path.slice(prefix.len())
                if(GetPilotLoadoutValue(GetCachedPilotLoadout(index),property)!=GetPilotLoadoutValue(native,property)) throw "[FD-PROBE] FAIL cached field mismatch "+path
            }
    }
    AdvanceMenu(GetMenu("EditPilotLoadoutsMenu"))
    FDRL_RepaintPilotMenu()
    print("[FD-PROBE] PASS automatic native Pilot cache and menu restoration across all slots")
}
#endif
