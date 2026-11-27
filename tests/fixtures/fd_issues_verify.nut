untyped
globalize_all_functions

void function FDCommand_Check(var ok,string message)
{
    if(!ok) throw message
    print("[FD-COMMAND] PASS "+message)
}
#if UI
bool fdIssuesStarted=false
void function FDCommand_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDIssues_Start() })
}
void function FDIssues_Start()
{
    if(fdIssuesStarted) return
    fdIssuesStarted=true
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
        print("[FD-COMMAND] PASS UI issues launch")
    }
    catch(ex) { print("[FD-COMMAND] FAIL UI "+ex); ClientCommand("quit") }
}
#endif

// These helpers are called only by instrumentation in the disposable profile.
void function FDIssues_PresentationEvent(entity weapon)
{
    #if CLIENT
    weapon.GetWeaponOwner().ClientCommand("fd_issues_event "+weapon.GetWeaponClassName())
    #endif
}
#if CLIENT
void function FDIssues_ShieldEvent(entity weapon,int effect)
{
    if(!EffectDoesExist(effect)) throw "Borrowed first-person shield particle missing"
    weapon.GetWeaponOwner().ClientCommand("fd_issues_event "+weapon.GetWeaponClassName())
}
void function FDCommand_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_issues_probe",void function(array<string> args)
    {
        entity player=GetLocalClientPlayer()
        if(!IsValid(player)) return
        if(args.len()==4 && args[0]=="aim")
        {
            player.ClientCommand("setang "+args[1]+" "+args[2]+" "+args[3])
            return
        }
        if(args.len()!=1) return
        RunUIScript("CloseAllDialogs")
        RunUIScript("CloseAllInGameMenus")
        if(args[0]=="close") { RunUIScript("CloseAllDialogs"); RunUIScript("CloseAllInGameMenus"); return }
        if(args[0]=="missiles")
        {
            // Expedition painting keeps the primary weapon in hand; the
            // screenshot records the scripted lock markers for review.
            entity weapon=player.GetActiveWeapon()
            player.ClientCommand("jpeg fd_command_"+GetConVarString("fd_command_label")+"-missile-probe")
            FDCommand_Check(IsValid(weapon) && weapon.GetWeaponClassName()!="mp_titanweapon_fdrl_multi_missiles" && !weapon.IsWeaponOffhand(),"CLIENT primary weapon stays in hand while painting")
            print("[FD-COMMAND] missile probe active="+weapon.GetWeaponClassName()+" eye="+player.EyePosition()+" aim="+player.EyeAngles())
            player.ClientCommand("fd_issues_event missiles")
        }
        player.ClientCommand("jpeg fd_command_"+GetConVarString("fd_command_label")+"-"+args[0])
    })
    print("[FD-COMMAND] PASS CLIENT issues compile")
}
#endif
#if SERVER
table fdIssuesEvents={}
void function FDCommand_ServerInit()
{
    if(GAMETYPE!="fd") return
    AddClientCommandCallback("fd_issues_event",bool function(entity player,array<string> args)
    {
        if(args.len()==1) fdIssuesEvents[args[0]] <- true
        return true
    })
    AddCallback_EntitiesDidLoad(void function() { thread FDIssues_Run() })
}
void function FDIssues_WaitEvent(string name)
{
    float deadline=Time()+3.0
    while(!(name in fdIssuesEvents) && Time()<deadline) WaitFrame()
    FDCommand_Check(name in fdIssuesEvents,"CLIENT predicted native effect: "+name)
}
table function FDIssues_Lane()
{
    foreach(entity point in GetEntArrayByClass_Expensive("info_spawnpoint_titan"))
    {
        vector ornull start=NavMesh_ClampPointForHullWithExtents(point.GetOrigin(),HULL_TITAN,<320,320,512>)
        if(start==null) continue
        vector origin=expect vector(start)
        for(int heading=0;heading<360;heading+=15)
        {
            vector direction=AnglesToForward(<0,float(heading),0>)
            vector ornull finish=NavMesh_ClampPointForHullWithExtents(origin+direction*1000.0,HULL_TITAN,<128,128,256>)
            if(finish==null || fabs(expect vector(finish).z-origin.z)>20.0) continue
            vector target=expect vector(finish)
            vector ornull side=NavMesh_ClampPointForHullWithExtents(target+AnglesToRight(<0,float(heading),0>)*250.0,HULL_TITAN,<64,64,128>)
            if(side==null || fabs(expect vector(side).z-target.z)>20.0) continue
            bool clear=true
            foreach(vector offset in [<0,0,32>,<0,0,180>,<0,0,350>])
            {
                TraceResults ray=TraceLine(origin+offset,target+offset,[],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
                TraceResults splash=TraceLine(target+offset,expect vector(side)+offset,[],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
                if(ray.startSolid || ray.fraction<0.999 || splash.startSolid || splash.fraction<0.999) { clear=false; break }
            }
            if(clear) return {origin=origin,target=target,side=expect vector(side)}
        }
    }
    throw "No flat clear nuclear test lane"
    unreachable
}
void function FDIssues_Hold(entity target,vector origin)
{
    target.EndSignal("OnDestroy")
    while(true) { target.SetOrigin(origin); target.SetVelocity(<0,0,0>); WaitFrame() }
}
void function FDIssues_Run()
{
    try
    {
        float deadline=Time()+100.0
        while((GetGameState()!=eGameState.Playing || !GetPlayerArrayOfTeam(TEAM_MILITIA).len()) && Time()<deadline) wait 0.1
        entity player=GetPlayerArrayOfTeam(TEAM_MILITIA)[0]
        while((!IsAlive(player) || FDRL_Run(player)==null || FDRL_Run(player).prepared!=4) && Time()<deadline) wait 0.1
        var run=FDRL_Run(player)
        run.claimed=run.prepared; run.reward.active=false
        FDRL_PushUI(player,"chosen")
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        ServerToClientStringCommand(player,"fd_issues_probe close")
        table state=FDRL_InfantryNewState("issues",4)
        FDRL_InfantryApplyUpgrade(state); FDRL_InfantryApplyUpgrade(state)
        for(int i=0;i<20;i++) FDRL_InfantryArrived(state,i)
        FDRL_InfantryLost(state,19)
        FDCommand_Check(FDRL_InfantryReinforce(state) && state.reinforce==30.0 && FDRL_InfantryReserve(state,4,true).len()==0,"one casualty starts delayed same-wave resupply")
        for(int i=4;i<19;i++) FDRL_InfantryLost(state,i)
        FDCommand_Check(!FDRL_InfantryReinforce(state) && state.reinforce==30.0,"more casualties keep the same resupply countdown")
        state.reinforce=0.0
        FDCommand_Check(FDRL_InfantryReserve(state,4,true).len()==10,"casualty manifest fits one ten-soldier batch")
        FDCommand_Check(FDRL_InfantryStateValid(DecodeJSON(EncodeJSON(state),true)),"pending same-wave replacements survive save round trip")
        entity old=player.GetPetTitan()
        if(IsValid(old)) old.Destroy()
        vector spawn=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist("northstar"),spawn,<0,0,0>)
        DispatchSpawn(npc)
        wait 0.3
        PilotBecomesTitan(player,npc)
        wait 3.0
        while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
        player.SetInvulnerable()
        SetConVarBool("sv_cheats",true)
        table lane=FDIssues_Lane()
        player.SetOrigin(expect vector(lane.origin)+<0,0,24>)
        entity target=CreateNPCTitan("titan_atlas_tracker",TEAM_IMC,expect vector(lane.target)+<0,0,24>,<0,0,0>)
        SetSpawnOption_AISettings(target,"npc_titan_atlas_tracker")
        DispatchSpawn(target)
        target.SetMaxHealth(100000)
        target.SetHealth(100000)
        target.EnableNPCFlag(NPC_IGNORE_ALL)
        TakeAllWeapons(target)
        thread FDIssues_Hold(target,target.GetOrigin())
        vector aim=VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition())
        player.SnapEyeAngles(aim)
        ServerToClientStringCommand(player,"fd_issues_probe aim "+aim.x+" "+aim.y+" "+aim.z)
        ServerToClientStringCommand(player,"fd_issues_probe close")
        wait 0.5
        entity primary=player.GetActiveWeapon()
        array<entity> offhands=player.GetOffhandWeapons()
        // Fill inventory to exercise exact displaced-gun restoration too.
        player.GiveWeapon("mp_titanweapon_xo16_vanguard")
        player.GiveWeapon("mp_titanweapon_leadwall")
        array<entity> guns=player.GetMainWeapons()
        foreach(string id in ["heat_shield","vortex_shield","fire_wall","energy_siphon","laser_shot","arc_wave","cluster_missile"])
        {
            run.shared.powerReady.clear()
            float started=Time()
            FDRL_ExpansionPower(player,id,false)
            table names={heat_shield="heat_shield",vortex_shield="vortex_shield",fire_wall="flame_wall",energy_siphon="stun_laser",laser_shot="laser_lite",arc_wave="arc_wave",cluster_missile="dumbfire_rockets"}
            string name="mp_titanweapon_fdrl_"+names[id]
            waitthread FDIssues_WaitEvent(name)
            FDCommand_Check(Time()-started<2.0,"borrowed native effect begins promptly: "+id)
            if(id=="heat_shield" || id=="vortex_shield")
            {
                FDCommand_Check(IsVortexing(player) && IsValid(player.GetActiveWeapon().GetWeaponUtilityEntity()),"SERVER shield blocks while CLIENT particle exists: "+id)
                ServerToClientStringCommand(player,"fd_issues_probe "+id)
                wait 0.3
                FDRL_ExpansionPower(player,id,true)
            }
            deadline=Time()+3.0
            while(player.GetActiveWeapon()!=primary && Time()<deadline) WaitFrame()
            FDCommand_Check(player.GetActiveWeapon()==primary,"borrowed power returns exact primary: "+id)
            foreach(entity gun in guns) FDCommand_Check(player.GetMainWeapons().contains(gun),"original weapon survives "+id)
            wait 0.2
        }
        run.shared.powerReady.clear()
        aim=VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition())
        player.SnapEyeAngles(aim)
        ServerToClientStringCommand(player,"fd_issues_probe aim "+aim.x+" "+aim.y+" "+aim.z)
        print("[FD-COMMAND] missile enemy="+target.GetWorldSpaceCenter()+" alive="+IsAlive(target))
        wait 0.3
        FDRL_ExpansionPower(player,"multi_missiles",false)
        wait 2.0
        FDCommand_Check("fdrlPaint" in player.s && player.s.fdrlPaint.total>0,"borrowed missiles painted a lock on the enemy")
        ServerToClientStringCommand(player,"fd_issues_probe missiles")
        waitthread FDIssues_WaitEvent("missiles")
        FDRL_ExpansionPower(player,"multi_missiles",true)
        wait 3.0
        FDCommand_Check(!FDRL_MissileBusy(player),"borrowed missile volley finished")
        target.Destroy()
        // Native inventory enumeration can reorder when temporary guns return.
        foreach(int i,entity weapon in offhands) FDCommand_Check(player.GetOffhandWeapons().contains(weapon),"exact native offhand retained "+i)
        FDRL_StopCarriers(player)
        // Real sequential dropships during combat state, including a wave boundary.
        fdrlInfantry.wave=4
        fdrlInfantry.intermission=false
        table delivery=FDRL_InfantryNewState(FDRL_PlayerIdentity(player),4)
        FDRL_InfantryApplyUpgrade(delivery); FDRL_InfantryApplyUpgrade(delivery)
        table squad=FDRL_InfantryAttach(delivery)
        thread FDRL_InfantryDeliver(squad)
        deadline=Time()+20.0
        while(!squad.aboard.len() && Time()<deadline) wait 0.1
        FDCommand_Check(squad.aboard.len()>0,"infantry transport starts during combat")
        FDRL_InfantryStartWave()
        FDCommand_Check(squad.aboard.len()>0,"wave start retains transport passengers")
        thread FDRL_InfantryDeliver(squad)
        deadline=Time()+80.0
        while((squad.bodies.len()<20 || squad.busy) && Time()<deadline) wait 0.2
        FDCommand_Check(squad.bodies.len()==20,"combat dropships deliver all twenty soldiers")
        foreach(int slot,entity body in clone expect table(squad.bodies)) if(slot>=4) body.Destroy()
        deadline=Time()+90.0
        wait 0.5
        FDCommand_Check(squad.state.refill && squad.resupplyAt>=Time()+28.0,"combat casualties start the full upgraded interval")
        // Timer duration is tested at normal speed by the progression fixture.
        // Accelerate waits here to retain this broader weapon/boundary check.
        while((squad.bodies.len()<20 || squad.busy) && Time()<deadline)
        {
            if(!squad.busy && squad.resupplyAt>Time()+1.0) { squad.resupplyAt=Time()+0.2 }
            FDCommand_Check(squad.ships.len()<=1,"casualty flights overlap")
            wait 0.2
        }
        FDCommand_Check(squad.bodies.len()==20 && !squad.busy && fdrlInfantry.wave==4,"low squad automatically returns to twenty in the same combat wave")
        FDRL_InfantryClear()
        print("[FD-COMMAND] PASS SERVER finished")
    }
    catch(ex) { print("[FD-COMMAND] FAIL SERVER "+ex) }
    wait 0.5
    ServerCommand("quit")
}
#endif
