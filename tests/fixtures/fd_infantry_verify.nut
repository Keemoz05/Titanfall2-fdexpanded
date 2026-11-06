untyped
globalize_all_functions

void function FDInfantry_Check(bool ok,string message) { if(!ok) throw message }

#if UI
bool fdInfantryTestStarted=false
void function FDInfantry_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original)
    { thread original(); thread FDInfantry_Start() })
}
void function FDInfantry_Start()
{
    if(fdInfantryTestStarted) return
    fdInfantryTestStarted=true
    wait 3.0
    try
    {
        if(FDRL_ProfileNeedsChoice()) FDRL_CreateProfileChoice(false)
        while(FDRL_ProfileChanging()) WaitFrame()
        FDInfantry_Check(FDRL_ProfilesReady(),"Fresh test profile failed")
        CloseAllDialogs()
        FDSolo_Open(null)
        SetConVarInt("fd_solo_port",GetConVarInt("fd_infantry_port"))
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist","fd_easy")
        print("[FD-INFANTRY] PASS UI fresh profile and normal start")
        if(GetConVarString("fd_infantry_mode")=="integration") thread FDInfantry_ShopUI()
        FDSolo_Start()
    }
    catch(ex) { print("[FD-INFANTRY] FAIL UI "+ex); ClientCommand("quit") }
}
void function FDInfantry_ShopUI()
{
    try
    {
        float deadline=Time()+200.0
        while(GetConVarInt("fd_infantry_stage")!=1 && Time()<deadline) wait 0.1
        FDInfantry_Check(GetConVarInt("fd_infantry_stage")==1,"Shop stage missing")
        CloseAllDialogs()
        CloseAllInGameMenus()
        FDRL_CommandToggle()
        deadline=Time()+15.0
        while(!FDRL_CommandVisible() && Time()<deadline) wait 0.1
        wait 0.4
        var menu=GetMenu("FDRLCommandMenu")
        FDInfantry_Check(FDRL_CommandVisible(),"Command did not open")
        FDInfantry_Check(Hud_IsVisible(Hud_GetChild(menu,"Infantry")),"Squad card hidden")
        FDInfantry_Check(Hud_GetUTF8Text(Hud_GetChild(menu,"InfantryText"))=="INFANTRY","Squad title missing")
        FDInfantry_Check(Hud_GetUTF8Text(Hud_GetChild(menu,"InfantryDetail"))=="1,500 coins","Squad price differs")
        FDInfantry_Check(Hud_IsEnabled(Hud_GetChild(menu,"Infantry")),"Fresh squad purchase disabled")
        ClientCommand("jpeg fd_infantry_"+GetConVarString("fd_infantry_label")+"-shop")
        FDRL_CommandBuyUnit("militia_squad")
        FDRL_CommandBuyUnit("militia_squad")
        deadline=Time()+10.0
        while(Hud_GetUTF8Text(Hud_GetChild(menu,"InfantryDetail")).find("Owned")!=0 && Time()<deadline) wait 0.1
        FDInfantry_Check(Hud_GetUTF8Text(Hud_GetChild(menu,"InfantryDetail")).find("Owned")==0,"Shared ownership did not update")
        print("[FD-INFANTRY] PASS UI squad purchase, price, shared ownership and repeated click")
        SetConVarInt("fd_infantry_stage",2)
        CloseActiveMenu()
    }
    catch(ex) { print("[FD-INFANTRY] FAIL UI "+ex); SetConVarInt("fd_infantry_stage",-1) }
}
#endif

#if CLIENT
void function FDInfantry_ClientInit() { print("[FD-INFANTRY] PASS CLIENT compile") }
#endif

