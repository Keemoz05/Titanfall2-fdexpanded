untyped
globalize_all_functions

void function FDCommand_Check(var ok,string message)
{
    if(!ok) throw message
    print("[FD-COMMAND] PASS "+message)
}
#if UI
bool fdFriendlyStarted=false
void function FDCommand_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDFriendly_Start() })
}
void function FDFriendly_Start()
{
    if(fdFriendlyStarted) return
    fdFriendlyStarted=true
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
        SetConVarString("fd_solo_map",GetConVarString("fd_command_map"))
        SetConVarString("fd_solo_playlist","fd_easy")
        thread FDFriendly_Menu()
        ClientCommand("fd_test_run")
        print("[FD-COMMAND] PASS UI friendly launch")
    }
    catch(ex) { print("[FD-COMMAND] FAIL UI "+ex); ClientCommand("quit") }
}
void function FDFriendly_Menu()
{
    try
    {
        float deadline=Time()+120.0
        while(GetConVarInt("fd_command_stage")!=1 && Time()<deadline) wait 0.1
        FDCommand_Check(GetConVarInt("fd_command_stage")==1,"UI test stage ready")
        CloseAllDialogs(); CloseAllInGameMenus()
        FDRL_CommandToggle()
        deadline=Time()+10.0
        while(!FDRL_CommandVisible() && Time()<deadline) wait 0.1
        FDCommand_Check(FDRL_CommandVisible(),"UI Command opened")
        var menu=GetMenu("FDRLCommandMenu")
        for(int i=0;i<3;i++) FDCommand_Check(!Hud_IsVisible(Hud_GetChild(menu,"order"+i+"Text")),"UI redundant order label removed "+i)
        FDCommand_Check(!Hud_IsEnabled(Hud_GetChild(menu,"defend0")) && Hud_IsEnabled(Hud_GetChild(menu,"attack0")),"UI selected Defend and separate actions retained")
        FDRL_CommandPaint("chassis0",false)
        FDCommand_Check(!Hud_IsVisible(Hud_GetChild(menu,"CommandTip")),"UI hides idle tooltip")
        FDCommand_Check(Hud_GetUTF8Text(Hud_GetChild(menu,"KitDescription0")).find("electric field")!=null && Hud_IsVisible(Hud_GetChild(menu,"KitDescription0")),"UI Kit description visible without focus")
        FDRL_CommandClick(0,"attack")
        deadline=Time()+5.0
        while(FDRL_CommandTestState().command.rows[0].order!="attack" && Time()<deadline) wait 0.1
        FDCommand_Check(!Hud_IsVisible(Hud_GetChild(menu,"order0Text")) && !Hud_IsEnabled(Hud_GetChild(menu,"attack0")),"UI explicit Attack acknowledged without redundant label")
        FDRL_CommandClick(0,"defend")
        deadline=Time()+5.0
        while(FDRL_CommandTestState().command.rows[0].order!="defend" && Time()<deadline) wait 0.1
        FDRL_CommandPaint("kit0",true)
        FDCommand_Check(Hud_IsVisible(Hud_GetChild(menu,"CommandTip")) && Hud_GetUTF8Text(Hud_GetChild(menu,"CommandTip")).find("next Titan drop")!=null,"UI explains when Kit changes apply")
        table preview=clone FDRL_CommandTestState()
        preview.mortarOwned=true
        FDRL_CommandUIState(preview)
        FDRL_CommandBuyUnit("mortar_hunter")
        FDCommand_Check(Hud_IsEnabled(Hud_GetChild(menu,"Drones")) && !IsDialog(uiGlobal.activeMenu),"UI owned drones can show repair help without a purchase")
        FDRL_CommandInfantryOrder("attack")
        deadline=Time()+5.0
        while(FDRL_CommandTestState().command.infantryOrder!="attack" && Time()<deadline) wait 0.1
        FDCommand_Check(FDRL_CommandTestState().command.infantryOrder=="attack" && Hud_GetUTF8Text(Hud_GetChild(menu,"InfantryAttackText"))=="[X] ATTACK","UI infantry Attack acknowledged")
        FDRL_CommandInfantryOrder("defend")
        deadline=Time()+5.0
        while(FDRL_CommandTestState().command.infantryOrder!="defend" && Time()<deadline) wait 0.1
        FDCommand_Check(FDRL_CommandTestState().command.infantryOrder=="defend","UI infantry Defend acknowledged")
        preview=DecodeJSON(EncodeJSON(FDRL_CommandTestState()),true)
        preview.command.rows[2].called=false
        preview.command.rows[2].maximum=0
        preview.command.rows[2].kit="tether"
        // Team Titan price rises 400 > 800 > 1200 with each Titan already bought.
        int titanPrice=FDRL_CommandTitanPrice(FDRL_CommandTitansBought(expect table(preview.command)))
        FDCommand_Check(FDRL_CommandTitanPrice(0)==400 && FDRL_CommandTitanPrice(1)==800 && FDRL_CommandTitanPrice(2)==1200,"Titan price steps are 400, 800 and 1200")
        preview.cash=titanPrice-1
        FDRL_CommandUIState(preview)
        FDCommand_Check(!Hud_IsEnabled(Hud_GetChild(menu,"call2")) && Hud_GetUTF8Text(Hud_GetChild(menu,"call2Text"))=="BUY TITAN - "+titanPrice,"UI displays the stepped price and disables unaffordable purchase")
        preview.cash=titanPrice
        FDRL_CommandUIState(preview)
        FDCommand_Check(Hud_IsEnabled(Hud_GetChild(menu,"call2")),"UI enables affordable reserve Titan")
        ClientCommand("jpeg fd_command_"+GetConVarString("fd_command_label")+"-command")
        wait 0.5
        CloseActiveMenu()
        SetConVarInt("fd_command_stage",2)
        print("[FD-COMMAND] PASS UI friendly controls")
    }
    catch(ex) { print("[FD-COMMAND] FAIL UI "+ex); SetConVarInt("fd_command_stage",-1) }
}
#endif
#if CLIENT
void function FDCommand_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_friendly_fire",void function(array<string> args)
    {
        RunUIScript("CloseAllDialogs")
        RunUIScript("CloseAllInGameMenus")
        GetLocalClientPlayer().ClientCommand(args[0]=="start"?"+attack":"-attack")
        if(args[0]=="prepare") GetLocalClientPlayer().ClientCommand("+zoom")
        if(args[0]=="stop") GetLocalClientPlayer().ClientCommand("-zoom")
    })
    print("[FD-COMMAND] PASS CLIENT friendly compile")
}
#endif
#if SERVER
void function FDFriendly_PinActors(array<entity> bodies,array<vector> anchors,table state)
{
    while(state.active)
    {
        foreach(int i,entity body in bodies)
            if(IsValid(body)) { body.SetOrigin(anchors[i]); body.SetVelocity(<0,0,0>) }
        WaitFrame()
    }
}

