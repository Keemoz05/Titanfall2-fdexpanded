untyped
globalize_all_functions
const array<string> FDRL_REPORT_TYPES = [ "ion", "scorch", "northstar", "ronin", "tone", "legion", "vanguard", "archon", "brute4" ]

bool function FDRL_RunReportValid(var report)
{
    try
    {
        if(typeof report!="table" || report.schema!=1 || typeof report.identity!="string" || report.identity.len()<1 || report.identity.len()>80 ||
            !FDSolo_ValidPair(expect string(report.map),expect string(report.playlist)) || typeof report.finished!="bool" || typeof report.won!="bool" || typeof report.partial!="bool" ||
            typeof report.completed!="int" || report.completed<0 || report.completed>20 || typeof report.total!="int" || report.total<1 || report.total>20 ||
            typeof report.credits!="int" || report.credits<0 || typeof report.rows!="table" || report.rows.len()!=9) return false
        foreach(string type in FDRL_REPORT_TYPES)
        {
            if(!(type in report.rows)) return false
            local row=report.rows[type]
            foreach(string field in ["titanStart","titanGain"]) if(typeof row[field]!="int" || row[field]<0 || row[field]>100000000) return false
            foreach(string field in ["aegisStart","aegisGain"]) if(!["int","float"].contains(typeof row[field]) || row[field]<0 || row[field]>10000000.0) return false
        }
        return true
    }
    catch(ex) { return false }
}

#if SERVER
bool function FDRL_ReportOwnsEnd()
{
    return GAMETYPE=="fd" && GetConVarBool("fd_solo_active") && GetConVarBool("fd_rl_local_progression")
}

void function FDRL_ReportBegin(entity player,string identity,bool resumed)
{
    table previous=FDRL_ProfileRunReport(player)
    if(resumed && FDRL_RunReportValid(previous) && previous.identity==identity && !previous.finished) return
    table rows
    foreach(string type in FDRL_REPORT_TYPES)
        rows[type] <- {titanStart=FDRL_ReportCurrentTitanXP(player,type),titanGain=0,aegisStart=FDRL_ServerAegisExactXP(player,type),aegisGain=0.0}
    FDRL_SetProfileRunReport(player,{schema=1,identity=identity,map=GetMapName(),playlist=GetCurrentPlaylistName(),finished=false,won=false,
        partial=resumed,completed=0,total=WaveSpawnEvents.len(),credits=0,rows=rows})
}

void function FDRL_ReportEarn(entity player,string type,int titan,float aegis,int credits=0)
{
    table report=FDRL_ProfileRunReport(player)
    if(!report.len() || report.finished) return
    if(type in report.rows)
    {
        report.rows[type].titanGain+=maxint(0,titan)
        report.rows[type].aegisGain+=max(0.0,aegis)
    }
    report.credits+=maxint(0,credits)
}

string function FDRL_ProgressionTitan(entity player)
{
    if(GAMETYPE!="fd" || !GetConVarBool("fd_rl_local_progression")) return GetActiveTitanLoadout(player).titanClass
    entity body=player.IsTitan() ? player : player.GetPetTitan()
    if(IsValid(body) && IsAlive(body) && body.IsTitan())
    {
        string type=FDRL_TitanType(body)
        return type=="archon" ? "#DEFAULT_TITAN_1" : type=="brute4" ? "#DEFAULT_TITAN_6" : type
    }
    return GetActiveTitanLoadout(player).titanClass
}

void function FDRL_ReportFinish(bool won)
{
    if(!FDRL_ReportOwnsEnd()) return
    SetUIVar(level,"showGameSummary",false)
    foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA))
    {
        table report=FDRL_ProfileRunReport(player)
        if(!report.len() || report.finished) continue
        report.won=won
        report.completed=won ? WaveSpawnEvents.len() : GetGlobalNetInt("FD_currentWave")
        report.total=WaveSpawnEvents.len()
        foreach(string type in FDRL_REPORT_TYPES)
        {
            local row=report.rows[type]
            row.levelStart <- TitanGetLevelForXP(type,expect int(row.titanStart))
            row.levelEnd <- TitanGetLevelForXP(type,expect int(row.titanStart)+expect int(row.titanGain))
            row.rankStart <- FD_TitanGetLevelForXP("ion",int(floor(FDRL_AegisNumber(row.aegisStart)+0.00001)))
            row.rankEnd <- FD_TitanGetLevelForXP("ion",int(floor(FDRL_AegisNumber(row.aegisStart)+FDRL_AegisNumber(row.aegisGain)+0.00001)))
        }
        report.finished=true
        print("[FDRL-REPORT] Finished "+report.identity+" victory="+won+" waves="+report.completed+"/"+report.total)
    }
}

void function FDRL_ReportShow(entity player)
{
    table report=FDRL_ProfileRunReport(player)
    if(!FDRL_RunReportValid(report) || !report.finished) throw "Completed run report is unavailable"
    player.s.fdrlReportShown <- expect string(report.identity)
    string encoded=FDRL_HexEncode(EncodeJSON(report))
    int total=int(ceil(encoded.len()/400.0))
    for(int i=0;i<total;i++)
    {
        if(!IsValidPlayer(player)) return
        ServerToClientStringCommand(player,"fd_rl_report "+i+" "+total+" "+encoded.slice(i*400,minint(encoded.len(),(i+1)*400)))
        wait 0.05
    }
    print("[FDRL-REPORT] Shown; waiting for Continue")
}

