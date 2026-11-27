untyped
globalize_all_functions
void function FDCommand_Check(var ok,string message)
{
    if(!ok) throw message
    print("[FD-COMMAND] PASS "+message)
}
#if UI
bool fdCommandStarted=false
bool fdCommandPreviewComplete=false
void function FDCommand_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDCommand_Start() })
}
void function FDCommand_Start()
{
    if(fdCommandStarted) return
    fdCommandStarted=true
    wait 3.0
    try
    {
        if(FDRL_ProfileNeedsChoice())
        {
            FDRL_CreateProfileChoice(true)
            waitthread FDRL_ProfileSubmitName()
        }
        while(FDRL_ProfileChanging()) WaitFrame()
        FDCommand_Check(FDRL_ProfilesReady(),"UI fresh profile")
        CloseAllDialogs()
        FDSolo_Open(null)
        SetConVarInt("fd_solo_port",GetConVarInt("fd_command_port"))
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist","fd_easy")
        thread FDCommand_MenuCheck()
        if(GetConVarBool("fd_command_fast")) ClientCommand("fd_test_run")
        else FDSolo_Start()
    }
    catch(ex) { print("[FD-COMMAND] FAIL UI "+ex); ClientCommand("quit") }
}
void function FDCommand_MenuCheck()
{
    try
    {
        float deadline=Time()+120.0
        while(GetConVarInt("fd_command_stage")!=1 && Time()<deadline) wait 0.1
        FDCommand_Check(GetConVarInt("fd_command_stage")==1,"UI server stage")
        CloseAllDialogs()
        CloseAllInGameMenus()
        FDRL_CommandToggle()
        deadline=Time()+10.0
        while(!FDRL_CommandVisible() && Time()<deadline) wait 0.1
        FDCommand_Check(FDRL_CommandVisible(),"UI Command opened through request")
        var menu=GetMenu("FDRLCommandMenu")
        for(int i=0;i<3;i++)
            FDCommand_Check(Hud_IsVisible(Hud_GetChild(menu,"chassis"+i)) &&
                Hud_IsVisible(Hud_GetChild(menu,"kit"+i)) && !Hud_IsEnabled(Hud_GetChild(menu,"call"+i)),"UI reserve row requires both choices "+i)
        FDCommand_Check(Hud_IsVisible(Hud_GetChild(menu,"Infantry"))&&Hud_IsVisible(Hud_GetChild(menu,"Drones")),"UI two support cards")
        array<string> allGuns
        foreach(ItemDisplayData item in GetVisibleItemsOfType(eItemTypes.PILOT_PRIMARY)) allGuns.append(item.ref)
        foreach(ItemDisplayData item in GetVisibleItemsOfType(eItemTypes.PILOT_SECONDARY)) allGuns.append(item.ref)
        array<string> offered
        foreach(int category in [ePrimaryWeaponCategory.AR,ePrimaryWeaponCategory.SMG,ePrimaryWeaponCategory.LMG,ePrimaryWeaponCategory.SNIPER,ePrimaryWeaponCategory.SHOTGUN,ePrimaryWeaponCategory.SPECIAL,ePrimaryWeaponCategory.HANDGUN])
        {
            array<ItemDisplayData> items=FDRL_BackupItemsForCategory(category)
            FDCommand_Check(items.len()<=GetElementsByClassname(GetMenu("WeaponSelectMenu"),"WeaponSelectClass").len(),"UI backup category fits native buttons "+category)
            foreach(ItemDisplayData item in items) if(!offered.contains(item.ref)) offered.append(item.ref)
        }
        foreach(string ref in allGuns) FDCommand_Check(offered.contains(ref),"UI backup pool reaches "+ref)
        FDRL_CommandClick(0,"chassis")
        wait 0.5
        FDCommand_Check(!Hud_IsEnabled(Hud_GetChild(menu,"call0")),"UI chassis alone cannot call")
        FDRL_CommandClick(0,"kit")
        wait 0.5
        FDCommand_Check(Hud_IsEnabled(Hud_GetChild(menu,"call0")),"UI both selections enable call")
        ClientCommand("jpeg fd_command_"+GetConVarString("fd_command_label")+"-menu")
        FDRL_CommandClick(0,"call")
        wait 0.5
        FDCommand_Check(!Hud_IsEnabled(Hud_GetChild(menu,"call0")),"UI called slot disables call")
        CloseActiveMenu()
        waitthread FDCommand_BackupPreview()
        FDCommand_Check(fdCommandPreviewComplete,"UI Backup preview/equip regression completed")
        SetConVarInt("fd_command_stage",2)
        print("[FD-COMMAND] PASS UI command selection and call")
    }
    catch(ex) { print("[FD-COMMAND] FAIL UI "+ex); SetConVarInt("fd_command_stage",-1) }
}
void function FDCommand_BackupPreview()
{
    CloseAllInGameMenus()
    AdvanceMenu(GetMenu("EditPilotLoadoutsMenu"))
    wait 0.4
    uiGlobal.editingLoadoutType="pilot"
    uiGlobal.editingLoadoutIndex=0
    uiGlobal.editingLoadoutProperty="weapon3"
    RunMenuClientFunction("SetEditingPilotLoadoutIndex",0)
    foreach(int category in [ePrimaryWeaponCategory.SPECIAL,ePrimaryWeaponCategory.HANDGUN])
    {
        array<ItemDisplayData> items=FDRL_BackupItemsForCategory(category)
        foreach(int index,ItemDisplayData item in items)
        {
            uiGlobal.editingLoadoutType="pilot"
            uiGlobal.editingLoadoutIndex=0
            uiGlobal.editingLoadoutProperty="weapon3"
            uiGlobal.editingWeaponCategory=category
            RunMenuClientFunction("SetEditingPilotLoadoutIndex",0)
            AdvanceMenu(GetMenu("WeaponSelectMenu"))
            wait 0.1
            array<var> buttons=GetElementsByClassname(GetMenu("WeaponSelectMenu"),"WeaponSelectClass")
            OnWeaponButton_Focused(buttons[index])
            wait 0.1
            RunMenuClientFunction("FDCommand_PreviewCheck",item.ref)
            PilotLoadoutDef before=GetCachedPilotLoadout(0)
            if(item.ref!=before.primary && item.ref!=before.secondary)
            {
                FDCommand_Check(!Hud_IsLocked(buttons[index]),"UI fully maxed profile unlocks "+item.ref)
                OnWeaponButton_Activate(buttons[index])
                float equipDeadline=Time()+2.0
                while(GetCachedPilotLoadout(0).weapon3!=item.ref && Time()<equipDeadline)
                {
                    wait 0.1
                    UpdateAllCachedPilotLoadouts()
                }
                FDCommand_Check(GetCachedPilotLoadout(0).weapon3==item.ref,"UI native Backup selection equips "+item.ref)
            }
            if(GetTopNonDialogMenu()==GetMenu("WeaponSelectMenu")) CloseActiveMenu()
        }
    }
    CloseAllInGameMenus()
    UI_SetPresentationType(ePresentationType.INACTIVE)
    print("[FD-COMMAND] PASS UI mixed Backup native preview focus")
    fdCommandPreviewComplete=true
}
#endif

