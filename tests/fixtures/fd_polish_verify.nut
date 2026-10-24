void function FDPolish_Check(var ok,string message) { if(!ok) throw message }
#if UI
bool fdPolishStarted=false
void function FDPolish_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDPolish_Start() })
    var titanMenu=GetMenu("TeamTitanSelectMenu")
    void functionref() titanOpen=uiGlobal.menuData[titanMenu].openFunc
    AddMenuEventHandler(titanMenu,eUIEvent.MENU_OPEN,void function() : (titanOpen)
    {
        titanOpen()
        if(GetConVarBool("fd_polish_seed")) thread FDPolish_EarlyValues()
    })
}
void function FDPolish_Start()
{
    if(fdPolishStarted) return
    fdPolishStarted=true
    try
    {
        wait 2.0
        table rows
        foreach(string type in ["ion","scorch","northstar","ronin","tone","legion","vanguard","archon","brute4"])
            rows[type] <- {titanStart=0,titanGain=3,aegisStart=0.0,aegisGain=15.0,levelStart=1,levelEnd=1,rankStart=1,rankEnd=2}
        table sample={schema=1,identity="ui_smoke",map="mp_homestead",playlist="fd_normal",finished=true,won=true,partial=false,completed=5,total=5,credits=3,rows=rows}
        FDPolish_Check(FDRL_RunReportValid(sample),"Valid UI report fixture was rejected")
        string encoded=FDRL_HexEncode(EncodeJSON(sample))
        int chunks=int(ceil(encoded.len()/400.0))
        for(int i=0;i<chunks;i++) FDRL_ReportReceive(i,chunks,encoded.slice(i*400,minint(encoded.len(),(i+1)*400)))
        wait 0.4
        FDPolish_Check(GetTopNonDialogMenu()==GetMenu("PostGameMenu"),"Native footer smoke test did not open")
        CloseActiveMenu()
        FDRL_ReportClear()
        print("[FD-POLISH] PASS native post-match menu opening and footer registration")
        if(GetConVarBool("fd_polish_ui_only"))
        {
            print("[FD-POLISH] PASS finished; UI assembly only, no connected rank rendering or saves checked")
            wait 0.5
            ClientCommand("quit")
            return
        }
        // Native FD rank tables are loaded by the connected map. Exercise real
        // packet assembly and rendering below, after the server finishes a run.
        print("[FD-POLISH] PASS UI report schema; native rendering checked in match")
        FDSolo_Open(null)
        SetConVarInt("fd_solo_port",GetConVarInt("fd_polish_port"))
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist","fd_normal")
        FDSolo_Start()
        float deadline=Time()+220.0
        while(GetTopNonDialogMenu()!=GetMenu("PostGameMenu") && Time()<deadline) wait 0.1
        FDPolish_Check(GetTopNonDialogMenu()==GetMenu("PostGameMenu"),"Native final report did not open")
        print("[FD-POLISH] VIEWPORT "+Hud_GetWidth(GetMenu("PostGameMenu"))+"x"+Hud_GetHeight(GetMenu("PostGameMenu")))
        FDPolish_Check(uiGlobal.loadedLevel=="mp_homestead" && !uiGlobal.EOGOpenInLobby,"Wrong map or pending native lobby report")
        FDPolish_Check(FDRL_NativePartialReport()==GetConVarBool("fd_polish_partial"),"Native older-save limitation footer is incorrect")
        wait 2.0 // Allow the native panel's layout and entrance animation to render.
        ClientCommand("jpeg fd_polish_"+GetConVarString("fd_polish_label")+"-report")
        // Wait beyond native rotation time with no input. The report must stay.
        wait 12.0
        FDPolish_Check(GetTopNonDialogMenu()==GetMenu("PostGameMenu") && uiGlobal.loadedLevel=="mp_homestead","Report timed out or native map rotation escaped")
        string displayed=EncodeJSON(FDRL_ReportView())
        foreach(string type in ["ion","scorch","northstar","ronin","tone","legion","vanguard","archon","brute4"])
        {
            FDPolish_Check(FDRL_ReportTitan()==type,"Native next-Titan order changed")
            FDRL_NativeRunNext(null)
            wait 0.3
        }
        FDPolish_Check(FDRL_ReportTitan()=="ion" && displayed==EncodeJSON(FDRL_ReportView()),"Browsing native Titan results changed the ledger")
        print("[FD-POLISH] PASS report stayed open past native transition timer")
        if(GetConVarBool("fd_polish_defeat"))
        {
            SetConVarInt("fd_polish_fail",1)
            FDRL_ReportContinueUI(null)
            wait 3.0
            FDPolish_Check(GetTopNonDialogMenu()==GetMenu("PostGameMenu") && !FDRL_ReportPending(),"Failed save did not keep the native report with a retryable Continue")
            CloseAllDialogs()
            SetConVarInt("fd_polish_fail",0)
            print("[FD-POLISH] PASS failed terminal verification held report and allowed retry")
        }
        SetConVarInt("fd_polish_stage",3)
        FDRL_ReportContinueUI(null)
        deadline=Time()+60.0
        while((IsFullyConnected() || GetTopNonDialogMenu()!=GetMenu("FDSoloMenu")) && Time()<deadline) wait 0.1
        FDPolish_Check(!IsFullyConnected() && GetTopNonDialogMenu()==GetMenu("FDSoloMenu"),"Continue did not return directly to Solo setup")
        table saved=FDRL_StoreLoad("profile")
        FDPolish_Check(saved.ok && !saved.absent && saved.payload.runReport.finished,"Finished report was not saved")
        float expectedAegis=GetConVarBool("fd_polish_defeat") ? 6.0 : 15.0
        FDPolish_Check(saved.payload.runReport.won==!GetConVarBool("fd_polish_defeat") && saved.payload.runReport.rows.ion.titanGain==3 && fabs(FDRL_AegisNumber(saved.payload.runReport.rows.ion.aegisGain)-expectedAegis)<0.0001,"Saved whole-run XP differs from displayed results")
        FDPolish_Check(!FDSolo_ResumeAvailable(),"Completed run remains resumable")
        print("[FD-POLISH] PASS finished; Continue returned directly, whole-run XP verified on disk, finished run blocked")
    }
    catch(ex) { print("[FD-POLISH] FAIL UI "+ex) }
    for(int i=0;i<30;i++) print("[FD-POLISH] flush "+i)
    wait 0.5
    ClientCommand("quit")
}
void function FDPolish_EarlyValues()
{
    float deadline=Time()+45.0
    while(Time()<deadline)
    {
        entity player=GetUIPlayer()
        if(IsFullyConnected() && IsValid(player) && player.GetPersistentVarAsInt("fdTitanXP[ion]")<FDRL_AegisExactXP(player,"ion"))
        {
            FDPolish_Check(FDRL_AegisExactXP(player,"ion")>0 && FDRL_ProfileInt(player,"credits")==FDRL_ProfileViewInt("credits") && FDRL_ProfilePlayerLevel(player)==GetLevelForXP(FDRL_ProfileViewInt("xp")),"Saved progression view changed to transient native defaults")
            SetConVarInt("fd_polish_early",1)
            print("[FD-POLISH] PASS validated saved Aegis/credits/level shown before server profile replication")
            return
        }
        wait 0.05
    }
    print("[FD-POLISH] FAIL saved progression view was not observed before native replication")
}
#endif
#if SERVER
void function FDPolish_ServerInit()
{
    FDSolo_ServerInit()
    if(GAMETYPE!="fd") return
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddCallback_EntitiesDidLoad(void function() { thread FDPolish_Run() })
}
void function FDPolish_Run()
{
    try
    {
        entity player=null
        float deadline=Time()+160.0
        while(Time()<deadline)
        {
            foreach(entity p in GetPlayerArrayOfTeam(TEAM_MILITIA))
                if(IsAlive(p) && !p.ContextAction_IsActive() && p.GetParent()==null && FDRL_ServerProfileReady(p) && FDRL_Run(p)!=null && FDRL_Run(p).prepared>=0 && GetGameState()==eGameState.Playing) player=p
            if(IsValid(player)) break
            wait 0.1
        }
        FDPolish_Check(IsValid(player),"Connected player/profile timed out")
        if(GetConVarBool("fd_polish_seed")) FDPolish_Check(GetConVarInt("fd_polish_early")==1,"Early saved display verification did not complete")
        player.SetInvulnerable()
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        string identity="polish_"+GetConVarString("fd_polish_label")
        FDRL_ReportBegin(player,identity,false)
        TitanLoadoutDef kit=GetBaseTitanByClassNoPersist("ion")
        vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,origin,<0,0,0>)
        DispatchSpawn(npc)
        PilotBecomesTitan(player,npc)
        wait 3.0
        while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
        SetPersistentSpawnLoadoutIndex(player,"titan",4)
        SetActiveTitanLoadoutIndex(player,4)
        SetActiveTitanLoadout(player)
        FDPolish_Check(FDRL_ProgressionTitan(player)=="ion" && GetActiveTitanLoadout(player).titanClass=="tone","Queued Tone changed occupied Ion attribution; actual="+FDRL_ProgressionTitan(player)+" queued="+GetActiveTitanLoadout(player).titanClass)
        int ionBefore=TitanGetXP(player,"ion")
        int toneBefore=TitanGetXP(player,"tone")
        AddTitanXP(player,3)
        FDPolish_Check(TitanGetXP(player,"ion")==ionBefore+3 && TitanGetXP(player,"tone")==toneBefore,"Actual Titan did not receive normal XP")
        FDRL_ReportBegin(player,identity,true)
        FDPolish_Check(FDRL_ProfileRunReport(player).rows.ion.titanGain==3,"Resume initialization reset entire-run XP")
        FDRL_AegisBegin()
        SetGlobalNetInt("FD_AICount_Total",100)
        SetGlobalNetInt("FD_AICount_Current",50)
        FDRL_RestoreAegisState(player,{interval={ion=100.0},damage={ion=100.0},awarded=0,attempt=0,summary=false})
        FDRL_AegisMilestone()
        bool defeat=GetConVarBool("fd_polish_defeat")
        FDRL_AddAegisXP(player,"ion",defeat ? 4.0 : 8.0)
        table report=FDRL_ProfileRunReport(player)
        if(GetConVarBool("fd_polish_partial")) report.partial=true
        FDRL_RestoreAegisState(player,{interval={ion=100.0},damage={ion=100.0},awarded=defeat ? 5 : 9,attempt=1,summary=false})
        if(defeat) FDRL_AegisFail()
        FDRL_AegisSummary(player,defeat ? 6 : 14)
        FDRL_AegisWaveComplete()
        float expectedAegis=defeat ? 6.0 : 15.0
        FDPolish_Check(fabs(FDRL_AegisNumber(report.rows.ion.aegisGain)-expectedAegis)<0.0001,"Extra final-wave Aegis or defeat balance was removed or misreported")
        FDRL_AegisSummary(player,defeat ? 6 : 14)
        FDRL_AegisWaveComplete()
        FDPolish_Check(fabs(FDRL_AegisNumber(report.rows.ion.aegisGain)-expectedAegis)<0.0001,"Repeated completion paid again")
        FDPolish_Check(FDRL_RunReportValid(report),"Report schema rejected current XP")
        SetGlobalNetInt("FD_currentWave",defeat ? 2 : 4)
        FDRL_ReportFinish(!defeat)
        FDRL_FinishCheckpoint()
        FDPolish_Check(FDRL_ProfileFlushCurrent(player),"Report/permanent profile write failed")
        FDPolish_Check(FDRL_ReportOwnsEnd(),"Solo flow did not own final transition")
        print("[FD-POLISH] PASS occupied Titan XP, whole-run Resume ledger, retained extra Aegis and verified terminal save")
        SetConVarInt("fd_polish_stage",2)
        SetGameState(eGameState.Postmatch)
    }
    catch(ex)
    {
        print("[FD-POLISH] FAIL server "+ex)
        for(int i=0;i<30;i++) print("[FD-POLISH] flush "+i)
        wait 0.5
        ServerCommand("quit")
    }
}
#endif
