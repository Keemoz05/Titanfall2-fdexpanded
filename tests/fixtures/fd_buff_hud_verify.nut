// Appended to the buff script only in isolated test copies.
#if SERVER
void function FDRL_BuffTestCheck(var condition,string message)
{ if(!condition) throw "[FDRL-BUFF-TEST] FAIL "+message }
void function FDRL_BuffTestAck(entity player,int stage)
{
    ServerToClientStringCommand(player,"fd_buff_test "+stage)
    float deadline=Time()+5.0
    while(GetConVarInt("fd_buff_stage")!=stage && Time()<deadline) WaitFrame()
    FDRL_BuffTestCheck(GetConVarInt("fd_buff_stage")==stage,"Buff client stage "+stage)
}

void function FDRL_BuffTestPilot(entity player)
{
    StimPlayer(player,4.0)
    EnableCloak(player,4.0)
    PhaseShift(player,0.0,2.0)
    wait 0.4
    array ids
    foreach(var row in FDRL_ActiveBuffs(player)) ids.append(row.id)
    FDRL_BuffTestCheck(ids.contains("stim") && ids.contains("cloak") && ids.contains("phase"),"Native Pilot effect timers collected")
    FDRL_BuffTestAck(player,1)
    wait 4.0
}

void function FDRL_BuffTestTitan(entity player)
{
    var run=FDRL_Run(player)
    run.shared.augments=["slipstream","shield_gate","emergency_thrusters","core_guard","overdrive","extended_operation"]
    FDRL_Apply(player)
    entity soul=player.GetTitanSoul()
    soul.s.fdrlGateArmed <- true
    FDRL_BuffTestCheck(FDRL_GateBreak(soul.s,50,0,Time()),"Shield break timer activated")
    FDRL_Dodged(player)
    FDRL_ThrustersDoomed(player,null)
    // The native core owns these same fields during firing; exercise its cancellation path.
    soul.s.fdrlCoreActive <- true
    soul.s.fdrlCoreStarted <- true
    soul.s.fdrlCoreNaturalEnd <- Time()+8.0
    soul.s.fdrlCoreGuardUntil <- Time()+8.0
    wait 0.4
    FDRL_BuffTestAck(player,2)
    float previous=expect float(soul.s.fdrlSlipstreamUntil)
    wait 0.4
    FDRL_Dodged(player)
    FDRL_BuffTestCheck(soul.s.fdrlSlipstreamUntil>previous+0.3,"Slipstream timer refreshed")
    wait 0.2
    FDRL_BuffTestAck(player,3)
    soul.s.fdrlCoreActive=false
    soul.s.fdrlCoreGuardUntil=0.0
    wait 3.5
    FDRL_BuffTestCheck(FDRL_ActiveBuffs(player).len()==0,"Expiry and core cancellation clear every active buff")
    FDRL_BuffTestAck(player,4)
    run.shared.augments.append("ion_flight")
    run.shared.augments.append("legion_wall")
    FDRL_Apply(player)
    FDPowers_WallCommand(player,[])
    FDPowers_FlightCommand(player,[])
    wait 0.4
    array borrowed
    foreach(var row in FDRL_ActiveBuffs(player)) borrowed.append(row.id)
    FDRL_BuffTestCheck(borrowed.contains("ion_flight") && borrowed.contains("legion_wall"),"Real borrowed Flight and Wall timers collected")
    FDRL_BuffTestAck(player,6)
    FDPowers_FlightCommand(player,[])
    wait 6.0
    FDRL_BuffTestCheck(FDRL_ActiveBuffs(player).len()==0,"Flight cancellation and wall expiry remove HUD state")
    FDRL_Dodged(player)
    wait 0.2
    player.Die(svGlobal.worldspawn,svGlobal.worldspawn,{scriptType=DF_SKIP_DAMAGE_PROT|DF_GIB,damageSourceId=eDamageSourceId.damagedef_suicide})
    wait 0.2
    FDRL_BuffTestAck(player,5)
    print("[FDRL-BUFF-TEST] PASS native Pilot timers, Titan triggers, refresh, expiry, core/Flight cancellation, real Wall and death cleanup")
}
#endif

#if CLIENT
void function FDRL_BuffTestClientInit() { AddServerToClientStringCommandCallback("fd_buff_test",FDRL_BuffTestCommand) }
void function FDRL_BuffTestCommand(array<string> args) { thread FDRL_BuffTestClient(args[0].tointeger()) }
void function FDRL_BuffTestClient(int stage)
{
    wait 0.15
    if(!fdrlBuffHUD.ready) throw "[FDRL-BUFF-TEST] FAIL native HUD widgets not created"
    if(stage==1)
    {
        foreach(string id in ["stim","cloak","phase"])
            if(!(id in fdrlBuffHUD.buffs)) throw "[FDRL-BUFF-TEST] FAIL Pilot HUD packet "+id
    }
    if(stage==2 || stage==3)
    {
        foreach(string id in ["slipstream","shield_gate","emergency_thrusters","core_guard","overdrive","extended_operation"])
            if(!(id in fdrlBuffHUD.buffs)) throw "[FDRL-BUFF-TEST] FAIL Titan HUD packet "+id
        if(!Hud_IsVisible(fdrlBuffHUD.labels[0]) || Hud_GetWidth(fdrlBuffHUD.bars[0])<=0) throw "[FDRL-BUFF-TEST] FAIL active native HUD not visible"
        if(stage==2)
        {
            print("[FDRL-BUFF-TEST] layout screen="+GetScreenSize()[0]+"x"+GetScreenSize()[1]+" label="+Hud_GetPos(fdrlBuffHUD.labels[0])[0]+","+Hud_GetPos(fdrlBuffHUD.labels[0])[1])
            GetLocalClientPlayer().ClientCommand("jpeg fd_buff_hud_"+GetConVarString("fd_buff_label"))
        }
        if(stage==3 && fdrlBuffHUD.buffs.slipstream.ends-Time()<2.2) throw "[FDRL-BUFF-TEST] FAIL refresh did not reach HUD"
    }
    if(stage==4 || stage==5)
        foreach(var label in fdrlBuffHUD.labels)
            if(Hud_IsVisible(label)) throw "[FDRL-BUFF-TEST] FAIL stale buff HUD after expiry/death"
    if(stage==6)
    {
        if(!("ion_flight" in fdrlBuffHUD.buffs) || !("legion_wall" in fdrlBuffHUD.buffs)) throw "[FDRL-BUFF-TEST] FAIL borrowed powers missing from HUD"
        clGlobal.showingScoreboard=true
        wait 0.15
        foreach(var label in fdrlBuffHUD.labels) if(Hud_IsVisible(label)) throw "[FDRL-BUFF-TEST] FAIL buffs overlap scoreboard"
        clGlobal.showingScoreboard=false
        wait 0.15
        if(!Hud_IsVisible(fdrlBuffHUD.labels[0])) throw "[FDRL-BUFF-TEST] FAIL HUD did not return after scoreboard"
    }
    SetConVarInt("fd_buff_stage",stage)
}
#endif
