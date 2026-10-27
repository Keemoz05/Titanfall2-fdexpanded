untyped
globalize_all_functions

#if SERVER
void function FDNormal_Server(entity player)
{
    try
    {
        var run=FDRL_Run(player)
        FDNext_Check(!FDRL_DEVELOPMENT_ENABLED && !FDRL_FINAL_WAVE_TEST_ENABLED,"Final-wave starts must be disabled, including stale console settings")
        FDNext_Check(GetConVarBool("fd_rl_test_final_wave"),"Normal-start fixture must exercise a stale enabled setting")
        FDNext_Check(!FDRL_TestFinalWaveStart() && !FDRL_IsResumedMatch(),"Development start or automatic Resume is active")
        FDNext_Check(GetGlobalNetInt("FD_currentWave")==0 && run.prepared==0 && run.nextWave==0 && run.completed==0,"New run did not start at wave 1")
        FDNext_Check(GetPlayerMoney(player)<5000 && run.shared.augments.len()==0 && run.shared.evolutions.len()==0,"Fresh run contains test coins or grants")
        foreach(string stat in FDRL_STATS) FDNext_Check(run.shared.ranks[stat]==0,"Fresh run has purchased ranks")
        FDRL_EvolutionCommand(player,["all"])
        FDNext_Check(run.shared.evolutions.len()==0,"Disabled development command granted effects")
        FDNext_Check(FDRL_RunStorageAvailable(),"Saving was disabled")
        print("[FD-NEXT] PASS wave 1 with final-wave testing off, fresh cash/build, effect grant disabled, saving enabled")
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        SetMoneyForPlayer(player,5000)
        FDRL_PushUI(player,"update")
        SetConVarInt("fd_next_shop",1)
        float deadline=Time()+35.0
        while(GetConVarInt("fd_next_shop")!=2 && Time()<deadline) wait 0.1
        FDNext_Check(GetConVarInt("fd_next_shop")==2,"Upgrade UI checks did not finish")
        print("[FD-NEXT] PASS finished normal-start")
    }
    catch(ex) { print("[FD-NEXT] FAIL normal-start "+ex) }
    for(int i=0;i<80;i++) print("[FD-NEXT] flush "+i)
    wait 0.5
    ServerCommand("quit")
}
#endif

#if UI
void function FDNormal_UI()
{
    try
    {
        float deadline=Time()+180.0
        while(GetConVarInt("fd_next_shop")!=1 && Time()<deadline) wait 0.1
        FDNext_Check(GetConVarInt("fd_next_shop")==1,"Normal-start server checks did not finish")
        CloseAllDialogs()
        FDRL_OpenShopSection(1)
        wait 1.0
        var menu=GetMenu("FDRLShopMenu")
        FDNext_Check(GetTopNonDialogMenu()==menu,"Upgrades did not open")
        for(int i=0;i<7;i++)
        {
            var button=Hud_GetChild(menu,"Item"+i)
            var border=Hud_GetChild(menu,"UpgradePlusBorder"+i)
            var fill=Hud_GetChild(menu,"UpgradePlusFill"+i)
            FDNext_Check(Hud_IsVisible(border) && Hud_IsVisible(fill) && Hud_IsEnabled(button),"Affordable plus background or button missing")
            FDNext_Check(Hud_GetX(border)==Hud_GetX(button) && Hud_GetY(border)==Hud_GetY(button) && Hud_GetWidth(border)==Hud_GetWidth(button) && Hud_GetHeight(border)==Hud_GetHeight(button),"Plus background differs from click bounds")
        }
        ClientCommand("jpeg fd_next_"+GetConVarString("fd_next_label")+"-upgrades")
        wait 0.4
        FDRL_SetShopSection(2)
        FDNext_Check(!Hud_IsVisible(Hud_GetChild(menu,"UpgradePlusFill0")),"Plus background leaked into Augments")
        FDRL_SetShopSection(1)
        wait 0.2
        FDNext_Check(Hud_IsVisible(Hud_GetChild(menu,"UpgradePlusFill0")),"Plus background missing after returning")
        print("[FD-NEXT] PASS native plus backgrounds match all seven hit areas; section hide/return")
        SetConVarInt("fd_next_shop",2)
    }
    catch(ex) { print("[FD-NEXT] FAIL normal-start UI "+ex); ClientCommand("quit") }
}
#endif
