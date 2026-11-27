untyped
globalize_all_functions

#if UI
void function FDInfantry_CountdownUI()
{
    try
    {
        float deadline=Time()+290.0
        while(GetConVarInt("fd_infantry_stage")!=7 && Time()<deadline) wait 0.1
        FDInfantry_Check(GetConVarInt("fd_infantry_stage")==7,"Countdown stage missing")
        CloseAllDialogs(); CloseAllInGameMenus()
        ClientCommand("cmd fd_command open")
        deadline=Time()+8.0
        while(!FDRL_CommandVisible() && Time()<deadline) wait 0.1
        FDInfantry_Check(FDRL_CommandVisible(),"Countdown Command Centre did not open")
        var menu=GetMenu("FDRLCommandMenu")
        var label=Hud_GetChild(menu,"InfantryStatus")
        var rank=Hud_GetChild(menu,"InfantryRank")
        string initial=Hud_GetUTF8Text(label)
        FDInfantry_Check(Hud_IsVisible(label) && initial.find("Resupply in ")==0 &&
            Hud_GetTextWidth(label)<=Hud_GetWidth(label) && Hud_GetTextWidth(rank)<=Hud_GetWidth(rank),
            "Infantry countdown or upgrade count missing or clipped")
        wait 1.2
        FDInfantry_Check(Hud_GetUTF8Text(label)!=initial,"Infantry countdown did not tick")
        ClientCommand("jpeg fd_infantry_"+GetConVarString("fd_infantry_label")+"-countdown")
        wait 0.3
        CloseActiveMenu()
        print("[FD-INFANTRY] PASS UI live infantry countdown")
    }
    catch(ex) { print("[FD-INFANTRY] FAIL UI "+ex) }
}

void function FDInfantry_ProgressionUI()
{
    try
    {
        float deadline=Time()+300.0
        while(GetConVarInt("fd_infantry_stage")!=3 && Time()<deadline) wait 0.1
        FDInfantry_Check(GetConVarInt("fd_infantry_stage")==3,"Upgrade UI stage missing")
        CloseAllDialogs(); CloseAllInGameMenus()
        ClientCommand("cmd fd_command open")
        deadline=Time()+10.0
        while(!FDRL_CommandVisible() && Time()<deadline) wait 0.1
        FDInfantry_Check(FDRL_CommandVisible(),"Upgrade Command did not open")
        var menu=GetMenu("FDRLCommandMenu")
        var upgrade=Hud_GetChild(menu,"InfantryUpgrade")
        foreach(int rank in [1,2])
        {
            if(rank==2)
            {
                deadline=Time()+210.0
                while(GetConVarInt("fd_infantry_stage")!=5 && Time()<deadline) wait 0.1
                FDInfantry_Check(GetConVarInt("fd_infantry_stage")==5,"Second upgrade stage missing")
                wait 0.4
            }
            FDInfantry_Check(Hud_IsVisible(upgrade) && Hud_IsEnabled(upgrade),"Upgrade button unavailable")
            FDInfantry_Check(!Hud_IsVisible(Hud_GetChild(menu,"Infantry")),"Owned purchase hit area still overlaps Upgrade")
            FDInfantry_Check(Hud_GetUTF8Text(Hud_GetChild(menu,"InfantryUpgradeText"))=="UPGRADE "+FDRL_InfantryUpgradePrice(rank),"Upgrade price missing")
            foreach(string name in ["InfantryText","InfantryDetail","InfantryUpgradeText"])
            {
                var label=Hud_GetChild(menu,name)
                FDInfantry_Check(Hud_GetTextWidth(label)<=Hud_GetWidth(label)+1,"Infantry text clipped: "+name)
            }
            Hud_SetFocused(upgrade)
            FDRL_CommandPaint("InfantryUpgrade",true)
            var tip=Hud_GetChild(menu,"CommandTipBack")
            FDInfantry_Check(Hud_IsVisible(tip) && Hud_GetY(tip)+Hud_GetHeight(tip)<Hud_GetY(upgrade),"Upgrade tip is not above the button")
            ClientCommand("jpeg fd_infantry_"+GetConVarString("fd_infantry_label")+"-upgrade"+rank)
            wait 0.2
            FDRL_CommandInfantryUpgrade()
            FDRL_CommandInfantryUpgrade()
            deadline=Time()+10.0
            while(FDInfantry_CommandState().command.infantryRank!=rank && Time()<deadline) wait 0.1
            FDInfantry_Check(FDInfantry_CommandState().command.infantryRank==rank,"Upgrade not acknowledged")
            SetConVarInt("fd_infantry_stage",rank==1?4:6)
        }
        FDInfantry_Check(!Hud_IsVisible(upgrade),"Maxed upgrade button still visible")
        print("[FD-INFANTRY] PASS UI infantry upgrades, price, native text bounds and maxed state")
        CloseActiveMenu()
    }
    catch(ex) { print("[FD-INFANTRY] FAIL UI "+ex); SetConVarInt("fd_infantry_stage",-1) }
}
#endif

