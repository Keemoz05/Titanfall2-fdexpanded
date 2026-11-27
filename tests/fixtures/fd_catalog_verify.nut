#if SERVER
void function FDCatalog_AugmentRevision()
{
    table run=FDRL_NewRun()
    FDRL_Prepare(run,0)
    run.defender="ion"
    run.reward.used=[0,0,0]
    run.reward.cards=["field_repair","emergency_thrusters","emergency_activation"]
    run.shared.augments=["field_repair","emergency_thrusters","emergency_activation","titanless"]
    run.pilotAugments=["pulse_holo","battery_raider"]
    run.titanless=true
    run.retry <- FDRL_NewRetryRecord(0)
    run.retry.paid=[{kind="augment",ref="titanless",cost=750},{kind="augment",ref="field_repair",cost=500},
        {kind="augment",ref="emergency_thrusters",cost=500},{kind="augment",ref="emergency_activation",cost=500}]
    FDRL_Check(FDRL_ValidateRunSnapshot(run),"Legacy removed IDs/cards and shared Titanless still validate")
    FDRL_SyncBuilds(run)
    FDRL_Check(FDRL_ValidateRunSnapshot(run) && run.pilotAugments.contains("titanless") && !run.shared.augments.contains("titanless"),"Legacy Titanless moves to Pilot and validates")
    foreach(string type in FDRL_TYPES)
        FDRL_Check(run.builds[type].augments.len()==0 && FDRL_CategoryStep(run.builds[type],"Firepower")==0,"Retired effects/counts inactive on "+type)
    foreach(string id in ["field_repair","emergency_thrusters","emergency_activation"])
        FDRL_Check(FDRL_BuyBlocked(run,id)!="" && !FDRL_OfferEligible(run,"ion",id),"Retired paid/free/stale claims blocked: "+id)
    FDRL_RefreshCards(run,"ion")
    FDRL_Check(!run.reward.cards.contains("field_repair") && !run.reward.cards.contains("emergency_activation"),"Old removed reward cards refresh")
    FDRL_Check(FDRL_RetryRefundRun(run)==2250 && run.shared.augments.len()==0 && !run.titanless && !run.pilotAugments.contains("titanless") && run.pilotAugments.contains("pulse_holo") && run.pilotAugments.contains("battery_raider"),"Old Titanless and retired payments refund once without removing combo/passive")
    FDRL_Check(FDRL_RetryRefundRun(run)==0,"Titanless refund cannot repeat")
    run.pilotAugments.extend(["ordnance_scavenger","hit_and_run"])
    FDRL_Check(FDRL_ValidateRunSnapshot(run),"Retired Pilot ownership still loads")
    foreach(string id in ["ordnance_scavenger","hit_and_run"])
        FDRL_Check(!FDRL_POOL.contains(id) && !FDRL_OfferEligible(run,"ion",id) && FDRL_BuyBlocked(run,id)!="","Retired Pilot perk removed from shop and rewards: "+id)
    run.retry=FDRL_NewRetryRecord(1)
    run.retry.paid=[{kind="augment",ref="ordnance_scavenger",cost=350}]
    FDRL_Check(FDRL_RetryRefundRun(run)==350 && !run.pilotAugments.contains("ordnance_scavenger") &&
        run.pilotAugments.contains("hit_and_run"),"Retry refunds a retired Pilot purchase at its original price")
    foreach(bool titanlessFirst in [false,true])
    {
        table fresh=FDRL_NewRun()
        foreach(string id in (titanlessFirst ? ["titanless","movement_demon","battery_raider"] : ["movement_demon","battery_raider","titanless"]))
            FDRL_Check(FDRL_BuyBlocked(fresh,id)=="" && FDRL_GrantPilotAugment(fresh,id),"Pilot ownership order allows "+id)
        FDRL_Check(fresh.titanless && fresh.pilotAugments.len()==3 && FDRL_BuyBlocked(fresh,"cloak_phase")!="","Titanless coexists with exactly one combo and Battery Raider")
        fresh.retry <- FDRL_NewRetryRecord(1)
        FDRL_RetryRefundRun(fresh)
        FDRL_Check(fresh.titanless && fresh.pilotAugments.len()==3,"Earlier Titanless/combo/passive survive retry")
    }
    print("[FD-CATALOG] PASS augment revision: 44 IDs, retired save compatibility, Titanless Pilot migration/order/limits and actual-price retry refunds")
}

void function FDCatalog_ServerInit()
{
    FDRL_Init()
    AddCallback_EntitiesDidLoad(void function() { if (GetConVarBool("fd_catalog_model_only")) thread FDCatalog_Model(); else if(!GetConVarBool("fd_catalog_menu_only")) thread FDCatalog_Server() })
    if(GetConVarBool("fd_catalog_menu_only") && GetConVarBool("fd_catalog_direct")) AddCallback_EntitiesDidLoad(void function() { thread FDRate_Wait() })
}

