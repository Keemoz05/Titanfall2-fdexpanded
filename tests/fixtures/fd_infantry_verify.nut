untyped
globalize_all_functions

void function FDInfantry_Check(var ok,string message) { if(!ok) throw message }

#if SERVER
table function FDInfantry_FullState(string buyer,int wave)
{
    table state=FDRL_InfantryNewState(buyer,wave)
    FDRL_InfantryApplyUpgrade(state); FDRL_InfantryApplyUpgrade(state)
    return state
}
#endif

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
        if(FDRL_ProfileNeedsChoice())
        {
            FDRL_CreateProfileChoice(false)
            waitthread FDRL_ProfileSubmitName()
        }
        while(FDRL_ProfileChanging()) WaitFrame()
        FDInfantry_Check(FDRL_ProfilesReady(),"Fresh test profile failed")
        CloseAllDialogs()
        FDSolo_Open(null)
        SetConVarInt("fd_solo_port",GetConVarInt("fd_infantry_port"))
        SetConVarString("fd_solo_map",GetConVarString("fd_infantry_map"))
        SetConVarString("fd_solo_playlist","fd_easy")
        print("[FD-INFANTRY] PASS UI fresh profile and normal start")
        if(["integration","retry-purchases"].contains(GetConVarString("fd_infantry_mode"))) thread FDInfantry_ShopUI()
        if(GetConVarString("fd_infantry_mode")=="progression") thread FDInfantry_ProgressionUI()
        if(GetConVarString("fd_infantry_mode")=="reinforcements") thread FDInfantry_CountdownUI()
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
        FDInfantry_Check(Hud_GetUTF8Text(Hud_GetChild(menu,"InfantryDetail"))=="500 coins","Squad price differs")
        FDInfantry_Check(Hud_IsEnabled(Hud_GetChild(menu,"Infantry")),"Fresh squad purchase disabled")
        if(GetConVarString("fd_infantry_mode")=="retry-purchases")
        {
            table state=FDInfantry_CommandState()
            FDInfantry_Check(!state.canBuy && state.command.supportBuy && Hud_IsEnabled(Hud_GetChild(menu,"Drones")),"Titan can buy both kinds of support at 1000 coins")
        }
        ClientCommand("jpeg fd_infantry_"+GetConVarString("fd_infantry_label")+"-shop")
        FDRL_CommandBuyUnit("militia_squad")
        FDRL_CommandBuyUnit("militia_squad")
        deadline=Time()+10.0
        while(!Hud_IsVisible(Hud_GetChild(menu,"InfantryAttack")) && Time()<deadline) wait 0.1
        FDInfantry_Check(Hud_IsVisible(Hud_GetChild(menu,"InfantryAttack")),"Shared ownership did not update")
        print("[FD-INFANTRY] PASS UI squad purchase, price, shared ownership and repeated click")
        SetConVarInt("fd_infantry_stage",2)
        CloseActiveMenu()
    }
    catch(ex) { print("[FD-INFANTRY] FAIL UI "+ex); SetConVarInt("fd_infantry_stage",-1) }
}
#endif

#if CLIENT
void function FDInfantry_ClientInit()
{
    if(GetConVarString("fd_infantry_mode")=="upgrade-access")
        AddServerToClientStringCommandCallback("fd_infantry_tab_check",void function(array<string> args) { FDRL_TestNativeTabDelayed() })
    if(GetConVarString("fd_infantry_mode")=="retry-purchases")
        AddServerToClientStringCommandCallback("fd_infantry_ready",void function(array<string> args) { GetLocalClientPlayer().ClientCommand("FD_ToggleReady true") })
    print("[FD-INFANTRY] PASS CLIENT compile")
}
#endif

#if SERVER
void function FDInfantry_ServerInit()
{
    if(GAMETYPE!="fd") return
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddCallback_EntitiesDidLoad(void function() { thread FDInfantry_Run() })
}