void function FDFriendly_DomeShots(entity player)
{
    vector inside=<0,0,0>
    vector outside=<0,0,0>
    bool found=false
    foreach(entity spawn in GetEntArrayByClass_Expensive("info_spawnpoint_titan"))
    {
        if(found) break
        vector ornull first=NavMesh_ClampPointForHullWithExtents(spawn.GetOrigin(),HULL_HUMAN,<128,128,256>)
        if(first==null || !FDRL_InfantryClearOfHarvester(expect vector(first),100.0)) continue
        vector firstPoint=expect vector(first)
        for(int i=0;i<8;i++)
        {
            vector ornull second=NavMesh_ClampPointForHullWithExtents(expect vector(first)+AnglesToForward(<0,float(i)*45.0,0>)*1000.0,HULL_HUMAN,<128,128,128>)
            if(second==null) continue
            vector secondPoint=expect vector(second)
            if(fabs(firstPoint.z-secondPoint.z)>64.0) continue
            TraceResults ray=TraceLine(expect vector(first)+<0,0,60>,expect vector(second)+<0,0,60>,[],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
            if(ray.startSolid || ray.fraction<0.999) continue
            TraceResults lane=TraceHull(firstPoint+<0,0,80>,secondPoint+<0,0,80>,< -64,-64,-64>,<64,64,64>,[],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
            if(lane.startSolid || lane.allSolid || lane.fraction<0.999) continue
            inside=expect vector(first); outside=expect vector(second); found=true; break
        }
    }
    FDCommand_Check(found,"clear native firing lane for directional dome test")
    array<entity> bodies
    entity shield=null
    OnThreadEnd(void function() : (bodies,shield)
    {
        if(IsValid(shield)) DestroyBubbleShield(shield)
        foreach(entity body in bodies) if(IsValid(body)) body.Destroy()
    })
    foreach(int i,vector point in [inside,outside])
    {
        entity body=CreateNPCFromAISettings("npc_soldier",i==0?TEAM_MILITIA:TEAM_IMC,point,<0,0,0>)
        SetSpawnOption_Weapon(body,"mp_weapon_fd_support_rifle")
        DispatchSpawn(body)
        body.EnableNPCFlag(NPC_IGNORE_ALL | NPC_NO_PAIN | NPC_NO_GESTURE_PAIN | NPC_AIM_DIRECT_AT_ENEMY)
        body.kv.WeaponProficiency=eWeaponProficiency.PERFECT
        body.kv.AccuracyMultiplier=10.0
        body.SetAngles(VectorToAngles(i==0?outside-inside:inside-outside))
        body.SetNPCMoveSpeedScale(0.01)
        body.SetMaxHealth(10000); body.SetHealth(10000)
        bodies.append(body)
    }
    wait 0.2
    // Hold the unregistered control actors in the traced lane. Native idle
    // shuffles otherwise move their hitboxes behind the nearby wall.
    array<vector> anchors=[inside,outside]
    table pinned={active=true}
    OnThreadEnd(void function() : (pinned) { pinned.active=false })
    thread FDFriendly_PinActors(bodies,anchors,pinned)
    entity ally=bodies[0]
    entity enemy=bodies[1]
    entity allyGun=ally.GetMainWeapons()[0]
    entity enemyGun=enemy.GetMainWeapons()[0]
    // Prove the incoming trajectory hits before adding protection.
    enemyGun.FireWeaponBullet(enemy.EyePosition(),Normalize(ally.GetWorldSpaceCenter()-enemy.EyePosition()),16,DF_BULLET)
    wait 0.1
    FDCommand_Check(ally.GetHealth()<10000,"incoming native bullet hits the unshielded control")
    allyGun.FireWeaponBullet(ally.EyePosition(),Normalize(enemy.GetWorldSpaceCenter()-ally.EyePosition()),16,DF_BULLET)
    wait 0.1
    FDCommand_Check(enemy.GetHealth()<10000,"outgoing native bullet hits the unshielded control")
    table squad=expect table(fdrlInfantry.active)
    shield=FDRL_InfantryDome(squad,inside,30.0)
    entity sphere=expect entity(shield.s.fdrlAbsorber)
    print("[FD-COMMAND] dome bounds="+shield.GetBoundingMins()+" / "+shield.GetBoundingMaxs()+" radius="+sphere.kv.radius)
    wait 0.1
    int health=ally.GetHealth()
    enemyGun.FireWeaponBullet(enemy.EyePosition(),Normalize(ally.GetWorldSpaceCenter()-enemy.EyePosition()),16,DF_BULLET)
    wait 0.1
    FDCommand_Check(ally.GetHealth()==health,"engineer dome blocks a real incoming bullet")
    health=enemy.GetHealth()
    allyGun.FireWeaponBullet(ally.EyePosition(),Normalize(enemy.GetWorldSpaceCenter()-ally.EyePosition()),16,DF_BULLET)
    wait 0.1
    FDCommand_Check(enemy.GetHealth()<health,"engineer dome permits a real outward bullet")
    vector playerOrigin=player.GetOrigin()
    vector playerAngles=player.EyeAngles()
    ServerToClientStringCommand(player,"fd_friendly_fire prepare")
    TakeAllWeapons(player)
    player.GiveWeapon("mp_weapon_rspn101")
    player.SetActiveWeaponByName("mp_weapon_rspn101")
    anchors[0]=inside-Normalize(outside-inside)*120.0
    player.SetOrigin(inside)
    ServerToClientStringCommand(player,"fd_friendly_fire prepare")
    wait 1.0
    player.SnapEyeAngles(VectorToAngles(enemy.GetWorldSpaceCenter()-player.EyePosition()))
    TraceResults pilotRay=TraceLine(player.EyePosition(),enemy.GetWorldSpaceCenter(),[player,enemy],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
    print("[FD-COMMAND] Pilot ray fraction="+pilotRay.fraction+" solid="+pilotRay.startSolid+" hit="+pilotRay.hitEnt)
    FDCommand_Check(!pilotRay.startSolid && pilotRay.fraction>=0.999,"Pilot firing lane clears the other test soldier")
    sphere.Fire("Disable")
    wait 0.2
    health=enemy.GetHealth()
    ServerToClientStringCommand(player,"fd_friendly_fire prepare")
    wait 0.5
    ServerToClientStringCommand(player,"fd_friendly_fire start")
    wait 1.0
    ServerToClientStringCommand(player,"fd_friendly_fire stop")
    wait 0.1
    FDCommand_Check(enemy.GetHealth()<health,"local Pilot native-input burst hits the unshielded control")
    sphere.Fire("Enable")
    ServerToClientStringCommand(player,"fd_friendly_fire prepare")
    wait 0.5
    health=enemy.GetHealth()
    print("[FD-COMMAND] Pilot probe ready="+player.GetActiveWeapon().IsReadyToFire()+" ammo="+player.GetActiveWeapon().GetWeaponPrimaryClipCount()+" eye="+player.EyePosition()+" angles="+player.EyeAngles())
    ServerToClientStringCommand(player,"fd_friendly_fire start")
    wait 0.8
    ServerToClientStringCommand(player,"fd_friendly_fire stop")
    wait 0.1
    print("[FD-COMMAND] Pilot probe after ammo="+player.GetActiveWeapon().GetWeaponPrimaryClipCount()+" enemyHealth="+enemy.GetHealth()+" before="+health+" angles="+player.EyeAngles())
    FDCommand_Check(enemy.GetHealth()<health,"local Pilot fires outward through dome using native client input")
    player.SetOrigin(playerOrigin)
    player.SnapEyeAngles(playerAngles)
    GivePilotLoadout(player,GetActivePilotLoadout(player))
    anchors[0]=inside
    wait 0.1
    TakeAllWeapons(ally)
    TakeAllWeapons(enemy)
    ally.GiveWeapon("mp_weapon_rocket_launcher")
    enemy.GiveWeapon("mp_weapon_rocket_launcher")
    entity allyLauncher=ally.GetMainWeapons().top()
    entity enemyLauncher=enemy.GetMainWeapons().top()
    vector outward=Normalize(enemy.EyePosition()-ally.EyePosition())
    entity outgoing=allyLauncher.FireWeaponMissile(ally.EyePosition()+outward*30.0,outward,1200.0,DF_IMPACT,DF_EXPLOSION,false,PROJECTILE_NOT_PREDICTED)
    FDCommand_Check(IsValid(outgoing),"native outward rocket created")
    wait 0.35
    FDCommand_Check(IsValid(outgoing) && Distance(outgoing.GetOrigin(),sphere.GetOrigin())>float(sphere.kv.radius),"outward rocket crosses engineer dome")
    outgoing.Destroy()
    health=ally.GetHealth()
    entity incoming=enemyLauncher.FireWeaponMissile(enemy.EyePosition()-outward*30.0,-outward,1200.0,DF_IMPACT,DF_EXPLOSION,false,PROJECTILE_NOT_PREDICTED)
    FDCommand_Check(IsValid(incoming),"native incoming rocket created")
    wait 0.9
    FDCommand_Check(!IsValid(incoming) && ally.GetHealth()==health,"engineer dome absorbs incoming rocket without harming ally")
    DestroyBubbleShield(shield)
    wait 0.1
    FDCommand_Check(!IsValid(sphere),"dome cleanup removes its absorber")
    foreach(entity body in bodies) if(IsValid(body)) body.Destroy()
}

void function FDCommand_ServerInit()
{
    if(GAMETYPE=="fd") AddCallback_EntitiesDidLoad(void function() { thread FDFriendly_Run() })
}
void function FDFriendly_Ordnance(entity player)
{
    var run=FDRL_Run(player)
    int cases=0
    foreach(bool wingman in [false,true])
    {
        run.titanless=wingman
        run.pilotAugments=[]
        if(wingman) run.pilotAugments.append("titanless")
        foreach(string name in ["mp_weapon_grenade_emp","mp_weapon_frag_grenade","mp_weapon_thermite_grenade","mp_weapon_satchel","mp_weapon_grenade_gravity","mp_weapon_grenade_electric_smoke"])
        foreach(bool kit in [false,true])
        {
            player.TakeOffhandWeapon(OFFHAND_ORDNANCE)
            array<string> nativeMods
            if(kit) nativeMods.append("pas_ordnance_pack")
            player.GiveOffhandWeapon(name,OFFHAND_ORDNANCE,nativeMods)
            entity grenade=player.GetOffhandWeapon(OFFHAND_ORDNANCE)
            int baseline=grenade.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)
            int cost=grenade.GetWeaponSettingInt(eWeaponVar.ammo_per_shot)
            float rate=grenade.GetWeaponSettingFloat(eWeaponVar.regen_ammo_refill_rate)
            foreach(int rank in [5,0,1,2,3,4,5,0])
            {
                grenade.SetWeaponPrimaryClipCount(cost)
                int reserve=grenade.GetWeaponPrimaryAmmoCount()
                FDRL_ApplyCapacity(grenade,clone nativeMods,rank,false,true)
                int throws=FDRL_PilotCharges(baseline/cost,rank)+(wingman?2:0)
                if(!(grenade.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)==throws*cost &&
                    grenade.GetWeaponPrimaryClipCount()==cost && grenade.GetWeaponPrimaryAmmoCount()==reserve &&
                    fabs(grenade.GetWeaponSettingFloat(eWeaponVar.regen_ammo_refill_rate)-rate)<0.001))
                    throw "ordnance "+name+" Wingman="+wingman+" kit="+kit+" rank="+rank
                FDRL_ApplyCapacity(grenade,clone nativeMods,rank,false,true)
                if(grenade.GetWeaponPrimaryClipCount()!=cost) throw "ordnance refresh refilled spent ammo"
                cases++
            }
        }
    }
    // Reproduce the real shop path that failed in the owner's log.
    run.titanless=true; run.pilotAugments=["titanless"]; run.shared.ranks.pilot=1
    player.TakeOffhandWeapon(OFFHAND_ORDNANCE)
    player.GiveOffhandWeapon("mp_weapon_thermite_grenade",OFFHAND_ORDNANCE)
    AddMoneyToPlayer(player,5000-GetPlayerMoney(player))
    FDRL_HandleCommand(player,["upgrade","shared","pilot",FDRL_Type(player)])
    FDCommand_Check(run.shared.ranks.pilot==2 && player.GetOffhandWeapon(OFFHAND_ORDNANCE).GetWeaponSettingInt(eWeaponVar.ammo_clip_size)==400,"real Wingman Firestar shop purchase succeeds")
    run.titanless=false; run.pilotAugments=[]; run.shared.ranks.pilot=0
    FDRL_Apply(player)
    print("[FD-COMMAND] PASS all "+cases+" native Pilot ordnance cases")
}

void function FDFriendly_Infantry(entity player)
{
    table state=FDRL_InfantryNewState(FDRL_PlayerIdentity(player),4)
    FDRL_InfantryApplyUpgrade(state); FDRL_InfantryApplyUpgrade(state)
    vector home=FDRL_InfantryHome()
    // Restore real roles onto clear posts; transport itself has a separate fixture.
    for(int slot=0;slot<20;slot++)
    {
        vector ornull point=null
        for(int i=0;i<16;i++)
        {
            vector desired=home+AnglesToForward(<0,float(i)*22.5,0>)*800.0
            vector ornull ground=NavMesh_ClampPointForHullWithExtents(desired,HULL_HUMAN,<160,160,384>)
            if(ground!=null && FDRL_InfantryClearOfHarvester(expect vector(ground),100.0)) { point=ground; break }
        }
        if(point==null) throw "No clear infantry fixture ground"
        FDRL_InfantryArrived(state,slot)
        state.slots[slot].origin=FDRL_VectorData(expect vector(point)+<float(slot%5)*45.0,float(slot/5)*45.0,0>)
    }
    FDRL_InfantryRestore(state)
    table squad=expect table(fdrlInfantry.active)
    foreach(entity body in squad.bodies) body.SetInvulnerable()
    int revision=expect int(squad.orderRevision)
    FDCommand_Check(FDRL_InfantryCommand(player,revision,"attack") && !FDRL_InfantryCommand(player,revision,"defend"),"infantry order validates revisions")
    table saved=expect table(FDRL_InfantryCapture())
    FDCommand_Check(saved.order=="attack" && FDRL_InfantryStateValid(DecodeJSON(EncodeJSON(saved),true)),"infantry Attack survives JSON")
    FDRL_InfantryRestore(saved)
    squad=expect table(fdrlInfantry.active)
    FDCommand_Check(squad.state.order=="attack","infantry Attack restored")
    saved.order="invalid"
    FDCommand_Check(!FDRL_InfantryStateValid(saved),"invalid infantry order rejected")
    saved.order="defend"
    delete saved.order
    FDRL_InfantryRestore(saved)
    squad=expect table(fdrlInfantry.active)
    FDCommand_Check(squad.state.order=="defend","legacy infantry defaults to Defend")
    squad.batteryReady=Time()+100.0; squad.nextApproach=Time()+100.0
    FDCommand_Check(!FDRL_InfantryTryDome(squad),"engineer does not deploy without damage")
    entity engineer=expect entity(squad.bodies[6])
    engineer.s.fdrlUnderFireUntil <- Time()+4.0
    vector ornull domeGround=NavMesh_ClampPointForHullWithExtents(engineer.GetOrigin(),HULL_HUMAN,<64,64,96>)
    print("[FD-COMMAND] dome probe origin="+engineer.GetOrigin()+" groundValid="+(domeGround!=null)+" clear="+FDRL_InfantryClearOfHarvester(engineer.GetOrigin(),28.0)+" ready="+squad.domeReady+" now="+Time()+" alive="+IsAlive(engineer))
    FDCommand_Check(FDRL_InfantryTryDome(squad) && IsValid(squad.shield) && squad.domeReady>Time()+29.0 && squad.domeReady<=Time()+30.0,"single threatened engineer triggers native dome with a 30-second recharge")
    FDCommand_Check(!FDRL_InfantryTryDome(squad),"engineer respects active dome/cooldown")
    table shieldSave=expect table(FDRL_InfantryCapture())
    FDRL_InfantryRestore(shieldSave)
    squad=expect table(fdrlInfantry.active)
    FDCommand_Check(IsValid(squad.shield) && squad.shieldUntil<=Time()+8.0,"dome restore keeps remaining lifetime")
    DestroyBubbleShield(expect entity(squad.shield)); squad.shield=null
    entity technician=expect entity(squad.bodies[7])
    vector origin=technician.GetOrigin()
    squad.batteryReady=Time(); squad.nextApproach=Time(); squad.patient=null
    FDRL_InfantryBatterySupport(squad)
    FDCommand_Check(IsValid(squad.groundBattery),"technician drops a ready battery without any assigned or injured patient")
    entity titan=FDTitanTeam_CreateNPC("titan_atlas_tracker",origin+<0,220,0>,<0,0,0>,"Battery patient",false)
    titan.SetInvulnerable(); titan.SetNPCMoveSpeedScale(0.01)
    titan.SetHealth(int(titan.GetMaxHealth()*0.4)); titan.GetTitanSoul().SetShieldHealth(0)
    int health=titan.GetHealth()
    float core=titan.GetTitanSoul().GetNextCoreChargeAvailable()
    FDCommand_Check(IsValid(squad.groundBattery) && titan.GetHealth()==health && squad.batteryReady>Time()+59.0,"technician drops a real battery before pickup")
    table batterySave=expect table(FDRL_InfantryCapture())
    FDCommand_Check("groundBattery" in batterySave && FDRL_InfantryStateValid(batterySave),"ground battery is checkpointed")
    entity battery=expect entity(squad.groundBattery)
    titan.SetOrigin(battery.GetOrigin()+<0,0,0>)
    WaitFrame()
    FDRL_InfantryPickupBattery(squad)
    int amount=int(GetSegmentHealthForTitan(titan)*GetCurrentPlaylistVarFloat("battery_health_frac",0.5))
    FDCommand_Check(!IsValid(battery) && titan.GetHealth()==health+amount && titan.GetTitanSoul().GetShieldHealth()==titan.GetTitanSoul().GetShieldHealthMax() &&
        fabs(titan.GetTitanSoul().GetNextCoreChargeAvailable()-core)<0.001,"ground battery auto-pickup heals once without Core: health="+titan.GetHealth()+" expected="+(health+amount)+" shield="+titan.GetTitanSoul().GetShieldHealth()+" core="+titan.GetTitanSoul().GetNextCoreChargeAvailable()+" previousCore="+core+" prop="+IsValid(battery)+" patient="+FDRL_InfantryPatient(titan))
    FDRL_InfantryPickupBattery(squad)
    FDCommand_Check(titan.GetHealth()==health+amount,"battery cannot be consumed twice")
    foreach(float fraction in [0.6,0.9,1.0])
    {
        titan.SetHealth(int(titan.GetMaxHealth()*fraction))
        titan.GetTitanSoul().SetShieldHealth(0)
        health=titan.GetHealth()
        core=titan.GetTitanSoul().GetNextCoreChargeAvailable()
        battery=FDRL_InfantryCreateBattery(squad,titan.GetOrigin()+<0,0,8>)
        WaitFrame()
        FDCommand_Check(battery.GetClassName()=="item_titan_battery","technician creates a native battery")
        FDRL_InfantryPickupBattery(squad)
        FDCommand_Check(!IsValid(battery) && titan.GetHealth()==minint(titan.GetMaxHealth(),health+amount) &&
            titan.GetTitanSoul().GetShieldHealth()==titan.GetTitanSoul().GetShieldHealthMax() &&
            fabs(titan.GetTitanSoul().GetNextCoreChargeAvailable()-core)<0.001,"Titan battery pickup at health fraction "+fraction+" preserves service and no Core; battery="+IsValid(battery)+" health="+titan.GetHealth()+" expected="+minint(titan.GetMaxHealth(),health+amount)+" shield="+titan.GetTitanSoul().GetShieldHealth()+" core="+titan.GetTitanSoul().GetNextCoreChargeAvailable())
    }
    SetTeam(titan,TEAM_IMC)
    battery=FDRL_InfantryCreateBattery(squad,titan.GetOrigin()+<0,0,8>)
    FDRL_InfantryPickupBattery(squad)
    FDCommand_Check(IsValid(battery),"enemy Titan cannot collect support battery")
    SetTeam(titan,TEAM_MILITIA)
    battery.Destroy(); squad.groundBattery=null
    vector playerOrigin=player.GetOrigin()
    FDCommand_Check(!player.IsTitan() && !PlayerHasBattery(player),"Pilot pickup starts empty")
    // Use the already checked technician ground. An arbitrary horizontal
    // offset can put the Pilot inside Homestead scenery and block the trace.
    titan.SetOrigin(origin+<0,0,1000>)
    player.SetOrigin(origin+<0,0,8>)
    WaitFrame()
    battery=FDRL_InfantryCreateBattery(squad,player.GetOrigin())
    float recharge=expect float(squad.batteryReady)
    FDRL_InfantryPickupBattery(squad)
    FDCommand_Check(PlayerHasBattery(player) && battery.GetParent()==player && squad.groundBattery==null && squad.batteryReady==recharge,"Pilot carries native battery without resetting recharge; count="+GetPlayerBatteryCount(player)+" parent="+battery.GetParent()+" ground="+IsValid(squad.groundBattery))
    FDCommand_Check(!("groundBattery" in FDRL_InfantryCapture()),"carried battery cannot be duplicated as a saved ground drop")
    entity second=FDRL_InfantryCreateBattery(squad,player.GetOrigin())
    FDRL_InfantryPickupBattery(squad)
    FDCommand_Check(IsValid(second) && second.GetParent()==null && GetPlayerBatteryCount(player)==1,"full Pilot inventory leaves next battery on ground")
    second.Destroy(); squad.groundBattery=null
    entity thrown=Rodeo_TakeBatteryAwayFromPilot(player)
    FDCommand_Check(thrown==battery && !PlayerHasBattery(player) && battery.GetParent()==null && battery.s.touchEnabledTime<Time()+1.0,"native carry battery can be removed or thrown")
    Rodeo_PilotPicksUpBattery_Silent(player,battery)
    titan.SetHealth(health)
    Rodeo_PilotAddsBatteryToFriendlyTitan(player,titan)
    FDCommand_Check(!PlayerHasBattery(player) && !IsValid(battery),"native Pilot installation consumes carried battery")
    player.SetOrigin(playerOrigin)
    FDRL_InfantryRestore(batterySave)
    squad=expect table(fdrlInfantry.active)
    FDCommand_Check(IsValid(squad.groundBattery) && squad.batteryReady>Time()+58.0,"restored battery retains recharge")
    battery=expect entity(squad.groundBattery)
    squad.batteryUntil=Time()-1.0
    FDRL_InfantryPickupBattery(squad)
    FDCommand_Check(!IsValid(battery),"expired ground battery removed")
    titan.Destroy()
    print("[FD-COMMAND] PASS infantry orders, dome and ground battery lifecycle")
}

void function FDFriendly_Titans(entity player)
{
    SetMoneyForPlayer(player,1600)
    for(int slot=0;slot<3;slot++)
    {
        FDCommand_Check(FDTitanTeam_Command(player,slot,expect int(FDTitanTeam_Status()[slot].revision),"chassis",slot==1?"northstar":"ion"),"choose chassis")
        FDCommand_Check(FDTitanTeam_Command(player,slot,expect int(FDTitanTeam_Status()[slot].revision),"kit",slot==0?"arc":"health"),"choose Kit")
        FDCommand_Check(FDTitanTeam_Command(player,slot,expect int(FDTitanTeam_Status()[slot].revision),"order","defend"),"choose Defend")
        int before=GetPlayerMoney(player)
        int revision=expect int(FDTitanTeam_Status()[slot].revision)
        if(slot==0)
        {
            SetMoneyForPlayer(player,399)
            FDCommand_Check(!FDTitanTeam_Command(player,slot,revision,"call","-") && !FDTitanTeam_Status()[slot].called && GetPlayerMoney(player)==399,"Titan purchase rejects insufficient coins")
            SetMoneyForPlayer(player,before)
        }
        FDCommand_Check(FDTitanTeam_Command(player,slot,revision,"call","-") && GetPlayerMoney(player)==before-400,"buy Titan slot for exactly 400 coins")
        FDCommand_Check(!FDTitanTeam_Command(player,slot,expect int(FDTitanTeam_Status()[slot].revision),"call","-") && GetPlayerMoney(player)==before-400,"owned slot cannot charge twice")
    }
    FDCommand_Check(FDRL_RetryDataValid(FDRL_Run(player).retry),"Titan purchase ledger validates")
    int expectedRefund=0
    foreach(var record in FDRL_Run(player).retry.paid)
        if(record.kind!="command_titan" && record.kind!="infantry") expectedRefund+=expect int(record.cost)
    FDCommand_Check(FDRL_RetryRefundRun(FDRL_Run(player))==expectedRefund,"retry refunds other test purchases while retaining Titan slot fees")
    float deadline=Time()+30.0
    array<entity> guards
    while(Time()<deadline)
    {
        guards.clear()
        foreach(entity titan in GetNPCArrayByClass("npc_titan"))
            if(titan.GetTargetName()=="fd_friendly_npc_titan" && !titan.e.isHotDropping && "fdrlGuardPost" in titan.s) guards.append(titan)
        if(guards.len()==3) break
        wait 0.25
    }
    FDCommand_Check(guards.len()==3,"three living defenders acquired posts "+GetMapName())
    foreach(int i,entity titan in guards)
    {
        titan.SetInvulnerable()
        vector post=expect vector(titan.s.fdrlGuardPost)
        FDCommand_Check(FDTitanTeam_ClearOfHarvester(post) && NavMesh_IsPosReachableForAI(titan,post),"guard post outside Harvester and reachable")
        for(int j=0;j<i;j++) FDCommand_Check(Distance(post,expect vector(guards[j].s.fdrlGuardPost))>=350.0,"guard posts separated")
    }
    // Native FD removes enemy Ticks on their first frame during preparation.
    int previousWaveState=GetGlobalNetInt("FD_waveState")
    SetGlobalNetInt("FD_waveState",WAVE_STATE_IN_PROGRESS)
    entity tick=CreateNPCFromAISettings("npc_frag_drone",TEAM_IMC,guards[0].GetOrigin()+<3000,0,0>,<0,0,0>)
    DispatchSpawn(tick)
    tick.SetInvulnerable(); tick.EnableNPCFlag(NPC_IGNORE_ALL); tick.SetNPCMoveSpeedScale(0.01)
    guards[0].SetEnemy(tick)
    wait 0.6
    print("[FD-COMMAND] Tick probe valid="+IsValid(tick)+" alive="+(IsValid(tick)&&IsAlive(tick))+" eligible="+FDRL_TitanAI_Eligible(guards[0])+" target="+guards[0].GetEnemy()+" rejected="+!FDRL_TitanAI_Enemy(tick))
    FDCommand_Check(IsValid(tick) && IsAlive(tick) && !FDRL_TitanAI_Enemy(tick) && guards[0].GetEnemy()!=tick && !FDRL_TitanAI_ClearTarget(guards[0],tick),"Titan AI clears a living forced Tick target and rejects ability targeting")
    if(IsValid(tick)) tick.Destroy()
    SetGlobalNetInt("FD_waveState",previousWaveState)
    vector before=guards[0].GetOrigin()
    table recovery=FDFriendly_RecoveryProbe(guards[0])
    FDCommand_Check(recovery.watchdog && recovery.remembered,"target changes keep physical stall timing and multiple failed exits remain rejected")
    FDCommand_Check(recovery.mode=="recover" && Distance(before,expect vector(recovery.goal))>=250.0 && FDTitanTeam_ClearOfHarvester(expect vector(recovery.goal)),"recovery selects a clear native lane goal")
    deadline=Time()+12.0
    while(Time()<deadline && Distance(before,guards[0].GetOrigin())<100.0) wait 0.25
    FDCommand_Check(Distance(before,guards[0].GetOrigin())>=100.0,"native Titan moves along recovery route "+GetMapName())
    int cash=GetPlayerMoney(player)
    guards[2].Destroy()
    wait 0.5
    FDCommand_Check(FDTitanTeam_Status()[2].remaining>=29 && GetPlayerMoney(player)==cash,"destroyed owned Titan starts free 30-second replacement")
    deadline=Time()+36.0
    while(FDTitanTeam_Status()[2].maximum==0 && Time()<deadline) wait 0.25
    FDCommand_Check(FDTitanTeam_Status()[2].maximum>0 && GetPlayerMoney(player)==cash,"automatic replacement returns without charging again")
    table snapshot=FDTitanTeam_Capture()
    FDTitanTeam_Restore(snapshot)
    wait 1.0
    FDCommand_Check(FDTitanTeam_Status()[0].order=="defend" && FDTitanTeam_Status()[0].called,"Titan checkpoint keeps orders and deployment")
    print("[FD-COMMAND] PASS Titan post and target checks "+GetMapName())
}

void function FDFriendly_InfantryMovement(entity player)
{
    table squad=expect table(fdrlInfantry.active)
    entity soldier=expect entity(squad.bodies[0])
    vector home=FDRL_InfantryHome()
    array<entity> ignored
    foreach(entity body in squad.bodies) ignored.append(body)
    vector ornull target=null
    foreach(float radius in [1500.0,2100.0,2700.0])
    {
    if(target!=null) break
    for(int angle=0;angle<360;angle+=15)
    {
        vector desired=soldier.GetOrigin()+AnglesToForward(<0,float(angle),0>)*radius
        vector ornull ground=NavMesh_ClampPointForHullWithExtents(desired,HULL_HUMAN,<160,160,768>)
        if(ground==null || Distance(expect vector(ground),home)<1800.0 || !NavMesh_IsPosReachableForAI(soldier,expect vector(ground))) continue
        TraceResults trace=TraceLine(soldier.EyePosition(),expect vector(ground)+<0,0,48>,ignored,TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
        // Rise's connected lanes turn around tall walls. This is a movement
        // check; a direct firing ray is required only for the open-field case.
        if(GetMapName()!="mp_rise" && (trace.startSolid || trace.fraction<0.999)) continue
        target=ground; break
    }
    }
    FDCommand_Check(target!=null,"reachable enemy lane for infantry order check")
    entity enemy=CreateNPCFromAISettings("npc_soldier",TEAM_IMC,expect vector(target),<0,0,0>)
    DispatchSpawn(enemy)
    enemy.SetInvulnerable(); enemy.EnableNPCFlag(NPC_IGNORE_ALL); enemy.SetNPCMoveSpeedScale(0.01)
    float before=Distance(soldier.GetOrigin(),enemy.GetOrigin())
    FDCommand_Check(FDRL_InfantryCommand(player,expect int(squad.orderRevision),"attack"),"infantry live Attack accepted")
    float deadline=Time()+12.0
    while(Time()<deadline && Distance(soldier.GetOrigin(),enemy.GetOrigin())>before-100.0) wait 0.25
    FDCommand_Check(Distance(soldier.GetOrigin(),enemy.GetOrigin())<=before-100.0,"native infantry advances toward distant enemy")
    FDCommand_Check(FDRL_InfantryCommand(player,expect int(squad.orderRevision),"defend"),"infantry live Defend accepted")
    vector post=expect vector(squad.posts[0])
    FDCommand_Check(Distance(post,home)<1000.0 && FDRL_InfantryClearOfHarvester(post,90.0),"Defend selects a safe Harvester post")
    before=Distance(soldier.GetOrigin(),post)
    deadline=Time()+12.0
    while(Time()<deadline && Distance(soldier.GetOrigin(),post)>150.0 && Distance(soldier.GetOrigin(),post)>before-100.0) wait 0.25
    FDCommand_Check(Distance(soldier.GetOrigin(),post)<=150.0 || Distance(soldier.GetOrigin(),post)<=before-100.0,"native infantry returns toward defense post: before="+before+" after="+Distance(soldier.GetOrigin(),post)+" schedule="+soldier.GetCurScheduleName())
    if(IsValid(enemy)) enemy.Destroy()
    print("[FD-COMMAND] PASS infantry Attack/Defend movement "+GetMapName())
}
void function FDFriendly_Run()
{
    try
    {
        float deadline=Time()+100.0
        while((GetGameState()!=eGameState.Playing || !GetPlayerArrayOfTeam(TEAM_MILITIA).len()) && Time()<deadline) wait 0.1
        entity player=GetPlayerArrayOfTeam(TEAM_MILITIA)[0]
        while((!IsAlive(player) || FDRL_Run(player)==null || FDRL_Run(player).prepared!=4) && Time()<deadline) wait 0.1
        var run=FDRL_Run(player)
        run.claimed=run.prepared; run.reward.active=false
        player.SetInvulnerable()
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        FDCommand_Check(true,"friendly startup "+GetMapName())
        FDFriendly_Ordnance(player)
        FDFriendly_Infantry(player)
        waitthread FDFriendly_DomeShots(player)
        waitthread FDFriendly_InfantryMovement(player)
        waitthread FDFriendly_Titans(player)
        FDRL_PushUI(player,"update")
        SetConVarInt("fd_command_stage",1)
        deadline=Time()+25.0
        while(GetConVarInt("fd_command_stage")==1 && Time()<deadline) wait 0.1
        FDCommand_Check(GetConVarInt("fd_command_stage")==2,"UI acknowledged friendly controls")
        print("[FD-COMMAND] PASS SERVER finished")
    }
    catch(ex) { print("[FD-COMMAND] FAIL SERVER "+ex) }
    wait 0.5
    ServerCommand("quit")
}
#endif
