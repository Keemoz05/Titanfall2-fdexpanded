#if SERVER
void function FDCatalog_ServerInit()
{
    FDRL_Init()
    AddCallback_EntitiesDidLoad(void function() { if (GetConVarBool("fd_catalog_model_only")) thread FDCatalog_Model(); else thread FDCatalog_Server() })
}

void function FDCatalog_Model()
{
    wait 1.0
    try
    {
        FDRL_TestModel()
        FDRL_TestAssets()
        FDCatalog_NativeStrafe()
        waitthread FDCatalog_CheckpointRecords()
        table run=FDRL_NewRun()
        FDRL_Prepare(run,0)
        FDRL_Check(!("curse" in run) && !("activeCurse" in run) && !("sale" in run.builds.ion),"Retired rules have no new stored state")
        FDRL_Check(FDRL_BuyBlocked(run,"field_repair")!="" && FDRL_BuyBlocked(run,"afterburner")!="","Paid prerequisites block")
        run.shared.augments=["legion_wall","ion_flight"]
        FDRL_Check(FDRL_BuyBlocked(run,"field_repair")=="" && FDRL_BuyBlocked(run,"afterburner")=="","Paid prerequisites allow")
        foreach(string type in FDRL_TYPES)
        {
            FDRL_Check(FDRL_BuyBlocked(run,"ion_flight")=="Owned" && !FDRL_OfferEligible(run,type,"ion_flight"),"Owned global augment excluded on "+type)
            FDRL_Check(FDRL_BuyBlocked(run,"backup_xo16")=="","Buy for later use on "+type)
        }
        run.pilotAugments=["pulse_holo","battery_raider"]
        FDRL_Check(FDRL_BuyBlocked(run,"movement_demon")!="" && FDRL_BuyBlocked(run,"cloak_phase")!="" && FDRL_BuyBlocked(run,"battery_raider")=="Owned","Pilot combo and passive ownership")
        run.titanless=true
        FDRL_Check(FDRL_BuyBlocked(run,"shield_gate")!="","Titanless purchase restriction")
        run.titanless=false
        run.shared.augments.append("shield_gate")
        run.shared.ranks.magazine=2
        run.claimed=0
        run.retry <- FDRL_NewRetryRecord(0)
        run.retry.paid=[{kind="augment",ref="shield_gate",cost=1},{kind="upgrade",ref="magazine",cost=400},{kind="armory",ref="burnmeter_arc_trap",cost=125}]
        int refund=FDRL_RetryRefundRun(run)
        FDRL_Check(refund==526 && run.shared.ranks.magazine==1 && !run.shared.augments.contains("shield_gate") && run.shared.augments.contains("legion_wall") && run.claimed==0,"Actual payments refund; earlier purchases and free claim stay")
        FDRL_Check(FDRL_RetryRefundRun(run)==0 && FDRL_BuyBlocked(run,"shield_gate")=="","Repeated refund blocks; removed augment can return")
        table pick=FDRL_NewRun()
        FDRL_Prepare(pick,0)
        pick.reward.active=true
        pick.reward.opening=88
        string card=expect string(pick.reward.cards[0])
        array<string> oldClick=["choose","0","0","ion","88",""+pick.reward.revisions[0],card]
        if(FDRL_IsPilotAugment(card)) pick.pilotAugments.append(card)
        else pick.shared.augments.append(card)
        FDRL_RefreshCards(pick,"ion")
        FDRL_Check(!pick.reward.cards.contains(card) && !FDRL_RewardToken(pick,oldClick,"ion"),"Ready owned card is replaced and old click rejected")
        pick.shared.augments=[]
        foreach(string id in FDRL_POOL) if(!FDRL_IsPilotAugment(id)) pick.shared.augments.append(id)
        pick.pilotAugments=["battery_raider","pulse_holo"]
        FDRL_RefreshCards(pick,"ion")
        FDRL_Check(FDRL_JSONEqual(pick.reward.cards,["cash","cash","cash"]),"Exhausted free cards fall back to cash")
        run.retry=FDRL_NewRetryRecord(0)
        run.retry.paid=[{kind="armory",ref="burnmeter_arc_trap",cost=125},{kind="upgrade",ref="magazine",cost=1},{kind="armory",ref="burnmeter_harvester_shield",cost=100},{kind="armory",ref="burnmeter_arc_trap",cost=400}]
        run.cash=74
        run.waveEarnings=200
        file.bankWaveEarnings=100
        UpdateTeamReserve(300)
        file.stateByUID["catalog_refund_fixture"] <- {run=run}
        FDRL_FailWave()
        FDRL_Check(run.cash==500 && GetTeamReserve()==200 && run.waveEarnings==0,"Real failure hook refunds spending of earned cash and removes bank earnings")
        FDRL_FailWave()
        FDRL_Check(run.cash==500 && GetTeamReserve()==200,"Repeated real failure cannot refund or deduct twice")
        run.retry=FDRL_NewRetryRecord(0)
        run.retry.paid=[{kind="armory",ref="burnmeter_arc_trap",cost=1000}]
        run.cash=5000
        run.waveEarnings=1000
        FDRL_FailWave()
        FDRL_Check(run.cash==5000,"Cash cap applies after combined earnings/refund rollback")
        delete file.stateByUID["catalog_refund_fixture"]
        foreach(string category in ["Defense","Mobility","Firepower","Core"])
        {
            FDRL_Check(FDRL_CategoryBonusText(category,0)==FDRL_CategoryBonusText(category,1),"No premature bonus "+category)
            FDRL_Check(FDRL_CategoryBonusText(category,2)!=FDRL_CategoryBonusText(category,4),"Tier four replaces tier two "+category)
        }
        SetConVarInt("fd_rl_test_prices",0)
        FDRL_Check(FDRL_ShopPrice(GetConVarInt("fd_rl_augment_price"))==1000 && FDRL_UpgradePrice()==400,"Normal prices")
        SetConVarInt("fd_rl_test_prices",1)
        FDRL_Check(FDRL_ShopPrice(GetConVarInt("fd_rl_augment_price"))==1,"Testing price")
        print("[FD-CATALOG] PASS MODEL native shared/cards/assets, catalog restrictions, nine-Titan ownership, refunds, prices and category text")
    }
    catch(ex) { print("[FD-CATALOG] FAIL MODEL "+ex) }
    wait 1.0
    ServerCommand("quit")
}