void function FDCatalog_Model()
{
    wait 1.0
    try
    {
        FDRL_TestModel()
        FDCatalog_AugmentRevision()
        FDBalance_Model()
        FDCatalog_PilotOrdnance()
        FDRL_TestAssets()
        FDCatalog_NativeStrafe()
        waitthread FDCatalog_CheckpointRecords()
        table run=FDRL_NewRun()
        FDRL_Prepare(run,0)
        FDRL_Check(!("curse" in run) && !("activeCurse" in run) && !("sale" in run.builds.ion),"Retired rules have no new stored state")
        FDRL_Check(FDRL_BuyBlocked(run,"field_repair")!="" && FDRL_BuyBlocked(run,"afterburner")!="","Retired augments stay blocked")
        run.shared.augments=["legion_wall","ion_flight"]
        FDRL_Check(FDRL_BuyBlocked(run,"field_repair")!="" && FDRL_BuyBlocked(run,"afterburner")!="","Retired Afterburner stays blocked with Borrowed Flight")
        foreach(string type in FDRL_TYPES)
        {
            FDRL_Check(FDRL_BuyBlocked(run,"ion_flight")=="Owned" && !FDRL_OfferEligible(run,type,"ion_flight"),"Owned global augment excluded on "+type)
            FDRL_Check(FDRL_BuyBlocked(run,"backup_xo16")=="","Buy for later use on "+type)
        }
        run.pilotAugments=["pulse_holo","battery_raider"]
        FDRL_Check(FDRL_BuyBlocked(run,"movement_demon")!="" && FDRL_BuyBlocked(run,"cloak_phase")!="" && FDRL_BuyBlocked(run,"battery_raider")=="Owned","Pilot combo and passive ownership")
        run.titanless=true
        // Titanless no longer blocks Titan purchases; they can be bought for later.
        FDRL_Check(FDRL_BuyBlocked(run,"shield_gate")=="","Titanless still allows Titan purchases")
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
        // Own every Pilot augment; one owned combo blocks the other combos.
        pick.pilotAugments=["pulse_holo"]
        foreach(string id in FDRL_POOL) if(FDRL_IsPilotAugment(id) && !FDRL_IsPilotCombo(id)) pick.pilotAugments.append(id)
        FDRL_RefreshCards(pick,"ion")
        FDRL_Check(FDRL_JSONEqual(pick.reward.cards,["cash","cash","cash"]),"Exhausted free cards fall back to cash: "+EncodeJSON({cards=pick.reward.cards}))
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
        run.cash=10000
        run.waveEarnings=1000
        FDRL_FailWave()
        FDRL_Check(run.cash==10000,"Large balance survives combined earnings/refund rollback")
        delete file.stateByUID["catalog_refund_fixture"]
        foreach(string category in ["Defense","Mobility","Firepower","Core"])
        {
            FDRL_Check(FDRL_CategoryBonusText(category,0)==FDRL_CategoryBonusText(category,1),"No premature bonus "+category)
            FDRL_Check(FDRL_CategoryBonusText(category,2)!=FDRL_CategoryBonusText(category,4),"Tier four replaces tier two "+category)
        }
        SetConVarInt("fd_rl_test_prices",0)
        FDRL_Check(FDRL_ShopPrice(GetConVarInt("fd_rl_augment_price"))==350 && FDRL_UpgradePrice()==200,"Normal prices")
        SetConVarInt("fd_rl_test_prices",1)
        FDRL_Check(FDRL_ShopPrice(GetConVarInt("fd_rl_augment_price"))==350 && FDRL_UpgradePrice()==200,"Testing retains normal prices")
        print("[FD-CATALOG] PASS MODEL native shared/cards/assets, catalog restrictions, nine-Titan ownership, refunds, prices and category text")
    }
    catch(ex) { print("[FD-CATALOG] FAIL MODEL "+ex) }
    wait 1.0
    ServerCommand("quit")
}

void function FDCatalog_PilotOrdnance()
{
    array<entity> points=GetEntArrayByClass_Expensive("info_spawnpoint_titan")
    entity fixture=FDTitanTeam_CreateNPC("titan_atlas_tracker",points[0].GetOrigin(),points[0].GetAngles(),"Pilot ordnance fixture")
    int cases=0
    foreach(string name in ["mp_weapon_grenade_emp","mp_weapon_frag_grenade","mp_weapon_thermite_grenade","mp_weapon_satchel","mp_weapon_grenade_gravity","mp_weapon_grenade_electric_smoke"])
        foreach(bool kit in [false,true])
        {
            fixture.TakeOffhandWeapon(OFFHAND_SPECIAL)
            array<string> nativeMods
            if(kit) nativeMods.append("pas_ordnance_pack")
            fixture.GiveOffhandWeapon(name,OFFHAND_SPECIAL,nativeMods)
            entity grenade=fixture.GetOffhandWeapon(OFFHAND_SPECIAL)
            int baseline=grenade.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)
            int cost=grenade.GetWeaponSettingInt(eWeaponVar.ammo_per_shot)
            float rate=grenade.GetWeaponSettingFloat(eWeaponVar.regen_ammo_refill_rate)
            // Rank five first reproduces the live Arc Grenade failure directly.
            foreach(int rank in [5,0,1,2,3,4,5,0])
            {
                grenade.SetWeaponPrimaryClipCount(cost)
                int reserve=grenade.GetWeaponPrimaryAmmoCount()
                FDRL_ApplyCapacity(grenade,clone nativeMods,rank,false,true)
                int target=FDRL_PilotCharges(baseline/cost,rank)*cost
                FDRL_Check(grenade.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)==target,"Pilot capacity "+name+" rank="+rank+" kit="+kit)
                FDRL_Check(grenade.GetWeaponPrimaryClipCount()==cost && grenade.GetWeaponPrimaryAmmoCount()==reserve,"Pilot capacity preserves spent ammo "+name)
                FDRL_ApplyCapacity(grenade,clone nativeMods,rank,false,true)
                FDRL_Check(grenade.GetWeaponPrimaryClipCount()==cost && grenade.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)==target,"Pilot capacity refresh does not stack/refill "+name)
                FDRL_Check(grenade.GetWeaponSettingInt(eWeaponVar.ammo_per_shot)==cost && fabs(grenade.GetWeaponSettingFloat(eWeaponVar.regen_ammo_refill_rate)-rate)<0.001 && (!kit || grenade.HasMod("pas_ordnance_pack")),"Pilot native cost and ordnance kit retained "+name)
                cases++
            }
        }
    fixture.Destroy()
    print("[FD-CATALOG] PASS Pilot ordnance "+cases+" native rank/kit cases; refresh, rollback, ammo preservation and native cost/regen")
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
                FDRL_Check(fabs(gun.GetWeaponSettingFloat(eWeaponVar.ads_move_speed_scale)-(native<1.0 ? 0.7+0.3*native : native))<0.001,"Combat Strafe removes 70% of native penalty: "+type+" rank="+rank+" kit="+kit)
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
    run.shared.augments=["legion_wall","shield_gate"]
    run.shared.ranks.magazine=2
    FDRL_AssignAbilityKey(run.shared,"legion_wall")
    FDRL_SyncBuilds(run)
    run.retry <- FDRL_NewRetryRecord(0)
    // Old and new prices can coexist in a supported checkpoint. Never reprice them.
    run.retry.paid=[{kind="augment",ref="legion_wall",cost=750},{kind="upgrade",ref="magazine",cost=300},
        {kind="augment",ref="shield_gate",cost=500},{kind="upgrade",ref="magazine",cost=200}]
    run.retry.earlier=["item_checkpoint","trap_checkpoint"]
    run.retry.inventory=[{ref="burnmeter_at_turret_weapon_infinite",id="item_checkpoint",round=0,kills=2}]
    run.retry.equipment=[{kind="arc",id="trap_checkpoint",owner="local_checkpoint",origin=[120.0,30.0,0.0],angles=[0.0,90.0,0.0],reward="burnmeter_arc_trap",round=0,remaining=4.0}]
    run.retry.shields=2
    run.retry.frozen=true
    table snapshot={schema=2,spawn="fresh_pilot",phase="combat",identity="catalog_checkpoint",unfinished=true,map=GetMapName(),playlist=GetCurrentPlaylistName(),wave=0,retries=2,reserve=200,
        harvester={health=1000,shield=1000},friendlies={defenderType="ion",home=[0.0,0.0,0.0],slots=[{body={alive=false},remaining=0.0,drops=0},{body={alive=false},remaining=0.0,drops=0},{body={alive=false},remaining=0.0,drops=0}]},
        equipment=run.retry.equipment,players={local_checkpoint={run=run,aegis={interval={},damage={},awarded=0,attempt=0,summary=false},inventory=["burnmeter_at_turret_weapon_infinite"],inventoryState=run.retry.inventory,shields=2,rodeo=0}}}
    FDRL_Check(FDRL_RunMetadataValid(snapshot) && FDRL_CheckpointValid(snapshot),"Complete new retry/Arc Trap/inventory schema validates")
    FDRL_Check(FDRL_StoreSave("run","catalog_checkpoint",snapshot),"Native combat record writes and verifies")
    table saved=FDRL_StoreLoad("run",true)
    FDRL_Check(saved.ok && FDRL_JSONEqual(saved.payload,snapshot),"Combat record retains paid-break ledger, earlier equipment and once-only free claim")
    table restored=DecodeJSON(EncodeJSON(saved.payload.players.local_checkpoint.run),true)
    FDRL_ClearRetiredRunState(restored)
    FDRL_Check(FDRL_ValidateRunSnapshot(restored) && FDRL_RetryDataValid(restored.retry),"Mixed old/new paid prices remain valid after native disk/JSON restoration")
    string beforeRefund=EncodeJSON(saved.payload.players.local_checkpoint.run)
    FDRL_Check(FDRL_RetryRefundRun(restored)==1750 && restored.shared.ranks.magazine==0 && restored.shared.augments.len()==0 && restored.claimed==0,"Restore refunds actual 750/300 and 500/200 payments without losing the free claim")
    FDRL_Check(FDRL_RetryRefundRun(restored)==0 && beforeRefund==EncodeJSON(saved.payload.players.local_checkpoint.run),"Refund happens once and reading a save never refunds or reprices its purchases")
    print("[FD-CATALOG] PASS mixed-price checkpoint: actual 750/300 and 500/200 refunds once, no retroactive refunds")
    snapshot.players.local_checkpoint.run.mortarHunter <- true
    snapshot.players.local_checkpoint.mortar <- {owner="local_checkpoint",refreshedWave=0,units=[{origin=[120.0,30.0,180.0],health=87},{origin=[240.0,30.0,180.0],health=250}]}
    FDRL_Check(FDRL_CheckpointValid(snapshot) && FDRL_RunMetadataValid(snapshot),"Partial owned squad with wave marker validates in frontend and server")
    table badSquad=DecodeJSON(EncodeJSON(snapshot),true)
    badSquad.players.local_checkpoint.mortar.owner="another_player"
    FDRL_Check(!FDRL_CheckpointValid(badSquad) && !FDRL_RunMetadataValid(badSquad),"Wrong squad owner is rejected")
    badSquad=DecodeJSON(EncodeJSON(snapshot),true)
    badSquad.players.local_checkpoint.mortar.units[0].health=0
    FDRL_Check(!FDRL_CheckpointValid(badSquad) && !FDRL_RunMetadataValid(badSquad),"Dead drone cannot appear in surviving squad records")
    badSquad=DecodeJSON(EncodeJSON(snapshot),true)
    delete badSquad.players.local_checkpoint.mortar
    FDRL_Check(!FDRL_CheckpointValid(badSquad) && !FDRL_RunMetadataValid(badSquad),"Owned squad cannot silently lose its checkpoint")
    print("[FD-BALANCE] PASS checkpoint compatibility: legacy records, partial squad health/owner/wave marker and malformed squad rejection")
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

