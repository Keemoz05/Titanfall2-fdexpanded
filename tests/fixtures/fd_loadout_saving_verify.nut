// Appended only to fd_rl_profile.nut in a disposable test profile.
void function FDLoadout_Check(var ok,string message)
{
    if(!ok) throw "[FD-LOADOUT] FAIL "+message
}

void function FDLoadout_Flush()
{
    for(int i=0;i<100;i++) print("[FD-LOADOUT] test log flush "+i+" ........................................................")
}

#if UI
bool fdLoadoutStarted=false
void function FDLoadout_UIInit()
{
    print("[FD-LOADOUT] UI observer started")
    thread FDLoadout_UIRun()
}

void function FDLoadout_CheckDisk(table profile)
{
    array<string> paths=FDRL_ProfilePaths()
    for(int i=0;i<7;i++)
        FDLoadout_Check(profile.values[paths.find("titanLoadouts["+i+"].passive1")].v=="pas_mobility_dash_capacity","disk native Titan kit "+i)
    foreach(string key in ["T_LOADOUT_0.json","T_LOADOUT_1.json"])
        FDLoadout_Check(profile.custom[key].loadout.passive1=="pas_mobility_dash_capacity","disk custom Titan kit "+key)
    for(int i=0;i<10;i++)
        FDLoadout_Check(profile.values[paths.find("pilotLoadouts["+i+"].name")].v=="CrashPilot"+i,"disk Pilot slot "+i)
    FDLoadout_Check(profile.values[paths.find("pilotLoadouts[0].primary")].v=="mp_weapon_car","disk Pilot weapon")
    FDLoadout_Check(profile.values[paths.find("pilotSpawnLoadout.index")].v==1,"disk selected Pilot")
    FDLoadout_Check(profile.values[paths.find("titanSpawnLoadout.index")].v==3 && profile.selectedCustom=="","disk selected Titan")
}

