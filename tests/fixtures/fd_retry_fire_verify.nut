untyped
globalize_all_functions

void function FDRetryFire_Check(var passed,string message)
{
    if(!passed) throw message
}

#if UI
bool fdRetryFireStarted=false
void function FDCommand_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDRetryFire_Start() })
}

void function FDRetryFire_Start()
{
    if(fdRetryFireStarted) return
    fdRetryFireStarted=true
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
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist",GetConVarString("fd_command_retry_playlist"))
        FDSolo_Start()
        print("[FD-COMMAND] PASS UI retry test launch")
    }
    catch(ex) { print("[FD-COMMAND] FAIL UI "+ex); ClientCommand("quit") }
}
#endif

#if CLIENT
void function FDCommand_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_retry_fire_ready",void function(array<string> args)
    {
        GetLocalClientPlayer().ClientCommand("FD_ToggleReady true")
    })
    print("[FD-COMMAND] PASS CLIENT retry scripts compiled")
}
#endif

#if SERVER
void function FDCommand_ServerInit()
{
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddCallback_EntitiesDidLoad(void function() { thread FDRetryFire_Run() })
}

void function FDRetryFire_Weapons()
{
    entity point=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0]
    foreach(string type in ["legion","northstar","tone"])
    {
        TitanLoadoutDef loadout=GetBaseTitanByClassNoPersist(type)
        entity titan=CreateNPCTitan(loadout.setFile,TEAM_MILITIA,point.GetOrigin(),point.GetAngles())
        titan.ai.titanSpawnLoadout=loadout
        DispatchSpawn(titan)
        entity gun=titan.GetMainWeapons()[0]
        bool legion=type=="legion"
        bool tone=type=="tone"
        // Tone: Burst Loader waits burst_fire_delay after each shot.
        int timing=legion?eWeaponVar.zoom_time_in:tone?eWeaponVar.burst_fire_delay:eWeaponVar.charge_time
        array<string> original=gun.GetMods()
        foreach(bool alternate in [false,true])
        {
            array<string> nativeMods=clone original
            string mod=legion?"LongRangeAmmo":tone?"pas_tone_burst":"fd_upgrade_charge"
            if(alternate && !nativeMods.contains(mod)) nativeMods.append(mod)
            gun.SetMods(nativeMods)
            float baseTime=gun.GetWeaponSettingFloat(timing)
            if(tone && alternate) FDRetryFire_Check(fabs(baseTime-0.75)<0.002,"tone Burst Loader pause is not 0.75")
            float baseRate=gun.GetWeaponSettingFloat(eWeaponVar.fire_rate)
            table model=FDRL_NewRun()
            for(int rank=1;rank<=5;rank++)
            {
                model.shared.ranks.fire_rate=rank
                FDRL_ApplyEntityStats(titan,model.shared.ranks,"",model.builds[type])
                float speed=1.0+rank*0.1
                FDRetryFire_Check(fabs(gun.GetWeaponSettingFloat(timing)-baseTime/speed)<0.002 && fabs(gun.GetWeaponSettingFloat(eWeaponVar.fire_rate)-baseRate*speed)<0.002,type+" rank "+rank+" did not scale timing and rate")
            }
            FDRL_ApplyEntityStats(titan,model.shared.ranks,"",model.builds[type])
            FDRetryFire_Check(fabs(gun.GetWeaponSettingFloat(timing)-baseTime/1.5)<0.002,type+" timing compounded on refresh")
            model.shared.ranks.fire_rate=0
            FDRL_ApplyEntityStats(titan,model.shared.ranks,"",model.builds[type])
            FDRetryFire_Check(fabs(gun.GetWeaponSettingFloat(timing)-baseTime)<0.002,type+" rank removal did not restore native timing")
        }
        titan.Destroy()
        print("[FD-COMMAND] PASS "+type+" fire rate and timing at ranks 1 to 5, including native modifiers")
    }
}

void function FDRetryFire_Run()
{
    try
    {
        entity player=null
        float deadline=Time()+110.0
        while(Time()<deadline)
        {
            foreach(entity p in GetPlayerArrayOfTeam(TEAM_MILITIA))
                if(IsAlive(p) && FDRL_Run(p)!=null && GetGlobalNetBool("FD_waitingForReady")) player=p
            if(IsValid(player)) break
            wait 0.1
        }
        FDRetryFire_Check(IsValid(player),"Opening shop timed out")
        FDRetryFire_Check(GetCurrentPlaylistName()==GetConVarString("fd_command_retry_playlist"),"Wrong retry playlist")
        bool insane=FD_GetDifficultyLevel()==eFDDifficultyLevel.INSANE
        int bonus=insane?0:2
        FDRetryFire_Check(FD_GetNumRestartsLeft()==bonus,"Wrong starting unused-retry XP")
        FDRetryFire_Weapons()
        var run=FDRL_Run(player)
        int wave=GetGlobalNetInt("FD_currentWave")
        int cash=GetPlayerMoney(player)
        int reserve=GetTeamReserve()
        for(int attempt=0;attempt<(insane?1:3);attempt++)
        {
            entity harvester=GetGlobalNetEnt("FD_activeHarvester")
            player.SetInvulnerable()
            ServerToClientStringCommand(player,"fd_retry_fire_ready")
            deadline=Time()+30.0
            while(!GetGlobalNetBool("FD_waveActive") && Time()<deadline) wait 0.1
            FDRetryFire_Check(GetGlobalNetBool("FD_waveActive"),"Ready did not start combat")
            wait 0.3
            FDRL_AddWaveMoney(player,100)
            FDRL_TransferWaveMoney(player,"deposit",40)
            SetMoneyForPlayer(player,cash+60)
            UpdateTeamReserve(reserve+40)
            harvester.SetHealth(1)
            deadline=Time()+45.0
            while(Time()<deadline && (GetGlobalNetEnt("FD_activeHarvester")==harvester || !GetGlobalNetBool("FD_waitingForReady"))) wait 0.1
            FDRetryFire_Check(GetGameState()==eGameState.Playing && GetGlobalNetBool("FD_waitingForReady") && GetGlobalNetInt("FD_currentWave")==wave && GetRoundsPlayed()==attempt+1,"Harvester loss did not return to the same wave after attempt "+(attempt+1))
            FDRetryFire_Check(GetPlayerMoney(player)==cash && GetTeamReserve()==reserve && run.claimed==wave,"Retry retained failed earnings or reset the wave reward")
            FDRetryFire_Check(FD_GetNumRestartsLeft()==maxint(0,bonus-attempt-1),"Retry changed the original XP bonus incorrectly")
            print("[FD-COMMAND] PASS native same-wave retry "+(attempt+1)+" on "+GetCurrentPlaylistName())
        }
        table snapshot=DecodeJSON(EncodeJSON(FDRL_CaptureCheckpoint()),true)
        FDRetryFire_Check(snapshot.retries==0 && FDRL_CheckpointValid(snapshot),"Checkpoint was rejected after the old retry count reached zero")
        FDRetryFire_Check(FDRL_StoreSave("run",expect string(snapshot.identity),snapshot),"Checkpoint write failed after repeated retries")
        table saved=FDRL_StoreLoad("run",true)
        FDRetryFire_Check(saved.ok && !saved.absent && saved.payload.retries==0,"Checkpoint read failed after repeated retries")
        print("[FD-COMMAND] PASS SERVER finished")
    }
    catch(ex) { print("[FD-COMMAND] FAIL SERVER "+ex) }
    wait 0.5
    ServerCommand("quit")
}
#endif