// Exercise real command payments at the exact affordability boundary in both modes.
void function FDCatalog_Payments(entity player)
{
    var run=FDRL_Run(player)
    string type=FDRL_Type(player)
    foreach(int mode in [0,1])
    {
        SetConVarInt("fd_rl_test_prices",mode)
        run.retry <- FDRL_NewRetryRecord(expect int(run.prepared))
        foreach(string stat in FDRL_STATS)
        {
            SetMoneyForPlayer(player,199)
            FDRL_HandleCommand(player,["upgrade","shared",stat,type])
            FDRL_Check(run.shared.ranks[stat]==0 && GetPlayerMoney(player)==199,"199 coins cannot buy a point: "+stat+" mode="+mode)
            for(int rank=1;rank<=5;rank++)
            {
                SetMoneyForPlayer(player,200)
                FDRL_HandleCommand(player,["upgrade","shared",stat,type])
                FDRL_Check(run.shared.ranks[stat]==rank && GetPlayerMoney(player)==0,"200 coins buys exactly one point: "+stat+" rank="+rank+" mode="+mode)
            }
            SetMoneyForPlayer(player,200)
            FDRL_HandleCommand(player,["upgrade","shared",stat,type])
            FDRL_Check(run.shared.ranks[stat]==5 && GetPlayerMoney(player)==200,"Point cap takes no payment: "+stat)
        }
        SetMoneyForPlayer(player,349)
        FDRL_HandleCommand(player,["buy",""+run.prepared,type,"shield_gate"])
        FDRL_Check(!run.shared.augments.contains("shield_gate") && GetPlayerMoney(player)==349,"349 coins cannot buy an augment")
        SetMoneyForPlayer(player,350)
        FDRL_HandleCommand(player,["buy",""+run.prepared,type,"shield_gate"])
        FDRL_Check(run.shared.augments.contains("shield_gate") && GetPlayerMoney(player)==0,"350 coins buys one augment")
        SetMoneyForPlayer(player,350)
        FDRL_HandleCommand(player,["buy",""+run.prepared,type,"shield_gate"])
        FDRL_Check(GetPlayerMoney(player)==350 && run.retry.paid.len()==26,"Duplicate augment takes no payment or ledger entry")
        foreach(var record in run.retry.paid)
            FDRL_Check(record.cost==(record.kind=="augment" ? 350 : 200),"Retry ledger records the actual new payment")
        FDRL_Check(FDRL_RetryRefundRun(run)==5350 && FDRL_RetryRefundRun(run)==0,"Five full rows and one augment refund their actual payments once")
        foreach(string stat in FDRL_STATS) FDRL_Check(run.shared.ranks[stat]==0,"Paid ranks roll back: "+stat)
        FDRL_Apply(player)
    }
    run.retry=FDRL_NewRetryRecord(expect int(run.prepared))
    SetConVarInt("fd_rl_test_prices",0)
    FDRL_Check(FDRL_MORTAR_PRICE==1000,"Mortar Hunter squad price stays 1000")
    print("[FD-CATALOG] PASS payments: normal/testing, five rows, caps, 199/200 and 349/350 boundaries, duplicates and actual-paid ledgers")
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
        FDCatalog_Payments(player)
        foreach ( BoostStoreData data in GetAvailableBoosts() ) print("[FD-CATALOG] ARMORY "+data.itemRef+" cost="+GetPlaylistBoostCost(data.itemRef,data.cost)+" locked="+IsItemLocked(player,data.itemRef))
        foreach ( string ref in ["burnmeter_ap_turret_weapon_infinite","burnmeter_at_turret_weapon_infinite","burnmeter_harvester_shield"] )
            FDRL_Check(!IsItemLocked(player,ref),"Solo support item is available: "+ref)
        foreach ( string chassis in ["ion","scorch","northstar","ronin","tone","legion","vanguard","#DEFAULT_TITAN_1","#DEFAULT_TITAN_6"] ) FDRL_Check(IsTitanLoadoutAvailable(player,chassis),"Solo Titan is available: "+chassis)
        SetConVarInt("fd_rl_test_prices",0)
        FDRL_Check(FDRL_ShopPrice(GetConVarInt("fd_rl_augment_price"))==350 && FDRL_UpgradePrice()==200,"Normal augment/point prices")
        SetConVarInt("fd_rl_test_prices",1)
        FDRL_Check(FDRL_ShopPrice(GetConVarInt("fd_rl_augment_price"))==350 && FDRL_UpgradePrice()==200,"Testing retains normal prices")
        SetMoneyForPlayer(player,2000)
        FDRL_HandleCommand(player,["buy",""+run.prepared,type,"field_repair"])
        FDRL_Check(GetPlayerMoney(player)==2000 && !run.shared.augments.contains("field_repair"),"Blocked prerequisite takes no payment")
        FDRL_HandleCommand(player,["reward_open"])
        string offered = expect string(run.reward.cards[0])
        array<string> stale = ["choose",""+run.prepared,"0",type,""+run.reward.opening,""+run.reward.revisions[0],offered]
        FDRL_HandleCommand(player,["buy",""+run.prepared,type,offered])
        FDRL_Check(GetPlayerMoney(player)==1650 && FDRL_BuyBlocked(run,offered)=="Owned" && !run.reward.cards.contains(offered),"Normal payment refreshes ready free cards")
        int claimed = expect int(run.claimed)
        FDRL_HandleCommand(player,stale)
        FDRL_HandleCommand(player,["buy",""+run.prepared,type,offered])
        FDRL_Check(run.claimed==claimed && GetPlayerMoney(player)==1650,"Old reward and duplicate paid clicks reject")
        int bought = 1
        for ( int pass=0; pass<2; pass++ )
            foreach ( string id in FDRL_POOL )
            {
                if ( id=="titanless" || FDRL_BuyBlocked(run,id)!="" ) continue
                SetMoneyForPlayer(player,2000)
                FDRL_HandleCommand(player,["buy",""+run.prepared,type,id])
                FDRL_Check(FDRL_BuyBlocked(run,id)=="Owned" && GetPlayerMoney(player)==1650,"Catalog normal-price purchase "+id)
                bought++
            }
        FDRL_Check(bought==35,"All non-exclusive non-Titanless augments buy without a wave cap")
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
        FDRL_Check(run.claimed==run.prepared && GetPlayerMoney(player)==1100,"Cash reward claimed once")
        int cash=GetPlayerMoney(player)
        FDRL_HandleCommand(player,["choose",""+run.prepared,"0",type,""+run.reward.opening,""+run.reward.revisions[0],"cash"])
        FDRL_Check(GetPlayerMoney(player)==cash,"Free claim cannot repeat")
        FDRL_RetryFreeze()
        FDRL_FailWave()
        FDRL_Check(GetPlayerMoney(player)==5100 && run.shared.augments.len()==0 && run.pilotAugments.len()==0 && run.claimed==run.prepared,"Break purchases refund actual normal prices and retain the free 100-coin claim above 5000")
        FDRL_FailWave()
        FDRL_Check(GetPlayerMoney(player)==5100,"Repeated refund is idempotent")
        FDRL_Check(FDRL_BuyBlocked(run,"ion_flight")=="" && FDRL_OfferEligible(run,type,"ion_flight"),"Refunded augment becomes eligible again")
        print("[FD-CATALOG] PASS catalog purchases, all nine Titans, ready/old cards, prices, requirements, exhaustion and once-only rewards")
        player.s.fdCatalogEquipmentPassed <- false
        waitthread FDCatalog_RetryEquipment(player)
        FDRL_Check(player.s.fdCatalogEquipmentPassed,"Equipment child check did not finish")
        SetConVarInt("fd_catalog_done",1)
        print("[FD-CATALOG] PASS SERVER")
    }
    catch ( ex ) { print("[FD-CATALOG] FAIL SERVER "+ex) }
    for ( int i=0; i<40; i++ ) print("[FD-CATALOG] flush "+i)
}

