untyped
globalize_all_functions

void function FDStatus_Check( bool condition, string message ) { if ( !condition ) throw message }

#if UI
bool fdStatusStarted = false
void function FDStatus_UIInit()
{
    AddMenuEventHandler(GetMenu("MainMenu"),eUIEvent.MENU_OPEN,void function() { thread FDStatus_Launch() })
}
void function FDStatus_Launch()
{
    if ( fdStatusStarted ) return
    fdStatusStarted = true
    wait 2.0
    FDSolo_Open(null)
    SetConVarInt("fd_solo_port",GetConVarInt("fd_status_port"))
    SetConVarString("fd_solo_map","mp_homestead")
    SetConVarString("fd_solo_playlist","fd_easy")
    FDSolo_Draw()
    FDSolo_Start()
    while ( !IsFullyConnected() ) wait 0.1
    wait 3.0
    CloseAllInGameMenus()
    try
    {
        float deadline=Time()+100.0
        while(GetConVarInt("fd_status_client_stage")<1 && Time()<deadline) wait 0.1
        FDStatus_Check(GetConVarInt("fd_status_client_stage")>=1,"HUD not ready for menu checks")
        var menu=GetMenu("EditTitanLoadoutsMenu")
        FDFW_EnsureDefaultLoadouts()
        AdvanceMenu(menu)
        wait 0.5
        var panel=Hud_GetChild(Hud_GetChild(menu,"TitanLoadoutDisplay"),"TitanLoadoutFD")
        foreach(int index,string type in ["ion","scorch","northstar","ronin","tone","legion","vanguard","#DEFAULT_TITAN_1","#DEFAULT_TITAN_6"])
        {
            int selected=index<7 ? index : FDFW_DirectIndex(FDFW_DirectRef(type))
            UpdateFDPanel(panel,selected,true)
            var label=Hud_GetChild(menu,"FDFWAegisProgress")
            string text=Hud_GetUTF8Text(label)
            FDStatus_Check(Hud_IsVisible(label) && text.find("0.375")!=null && text.find("XP to rank 4")!=null,"Menu fractional progress missing for "+type)
            FDStatus_Check(Hud_GetTextWidth(label)<=Hud_GetWidth(label),"Compact XP line clipped for "+type)
            FDStatus_Check(Hud_GetAbsX(label)>=0 && Hud_GetAbsX(label)+Hud_GetWidth(label)<=Hud_GetWidth(menu) && Hud_GetAbsY(label)+Hud_GetHeight(label)<=Hud_GetHeight(menu),"Aegis menu label outside screen")
        }
        FDRL_AegisDisplayXP("brute4",float(FD_TitanGetMaxXP("ion")))
        FDStatus_Check(Hud_GetUTF8Text(Hud_GetChild(menu,"FDFWAegisProgress")).find("MAX RANK")!=null,"Menu max rank missing")
        FDRL_AegisDisplayXP("brute4",float(FD_TitanGetXPForLevel("ion",3))+0.375)
        UpdateFDPanel(panel,0,true)
        print("[FD-STATUS-VERIFY] MENU BOUNDS panel="+Hud_GetAbsX(panel)+","+Hud_GetAbsY(panel)+","+Hud_GetWidth(panel)+","+Hud_GetHeight(panel)+" rui="+Hud_GetAbsX(Hud_GetChild(panel,"FDProperties"))+","+Hud_GetAbsY(Hud_GetChild(panel,"FDProperties"))+","+Hud_GetWidth(Hud_GetChild(panel,"FDProperties"))+","+Hud_GetHeight(Hud_GetChild(panel,"FDProperties")))
        ClientCommand("jpeg fd_status_"+GetConVarString("fd_status_label")+"-menu")
        wait 0.3
        CloseAllInGameMenus()
        var list=GetMenu("TitanLoadoutsMenu")
        AdvanceMenu(list)
        wait 0.3
        var listPanel=Hud_GetChild(Hud_GetChild(list,"TitanLoadoutDisplay"),"TitanLoadoutFD")
        UpdateFDPanel(listPanel,0,true)
        FDStatus_Check(Hud_IsVisible(Hud_GetChild(list,"FDFWAegisProgress")),"Titan selection list XP line missing")
        CloseAllInGameMenus()
        TTSMenuModeFD()
        ServerCallback_OpenTeamTitanMenu(Time()+20.0)
        wait 0.5
        var team=GetMenu("TeamTitanSelectMenu")
        Hud_SetFocused(Hud_GetChild(team,"TitanButton0"))
        wait 0.3
        var teamLine=Hud_GetChild(team,"FDFWAegisProgress")
        FDStatus_Check(Hud_IsVisible(teamLine) && Hud_GetUTF8Text(teamLine).find("0.375")!=null,"Native FD Titan picker XP line missing")
        FDStatus_Check(Hud_GetTextWidth(teamLine)<=Hud_GetWidth(teamLine),"Native picker XP text clipped")
        wait 2.0
        ClientCommand("jpeg fd_status_"+GetConVarString("fd_status_label")+"-picker")
        wait 1.0
        CloseAllInGameMenus()
        SetConVarInt("fd_status_menu_done",1)
        print("[FD-STATUS-VERIFY] PASS nine native Aegis menu labels, fractional progress, live update and max rank")
    }
    catch(ex) { print("[FD-STATUS-VERIFY] FAIL menu: "+ex) }
}
#endif