void function FDLoadout_UIRun()
{
    try
    {
        wait 3.0
        float deadline=Time()+140.0
        while(!IsFullyConnected())
        { FDLoadout_Check(Time()<deadline,"initial connection timed out"); wait 0.1 }
        table early=FDRL_StoreLoad("profile")
        UpdateAllCachedTitanLoadouts()
        int earlyMismatches=0
        for(int i=0;i<7;i++)
        {
            string saved=expect string(early.payload.values[FDRL_ProfilePaths().find("titanLoadouts["+i+"].passive1")].v)
            string cached=GetCachedTitanLoadout(i).passive1
            print("[FD-LOADOUT] early connection Titan="+i+" disk="+saved+" menu="+cached)
            if(saved!=cached) earlyMismatches++
        }
        if(GetConVarString("fd_loadout_stage")!="write")
            FDLoadout_Check(earlyMismatches==0,"early native refresh replaces saved Titan kits; mismatches="+earlyMismatches)
        while(GetConVarInt("fd_loadout_phase")!=1)
        { FDLoadout_Check(Time()<deadline,"connected profile timed out"); wait 0.1 }
        print("[FD-LOADOUT] connected profile ready for menu edits")
        if(GetConVarString("fd_loadout_stage")!="write")
        {
            ClientCommand("disconnect")
            while(IsFullyConnected()) WaitFrame()
            wait 2.0
        }
        table loaded=FDRL_StoreLoad("profile")
        FDLoadout_Check(loaded.ok && !loaded.absent && loaded.payload.initialized,"seed profile available")
        UpdateAllCachedTitanLoadouts()
        InitUISpawnLoadoutIndexes()
        int mismatches=0
        for(int i=0;i<7;i++)
        {
            string saved=expect string(loaded.payload.values[FDRL_ProfilePaths().find("titanLoadouts["+i+"].passive1")].v)
            string cached=GetCachedTitanLoadout(i).passive1
            print("[FD-LOADOUT] frontend Titan="+i+" disk="+saved+" menu="+cached)
            if(saved!=cached) mismatches++
        }
        if(GetConVarString("fd_loadout_stage")=="inspect")
        {
            FDLoadout_Check(mismatches==0,"frontend kits differ from saved kits; mismatches="+mismatches)
            print("[FD-LOADOUT] PASS inspected saved kits against frontend menus")
            FDLoadout_Flush()
            return
        }
        if(GetConVarString("fd_loadout_stage")=="read")
        {
            FDLoadout_CheckDisk(expect table(loaded.payload))
            FDLoadout_Check(mismatches==0,"restart frontend Titan kits")
            UpdateAllCachedPilotLoadouts()
            for(int i=0;i<10;i++) FDLoadout_Check(GetCachedPilotLoadout(i).name=="CrashPilot"+i,"restart Pilot menu "+i)
            FDLoadout_Check(uiGlobal.pilotSpawnLoadoutIndex==1 && uiGlobal.titanSpawnLoadoutIndex==3,"restart selected slots")
            AdvanceMenu(GetMenu("EditTitanLoadoutsMenu"))
            FDLoadout_Check(GetCachedTitanLoadout(3).passive1=="pas_mobility_dash_capacity","opened Titan menu retains kit")
            CloseAllMenus()
            print("[FD-LOADOUT] PASS fresh-process frontend kits, Pilot slots and selections")
            FDLoadout_Flush()
            return
        }
        entity player=GetUIPlayer()
        bool injectingFailure=GetConVarBool("fd_loadout_inject_failure")
        // Open the actual native lists in the connected FD test.
        AdvanceMenu(GetMenu("EditPilotLoadoutsMenu"))
        wait 0.5
        FDLoadout_Check(GetTopNonDialogMenu()==GetMenu("EditPilotLoadoutsMenu"),"native Pilot list target")
        var pilotMenu=GetMenu("EditPilotLoadoutsMenu")
        FDLoadout_Check(Hud_IsVisible(Hud_GetChild(pilotMenu,"PilotLoadoutDisplay")),"native Pilot preview panel")
        ClientCommand("jpeg fd_native_loadouts_"+GetConVarString("fd_loadout_label")+"-pilot")
        wait 0.5
        CloseAllMenus()
        AdvanceMenu(GetMenu("EditTitanLoadoutsMenu"))
        wait 0.5
        FDLoadout_Check(GetTopNonDialogMenu()==GetMenu("EditTitanLoadoutsMenu"),"native Titan list target")
        var titanMenu=GetMenu("EditTitanLoadoutsMenu")
        for(int i=0;i<9;i++)
            FDLoadout_Check(Hud_IsVisible(Hud_GetChild(titanMenu,"Button"+i)),"native Titan list row "+i)
        ClientCommand("jpeg fd_native_loadouts_"+GetConVarString("fd_loadout_label")+"-titan")
        wait 0.3
        CloseAllMenus()
        print("[FD-LOADOUT] PASS actual native Pilot/Titan lists in FD")
        // Use the real UI setters and their native server command handlers.
        for(int i=0;i<7;i++)
        { SetCachedLoadoutValue(player,"titan",i,"passive1","pas_mobility_dash_capacity"); wait 0.1 }
        foreach(string key in ["T_LOADOUT_0.json","T_LOADOUT_1.json"])
        { setFrameworkTitanLoadoutValue(key,"passive1","pas_mobility_dash_capacity"); wait 0.1 }
        for(int i=0;i<10;i++)
        { SetCachedLoadoutValue(player,"pilot",i,"name","CrashPilot"+i); wait 0.1 }
        SetCachedLoadoutValue(player,"pilot",0,"primary","mp_weapon_car")
        uiGlobal.pilotSpawnLoadoutIndex=1
        ClientCommand("RequestPilotLoadout 1")
        FDFW_SelectNative(3)
        SetConVarInt("fd_loadout_phase",2)
        deadline=Time()+(injectingFailure?65.0:15.0)
        while(true)
        {
            FDLoadout_Check(Time()<deadline,"loadout edits were not saved promptly without the routine timer")
            loaded=FDRL_StoreLoad("profile")
            bool matches=true
            try { FDLoadout_CheckDisk(expect table(loaded.payload)) } catch(ex) { matches=false }
            if(matches) break
            wait 0.1
        }
        UpdateAllCachedPilotLoadouts()
        UpdateAllCachedTitanLoadouts()
        for(int i=0;i<7;i++) FDLoadout_Check(GetCachedTitanLoadout(i).passive1=="pas_mobility_dash_capacity","connected Titan refresh "+i)
        print("[FD-LOADOUT] PASS save-on-change nine Titans, ten Pilot slots, weapons and selections; no Save/Leave")
    }
    catch(ex) { print("[FD-LOADOUT] FAIL UI "+ex) }
    FDLoadout_Flush()
}
#endif

