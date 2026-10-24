untyped
globalize_all_functions

void function FDResume_Check( var condition, string detail ) { if ( !condition ) throw "Resume: " + detail }

#if UI
bool fdResumeStarted=false
void function FDResume_UIInit() { AddMenuEventHandler(GetMenu("MainMenu"),eUIEvent.MENU_OPEN,FDResume_Open) }
void function FDResume_Open()
{
    if(fdResumeStarted) return
    fdResumeStarted=true
    thread FDResume_UI()
}
void function FDResume_UI()
{
    wait 2.0
    FDSolo_Open(null)
    var menu=GetMenu("FDSoloMenu")
    var resume=Hud_GetChild(menu,"Resume")
    bool shouldShow=GetConVarString("fd_resume_stage")!="write"
    float checkDeadline=Time()+15.0
    while(shouldShow && !FDSolo_ResumeAvailable() && Time()<checkDeadline) wait 0.1
    FDResume_Check(Hud_IsVisible(resume)==shouldShow && Hud_IsEnabled(resume)==shouldShow,"Resume visibility follows a supported unfinished run")
    var start=Hud_GetChild(menu,"Start")
    FDResume_Check(Hud_GetY(resume)>Hud_GetY(start)+Hud_GetHeight(start),"Resume sits below Start without overlap")
    FDResume_Check(!Hud_IsVisible(Hud_GetChild(menu,"Back")),"Normal Back uses the native footer; launch cancel stays hidden")
    foreach(string name in ["Start","Resume","Back","Message"])
    {
        var control=Hud_GetChild(menu,name)
        var pos=Hud_GetAbsPos(control)
        FDResume_Check(pos[0]>=0 && pos[1]>=0 && pos[0]+Hud_GetWidth(control)<=Hud_GetWidth(menu) && pos[1]+Hud_GetHeight(control)<=Hud_GetHeight(menu),"menu bounds "+name)
    }
    print("[FD-RESUME] PASS conditional native Resume row; menu bounds")
    SetConVarInt("fd_solo_port",GetConVarInt("fd_resume_port"))
    SetConVarString("fd_solo_map","mp_homestead")
    SetConVarString("fd_solo_playlist","fd_easy")
    if(GetConVarString("fd_resume_stage")=="write")
    {
        FDResume_Check(!Hud_IsVisible(resume) && !FDSolo_ResumeAvailable(),"Absent save has no Resume action")
        print("[FD-RESUME] PASS absent save hides Resume")
        FDSolo_Start()
    }
    else
    {
        FDSolo_ResumeMenu(resume)
        float resumeDeadline=Time()+10.0
        while(GetActiveMenu()==menu && Time()<resumeDeadline) wait 0.1
        FDResume_Check(GetActiveMenu()!=menu,"Resume row handler opens saved-run confirmation")
        print("[FD-RESUME] PASS Resume row handler opens saved-run confirmation")
        FDSolo_ConfirmResume()
    }
    while(!IsFullyConnected()) wait 0.1
    while(GetConVarInt("fd_resume_done")==0) wait 0.1
    float leaveStarted=Time()
    if(GetConVarBool("fd_resume_abandon")) FDSolo_Abandon()
    else FDSolo_SaveLeave()
    float deadline=Time()+60.0
    while(IsFullyConnected() && Time()<deadline) wait 0.1
    if(IsFullyConnected()) { print("[FD-RESUME] FAIL verified exit timed out"); return }
    print("[FD-RESUME] Verified exit seconds="+(Time()-leaveStarted))
    wait 0.8
    FDResume_Check(GetTopNonDialogMenu()==GetMenu("MainMenu"),"verified exit stays on the main menu")
    if(GetConVarString("fd_resume_stage")=="read-intermission")
    {
        try
        {
            table ended=FDRL_StoreLoad("run")
            FDResume_Check(ended.ok && !ended.payload.unfinished,"abandoned run cannot resume")
            table replacement=DecodeJSON(EncodeJSON(ended.payload),true)
            replacement.identity="ui_replacement_test"
            replacement.unfinished=true
            FDResume_Check(FDRL_StoreSave("run","ui_replacement_test",replacement),"replacement fixture uses a valid saved run")
            SetConVarBool("fd_resume_no_launch",true)
            waitthread FDSolo_ReviewNewRun()
            FDResume_Check(GetConVarInt("fd_resume_new_start")==0,"replacement waits for confirmation")
            CloseAllDialogs()
            FDResume_Check(FDRL_StoreLoad("run").payload.unfinished,"cancelling replacement preserves the run")
            waitthread FDSolo_ReviewNewRun()
            FDSolo_ConfirmReplacement()
            float replacementDeadline=Time()+30.0
            while(GetConVarInt("fd_resume_new_start")==0 && Time()<replacementDeadline) wait 0.1
            FDResume_Check(GetConVarInt("fd_resume_new_start")==1 && !GetConVarBool("fd_rl_resume") && !FDRL_StoreLoad("run").payload.unfinished,"confirmed replacement finishes the old run and requests a fresh start")
            print("[FD-RESUME] PASS abandonment, replacement confirmation, cancel and fresh-start request")
        }
        catch(ex) { print("[FD-RESUME] FAIL UI "+ex); return }
    }
    print("[FD-RESUME] PASS UI save/leave returned to frontend")
    for(int i=0;i<80;i++) print("[FD-RESUME] flush "+i)
}
#endif