void function FDCatalog_RetryEquipment( entity player )
{
    // Claiming the free reward releases the real first-wave start. Let its
    // checkpoint/freeze finish before constructing this controlled retry case.
    float deadline=Time()+5.0
    while(!GetGlobalNetBool("FD_waveActive") && Time()<deadline) WaitFrame()
    FDRL_Check(GetGlobalNetBool("FD_waveActive"),"Native first wave did not finish starting")
    file.intermission=true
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
    turret.SetHealth(444)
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
    SetMoneyForPlayer(player,1000)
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
    FDRL_Check(run.retry.inventory.len()==1 && run.retry.shields==2,"Combat start excludes break purchases from normal retry equipment: inventory="+run.retry.inventory.len()+" shields="+run.retry.shields+" earlier="+EncodeJSON({items=run.retry.earlier}))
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
    FDRL_Check(GetPlayerMoney(player)==1000 && GetTeamReserve()==200,"Refunds combined with spending earned cash and bank transfer cannot mint coins")
    waitthread FDRL_RetryRestoreEquipment()
    FDRL_Check(FDRL_CaptureEquipment().len()==2 && player.GetPlayerNetInt("numHarvesterShieldBoost")==2 && player.GetPlayerNetInt("numSuperRodeoGrenades")==1,"Destroyed earlier equipment and spent earlier charges restore")
    FDRL_Check(FDRL_CaptureInventoryState(player).len()==1 && FDRL_CaptureInventoryState(player)[0].id==inventory[0].id,"Earlier inventory identity restores; refunded item removed")
    foreach ( record in FDRL_CaptureEquipment() )
        if (record.kind=="turret") FDRL_Check(record.body.health==444 && record.body.shield==123 && record.kills==7,"Sentry health/shields/kills restore")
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
    player.s.fdCatalogEquipmentPassed = true
}
#endif