void function FDCatalog_NativeStrafe()
{
    array<entity> points=GetEntArrayByClass_Expensive("info_spawnpoint_titan")
    foreach(string type in FDRL_TYPES)
        foreach(int rank in [1,20])
            foreach(bool kit in [false,true])
            {
                TitanLoadoutDef loadout
                if(type=="archon" || type=="brute4") loadout=FDFW_DefaultLoadout(type=="archon" ? "#DEFAULT_TITAN_1" : "#DEFAULT_TITAN_6").loadout
                else {loadout.setFile=FDTitanGuard_Preset(type);OverwriteLoadoutWithDefaultsForSetFile(loadout)}
                if(kit) loadout.passive1="pas_mobility_dash_capacity"
                entity fixture=CreateNPCTitan(loadout.setFile,TEAM_MILITIA,points[0].GetOrigin(),points[0].GetAngles())
                SetSpawnOption_AISettings(fixture,"npc_"+(type=="archon" ? "titan_atlas_stickybomb" : type=="brute4" ? "titan_stryder_sniper" : FDTitanGuard_Preset(type)))
                fixture.ai.titanSpawnLoadout=loadout
                fixture.s.fdrlSavedAegisRank <- rank
                DispatchSpawn(fixture)
                entity gun=fixture.GetMainWeapons()[0]
                array<string> mods=gun.GetMods()
                float native=gun.GetWeaponSettingFloat(eWeaponVar.ads_move_speed_scale)
                float rate=gun.GetWeaponSettingFloat(eWeaponVar.fire_rate)
                int clip=minint(2,gun.GetWeaponSettingInt(eWeaponVar.ammo_clip_size))
                if(clip>0) gun.SetWeaponPrimaryClipCount(clip)
                else clip=gun.GetWeaponPrimaryClipCount()
                FDRL_ApplyCapacity(gun,clone mods,0,type=="scorch",false,true)
                FDRL_Check(fabs(gun.GetWeaponSettingFloat(eWeaponVar.ads_move_speed_scale)-(native<1.0 ? 0.5+0.5*native : native))<0.001,"Combat Strafe halves native penalty: "+type+" rank="+rank+" kit="+kit)
                FDRL_Check(gun.GetWeaponPrimaryClipCount()==clip && fabs(gun.GetWeaponSettingFloat(eWeaponVar.fire_rate)-rate)<0.001,"Strafe preserves ammo/fire rate: "+type)
                table legacy=FDRL_WeaponData(gun)
                legacy.mods.append("fdrl_curse_reload")
                FDRL_RestoreWeapon(gun,legacy)
                FDRL_Check(!gun.HasMod("fdrl_curse_reload"),"Restored legacy weapon penalties stay removed: "+type)
                fixture.Destroy()
            }
    print("[FD-CATALOG] PASS native strafe on nine chassis, base/max Aegis and mobility kits; ammo/fire rate retained")
}

