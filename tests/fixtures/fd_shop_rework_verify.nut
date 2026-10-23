untyped
globalize_all_functions

#if SERVER
void function FDRework_Server(entity player)
{
    try
    {
    var run=FDRL_Run(player)
    table model=FDRL_NewRun()
    model.totalWaves=5
    for(int wave=0;wave<5;wave++)
    {
        FDRL_Prepare(model,wave)
        int gold=0
        array distinct
        foreach(string id in model.reward.cards)
        {
            if(FDRL_IsGold(id)) gold++
            FDNext_Check(!distinct.contains(id),"Duplicate reward in opening")
            distinct.append(id)
        }
        FDNext_Check(gold==(wave>=3?3:0),"Gold rewards outside last two waves")
    }
    model.totalWaves=20
    model.prepared=17
    FDNext_Check(!FDRL_GoldWave(model),"Twenty-wave gold starts too early")
    model.prepared=18
    FDNext_Check(FDRL_GoldWave(model),"Twenty-wave last-two detection failed")
    for(int remaining=0;remaining<=2;remaining++)
    {
        model=FDRL_NewRun()
        model.totalWaves=5
        foreach(int i,string bundle in FDRL_GOLD_BUNDLES)
            if(i>=remaining) foreach(string effect in FDRL_GoldEffects(bundle))
            {
                if(!("evolutions" in model.shared)) model.shared.evolutions <- []
                model.shared.evolutions.append(effect)
            }
        FDRL_Prepare(model,3)
        int gold=0
        foreach(string id in model.reward.cards) if(FDRL_IsGold(id)) gold++
        FDNext_Check(gold==remaining && !model.reward.cards.contains("cash"),"Gold exhaustion did not fill normal cards")
        if(remaining>0)
        {
            int index=0
            while(!FDRL_IsGold(model.reward.cards[index])) index++
            FDNext_Check(FDRL_CardAlternatives(model,"ion",index).len()==0,"Last available gold card rerolls to normal")
        }
        if(remaining==2)
        {
            model.reward.cards=["gold_ronin","gold_ronin","gold_legion"]
            FDRL_RefreshCards(model,"ion")
            int normal=0
            foreach(string id in model.reward.cards) if(!FDRL_IsGold(id) && id!="cash") normal++
            FDNext_Check(normal==1 && model.reward.cards[0]!=model.reward.cards[1],"Duplicate pending gold did not become a normal fallback")
        }
    }
    FDNext_Check(FDRL_GoldWave(run),"Fresh match did not start on the configured final wave")
    FDRL_Command(player,["reward_open"])
    foreach(string id in run.reward.cards) FDNext_Check(FDRL_IsGold(id),"Final wave must offer three gold bundles")
    FDRL_PushUI(player,"reward")
    SetConVarInt("fd_rework_stage",1)
    float deadline=Time()+30.0
    while(GetConVarInt("fd_rework_stage")!=2 && Time()<deadline) wait 0.1
    FDNext_Check(GetConVarInt("fd_rework_stage")==2,"Gold reward UI timed out")
    string bundle=expect string(run.reward.cards[0])
    int augments=expect int(run.shared.augments.len())
    int powers=expect int(run.shared.abilityKeys.len())
    // Old development saves may already contain half of a Titan bundle.
    run.shared.evolutions.append(FDRL_GoldEffects(bundle)[0])
    FDRL_Command(player,["choose",string(run.prepared),"0",FDRL_Type(player),string(run.reward.opening),string(run.reward.revisions[0]),bundle])
    FDNext_Check(run.claimed==run.prepared && FDRL_GoldOwned(run.shared,bundle),"One claim did not grant both effects")
    FDNext_Check(run.shared.evolutions.len()==2,"Partial saved bundle gained duplicate effects")
    FDRL_Command(player,["choose",string(run.prepared),"0",FDRL_Type(player),string(run.reward.opening),string(run.reward.revisions[0]),bundle])
    FDNext_Check(run.shared.evolutions.len()==2,"A repeated claim granted effects twice")
    FDNext_Check(run.shared.augments.len()==augments && run.shared.abilityKeys.len()==powers,"Gold bundle changed normal counts or keys")
    FDNext_Check(!FDRL_Grant(player,bundle,FDRL_Type(player)) && !FDRL_Grant(player,bundle,FDRL_Type(player),true),"Duplicate or paid gold grant accepted")
    int cash=GetPlayerMoney(player)
    FDRL_Command(player,["buy",string(run.prepared),FDRL_Type(player),"gold_ion"])
    FDNext_Check(GetPlayerMoney(player)==cash,"Gold purchase took payment")
    FDNext_Check(FDRL_BuyBlocked(run,"gold_ion")!="","Gold purchase guard missing")
    for(int i=0;i<6;i++) FDRL_Command(player,["upgrade","shared","fire_rate",FDRL_Type(player)])
    FDNext_Check(run.shared.ranks.fire_rate==5 && GetPlayerMoney(player)==cash-1000,"Fire-rate cap or actual payments failed")
    array<entity> points=GetEntArrayByClass_Expensive("info_spawnpoint_titan")
    foreach(string type in FDRL_TYPES)
    {
        TitanLoadoutDef loadout
        if(type=="archon" || type=="brute4") loadout=FDFW_DefaultLoadout(type=="archon"?"#DEFAULT_TITAN_1":"#DEFAULT_TITAN_6").loadout
        else { loadout.setFile=FDTitanGuard_Preset(type); OverwriteLoadoutWithDefaultsForSetFile(loadout) }
        entity titan=CreateNPCTitan(loadout.setFile,TEAM_MILITIA,points[0].GetOrigin(),points[0].GetAngles())
        SetSpawnOption_AISettings(titan,"npc_"+(type=="archon"?"titan_atlas_stickybomb":type=="brute4"?"titan_stryder_sniper":FDTitanGuard_Preset(type)))
        titan.ai.titanSpawnLoadout=loadout
        DispatchSpawn(titan)
        entity gun=titan.GetMainWeapons()[0]
        int ammo=minint(2,gun.GetWeaponPrimaryClipCount())
        if(gun.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)>0) gun.SetWeaponPrimaryClipCount(ammo)
        model=FDRL_NewRun()
        FDRL_SyncBuilds(model)
        FDRL_ApplyEntityStats(titan,model.shared.ranks,"",model.builds[type])
        float rate=gun.GetWeaponSettingFloat(eWeaponVar.fire_rate)
        model.shared.ranks.fire_rate=5
        FDRL_ApplyEntityStats(titan,model.shared.ranks,"",model.builds[type])
        FDNext_Check(fabs(gun.GetWeaponSettingFloat(eWeaponVar.fire_rate)-rate*1.5)<0.002,"Fire rate failed on "+type)
        FDRL_ApplyEntityStats(titan,model.shared.ranks,"",model.builds[type])
        FDNext_Check(fabs(gun.GetWeaponSettingFloat(eWeaponVar.fire_rate)-rate*1.5)<0.002 && gun.GetWeaponPrimaryClipCount()==ammo,"Fire rate refresh compounded or refilled "+type)
        titan.Destroy()
    }
    print("[FD-NEXT] PASS gold timing, cross-Titan bundles, duplicate/payment guards, fallback and nine-Titan fire-rate cap/refresh")
    foreach(string effect in FDRL_EVOLUTIONS) if(!run.shared.evolutions.contains(effect)) run.shared.evolutions.append(effect)
    FDRL_SyncBuilds(run)
    table snapshot=FDRL_CaptureCheckpoint()
    FDNext_Check(FDRL_CheckpointValid(snapshot),"New checkpoint invalid")
    table legacy=DecodeJSON(EncodeJSON(snapshot),true)
    var old=legacy.players[FDRL_PlayerIdentity(player)].run
    delete old.shared.ranks.fire_rate
    foreach(string type in FDRL_TYPES) if("fire_rate" in old.builds[type].ranks) delete old.builds[type].ranks.fire_rate
    FDNext_Check(FDRL_CheckpointValid(legacy) && FDRL_RunMetadataValid(legacy),"Old save without fire-rate rank rejected")
    FDRL_SyncBuilds(old)
    FDNext_Check(old.shared.ranks.fire_rate==0,"Old rank did not default to zero")
    FDNext_Check(FDRL_Grant(player,"melee_repair",FDRL_Type(player)),"Normal augment fixture grant failed")
    FDRL_PushUI(player,"shop")
    SetConVarInt("fd_rework_stage",3)
    deadline=Time()+60.0
    while(GetConVarInt("fd_rework_stage")!=4 && Time()<deadline) wait 0.1
    FDNext_Check(GetConVarInt("fd_rework_stage")==4,"Shop layout verification timed out")
    // Exercise the real save/exit path with evolved world equipment present.
    vector origin=player.GetOrigin()
    FDRL_EvolutionTripRestore(player,{kind="evo_trip",id="rework_save_trip",owner=FDRL_PlayerIdentity(player),type="ion",points=[FDRL_VectorData(origin+<100,0,0>),FDRL_VectorData(origin+<200,100,0>),FDRL_VectorData(origin+<200,-100,0>)],health=[300,200,100],remaining=4.0})
    if(GetConVarBool("fd_rework_combat_exit")) FDRL_FreezeCheckpoint()
    else FDRL_CheckpointIntermission()
    SetConVarInt("fd_rework_stage",9)
    print("[FD-NEXT] Request real Save and Leave; combat="+GetConVarBool("fd_rework_combat_exit"))
    deadline=Time()+100.0
    while(Time()<deadline) wait 0.1
    throw "Save and Leave did not return to frontend"
    }
    catch(ex)
    {
        print("[FD-NEXT] FAIL shop server "+ex)
        for(int i=0;i<200;i++) print("[FD-NEXT] flush "+i)
        ServerCommand("quit")
    }
}