#if CLIENT
void function FDCommand_PreviewCheck(entity player,string expected)
{
    FDCommand_Check(clGlobal.previewMenuPilotModels.weapon==expected,"CLIENT native preview shows "+expected)
}
void function FDCommand_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_command_dash_hud",void function(array<string> args)
    {
        thread FDCommand_DashHUDCheck(args[0])
    })
    AddServerToClientStringCommandCallback("fd_command_core",void function(array<string> args)
    {
        entity player=GetLocalClientPlayer()
        if(args.len()>0 && args[0]=="fire") { thread FDCommand_FireRelease(player); return }
        if(GetConVarBool("fd_command_core_key") && args.len()>1 && ["ground","monarch"].contains(args[1]))
        {
            FDCommand_Check(GetKeyBinding(KEY_V)=="+ability 1","CLIENT V retains native Core binding")
            print("[FD-COMMAND] READY physical V "+args[1])
            return
        }
        entity nativeCore=player.GetOffhandWeapon(OFFHAND_EQUIPMENT)
        print("[FD-COMMAND] CLIENT Core ready="+nativeCore.IsReadyToFire()+" available="+CheckCoreAvailable(nativeCore)+" next="+nativeCore.GetNextAttackAllowedTime()+" now="+Time()+" weaponLock="+player.IsWeaponDisabled()+" using="+player.IsUsingOffhandWeapon())
        bool hover=args.len()>0 && args[0]=="hover"
        player.ClientCommand(hover?"+offhand2":"+ability 1")
        thread FDCommand_CoreRelease(player,hover)
    })
    print("[FD-COMMAND] PASS CLIENT compile")
    AddServerToClientStringCommandCallback("fd_command_flight",void function(array<string> args)
    {
        if(args.len()==1 && ["+duck","-duck","+jump","-jump"].contains(args[0])) GetLocalClientPlayer().ClientCommand(args[0])
    })
    AddServerToClientStringCommandCallback("fd_command_verify_dash",void function(array<string> args)
    {
        thread FDCommand_DashInput(GetLocalClientPlayer(),args.len()>0)
    })
    AddServerToClientStringCommandCallback("fd_command_verify_rodeo",void function(array<string> args)
    {
        if(args.len()==1)
        {
            if(args[0]=="jump") thread FDCommand_RodeoJump(GetLocalClientPlayer())
            else GetLocalClientPlayer().ClientCommand(args[0]=="hold"?"+use":"-use")
        }
    })
}
void function FDCommand_DashHUDCheck(string context)
{
    wait 0.1
    try
    {
        var left=HudElement("FDRLPilotDashTrack0"),right=HudElement("FDRLPilotDashTrack1")
        FDCommand_Check(Hud_IsVisible(left)==(context=="pilot") && Hud_IsVisible(right)==(context=="pilot"),"CLIENT dash bars follow Pilot/Titan context "+context)
        if(context=="pilot")
        {
            FDCommand_Check(Hud_GetAbsX(right)==Hud_GetAbsX(left) && Hud_GetAbsY(left)==Hud_GetAbsY(right),"CLIENT dash charges share a centered circular track")
            GetLocalClientPlayer().ClientCommand("jpeg fd_command_"+GetConVarString("fd_command_label")+"-dash")
        }
    }
    catch(ex) { print("[FD-COMMAND] FAIL CLIENT "+ex) }
}
void function FDCommand_FireRelease(entity player)
{
    float deadline=Time()+2.5
    while(Time()<deadline)
    {
        entity weapon=player.GetActiveWeapon()
        if(IsValid(weapon) && weapon.GetWeaponClassName()=="mp_titanweapon_flightcore_rockets" && weapon.IsReadyToFire()) break
        WaitFrame()
    }
    entity chosen=player.GetActiveWeapon()
    print("[FD-COMMAND] CLIENT firing active="+(IsValid(chosen)?chosen.GetWeaponClassName():"null")+" ready="+(IsValid(chosen)?chosen.IsReadyToFire():false)+" offhand="+player.IsUsingOffhandWeapon()+" now="+Time())
    player.ClientCommand("+attack")
    wait 0.3
    if(IsValid(player)) player.ClientCommand("-attack")
}
void function FDCommand_CoreRelease(entity player,bool hover=false)
{
    wait 0.2
    if(IsValid(player)) player.ClientCommand(hover?"-offhand2":"-ability 1")
}
void function FDCommand_RodeoJump(entity player)
{
    player.ClientCommand("+jump")
    wait 0.15
    if(IsValid(player)) player.ClientCommand("-jump")
}
void function FDCommand_DashInput(entity player,bool forwardless=false)
{
    if(!IsValid(player)) return
    if(!forwardless) player.ClientCommand("+forward -6")
    wait 0.1
    print("[FD-COMMAND] dash client before="+player.GetDodgePower()+" settings="+EncodeJSON(GetSettingsForPlayer_DodgeTable(player))+" origin="+player.GetOrigin()+" parent="+player.GetParent()+" busy="+player.ContextAction_IsActive())
    waitthread FDRL_PilotDashInput(player)
    wait 0.3
    print("[FD-COMMAND] dash client after="+player.GetDodgePower()+" velocity="+player.GetVelocity())
    if(!forwardless) player.ClientCommand("-forward -6")
}
#endif

