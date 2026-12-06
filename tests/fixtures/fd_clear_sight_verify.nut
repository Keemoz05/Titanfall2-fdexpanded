untyped
globalize_all_functions

// Clear Sight: dash clears FD sky smoke walls; cloaked enemies within 40 m get the sonar outline.
// Test-only helpers SpawnSmoke (global) and Smokescreen_TestSkyCenters are added by the runner.

void function FDClear_Check(var ok,string message)
{
    if(!ok) throw message
    print("[FD-CLEAR] PASS "+message)
}
void function FDClear_Info(string message) { print("[FD-CLEAR] INFO "+message) }

#if UI
bool fdClearStarted=false
void function FDClear_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDClear_Start() })
}
void function FDClear_Start()
{
    if(fdClearStarted) return
    fdClearStarted=true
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
        SetConVarInt("fd_solo_port",GetConVarInt("fd_clear_port"))
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist","fd_easy")
        FDSolo_Start()
        print("[FD-CLEAR] PASS UI launch")
    }
    catch(ex) { print("[FD-CLEAR] FAIL UI "+ex); ClientCommand("quit") }
}
#endif

#if CLIENT
void function FDClear_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_clear_test",void function(array<string> args)
    {
        entity player=GetLocalClientPlayer()
        if(!IsValid(player) || args.len()!=1) return
        RunUIScript("CloseAllInGameMenus")
        player.ClientCommand("jpeg fd_clear_"+GetConVarString("fd_clear_label")+"-"+args[0])
    })
    print("[FD-CLEAR] PASS CLIENT compile")
}
#endif

#if SERVER
void function FDClear_ServerInit()
{
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddCallback_EntitiesDidLoad(void function() { thread FDClear_Run() })
}

void function FDClear_Shot(entity player,string name) { ServerToClientStringCommand(player,"fd_clear_test "+name) }

array<vector> function FDClear_Near(vector point)
{
    array<vector> near
    foreach(vector center in Smokescreen_TestSkyCenters()) if(Distance2D(center,point)<700.0) near.append(center)
    return near
}

void function FDClear_Wall(vector point)
{
    WaveSpawnEvent ev
    ev.origin=point
    ev.smokeDuration=90.0
    thread SpawnSmoke(ev)
}

bool function FDClear_Outlined(entity npc) { return StatusEffect_Get(npc,eStatusEffect.sonar_detected)>0.0 }

void function FDClear_SetAugment(entity player,bool owned)
{
    local r=FDRL_Run(player)
    if(owned && !r.shared.augments.contains("clear_sight")) r.shared.augments.append("clear_sight")
    if(!owned && r.shared.augments.contains("clear_sight")) r.shared.augments.remove(r.shared.augments.find("clear_sight"))
    FDRL_SyncBuilds(r)
    FDRL_Apply(player)
}