void function FDCatalog_CheckpointRecords()
{
    table run=FDRL_NewRun()
    FDRL_Prepare(run,0)
    run.defender="ion"
    run.claimed=0
    run.cash=499
    run.reward.used=[0,0,0]
    run.shared.augments=["legion_wall"]
    FDRL_AssignAbilityKey(run.shared,"legion_wall")
    FDRL_SyncBuilds(run)
    run.retry <- FDRL_NewRetryRecord(0)
    run.retry.paid=[{kind="augment",ref="legion_wall",cost=1}]
    run.retry.earlier=["item_checkpoint","trap_checkpoint"]
    run.retry.inventory=[{ref="burnmeter_at_turret_weapon_infinite",id="item_checkpoint",round=0,kills=2}]
    run.retry.equipment=[{kind="arc",id="trap_checkpoint",owner="local_checkpoint",origin=[120.0,30.0,0.0],angles=[0.0,90.0,0.0],reward="burnmeter_arc_trap",round=0,remaining=4.0}]
    run.retry.shields=2
    run.retry.frozen=true
    table snapshot={schema=2,spawn="fresh_pilot",phase="combat",identity="catalog_checkpoint",unfinished=true,map=GetMapName(),playlist=GetCurrentPlaylistName(),wave=0,retries=3,reserve=200,
        harvester={health=1000,shield=1000},friendlies={defenderType="ion",home=[0.0,0.0,0.0],slots=[{body={alive=false},remaining=0.0,drops=0},{body={alive=false},remaining=0.0,drops=0},{body={alive=false},remaining=0.0,drops=0}]},
        equipment=run.retry.equipment,players={local_checkpoint={run=run,aegis={interval={},damage={},awarded=0,attempt=0,summary=false},inventory=["burnmeter_at_turret_weapon_infinite"],inventoryState=run.retry.inventory,shields=2,rodeo=0}}}
    FDRL_Check(FDRL_RunMetadataValid(snapshot) && FDRL_CheckpointValid(snapshot),"Complete new retry/Arc Trap/inventory schema validates")
    FDRL_Check(FDRL_StoreSave("run","catalog_checkpoint",snapshot),"Native combat record writes and verifies")
    table saved=FDRL_StoreLoad("run",true)
    FDRL_Check(saved.ok && FDRL_JSONEqual(saved.payload,snapshot),"Combat record retains paid-break ledger, earlier equipment and once-only free claim")
    snapshot.phase="intermission"
    snapshot.players.local_checkpoint.run.cash=314
    FDRL_Check(FDRL_StoreSave("run","catalog_checkpoint",snapshot),"Native intermission record writes and verifies")
    saved=FDRL_StoreLoad("run",true)
    FDRL_Check(saved.payload.phase=="intermission" && saved.payload.players.local_checkpoint.run.cash==314,"Intermission record keeps save-time choices")
    table damaged=DecodeJSON(EncodeJSON(saved.payload),true)
    damaged.players.local_checkpoint.run.shared.ranks.magazine="bad"
    FDRL_Check(FDRL_VerifiedWrite("fd_run_v1."+saved.slot+".json",{schema=1,kind="run",identity=saved.identity,generation=saved.generation,payload=damaged}),"Inject readable current-record type corruption")
    table backup=FDRL_StoreLoad("run",true)
    FDRL_Check(backup.ok && backup.payload.phase=="combat" && backup.payload.players.local_checkpoint.run.cash==499,"Semantic corruption recovers valid combat backup")
    FDRL_Check(FDRL_StoreSave("run","catalog_checkpoint",snapshot) && FDRL_StoreLoad("run",true).payload.phase=="intermission","Recovery save keeps the valid older head")
    table legacy=DecodeJSON(EncodeJSON(snapshot.players.local_checkpoint.run),true)
    legacy.curse <- "weak_shield"
    legacy.activeCurse <- "slow_reload"
    legacy.scheduled <- 4
    legacy.builds.ion.sale <- "ion_flight"
    FDRL_ClearRetiredRunState(legacy)
    FDRL_Check(!("curse" in legacy) && !("activeCurse" in legacy) && !("sale" in legacy.builds.ion),"Legacy run rules do not return through Resume")
    FDRL_Check(FDRL_StoreFinish("catalog_checkpoint") && !FDRL_StoreLoad("run",true).payload.unfinished,"Finished/abandoned run cannot resume")
    print("[FD-CATALOG] PASS native combat/intermission records, retry ledger, Arc Trap cooldown, inventory identities, reward claim, semantic backup recovery, legacy cleanup and finish marker")
}