#if SERVER
void function FDLoadout_ServerInit()
{
    thread FDLoadout_ServerRun()
}
void function FDLoadout_ServerRun()
{
    print("[FD-LOADOUT] server observer started")
    try
    {
        entity player=null
        float deadline=Time()+140.0
        while(Time()<deadline)
        {
            foreach(entity candidate in GetPlayerArray())
                if(candidate in fdrlProfiles.committed && !(candidate in fdrlProfiles.flushing)) player=candidate
            if(IsValid(player)) break
            wait 0.1
        }
        FDLoadout_Check(IsValid(player),"server profile import")
        player.SetInvulnerable()
        // Keep unrelated XP/stat batches out of this test. Edits must request saving.
        fdrlProfiles.nextRoutine[player] <- Time()+300.0
        if(GetConVarString("fd_loadout_stage")!="read") SetConVarInt("fd_loadout_phase",1)
        print("[FD-LOADOUT] server initial profile committed; routine timer postponed")
        if(GetConVarString("fd_loadout_stage")=="read")
        {
            for(int i=0;i<7;i++) FDLoadout_Check(player.GetPersistentVar("titanLoadouts["+i+"].passive1")=="pas_mobility_dash_capacity","restored server Titan "+i)
            foreach(string key in ["T_LOADOUT_0.json","T_LOADOUT_1.json"])
                FDLoadout_Check(frameworkPlayerLoadouts.playerLoadouts[player][key].loadout.passive1=="pas_mobility_dash_capacity","restored server custom Titan "+key)
            TitanLoadoutDef kit=GetTitanLoadoutForPlayer(player)
            FDLoadout_Check(kit.titanClass=="ronin" && kit.passive1=="pas_mobility_dash_capacity","next Titan kit after restart")
            entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin(),<0,0,0>)
            DispatchSpawn(npc)
            FDLoadout_Check(npc.GetTitanSoul().soul.titanLoadout.passive1=="pas_mobility_dash_capacity","actual restored Titan kit")
            print("[FD-LOADOUT] PASS restarted server loadouts and actual Titan kit")
            SetConVarInt("fd_loadout_phase",1)
        }
        else if(GetConVarString("fd_loadout_stage")=="write")
        {
            deadline=Time()+40.0
            while(GetConVarInt("fd_loadout_phase")!=2)
            { FDLoadout_Check(Time()<deadline,"UI edit commands timed out"); wait 0.1 }
            wait 1.0
            for(int i=0;i<7;i++) FDLoadout_Check(player.GetPersistentVar("titanLoadouts["+i+"].passive1")=="pas_mobility_dash_capacity","accepted server Titan "+i)
            SetPersistentLoadoutValue(player,"titan",0,"passive1","fd_invalid_kit")
            FDLoadout_Check(player.GetPersistentVar("titanLoadouts[0].passive1")=="pas_mobility_dash_capacity","invalid kit rejected without replacing accepted kit")
            print("[FD-LOADOUT] PASS server accepted edits and rejected invalid kit")
        }
    }
    catch(ex) { print("[FD-LOADOUT] FAIL SERVER "+ex) }
    FDLoadout_Flush()
}
#endif