void function FDInfantry_BeginCombat(entity player)
{
    FDInfantry_Check(GetGlobalNetBool("FD_waitingForReady"),"Retry did not open the Ready phase")
    ServerToClientStringCommand(player,"fd_infantry_ready")
    float deadline=Time()+35.0
    while(!GetGlobalNetBool("FD_waveActive") && Time()<deadline) wait 0.1
    FDInfantry_Check(GetGlobalNetBool("FD_waveActive"),"Ready did not start combat")
    WaitFrame()
}

void function FDInfantry_LoseHarvester(int retries)
{
    entity harvester=GetGlobalNetEnt("FD_activeHarvester")
    int wave=GetGlobalNetInt("FD_currentWave")
    harvester.SetHealth(1)
    float deadline=Time()+50.0
    while(Time()<deadline && (GetGlobalNetEnt("FD_activeHarvester")==harvester || !GetGlobalNetBool("FD_waitingForReady"))) wait 0.1
    FDInfantry_Check(GetGameState()==eGameState.Playing && GetGlobalNetBool("FD_waitingForReady") && GetRoundsPlayed()==retries && GetGlobalNetInt("FD_currentWave")==wave,"Native Harvester loss did not retry the same wave")
}

void function FDInfantry_RetryPurchases(entity player)
{
    float deadline=Time()+90.0
    while(!GetGlobalNetBool("FD_waitingForReady") && Time()<deadline) wait 0.1
    FDInfantry_Check(FDRL_CanBuy(player) && !FDRL_InfantryPurchased(),"Fresh Pilot cannot buy infantry")
    SetMoneyForPlayer(player,1000)
    player.SetInvulnerable()
    waitthread FDInfantry_BeginCombat(player)
    entity point=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0]
    entity titan=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist("ion"),point.GetOrigin(),point.GetAngles())
    DispatchSpawn(titan)
    wait 0.3
    PilotBecomesTitan(player,titan)
    wait 0.5
    FDInfantry_Check(player.IsTitan() && FDRL_CanBuySupport(player),"Living Titan cannot buy infantry")
    player.SetInvulnerable()
    SetConVarInt("fd_infantry_stage",1)
    deadline=Time()+20.0
    while(GetConVarInt("fd_infantry_stage")==1 && Time()<deadline) wait 0.1
    FDInfantry_Check(GetConVarInt("fd_infantry_stage")==2 && GetPlayerMoney(player)==500 && FDRL_InfantryPurchased(),"Combat purchase did not charge 500 once")
    table first=expect table(fdrlInfantry.active)
    deadline=Time()+50.0
    while((first.aboard.len()<10 || !first.ships.len()) && Time()<deadline && first.bodies.len()==0) wait 0.05
    FDInfantry_Check(first.aboard.len()==10 && first.ships.len()==1,"One native dropship did not carry ten riflemen: aboard="+first.aboard.len()+" ships="+first.ships.len())
    array<entity> interrupted
    foreach(entity npc in first.aboard) interrupted.append(npc)
    entity ship=expect entity(first.ships[0])
    FDRL_AddWaveMoney(player,100)
    waitthread FDInfantry_LoseHarvester(1)
    FDInfantry_Check(FDRL_InfantryPurchased() && GetPlayerMoney(player)==500 && !IsValid(ship),"Retry lost paid squad, kept combat earnings, or left the ship alive")
    foreach(entity npc in interrupted) FDInfantry_Check(!IsValid(npc),"Old passenger survived Retry")
    table squad=expect table(fdrlInfantry.active)
    deadline=Time()+55.0
    while((squad.bodies.len()<10 || squad.busy) && Time()<deadline) wait 0.1
    FDInfantry_Check(squad.bodies.len()==10 && !squad.state.pending,"Paid squad did not deliver after Retry")
    entity rifle=expect entity(squad.bodies[0])
    rifle.SetHealth(37)
    foreach(entity npc in squad.bodies) npc.SetInvulnerable()
    player.SetInvulnerable()
    GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
    waitthread FDInfantry_BeginCombat(player)
    FDInfantry_Check(FDRL_InfantryBuyUpgrade(player,expect int(squad.orderRevision),1) && FDRL_InfantryBuyUpgrade(player,expect int(squad.orderRevision),2),"Combat upgrades failed")
    rifle.SetHealth(21)
    waitthread FDInfantry_LoseHarvester(2)
    table restored=expect table(fdrlInfantry.active)
    FDInfantry_Check(restored.state.rank==2 && restored.bodies.len()==10 && restored.state.slots[19].pending && GetPlayerMoney(player)==0,"Retry lost paid ranks, extra slots or fees")
    FDInfantry_Check((expect entity(restored.bodies[0])).GetHealth()==37,"Retry did not restore combat-start health")
    FDInfantry_Check(!FDRL_InfantryBuy(player),"Retry allowed a duplicate squad purchase")
    print("[FD-INFANTRY] PASS two native retries, paid Titan purchase, ten on one flight, health and ranks")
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
        if(GetConVarString("fd_infantry_mode")=="retry-purchases")
        {
            FDInfantry_RetryPurchases(player)
            print("[FD-INFANTRY] PASS SERVER finished")
            wait 0.5
            ServerCommand("quit")
            return
        }
        if(GetConVarString("fd_infantry_mode")=="upgrade-access")
        {
            FDInfantry_UpgradeAccess(player)
            wait 1.0
            print("[FD-INFANTRY] PASS SERVER finished")
            wait 0.5
            ServerCommand("quit")
            return
        }
        if(GetConVarString("fd_infantry_mode")=="progression")
        {
            waitthread FDInfantry_Progression(player)
            FDRL_InfantryClear()
            print("[FD-INFANTRY] PASS SERVER finished")
            wait 0.5
            ServerCommand("quit")
            return
        }
        if(GetConVarString("fd_infantry_mode")=="reinforcements")
        {
            FDInfantry_Reinforcements(player)
            print("[FD-INFANTRY] PASS SERVER finished")
            wait 0.5
            ServerCommand("quit")
            return
        }
        table state=FDInfantry_FullState(FDRL_PlayerIdentity(player),0)
        FDInfantry_Check(FDRL_InfantryStateValid(state),"Fresh state invalid")
        for(int count=1;count<=FDRL_INFANTRY_SIZE;count++)
        {
            table queue=FDInfantry_FullState("test",0)
            for(int slot=count;slot<FDRL_INFANTRY_SIZE;slot++) queue.slots[slot].pending=false
            int delivered=0
            while(delivered<count)
            {
                array batch=FDRL_InfantryReserve(queue,0)
                FDInfantry_Check(batch.len()==minint(10,count-delivered),"Wrong manifest size")
                foreach(int slot in batch) FDRL_InfantryArrived(queue,slot)
                delivered+=batch.len()
            }
            FDInfantry_Check(!queue.pending,"Manifest retained delivered passengers")
        }
        array reserved=FDRL_InfantryReserve(state,0)
        FDInfantry_Check(reserved.len()==10,"Full manifest reservation")
        FDRL_InfantryArrived(state,0)
        FDInfantry_Check(!FDRL_InfantryRefundable(state),"Partial delivery refundable")
        state.slots[0].health=23
        FDInfantry_Check(!FDRL_InfantryNewWave(state,0,true) && state.slots[0].health==23,"Retry granted upkeep")
        FDInfantry_Check(FDRL_InfantryNewWave(state,1,false) && state.slots[0].health==50,"New-wave healing missing")
        FDRL_InfantryLost(state,0)
        FDInfantry_Check(!state.slots[0].pending && !FDRL_InfantryNewWave(state,1,false),"Combat casualty triggered service")
        table saved=DecodeJSON(EncodeJSON(state),true)
        FDInfantry_Check(FDRL_InfantryStateValid(saved),"State JSON round trip invalid")
        saved.slots.append(clone saved.slots[0])
        FDInfantry_Check(!FDRL_InfantryStateValid(saved),"Oversize roster accepted")
        table legacy=FDInfantry_FullState("legacy_test",0)
        legacy.version=1
        legacy.slots=legacy.slots.slice(0,9)
        FDRL_InfantryArrived(legacy,5)
        legacy.slots[5].health=1000
        FDRL_InfantryArrived(legacy,6)
        legacy.slots[6].health=621
        FDInfantry_Check(FDRL_InfantryStateValid(legacy),"Old nine-slot checkpoint was rejected")
        FDRL_InfantryUpgradeState(legacy)
        FDInfantry_Check(FDRL_InfantryStateValid(legacy) && legacy.slots[6].health==75 && expect bool(legacy.slots[5].pending) && expect bool(legacy.slots[19].pending),"Squad save upgrade lost health caps, support state or reinforcement slots")
        table oldHealth=FDInfantry_FullState("old_health_test",0)
        foreach(int slot in [0,1,2,6,7]) FDRL_InfantryArrived(oldHealth,slot)
        oldHealth.slots[0].health=500; oldHealth.slots[6].health=750; oldHealth.slots[7].health=750
        oldHealth.slots[1].health=23
        FDRL_InfantryLost(oldHealth,2)
        FDInfantry_Check(FDRL_InfantryStateValid(oldHealth),"Former 500/750-health checkpoint rejected")
        FDRL_InfantryUpgradeState(oldHealth)
        FDInfantry_Check(oldHealth.slots[0].health==50 && oldHealth.slots[6].health==75 && oldHealth.slots[7].health==75 && oldHealth.slots[1].health==23 && oldHealth.slots[2].health==0,"Old health migration healed wounded/dead soldiers or kept former caps")
        table wiped=FDInfantry_FullState("wipe_test",0)
        for(int slot=0;slot<FDRL_INFANTRY_SIZE;slot++) { FDRL_InfantryArrived(wiped,slot); FDRL_InfantryLost(wiped,slot) }
        FDInfantry_Check(!wiped.pending && !FDRL_InfantryReserve(wiped,0).len(),"Wipe dispatched during combat")
        FDInfantry_Check(FDRL_InfantryReinforce(wiped) && FDRL_InfantryStateValid(wiped),"Combat wipe requests replacement")
        FDInfantry_Check(FDRL_InfantryReserve(wiped,0,true).len()==0,"Cooldown allowed an early replacement")
        wiped.reinforce=0.0
        FDInfantry_Check(FDRL_InfantryReserve(wiped,0,true).len()==10,"Wrong single-ship replacement capacity")
        table failed=FDInfantry_FullState("refund_test",0)
        FDInfantry_Check(FDRL_InfantryMarkRefunded(failed) && !FDRL_InfantryMarkRefunded(failed) && FDRL_InfantryStateValid(failed),"Refund not exactly once")
        FDInfantry_Check(!FDRL_InfantryMarkRefunded(state),"Partial arrival received full refund")
        print("[FD-INFANTRY] PASS batch manifests 1-20, legacy save, reservations, refund guard, upkeep and retry")
        vector origin=harvester.GetOrigin()+<300,0,32>
        entity soldier=CreateNPCFromAISettings("npc_fd_militia_support",TEAM_MILITIA,origin,<0,0,0>)
        created.append(soldier)
        DispatchSpawn(soldier)
        wait 0.5
        FDInfantry_Check(IsAlive(soldier) && soldier.GetHealth()==50 && soldier.GetMaxHealth()==50,"Native friendly grunt creation/HP failed")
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
            int expectedHealth=role==6 || role==7?75:50
            FDInfantry_Check(npc.GetHealth()==expectedHealth && npc.GetMaxHealth()==expectedHealth,"Native role health differs: "+role)
            FDInfantry_Check(npc.LookupSequence("pt_dropship_rider_L_A_idle")>=0,"Role lacks dropship idle: "+role)
            print("[FD-INFANTRY] PASS role model "+role+" "+npc.GetModelName())
        }
        table live=FDRL_InfantryAttach(FDInfantry_FullState(FDRL_PlayerIdentity(player),0))
        fdrlInfantry.wave=0
        fdrlInfantry.intermission=true
        waitthread FDRL_InfantryDeliver(live)
        // Real occupants can temporarily block the next checked dismount route.
        // Exercise production retries instead of requiring every pair at once.
        deadline=Time()+100.0
        while(live.bodies.len()<FDRL_INFANTRY_SIZE && Time()<deadline) wait 0.5
        FDInfantry_Check(live.bodies.len()==FDRL_INFANTRY_SIZE,"Sequential deliveries did not deploy 20 soldiers: "+live.bodies.len())
        foreach(int slot,entity npc in live.bodies)
        {
            FDInfantry_Check(IsAlive(npc) && npc.GetHealth()==FDRL_InfantryHealth(slot),"Post-deployment role HP differs")
            FDInfantry_Check(!npc.GetNPCFlag(NPC_USE_SHOOTING_COVER),"Deployed soldier entered shooting cover: "+slot)
            bool hasArcher=false
            foreach(entity gun in npc.GetMainWeapons()) if(gun.GetWeaponClassName()=="mp_weapon_rocket_launcher") hasArcher=true
            FDInfantry_Check(hasArcher,"Deployed soldier lacks an Archer: "+slot)
        }
        print("[FD-INFANTRY] PASS actual sequential delivery of 20 soldiers, Archers and role HP")
        if(GetConVarString("fd_infantry_mode")=="crash") waitthread FDInfantry_Crash(player,live,created)
        table oldRoster=expect table(FDRL_InfantryCapture())
        oldRoster.slots[0].health=500; oldRoster.slots[1].health=23
        oldRoster.slots[6].health=750; oldRoster.slots[7].health=750
        FDRL_InfantryRestore(oldRoster)
        live=expect table(fdrlInfantry.active)
        FDInfantry_Check(live.bodies.len()==20 && (expect entity(live.bodies[0])).GetHealth()==50 &&
            (expect entity(live.bodies[1])).GetHealth()==23 && (expect entity(live.bodies[6])).GetHealth()==75 &&
            (expect entity(live.bodies[7])).GetHealth()==75 && live.state.slots[0].health==50,"Native old-roster restore lost soldiers, wounded condition or new caps")
        print("[FD-INFANTRY] PASS native older 500/750-health roster restore at 50/75 caps; wounded survivor kept at 23")
        foreach(entity npc in live.bodies)
            FDInfantry_Check(!npc.GetNPCFlag(NPC_USE_SHOOTING_COVER),"Restored soldier entered shooting cover")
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