void function FDCatalog_Server()
{
    try
    {
        entity player = null
        float deadline = Time()+180.0
        while ( Time()<deadline )
        {
            foreach ( entity candidate in GetPlayerArrayOfTeam(TEAM_MILITIA) )
                if ( IsAlive(candidate) && !candidate.ContextAction_IsActive() && FDRL_CanBuy(candidate) && FDRL_Run(candidate).prepared>=0 ) player=candidate
            if ( IsValid(player) ) break
            wait 0.1
        }
        if ( !IsValid(player) ) throw "Player preparation timed out"
        player.SetInvulnerable()
        var run = FDRL_Run(player)
        string type = FDRL_Type(player)
        foreach ( BoostStoreData data in GetAvailableBoosts() ) print("[FD-CATALOG] ARMORY "+data.itemRef+" cost="+GetPlaylistBoostCost(data.itemRef,data.cost)+" locked="+IsItemLocked(player,data.itemRef))
        foreach ( string ref in ["burnmeter_ap_turret_weapon_infinite","burnmeter_at_turret_weapon_infinite","burnmeter_harvester_shield"] )
            FDRL_Check(!IsItemLocked(player,ref),"Solo support item is available: "+ref)
        foreach ( string chassis in ["ion","scorch","northstar","ronin","tone","legion","vanguard","#DEFAULT_TITAN_1","#DEFAULT_TITAN_6"] ) FDRL_Check(IsTitanLoadoutAvailable(player,chassis),"Solo Titan is available: "+chassis)
        SetConVarInt("fd_rl_test_prices",0)
        FDRL_Check(FDRL_ShopPrice(GetConVarInt("fd_rl_augment_price"))==1000 && FDRL_UpgradePrice()==400,"Normal augment/point prices")
        SetConVarInt("fd_rl_test_prices",1)
        FDRL_Check(FDRL_ShopPrice(GetConVarInt("fd_rl_augment_price"))==1,"Test price")
        SetMoneyForPlayer(player,2000)
        FDRL_HandleCommand(player,["buy",""+run.prepared,type,"field_repair"])
        FDRL_Check(GetPlayerMoney(player)==2000 && !run.shared.augments.contains("field_repair"),"Blocked prerequisite takes no payment")
        FDRL_HandleCommand(player,["reward_open"])
        string offered = expect string(run.reward.cards[0])
        array<string> stale = ["choose",""+run.prepared,"0",type,""+run.reward.opening,""+run.reward.revisions[0],offered]
        FDRL_HandleCommand(player,["buy",""+run.prepared,type,offered])
        FDRL_Check(GetPlayerMoney(player)==1999 && FDRL_BuyBlocked(run,offered)=="Owned" && !run.reward.cards.contains(offered),"Buying refreshes ready free cards")
        int claimed = expect int(run.claimed)
        FDRL_HandleCommand(player,stale)
        FDRL_HandleCommand(player,["buy",""+run.prepared,type,offered])
        FDRL_Check(run.claimed==claimed && GetPlayerMoney(player)==1999,"Old reward and duplicate paid clicks reject")
        int bought = 1
        for ( int pass=0; pass<2; pass++ )
            foreach ( string id in FDRL_POOL )
            {
                if ( id=="titanless" || FDRL_BuyBlocked(run,id)!="" ) continue
                FDRL_HandleCommand(player,["buy",""+run.prepared,type,id])
                FDRL_Check(FDRL_BuyBlocked(run,id)=="Owned","Catalog purchase "+id)
                bought++
            }
        FDRL_Check(bought==36 && GetPlayerMoney(player)==2000-bought,"All non-exclusive non-Titanless augments buy without a wave cap")
        foreach ( string chassis in FDRL_TYPES )
        {
            FDRL_Check(!FDRL_OfferEligible(run,chassis,"ion_flight"),"Inactive global ownership excluded: "+chassis)
            FDRL_Check(FDRL_BuyBlocked(run,"ion_flight")=="Owned","Cross-Titan duplicate purchase blocked: "+chassis)
        }
        FDRL_HandleCommand(player,["buy",""+run.prepared,type,"titanless"])
        bought++
        FDRL_RefreshCards(run,type)
        FDRL_Check(run.reward.cards[0]=="cash" && run.reward.cards[1]=="cash" && run.reward.cards[2]=="cash","Exhausted reward pool uses Cash Reserve")
        FDRL_HandleCommand(player,["choose",""+run.prepared,"0",type,""+run.reward.opening,""+run.reward.revisions[0],"cash"])
        FDRL_Check(run.claimed==run.prepared && GetPlayerMoney(player)==2100-bought,"Cash reward claimed once")
        int cash=GetPlayerMoney(player)
        FDRL_HandleCommand(player,["choose",""+run.prepared,"0",type,""+run.reward.opening,""+run.reward.revisions[0],"cash"])
        FDRL_Check(GetPlayerMoney(player)==cash,"Free claim cannot repeat")
        FDRL_RetryFreeze()
        FDRL_FailWave()
        FDRL_Check(GetPlayerMoney(player)==2100 && run.shared.augments.len()==0 && run.pilotAugments.len()==0 && run.claimed==run.prepared,"Break purchases refund actual test prices; free cash claim remains")
        FDRL_FailWave()
        FDRL_Check(GetPlayerMoney(player)==2100,"Repeated refund is idempotent")
        FDRL_Check(FDRL_BuyBlocked(run,"ion_flight")=="" && FDRL_OfferEligible(run,type,"ion_flight"),"Refunded augment becomes eligible again")
        print("[FD-CATALOG] PASS catalog purchases, all nine Titans, ready/old cards, prices, requirements, exhaustion and once-only rewards")
        waitthread FDCatalog_RetryEquipment(player)
        SetConVarInt("fd_catalog_done",1)
        print("[FD-CATALOG] PASS SERVER")
    }
    catch ( ex ) { print("[FD-CATALOG] FAIL SERVER "+ex) }
    for ( int i=0; i<40; i++ ) print("[FD-CATALOG] flush "+i)
}

