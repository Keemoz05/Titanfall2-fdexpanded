// Appended to fd_rl_status.nut only in the disposable test profile.
#if CLIENT
void function FDStatus_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_status_verify",void function(array<string> args) { thread FDStatus_Client(args[0].tointeger()) })
}
void function FDStatus_Client(int stage)
{
    try
    {
        // A normal free-reward popup may open during the real 60-second wait.
        // Close menus only in this disposable fixture before inspecting the HUD.
        RunUIScript("FDStatus_CloseMenus")
        if(stage==2 || stage==4)
        {
            DisplayTutorialTip($"rui/hud/gametype_icons/fd/onboard_harvester",$"","#HARVESTER_HEADER","#HARVESTER_DESC")
            wait 0.5
            RunUIScript("FDStatus_CloseMenus")
        }
        float readyAt=Time()+1.0
        while(Time()<readyAt) { RunUIScript("FDStatus_CloseMenus"); wait 0.02 }
        RunUIScript("FDStatus_CloseMenus")
        if(stage==4) FDStatus_Check(GetLocalViewPlayer().IsTitan(),"Titan-view HUD check needs a real Titan")
        if(stage==1)
        {
            foreach(string type in FDRL_TYPES)
            {
                float xp=FDRL_AegisExactXP(GetLocalClientPlayer(),type)
                FDStatus_Check(fabs(xp-floor(xp)-0.375)<0.0001,"Live XP packet lost fraction: "+type)
            }
        }
        FDStatus_EntityVerify(stage)
        GetLocalClientPlayer().ClientCommand("jpeg fd_status_"+GetConVarString("fd_status_label")+"-"+stage)
        wait 0.3
        print("[FD-STATUS-VERIFY] PASS client stage="+stage+" screen="+GetScreenSize()[0]+"x"+GetScreenSize()[1])
        SetConVarInt("fd_status_client_stage",stage)
    }
    catch(ex) { print("[FD-STATUS-VERIFY] FAIL client: "+ex) }
}
#endif