void function FDInfantry_Crash(entity player,table squad,array<entity> created)
{
    foreach(entity npc in created) if(IsValid(npc)) npc.Destroy()
    created.clear()
    foreach(entity npc in squad.bodies) npc.SetInvulnerable()
    FDInfantry_Check(!FDRL_InfantryLandingClear(FDRL_InfantryHome()),"Harvester accepted as landing ground")
    entity rifle=expect entity(squad.bodies[0])
    vector ornull target=null
    for(int heading=0;heading<360;heading+=15)
    {
        vector ornull ground=NavMesh_ClampPointForHullWithExtents(FDRL_InfantryHome()+AnglesToForward(<0,float(heading),0>)*1900.0,HULL_HUMAN,<160,160,384>)
        if(ground==null || !FDRL_InfantryLandingClear(expect vector(ground)) || !NavMesh_IsPosReachableForAI(rifle,expect vector(ground))) continue
        target=ground; break
    }
    FDInfantry_Check(target!=null,"No reachable crash stress target")
    entity enemy=CreateNPCFromAISettings("npc_soldier",TEAM_IMC,expect vector(target),<0,0,0>)
    DispatchSpawn(enemy)
    created.append(enemy)
    TakeAllWeapons(enemy)
    enemy.EnableNPCFlag(NPC_IGNORE_ALL)
    enemy.SetNPCMoveSpeedScale(0.01)
    enemy.SetMaxHealth(100000); enemy.SetHealth(100000)
    table evidence={hits=0}
    AddEntityCallback_OnDamaged(enemy,void function(entity victim,var info) : (evidence)
    {
        entity attacker=DamageInfo_GetAttacker(info)
        if(IsValid(attacker) && "fdrlInfantrySlot" in attacker.s) evidence.hits++
        DamageInfo_SetDamage(info,0.0)
    })
    // A solid body occupying otherwise valid ground must reject a landing.
    FDInfantry_Check(!FDRL_InfantryLandingClear(enemy.GetOrigin()),"Occupied ground accepted as landing")
    fdrlInfantry.intermission=false
    int checks=0
    int dangerSchedules=0
    int orders=0
    float deadline=Time()+90.0
    float nextOrder=0.0
    float nextDanger=Time()+2.0
    entity danger=null
    while(Time()<deadline)
    {
        if(Time()>=nextOrder)
        {
            string order=orders%2==0?"attack":"defend"
            FDInfantry_Check(FDRL_InfantryCommand(player,expect int(squad.orderRevision),order),"Crash stress order rejected")
            orders++
            nextOrder=Time()+6.0
        }
        if(Time()>=nextDanger)
        {
            if(IsValid(danger)) danger.Destroy()
            danger=CreateScriptRef(rifle.GetOrigin()+<120,0,0>)
            AI_CreateDangerousArea(danger,danger,220.0,TEAM_IMC,true,false)
            nextDanger=Time()+9.0
        }
        foreach(entity npc in squad.bodies)
        {
            FDInfantry_Check(IsValid(npc) && IsAlive(npc) && !npc.GetNPCFlag(NPC_USE_SHOOTING_COVER),"Shooting cover enabled during order/return")
            string schedule=npc.GetCurScheduleName()
            FDInfantry_Check(schedule.find("SHOOTING_COVER")==null,"Native shooting-cover schedule selected")
            if(schedule=="SCHED_DISPLACE_FROM_DANGEROUS_AREA") dangerSchedules++
            checks++
        }
        wait 0.25
    }
    if(IsValid(danger)) danger.Destroy()
    FDInfantry_Check(evidence.hits>0,"No real infantry shots hit during crash stress")
    FDInfantry_Check(dangerSchedules>0,"Native danger avoidance was not exercised")
    // The same runtime cover guard applies to Retry and direct saved restoration.
    FDRL_InfantryStartWave()
    FDRL_InfantryFailWave()
    FDRL_InfantryPreWave(0,true)
    table restored=expect table(fdrlInfantry.active)
    FDInfantry_Check(restored.bodies.len()==20,"Retry lost stress squad")
    foreach(entity npc in restored.bodies)
        FDInfantry_Check(!npc.GetNPCFlag(NPC_USE_SHOOTING_COVER),"Retry enabled shooting cover")
    print("[FD-INFANTRY] PASS cover crash stress: 90 seconds, orders="+orders+" checks="+checks+" hits="+evidence.hits+" danger="+dangerSchedules+"; Retry restored 20 without cover")
}