void function FDCatalog_RetryEquipment( entity player )
{
    var run=FDRL_Run(player)
    if ("retry" in run) delete run.retry
    FDRL_ClearOwnedEquipment()
    waitthread FDRL_RestoreInventoryState(player,[])
    PlayerInventory_PushInventoryItemByBurnRef(player,"burnmeter_at_turret_weapon_infinite")
    wait 0.2
    entity turret=CreateNPCFromAISettings("npc_turret_sentry_burn_card_ap_fd",TEAM_MILITIA,player.GetOrigin()+<0,200,0>,<0,0,0>)
    turret.SetOwner(player)
    turret.SetBossPlayer(player)
    turret.e.burnReward="burnmeter_ap_turret_weapon_infinite"
    turret.e.fd_roundDeployed=0
    DispatchSpawn(turret)
    FDRL_TrackRestoredTurret(player,turret)
    turret.SetHealth(644)
    turret.SetShieldHealthMax(1000)
    turret.SetShieldHealth(123)
    turret.kv.killCount=7
    table arc={kind="arc",id="earlier_arc",owner=FDRL_PlayerIdentity(player),origin=FDRL_VectorData(player.GetOrigin()+<150,0,0>),angles=[0.0,90.0,0.0],reward="burnmeter_arc_trap",round=0,remaining=5.0}
    entity trap=FDRL_CreateArcTrap(player,arc)
    player.SetPlayerNetInt("numHarvesterShieldBoost",2)
    player.SetPlayerNetInt("numSuperRodeoGrenades",1)
    FDRL_RetryBegin(player,expect int(run.prepared))
    FDRL_Check(FDRL_CaptureEquipment().len()==2 && FDRL_EquipmentDataValid(FDRL_CaptureEquipment(),{[FDRL_PlayerIdentity(player)]={}}),"Sentry and Arc Trap snapshots validate")
    array inventory=FDRL_CaptureInventoryState(player)
    SetMoneyForPlayer(player,500)
    UpdateTeamReserve(200)
    FDRL_RecordPaid(player,"armory","burnmeter_arc_trap",125)
    AddMoneyToPlayer(player,-125)
    PlayerInventory_PushInventoryItemByBurnRef(player,"burnmeter_arc_trap")
    wait 0.2
    FDRL_HandleCommand(player,["upgrade","shared","magazine",FDRL_Type(player)])
    FDRL_RecordPaid(player,"armory","burnmeter_harvester_shield",100)
    AddMoneyToPlayer(player,-100)
    player.SetPlayerNetInt("numHarvesterShieldBoost",3)
    FDRL_RetryFreeze()
    array before=expect array(DecodeJSON(EncodeJSON({items=run.retry.equipment}),true).items)
    FDRL_Check(run.retry.inventory.len()==1 && run.retry.shields==2,"Combat start excludes break purchases from normal retry equipment")
    file.intermission=false
    FDRL_AddWaveMoney(player,300)
    FDRL_RecordPaid(player,"armory","burnmeter_arc_trap",400)
    AddMoneyToPlayer(player,-400)
    FDRL_TransferWaveMoney(player,"deposit",100)
    AddMoneyToPlayer(player,-100)
    UpdateTeamReserve(300)
    turret.Destroy()
    trap.s.fdrlSilentRemoval <- true
    trap.Destroy()
    player.SetPlayerNetInt("numHarvesterShieldBoost",0)
    player.SetPlayerNetInt("numSuperRodeoGrenades",0)
    waitthread FDRL_RestoreInventoryState(player,[])
    FDRL_FailWave()
    FDRL_Check(GetPlayerMoney(player)==500 && GetTeamReserve()==200,"Refunds combined with spending earned cash and bank transfer cannot mint coins")
    waitthread FDRL_RetryRestoreEquipment()
    FDRL_Check(FDRL_CaptureEquipment().len()==2 && player.GetPlayerNetInt("numHarvesterShieldBoost")==2 && player.GetPlayerNetInt("numSuperRodeoGrenades")==1,"Destroyed earlier equipment and spent earlier charges restore")
    FDRL_Check(FDRL_CaptureInventoryState(player).len()==1 && FDRL_CaptureInventoryState(player)[0].id==inventory[0].id,"Earlier inventory identity restores; refunded item removed")
    foreach ( record in FDRL_CaptureEquipment() )
        if (record.kind=="turret") FDRL_Check(record.body.health==644 && record.body.shield==123 && record.kills==7,"Sentry health/shields/kills restore")
    waitthread FDRL_RetryRestoreEquipment()
    FDRL_RestoreEquipment(before)
    FDRL_Check(FDRL_CaptureEquipment().len()==2,"Repeated cleanup/restore cannot duplicate equipment")
    FDRL_Check(player.GetPlayerNetInt("burn_numTurrets")==2,"Deployed and carried sentries share native purchase limit")
    array saved=expect array(DecodeJSON(EncodeJSON({items=FDRL_CaptureEquipment()}),true).items)
    FDRL_ClearOwnedEquipment()
    FDRL_RestoreEquipment(saved)
    FDRL_Check(FDRL_CaptureEquipment().len()==2,"JSON equipment restore retains Arc Trap once")
    FDRL_Check(FDRL_CheckpointValid(FDRL_CaptureCheckpoint()),"New retry and equipment records form a valid checkpoint")
    print("[FD-CATALOG] PASS retry refunds, earned cash/bank, earlier destroyed sentry/trap, carried item, shield/rodeo charges, counts, JSON and repeated restore")
}
#endif

