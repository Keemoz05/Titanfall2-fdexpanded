// Appended only to the Solo script in a disposable profile.
#if UI
table<var,void functionref(var)> fdShellClicks
bool fdNativeStarted=false
void function FDShell_Register(var button,int event,void functionref(var) callback)
{
    Hud_AddEventHandler(button,event,callback)
    if(event==UIE_CLICK) fdShellClicks[button] <- callback
}
void function FDShell_Init()
{
    var main=GetMenu("MainMenu")
    void functionref() normal=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function():(normal){thread normal();thread FDNative_Run()})
}
void function FDNative_Check(var ok,string message) { if(!ok) throw "[FD-SHELL] FAIL "+message }
void function FDNative_Click(var button)
{
    FDNative_Check(button in fdShellClicks,"native click callback "+Hud_GetHudName(button))
    void functionref(var) callback=fdShellClicks[button]
    callback(button)
}
void function FDNative_Property(var menu,string classname,string property)
{
    foreach(var button in GetElementsByClassname(menu,classname))
    {
        string id=Hud_GetScriptID(button)
        if(id=="internalButton") id=Hud_GetScriptID(Hud_GetParent(button))
        if(id==property) { FDNative_Click(button);return }
    }
    throw "[FD-SHELL] FAIL native property "+property
}
void function FDNative_Screenshot(string name)
{
    wait 1.0
    ClientCommand("jpeg fd_solo_shell_"+GetConVarString("fd_shell_label")+"-"+name)
    wait 0.5
}
void function FDNative_DiskMatches(table profile,table expected)
{
    array<string> paths=FDRL_ProfilePaths()
    foreach(string path,var value in expected.fields)
        FDNative_Check(profile.values[paths.find(path)].v==value,"disk field "+path+" actual="+profile.values[paths.find(path)].v+" expected="+value)
    foreach(string key,table saved in expected.custom)
        FDNative_Check(FDRL_JSONEqual(profile.custom[key],saved),"custom library "+key)
    FDNative_Check(FDRL_JSONEqual(profile.aegis,expected.aegis),"Aegis preserved")
    FDNative_Check(FDRL_JSONEqual(profile.customXP,expected.customXP),"custom XP preserved")
    FDNative_Check(profile.selectedCustom==expected.selectedCustom,"selected custom Titan")
    foreach(string path,var value in expected.progress)
        FDNative_Check(profile.values[paths.find(path)].v==value,"progress preserved "+path+" actual="+profile.values[paths.find(path)].v+" expected="+value)
}
void function FDNative_Run()
{
    if(fdNativeStarted) return
    fdNativeStarted=true
    try
    {
        wait 3.0
        float deadline=Time()+170.0
        while(!FDRL_LobbyProfileReady()) { FDNative_Check(Time()<deadline,"initial profile read");wait 0.1 }
        FDNative_Check(!IsConnected(),"fresh frontend")
        FDSolo_Open(null)
        wait 0.5
        FDNative_Click(Hud_GetChild(soloUI.menu,"ButtonRow1x0"))
        while(GetTopNonDialogMenu()!=GetMenu("EditPilotLoadoutsMenu"))
        { FDNative_Check(Time()<deadline,"native Pilot opening; context="+FDSolo_IsMenuContext()+" ready="+soloUI.menuReady+" message="+soloUI.message);wait 0.2 }
        FDNative_Check(FDSolo_IsMenuContext() && uiGlobal.loadedLevel=="mp_lobby","native menu scene")
        FDNative_Check(!GetConVarBool("fd_solo_active") && !IsMenuInMenuStack(GetMenu("LobbyMenu")),"no FD match or normal lobby menu")
        print("[FD-SHELL] PASS fresh launch > Solo FD > Customize > native Pilot list")
        waitthread FDNative_Screenshot("native-pilot")
        table loaded=FDRL_StoreLoad("profile")
        FDNative_Check(loaded.ok && !loaded.absent,"menu profile exists")
        if(GetConVarString("fd_native_stage")=="read")
        {
            table record=FDRL_ReadRecord("fd_native_expected.json")
            FDNative_Check(record.ok,"expected test record")
            table expected=expect table(record.data)
            FDNative_DiskMatches(expect table(loaded.payload),expected)
            FDNative_Check(GetCachedPilotLoadout(0).primary==expected.fields["pilotLoadouts[0].primary"],"restarted Pilot cache")
            FDNative_Check(GetCachedTitanLoadout(0).passive1==expected.fields["titanLoadouts[0].passive1"],"restarted Titan cache")
            UICodeCallback_NavigateBack()
            FDNative_Click(Hud_GetChild(soloUI.menu,"ButtonRow1x1"))
            waitthread FDNative_Screenshot("restarted-titan")
            FDNative_Check(GetTopNonDialogMenu()==GetMenu("EditTitanLoadoutsMenu"),"restarted native Titan target")
            print("[FD-SHELL] PASS fresh-process native menus, saved fields and progression")
        }
        else
        {
            table expected={fields={},progress={},custom={},selectedCustom="",aegis=clone loaded.payload.aegis,customXP=clone loaded.payload.customXP}
            if(loaded.payload.initialized)
                foreach(string path in FDRL_ProgressionPaths()) expected.progress[path] <- loaded.payload.values[FDRL_ProfilePaths().find(path)].v
            FDNative_Click(Hud_GetChild(GetMenu("EditPilotLoadoutsMenu"),"Button0"))
            FDNative_Check(GetTopNonDialogMenu()==GetMenu("EditPilotLoadoutMenu"),"native Pilot detail editor")
            // Use the real native equipment button and item activation handler.
            FDNative_Property(GetMenu("EditPilotLoadoutMenu"),"PilotLoadoutPanelButtonClass","passive1")
            FDNative_Check(GetTopNonDialogMenu()==GetMenu("PassiveSelectMenu"),"native Pilot kit picker")
            string pilotKit=FDNative_ChooseDifferentItem(GetCachedPilotLoadout(0).passive1)
            FDNative_Check(GetCachedPilotLoadout(0).passive1==pilotKit,"native Pilot kit edit")
            SetCachedLoadoutValue(GetUIPlayer(),"pilot",0,"name","NativeMenuSaved")
            expected.fields["pilotLoadouts[0].passive1"] <- pilotKit
            expected.fields["pilotLoadouts[0].name"] <- "NativeMenuSaved"
            expected.fields["pilotLoadouts[0].primary"] <- GetCachedPilotLoadout(0).primary
            CloseAllMenus();AdvanceMenu(soloUI.menu)
            FDNative_Click(Hud_GetChild(soloUI.menu,"ButtonRow1x1"))
            FDNative_Check(GetTopNonDialogMenu()==GetMenu("EditTitanLoadoutsMenu"),"native Titan list")
            for(int i=0;i<9;i++) FDNative_Check(Hud_IsVisible(Hud_GetChild(GetMenu("EditTitanLoadoutsMenu"),"Button"+i)),"Titan row "+i)
            waitthread FDNative_Screenshot("native-titan")
            FDNative_Click(Hud_GetChild(GetMenu("EditTitanLoadoutsMenu"),"Button0"))
            FDNative_Check(GetTopNonDialogMenu()==GetMenu("EditTitanLoadoutMenu"),"native Titan detail editor")
            FDNative_Property(GetMenu("EditTitanLoadoutMenu"),"TitanLoadoutPanelButtonClass","passive1")
            FDNative_Check(GetTopNonDialogMenu()==GetMenu("PassiveSelectMenu"),"native Titan kit picker")
            string titanKit=FDNative_ChooseDifferentItem(GetCachedTitanLoadout(0).passive1)
            FDNative_Check(GetCachedTitanLoadout(0).passive1==titanKit,"native Titan kit edit")
            expected.fields["titanLoadouts[0].passive1"] <- titanKit
            foreach(int offset,string type in ["#DEFAULT_TITAN_1","#DEFAULT_TITAN_6"])
            {
                CloseAllMenus();AdvanceMenu(soloUI.menu)
                FDNative_Click(Hud_GetChild(soloUI.menu,"ButtonRow1x1"))
                wait 0.2
                FDNative_Click(Hud_GetChild(GetMenu("EditTitanLoadoutsMenu"),"Button"+(7+offset)))
                string ref=FDFW_DirectRef(type)
                FDNative_Check(GetTopNonDialogMenu()==GetMenu(GetTitanEditLoadoutMenu(type)),"existing framework editor "+type)
                string kit=clientframeworkPersistentTitanLoadouts.loadouts[ref].loadout.passive1=="pas_enhanced_titan_ai"?"pas_mobility_dash_capacity":"pas_enhanced_titan_ai"
                setFrameworkTitanLoadoutValue(ref,"passive1",kit)
                FDNative_Check(clientframeworkPersistentTitanLoadouts.loadouts[ref].loadout.passive1==kit,"framework edit "+type)
            }
            expected.selectedCustom=FDFW_DirectRef("#DEFAULT_TITAN_6")
            foreach(string key,frameworkPersistentTitanLoadout kit in clientframeworkPersistentTitanLoadouts.loadouts) expected.custom[key] <- FDFW_Snapshot(kit)
            deadline=Time()+35.0
            string lastError=""
            while(true)
            {
                bool matches=false
                loaded=FDRL_StoreLoad("profile")
                try { FDNative_DiskMatches(expect table(loaded.payload),expected);matches=true } catch(ex) { lastError=string(ex) }
                if(matches) break
                FDNative_Check(Time()<deadline,"native edits not automatically saved: "+lastError)
                wait 0.2
            }
            FDNative_Check(FDRL_VerifiedWrite("fd_native_expected.json",expected),"expected test record saved")
            print("[FD-SHELL] PASS real native Pilot/Titan kit clicks and verified automatic saving")
        }
        CloseAllMenus();AdvanceMenu(soloUI.menu)
        if(GetConVarBool("fd_native_test_failure"))
        {
            SetConVarBool("fd_native_fail",true)
            SetCachedLoadoutValue(GetUIPlayer(),"pilot",0,"name","NativeExitSaved")
            FDSolo_Back()
            deadline=Time()+60.0
            while(soloUI.menuExiting) { FDNative_Check(Time()<deadline,"failed exit response");wait 0.2 }
            FDNative_Check(FDSolo_IsMenuContext() && IsFullyConnected() && soloUI.message.find("could not be saved")!=null,"failed save blocks exit")
            SetConVarBool("fd_native_fail",false)
            table record=FDRL_ReadRecord("fd_native_expected.json")
            record.data.fields["pilotLoadouts[0].name"]="NativeExitSaved"
            FDNative_Check(FDRL_VerifiedWrite("fd_native_expected.json",expect table(record.data)),"updated expected record")
            print("[FD-SHELL] PASS injected save failure blocks leaving and retains pending edit")
        }
        if(GetConVarBool("fd_native_launch"))
        {
            SetConVarString("fd_native_expect_pilotKit",GetCachedPilotLoadout(0).passive1)
            string selected=clientframeworkPersistentTitanLoadouts.moddedLoadoutIndex
            TitanLoadoutDef kit=selected==""?GetCachedTitanLoadout(uiGlobal.titanSpawnLoadoutIndex):clientframeworkPersistentTitanLoadouts.loadouts[selected].loadout
            SetConVarString("fd_native_expect_titanKit",kit.passive1)
            SetConVarString("fd_native_expect_titanClass",kit.titanClass)
            SetConVarString("fd_solo_map","mp_homestead")
            SetConVarString("fd_solo_playlist","fd_easy")
            FDSolo_Start()
            deadline=Time()+120.0
            while(!GetConVarBool("fd_native_match_done")) { FDNative_Check(Time()<deadline,"Start reaches restored FD match; message="+soloUI.message);wait 0.2 }
            FDNative_Check(uiGlobal.loadedLevel=="mp_homestead" && GetConVarBool("fd_solo_active") && !GetConVarBool("fd_solo_menu"),"real Start state")
            print("[FD-SHELL] PASS verified Start from native menu scene imports edited loadouts into FD")
        }
        else
        {
            FDSolo_Back()
            deadline=Time()+45.0
            while(IsConnected()) { FDNative_Check(Time()<deadline,"verified menu exit");wait 0.2 }
            FDNative_Check(!GetConVarBool("fd_solo_menu") && !GetConVarBool("fd_solo_active"),"menu exit state")
            print("[FD-SHELL] PASS verified Back exits menu scene without starting a run")
        }
        print("[FD-SHELL] PASS UI")
    }
    catch(ex) { print("[FD-SHELL] FAIL "+ex) }
    for(int i=0;i<80;i++) print("[FD-SHELL] flush "+i)
    wait 0.5
    ClientCommand("quit")
}
#endif