#if SERVER
void function FDInfantry_UpgradeAccess(entity player)
{
    float deadline=Time()+90.0
    while((!FDRL_CanBuy(player) || FDRL_Run(player).prepared<0) && Time()<deadline) wait 0.1
    FDInfantry_Check(FDRL_CanBuy(player) && FDRL_Run(player).prepared>=0,"Normal first preparation did not finish")
    ServerToClientStringCommand(player,"fd_infantry_tab_check")
    entity old=player.GetPetTitan()
    if(IsValid(old)) old.Destroy()
    entity titan=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist("ion"),player.GetOrigin(),<0,0,0>)
    DispatchSpawn(titan)
    wait 0.3
    PilotBecomesTitan(player,titan)
    wait 0.5
    FDInfantry_Check(player.IsTitan() && !FDRL_CanBuy(player),"Host did not become a Titan")

    // Reserve an initial delivery and keep it pending while both purchases run.
    table squad=FDRL_InfantryAttach(FDRL_InfantryNewState(FDRL_PlayerIdentity(player),0))
    squad.routeRetryAt=Time()+25.0
    AddMoneyToPlayer(player,FDRL_InfantryUpgradePrice(1)+FDRL_InfantryUpgradePrice(2)-1-GetPlayerMoney(player))
    int revision=expect int(squad.orderRevision)
    FDInfantry_Check(FDRL_CommandState(player).infantryUpgrade==true && FDRL_InfantryBuyUpgrade(player,revision,1),"Titan could not upgrade before the first landing")
    FDInfantry_Check(!squad.state.everDelivered && !FDRL_InfantryRefundable(expect table(squad.state)),"Early paid upgrade could be lost on a failed flight")
    FDInfantry_Check(!FDRL_InfantryBuyUpgrade(player,revision,2),"Stale request bought the next rank")
    player.Die(svGlobal.worldspawn,svGlobal.worldspawn,{scriptType=DF_SKIP_DAMAGE_PROT|DF_SKIPS_DOOMED_STATE|DF_GIB,damageSourceId=eDamageSourceId.round_end})
    revision=expect int(squad.orderRevision)
    FDInfantry_Check(!IsAlive(player) && FDRL_CommandState(player).infantryUpgrade==true &&
        !FDRL_InfantryBuyUpgrade(player,revision,2) && GetPlayerMoney(player)==FDRL_InfantryUpgradePrice(2)-1,"Dead host eligibility or price check differs")
    AddMoneyToPlayer(player,1)
    FDInfantry_Check(FDRL_InfantryBuyUpgrade(player,revision,2) && squad.state.rank==2 && GetPlayerMoney(player)==0,"Dead host could not upgrade before the first landing")
    FDInfantry_Check(!FDRL_InfantryUpgradeAvailable(player) && FDRL_InfantryStateValid(expect table(squad.state)),"Rank cap or saved early upgrades differ")
    FDRL_InfantryClear()
    print("[FD-INFANTRY] PASS early upgrades as Titan and dead host, price, revision, rank cap and paid delivery protection")
}