#if SERVER
void function FDInfantry_ServerInit()
{
    if(GAMETYPE!="fd") return
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddCallback_EntitiesDidLoad(void function() { thread FDInfantry_Run() })
}
void function FDInfantry_Run()
{
    array<entity> created
    try
    {
        float deadline=Time()+100.0
        while((GetGameState()!=eGameState.Playing || !GetPlayerArrayOfTeam(TEAM_MILITIA).len()) && Time()<deadline) wait 0.1
        FDInfantry_Check(GetGameState()==eGameState.Playing,"Match did not start")
        entity player=GetPlayerArrayOfTeam(TEAM_MILITIA)[0]
        while((!IsAlive(player) || FDRL_Run(player)==null) && Time()<deadline) wait 0.1
        if(GetConVarString("fd_infantry_mode")=="titan-core")
        {
            waitthread FDArmyVerify_Run()
            return
        }
        entity harvester=GetGlobalNetEnt("FD_activeHarvester")
        FDInfantry_Check(IsValid(harvester),"No Harvester")
        harvester.SetInvulnerable()
        table state=FDRL_InfantryNewState(FDRL_PlayerIdentity(player),0)
        FDInfantry_Check(FDRL_InfantryStateValid(state),"Fresh state invalid")
        for(int count=1;count<=FDRL_INFANTRY_SIZE;count++)
        {
            array missing
            for(int i=0;i<count;i++) missing.append(i)
            array groups=FDRL_InfantryManifests(missing)
            int total=0
            foreach(array pair in groups)
            {
                FDInfantry_Check(pair.len()<=2,"Extra ship in arrival")
                foreach(array manifest in pair)
                {
                    FDInfantry_Check(manifest.len()<=6,"Dropship seat overflow")
                    total+=manifest.len()
                }
            }
            FDInfantry_Check(total==count,"Manifest lost passengers")
            if(count==FDRL_INFANTRY_SIZE) FDInfantry_Check(groups.len()==2 && groups[0].len()==2 && groups[1].len()==2,"Full roster needs two paired arrivals")
        }
        array reserved=FDRL_InfantryReserve(state,0)
        FDInfantry_Check(reserved.len()==FDRL_INFANTRY_SIZE && !FDRL_InfantryReserve(state,0).len(),"Duplicate dispatch reservation")
        FDRL_InfantryArrived(state,0)
        FDInfantry_Check(!FDRL_InfantryRefundable(state),"Partial delivery refundable")
        state.slots[0].health=123
        FDInfantry_Check(!FDRL_InfantryNewWave(state,0,true) && state.slots[0].health==123,"Retry granted upkeep")
        FDInfantry_Check(FDRL_InfantryNewWave(state,1,false) && state.slots[0].health==500,"New-wave healing missing")
        FDRL_InfantryLost(state,0)
        FDInfantry_Check(!state.slots[0].pending && !FDRL_InfantryNewWave(state,1,false),"Combat casualty triggered service")
        table saved=DecodeJSON(EncodeJSON(state),true)
        FDInfantry_Check(FDRL_InfantryStateValid(saved),"State JSON round trip invalid")
        saved.slots.append(clone saved.slots[0])
        FDInfantry_Check(!FDRL_InfantryStateValid(saved),"Oversize roster accepted")
        table legacy=FDRL_InfantryNewState("legacy_test",0)
        legacy.version=1
        legacy.slots=legacy.slots.slice(0,9)
        FDRL_InfantryArrived(legacy,5)
        legacy.slots[5].health=1000
        FDRL_InfantryArrived(legacy,6)
        legacy.slots[6].health=621
        FDInfantry_Check(FDRL_InfantryStateValid(legacy),"Old nine-slot checkpoint was rejected")
        FDRL_InfantryUpgradeState(legacy)
        FDInfantry_Check(FDRL_InfantryStateValid(legacy) && legacy.slots[6].health==621 && expect bool(legacy.slots[5].pending) && expect bool(legacy.slots[19].pending),"Squad save upgrade lost support state or reinforcement slots")
        table wiped=FDRL_InfantryNewState("wipe_test",0)
        for(int slot=0;slot<FDRL_INFANTRY_SIZE;slot++) { FDRL_InfantryArrived(wiped,slot); FDRL_InfantryLost(wiped,slot) }
        FDInfantry_Check(!wiped.pending && !FDRL_InfantryReserve(wiped,0).len(),"Wipe dispatched during combat")
        FDInfantry_Check(FDRL_InfantryNewWave(wiped,1,false) && FDRL_InfantryStateValid(wiped),"Wipe service state invalid")
        FDInfantry_Check(FDRL_InfantryReserve(wiped,1).len()==FDRL_INFANTRY_SIZE,"Wipe did not reserve full replacement batch")
        table failed=FDRL_InfantryNewState("refund_test",0)
        FDInfantry_Check(FDRL_InfantryMarkRefunded(failed) && !FDRL_InfantryMarkRefunded(failed) && FDRL_InfantryStateValid(failed),"Refund not exactly once")
        FDInfantry_Check(!FDRL_InfantryMarkRefunded(state),"Partial arrival received full refund")
        print("[FD-INFANTRY] PASS paired manifests 1-20, legacy save, reservations, refund guard, upkeep and retry")
        vector origin=harvester.GetOrigin()+<300,0,32>
        entity soldier=CreateNPCFromAISettings("npc_soldier",TEAM_MILITIA,origin,<0,0,0>)
        created.append(soldier)
        DispatchSpawn(soldier)
        soldier.SetMaxHealth(500)
        soldier.SetHealth(500)
        wait 0.5
        FDInfantry_Check(IsAlive(soldier) && soldier.GetHealth()==500,"Native friendly grunt creation/HP failed")
        FDInfantry_Check(soldier.LookupSequence("pt_dropship_rider_L_A_idle")>=0,"Militia grunt lacks dropship idle")
        print("[FD-INFANTRY] PASS baseline Militia model and dropship idle "+soldier.GetModelName())
        if(GetConVarString("fd_infantry_mode")=="combat")
        {
            waitthread FDInfantry_Combat(player,harvester,created)
            print("[FD-INFANTRY] PASS SERVER finished")
            foreach(entity body in created) if(IsValid(body)) body.Destroy()
            FDRL_InfantryClear()
            wait 0.5
            ServerCommand("quit")
            return
        }
        foreach(int role in [5,6,7,8])
        {
            entity npc=CreateNPCFromAISettings(FDRL_InfantrySettings(role),TEAM_MILITIA,origin+<0,role*40,0>,<0,0,0>)
            created.append(npc)
            DispatchSpawn(npc)
            FDInfantry_Check(npc.LookupSequence("pt_dropship_rider_L_A_idle")>=0,"Role lacks dropship idle: "+role)
            print("[FD-INFANTRY] PASS role model "+role+" "+npc.GetModelName())
        }
        table live=FDRL_InfantryAttach(FDRL_InfantryNewState(FDRL_PlayerIdentity(player),0))
        fdrlInfantry.wave=0
        fdrlInfantry.intermission=true
        waitthread FDRL_InfantryDeliver(live)
        FDInfantry_Check(live.bodies.len()==FDRL_INFANTRY_SIZE,"Paired dropships did not deploy 20 soldiers: "+live.bodies.len())
        foreach(int slot,entity npc in live.bodies)
        {
            FDInfantry_Check(IsAlive(npc) && npc.GetHealth()==FDRL_InfantryHealth(slot),"Post-deployment role HP differs")
            bool hasArcher=false
            foreach(entity gun in npc.GetMainWeapons()) if(gun.GetWeaponClassName()=="mp_weapon_rocket_launcher") hasArcher=true
            FDInfantry_Check(hasArcher,"Deployed soldier lacks an Archer: "+slot)
        }
        print("[FD-INFANTRY] PASS actual paired delivery of 20 soldiers, Archers and role HP")
        if(GetConVarString("fd_infantry_mode")=="integration") waitthread FDInfantry_Integration(player,live,created)
        FDRL_InfantryClear()
        print("[FD-INFANTRY] PASS SERVER finished")
    }
    catch(ex) { print("[FD-INFANTRY] FAIL SERVER "+ex) }
    FDRL_InfantryClear()
    foreach(entity npc in created) if(IsValid(npc)) npc.Destroy()
    for(int i=0;i<50;i++) print("[FD-INFANTRY] flush "+i)
    wait 0.5
    ServerCommand("quit")
}