#if SERVER
void function FDNative_ServerInit()
{
    FDSolo_ServerInit()
    if(GAMETYPE=="fd" && GetConVarBool("fd_native_launch")) thread FDNative_MatchCheck()
}
void function FDNative_MatchCheck()
{
    try
    {
        entity player=null
        float deadline=Time()+100.0
        while(Time()<deadline)
        {
            foreach(entity candidate in GetPlayerArray())
                if(IsValidPlayer(candidate) && FDRL_MenuProfileReady(candidate)) player=candidate
            if(IsValidPlayer(player)) break
            wait 0.2
        }
        if(!IsValidPlayer(player)) throw "no restored match profile"
        if(player.GetPersistentVar("pilotLoadouts[0].passive1")!=GetConVarString("fd_native_expect_pilotKit")) throw "match Pilot kit"
        TitanLoadoutDef kit=GetTitanLoadoutForPlayer(player)
        if(kit.titanClass!=GetConVarString("fd_native_expect_titanClass") || kit.passive1!=GetConVarString("fd_native_expect_titanKit")) throw "match selected Titan kit"
        entity titan=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin(),<0,0,0>)
        DispatchSpawn(titan)
        if(titan.GetTitanSoul().soul.titanLoadout.passive1!=kit.passive1) throw "actual Titan kit"
        print("[FD-SHELL] PASS actual restored selected Titan and Pilot kits after Start")
        SetConVarBool("fd_native_match_done",true)
    }
    catch(ex) { print("[FD-SHELL] FAIL match import "+ex) }
}
#endif
