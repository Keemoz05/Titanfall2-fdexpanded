untyped
globalize_all_functions

void function FDTestRun_Check(var ok,string message) { if(!ok) throw message }

#if UI
bool fdTestRunStarted=false
void function FDTestRun_Init()
{
    var main=GetMenu("MainMenu")
    void functionref() normalOpen=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (normalOpen)
    {
        thread normalOpen()
        thread FDTestRun_Frontend()
    })
}

void function FDTestRun_Frontend()
{
    try
    {
        wait 3.0
        if(!fdTestRunStarted)
        {
            fdTestRunStarted=true
            FDRL_CreateProfileChoice(false)
            waitthread FDRL_ProfileSubmitName()
            while(FDRL_ProfileChanging()) WaitFrame()
            FDTestRun_Check(FDRL_ProfilesReady(),"Fresh test profile did not initialize")
            CloseAllDialogs()
            SetConVarString("fd_solo_map","mp_homestead")
            SetConVarString("fd_solo_playlist","fd_easy")
            SetConVarInt("fd_solo_port",FDSolo_LaunchPort())
            string entry=GetConVarString("fd_test_run_entry")
            if(entry=="fd-menu") FDSolo_Open(null)
            ClientCommand("fd_test_run")
            print("[FD-TEST-RUN] command sent from "+entry)
            return
        }
        if(GetConVarInt("fd_test_run_stage")!=1) return
        while(IsFullyConnected()) WaitFrame()
        wait 1.0
        table before=FDRL_StoreLoad("run",true)
        FDTestRun_Check(before.ok && !before.absent && before.payload.unfinished,"Saved test run missing after return")
        if(GetTopNonDialogMenu()!=GetMenu("FDSoloMenu")) FDSolo_Open(null)
        ClientCommand("fd_test_run")
        wait 2.0
        FDTestRun_Check(GetActiveMenu()==GetMenu("Dialog") && !FDSolo_ProfileSelectionBusy(),"Test command bypassed saved-run confirmation")
        CloseAllDialogs()
        table after=FDRL_StoreLoad("run",true)
        FDTestRun_Check(after.ok && FDRL_JSONEqual(before.payload,after.payload),"Cancelling test replacement changed the saved run")
        FDTestRun_Check(!GetConVarBool("fd_solo_test_run"),"Cancelled test start left a launch armed")
        print("[FD-TEST-RUN] PASS UI command and saved-run cancellation")
        // Ordinary Start must replace the pending test choice with a normal wave-1 launch.
        FDSolo_Start()
        wait 2.0
        FDTestRun_Check(GetActiveMenu()==GetMenu("Dialog") && !FDSolo_ProfileSelectionBusy(),"Normal Start bypassed saved-run confirmation")
        SetConVarInt("fd_test_run_stage",2)
        FDSolo_ConfirmReplacement()
    }
    catch(ex) { print("[FD-TEST-RUN] FAIL UI "+ex); ClientCommand("quit") }
}

void function FDTestRun_InMatchCommand() { ClientCommand("fd_test_run") }
void function FDTestRun_Return() { ClientCommand("disconnect") }
void function FDTestRun_Quit() { ClientCommand("quit") }
#endif

#if CLIENT
void function FDTestRun_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_test_run_ui",void function(array<string> args)
    {
        if(args.len()!=1) return
        if(args[0]=="inmatch") RunUIScript("FDTestRun_InMatchCommand")
        if(args[0]=="return") RunUIScript("FDTestRun_Return")
        if(args[0]=="quit") RunUIScript("FDTestRun_Quit")
        if(args[0]=="claim") RunUIScript("FDTestRun_ClaimMenu")
        if(args[0]=="intro") thread FDTestRun_IntroClient()
        if(args[0]=="ready") thread FDTestRun_ReadyClient()
        if(args[0]=="hold-rodeo") GetLocalClientPlayer().ClientCommand("+use")
        if(args[0]=="release-rodeo") GetLocalClientPlayer().ClientCommand("-use")
    })
    print("[FD-TEST-RUN] PASS CLIENT compile")
}
#endif

#if SERVER
float fdTestPlayingAt=-1.0
void function FDTestRun_ServerInit()
{
    if(!GetConVarBool("fd_solo_test_run"))
        ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddCallback_GameStateEnter(eGameState.Playing,void function() { fdTestPlayingAt=Time() })
    AddClientCommandCallback("fd_test_run_ack",bool function(entity p,array<string> args)
    {
        if(args.len()==1) p.s.fdTestAck <- args[0]
        return true
    })
    AddCallback_EntitiesDidLoad(void function() { thread FDTestRun_Server() })
}