void function FDInfantry_VerifyWipeout(table squad)
{
    float deadline=Time()+65.0
    while((squad.bodies.len()<12 || squad.busy) && Time()<deadline) wait 0.1
    FDInfantry_Check(squad.bodies.len()==12 && !squad.busy && FDRL_InfantryCapacity(expect table(squad.state))==12 &&
        (FDRL_INFANTRY_ENGINEER in squad.bodies) && (FDRL_INFANTRY_TECHNICIAN in squad.bodies),"First upgrade did not deliver both specialists")
    entity engineer=expect entity(squad.bodies[FDRL_INFANTRY_ENGINEER])
    FDInfantry_Check(engineer.GetMaxHealth()==75,"Delivered engineer has wrong health")
    print("[FD-INFANTRY] PASS Upgrade 1 delivered both specialists")
    foreach(entity npc in clone expect table(squad.bodies))
        npc.Die(svGlobal.worldspawn,svGlobal.worldspawn,{scriptType=DF_SKIP_DAMAGE_PROT|DF_GIB,damageSourceId=eDamageSourceId.damagedef_suicide})
    FDInfantry_Check(squad.bodies.len()==0 && squad.state.refill==true && squad.resupplyAt>=Time()+39.0 && !squad.busy,"Wipeout did not start the 40-second timer")
    float firstDue=expect float(squad.resupplyAt)
    if(GetConVarString("fd_infantry_mode")=="reinforcements") SetConVarInt("fd_infantry_stage",7)
    deadline=firstDue+75.0
    int maximumShips=0
    int maximumAboard=0
    while(Time()<deadline && (squad.bodies.len()<10 || squad.busy))
    {
        maximumShips=maxint(maximumShips,squad.ships.len())
        maximumAboard=maxint(maximumAboard,squad.aboard.len())
        if(Time()<firstDue-0.1) FDInfantry_Check(!squad.busy && squad.bodies.len()==0,"Wipeout replacements arrived before the deadline")
        wait 0.1
    }
    FDInfantry_Check(squad.bodies.len()==10 && squad.state.refill==true && maximumShips==1 && maximumAboard<=10,"Wipeout resupply did not finish the first ten-soldier batch")
    FDInfantry_Check(squad.resupplyAt>=Time()+39.0,"Next resupply interval did not start after flight completion")
    print("[FD-INFANTRY] PASS full wipeout, real 40-second deadline, ten replacements and continued refill above five")
}

void function FDInfantry_Reinforcements(entity player)
{
    float deadline=Time()+90.0
    while((!FDRL_CanBuy(player) || FDRL_Run(player).prepared<0) && Time()<deadline) wait 0.1
    FDInfantry_Check(FDRL_CanBuy(player) && FDRL_Run(player).prepared>=0,"Normal first preparation did not finish")
    table state=FDRL_InfantryNewState(FDRL_PlayerIdentity(player),0)
    vector home=FDRL_InfantryHome()
    vector ornull post=null
    for(int heading=0;heading<360;heading+=30)
    {
        vector desired=home+AnglesToForward(<0,float(heading),0>)*850.0
        vector ornull point=NavMesh_ClampPointForHullWithExtents(desired,HULL_HUMAN,<160,160,384>)
        if(point!=null && FDRL_InfantryClearOfHarvester(expect vector(point),100.0)) { post=point; break }
    }
    FDInfantry_Check(post!=null,"No clear infantry fixture post")
    for(int slot=0;slot<FDRL_INFANTRY_SIZE;slot++)
    {
        if(!FDRL_InfantrySlotUnlocked(state,slot)) continue
        FDRL_InfantryArrived(state,slot)
        state.slots[slot].origin=FDRL_VectorData(expect vector(post)+<float(slot%5)*45.0,float(slot/5)*45.0,0>)
    }
    FDRL_InfantryRestore(state)
    table squad=expect table(fdrlInfantry.active)
    FDRL_InfantryStartWave()
    entity casualty=expect entity(squad.bodies[9])
    casualty.Die(svGlobal.worldspawn,svGlobal.worldspawn,{damageSourceId=eDamageSourceId.damagedef_crush})
    wait 0.2
    FDInfantry_Check(squad.bodies.len()==9 && squad.state.refill && squad.state.slots[9].pending &&
        squad.resupplyAt>Time()+48.0,"A single death starts the 50-second resupply timer")
    squad.resupplyAt=Time()
    deadline=Time()+45.0
    while((squad.bodies.len()<10 || squad.busy) && Time()<deadline) wait 0.1
    FDInfantry_Check(squad.bodies.len()==10 && !squad.state.refill,"Single-casualty flight restored the squad")
    print("[FD-INFANTRY] PASS a single missing soldier starts resupply and returns by dropship")
    FDInfantry_Check(FDRL_InfantryBuyUpgrade(player,expect int(squad.orderRevision),1),"First upgrade failed")
    FDInfantry_VerifyWipeout(squad)
    FDInfantry_WipedSave(player)
    FDInfantry_InterruptedBatch(player)
}