bool function FDRL_ReportContinue(entity player,array<string> args)
{
    if(!FDRL_ReportOwnsEnd() || !NSIsPlayerLocalPlayer(player) || args.len()!=1 || !("fdrlReportShown" in player.s) || args[0]!=player.s.fdrlReportShown) return true
    thread FDRL_ReportContinueVerified(player)
    return true
}

void function FDRL_ReportContinueVerified(entity player)
{
    if("fdrlReportLeaving" in player.s && player.s.fdrlReportLeaving) return
    player.s.fdrlReportLeaving <- true
    if(!FDRL_CanFinishExit())
    {
        player.s.fdrlReportLeaving=false
        ServerToClientStringCommand(player,"fd_rl_report_failed")
        return
    }
    FDRL_Cleanup()
    FDSolo_EndLocalMatch()
}
#endif

#if CLIENT
void function FDRL_ReportClientInit()
{
    if(GAMETYPE!="fd") return
    AddServerToClientStringCommandCallback("fd_rl_report",FDRL_ReportPacket)
    AddServerToClientStringCommandCallback("fd_rl_report_failed",void function(array<string> args) { RunUIScript("FDRL_ReportRetry") })
}
void function FDRL_ReportPacket(array<string> args)
{
    if(args.len()!=3) return
    if(args[0]=="0") FDRL_TabHide()
    if(args[0]=="0") print("[FDRL-REPORT] Client transfer begins; chunks="+args[1])
    try { RunUIScript("FDRL_ReportReceive",args[0].tointeger(),args[1].tointeger(),args[2]) }
    catch(ex) { print("[FDRL-REPORT] Invalid packet: "+ex) }
}
#endif

#if UI
table fdrlReportChunks
int fdrlReportTotal=0
table fdrlReportView
int fdrlReportTitanIndex=0
bool fdrlReportContinuing=false

void function FDRL_ReportUIInit()
{
    AddUICallback_OnLevelInit(void function() { fdrlReportView.clear(); fdrlReportContinuing=false })
}
bool function FDRL_ReportActive() { return fdrlReportView.len()>0 }
void function FDRL_ReportClear() { fdrlReportView.clear(); fdrlReportContinuing=false }
bool function FDRL_ReportPending() { return fdrlReportContinuing }
table function FDRL_ReportView() { return fdrlReportView }
string function FDRL_ReportTitan() { return FDRL_REPORT_TYPES[fdrlReportTitanIndex] }
void function FDRL_ReportNextTitan() { fdrlReportTitanIndex=(fdrlReportTitanIndex+1)%FDRL_REPORT_TYPES.len() }
void function FDRL_ReportReceive(int index,int total,string chunk)
{
    if(index==0) print("[FDRL-REPORT] UI transfer begins; chunks="+total)
    if(total<1 || total>64 || index<0 || index>=total || chunk.len()>400) return
    if(index==0) { fdrlReportChunks.clear(); fdrlReportTotal=total }
    if(total!=fdrlReportTotal) return
    fdrlReportChunks[index] <- chunk
    if(fdrlReportChunks.len()!=total) return
    string encoded=""
    for(int i=0;i<total;i++) encoded+=expect string(fdrlReportChunks[i])
    fdrlReportChunks.clear()
    table report=DecodeJSON(FDRL_HexDecode(encoded),true)
    if(!FDRL_RunReportValid(report) || !report.finished) { print("[FDRL-REPORT] Invalid completed report payload"); return }
    print("[FDRL-REPORT] UI report validated")
    fdrlReportView=report
    uiGlobal.EOGOpenInLobby=false
    CloseAllDialogs()
    fdrlReportTitanIndex=0
    fdrlReportContinuing=false
    // RunUIScript packets arrive with a null environment. Native menu opening
    // registers input through that environment, so enter it with the UI table.
    var openNative=AdvanceMenu.bindenv(getroottable())
    openNative(GetMenu("PostGameMenu"))
}
void function FDRL_ReportContinueUI(var button)
{
    if(!FDRL_ReportActive() || fdrlReportContinuing) return
    if(FDSolo_IsGuest())
    {
        // Only the host ends the match; everyone returns to the menu together.
        DialogData data
        data.header="Waiting for the host"
        data.message="The host's Continue ends the match. You then return to the menu."
        AddDialogButton(data,"#OK")
        OpenDialog(data)
        return
    }
    fdrlReportContinuing=true
    ClientCommand("cmd fd_rl_report_continue "+fdrlReportView.identity)
}
void function FDRL_ReportRetry()
{
    var retryUI=FDRL_ReportRetryUI.bindenv(getroottable())
    retryUI()
}
void function FDRL_ReportRetryUI()
{
    if(!FDRL_ReportActive()) return
    fdrlReportContinuing=false
    print("[FDRL-REPORT] Saving did not finish; Continue can be retried")
    DialogData data
    data.header="Saving did not finish"
    data.message="Your progress is kept. Press Continue to try again."
    AddDialogButton(data,"#OK")
    OpenDialog(data)
}
#endif