void function FDInfantry_Integration(entity player,table live,array<entity> created)
{
    // Real delivered bodies are used for repeated restore and combat-start retry.
    entity rifle=expect entity(live.bodies[0])
    rifle.SetHealth(137)
    live.domeReady=Time()+34.0
    live.batteryReady=Time()+49.0
    table saved=expect table(FDRL_InfantryCapture())
    for(int repeat=0;repeat<2;repeat++)
    {
        FDRL_InfantryRestore(saved)
        table restored=expect table(fdrlInfantry.active)
        FDInfantry_Check(restored.bodies.len()==FDRL_INFANTRY_SIZE && (expect entity(restored.bodies[0])).GetHealth()==137,"Repeated restore duplicated/healed soldiers")
        FDInfantry_Check(restored.domeReady>Time()+33.0 && restored.batteryReady>Time()+48.0,"Restore reset support cooldowns")
    }
    FDRL_InfantryStartWave()
    table squad=expect table(fdrlInfantry.active)
    entity body=expect entity(squad.bodies[0])
    body.SetHealth(31)
    FDRL_InfantryFailWave()
    FDInfantry_Check(FDRL_InfantryPurchased() && !FDRL_InfantryOwned(),"Failure reopened shared purchase slot")
    FDRL_InfantryPreWave(0,true)
    squad=expect table(fdrlInfantry.active)
    body=expect entity(squad.bodies[0])
    FDInfantry_Check(body.GetHealth()==137,"Retry granted extra healing")
    FDRL_InfantryPreWave(1,false)
    FDInfantry_Check(body.GetHealth()==500,"New wave did not heal survivor")
    body.SetHealth(137)
    FDRL_InfantryPreWave(1,false)
    FDInfantry_Check(body.GetHealth()==137,"Repeated pre-wave healed twice")
    table checkpoint=DecodeJSON(EncodeJSON(FDRL_CaptureCheckpoint()),true)
    FDInfantry_Check(FDRL_CheckpointValid(checkpoint),"Team checkpoint with squad is invalid")
    FDInfantry_Check(FDRL_StoreSave("run",expect string(checkpoint.identity),checkpoint),"Squad checkpoint write failed")
    table loaded=FDRL_StoreLoad("run",true)
    FDInfantry_Check(loaded.payload.infantry.slots[0].health==137,"Disk checkpoint lost squad condition")
    delete checkpoint.infantry
    FDInfantry_Check(FDRL_CheckpointValid(checkpoint),"Older checkpoint without squad rejected")
    print("[FD-INFANTRY] PASS repeated restore, combat-start retry, once-only upkeep and disk checkpoint")

    // A combat purchase has no ground bodies, stays paid and reserves the team slot.
    FDRL_InfantryClear()
    AddMoneyToPlayer(player,5000-GetPlayerMoney(player))
    fdrlInfantry.intermission=false
    FDRL_PushUI(player,"update")
    SetConVarInt("fd_infantry_stage",1)
    float deadline=Time()+25.0
    while(GetConVarInt("fd_infantry_stage")==1 && Time()<deadline) wait 0.1
    FDInfantry_Check(GetConVarInt("fd_infantry_stage")==2,"UI purchase stage failed")
    FDInfantry_Check(GetPlayerMoney(player)==3500 && fdrlInfantry.active.bodies.len()==0 && expect bool(fdrlInfantry.active.state.pending),"Combat order was not queued")
    FDRL_InfantryFailWave()
    FDInfantry_Check(FDRL_InfantryPurchased() && expect bool(FDRL_InfantryCapture().pending),"Queued order lost on failure")
    FDInfantry_Check(!FDRL_InfantryBuy(player) && GetPlayerMoney(player)==3500,"Failure allowed duplicate purchase")
    FDInfantry_Check(FDRL_RetryRefundRun(FDRL_Run(player))==0,"Retry refunded owned squad fee")

    // Exercise the production refund path without fabricating a failed native ship.
    FDRL_InfantryRestore(FDRL_InfantryCapture())
    table undelivered=expect table(fdrlInfantry.active)
    FDRL_InfantryRefund(undelivered)
    FDRL_InfantryRefund(undelivered)
    FDInfantry_Check(GetPlayerMoney(player)==5000 && !FDRL_InfantryPurchased(),"Transport refund was not terminal and exactly once")

    FDRL_InfantryClear()
    FDRL_InfantryRestore(saved)
    squad=expect table(fdrlInfantry.active)
    squad.batteryReady=Time()
    squad.domeReady=Time()
    squad.nextApproach=Time()+100.0
    entity engineer=expect entity(squad.bodies[6])
    entity second=expect entity(squad.bodies[5])
    second.SetOrigin(engineer.GetOrigin()+<90,0,0>)
    engineer.s.fdrlUnderFireUntil <- Time()+1.0
    second.s.fdrlUnderFireUntil <- Time()+1.0
    FDRL_InfantrySupport(squad)
    FDInfantry_Check(IsValid(squad.shield) && squad.domeReady>Time()+44.0,"Native dome did not trigger")
    table shieldSave=expect table(FDRL_InfantryCapture())
    FDInfantry_Check("shield" in shieldSave && shieldSave.shield.remaining<=8.0,"Active dome was not captured")
    engineer.Destroy()
    wait 0.3
    FDInfantry_Check(IsValid(squad.shield),"Engineer loss destroyed independent dome")
    FDRL_InfantryRestore(shieldSave)
    squad=expect table(fdrlInfantry.active)
    FDInfantry_Check(IsValid(squad.shield) && squad.shieldUntil<=Time()+8.0,"Dome restore renewed or lost shield")

    // Native Titan and input callback functions; physical E/hold remains a player check.
    entity technician=expect entity(squad.bodies[7])
    vector techOrigin=technician.GetOrigin()
    entity titan=CreateNPCTitan("titan_atlas_tracker",TEAM_MILITIA,techOrigin+<220,0,0>,<0,0,0>)
    SetSpawnOption_AISettings(titan,"npc_titan_atlas_tracker")
    DispatchSpawn(titan)
    created.append(titan)
    titan.SetEfficientMode(true)
    titan.EnableNPCFlag(NPC_IGNORE_ALL)
    titan.SetNPCMoveSpeedScale(0.01)
    titan.AssaultPointClamped(titan.GetOrigin())
    technician.SetEfficientMode(true)
    technician.SetNPCMoveSpeedScale(0.01)
    technician.SetOrigin(techOrigin)
    player.SetOrigin(techOrigin+<0,150,0>)
    player.SnapEyeAngles(VectorToAngles(technician.GetWorldSpaceCenter()-player.EyePosition()))
    titan.SetHealth(int(titan.GetMaxHealth()*0.4))
    titan.GetTitanSoul().SetShieldHealth(0)
    int before=titan.GetHealth()
    float core=titan.GetTitanSoul().GetNextCoreChargeAvailable()
    squad.batteryReady=Time()
    squad.nextApproach=Time()+100.0
    squad.patient=titan
    squad.offer=player
    squad.offerUntil=Time()+20.0
    FDInfantry_Check(FDRL_InfantryCanAccept(player),"Native battery offer cannot be accepted")
    wait 0.4
    FDInfantry_Check(titan.GetHealth()==before,"Proximity healed without acceptance")
    FDRL_InfantryUsePressed(player)
    wait 0.35
    FDRL_InfantryUseReleased(player)
    FDInfantry_Check(!squad.servicing && titan.GetHealth()==before,"Hold incorrectly accepted battery")
    FDRL_InfantryUsePressed(player)
    FDRL_InfantryUseReleased(player)
    wait 2.3
    int amount=int(GetSegmentHealthForTitan(titan)*GetCurrentPlaylistVarFloat("battery_health_frac",0.5))
    FDInfantry_Check(titan.GetHealth()==before+amount && titan.GetTitanSoul().GetShieldHealth()==titan.GetTitanSoul().GetShieldHealthMax(),"Accepted battery health/shields differ: health="+titan.GetHealth()+" expected="+(before+amount)+" shield="+titan.GetTitanSoul().GetShieldHealth()+" cooldown="+(squad.batteryReady-Time())+" range="+Distance(technician.GetOrigin(),titan.GetOrigin()))
    FDInfantry_Check(squad.batteryReady>Time()+59.0 && fabs(titan.GetTitanSoul().GetNextCoreChargeAvailable()-core)<0.001,"Battery cooldown or Core changed incorrectly")
    FDRL_InfantryUsePressed(player)
    FDRL_InfantryUseReleased(player)
    FDInfantry_Check(!squad.servicing,"Repeated input spent depleted battery")
    print("[FD-INFANTRY] PASS support and lifecycle: native dome, engineer loss, saved duration, battery acceptance/hold/cooldown/no Core")

    FDRL_InfantryClear()
    fdrlInfantry.wave=2
    fdrlInfantry.intermission=true
    table interrupted=FDRL_InfantryAttach(FDRL_InfantryNewState(FDRL_PlayerIdentity(player),2))
    thread FDRL_InfantryDeliver(interrupted)
    deadline=Time()+15.0
    while(!interrupted.aboard.len() && Time()<deadline) wait 0.1
    FDInfantry_Check(interrupted.aboard.len()>0,"No transport available for interruption check")
    FDRL_InfantryStartWave()
    wait 0.5
    FDInfantry_Check(interrupted.aboard.len()==0 && interrupted.bodies.len()==0,"Combat start retained airborne passengers")
    foreach(entity ship in interrupted.ships) FDInfantry_Check(!IsValid(ship),"Interrupted dropship survived")
    FDInfantry_Check(expect bool(FDRL_InfantryCapture().pending),"Interrupted passengers lost their reservation")
    FDRL_InfantryClear()
    wait 2.0
    foreach(entity npc in GetNPCArrayByClass("npc_soldier"))
        FDInfantry_Check(npc.GetTargetName()!="fd_militia_support","Stale delivery recreated soldiers after cleanup")
    print("[FD-INFANTRY] PASS combat-start transport cancellation and stale callback cleanup")
}