void function FDInfantry_InterruptedBatch(entity player)
{
    table state=FDRL_InfantryNewState(FDRL_PlayerIdentity(player),0)
    table squad=FDRL_InfantryAttach(state)
    float deadline=Time()+45.0
    while(!squad.aboard.len() && Time()<deadline) wait 0.1
    FDInfantry_Check(squad.aboard.len()>0 && squad.reserved.len()==10 && squad.ships.len()<=1,"No active single-ship batch")
    int firstSlot=expect int(squad.reserved[0])
    bool rejected=false
    try { FDRL_InfantryCreate(squad,{},firstSlot,TEAM_MILITIA,FDRL_InfantryHome(),<0,0,0>) }
    catch(ex) { rejected=true }
    FDInfantry_Check(rejected,"An old delivery could reserve a slot in the current flight")
    FDRL_InfantryStartWave()
    FDInfantry_Check(squad.aboard.len()>0,"Ready cancelled active passengers")
    FDRL_InfantryPreWave(1,false)
    FDInfantry_Check(squad.aboard.len()>0,"Normal wave transition cancelled active passengers")
    table inFlight=expect table(FDRL_InfantryCapture())
    FDInfantry_Check(FDRL_InfantryStateValid(inFlight) && inFlight.pending==true && inFlight.everDelivered==false,"In-flight save lost unlanded passengers")
    FDRL_InfantryFailWave()
    FDRL_InfantryPreWave(0,true)
    table retried=expect table(fdrlInfantry.active)
    FDInfantry_Check(retried!=squad && squad.aboard.len()==0 && squad.ships.len()==0 && retried.bodies.len()==0,"Retry left old passengers or granted bodies")
    FDInfantry_Check(retried.state.pending==true,"Retry lost its queued initial recruits")
    FDRL_InfantryRestore(DecodeJSON(EncodeJSON(inFlight),true))
    table resumed=expect table(fdrlInfantry.active)
    deadline=Time()+110.0
    int maximumShips=0
    while((resumed.bodies.len()<10 || resumed.busy) && Time()<deadline)
    {
        maximumShips=maxint(maximumShips,resumed.ships.len())
        wait 0.1
    }
    FDInfantry_Check(resumed.bodies.len()==10 && maximumShips<=1 && !resumed.state.pending &&
        squad.bodies.len()==0 && retried.bodies.len()==0,"Restored queue duplicated soldiers or dropped pending slots")
    table older=expect table(FDRL_InfantryCapture())
    delete older.deliveryFailures
    FDRL_InfantryApplyUpgrade(older); FDRL_InfantryApplyUpgrade(older)
    for(int slot=0;slot<FDRL_INFANTRY_SIZE;slot++)
    {
        FDRL_InfantryArrived(older,slot)
        FDRL_InfantryLost(older,slot)
    }
    FDInfantry_Check(FDRL_InfantryReinforce(older) && older.reinforce==30.0,"Max rank cooldown differs")
    older.reinforce=55.0
    older.routeRetry=30.0
    FDRL_InfantryRestore(older)
    table maxed=expect table(fdrlInfantry.active)
    FDInfantry_Check(maxed.resupplyAt<=Time()+30.0 && maxed.resupplyAt>Time()+29.0 &&
        maxed.routeRetryAt<=Time()+5.0 && maxed.routeRetryAt>Time()+4.0,"Legacy save keeps an outdated wait")
    float due=expect float(maxed.resupplyAt)
    deadline=due+70.0
    while((maxed.bodies.len()<10 || maxed.busy) && Time()<deadline)
    {
        if(Time()<due-0.1) FDInfantry_Check(!maxed.busy && maxed.bodies.len()==0,"Max rank dispatched before 30 seconds")
        wait 0.1
    }
    FDInfantry_Check(maxed.bodies.len()==10 && maxed.resupplyAt>=Time()+29.0,"Max rank did not deliver after 30 seconds")
    FDRL_InfantryClear()
    print("[FD-INFANTRY] PASS wave transition, in-flight capture, Retry cleanup, sequential restored delivery and real max-rank wait")
}