void function FDTestRun_Server()
{
    try
    {
        entity player=null
        float deadline=Time()+160.0
        while(Time()<deadline)
        {
            foreach(entity p in GetPlayerArrayOfTeam(TEAM_MILITIA))
                if(IsAlive(p) && FDRL_Run(p)!=null && FDRL_Run(p).prepared>=0 && GetGameState()==eGameState.Playing) player=p
            if(IsValid(player)) break
            wait 0.1
        }
        FDTestRun_Check(IsValid(player),"Opening reward/shop timed out")
        var run=FDRL_Run(player)
        FDTestRun_Check(!FDRL_DEVELOPMENT_ENABLED && !FDRL_FINAL_WAVE_TEST_ENABLED,"Live developer gates changed")
        FDTestRun_Check(FDRL_RunStorageAvailable() && FD_GetNumRestartsLeft()==2,"Saving or Easy's unused-retry XP bonus changed")
        FDTestRun_Check(!GetConVarBool("fd_solo_test_run"),"Launch request was not consumed")
        FDTestRun_Check(run.shared.augments.len()==0 && run.pilotAugments.len()==0 && run.claimed==-1,"Fresh start inherited builds/rewards")
        if(GetConVarInt("fd_test_run_stage")==2)
        {
            FDTestRun_Check(GetGlobalNetInt("FD_currentWave")==0 && run.prepared==0 && GetPlayerMoney(player)<5000,"Normal Start inherited wave 5 or test coins")
            print("[FD-TEST-RUN] PASS normal wave-1 Start after cancelled test command")
            print("[FD-TEST-RUN] PASS finished")
            ServerToClientStringCommand(player,"fd_test_run_ui quit")
            return
        }
        FDTestRun_Check(GetGlobalNetInt("FD_currentWave")==4 && run.prepared==4 && run.completed==4 && run.nextWave==4,"Command did not start at wave 5")
        FDTestRun_Check(ClassicMP_GetIntroLength()==1.0,"Test run did not take the fast intro")
        FDTestRun_Check(fdTestPlayingAt>=0.0 && Time()-fdTestPlayingAt<5.0,"Test run waited before opening wave preparation")
        FDTestRun_Check(GetPlayerMoney(player)==5000 && run.cash==5000 && run.waveEarnings==0 && GetTeamReserve()==0,"Test balance is not exactly 5000")
        player.SetInvulnerable()
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        FDTestRun_Check(player.GetParent()==null && !player.ContextAction_IsActive() && !player.IsWeaponDisabled(),"Server Pilot remained in intro sequence")
        FDTestRun_Check(Distance(player.GetOrigin(),GetGlobalNetEnt("FD_activeHarvester").GetOrigin())<2500.0,"Test Pilot did not land near the Harvester")
        player.s.fdTestAck <- ""
        ServerToClientStringCommand(player,"fd_test_run_ui intro")
        deadline=Time()+12.0
        while(player.s.fdTestAck!="intro" && Time()<deadline) WaitFrame()
        FDTestRun_Check(player.s.fdTestAck=="intro","Client intro/control check did not finish")
        float speed=float(player.kv.airSpeed)
        float accel=float(player.kv.airAcceleration)
        run.pilotAugments.append("soft_landing")
        wait 0.25
        FDTestRun_Check(float(player.kv.airSpeed)==speed*1.5 && float(player.kv.airAcceleration)==accel*2.0,"Air Control did not apply both movement values")
        player.kv.airAcceleration=accel
        wait 0.25
        FDTestRun_Check(float(player.kv.airSpeed)==speed*1.5 && float(player.kv.airAcceleration)==accel*2.0,"Air Control did not recover after a native acceleration reset")
        run.pilotAugments.clear()
        wait 0.25
        FDTestRun_Check(float(player.kv.airSpeed)==speed && float(player.kv.airAcceleration)==accel,"Air Control did not restore native movement")
        print("[FD-TEST-RUN] PASS fast intro and Air Control values")
        ServerToClientStringCommand(player,"fd_test_run_ui claim")
        deadline=Time()+15.0
        while(run.claimed!=4 && Time()<deadline) WaitFrame()
        FDTestRun_Check(run.claimed==4,"Opening reward claim failed")
        deadline=Time()+10.0
        while(!GetGlobalNetBool("FD_waitingForReady") && Time()<deadline) wait 0.1
        FDTestRun_Check(GetGlobalNetBool("FD_waitingForReady") && GetGlobalNetInt("FD_waveState")==WAVE_STATE_BREAK,"Ready gate missing after opening reward")
        FDRL_Command(player,["upgrade","shared","magazine",FDRL_Type(player)])
        FDTestRun_Check(GetPlayerMoney(player)==4800 && run.shared.ranks.magazine==1,"Normal-price purchase failed")
        ServerToClientStringCommand(player,"fd_test_run_ui inmatch")
        wait 1.0
        FDTestRun_Check(GetPlayerMoney(player)==4800 && GetGlobalNetInt("FD_currentWave")==4 && !GetConVarBool("fd_solo_test_run"),"In-match command reset/rearmed the run")
        print("[FD-TEST-RUN] PASS wave 5, exact 5000 coins, opening reward/Ready, normal-price purchase and in-match guard")
        table snapshot=DecodeJSON(EncodeJSON(FDRL_CaptureCheckpoint()),true)
        FDTestRun_Check(FDRL_CheckpointValid(snapshot) && snapshot.wave==4,"Wave-5 checkpoint invalid")
        FDTestRun_Check(FDRL_StoreSave("run",expect string(snapshot.identity),snapshot),"Test checkpoint write failed")
        table saved=FDRL_StoreLoad("run",true)
        FDTestRun_Check(saved.ok && FDRL_JSONEqual(saved.payload,snapshot),"Saved test checkpoint differs")
        waitthread FDTestRun_FriendlyRodeo(player)
        ServerToClientStringCommand(player,"fd_test_run_ui ready")
        deadline=Time()+35.0
        while(GetGlobalNetInt("FD_waveState")!=WAVE_STATE_IN_PROGRESS && Time()<deadline) wait 0.1
        FDTestRun_Check(GetGlobalNetInt("FD_waveState")==WAVE_STATE_IN_PROGRESS && GetGlobalNetBool("FD_waveActive"),"Native Ready did not start wave combat")
        deadline=Time()+10.0
        while(GetGlobalNetInt("FD_AICount_Current")==0 && Time()<deadline) wait 0.1
        FDTestRun_Check(GetGlobalNetInt("FD_AICount_Current")>0,"Started wave did not spawn enemies")
        print("[FD-TEST-RUN] PASS actual Ready transition and wave enemy spawns")
        SetConVarBool("fd_rl_resume",true)
        FDRL_BeforeMatch()
        FDTestRun_Check(FDRL_IsResumedMatch() && GetPlayerMoney(player)==4800 && FDRL_Run(player).shared.ranks.magazine==1,"Resume reset test money/purchases")
        print("[FD-TEST-RUN] PASS wave 5, 5000 coins, opening shop, purchases, in-match guard and saved Resume without reseeding")
        SetConVarInt("fd_test_run_stage",1)
        ServerToClientStringCommand(player,"fd_test_run_ui return")
    }
    catch(ex) { print("[FD-TEST-RUN] FAIL SERVER "+ex); ServerCommand("quit") }
}