#if CLIENT
void function FDResume_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_resume_ready",void function(array<string> args) { GetLocalClientPlayer().ClientCommand("FD_ToggleReady true") })
    thread FDResume_PilotControls()
}
void function FDResume_PilotControls()
{
    while(GetConVarInt("fd_resume_weapons")==0) wait 0.1
    // The completion convar can arrive before the restored inventory snapshot.
    wait 0.5
    try
    {
        entity player=GetLocalClientPlayer()
        array<entity> guns=player.GetMainWeapons()
        FDResume_Check(guns.len()==3,"Pilot has three guns")
        entity mgl=null
        foreach(entity gun in guns)
        {
            print("[FD-RESUME] Pilot gun "+gun.GetWeaponClassName()+" type="+gun.GetWeaponType())
            if(gun.GetWeaponClassName()=="mp_weapon_mgl") mgl=gun
        }
        FDResume_Check(IsValid(mgl),"MGL exists in Pilot inventory")
        FDResume_Check(mgl.GetWeaponType()==WT_ANTITITAN,"MGL retains native Anti-Titan classification")
        for(int i=0;i<3;i++)
        {
            FDRL_DirectWeapon(player,i)
            wait 0.8
            FDResume_Check(player.GetActiveWeapon()==guns[i],"F1/F2/F3 selects actual Pilot slot "+i)
        }
        // Native tap/hold cycling must retain access to the Anti-Titan slot.
        foreach(int direction in [1,-1])
        {
            array<entity> visited
            for(int i=0;i<3;i++)
            {
                FDRL_Wheel(player,direction)
                wait 0.8
                if(!visited.contains(player.GetActiveWeapon())) visited.append(player.GetActiveWeapon())
            }
            FDResume_Check(visited.len()==3 && visited.contains(mgl),"Pilot wheel visits all three guns in direction "+direction)
        }
        SetConVarInt("fd_resume_weapons",2)
        print("[FD-RESUME] PASS Pilot MGL and native selection")
    }
    catch(ex) { print("[FD-RESUME] FAIL Pilot "+ex) }
}
#endif

