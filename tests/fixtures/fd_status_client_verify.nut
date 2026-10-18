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
        wait 1.0
        if(stage==1)
        {
            FDStatus_Check(fdrlAegisHUD.ready && fdrlAegisHUD.enabled,"Aegis HUD missing")
            FDStatus_Check(fabs(fdrlAegisHUD.xp-floor(fdrlAegisHUD.xp)-0.375)<0.0001,"HUD packet lost fractional XP")
            FDStatus_Check(Hud_IsVisible(fdrlAegisHUD.title),"Aegis hidden during play")
            FDStatus_Check(Hud_GetUTF8Text(fdrlAegisHUD.progress).find("0.375")!=null,"Fractional progress text missing")
            foreach(var label in [fdrlAegisHUD.title,fdrlAegisHUD.progress,fdrlAegisHUD.detail])
            {
                FDStatus_Check(Hud_GetTextWidth(label)<=Hud_GetWidth(label),"Aegis text clipped")
                FDStatus_Check(Hud_GetAbsX(label)>=0 && Hud_GetAbsY(label)>=0 && Hud_GetAbsY(label)+Hud_GetHeight(label)<=GetScreenSize()[1],"Aegis label outside screen")
            }
            clGlobal.showingScoreboard=true
            wait 0.2
            FDStatus_Check(!Hud_IsVisible(fdrlAegisHUD.title),"Aegis overlaps scoreboard")
            clGlobal.showingScoreboard=false
            wait 0.2
            FDStatus_Check(Hud_IsVisible(fdrlAegisHUD.title),"Aegis did not return after scoreboard")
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