#if SERVER
void function FDCommand_Assault(entity titan,vector goal)
{
    titan.s.fdrlTestAssaultCount <- ("fdrlTestAssaultCount" in titan.s?expect int(titan.s.fdrlTestAssaultCount):0)+1
    titan.s.fdrlTestAssaultGoal <- goal
    titan.AssaultPointClamped(goal)
}
void function FDCommand_FlightArena(entity player)
{
    foreach(entity spawn in GetEntArrayByClass_Expensive("info_spawnpoint_titan"))
    {
        foreach(float yaw in [0.0,45.0,90.0,135.0,180.0,225.0,270.0,315.0])
        {
            vector candidate=spawn.GetOrigin()
            TraceResults ground=TraceLine(candidate+<0,0,256>,candidate-<0,0,512>,player,TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
            if(ground.fraction==1.0) continue
            vector origin=ground.endPos+<0,0,8>
            vector end=origin+AnglesToForward(<0,yaw,0>)*1300.0
            TraceResults room=TraceHull(origin+<0,0,32>,end+<0,0,32>,< -80,-80,0>,<80,80,700>,player,TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
            if(room.fraction<0.99) continue
            player.SetOrigin(origin)
            player.SetVelocity(<0,0,0>)
            player.SnapEyeAngles(<0,yaw,0>)
            print("[FD-NEXT] Clear flight corridor origin="+origin+" yaw="+yaw)
            return
        }
    }
    throw "No clear native flight corridor for flight speed checks"
}

void function FDCommand_EvolutionFlight(entity player)
{
    float speed=float(player.kv.airSpeed)
    print("[FD-COMMAND] EVO FLIGHT airSpeed="+speed+" accel="+player.kv.airAcceleration+" dashSlow="+StatusEffect_Get(player,eStatusEffect.dodge_speed_slow))
    FDCommand_Check(fabs(speed-550.0)<1.0 || fabs(speed-700.0)<1.0,"Evolution Flight Core uses faster flight speed")
    FDCommand_Check(fabs(float(player.kv.airAcceleration)-1620.0)<1.0,"Evolution Flight Core uses sharper air control")
    FDCommand_Check(StatusEffect_Get(player,eStatusEffect.dodge_speed_slow)<0.01,"Evolution Flight Core has no hover dash slow")
    ServerToClientStringCommand(player,"fd_command_flight +jump")
    wait 0.4
    float climb=player.GetVelocity().z
    ServerToClientStringCommand(player,"fd_command_flight -jump")
    FDCommand_Check(climb>300.0,"Space climbs during Evolution Flight Core: z="+climb)
    wait 0.2
    ServerToClientStringCommand(player,"fd_command_flight +duck")
    wait 0.4
    float descent=player.GetVelocity().z
    ServerToClientStringCommand(player,"fd_command_flight -duck")
    FDCommand_Check(descent< -300.0,"Ctrl descends during Evolution Flight Core: z="+descent)
    wait 0.3
    FDCommand_Check(IsTitanCoreFiring(player),"Evolution Flight Core still active before cancel")
    ServerToClientStringCommand(player,"fd_command_core start evolution-cancel")
    float deadline=Time()+3.0
    while(IsTitanCoreFiring(player) && Time()<deadline) wait 0.05
    FDCommand_Check(!IsTitanCoreFiring(player),"Core key cancels Evolution Flight Core")
    deadline=Time()+3.0
    while(fabs(float(player.kv.gravity))<0.01 && Time()<deadline) wait 0.05
    FDCommand_Check(fabs(float(player.kv.gravity))>0.01,"cancelled Evolution Flight Core restores gravity")
}

bool fdCommandFlightComplete=false
void function FDCommand_FlightCore(entity player)
{
    var run=FDRL_Run(player)
    run.pilotAugments=[]; run.titanless=false
    FDRL_Apply(player)
    TitanLoadoutDef kit=GetBaseTitanByClassNoPersist("northstar")
    vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,origin,<0,0,0>)
    DispatchSpawn(npc)
    SoulTitanCore_SetNextAvailableTime(npc.GetTitanSoul(),0.0)
    FDRL_TitanAI_Attach(npc)
    wait 1.2
    entity autoCore=npc.GetOffhandWeapon(OFFHAND_EQUIPMENT)
    FDCommand_Check("fdrlAIDisabled" in autoCore.s && autoCore.s.fdrlAIDisabled,"idle Auto-Titan Core is restricted before embark")
    print("[FD-COMMAND] AUTO Core restriction="+("fdrlAIDisabled" in autoCore.s?string(autoCore.s.fdrlAIDisabled):"missing")+" ready="+autoCore.IsReadyToFire()+" next="+autoCore.GetNextAttackAllowedTime()+" now="+Time())
    PilotBecomesTitan(player,npc)
    FDCommand_Check(player.GetOffhandWeapon(OFFHAND_EQUIPMENT)==autoCore && !("fdrlAIDisabled" in autoCore.s),"embark releases the same Core's AI restriction")
    FDCommand_Check(player.GetTitanSoul().GetNextCoreChargeAvailable()==0.0,"embark repair grants no Core charge")
    print("[FD-COMMAND] TRANSFER same Core="+(player.GetOffhandWeapon(OFFHAND_EQUIPMENT)==autoCore)+" marker="+("fdrlAIDisabled" in autoCore.s?string(autoCore.s.fdrlAIDisabled):"missing"))
    wait 3.0
    float deadline=Time()+8.0
    while((player.ContextAction_IsActive() || player.GetParent()!=null) && Time()<deadline) wait 0.1
    FDCommand_Check(player.IsTitan() && FDRL_TitanType(player)=="northstar","native Northstar ready")
    FDRL_Apply(player)
    entity core=player.GetOffhandWeapon(OFFHAND_EQUIPMENT)
    FDRL_PushUI(player,"update")
    wait 0.3
    ServerToClientStringCommand(player,"fd_command_dash_hud titan")
    bool allFired=true
    foreach(string context in ["ground","ground-again","hover","augmented","evolution"])
    {
        if(context=="hover" || context=="augmented" || context=="evolution")
        {
            entity old=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
            DispatchSpawn(old); TitanBecomesPilot(player,old); wait 1.0; old.Destroy()
            entity fresh=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,origin,<0,0,0>)
            DispatchSpawn(fresh); PilotBecomesTitan(player,fresh); wait 3.0
            while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
            FDRL_Apply(player); core=player.GetOffhandWeapon(OFFHAND_EQUIPMENT)
        }
        if(context=="augmented")
        {
            run.shared.augments=["extended_operation","core_guard","overdrive","encore"]
            FDRL_SyncBuilds(run); FDRL_Apply(player)
        }
        if(context=="evolution")
        {
            run.shared.augments=[]
            if(!("evolutions" in run.shared)) run.shared.evolutions <- []
            run.shared.evolutions.append("flight_clusters")
            FDRL_SyncBuilds(run); FDRL_Apply(player)
            FDCommand_Check(FDRL_EvolutionHas(player,"flight_clusters"),"Cluster Flight Core Evolution owned")
        }
        FDCommand_FlightArena(player)
        wait 0.3
        SoulTitanCore_SetNextAvailableTime(player.GetTitanSoul(),1.0)
        wait 0.3
        if(context=="hover")
        {
            ServerToClientStringCommand(player,"fd_command_core hover")
            wait 0.5
            FDCommand_Check(fabs(float(player.kv.gravity))<0.01,"native VTOL before Flight Core")
        }
        print("[FD-COMMAND] Flight "+context+" ammo="+core.GetWeaponPrimaryClipCount()+" available="+CheckCoreAvailable(core)+" parent="+player.GetParent()+" ready="+core.IsReadyToFire()+" next="+core.GetNextAttackAllowedTime()+" now="+Time()+" lock="+player.IsWeaponDisabled())
        ServerToClientStringCommand(player,"fd_command_core start "+context)
        deadline=Time()+(GetConVarBool("fd_command_core_key") && context=="ground"?180.0:5.0)
        while(!IsTitanCoreFiring(player) && Time()<deadline) wait 0.05
        FDCommand_Check(IsTitanCoreFiring(player),"Flight Core starts through native input "+context)
        float deployDeadline=Time()+3.5
        while(Time()<deployDeadline)
        {
            entity active=player.GetActiveWeapon()
            if(IsValid(active) && active.GetWeaponClassName()=="mp_titanweapon_flightcore_rockets" && Time()>=active.GetNextAttackAllowedTime()+0.05) break
            wait 0.05
        }
        print("[FD-COMMAND] Core inventory "+context+" rockets="+HasWeapon(player,"mp_titanweapon_flightcore_rockets")+" flags="+EncodeJSON({active=player.GetTitanSoul().s.fdrlCoreActive,started=player.GetTitanSoul().s.fdrlCoreStarted}))
        print("[FD-COMMAND] Core phase "+context+" active="+(IsValid(player.GetActiveWeapon())?player.GetActiveWeapon().GetWeaponClassName():"null")+" firing="+IsTitanCoreFiring(player)+" started="+player.GetTitanSoul().GetCoreChargeStartTime()+" expires="+player.GetTitanSoul().GetCoreChargeExpireTime()+" now="+Time())
        FDCommand_Check(IsValid(player.GetActiveWeapon()) && player.GetActiveWeapon().GetWeaponClassName()=="mp_titanweapon_flightcore_rockets","Flight Core equips native rockets "+context)
        entity rockets=player.GetActiveWeapon()
        print("[FD-COMMAND] SERVER fire ready="+rockets.IsReadyToFire()+" coreammo="+core.GetWeaponPrimaryClipCount()+" offhandStack="+player.p.disableOffhandWeaponsStackCount+" nextAttack="+rockets.GetNextAttackAllowedTime()+" now="+Time()+" context="+player.ContextAction_IsActive()+" offhand="+player.IsUsingOffhandWeapon())
        int beforeRockets="fdrlTestFlightRockets" in player.s?expect int(player.s.fdrlTestFlightRockets):0
        ServerToClientStringCommand(player,"fd_command_core fire")
        float fireDeadline=Time()+3.0
        while(Time()<fireDeadline && (!("fdrlTestFlightRockets" in player.s) || player.s.fdrlTestFlightRockets<=beforeRockets)) wait 0.05
        bool fired="fdrlTestFlightRockets" in player.s && player.s.fdrlTestFlightRockets>beforeRockets
        allFired=allFired && fired
        print("[FD-COMMAND] FIRE RESULT "+context+" fired="+fired+" next="+rockets.GetNextAttackAllowedTime()+" now="+Time())
        if(context=="evolution") waitthread FDCommand_EvolutionFlight(player)
        deadline=Time()+25.0
        while(FDRL_CoreControlsWeapons(player) && Time()<deadline) wait 0.1
        FDCommand_Check(!FDRL_CoreControlsWeapons(player) && player.GetParent()==null,"Flight Core ends and releases movement "+context)
        wait 1.0
    }
    FDCommand_Check(allFired,"all Flight Core contexts create native rockets")
    // An idle Auto-Titan holds Core use disabled before the Pilot takes over.
    entity old=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
    DispatchSpawn(old); TitanBecomesPilot(player,old); wait 1.0; old.Destroy()
    entity monarch=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist("vanguard"),origin,<0,0,0>)
    DispatchSpawn(monarch)
    SoulTitanCore_SetNextAvailableTime(monarch.GetTitanSoul(),0.0)
    FDRL_TitanAI_Attach(monarch)
    wait 1.2
    PilotBecomesTitan(player,monarch)
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    FDRL_Apply(player)
    SoulTitanCore_SetNextAvailableTime(player.GetTitanSoul(),1.0)
    wait 0.3
    int upgrades=expect int(run.monarch.count)
    ServerToClientStringCommand(player,"fd_command_core start monarch")
    deadline=Time()+(GetConVarBool("fd_command_core_key")?180.0:5.0)
    while(run.monarch.count==upgrades && Time()<deadline) wait 0.05
    FDCommand_Check(run.monarch.count>upgrades,"Monarch Core activates after idle Auto-Titan embark")
    fdCommandFlightComplete=true
}
table<entity,table> fdCommandRoninHits
void function FDCommand_ServerInit()
{
    if(GAMETYPE!="fd") return
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddPostDamageCallback("npc_titan",void function(entity victim,var info)
    {
        entity attacker=DamageInfo_GetAttacker(info)
        if(!(attacker in fdCommandRoninHits) || DamageInfo_GetDamage(info)<=0) return
        if(DamageInfo_GetCustomDamageType(info)&DF_MELEE) fdCommandRoninHits[attacker].melee++
        if(DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId.mp_titanweapon_leadwall) fdCommandRoninHits[attacker].gun++
    })
    AddCallback_EntitiesDidLoad(void function() { thread FDCommand_Run() })
}
table function FDCommand_RoninLane(float distance)
{
    foreach(entity point in GetEntArrayByClass_Expensive("info_spawnpoint_titan"))
    {
        vector ornull start=NavMesh_ClampPointForHullWithExtents(point.GetOrigin(),HULL_TITAN,<320,320,512>)
        if(start==null) continue
        vector origin=expect vector(start)
        for(int heading=0;heading<360;heading+=15)
        {
            vector direction=AnglesToForward(<0,float(heading),0>)
            vector ornull finish=NavMesh_ClampPointForHullWithExtents(origin+direction*distance,HULL_TITAN,<128,128,256>)
            if(finish==null || fabs(expect vector(finish).z-origin.z)>20.0) continue
            bool clear=true
            foreach(vector offset in [<0,0,32>,<0,0,180>,<0,0,350>])
            {
                TraceResults ray=TraceLine(origin+offset,expect vector(finish)+offset,[],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
                if(ray.startSolid || ray.fraction<0.999) { clear=false; break }
            }
            if(clear) return {origin=origin,target=expect vector(finish),direction=direction}
        }
    }
    throw "No flat clear Ronin combat lane"
    unreachable
}
void function FDCommand_PersonalRonin(entity player,entity titan,array<entity> created)
{
    titan.DisableNPCFlag(NPC_IGNORE_ALL)
    TakePassive(titan.GetTitanSoul(),ePassives.PAS_ENHANCED_TITAN_AI)
    foreach(int mode in [eNPCTitanMode.STAY,eNPCTitanMode.FOLLOW])
    {
        player.SetPetTitanMode(mode)
        fdCommandRoninHits[titan] <- {melee=0,gun=0}
        SoulTitanCore_SetNextAvailableTime(titan.GetTitanSoul(),0.0)
        float distance=mode==eNPCTitanMode.STAY?180.0:850.0
        table lane=FDCommand_RoninLane(distance)
        vector origin=expect vector(lane.origin)
        titan.SetOrigin(origin)
        titan.SetAngles(VectorToAngles(expect vector(lane.direction)))
        player.SetOrigin(origin+AnglesToRight(titan.GetAngles())*250.0+<0,0,30>)
        entity target=CreateNPCTitan("titan_atlas_tracker",TEAM_IMC,expect vector(lane.target),<0,180,0>)
        created.append(target)
        DispatchSpawn(target)
        TakeAllWeapons(target)
        target.EnableNPCFlag(NPC_IGNORE_ALL)
        target.SetNPCMoveSpeedScale(0.01)
        target.SetMaxHealth(100000)
        target.SetHealth(100000)
        target.GetTitanSoul().SetShieldHealth(0)
        titan.SetEnemy(target)
        titan.LockEnemy(target)
        float deadline=Time()+20.0
        while(Time()<deadline && (mode==eNPCTitanMode.STAY?fdCommandRoninHits[titan].melee==0:fdCommandRoninHits[titan].gun==0)) wait 0.1
        print("[FD-COMMAND] personal Ronin probe mode="+mode+" range="+Distance(titan.GetOrigin(),target.GetOrigin())+" visible="+titan.CanSee(target)+" gun="+titan.GetActiveWeapon().GetWeaponClassName())
        FDCommand_Check(mode==eNPCTitanMode.STAY?fdCommandRoninHits[titan].melee>0:fdCommandRoninHits[titan].gun>0,
            mode==eNPCTitanMode.STAY?"personal Ronin Guard actual sword hit":"personal Ronin Follow actual Leadwall hit")
        target.Destroy()
        wait 0.5
    }
}
void function FDCommand_Run()
{
    array<entity> created
    try
    {
        float deadline=Time()+100.0
        while((GetGameState()!=eGameState.Playing || !GetPlayerArrayOfTeam(TEAM_MILITIA).len()) && Time()<deadline) wait 0.1
        FDCommand_Check(GetGameState()==eGameState.Playing,"Playing reached")
        entity player=GetPlayerArrayOfTeam(TEAM_MILITIA)[0]
        int expectedWave=GetConVarBool("fd_command_fast")?4:0
        while((!IsAlive(player) || FDRL_Run(player)==null || FDRL_Run(player).prepared!=expectedWave) && Time()<deadline) wait 0.1
        var run=FDRL_Run(player)
        FDCommand_Check(run!=null && run.prepared==expectedWave && NSIsPlayerLocalPlayer(player),"host and selected wave")
        FDCommand_Check(GetConVarBool("fd_command_fast")?GetPlayerMoney(player)==5000:GetPlayerMoney(player)==500 && run.initialCoins,"initial/test budget correct")
        int cash=GetPlayerMoney(player)
        FDRL_InitialCoins(player,0)
        FDCommand_Check(GetPlayerMoney(player)==cash,"initial grant cannot repeat")
        array rows=FDTitanTeam_Status()
        FDCommand_Check(rows.len()==3,"three shared slots")
        for(int i=0;i<3;i++) FDCommand_Check(!rows[i].called && rows[i].maximum==0,"no automatic initial drop "+i)
        FDCommand_Check(!FDTitanTeam_Command(player,0,0,"call","-"),"server requires chassis and Kit")
        FDCommand_Check(!FDTitanTeam_Command(player,3,0,"chassis","ion"),"server rejects fourth slot")
        FDCommand_Check(!FDTitanTeam_Command(player,0,999,"chassis","ion"),"server rejects stale revision")
        // Component test bypasses the reward gate; reward acquisition is not
        // claimed as tested here and is covered by the separate reward fixtures.
        run.claimed=run.prepared
        run.reward.active=false
        FDRL_PushUI(player,"chosen")
        SetConVarInt("fd_command_stage",1)
        deadline=Time()+60.0
        while(GetConVarInt("fd_command_stage")!=2 && Time()<deadline) wait 0.1
        FDCommand_Check(GetConVarInt("fd_command_stage")==2,"menu selected and called first slot")
        deadline=Time()+30.0
        while(FDTitanTeam_Status()[0].maximum==0 && Time()<deadline) wait 0.1
        rows=FDTitanTeam_Status()
        FDCommand_Check(rows[0].called && rows[0].maximum>0 && !rows[1].called && !rows[2].called,"only requested slot deployed")
        FDCommand_Check(!FDTitanTeam_Command(player,0,expect int(rows[0].revision),"call","-"),"duplicate call rejected")
        foreach(int i in [1,2])
        {
            FDCommand_Check(FDTitanTeam_Command(player,i,expect int(FDTitanTeam_Status()[i].revision),"chassis","ion"),"repeat chassis allowed")
            FDCommand_Check(FDTitanTeam_Command(player,i,expect int(FDTitanTeam_Status()[i].revision),"kit","arc"),"repeat Kit allowed")
        }
        FDCommand_Check(FDTitanTeam_Command(player,0,expect int(FDTitanTeam_Status()[0].revision),"order","attack"),"live Attack order accepted")
        wait 0.3
        FDCommand_Check(FDTitanTeam_Status()[0].order=="attack","Attack order visible in snapshot")
        entity ordered=null
        foreach(entity npc in GetNPCArrayOfTeam(TEAM_MILITIA))
            if(npc.GetTargetName()=="fd_friendly_npc_titan" && npc.GetTitle()==FDTitanTeam_Status()[0].name) ordered=npc
        FDCommand_Check(IsValid(ordered),"live ordered Titan found")
        deadline=Time()+12.0
        while(ordered.e.isHotDropping && Time()<deadline) wait 0.1
        int healthBefore=ordered.GetHealth()
        int goalsBefore="fdrlTestAssaultCount" in ordered.s?expect int(ordered.s.fdrlTestAssaultCount):0
        FDCommand_Check(FDTitanTeam_Command(player,0,expect int(FDTitanTeam_Status()[0].revision),"order","defend"),"live Defend order accepted")
        wait 0.1
        entity harvester=GetGlobalNetEnt("FD_activeHarvester")
        FDCommand_Check(ordered.s.fdrlTestAssaultCount>goalsBefore && FDTitanTeam_ClearOfHarvester(expect vector(ordered.s.fdrlTestAssaultGoal)),
            "Defend replaces native movement goal immediately")
        FDCommand_Check(IsAlive(ordered) && ordered.GetHealth()==healthBefore,"order retains the same living body and health")
        FDCommand_Check(FDTitanTeam_Command(player,0,expect int(FDTitanTeam_Status()[0].revision),"order","attack"),"live Attack immediately replaces Defend")
        FDCommand_Check(!FDTitanTeam_Command(player,0,expect int(FDTitanTeam_Status()[0].revision),"order","invalid"),"invalid order rejected")
        table snapshot=FDTitanTeam_Capture()
        table invalidOrder=clone expect table(snapshot.slots[0]); invalidOrder.order="invalid"
        FDCommand_Check(!FDTitanTeam_CommandValid(invalidOrder),"checkpoint rejects an invalid order")
        table legacyOrder=clone expect table(snapshot.slots[0]); delete legacyOrder.order
        FDCommand_Check(FDTitanTeam_CommandValid(legacyOrder),"legacy checkpoint without an order remains valid")
        FDCommand_Check(FDTitanTeam_CommandValid(expect table(snapshot.slots[0])) && FDTitanTeam_CommandValid(expect table(snapshot.slots[1])),"command checkpoint slots valid")
        FDTitanTeam_Restore(snapshot)
        FDCommand_Check(FDTitanTeam_Status()[0].order=="attack","Attack order survives checkpoint restore")
        rows=FDTitanTeam_Status()
        FDCommand_Check(rows[0].maximum>0 && !rows[1].called && !rows[2].called,"restore preserves never-called slots")
        FDCommand_Check(rows[0].activeKit=="arc","restore retains active Kit")
        run.pilotAugments.append("pilot_dash")
        run.pilotAugments.append("soft_landing")
        run.pilotAugments.append("titanless")
        run.titanless=true
        FDRL_Apply(player)
        wait 0.6
        FDRL_PushUI(player,"update")
        wait 0.5
        ServerToClientStringCommand(player,"fd_command_dash_hud pilot")
        wait 0.3
        FDCommand_Check(player.GetPlayerSettingsMods().contains("fdrl_pilot_dash"),"Pilot Dash native settings active")
        FDCommand_Check(fabs(FDRL_Number(GetSettingsForPlayer_DodgeTable(player).dodgePowerDrain)-50.0)<0.01,"two native dash charges")
        // Keep the short two-dash check away from the uneven Pilot spawn slope.
        player.SetOrigin(GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()+<0,0,500>)
        player.SetVelocity(<0,0,0>)
        player.SnapEyeAngles(<0,0,0>)
        wait 0.2
        player.Server_SetDodgePower(100.0)
        vector before=player.GetOrigin()
        ServerToClientStringCommand(player,"fd_command_verify_dash")
        wait 0.6
        FDCommand_Check(player.GetDodgePower()<75.0,"real native dash input spends charge")
        FDCommand_Check(Distance(player.GetOrigin(),before)>30.0,"real native dash moves Pilot")
        print("[FD-COMMAND] dash first server power="+player.GetDodgePower()+" origin="+player.GetOrigin())
        ServerToClientStringCommand(player,"fd_command_verify_dash")
        wait 0.6
        print("[FD-COMMAND] dash second server power="+player.GetDodgePower()+" origin="+player.GetOrigin())
        FDCommand_Check(player.GetDodgePower()<25.0,"second dash spends the other charge")
        float drained=player.GetDodgePower()
        ServerToClientStringCommand(player,"fd_command_verify_dash")
        wait 0.6
        FDCommand_Check("fdrlTestDashSounds" in player.s && player.s.fdrlTestDashSounds==2 && DoesAliasExist("Jumpjet_Jet_Start_1P"),"two successful dashes play Pilot jump-jet sound; empty dash stays silent")
        FDCommand_Check(player.GetDodgePower()>=drained,"third dash cannot spend an empty charge")
        float recharging=player.GetDodgePower()
        wait 1.0
        FDCommand_Check(fabs(player.GetDodgePower()-recharging-100.0/14.0)<1.0,"native recharge is seven seconds per charge")
        player.SetPowerRegenRateScale(2.0)
        FDRL_Apply(player)
        recharging=player.GetDodgePower()
        wait 1.0
        FDCommand_Check(fabs(player.GetDodgePower()-recharging-100.0/14.0)<1.0,"Pilot Dash clears inherited Titan recharge scaling")
        run.pilotDashPower <- 13.0
        player.Server_SetDodgePower(95.0)
        FDRL_PilotDashRestore(player)
        FDRL_Apply(player)
        FDCommand_Check(player.GetDodgePower()<15.0,"restored Pilot Dash power survives Apply without a refill")
        player.Server_SetDodgePower(100.0)
        before=player.GetOrigin()
        ServerToClientStringCommand(player,"fd_command_verify_dash forwardless")
        wait 0.6
        FDCommand_Check(player.GetDodgePower()<75.0 && Distance(player.GetOrigin(),before)>30.0,"Pilot Dash falls back to forward without movement input")
        FDCommand_Check(fabs(float(player.kv.airSpeed)-FDRL_Number(player.GetPlayerSettingsField("airSpeed"))*1.25)<0.1,"Air Control air speed is 25 percent higher")
        for(int rank=1;rank<=5;rank++)
        {
            run.shared.ranks.sprint=rank; FDRL_Apply(player)
            FDCommand_Check(player.GetPlayerSettingsMods().contains("fdrl_sprint_"+rank),"wallrun rank modifier installed "+rank)
        }
        run.shared.ranks.sprint=0; FDRL_Apply(player)
        wait 0.3
        FDCommand_Check(fabs(float(player.kv.airAcceleration)-FDRL_Number(player.GetPlayerSettingsField("airAcceleration"))*2.5)<0.1,"Air Control 2.5x acceleration")
        entity gun=player.GetMainWeapons()[0]
        FDCommand_Check(gun.HasMod("fdrl_wingman_ap"),"Wingman armor-round mod")
        entity armorProbe=CreateWeaponEntityByName(gun.GetWeaponClassName(),player.EyePosition()+<0,0,100>,<0,0,0>)
        armorProbe.AllowUse(false)
        armorProbe.SetMods(GetWeaponBurnMods(gun.GetWeaponClassName()))
        float armorBaseline=float(armorProbe.GetWeaponSettingInt(eWeaponVar.damage_near_value_titanarmor))
        armorProbe.Destroy()
        FDCommand_Check(armorBaseline>0 && fabs(float(gun.GetWeaponSettingInt(eWeaponVar.damage_near_value_titanarmor))-armorBaseline*0.25)<=1.0,"Wingman native armor damage is 25 percent of Amped baseline")
        entity tactical=player.GetOffhandWeapon(OFFHAND_LEFT)
        FDCommand_Check(tactical.HasMod("fdrl_wingman_capacity"),"Wingman extra tactical capacity")
        FDCommand_Check(PlayerEarnMeter_GetMode(player)!=eEarnMeterMode.DISABLED,"Wingman retains Titan meter")
        PilotLoadoutDef loadout=GetActivePilotLoadout(player)
        loadout.weapon3="mp_weapon_lmg"
        GivePilotLoadout(player,loadout)
        FDRL_Apply(player)
        bool secondary=false
        foreach(entity carried in player.GetMainWeapons()) if(carried.GetWeaponClassName()=="mp_weapon_lmg") secondary=true
        FDCommand_Check(secondary,"native loadout equips a primary gun in backup")
        FDCommand_Check(!IsValueValidForLoadoutTypeIndexAndProperty("pilot",0,"secondary","mp_weapon_lmg","mp_weapon_lmg",player),"secondary rejects a primary gun")
        FDCommand_Check(IsValueValidForLoadoutTypeIndexAndProperty("pilot",0,"weapon3","mp_weapon_lmg","mp_weapon_lmg",player),"backup primary-gun server validation")
        SetPersistentLoadoutValue(player,"pilot",0,"weapon3","mp_weapon_lmg")
        FDCommand_Check(GetPersistentLoadoutValue(player,"pilot",0,"weapon3")=="mp_weapon_lmg","backup primary-gun persistence round trip")
        player.SetPersistentVar("pilotLoadouts[0].secondary","mp_weapon_lmg")
        player.SetPersistentVar("pilotLoadouts[0].secondaryMod1","fast_reload")
        player.SetPersistentVar("pilotLoadouts[0].weapon3","mp_weapon_semipistol")
        player.SetPersistentVar("pilotLoadouts[0].weapon3Mod1","")
        FDRL_MigratePilotBackup(player,0)
        FDCommand_Check(player.GetPersistentVar("pilotLoadouts[0].weapon3")=="mp_weapon_lmg" && player.GetPersistentVar("pilotLoadouts[0].weapon3Mod1")=="fast_reload" && player.GetPersistentVar("pilotLoadouts[0].secondary")=="mp_weapon_semipistol","wrong-slot save migrates both guns and their mods")
        FDRL_MigratePilotBackup(player,0)
        FDCommand_Check(player.GetPersistentVar("pilotLoadouts[0].weapon3")=="mp_weapon_lmg","backup migration is idempotent")
        frameworkPersistentTitanLoadout ronin=FDFW_DefaultLoadout(GetConVarBool("fd_command_own_rodeo")?"ronin":"ion")
        vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        player.SetOrigin(origin+<0,-300,0>)
        player.SetPetTitanMode(eNPCTitanMode.STAY)
        entity pet=CreateAutoTitanForPlayer_FromTitanLoadout(player,ronin.loadout,origin,<0,0,0>)
        created.append(pet)
        DispatchSpawn(pet)
        FDRL_TitanAI_Attach(pet)
        FDRL_Apply(player)
        FDCommand_Check(IsAlive(pet) && player.GetPetTitan()==pet,"Wingman keeps a living personal Auto-Titan")
        FDCommand_Check(!PlayerCanEmbarkIntoTitan(player,pet),"Wingman denies cockpit embark")
        if(!GetConVarBool("fd_command_own_rodeo"))
        {
            // The mount fixture covers a normal shared friendly. Own-Titan
            // mount is a separate native diagnostic, with no forced attachment.
            pet.Destroy()
            pet=FDTitanTeam_CreateNPC(FDTitanGuard_Preset("ion"),origin,<0,0,0>,"Wingman ride test",false)
            created.append(pet)
        }
        EnableTitanRodeo(pet)
        pet.EnableNPCFlag(NPC_IGNORE_ALL)
        pet.SetInvulnerable()
        pet.SetNPCMoveSpeedScale(0.01)
        wait 1.0
        print("[FD-COMMAND] own rodeo valid="+IsValidTitanRodeoTarget(player,pet)+" hotdrop="+pet.e.isHotDropping+" hotDropPlayer="+("hotDropPlayer" in pet.s)+" slot="+GetAvailableRodeoSlot(pet)+" titan="+pet.GetOrigin()+" player="+player.GetOrigin())
        entity soul=pet.GetTitanSoul()
        soul.SetShieldHealth(0)
        ServerToClientStringCommand(player,"fd_command_verify_rodeo hold")
        wait 0.3
        int attach=pet.LookupAttachment("hijack")
        player.SnapEyeAngles(<85,0,0>)
        player.SetOrigin(pet.GetAttachmentOrigin(attach)+<0,0,180>)
        player.SetVelocity(<0,0,-200>)
        deadline=Time()+12.0
        while(GetFriendlyTitanBeingRodeoed(player)!=pet && Time()<deadline) WaitFrame()
        print("[FD-COMMAND] mount result player="+player.GetOrigin()+" titan="+pet.GetOrigin()+" use="+player.IsInputCommandHeld(IN_USE)+" target="+CodeCallback_IsValidRodeoTarget(player,pet))
        FDCommand_Check(GetFriendlyTitanBeingRodeoed(player)==pet,GetConVarBool("fd_command_own_rodeo")?"Wingman can rodeo its own Auto-Titan":"Wingman can rodeo a shared friendly Titan")
        if(GetConVarBool("fd_command_own_rodeo")) FDCommand_Check(player.GetPetTitan()==pet && GetPetTitanOwner(pet)==player,"own rodeo retains native pet ownership")
        ServerToClientStringCommand(player,"fd_command_verify_rodeo release")
        int shields=soul.GetShieldHealth()
        wait 3.0
        FDCommand_Check(player.GetParent()==pet && !player.IsWeaponDisabled(),"native friendly rodeo completes its armed climb")
        FDCommand_Check(soul.GetShieldHealth()>shields,"friendly rodeo regenerates Titan shields")
        ServerToClientStringCommand(player,"fd_command_verify_rodeo jump")
        deadline=Time()+5.0
        while((Rodeo_IsAttached(player) || GetFriendlyTitanBeingRodeoed(player)!=null || player.GetParent()!=null) && Time()<deadline) WaitFrame()
        FDCommand_Check(!Rodeo_IsAttached(player) && GetFriendlyTitanBeingRodeoed(player)==null && player.GetParent()==null,"Wingman rodeo detaches normally")
        if(GetConVarBool("fd_command_own_rodeo")) waitthread FDCommand_PersonalRonin(player,pet,created)
        entity target=CreateNPCTitan("titan_atlas_tracker",TEAM_IMC,origin+<1000,0,0>,<0,180,0>)
        created.append(target)
        DispatchSpawn(target)
        TakeAllWeapons(target)
        target.GetTitanSoul().SetShieldHealth(0)
        gun=player.GetMainWeapons()[0]
        target.TakeDamage(100,player,gun,{weapon=gun,scriptType=DF_EXPLOSION,damageSourceId=eDamageSourceId.mp_weapon_frag_grenade})
        FDCommand_Check(StatusEffect_Get(target,eStatusEffect.move_slow)>0.7 && "fdrlWingmanStaggerReady" in target.s,"Wingman grenade damage applies native slow and immunity")
        float immuneUntil=FDRL_Number(target.s.fdrlWingmanStaggerReady)
        target.TakeDamage(100,player,gun,{weapon=gun,scriptType=DF_EXPLOSION,damageSourceId=eDamageSourceId.mp_weapon_frag_grenade})
        FDCommand_Check(FDRL_Number(target.s.fdrlWingmanStaggerReady)==immuneUntil,"Wingman repeated grenade damage respects target immunity")
        FDCommand_Check(FDRL_ValidateRunSnapshot(FDRL_PlayerCheckpoint(player).run),"new Pilot state validates for saving")
        waitthread FDCommand_FlightCore(player)
        FDCommand_Check(fdCommandFlightComplete,"Flight Core regression completed")
        print("[FD-COMMAND] PASS SERVER finished")
    }
    catch(ex) { print("[FD-COMMAND] FAIL SERVER "+ex) }
    foreach(entity npc in created) if(IsValid(npc)) npc.Destroy()
    wait 0.5
    ServerCommand("quit")
}
#endif