#if UI
bool fdCatalogStarted=false
void function FDCatalog_UIInit()
{
    if (GetConVarBool("fd_catalog_menu_only"))
    {
        thread FDCatalog_MenuOnly()
        return
    }
    AddMenuEventHandler(GetMenu("MainMenu"),eUIEvent.MENU_OPEN,FDCatalog_Open)
    thread FDCatalog_DirectOpen()
}
void function FDCatalog_MenuOnly()
{
    if(GetConVarBool("fd_catalog_direct"))
    {
        float deadline=Time()+150.0
        while(!IsFullyConnected() && Time()<deadline) wait 0.1
        if(!IsFullyConnected()) { print("[FD-CATALOG] FAIL direct presentation connection timed out"); return }
        while(GetConVarInt("fd_catalog_native_ready")!=1 && Time()<deadline) wait 0.1
        if(GetConVarInt("fd_catalog_native_ready")!=1) { print("[FD-CATALOG] FAIL native Playing/intro timed out"); return }
    }
    wait 2.0
    FDCatalog_MenuModel()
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
        if(Hud_IsVisible(Hud_GetChild(solo,"Resume"))) throw "Empty profile shows Resume"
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
        SetConVarInt("fd_catalog_render_fixture",1)
        FDSolo_Draw()
        var solo=GetMenu("FDSoloMenu")
        if(Hud_IsVisible(Hud_GetChild(solo,"Resume"))) throw "Unchecked/empty save shows Resume"
        foreach(string ref in ["ion","scorch","northstar","ronin","tone","legion","vanguard"])
            if(IsItemLocked(GetUIPlayer(),ref)) throw "Frontend Titan locked: "+ref
        CloseAllInGameMenus()
        var menu=GetMenu("FDRLShopMenu")
        print("[FD-CATALOG] VIEWPORT "+Hud_GetWidth(menu)+"x"+Hud_GetHeight(menu))
        AdvanceMenu(menu)
        table states
        foreach(string id in FDRL_POOL) states[id]<-""
        table state={catalog=states,counts={Defense=0,Mobility=0,Firepower=0,Core=0},pilotAugments=[],abilityKeys={},cash=2000,augmentPrice=500,canBuy=true,message=""}
        state.action <- "shop"
        state.wave <- 0
        state.total <- 5
        state.type <- "ion"
        state.claimed <- true
        state.mustChoose <- false
        state.ranks <- {magazine=0,sprint=0,ability=0,meter=0,pilot=0}
        state.upgradePrice <- 200
        state.magazineText <- ""
        state.titanless <- false
        FDRL_SetShopSection(2)
        FDRL_UIState(EncodeJSON(state))
        FDRL_LayoutArmorySections()
        var armory=GetMenu("BoostStoreMenu")
        foreach(string name in ["GridPanel","ItemDetails","ActivationCosts","ContributeButtonPC","WithdrawlButtonPC","FDRLUpgrades","FDRLAugments"])
            if(Hud_GetChild(armory,name)==null) throw "Native Armory child missing: "+name
        if(FDRL_TextStyle("Use Stim and Grapple.",4,"Stim")!=1 || FDRL_TextStyle("Lasts 50% longer.",6,"50%")!=2 || FDRL_TextStyle("Deals 25% less damage.",6,"25%")!=1) throw "Inline ability, buff or penalty style"
        int seen=0
        foreach(int category,string name in FDRL_CatalogCategories())
        {
            catalogUI.category=category
            array<string> ids=FDRL_CatalogIDs()
            catalogUI.scroll=0.0
            FDRL_DrawCatalog(menu,state,true)
            if(catalogUI.visible.len()!=ids.len()) throw "Pane omits category cards"
            foreach(int index,string id in catalogUI.visible)
            {
                FDRL_CatalogReveal(index)
                wait 0.05
                if(!FDRL_CatalogCardInView(index)) throw "Revealed card remains blocked from keyboard activation: "+id
                var button=FDRL_CatalogChild("Catalog"+index)
                var pos=Hud_GetAbsPos(button)
                var panePos=Hud_GetAbsPos(catalogUI.pane)
                if(!GetConVarBool("fd_catalog_component") && (pos[0]<panePos[0] || pos[1]<panePos[1]-1 || pos[0]+Hud_GetWidth(button)>panePos[0]+Hud_GetWidth(catalogUI.pane)+1 || pos[1]+Hud_GetHeight(button)>panePos[1]+Hud_GetHeight(catalogUI.pane)+1)) throw "Revealed card outside pane: "+id+" x="+pos[0]+" y="+pos[1]+" pane="+panePos[0]+","+panePos[1]+" cardHeight="+Hud_GetHeight(button)+" paneHeight="+Hud_GetHeight(catalogUI.pane)+" scroll="+catalogUI.scroll+" contentY="+Hud_GetY(catalogUI.content)
                if(Hud_GetUTF8Text(FDRL_CatalogChild("CatalogTitle"+index))!=FDRL_Name(id)) throw "Card title mismatch"
                if(Hud_GetUTF8Text(FDRL_CatalogChild("CatalogState"+index))!="350 coins") throw "Card price mismatch: "+id
                if(Hud_GetUTF8Text(FDRL_CatalogChild("CatalogDetails"+index)).tolower().find("added titan key")!=null) throw "Generic key wording remains"
                if(Hud_GetUTF8Text(FDRL_CatalogChild("CatalogDescription"+index))!=FDRL_Description(id)) throw "Card description mismatch: "+id
                foreach(string prefix in ["CatalogTitle","CatalogDescription","CatalogState"])
                {
                    var label=FDRL_CatalogChild(prefix+index)
                    var labelPos=Hud_GetAbsPos(label)
                    if(Hud_GetY(label)<Hud_GetY(button) || Hud_GetY(label)+Hud_GetHeight(label)>Hud_GetY(button)+Hud_GetHeight(button)+1) throw "Shop label outside card: "+id
                }
            }
            FDRL_CatalogPosition(-100.0)
            wait 0.05
            if(catalogUI.scroll!=0 || Hud_GetY(catalogUI.content)!=0) throw "Top clamp failed"
            FDRL_CatalogScroll(1)
            wait 0.05
            if(catalogUI.maxScroll>0 && (catalogUI.scroll<=0 || Hud_GetY(catalogUI.content)>=0)) throw "Wheel did not move content: "+name+" scroll="+catalogUI.scroll+" max="+catalogUI.maxScroll+" y="+Hud_GetY(catalogUI.content)
            FDRL_CatalogDrag(0,-10000)
            wait 0.05
            if(fabs(catalogUI.scroll-catalogUI.maxScroll)>1) throw "Drag bottom clamp failed"
            FDRL_CatalogDrag(0,10000)
            wait 0.05
            if(catalogUI.scroll!=0) throw "Drag top clamp failed"
            if(Hud_IsVisible(Hud_GetChild(menu,"CatalogScrollCapture"))!=(catalogUI.maxScroll>0)) throw "Scrollbar overflow visibility"
            seen+=ids.len()
        }
        if(seen!=44) throw "Catalog missing IDs"
        catalogUI.category=1
        FDRL_DrawCatalog(menu,state,true)
        int card=catalogUI.visible.find("ion_flight")
        if(card<0) throw "Borrowed Flight card missing from Mobility"
        var metric=FDRL_CatalogChild("FooterMeasure")
        foreach(string warning in FDCatalog_BlockedReasons())
        {
            state.catalog.ion_flight=warning
            FDRL_DrawCatalog(menu,state,true)
            var footer=FDRL_CatalogChild("CatalogState"+card)
            int width=Hud_GetWidth(footer)
            Hud_SetText(metric,warning)
            int textWidth=Hud_GetTextWidth(metric)
            if(textWidth<=0) throw "Native footer font measurement unavailable: "+warning
            if(textWidth>width) throw "Blocked shop warning wraps below its footer: "+warning+" text="+textWidth+" width="+width
            print("[FD-CATALOG] FOOTER "+warning+" text="+textWidth+" width="+width)
        }
        var footer=FDRL_CatalogChild("CatalogState"+card)
        int width=Hud_GetWidth(footer)
        Hud_SetText(metric,"Requires native VTOL or Borrowed Flight.")
        int oldWidth=Hud_GetTextWidth(metric)
        if(oldWidth<=width) throw "Footer check did not reproduce the original wrapping bug"
        print("[FD-CATALOG] PASS original warning exceeds footer: text="+oldWidth+" width="+width)
        wait 0.5
        ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-shop-blocked-warning")
        wait 0.5
        state.catalog.ion_flight=""
        FDRL_DrawCatalog(menu,state,true)
        print("[FD-CATALOG] PASS all live blocked warnings fit the existing single-line footer")
        catalogUI.category=0
        state.cash=349
        FDRL_DrawCatalog(menu,state,true)
        if(Hud_GetUTF8Text(FDRL_CatalogChild("CatalogState0"))!="350 coins") throw "349-coin augment price text"
        state.cash=350
        FDRL_DrawCatalog(menu,state,true)
        if(Hud_GetUTF8Text(FDRL_CatalogChild("CatalogState0")).find("Not enough coins.")!=null) throw "350-coin augment affordability text"
        FDRL_SetShopSection(1)
        foreach(int cash in [199,200,999,1000])
        {
            state.cash=cash
            FDRL_UIState(EncodeJSON(state))
            for(int i=0;i<6;i++)
                if(Hud_IsEnabled(Hud_GetChild(menu,"Item"+i))!=(cash>=200)) throw "Point UI affordability: "+i+" cash="+cash
            if(Hud_IsEnabled(Hud_GetChild(menu,"Item6"))!=(cash>=1000)) throw "Squad UI affordability: "+cash
            if(Hud_GetUTF8Text(Hud_GetChild(menu,"UpgradePrice0"))!="200") throw "Point price text"
        }
        state.cash=2000
        FDRL_UIState(EncodeJSON(state))
        FDRL_SetShopSection(2)
        print("[FD-CATALOG] PASS UI prices: 44 cards at 500, six upgrades at 200, squad at 1000, exact affordability boundaries")
        catalogUI.category=2
        catalogUI.scroll=200.0
        FDRL_DrawCatalog(menu,state,true)
        string first=catalogUI.visible[0]
        state.catalog[first]="Owned"
        state.cash=1999
        FDRL_DrawCatalog(menu,state,true)
        string visibleID=catalogUI.visible[0]
        FDRL_CatalogBuy(0)
        if(catalogUI.scroll!=0.0 || catalogUI.visible[0]!=visibleID) throw "Refresh changes fixed catalog"
        FDRL_CatalogCategory(4)
        FDRL_CatalogCategory(2)
        if(catalogUI.scroll!=0.0) throw "Category switch scrolls fixed catalog"
        FDRL_SetShopSection(1)
        float retained=catalogUI.scroll
        FDRL_CatalogScroll(1)
        FDRL_CatalogDrag(0,-100)
        if(catalogUI.scroll!=retained || Hud_IsVisible(catalogUI.pane) || Hud_IsVisible(Hud_GetChild(menu,"CatalogScrollCapture"))) throw "Hidden catalog consumes scroll or drag"
        FDRL_SetShopSection(2)
        if(catalogUI.scroll!=retained) throw "Tab switch loses scroll"
        catalogUI.mouseTarget=FDRL_CatalogChild("Catalog0")
        FDRL_DrawCatalog(menu,state,true)
        if(catalogUI.mouseTarget==null) throw "Unchanged server refresh cancels a pending mouse press"
        FDRL_CatalogScroll(1)
        if(catalogUI.scroll!=0.0) throw "Scroll moves fixed catalog"
        FDRL_CatalogPosition(20*catalogUI.scale)
        if(!Hud_IsVisible(FDRL_CatalogChild("CatalogIcon0"))) throw "Fixed card icon disappeared"
        catalogUI.category=0
        catalogUI.scroll=0.0
        state.counts.Defense=4
        FDRL_DrawCatalog(menu,state,true)
        if(Hud_GetUTF8Text(Hud_GetChild(menu,"CategoryBonus0"))!="Take 30% less damage.") throw "Four-augment category bonus text"
        waitthread FDCatalog_Presentation(state)
        if(GetConVarBool("fd_catalog_component")) print("[FD-CATALOG] PASS COMPONENT all 44 cards, fixed 4x3 layout and current bonus; no graphics-frame, physical-input or screenshot verification")
        else print("[FD-CATALOG] PASS UI all 44 native cards, bounds, categories, owned input, fixed grid and current bonus")
        SetConVarInt("fd_catalog_presentation_done",1)
        if(GetConVarBool("fd_catalog_menu_only") && GetConVarBool("fd_catalog_direct"))
        {
            float deadline=Time()+30.0
            while(GetConVarInt("fd_catalog_done")!=1 && Time()<deadline) wait 0.1
            if(GetConVarInt("fd_catalog_done")!=1) throw "Native Aegis summary checks did not finish before UI teardown"
        }
        for(int i=0;i<250;i++) print("[FD-CATALOG] UI flush "+i)
        if(GetConVarBool("fd_catalog_menu_only")) ClientCommand("quit")
    }
    catch(ex) { print("[FD-CATALOG] FAIL UI "+ex) }
}

