// Appended to the isolated reward menu script to use its normal claim handler.
global function FDTestRun_ClaimMenu
void function FDTestRun_ClaimMenu()
{
    thread FDTestRun_ClaimMenuThread()
}
void function FDTestRun_ClaimMenuThread()
{
    try
    {
        // This fresh profile gets Titanframework's first-install notice in-match.
        // Dismiss that notice, then wait for the normal server/UI reward updates.
        if(GetActiveMenu()!=null && IsDialog(GetActiveMenu())) CloseAllDialogs()
        float deadline=Time()+12.0
        while(Time()<deadline && (GetActiveMenu()!=file.reward || !file.state.len() || !file.state.rewardActive)) WaitFrame()
        if(GetActiveMenu()!=file.reward || !file.state.len() || !file.state.rewardActive)
        {
            string active=GetActiveMenu()==null?"none":Hud_GetHudName(GetActiveMenu())
            string top=GetTopNonDialogMenu()==null?"none":Hud_GetHudName(GetTopNonDialogMenu())
            throw "Natural reward menu did not open; active="+active+" top="+top+" stateFields="+file.state.len()
        }
        FDRL_RewardActivate(Hud_GetChild(file.reward,"Select0"))
        ClientCommand("cmd fd_test_run_ack claimed")
        print("[FD-TEST-RUN] PASS natural reward menu and native claim handler")
    }
    catch(ex) { print("[FD-TEST-RUN] FAIL UI "+ex); wait 0.25; ClientCommand("quit") }
}