#if SERVER
void function FDStatus_ServerInit()
{
    AddCallback_EntitiesDidLoad(void function() { thread FDStatus_Run() })
}
void function FDStatus_Run()
{
    try
    {
        entity player = null
        float deadline = Time()+150.0
        while ( Time()<deadline )
        {
            foreach ( entity p in GetPlayerArrayOfTeam(TEAM_MILITIA) )
                if ( IsAlive(p) && !p.ContextAction_IsActive() && FDRL_Run(p)!=null && FDTitanTeam_Status().len()==3 ) player=p
            if ( IsValid(player) ) break
            wait 0.1
        }
        FDStatus_Check(IsValid(player),"Player/friendly slots timed out")
        player.SetInvulnerable()
        FDStatus_SeedAegis(player)
        array<entity> titans
        deadline=Time()+15.0
        while(Time()<deadline)
        {
            titans.clear()
            foreach(entity titan in GetNPCArrayByClass("npc_titan"))
                if(IsAlive(titan) && titan.GetTargetName()=="fd_friendly_npc_titan") titans.append(titan)
            if(titans.len()==3) break
            wait 0.1
        }
        FDStatus_Check(titans.len()==3,"Three friendly NPCs required")
        foreach(entity titan in titans) { titan.SetInvulnerable(); titan.SetHealth(titan.GetMaxHealth()/2); entity soul=titan.GetTitanSoul(); soul.SetShieldHealth(soul.GetShieldHealthMax()/2) }
        FDStatus_Check(GetPlayerArray().len()==1,"HUD created extra players")
        ServerToClientStringCommand(player,"fd_status_verify 1")
        deadline=Time()+12.0
        while(GetConVarInt("fd_status_client_stage")<1 && Time()<deadline) wait 0.1
        FDStatus_Check(GetConVarInt("fd_status_client_stage")==1,"Live NPC/Aegis client check did not pass")
        deadline=Time()+15.0
        while(GetConVarInt("fd_status_menu_done")<1 && Time()<deadline) wait 0.1
        FDStatus_Check(GetConVarInt("fd_status_menu_done")==1,"Aegis menu checks did not pass before destruction")
        entity dead=titans[0]
        string name=dead.GetTitle()
        dead.ClearInvulnerable()
        dead.Die(svGlobal.worldspawn,svGlobal.worldspawn,{scriptType=DF_SKIP_DAMAGE_PROT|DF_SKIPS_DOOMED_STATE|DF_GIB,damageSourceId=eDamageSourceId.round_end})
        wait 1.0
        array rows=FDTitanTeam_Status()
        bool pending=false
        foreach(var row in rows) if(row.name==name) pending=row.health==0 && row.remaining>=58 && row.remaining<=60
        FDStatus_Check(pending,"Destroyed slot has no real 60-second deadline")
        ServerToClientStringCommand(player,"fd_status_verify 2")
        deadline=Time()+12.0
        while(GetConVarInt("fd_status_client_stage")<2 && Time()<deadline) wait 0.1
        FDStatus_Check(GetConVarInt("fd_status_client_stage")==2,"Replacement countdown client check did not pass")
        deadline=Time()+70.0
        bool replaced=false
        while(Time()<deadline)
        {
            foreach(entity titan in GetNPCArrayByClass("npc_titan"))
                if(IsAlive(titan) && titan!=dead && titan.GetTargetName()=="fd_friendly_npc_titan" && titan.GetTitle()==name) replaced=true
            if(replaced) break
            wait 0.25
        }
        FDStatus_Check(replaced,"Named friendly did not return after its deadline")
        if(GetConVarBool("fd_status_mortar"))
        {
            entity harvester=GetGlobalNetEnt("FD_activeHarvester")
            harvester.SetInvulnerable()
            player.SetOrigin(harvester.GetOrigin()+<300,0,24>)
            var run=FDRL_Run(player)
            run.mortarHunter <- true
            table squad=FDRL_MortarCreate(player,harvester.GetOrigin())
            FDRL_MortarAttach(player,squad)
            entity damaged=expect entity(squad.units[0])
            damaged.SetHealth(87)
            entity removed=expect entity(squad.units[1])
            removed.Destroy()
            FDStatus_Check(FDRL_MortarCanRepair(player,squad),"Native repair hint setup is not eligible")
        }
        ServerToClientStringCommand(player,"fd_status_verify 3")
        deadline=Time()+12.0
        while(GetConVarInt("fd_status_client_stage")<3 && Time()<deadline) wait 0.1
        FDStatus_Check(GetConVarInt("fd_status_client_stage")==3,"Replacement client check did not pass")
        if(GetConVarBool("fd_status_mortar"))
        {
            CodeCallback_OnPlayerInputCommandChanged(player,IN_USE,IN_USE,0)
            var squad=FDRL_MortarSquad(FDRL_Run(player))
            FDStatus_Check(FDRL_MortarCount(FDRL_Run(player))==4 && !FDRL_MortarNeedsRepair(expect table(squad)),"Native use dispatch did not repair the captured partial squad")
            array sectors
            foreach(entity drone in FDRL_MortarLiving(expect table(squad)))
            {
                int sector=expect int(drone.s.fdrlMortarSlot)
                FDStatus_Check(!sectors.contains(sector),"Repair assigned duplicate drone flight sectors")
                sectors.append(sector)
            }
            FDRL_MortarClearAll()
            print("[FD-STATUS-VERIFY] PASS native repair hint capture, use dispatch and full-health partial repair without a world terminal")
        }
        FDStatus_Check(GetConVarInt("fd_status_menu_done")==1,"Aegis menu checks did not pass")
        TitanLoadoutDef kit=GetBaseTitanByClassNoPersist("tone")
        entity auto=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,player.GetOrigin()+<0,400,0>,<0,0,0>)
        DispatchSpawn(auto)
        PilotBecomesTitan(player,auto)
        wait 3.0
        while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
        FDStatus_Check(player.IsTitan(),"Native Titan transfer failed")
        ServerToClientStringCommand(player,"fd_status_verify 4")
        deadline=Time()+12.0
        while(GetConVarInt("fd_status_client_stage")<4 && Time()<deadline) wait 0.1
        FDStatus_Check(GetConVarInt("fd_status_client_stage")==4,"Titan-view client check did not pass")
        print("[FD-STATUS-VERIFY] PASS native Aegis menus, absent Aegis HUD, top-right Teammates toggle/positions/scale, Pilot/Titan views, three NPC rows, damaged resources, scoreboard, 60-second replacement and one human")
        wait 0.5
        ServerCommand("quit")
    }
    catch(ex) { print("[FD-STATUS-VERIFY] FAIL server: "+ex); wait 0.3; ServerCommand("quit") }
}
#endif