void function FDTestRun_FriendlyRodeo(entity player)
{
    foreach(string voice in ["ion","Scorch","Northstar","Ronin","Tone","Legion","Vanguard"])
        FDTestRun_Check(DoesAliasExist("diag_gs_titan"+voice+"_allyRodeoAttach"),"Missing friendly rodeo sound for "+voice)
    print("[FD-TEST-RUN] PASS seven stock chassis friendly-rodeo aliases")
    vector ground=player.GetOrigin()
    vector spawn=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    entity titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset("ion"),spawn,<0,0,0>,"Welcome test",false)
    titan.EnableNPCFlag(NPC_IGNORE_ALL)
    titan.SetInvulnerable()
    EnableTitanRodeo(titan)
    wait 1.0
    string alias="diag_gs_titan"+FDRL_TitanAI_Voice(titan)+"_allyRodeoAttach"
    FDTestRun_Check(DoesAliasExist(alias),"Stock friendly rodeo sound alias is missing")
    ServerToClientStringCommand(player,"fd_test_run_ui hold-rodeo")
    wait 0.3
    int attach=titan.LookupAttachment("hijack")
    FDTestRun_Check(attach>0,"Friendly Titan lacks its native rodeo attachment")
    player.SnapEyeAngles(<85,0,0>)
    player.SetOrigin(titan.GetAttachmentOrigin(attach)+<0,0,180>)
    player.SetVelocity(<0,0,-200>)
    float deadline=Time()+12.0
    while(!Rodeo_IsAttached(player) && Time()<deadline) WaitFrame()
    FDTestRun_Check(Rodeo_IsAttached(player),"Native friendly rodeo did not attach")
    ServerToClientStringCommand(player,"fd_test_run_ui release-rodeo")
    deadline=Time()+7.0
    while(!("fdTestWelcome" in player.s) && Time()<deadline) WaitFrame()
    FDTestRun_Check("fdTestWelcome" in player.s && player.s.fdTestWelcome==alias,"Friendly mount did not emit its welcome to the rider")
    print("[FD-TEST-RUN] PASS native friendly rodeo emits "+alias)
    player.Signal("RodeoOver")
    deadline=Time()+5.0
    while((Rodeo_IsAttached(player) || player.GetParent()!=null) && Time()<deadline) WaitFrame()
    FDTestRun_Check(!Rodeo_IsAttached(player) && player.GetParent()==null,"Friendly rodeo did not release")
    titan.Destroy()
    player.SetOrigin(ground)
    player.SetVelocity(<0,0,0>)
}
#endif