void function FDInfantry_Combat(entity player,entity harvester,array<entity> created)
{
    table state=FDRL_InfantryNewState(FDRL_PlayerIdentity(player),0)
    for(int slot=0;slot<9;slot++)
    {
        vector desired=harvester.GetOrigin()+AnglesToForward(<0,slot*40.0,0>)*400.0
        vector ornull ground=NavMesh_ClampPointForHullWithExtents(desired,HULL_HUMAN,<200,200,384>)
        FDInfantry_Check(ground!=null,"No test defence post")
        FDRL_InfantryArrived(state,slot)
        state.slots[slot].origin=FDRL_VectorData(expect vector(ground))
    }
    FDRL_InfantryRestore(state)
    table squad=expect table(fdrlInfantry.active)
    entity rifle=expect entity(squad.bodies[0])
    vector ornull target=null
    for(int heading=0;heading<360;heading+=30)
    {
        vector ornull ground=NavMesh_ClampPointForHullWithExtents(rifle.GetOrigin()+AnglesToForward(<0,float(heading),0>)*800.0,HULL_HUMAN,<120,120,200>)
        if(ground==null || DistanceSqr(expect vector(ground),harvester.GetOrigin())>1100.0*1100.0) continue
        TraceResults trace=TraceLine(rifle.EyePosition(),expect vector(ground)+<0,0,45>,[rifle],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
        if(trace.fraction<0.999) continue
        target=ground
        break
    }
    FDInfantry_Check(target!=null,"No clear combat target ground")
    table evidence={hits=0,stock=0}
    entity enemy=CreateNPCFromAISettings("npc_soldier",TEAM_IMC,expect vector(target),<0,180,0>)
    created.append(enemy)
    DispatchSpawn(enemy)
    enemy.SetMaxHealth(50000)
    enemy.SetHealth(50000)
    enemy.EnableNPCFlag(NPC_IGNORE_ALL)
    enemy.SetNPCMoveSpeedScale(0.01)
    enemy.AssaultPoint(enemy.GetOrigin())
    foreach(entity weapon in enemy.GetMainWeapons()) enemy.TakeWeapon(weapon.GetWeaponClassName())
    enemy.SetNoTarget(false)
    entity stock=CreateNPCFromAISettings("npc_soldier",TEAM_MILITIA,rifle.GetOrigin()+<0,80,0>,<0,0,0>)
    created.append(stock)
    SetSpawnOption_Weapon(stock,"mp_weapon_rspn101")
    DispatchSpawn(stock)
    stock.SetInvulnerable()
    stock.SetEnemy(enemy)
    stock.LockEnemy(enemy)
    AddEntityCallback_OnDamaged(enemy,void function(entity victim,var info) : (evidence,player)
    {
        entity attacker=DamageInfo_GetAttacker(info)
        if(IsValid(attacker) && (attacker==player || "fdrlInfantrySlot" in attacker.s)) evidence.hits++
        else if(IsValid(attacker) && attacker.GetTeam()==TEAM_MILITIA) evidence.stock++
        // Keep incidental crush/rocket damage from terminating a firing probe.
        DamageInfo_SetDamage(info,min(DamageInfo_GetDamage(info),1000.0))
    })
    float deadline=Time()+45.0
    float nextTrace=0.0
    while(Time()<deadline)
    {
        FDInfantry_Check(IsValid(enemy) && IsAlive(enemy),"Infantry combat target died before the probe finished")
        enemy.SetHealth(50000)
        foreach(int slot,entity npc in squad.bodies)
        {
            if(npc.GetEnemy()!=enemy) { npc.SetEnemy(enemy); npc.LockEnemy(enemy) }
            npc.SetInvulnerable()
        }
        if(Time()>=nextTrace)
        {
            nextTrace=Time()+5.0
            entity weapon=rifle.GetActiveWeapon()
            TraceResults sight=TraceLine(rifle.EyePosition(),enemy.GetWorldSpaceCenter(),[rifle,enemy],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
            print("[FD-INFANTRY] combat state="+rifle.GetNPCState()+" weapon="+(IsValid(weapon)?weapon.GetWeaponClassName():"none")+" clip="+(IsValid(weapon)?weapon.GetWeaponPrimaryClipCount():-1)+" sight="+sight.fraction+" hits="+evidence.hits+" stock="+evidence.stock+" enemy="+enemy.GetHealth())
        }
        int grenades=0
        foreach(int slot,entity npc in squad.bodies)
            if("fdrlInfantryGrenades" in npc.s) grenades+=expect int(npc.s.fdrlInfantryGrenades)
        if(evidence.hits>=3) break
        wait 0.5
    }
    FDInfantry_Check(evidence.hits>0,"Native squad weapons did not damage the target")
    int grenades=0
    foreach(int slot,entity npc in squad.bodies)
        if("fdrlInfantryGrenades" in npc.s) grenades+=expect int(npc.s.fdrlInfantryGrenades)
    if(grenades==0) waitthread FDInfantry_GrenadeProbe(squad,rifle,enemy,stock)
    grenades="fdrlInfantryGrenades" in rifle.s?expect int(rifle.s.fdrlInfantryGrenades):grenades
    FDInfantry_Check(grenades>0,"No native grenade throw was observed")
    print("[FD-INFANTRY] PASS native rifle combat hits="+evidence.hits+"; native grenade projectiles="+grenades)
}

void function FDInfantry_GrenadeProbe(table squad,entity rifle,entity enemy,entity stock)
{
    if(IsValid(stock)) stock.Destroy()
    foreach(int slot,entity npc in clone expect table(squad.bodies))
        if(slot!=0 && IsValid(npc)) npc.Destroy()
    vector destination=enemy.GetOrigin()
    bool found=false
    for(int angle=0;angle<360;angle+=45)
    {
        vector ornull ground=NavMesh_ClampPointForHullWithExtents(rifle.GetOrigin()+AnglesToForward(<0,float(angle),0>)*900.0,HULL_HUMAN,<120,120,200>)
        if(ground==null || DistanceSqr(rifle.GetOrigin(),expect vector(ground))<800.0*800.0) continue
        TraceResults trace=TraceLine(rifle.EyePosition(),expect vector(ground)+<0,0,50>,[rifle,enemy],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
        if(trace.fraction<0.999) continue
        destination=expect vector(ground)
        found=true
        break
    }
    FDInfantry_Check(found,"No clear native grenade test range")
    enemy.SetOrigin(destination)
    enemy.SetVelocity(<0,0,0>)
    enemy.SetNPCMoveSpeedScale(0.01)
    rifle.SetNPCMoveSpeedScale(0.01)
    rifle.SetAngles(VectorToAngles(enemy.GetOrigin()-rifle.GetOrigin()))
    rifle.SetEnemy(enemy)
    rifle.LockEnemy(enemy)
    float deadline=Time()+60.0
    while(Time()<deadline && !("fdrlInfantryGrenades" in rifle.s))
    {
        FDInfantry_Check(IsValid(enemy) && IsAlive(enemy),"Grenade target died unexpectedly")
        enemy.SetHealth(50000)
        wait 0.25
    }
}
#endif