#if UI
bool fdCatalogStarted=false
void function FDCatalog_UIInit()
{
    if (GetConVarBool("fd_catalog_menu_only")) { FDCatalog_MenuModel(); return }
    AddMenuEventHandler(GetMenu("MainMenu"),eUIEvent.MENU_OPEN,FDCatalog_Open)
    thread FDCatalog_DirectOpen()
}
void function FDCatalog_DirectOpen() { wait 2.0; FDCatalog_Open() }
void function FDCatalog_Open()
{
    if(fdCatalogStarted) return
    fdCatalogStarted=true
    thread FDCatalog_UI()
}

void function FDCatalog_UI()
{
    try
    {
        wait 2.0
        if ( !GetConVarBool("fd_catalog_direct") )
        {
        FDSolo_Open(null)
        wait 0.5
        var solo=GetMenu("FDSoloMenu")
        if(Hud_IsVisible(Hud_GetChild(solo,"Resume")) || Hud_IsVisible(Hud_GetChild(solo,"ResumeFill"))) throw "Empty profile shows Resume"
        foreach(string ref in ["ion","scorch","northstar","ronin","tone","legion","vanguard","#DEFAULT_TITAN_1","#DEFAULT_TITAN_6","burnmeter_ap_turret_weapon_infinite","burnmeter_at_turret_weapon_infinite","burnmeter_harvester_shield"])
            if(IsItemLocked(GetUIPlayer(),ref)) throw "Frontend Titan locked: "+ref
        print("[FD-CATALOG] PASS empty-save Resume hidden and frontend Titan availability")
        SetConVarInt("fd_solo_port",GetConVarInt("fd_catalog_port"))
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist","fd_easy")
        FDSolo_Start()
        }
        float deadline=Time()+200.0
        while(!IsFullyConnected() && Time()<deadline) wait 0.1
        if(!IsFullyConnected()) throw "Solo launch timed out"
        while(GetConVarInt("fd_catalog_done")==0 && Time()<deadline) wait 0.1
        if(GetConVarInt("fd_catalog_done")!=1) throw "Server checks timed out"
        FDCatalog_MenuModel()
    }
    catch(ex) { print("[FD-CATALOG] FAIL UI "+ex) }
}