void function FDClear_Run()
{
    array<entity> created
    try
    {
        float deadline=Time()+100.0
        while((GetGameState()!=eGameState.Playing || !GetPlayerArrayOfTeam(TEAM_MILITIA).len()) && Time()<deadline) wait 0.1
        entity player=GetPlayerArrayOfTeam(TEAM_MILITIA)[0]
        while((!IsAlive(player) || FDRL_Run(player)==null) && Time()<deadline) wait 0.1
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        entity old=player.GetPetTitan()
        if(IsValid(old)) old.Destroy()
        array<entity> pads=GetEntArrayByClass_Expensive("info_spawnpoint_titan")
        vector spawn=pads[0].GetOrigin()
        entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist("ion"),spawn,<0,0,0>)
        DispatchSpawn(npc)
        wait 0.3
        PilotBecomesTitan(player,npc)
        wait 3.0
        while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
        player.SetInvulnerable()
        FDClear_SetAugment(player,false)

        vector start=player.GetOrigin()
        vector angles=player.EyeAngles()
        vector dir=AnglesToForward(<0,angles.y,0>)
        vector wallPoint=start+dir*900.0
        FDClear_Info("start="+start+" wallPoint="+wallPoint)

        // A cloaked enemy grunt ahead and inside 40 m.
        entity grunt=CreateSoldier(TEAM_IMC,start+dir*500.0+<0,0,40>,<0,angles.y+180.0,0>)
        DispatchSpawn(grunt)
        created.append(grunt)
        grunt.SetInvulnerable()
        grunt.EnableNPCFlag(NPC_IGNORE_ALL)
        TakeAllWeapons(grunt)
        CloakerCloaksGuy(grunt) // the same call Cloak Drones use
        FDClear_Wall(wallPoint)
        wait 4.5
        array<vector> walls=FDClear_Near(wallPoint)
        FDClear_Check(walls.len()==1,"a sky smoke wall from the wave spawner is tagged")
        vector wall=walls[0]
        FDClear_Info("wall="+wall+" grunt="+grunt.GetOrigin()+" distance="+Distance(player.GetOrigin(),grunt.GetOrigin()))
        FDClear_Check(IsCloaked(grunt) && Distance(player.GetOrigin(),grunt.GetOrigin())<1400.0,"grunt is cloaked inside 40 m")
        FDClear_Check(!FDClear_Outlined(grunt),"without Clear Sight the cloaked grunt has no outline")

        player.SetOrigin(OriginToGround(wall+<0,0,200>))
        WaitFrame()
        FDRL_Dodged(player)
        wait 0.6
        FDClear_Check(FDClear_Near(wallPoint).len()==1 && IsOriginTouchingSmokescreen(wall),"without Clear Sight a dash leaves the wall")
        player.SetOrigin(start)
        wait 0.5

        FDClear_SetAugment(player,true)
        FDClear_Check(FDRL_HasAugment(player,"clear_sight"),"Clear Sight is active on the Titan")
        wait 1.5
        FDClear_Check(FDClear_Outlined(grunt),"Clear Sight outlines the cloaked grunt inside 40 m")
        // Friendly NPC Titans can stand in the camera's way; this check only needs the view.
        foreach(entity titan in GetNPCArrayEx("npc_titan",TEAM_MILITIA,TEAM_ANY,start,2500.0)) titan.Destroy()
        wait 0.3
        FDClear_Shot(player,"1-outline-and-wall")
        wait 0.5

        player.SetOrigin(OriginToGround(wall+<0,0,200>))
        WaitFrame()
        FDRL_Dodged(player)
        wait 0.6
        FDClear_Check(FDClear_Near(wallPoint).len()==0 && !IsOriginTouchingSmokescreen(wall),"a dash inside the wall clears it")
        player.SetOrigin(start)
        wait 0.5
        FDClear_Shot(player,"2-wall-cleared")
        wait 0.5

        // Leaving range ends the outline after the short linger.
        vector far=start
        foreach(entity pad in pads) if(Distance(pad.GetOrigin(),grunt.GetOrigin())>Distance(far,grunt.GetOrigin())) far=pad.GetOrigin()
        FDClear_Check(Distance(far,grunt.GetOrigin())>2000.0,"a Titan pad outside 40 m exists")
        player.SetOrigin(far)
        wait 2.5
        FDClear_Check(!FDClear_Outlined(grunt),"the outline ends after leaving 40 m")
        player.SetOrigin(start)
        wait 1.5
        FDClear_Check(FDClear_Outlined(grunt),"the outline returns inside 40 m")
        FDClear_SetAugment(player,false)
        wait 2.5
        FDClear_Check(!FDClear_Outlined(grunt),"losing Clear Sight ends the outline")
        print("[FD-CLEAR] PASS SERVER finished")
    }
    catch(ex) { print("[FD-CLEAR] FAIL SERVER "+ex) }
    foreach(entity ent in created) if(IsValid(ent)) ent.Destroy()
    wait 1.0
    ServerCommand("quit")
}
#endif