void function FDCatalog_CheckStyledText( var textOwner, string name )
{
    if(GetConVarBool("fd_catalog_plain_text")) return
    string paneName=name
    if(name.find("CatalogDetails")==0) paneName="CatalogDescription"+name.slice(14)
    if(name.find("CardExtra")==0)
    {
        var metadata=Hud_GetChild(textOwner,name)
        if(Hud_IsVisible(metadata) && Hud_GetTextWidth(metadata)>Hud_GetWidth(metadata)+1) throw "Reward metadata clipped: "+name
        return
    }
    var pane=Hud_GetChild(textOwner,paneName+"Styled")
    string joined=""
    array<var> painted
    for(int i=0;i<12;i++)
        foreach(string prefix in ["Text","Bold"])
        {
            var label=Hud_GetChild(pane,prefix+i)
            if(!Hud_IsVisible(label)) continue
            if(Hud_GetY(label)+Hud_GetHeight(label)>Hud_GetHeight(pane)+1) throw "Styled text clipped vertically: "+name
            if(Hud_GetX(label)+Hud_GetTextWidth(label)>Hud_GetWidth(pane)+1) throw "Styled text clipped horizontally: "+name
            foreach(var previous in painted)
                if(Hud_GetX(label)<Hud_GetX(previous)+Hud_GetTextWidth(previous)-1 && Hud_GetX(label)+Hud_GetTextWidth(label)>Hud_GetX(previous)+1 && Hud_GetY(label)<Hud_GetY(previous)+Hud_GetHeight(previous)-1 && Hud_GetY(label)+Hud_GetHeight(label)>Hud_GetY(previous)+1) throw "Styled text runs overlap: "+name
            painted.append(label)
            joined+=Hud_GetUTF8Text(label)+" "
        }
    string expected=Hud_GetUTF8Text(Hud_GetChild(textOwner,name))
    foreach(string word in split(expected," \n")) if(joined.find(word)==null) throw "Styled text lost word: "+name+" "+word
}

