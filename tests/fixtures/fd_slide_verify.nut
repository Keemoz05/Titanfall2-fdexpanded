untyped
globalize_all_functions

void function FDCommand_Check(var ok,string message)
{
    if(!ok) throw message
    print("[FD-COMMAND] PASS "+message)
}
#if UI
bool fdSlideStarted=false
void function FDCommand_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDSlide_Start() })
}
void function FDSlide_Start()
{
    if(fdSlideStarted) return
    fdSlideStarted=true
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
        SetConVarInt("fd_solo_port",GetConVarInt("fd_command_port"))
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist","fd_easy")
        ClientCommand("fd_test_run")
        print("[FD-COMMAND] PASS UI slide launch")
    }
    catch(ex) { print("[FD-COMMAND] FAIL UI "+ex); ClientCommand("quit") }
}
#endif

#if CLIENT
void function FDCommand_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_slide_input",void function(array<string> args)
    {
        entity player=GetLocalClientPlayer()
        if(!IsValid(player)) return
        RunUIScript("CloseAllDialogs")
        RunUIScript("CloseAllInGameMenus")
        if(args.len()==3 && args[0]=="aim") { player.ClientCommand("setang 0 "+args[1]+" 0"); return }
        if(args.len()!=1) return
        if(args[0]=="sprint") { player.ClientCommand("+forward -11"); player.ClientCommand("+speed -11") }
        if(args[0]=="duck") player.ClientCommand("+duck -11")
        if(args[0]=="coast") { player.ClientCommand("-forward -11"); player.ClientCommand("-speed -11") }
        if(args[0]=="stop") { player.ClientCommand("-forward -11"); player.ClientCommand("-speed -11"); player.ClientCommand("-duck -11") }
    })
    print("[FD-COMMAND] PASS CLIENT slide input compile")
}
#endif
#if SERVER
void function FDCommand_ServerInit()
{
    if(GAMETYPE!="fd") return
    AddCallback_EntitiesDidLoad(void function() { thread FDSlide_Run() })
}
float function FDSlide_Speed(entity player)
{
    vector v=player.GetVelocity()
    return Length(<v.x,v.y,0>)
}
table function FDSlide_Lane(entity player)
{
    foreach(entity point in GetEntArrayByClass_Expensive("info_spawnpoint_titan"))
    {
        vector ornull nav=NavMesh_ClampPointForHullWithExtents(point.GetOrigin(),HULL_HUMAN,<320,320,256>)
        if(nav==null) continue
        TraceResults ground=TraceLine(expect vector(nav)+<0,0,64>,expect vector(nav)-<0,0,128>,[player],TRACE_MASK_SOLID,TRACE_COLLISION_GROUP_NONE)
        if(ground.fraction>=1.0 || ground.startSolid) continue
        vector start=ground.endPos
        for(int yaw=0;yaw<360;yaw+=15)
        {
            vector direction=AnglesToForward(<0,float(yaw),0>)
            TraceResults clear=TraceLine(start+<0,0,32>,start+direction*1400.0+<0,0,32>,[player],TRACE_MASK_SOLID,TRACE_COLLISION_GROUP_NONE)
            if(clear.startSolid || clear.fraction<0.999) continue
            bool flat=true
            for(int distance=64;distance<=1400;distance+=64)
            {
                vector probe=start+direction*float(distance)
                TraceResults floor=TraceLine(probe+<0,0,64>,probe-<0,0,64>,[player],TRACE_MASK_SOLID,TRACE_COLLISION_GROUP_NONE)
                if(floor.startSolid || floor.fraction>=1.0 || fabs(floor.endPos.z-start.z)>2.0 || floor.surfaceNormal.z<0.999)
                { flat=false; break }
            }
            if(flat) return {origin=start+<0,0,2>,yaw=yaw,direction=direction}
        }
    }
    throw "No flat clear slide lane found"
    unreachable
}
void function FDSlide_Attempt(entity player,table lane,bool boosted)
{
    ServerToClientStringCommand(player,"fd_slide_input stop")
    wait 0.2
    player.SetOrigin(expect vector(lane.origin))
    player.SetVelocity(<0,0,0>)
    player.SnapEyeAngles(<0,float(lane.yaw),0>)
    ServerToClientStringCommand(player,"fd_slide_input aim "+lane.yaw+" 0")
    wait 0.3
    ServerToClientStringCommand(player,"fd_slide_input sprint")
    wait 1.5
    FDCommand_Check(player.IsOnGround() && FDSlide_Speed(player)>250.0,"native sprint reaches slide entry speed")
    if(boosted) player.SetVelocity(expect vector(lane.direction)*900.0)
    float before=FDSlide_Speed(player)
    vector origin=player.GetOrigin()
    ServerToClientStringCommand(player,"fd_slide_input duck")
    float deadline=Time()+1.0
    while(!player.IsInputCommandHeld(IN_DUCK) && Time()<deadline) WaitFrame()
    FDCommand_Check(player.IsInputCommandHeld(IN_DUCK),"native crouch input reaches server")
    wait 0.1
    float entered=FDSlide_Speed(player)
    FDCommand_Check(entered>=before*0.95,"crouch preserves entry speed; before="+before+" after="+entered)
    ServerToClientStringCommand(player,"fd_slide_input coast")
    float started=Time()
    float lowest=entered
    while(Time()<started+0.8)
    {
        lowest=min(lowest,FDSlide_Speed(player))
        FDCommand_Check(player.IsOnGround(),"slide sample stays on flat ground")
        wait 0.1
    }
    print("[FD-COMMAND] SLIDE boosted="+boosted+" before="+before+" entered="+entered+" minimum="+lowest+" final="+FDSlide_Speed(player)+" distance="+Distance(origin,player.GetOrigin()))
    FDCommand_Check(lowest>=entered*0.98,"slide coasts without speed loss; boosted="+boosted)
    FDCommand_Check(Distance(origin,player.GetOrigin())>200.0,"crouch continues moving through the slide")
    ServerToClientStringCommand(player,"fd_slide_input stop")
    wait 0.3
}
void function FDSlide_Run()
{
    entity player=null
    try
    {
        float deadline=Time()+100.0
        while((GetGameState()!=eGameState.Playing || !GetPlayerArrayOfTeam(TEAM_MILITIA).len()) && Time()<deadline) wait 0.1
        player=GetPlayerArrayOfTeam(TEAM_MILITIA)[0]
        while((!IsAlive(player) || FDRL_Run(player)==null || FDRL_Run(player).prepared!=4) && Time()<deadline) wait 0.1
        FDCommand_Check(!player.IsTitan(),"slide fixture uses a living Pilot")
        SetConVarBool("sv_cheats",true)
        player.SetInvulnerable()
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        var run=FDRL_Run(player)
        run.claimed=run.prepared; run.reward.active=false
        FDRL_PushUI(player,"chosen")
        ServerToClientStringCommand(player,"fd_slide_input stop")
        wait 2.0
        table lane=FDSlide_Lane(player)
        print("[FD-COMMAND] slide lane="+lane.origin+" yaw="+lane.yaw)
        waitthread FDSlide_Attempt(player,lane,false)
        waitthread FDSlide_Attempt(player,lane,true)
        print("[FD-COMMAND] PASS SERVER finished")
    }
    catch(ex) { print("[FD-COMMAND] FAIL SERVER "+ex) }
    if(IsValid(player)) ServerToClientStringCommand(player,"fd_slide_input stop")
    wait 0.5
    ServerCommand("quit")
}
#endif