void function FDInfantry_Integration(entity player,table live,array<entity> created)
{
    // Real delivered bodies are used for repeated restore and combat-start retry.
    entity rifle=expect entity(live.bodies[0])
    rifle.SetHealth(37)
    live.domeReady=Time()+34.0
    live.batteryReady=Time()+49.0
    table saved=expect table(FDRL_InfantryCapture())
    for(int repeat=0;repeat<2;repeat++)
    {
        FDRL_InfantryRestore(saved)
        table restored=expect table(fdrlInfantry.active)
        FDInfantry_Check(restored.bodies.len()==FDRL_INFANTRY_SIZE && (expect entity(restored.bodies[0])).GetHealth()==37,"Repeated restore duplicated/healed soldiers")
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
    FDInfantry_Check(body.GetHealth()==37,"Retry granted extra healing")
    FDRL_InfantryPreWave(1,false)
    FDInfantry_Check(body.GetHealth()==50,"New wave did not heal survivor")
    body.SetHealth(37)
    FDRL_InfantryPreWave(1,false)
    FDInfantry_Check(body.GetHealth()==37,"Repeated pre-wave healed twice")
    table checkpoint=DecodeJSON(EncodeJSON(FDRL_CaptureCheckpoint()),true)
    FDInfantry_Check(FDRL_CheckpointValid(checkpoint),"Team checkpoint with squad is invalid")
    FDInfantry_Check(FDRL_StoreSave("run",expect string(checkpoint.identity),checkpoint),"Squad checkpoint write failed")
    table loaded=FDRL_StoreLoad("run",true)
    FDInfantry_Check(loaded.payload.infantry.slots[0].health==37,"Disk checkpoint lost squad condition")
    delete checkpoint.infantry
    FDInfantry_Check(FDRL_CheckpointValid(checkpoint),"Older checkpoint without squad rejected")
    print("[FD-INFANTRY] PASS repeated restore, combat-start retry, once-only upkeep and disk checkpoint")

    // A combat purchase starts delivery, stays paid and reserves the team slot.
    FDRL_InfantryClear()
    AddMoneyToPlayer(player,5000-GetPlayerMoney(player))
    fdrlInfantry.intermission=false
    FDRL_PushUI(player,"update")
    SetConVarInt("fd_infantry_stage",1)
    float deadline=Time()+25.0
    while(GetConVarInt("fd_infantry_stage")==1 && Time()<deadline) wait 0.1
    FDInfantry_Check(GetConVarInt("fd_infantry_stage")==2,"UI purchase stage failed")
    FDInfantry_Check(GetPlayerMoney(player)==4500 && fdrlInfantry.active.bodies.len()==0 && expect bool(fdrlInfantry.active.state.pending),"Combat order did not reserve the shared squad")
    FDRL_InfantryFailWave()
    FDInfantry_Check(FDRL_InfantryPurchased() && expect bool(FDRL_InfantryCapture().pending),"Queued order lost on failure")
    FDInfantry_Check(!FDRL_InfantryBuy(player) && GetPlayerMoney(player)==4500,"Failure allowed duplicate purchase")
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
    FDInfantry_Check(IsValid(squad.shield) && squad.domeReady>Time()+4.0 && squad.domeReady<=Time()+30.0,"Native dome did not trigger with a 30-second recharge")
    table shieldSave=expect table(FDRL_InfantryCapture())
    FDInfantry_Check("shield" in shieldSave && shieldSave.shield.remaining<=8.0,"Active dome was not captured")
    engineer.Destroy()
    wait 0.3
    FDInfantry_Check(IsValid(squad.shield),"Engineer loss destroyed independent dome")
    FDRL_InfantryRestore(shieldSave)
    squad=expect table(fdrlInfantry.active)
    FDInfantry_Check(IsValid(squad.shield) && squad.shieldUntil<=Time()+8.0,"Dome restore renewed or lost shield")

    // A real ground prop is consumed automatically, with the old service amount.
    entity technician=expect entity(squad.bodies[7])
    vector techOrigin=technician.GetOrigin()
    entity titan=CreateNPCTitan("titan_atlas_tracker",TEAM_MILITIA,techOrigin+<220,0,0>,<0,0,0>)
    SetSpawnOption_AISettings(titan,"npc_titan_atlas_tracker")
    DispatchSpawn(titan)
    created.append(titan)
    titan.EnableNPCFlag(NPC_IGNORE_ALL)
    titan.SetNPCMoveSpeedScale(0.01)
    titan.AssaultPointClamped(titan.GetOrigin())
    titan.SetHealth(int(titan.GetMaxHealth()*0.4))
    titan.GetTitanSoul().SetShieldHealth(0)
    int before=titan.GetHealth()
    float core=titan.GetTitanSoul().GetNextCoreChargeAvailable()
    squad.batteryReady=Time()
    squad.patient=titan; squad.offerUntil=Time()+20.0
    FDRL_InfantryBatterySupport(squad)
    FDInfantry_Check(IsValid(squad.groundBattery) && titan.GetHealth()==before,"Technician did not drop a ground battery")
    entity battery=expect entity(squad.groundBattery)
    titan.SetOrigin(battery.GetOrigin())
    FDRL_InfantryPickupBattery(squad)
    int amount=int(GetSegmentHealthForTitan(titan)*GetCurrentPlaylistVarFloat("battery_health_frac",0.5))
    FDInfantry_Check(!IsValid(battery) && titan.GetHealth()==before+amount && titan.GetTitanSoul().GetShieldHealth()==titan.GetTitanSoul().GetShieldHealthMax(),"Automatic battery health/shields differ")
    FDInfantry_Check(squad.batteryReady>Time()+59.0 && fabs(titan.GetTitanSoul().GetNextCoreChargeAvailable()-core)<0.001,"Battery cooldown or Core changed incorrectly")
    FDRL_InfantryPickupBattery(squad)
    FDInfantry_Check(titan.GetHealth()==before+amount,"Battery healed twice")
    print("[FD-INFANTRY] PASS support and lifecycle: native dome, engineer loss, saved duration, ground battery pickup/cooldown/no Core")

    FDRL_InfantryClear()
    fdrlInfantry.wave=2
    fdrlInfantry.intermission=true
    table interrupted=FDRL_InfantryAttach(FDInfantry_FullState(FDRL_PlayerIdentity(player),2))
    thread FDRL_InfantryDeliver(interrupted)
    deadline=Time()+15.0
    while(!interrupted.aboard.len() && Time()<deadline) wait 0.1
    FDInfantry_Check(interrupted.aboard.len()>0,"No transport available for interruption check")
    FDRL_InfantryStartWave()
    wait 0.5
    FDInfantry_Check(interrupted.aboard.len()>0 || interrupted.bodies.len()>0,"Combat start cancelled airborne passengers")
    FDInfantry_Check(expect bool(FDRL_InfantryCapture().pending),"Airborne passengers lost their reservation")
    FDRL_InfantryClear()
    wait 2.0
    foreach(entity npc in GetNPCArrayByClass("npc_soldier"))
        FDInfantry_Check(npc.GetTargetName()!="fd_militia_support","Stale delivery recreated soldiers after cleanup")
    print("[FD-INFANTRY] PASS combat-start transport continuation and stale callback cleanup")
}

void function FDInfantry_WipedSave(entity player)
{
    table wiped=FDRL_InfantryNewState(FDRL_PlayerIdentity(player),2)
    for(int slot=0;slot<FDRL_INFANTRY_SIZE;slot++)
    {
        if(!FDRL_InfantrySlotUnlocked(wiped,slot)) continue
        FDRL_InfantryArrived(wiped,slot)
        FDRL_InfantryLost(wiped,slot)
    }
    FDInfantry_Check(FDRL_InfantryStateValid(wiped),"Wiped checkpoint invalid")
    FDRL_InfantryRestore(wiped)
    table squad=expect table(fdrlInfantry.active)
    FDInfantry_Check(squad.bodies.len()==0 && squad.state.refill==true && squad.resupplyAt>=Time()+49.0,"Restored wipeout did not restart its queue")
    // Force a failed transport after route selection, then exercise the retry.
    bool dropshipsDisabled=Flag("DisableDropships")
    FlagSet("DisableDropships")
    squad.resupplyAt=Time()+0.2
    float deadline=Time()+15.0
    while(squad.routeRetryAt<=Time() && Time()<deadline) wait 0.1
    FDInfantry_Check(squad.bodies.len()==0 && squad.resupplyAt<=Time() && squad.routeRetryAt>=Time()+4.0 &&
        player.s.fdrlShopMessage=="Waiting for safe arrival.","Failed transport consumed a full resupply interval or found no route")
    deadline=Time()+45.0
    while((squad.bodies.len()<10 || squad.busy) && Time()<deadline) wait 0.1
    if(!dropshipsDisabled) FlagClear("DisableDropships")
    FDInfantry_Check(squad.bodies.len()==10 && !squad.state.refill,"Restored wipeout did not receive ten reinforcements")
    FDRL_InfantryClear()
    print("[FD-INFANTRY] PASS wiped save restarted resupply, retried two empty transports and received ten soldiers on safe ground")
}

void function FDInfantry_Combat(entity player,entity harvester,array<entity> created)
{
    table state=FDInfantry_FullState(FDRL_PlayerIdentity(player),0)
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