#endif

#if UI
void function FDRework_UI()
{
    try
    {
        float deadline=Time()+180.0
        while(GetConVarInt("fd_rework_stage")!=1 && Time()<deadline) wait 0.1
        FDNext_Check(GetConVarInt("fd_rework_stage")==1,"Reward stage missing")
        wait 0.6
        ClientCommand("jpeg fd_next_"+GetConVarString("fd_next_label")+"-gold")
        SetConVarInt("fd_rework_stage",2)
        deadline=Time()+60.0
        while(GetConVarInt("fd_rework_stage")!=3 && Time()<deadline) wait 0.1
        FDNext_Check(GetConVarInt("fd_rework_stage")==3,"Upgrade stage missing")
        CloseAllDialogs()
        FDRL_OpenShopSection(1)
        deadline=Time()+20.0
        while(Time()<deadline && (!catalogUI.state.len() || !("ranks" in catalogUI.state) || !("fire_rate" in catalogUI.state.ranks) || catalogUI.state.ranks.fire_rate!=5 || catalogUI.state.cash!=4000)) wait 0.1
        FDRL_SetShopSection(1)
        wait 0.4
        var menu=GetMenu("FDRLShopMenu")
        for(int i=0;i<7;i++)
        {
            FDNext_Check(Hud_IsVisible(Hud_GetChild(menu,"UpgradeTitle"+i)),"Missing upgrade tile")
            FDRL_UpgradeFocus(i)
            FDNext_Check(Hud_GetUTF8Text(Hud_GetChild(menu,"UpgradeDescription"))==FDRL_UpgradeDescription(i,catalogUI.state),"Selected description does not follow focus")
        }
        FDNext_Check(GetTopNonDialogMenu()==menu,"Custom shop did not open through the native navigation")
        FDNext_Check(Hud_GetUTF8Text(Hud_GetChild(menu,"UpgradeTitle5"))=="+50% primary fire rate","Upgrade must show current total: "+Hud_GetUTF8Text(Hud_GetChild(menu,"UpgradeTitle5"))+" ranks="+EncodeJSON(catalogUI.state.ranks))
        FDRL_UpgradeFocus(5)
        ClientCommand("jpeg fd_next_"+GetConVarString("fd_next_label")+"-upgrades")
        wait 0.2
        FDRL_SetShopSection(2)
        wait 0.4
        for(int category=0;category<5;category++)
        {
            FDRL_CatalogCategory(category)
            FDNext_Check(catalogUI.maxScroll==0.0 && catalogUI.scroll==0.0,"Catalog still scrolls")
            for(int i=0;i<catalogUI.visible.len();i++)
            {
                var card=FDRL_CatalogChild("Catalog"+i)
                FDNext_Check(Hud_GetX(card)>=0 && Hud_GetY(card)>=0 && Hud_GetX(card)+Hud_GetWidth(card)<=Hud_GetWidth(catalogUI.pane)+1 && Hud_GetY(card)+Hud_GetHeight(card)<=Hud_GetHeight(catalogUI.pane)+1,"Card outside fixed grid")
                FDNext_Check(!FDRL_IsGold(catalogUI.visible[i]),"Gold card leaked into shop")
                if(i>=4) FDNext_Check(abs(Hud_GetY(card)-Hud_GetY(FDRL_CatalogChild("Catalog"+(i-4)))-int(catalogUI.rowStep))<=1,"Grid does not have four columns")
            }
            wait 0.3
            ClientCommand("jpeg fd_next_"+GetConVarString("fd_next_label")+"-category"+category)
            wait 0.2
        }
        print("[FD-NEXT] PASS native upgrade tiles, current totals, focus descriptions, five categories and non-scrolling 4x3 bounds")
        SetConVarInt("fd_rework_stage",4)
        deadline=Time()+30.0
        while(GetConVarInt("fd_rework_stage")!=9 && Time()<deadline) wait 0.1
        FDNext_Check(GetConVarInt("fd_rework_stage")==9,"Exit stage missing")
        FDSolo_SaveLeave()
    }
    catch(ex) { print("[FD-NEXT] FAIL shop UI "+ex); for(int i=0;i<200;i++) print("[FD-NEXT] flush "+i); ClientCommand("quit") }
}

void function FDRework_Returned()
{
    try
    {
        wait 1.0
        table loaded=FDRL_StoreLoad("run",true)
        FDNext_Check(loaded.ok && !loaded.absent && loaded.payload.unfinished,"Save and Leave lost resumable run")
        foreach(var record in loaded.payload.players)
        {
            FDNext_Check(record.run.shared.evolutions.len()==12 && record.run.shared.ranks.fire_rate==5,"Save and Leave lost bundles or fire-rate rank")
            FDNext_Check(record.run.cash==4000 && record.run.claimed==record.run.prepared,"Save and Leave changed cash or claimed reward")
        }
        FDSolo_Open(null)
        float deadline=Time()+10.0
        while(!FDSolo_ResumeAvailable() && Time()<deadline) wait 0.1
        FDNext_Check(FDSolo_ResumeAvailable(),"Saved run has no manual Resume action")
        print("[FD-NEXT] PASS finished shop-rework; real Save and Leave returned to frontend with verified saved bundles, rank, cash and manual Resume")
    }
    catch(ex) { print("[FD-NEXT] FAIL returned "+ex) }
    for(int i=0;i<30;i++) print("[FD-NEXT] flush "+i)
    wait 0.5
    ClientCommand("quit")
}
#endif
