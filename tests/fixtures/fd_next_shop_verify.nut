// Appended to the copied shop script: callback coverage, not physical input.
void function FDNext_MoneyUI(int expected)
{
    FDNext_Check(GetPlayerMoney(null)==expected,"Native shop money transport differs at "+expected)
    print("[FD-NEXT] PASS native shop money="+expected)
}

void function FDNext_ReadyCapture()
{
    if(GetTopNonDialogMenu()==GetMenu("FDRLRewardMenu")) FDRL_RewardBack()
    CloseAllInGameMenus()
    int index=GetConVarInt("fd_next_capture")
    SetConVarInt("fd_next_capture",index+1)
    ClientCommand("jpeg fd_next_"+GetConVarString("fd_next_label")+"-ready-"+index)
}

void function FDNext_ShopUI()
{
    while(GetConVarInt("fd_next_shop")!=1) wait 0.1
    FDRL_OpenShopSection(1)
    float deadline=Time()+15.0
    while(Time()<deadline && (!file.state.len() || file.state.cash!=999 || GetTopNonDialogMenu()!=file.shop)) wait 0.1
    FDNext_Check(GetTopNonDialogMenu()==file.shop && !Hud_IsEnabled(Hud_GetChild(file.shop,"Item6")),"Unaffordable native squad row is enabled or shop missing")
    SetConVarInt("fd_next_shop",2)
    while(GetConVarInt("fd_next_shop")!=3) wait 0.1
    deadline=Time()+15.0
    while(Time()<deadline && file.state.cash!=2500) wait 0.1
    FDNext_Check(Hud_IsEnabled(Hud_GetChild(file.shop,"Item6")),"Affordable native squad row is disabled")
    FDRL_ShopClick(6)
    deadline=Time()+15.0
    while(Time()<deadline && (!("mortarOwned" in file.state) || !file.state.mortarOwned)) wait 0.1
    FDNext_Check(file.state.mortarOwned && file.state.cash==1500 && !Hud_IsEnabled(Hud_GetChild(file.shop,"Item6")),"Actual squad purchase response or duplicate button guard failed")
    wait 0.5
    ClientCommand("jpeg fd_next_"+GetConVarString("fd_next_label")+"-upgrades")
    wait 0.5
    CloseAllInGameMenus()
    print("[FD-NEXT] PASS native Upgrades row affordability, real purchase command/response, owned state and duplicate guard; callback coverage")
    SetConVarInt("fd_next_shop",4)
    while(GetConVarInt("fd_next_shop")!=5) wait 0.1
    float captureAt=Time()+1.0
    while(Time()<captureAt) { CloseAllInGameMenus(); wait 0.02 }
    CloseAllInGameMenus()
    ClientCommand("jpeg fd_next_"+GetConVarString("fd_next_label")+"-repair")
    wait 0.3
    SetConVarInt("fd_next_shop",6)
}