void function FDCatalog_MenuModel()
{
    try
    {
        FDSolo_Draw()
        var solo=GetMenu("FDSoloMenu")
        if(Hud_IsVisible(Hud_GetChild(solo,"Resume")) || Hud_IsVisible(Hud_GetChild(solo,"ResumeFill"))) throw "Unchecked/empty save shows Resume"
        foreach(string ref in ["ion","scorch","northstar","ronin","tone","legion","vanguard"])
            if(IsItemLocked(GetUIPlayer(),ref)) throw "Frontend Titan locked: "+ref
        CloseAllInGameMenus()
        var menu=GetMenu("FDRLShopMenu")
        AdvanceMenu(menu)
        table states
        foreach(string id in FDRL_POOL) states[id]<-""
        table state={catalog=states,counts={Defense=0,Mobility=0,Firepower=0,Core=0},pilotAugments=[],abilityKeys={},cash=2000,augmentPrice=1,canBuy=true,message=""}
        state.action <- "shop"
        state.wave <- 0
        state.total <- 5
        state.type <- "ion"
        state.claimed <- true
        state.mustChoose <- false
        state.ranks <- {magazine=0,sprint=0,ability=0,meter=0,pilot=0}
        state.upgradePrice <- 1
        state.magazineText <- ""
        FDRL_UIState(EncodeJSON(state))
        FDRL_SetShopSection(2)
        int seen=0
        foreach(int category,string name in FDRL_CatalogCategories())
        {
            catalogUI.category=category
            array<string> ids=FDRL_CatalogIDs()
            for(int offset=0;offset<ids.len();offset+=4)
            {
                catalogUI.offset=offset
                FDRL_DrawCatalog(menu,state,true)
                foreach(int index,string id in catalogUI.visible)
                {
                    var button=Hud_GetChild(menu,"Catalog"+index)
                    var pos=Hud_GetAbsPos(button)
                    if(pos[0]<0 || pos[1]<0 || pos[0]+Hud_GetWidth(button)>Hud_GetWidth(menu) || pos[1]+Hud_GetHeight(button)>Hud_GetHeight(menu)) throw "Card outside native bounds: "+id
                    if(Hud_GetUTF8Text(Hud_GetChild(menu,"CatalogTitle"+index))!=FDRL_Name(id)) throw "Card title mismatch"
                }
            }
            seen+=ids.len()
        }
        if(seen!=39) throw "Catalog missing IDs"
        catalogUI.category=2
        catalogUI.offset=4
        FDRL_DrawCatalog(menu,state,true)
        string first=catalogUI.visible[0]
        state.catalog[first]="Owned"
        state.cash=1999
        FDRL_DrawCatalog(menu,state,true)
        string visibleID=catalogUI.visible[0]
        FDRL_CatalogBuy(0)
        if(catalogUI.offset!=4 || catalogUI.visible[0]!=visibleID) throw "Refresh loses catalog place"
        catalogUI.category=0
        catalogUI.offset=0
        state.counts.Defense=4
        FDRL_DrawCatalog(menu,state,true)
        if(Hud_GetUTF8Text(Hud_GetChild(menu,"CategoryBonus0"))!="Take 30% less damage.") throw "Four-augment category bonus text"
        if ( !GetConVarBool("fd_catalog_menu_only") )
        {
            ClientCommand("screenshot ../.fd-preparation/test-results/fd-catalog-2026-10-14/"+GetConVarString("fd_catalog_label"))
            wait 1.0
        }
        print("[FD-CATALOG] PASS UI all 39 native cards, bounds, categories, owned input, retained scroll and current bonus")
        for(int i=0;i<40;i++) print("[FD-CATALOG] UI flush "+i)
    }
    catch(ex) { print("[FD-CATALOG] FAIL UI "+ex) }
}
#endif