void function FDCatalog_Presentation( table state )
{
    var shop=GetMenu("FDRLShopMenu")
    Hud_SetFocused(FDRL_CatalogChild("Catalog0"))
    wait 0.5
    ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-shop")
    wait 0.5
    FDRL_CatalogPosition(280*catalogUI.scale)
    wait 0.5
    ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-shop-scroll")
    wait 0.5
    FDRL_CatalogCategory(2)
    FDRL_CatalogPosition(0.0)
    wait 0.5
    ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-shop-missiles")
    wait 0.5
    FDRL_CatalogPosition(catalogUI.maxScroll)
    wait 0.5
    ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-shop-bottom")
    wait 0.5
    FDRL_CatalogCategory(3)
    for(int i=0;i<catalogUI.visible.len();i++) if(catalogUI.visible[i]=="core_aftershock") FDRL_CatalogReveal(i)
    wait 0.5
    ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-shop-core")
    wait 0.5
    var reward=GetMenu("FDRLRewardMenu")
    state.action="update"
    state.claimed=false
    state.offers <- ["backup_xo16","heat_shield","core_aftershock"]
    state.opening <- 1
    state.rewardActive <- true
    state.cardReroll <- [1,1,1]
    state.revisions <- [0,0,0]
    FDRL_UIState(EncodeJSON(state))
    CloseActiveMenu()
    AdvanceMenu(reward)
    int checked=0
    array<string> rewardIDs=clone FDRL_POOL
    rewardIDs.extend(FDRL_GOLD_BUNDLES)
    foreach(string id in rewardIDs)
    {
        state.offers[0]=id
        FDRL_UIState(EncodeJSON(state))
        if(Hud_GetUTF8Text(Hud_GetChild(reward,"CardDetail0"))!=FDRL_Description(id) || Hud_GetUTF8Text(Hud_GetChild(reward,"CardExtra0"))!=FDRL_AugmentDetails(id)) throw "Reward text disagrees with shop: "+id
        FDCatalog_CheckStyledText(reward,"CardDetail0")
        FDCatalog_CheckStyledText(reward,"CardExtra0")
        var card=Hud_GetChild(reward,"Select0")
        var roll=Hud_GetChild(reward,"Reroll0")
        if(Hud_GetY(roll)<Hud_GetY(card)+Hud_GetHeight(card)) throw "Reroll overlaps shorter card"
        if(Hud_GetHeight(card)!=Hud_GetHeight(Hud_GetChild(reward,"Select1")) || Hud_GetHeight(card)!=Hud_GetHeight(Hud_GetChild(reward,"Select2"))) throw "Reward cards have unequal heights"
        if(Hud_GetHeight(card)>=int(600*Hud_GetHeight(reward)/1080.0)) throw "Reward card still too tall"
        if((FDRL_IsGold(id) || FDRL_Category(id)=="Pilot") && Hud_IsVisible(Hud_GetChild(reward,"CardProgress0"))) throw "Removed reward footer is still visible"
        if((id=="core_guard" || id=="melee_repair" || id=="encore") && Hud_IsVisible(Hud_GetChild(reward,"CardExtra0"))) throw "Removed details paragraph is still visible"
        foreach(string name in ["CardTitle0","CardDetail0","CardExtra0","CardProgress0"])
        {
            var label=Hud_GetChild(reward,name)
            var pos=Hud_GetAbsPos(label)
            var card=Hud_GetChild(reward,"Select0")
            var origin=Hud_GetAbsPos(card)
            if(Hud_GetY(label)<Hud_GetY(card) || Hud_GetY(label)+Hud_GetHeight(label)>Hud_GetY(card)+Hud_GetHeight(card)) throw "Reward text outside card: "+name
        }
        checked++
    }
    if(Hud_GetUTF8Text(Hud_GetChild(reward,"Summary"))!="Defense 4 | Mobility 0 | Firepower 0 | Core 0") throw "Reward header contains wave or Titan text"
    state.offers=["backup_xo16","heat_shield","core_aftershock"]
    FDRL_UIState(EncodeJSON(state))
    Hud_SetFocused(Hud_GetChild(reward,"Select2"))
    wait 0.5
    ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-reward")
    wait 0.5
    state.offers=["multi_missiles","heat_shield","core_aftershock"]
    FDRL_UIState(EncodeJSON(state))
    wait 0.5
    ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-reward-missiles")
    wait 0.5
    state.offers=["titanless","ion_flight","battery_raider"]
    FDRL_UIState(EncodeJSON(state))
    wait 0.5
    ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-reward-long")
    wait 0.5
    state.offers=["gold_legion","gold_northstar","gold_ronin"]
    FDRL_UIState(EncodeJSON(state))
    wait 0.5
    ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-reward-gold")
    wait 0.5
    CloseActiveMenu()
    AdvanceMenu(shop)
    foreach(array owned in [[],["battery_raider","titanless"],["movement_demon","battery_raider","titanless"]])
    {
        state.pilotAugments=owned
        catalogUI.category=4
        FDRL_DrawCatalog(shop,state,true)
        if(Hud_GetUTF8Text(Hud_GetChild(shop,"CategoryBonus4"))!="" || Hud_GetUTF8Text(Hud_GetChild(shop,"CategoryCount4"))!="") throw "Pilot sidebar still mentions combos"
    }
    wait 0.5
    ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-shop-pilot")
    wait 0.5
    print("[FD-CATALOG] PASS shorter rewards, all normal/gold summaries, single-line metadata, hidden Pilot/gold footers and blank Pilot sidebar")
    print("[FD-CATALOG] PASS reward descriptions match all "+checked+" normal/gold entries; text bounds and short header")
    CloseActiveMenu()
    if(!IsFullyConnected()) return // Aegis assets/persistence require a connected native client.
    float rankStart=float(FD_TitanGetXPForLevel("ion",3))
    float nextRank=float(FD_TitanGetXPForLevel("ion",4))
    if(FDRL_AegisProgressText(rankStart+6.265)!="8 XP to rank 4") throw "Fractional Aegis example did not round up"
    if(FDRL_AegisProgressText(nextRank-0.001)!="1 XP to rank 4") throw "Aegis remainder rounded down to zero"
    if(FDRL_AegisProgressText(nextRank).find("XP to rank 5")==null) throw "Aegis rank boundary is stale"
    if(FDRL_AegisProgressText(float(FD_TitanGetMaxXP("ion")))!="Max Aegis rank") throw "Max Aegis text is wrong"
    if(FDRL_AegisProgressText(float(FD_TitanGetXPForLevel("ion",FD_TitanGetMaxLevel("ion"))))!="Max Aegis rank") throw "Max-rank text waits for the stored XP cap"
    print("[FD-CATALOG] PASS Aegis display rounding, rank boundaries and maximum")
    var menu=GetMenu("EditTitanLoadoutsMenu")
    var panel=Hud_GetChild(Hud_GetChild(menu,"TitanLoadoutDisplay"),"TitanLoadoutFD")
    table xp
    foreach(string type in ["ion","scorch","northstar","ronin","tone","legion","vanguard","archon","brute4"]) xp[type] <- 0
    int locks=0
    foreach(string type in ["ion","scorch","northstar","ronin","tone","legion","vanguard","#DEFAULT_TITAN_1","#DEFAULT_TITAN_6"])
    {
        array<ItemDisplayData> upgrades=FD_GetUpgradesForTitanClass(type)
        if(upgrades.len()!=7) throw "Aegis upgrade count: "+type
        foreach(int rank in [1,2,4,5,7,8,10,11,13,14,16,17,19,20])
        {
            xp[FDFW_Type(type)] = FD_TitanGetXPForLevel("ion",rank)
            FDRL_SetLocalAegis(FDRL_HexEncode(EncodeJSON(xp)))
            foreach(int index,ItemDisplayData item in upgrades)
            {
                int threshold=GetUnlockLevelReqWithParent(item.ref,item.parentRef)
                if(threshold!=2+index*3) throw "Aegis threshold disagrees with combat: "+type+" / "+index+" = "+threshold
                bool locked=IsSubItemLocked(GetUIPlayer(),item.ref,item.parentRef)
                if(locked!=(rank<threshold)) throw "Aegis lock disagrees with earned rank: "+type+" / "+rank
                var button=FDFW_AegisButton(Hud_GetChild(panel,"BtnSub"+index),item,type,index)
                if(Hud_IsLocked(button)!=locked) throw "Aegis button lock state"
                FDFW_ShowAegisDetail(panel,type,item)
                var detail=Hud_GetChild(menu,"FDFWAegisDetail")
                string text=Hud_GetUTF8Text(Hud_GetChild(detail,"Unlock"))
                if(locked && text!="Unlocks at Aegis Rank "+threshold+".") throw "Malformed Aegis unlock text: "+text
                if(!locked && text!="") throw "Unlocked Aegis shows locked requirement"
                if(FDFW_AegisDescription(type,item).find("Placeholder")!=null) throw "Brute4 placeholder remains"
                locks++
            }
        }
    }
    FDRL_SetLocalAegis(FDRL_HexEncode("{}"))
    FDFW_ClearAegisDetail(panel)
    CloseAllInGameMenus()
    AdvanceMenu(menu)
    FDFW_EnsureDefaultLoadouts()
    string ref=FDFW_DirectRef("#DEFAULT_TITAN_6")
    if(ref=="") throw "Brute4 default kit missing"
    FDFW_PreviewDirect(menu,ref)
    ItemDisplayData brute=FD_GetUpgradesForTitanClass("#DEFAULT_TITAN_6")[0]
    FDFW_ShowAegisDetail(panel,"#DEFAULT_TITAN_6",brute)
    Hud_SetFocused(FDFW_AegisButton(Hud_GetChild(panel,"BtnSub0"),brute,"#DEFAULT_TITAN_6",0))
    wait 0.5
    ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-aegis-locked")
    wait 0.5
    FDRL_SetLocalAegis(FDRL_HexEncode(EncodeJSON({brute4=rankStart+6.265})))
    FDFW_PreviewDirect(menu,ref)
    FDRL_AegisMenuLabel(menu,"brute4")
    if(Hud_GetUTF8Text(Hud_GetChild(menu,"FDFWAegisProgress"))!="8 XP to rank 4") throw "Native fractional Aegis label mismatch"
    wait 0.5
    ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-aegis-progress")
    wait 0.5
    FDRL_SetLocalAegis(FDRL_HexEncode(EncodeJSON({brute4=FD_TitanGetMaxXP("ion")})))
    FDFW_PreviewDirect(menu,ref)
    FDRL_AegisMenuLabel(menu,"brute4")
    if(Hud_GetUTF8Text(Hud_GetChild(menu,"FDFWAegisProgress"))!="Max Aegis rank") throw "Native max Aegis label mismatch: "+Hud_GetUTF8Text(Hud_GetChild(menu,"FDFWAegisProgress"))
    FDFW_ShowAegisDetail(panel,"#DEFAULT_TITAN_6",brute)
    Hud_SetFocused(FDFW_AegisButton(Hud_GetChild(panel,"BtnSub0"),brute,"#DEFAULT_TITAN_6",0))
    wait 0.5
    ClientCommand("jpeg fd_presentation_"+GetConVarString("fd_catalog_label")+"-aegis-earned")
    wait 0.5
    FDRL_SetLocalAegis(FDRL_HexEncode("{}"))
    CloseActiveMenu()
    print("[FD-CATALOG] PASS "+locks+" native Aegis button/threshold/tooltip checks across nine Titans; real Brute4 descriptions")
}
#endif