#if SERVER
void function FDResume_ServerInit() { AddCallback_EntitiesDidLoad(void function(){thread FDResume_Run()}) }
void function FDResume_Run()
{
    try
    {
        entity player=null
        float deadline=Time()+160.0
        while(Time()<deadline)
        {
            foreach(entity candidate in GetPlayerArrayOfTeam(TEAM_MILITIA))
                if(GetGameState()==eGameState.Playing && !fdrlCheckpoint.restoring && IsAlive(candidate) && FDRL_Run(candidate)!=null && FDRL_Run(candidate).prepared>=0) player=candidate
            if(IsValid(player)) break
            wait 0.1
        }
        FDResume_Check(IsValid(player),"live match timed out")
        player.SetInvulnerable()
        entity harvester=GetGlobalNetEnt("FD_activeHarvester")
        harvester.SetInvulnerable()
        local run=FDRL_Run(player)
        string stage=GetConVarString("fd_resume_stage")
        if(stage=="write")
        {
            foreach(string name in ["mp_weapon_mgl","mp_weapon_defender","mp_weapon_rocket_launcher","mp_weapon_arc_launcher"])
            {
                entity anti=CreateWeaponEntityByName(name,player.GetOrigin(),player.GetAngles())
                anti.AllowUse(false)
                FDResume_Check(anti.GetWeaponType()==WT_ANTITITAN,"native Anti-Titan type for "+name)
                anti.Destroy()
            }
            player.SetPersistentVar("pilotLoadouts[0].secondary","mp_weapon_mgl")
            SetActivePilotLoadoutIndex(player,0)
            SetActivePilotLoadout(player)
            GivePilotLoadout(player,GetActivePilotLoadout(player))
            array<entity> pilotGuns=player.GetMainWeapons()
            foreach(entity gun in pilotGuns) gun.SetWeaponPrimaryClipCount(1)
            entity carrier=FDRL_NativeCarrier(player,"mp_weapon_fdrl_grenade_sonar")
            wait 0.1
            FDRL_StopCarriers(player)
            foreach(entity gun in pilotGuns)
                FDResume_Check(IsValid(gun) && player.GetMainWeapons().contains(gun) && gun.GetWeaponPrimaryClipCount()==1,"Pilot carrier retains the exact gun and spent ammo")
            print("[FD-RESUME] PASS Pilot carrier retains all three guns and ammunition")
            SetConVarInt("fd_resume_weapons",1)
            float weaponDeadline=Time()+16.0
            while(GetConVarInt("fd_resume_weapons")!=2 && Time()<weaponDeadline) wait 0.1
            FDResume_Check(GetConVarInt("fd_resume_weapons")==2,"Pilot control check completed")
            table baseline=FDRL_ProfileCapture(player)
            table changed=DecodeJSON(EncodeJSON(baseline),true)
            int xpIndex=FDRL_ProfilePaths().find("xp")
            changed.values[xpIndex].v=GetXPForLevel(5)
            changed.aegis.archon=12
            table delta=DecodeJSON(EncodeJSON(FDRL_ProfileDelta(changed,baseline,11)),true)
            FDResume_Check(FDRL_JSONEqual(FDRL_ExpandProfileDelta(delta,baseline,11),changed),"profile delta rebuilds the complete record")
            bool rejected=false
            try { FDRL_ExpandProfileDelta(delta,baseline,12) } catch(ex) { rejected=true }
            FDResume_Check(rejected,"stale profile delta is rejected")
            print("[FD-RESUME] PASS verified profile delta full="+EncodeJSON(changed).len()+" delta="+EncodeJSON(delta).len())
            run.shared.ranks.magazine=2
            SetMoneyForPlayer(player,301)
            if(GetConVarBool("fd_resume_ready_gate")) SetMoneyForPlayer(player,10001)
            UpdateTeamReserve(47)
            player.SetPlayerNetInt("numHarvesterShieldBoost",2)
            PlayerInventory_PushInventoryItemByBurnRef(player,"burnmeter_ap_turret_weapon_infinite")
            WaitFrame()
            entity sentry=CreateNPCFromAISettings("npc_turret_sentry_burn_card_ap_fd",TEAM_MILITIA,player.GetOrigin()+<0,250,0>,player.GetAngles())
            sentry.SetOwner(player)
            sentry.SetBossPlayer(player)
            sentry.e.burnReward="burnmeter_ap_turret_weapon_infinite"
            sentry.e.fd_roundDeployed=0
            DispatchSpawn(sentry)
            sentry.SetHealth(sentry.GetMaxHealth()-20)
            sentry.SetShieldHealthMax(1000)
            sentry.SetShieldHealth(123)
            sentry.kv.killCount=3
            string type=FDRL_Type(player)
            FDRL_HandleCommand(player,["card_reroll",string(run.prepared),"0",type,string(run.reward.opening),string(run.reward.revisions[0]),expect string(run.reward.cards[0])])
            FDRL_HandleCommand(player,["choose",string(run.prepared),"0",type,string(run.reward.opening),string(run.reward.revisions[0]),expect string(run.reward.cards[0])])
            float readyDeadline=Time()+15.0
            while(!GetGlobalNetBool("FD_waitingForReady") && Time()<readyDeadline) wait 0.1
            FDResume_Check(GetGlobalNetBool("FD_waitingForReady"),"Fresh wave did not wait for Ready")
            ServerToClientStringCommand(player,"fd_resume_ready")
            deadline=Time()+15.0
            while(!fdrlCheckpoint.combat && Time()<deadline) wait 0.1
            FDResume_Check(fdrlCheckpoint.combat,"real wave never froze its checkpoint")
            table first=DecodeJSON(EncodeJSON(fdrlCheckpoint.start),true)
            FDResume_Check(FDRL_CheckpointValid(first),"full starting checkpoint validates")
            FDResume_Check(!("body" in first.players[FDRL_PlayerIdentity(player)]) && !("pet" in first.players[FDRL_PlayerIdentity(player)]),"player bodies and Auto-Titans are excluded")
            FDResume_Check(FDRL_StoreSave("run",fdrlCheckpoint.identity,first),"baseline write")
            SetMoneyForPlayer(player,9)
            UpdateTeamReserve(3)
            run.shared.ranks.magazine=5
            player.SetPersistentVar("xp",GetXPForLevel(5))
            player.SetPersistentVar("pilotLoadouts[0].primary","mp_weapon_shotgun")
            player.XPChanged()
            SetConVarBool("fd_resume_fail_write",true)
            waitthread FDRL_VerifiedLeave(player,true)
            FDResume_Check(IsValidPlayer(player) && !fdrlCheckpoint.leaving,"failed write stays in match and releases exit lock")
            table kept=FDRL_StoreLoad("run",true)
            FDResume_Check(kept.ok && kept.generation==1 && FDRL_JSONEqual(kept.payload,first),"failed commit retains the last valid checkpoint")
            SetConVarBool("fd_resume_fail_write",false)
            TitanLoadoutDef petKit=GetBaseTitanByClassNoPersist("ion")
            entity pet=CreateAutoTitanForPlayer_FromTitanLoadout(player,petKit,GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin(),<0,0,0>)
            DispatchSpawn(pet)
            player.Die(svGlobal.worldspawn,svGlobal.worldspawn,{scriptType=DF_SKIP_DAMAGE_PROT|DF_GIB,damageSourceId=eDamageSourceId.round_end})
            FDResume_Check(!IsAlive(player) && IsAlive(pet),"save request is made with a dead Pilot and living Auto-Titan")
            print("[FD-RESUME] PASS combat checkpoint, rollback, failed write and preserved backup")
        }
        else
        {
            table saved=FDRL_StoreLoad("run",true)
            FDResume_Check(saved.ok && !saved.absent,"restarted process sees the saved checkpoint")
            local snapshot=saved.payload.players[FDRL_PlayerIdentity(player)]
            FDResume_Check(FDRL_IsResumedMatch() && IsAlive(player) && !player.IsTitan() && !IsValid(player.GetPetTitan()),"fresh Pilot, no restored Titan or Auto-Titan")
            FDResume_Check("fdResumeInitialMeter" in player.s && player.s.fdResumeInitialMeter==0.0,"zero Titan meter at resume spawn, before native combat gain")
            FDResume_Check(player.GetMainWeapons()[0].GetWeaponClassName()==GetActivePilotLoadout(player).primary,"fresh Pilot uses the selected permanent loadout")
            FDResume_Check(player.GetMainWeapons()[0].GetWeaponPrimaryClipCount()==player.GetMainWeapons()[0].GetWeaponSettingInt(eWeaponVar.ammo_clip_size),"fresh Pilot has normal full primary ammunition")
            FDResume_Check(player.GetPersistentVarAsInt("xp")>=GetXPForLevel(5),"newer permanent XP survives wave rollback")
            FDResume_Check(GetPlayerMoney(player)==snapshot.run.cash && GetTeamReserve()==saved.payload.reserve,"cash and bank restore together")
            FDResume_Check(FD_GetNumRestartsLeft()==saved.payload.retries && GetGlobalNetInt("FD_currentWave")==saved.payload.wave,"wave and retries restore without spending a retry")
            FDResume_Check(run.shared.ranks.magazine==snapshot.run.shared.ranks.magazine && run.claimed==snapshot.run.claimed && FDRL_JSONEqual(run.reward.cards,snapshot.run.reward.cards),"upgrades, offers and reward claims restore together")
            FDResume_Check(FDRL_CapturePurchasedInventory(player).len()==snapshot.inventory.len() && player.GetPlayerNetInt("numHarvesterShieldBoost")==snapshot.shields,"purchased equipment restores")
            FDResume_Check(harvester.GetHealth()==saved.payload.harvester.health && FDTitanTeam_Capture().slots.len()==3,"Harvester and three friendly slots restore")
            array gear=FDRL_CaptureEquipment()
            FDResume_Check(gear.len()==saved.payload.equipment.len(),"deployed sentry returns with the rest of the checkpoint")
            if(gear.len()) FDResume_Check(gear[0].owner==saved.payload.equipment[0].owner && gear[0].body.health==saved.payload.equipment[0].body.health && gear[0].body.shield==saved.payload.equipment[0].body.shield && gear[0].kills==saved.payload.equipment[0].kills,"restored sentry retains ownership, spent health/shields and kill accounting")
            if(GetConVarBool("fd_resume_ready_gate"))
            {
                // Covers both combat and intermission saves in a restarted process.
                if(run.claimed!=run.prepared)
                {
                    FDRL_HandleCommand(player,["reward_open"])
                    FDRL_HandleCommand(player,["choose",string(run.prepared),"0",FDRL_Type(player),string(run.reward.opening),string(run.reward.revisions[0]),expect string(run.reward.cards[0])])
                }
                float readyDeadline=Time()+15.0
                while(!GetGlobalNetBool("FD_waitingForReady") && Time()<readyDeadline) wait 0.1
                int pausedCash=GetPlayerMoney(player)
                int pausedClaim=expect int(run.claimed)
                for(int second=0;second<80;second++)
                {
                    FDResume_Check(GetGlobalNetBool("FD_waitingForReady") && !fdrlCheckpoint.combat && !GetGlobalNetBool("FD_waveActive") && GetGlobalNetTime("FD_nextWaveStartTime")==0.0,"Resume wave started without Ready")
                    wait 1.0
                }
                FDResume_Check(GetPlayerMoney(player)==pausedCash && run.claimed==pausedClaim,"Resume waiting duplicated rewards or cash")
                table paused=FDRL_CaptureCheckpoint()
                FDResume_Check(FDRL_CheckpointValid(paused) && paused.phase=="intermission" && paused.wave==saved.payload.wave && paused.players[FDRL_PlayerIdentity(player)].run.cash==pausedCash,"Paused Resume cannot save the same wave and large balance")
                print("[FD-RESUME] PASS "+stage+" waits 80 seconds for Ready; same wave, cash, rewards and checkpoint")
            }
            if(stage=="read-combat")
            {
                FDResume_Check(run.shared.ranks.magazine==2 && GetPlayerMoney(player)>=301 && GetTeamReserve()==47,"combat changes were rolled back")
                FDRL_WaveEnd(0,false)
                SetMoneyForPlayer(player,401)
                if(GetConVarBool("fd_resume_ready_gate")) SetMoneyForPlayer(player,70101)
                UpdateTeamReserve(67)
                SetGlobalNetInt("FD_restartsRemaining",2)
                FDRL_HandleCommand(player,["reward_open"])
                print("[FD-RESUME] PASS restart/resume, fresh Pilot, zero meter, retained XP and integrated combat state")
            }
            else
            {
                FDResume_Check(saved.payload.phase=="intermission" && saved.payload.wave==1 && run.claimed==(GetConVarBool("fd_resume_ready_gate") ? 1 : 0) && GetPlayerMoney(player)>=(GetConVarBool("fd_resume_ready_gate") ? 70101 : 401) && GetTeamReserve()==67,"intermission choices restore at the next wave")
                FDRL_WaveEnd(WaveSpawnEvents.len()-1,true)
                FDResume_Check(FDRL_VerifyTerminalCheckpoint(),"finished run and permanent progress verify")
                FDResume_Check(!FDRL_StoreLoad("run").payload.unfinished,"finished run cannot resume")
                table abandoned=DecodeJSON(EncodeJSON(saved.payload),true)
                fdrlCheckpoint.identity=fdrlCheckpoint.identity+"_abandon"
                abandoned.identity=fdrlCheckpoint.identity
                abandoned.unfinished=true
                FDResume_Check(FDRL_StoreSave("run",fdrlCheckpoint.identity,abandoned),"unfinished run for actual abandon handler")
                fdrlCheckpoint.terminal=false
                SetConVarBool("fd_resume_abandon",true)
                print("[FD-RESUME] PASS intermission state, once-only reward, retries and finished safeguards")
            }
        }
        SetConVarInt("fd_resume_done",1)
    }
    catch(ex) { print("[FD-RESUME] FAIL "+ex); for(int i=0;i<80;i++) print("[FD-RESUME] failed flush "+i) }
}
#endif