void function FDInfantry_Progression(entity player)
{
    float readyDeadline=Time()+60.0
    while((!FDRL_CanBuy(player) || FDRL_Run(player).prepared<0) && Time()<readyDeadline) wait 0.1
    FDInfantry_Check(FDRL_CanBuy(player) && FDRL_Run(player).prepared>=0,"Normal first preparation did not finish")
    table fresh=FDRL_InfantryNewState(FDRL_PlayerIdentity(player),0)
    FDInfantry_Check(FDRL_InfantryStateValid(fresh) && FDRL_InfantryCapacity(fresh)==10 &&
        !FDRL_InfantryArchers(fresh) && FDRL_InfantryInterval(fresh)==50.0,"Base infantry rules differ")
    table bad=DecodeJSON(EncodeJSON(fresh),true)
    bad.rank=3; FDInfantry_Check(!FDRL_InfantryStateValid(bad),"Invalid rank accepted")
    bad=DecodeJSON(EncodeJSON(fresh),true); bad.slots[19].pending=true; bad.pending=true
    FDInfantry_Check(!FDRL_InfantryStateValid(bad),"Locked capacity accepted")
    // Older twenty-unit purchases keep all equipment and original payment.
    table old=FDInfantry_FullState("old_paid",0)
    old.version=2; old.price=1500
    foreach(int slot in [0,1,6,7]) FDRL_InfantryArrived(old,slot)
    old.slots[0].health=500; old.slots[1].health=23; old.slots[6].health=750
    FDInfantry_Check(FDRL_InfantryStateValid(old),"Older paid squad rejected")
    FDRL_InfantryUpgradeState(old)
    FDInfantry_Check(old.rank==2 && old.price==1500 && FDRL_InfantryArchers(old) &&
        old.slots[0].health==50 && old.slots[1].health==23 && old.slots[6].health==75,"Old squad lost ownership/condition")
    table former=FDRL_InfantryNewState("former_rank_one",0)
    former.version=3; former.rank=1
    former.slots[10].pending=false; former.slots[11].pending=false
    FDRL_InfantryArrived(former,FDRL_INFANTRY_ENGINEER)
    FDRL_InfantryArrived(former,FDRL_INFANTRY_TECHNICIAN)
    former.slots[FDRL_INFANTRY_ENGINEER].health=27
    FDRL_InfantryLost(former,FDRL_INFANTRY_TECHNICIAN)
    FDInfantry_Check(FDRL_InfantryStateValid(former),"Old rank one save rejected")
    FDRL_InfantryUpgradeState(former)
    FDInfantry_Check(FDRL_InfantryStateValid(former) && FDRL_InfantryCapacity(former)==12 &&
        expect bool(former.slots[10].pending) && expect bool(former.slots[11].pending) &&
        former.slots[FDRL_INFANTRY_ENGINEER].health==27 && former.slots[FDRL_INFANTRY_TECHNICIAN].health==0,"Migration lost saved specialist state")
    FDRL_InfantryClear()
    AddMoneyToPlayer(player,1000-GetPlayerMoney(player))
    FDInfantry_Check(FDRL_InfantryBuy(player) && !FDRL_InfantryBuy(player) && GetPlayerMoney(player)==500,"Initial payment not exactly 500")
    table squad=expect table(fdrlInfantry.active)
    float deadline=Time()+120.0
    while((squad.bodies.len()!=10 || squad.busy) && Time()<deadline) wait 0.25
    FDInfantry_Check(squad.bodies.len()==10 && !squad.busy,"Ten-unit initial delivery failed")
    FDInfantry_Check(!(FDRL_INFANTRY_ENGINEER in squad.bodies) && !(FDRL_INFANTRY_TECHNICIAN in squad.bodies),"Specialists arrived before the first upgrade")
    foreach(entity npc in squad.bodies)
    {
        npc.SetInvulnerable()
        foreach(entity gun in npc.GetMainWeapons())
            FDInfantry_Check(gun.GetWeaponType()!=WT_ANTITITAN,"Base soldier received an Archer")
    }
    print("[FD-INFANTRY] PASS ten-soldier rifle-only purchase and native delivery")
    FDRL_InfantryStartWave()
    table baseStart=DecodeJSON(EncodeJSON(fdrlInfantry.start),true)
    int revision=expect int(squad.orderRevision)
    // Upgrade 1 costs 500 and upgrade 2 costs 750.
    FDInfantry_Check(FDRL_InfantryUpgradePrice(1)==500 && FDRL_InfantryUpgradePrice(2)==750,"Infantry upgrade prices are 500 and 750")
    AddMoneyToPlayer(player,-1)
    FDInfantry_Check(!FDRL_InfantryBuyUpgrade(player,revision,1) && squad.state.rank==0 && GetPlayerMoney(player)==499,"Unaffordable upgrade changed money/rank")
    AddMoneyToPlayer(player,1)
    SetConVarInt("fd_infantry_stage",3)
    deadline=Time()+20.0
    while(GetConVarInt("fd_infantry_stage")==3 && Time()<deadline) wait 0.1
    FDInfantry_Check(GetConVarInt("fd_infantry_stage")==4 && squad.state.rank==1 && GetPlayerMoney(player)==0,"First upgrade payment failed")
    FDInfantry_Check(!FDRL_InfantryBuyUpgrade(player,revision,1) && !FDRL_InfantryBuyUpgrade(player,revision,2) && GetPlayerMoney(player)==0,"Stale upgrade charged twice")
    foreach(entity npc in squad.bodies)
    {
        bool archer=false
        foreach(entity gun in npc.GetMainWeapons()) if(gun.GetWeaponType()==WT_ANTITITAN) archer=true
        FDInfantry_Check(archer,"Upgrade did not equip living infantry")
    }
    FDInfantry_VerifyWipeout(squad)
    wait 2.0
    FDInfantry_Check(!squad.busy && squad.bodies.len()==10,"Second casualty ship overlapped or ignored cooldown")
    squad.routeRetryAt=Time()+4.0
    table saved=expect table(FDRL_InfantryCapture())
    float remaining=FDRL_Number(saved.reinforce)
    FDInfantry_Check(remaining>36.0 && remaining<=40.0 && FDRL_InfantryStateValid(saved),"Remaining resupply interval not saved")
    FDRL_InfantryRestore(saved)
    squad=expect table(fdrlInfantry.active)
    FDInfantry_Check(squad.state.rank==1 && squad.bodies.len()==10 && fabs(expect float(squad.resupplyAt)-Time()-remaining)<0.1,"Resume reset ranks or resupply timer")
    FDInfantry_Check(squad.routeRetryAt>Time()+3.0,"Resume lost route backoff")
    float nextDue=expect float(squad.resupplyAt)
    AddMoneyToPlayer(player,FDRL_InfantryUpgradePrice(2))
    FDRL_PushUI(player,"update")
    SetConVarInt("fd_infantry_stage",5)
    deadline=Time()+20.0
    while(GetConVarInt("fd_infantry_stage")==5 && Time()<deadline) wait 0.1
    FDInfantry_Check(GetConVarInt("fd_infantry_stage")==6 && squad.state.rank==2 && GetPlayerMoney(player)==0,"Second upgrade payment failed")
    FDInfantry_Check(fabs(expect float(squad.resupplyAt)-(nextDue-10.0))<0.1,"Upgrade reset rather than shortened the timer: actual="+squad.resupplyAt+" expected="+(nextDue-10.0))
    FDInfantry_Check(!FDRL_InfantryBuyUpgrade(player,expect int(squad.orderRevision),3),"Over-cap upgrade accepted")
    FDInfantry_Check(FDRL_InfantryCapacity(expect table(squad.state))==20 && FDRL_InfantryImmediate(expect table(squad.state)),"Upgrade 2 did not queue new capacity")
    int squadPayments=0
    foreach(var paid in FDRL_Run(player).retry.paid) if(paid.kind=="infantry") squadPayments++
    FDInfantry_Check(squadPayments==3,"Infantry payments were not recorded exactly once")
    table checkpoint=FDRL_CaptureCheckpoint()
    FDInfantry_Check(FDRL_CheckpointValid(checkpoint),"Upgrade payments/timer invalidated checkpoint")
    FDInfantry_Check(FDRL_StoreSave("run",expect string(checkpoint.identity),checkpoint),"Infantry checkpoint write failed")
    table loaded=FDRL_StoreLoad("run",true)
    FDInfantry_Check(loaded.payload.infantry.rank==2 && loaded.payload.infantry.refill==true,"Disk checkpoint lost infantry progression")
    FDRL_InfantryStartWave(); FDRL_InfantryFailWave(); FDRL_InfantryPreWave(0,true)
    squad=expect table(fdrlInfantry.active)
    FDInfantry_Check(squad.state.rank==2 && squad.bodies.len()==10 && squad.resupplyAt>Time()+23.0,"Retry lost upgraded queue or granted early resupply")
    FDInfantry_Check(FDRL_RetryRefundRun(FDRL_Run(player))==0 && GetPlayerMoney(player)==0,"Retry refunded retained infantry purchases")
    // The first real deadline was observed. Accelerate only this second interval
    // in the fixture so completion is checked without another minute of idle time.
    squad.resupplyAt=Time()+0.2
    squad.routeRetryAt=Time()
    deadline=Time()+100.0
    while((squad.bodies.len()<20 || squad.busy) && Time()<deadline) wait 0.1
    if(squad.bodies.len()<20 && !squad.busy)
    {
        FDInfantry_Check(squad.state.refill==true && squad.state.pending==true &&
            FDRL_InfantryStateValid(FDRL_InfantryCapture()),"Unavailable route discarded the partial refill")
        // Clear only fixture actors from the route area, then observe the real
        // queued retry. Production never teleports soldiers to make room.
        foreach(int slot,entity npc in squad.bodies)
        {
            vector desired=FDRL_InfantryHome()+AnglesToForward(<0,slot*18.0,0>)*2800.0
            vector ornull ground=NavMesh_ClampPointForHullWithExtents(desired,HULL_HUMAN,<400,400,768>)
            if(ground==null || Distance(expect vector(ground),FDRL_InfantryHome())<2300.0) continue
            npc.SetOrigin(expect vector(ground))
            npc.SetNPCMoveSpeedScale(0.01)
        }
        deadline=Time()+90.0
        while((squad.bodies.len()<20 || squad.busy) && Time()<deadline) wait 0.1
    }
    FDInfantry_Check(squad.bodies.len()==20 && squad.state.refill==false && !squad.state.pending,"Partial refill stopped above five or exceeded capacity: count="+squad.bodies.len()+" pending="+squad.state.pending+" remaining="+(squad.resupplyAt-Time())+" route="+(squad.routeRetryAt-Time()))
    foreach(entity npc in squad.bodies)
        FDInfantry_Check(!npc.GetNPCFlag(NPC_USE_SHOOTING_COVER),"Upgrade/resupply re-enabled shooting cover")
    // Replay the earlier combat-start snapshot to check purchases made later in
    // that attempt: retain ranks/Archers and queue only paid new-capacity slots.
    fdrlInfantry.start=baseStart
    FDRL_InfantryFailWave(); FDRL_InfantryPreWave(0,true)
    squad=expect table(fdrlInfantry.active)
    FDInfantry_Check(squad.state.rank==2 && squad.bodies.len()==10 && squad.state.slots[19].pending==true && GetPlayerMoney(player)==0,"Combat-start rollback lost later paid infantry upgrades")
    foreach(entity npc in squad.bodies)
    {
        bool archer=false
        foreach(entity gun in npc.GetMainWeapons()) if(gun.GetWeaponType()==WT_ANTITITAN) archer=true
        FDInfantry_Check(archer,"Retained upgrade lost its Archer on Retry")
    }
    FDInfantry_WipedSave(player)
    print("[FD-INFANTRY] PASS progression: 500+500+750, 10/12/20 soldiers, Archers and specialists, 50/40/30 timers, stale rejection, wipeout resupply, disk/Retry/Resume")
}
#endif
