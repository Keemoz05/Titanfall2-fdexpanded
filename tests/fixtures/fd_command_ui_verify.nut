untyped
globalize_all_functions
void function FDCommand_Check(var ok,string message)
{
    if(!ok) throw message
    print("[FD-COMMAND] PASS "+message)
}
#if UI
table fdCommandNativeClicks
void function FDCommand_Register(var button,int event,void functionref(var) callback)
{
    if(event!=UIE_CLICK) { AddButtonEventHandler(button,event,callback); return }
    fdCommandNativeClicks[button] <- 0
    AddButtonEventHandler(button,event,void function(var target) : (callback)
    {
        fdCommandNativeClicks[target]++
        print("[FD-COMMAND] NATIVE CLICK "+Hud_GetHudName(target))
        callback(target)
    })
}
void function FDCommand_PointerFlush() { for(int i=0;i<80;i++) print("[FD-COMMAND] flush pointer diagnostic "+i+" ........................................................") }
void function FDCommand_UIClick(var menu,string name)
{
    var button=Hud_GetChild(menu,name)
    int before=expect int(fdCommandNativeClicks[button])
    print("[FD-COMMAND] WAIT POINTER "+name)
    FDCommand_PointerFlush()
    float deadline=Time()+180.0
    while(fdCommandNativeClicks[button]==before && Time()<deadline) wait 0.1
    FDCommand_Check(fdCommandNativeClicks[button]>before,"UI real pointer activates "+name)
}
bool fdCommandUIStarted=false
void function FDCommand_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDCommand_UIStart() })
}
void function FDCommand_UIStart()
{
    if(fdCommandUIStarted) return
    fdCommandUIStarted=true
    wait 3.0
    try
    {
        if(FDRL_ProfileNeedsChoice()) FDRL_CreateProfileChoice(false)
        while(FDRL_ProfileChanging()) WaitFrame()
        CloseAllDialogs()
        FDSolo_Open(null)
        SetConVarInt("fd_solo_port",GetConVarInt("fd_command_port"))
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist","fd_easy")
        thread FDCommand_UICheck()
        ClientCommand("fd_test_run")
    }
    catch(ex) { print("[FD-COMMAND] FAIL UI "+ex); ClientCommand("quit") }
}
void function FDCommand_UIFrame(string suffix)
{
    wait 0.4
    ClientCommand("jpeg fd_command_"+GetConVarString("fd_command_label")+"-"+suffix)
    wait 0.4
}
void function FDCommand_UICheck()
{
    try
    {
        float deadline=Time()+100.0
        while(GetConVarInt("fd_command_stage")!=1 && Time()<deadline) wait 0.1
        FDCommand_Check(GetConVarInt("fd_command_stage")==1,"UI server ready")
        CloseAllDialogs(); CloseAllInGameMenus()
        FDRL_CommandToggle()
        deadline=Time()+10.0
        while(!FDRL_CommandVisible() && Time()<deadline) wait 0.1
        FDCommand_Check(FDRL_CommandVisible(),"UI Command overlay opens")
        var menu=GetMenu("FDRLCommandMenu")
        FDCommand_Check(Hud_GetHeight(Hud_GetChild(menu,"Surface"))<Hud_GetHeight(menu)*0.8,"UI compact popup leaves gameplay margins")
        for(int i=0;i<3;i++) FDCommand_Check(!Hud_IsVisible(Hud_GetChild(menu,"status"+i)),"UI reserve status hidden "+i)
        FDCommand_Check(Hud_IsVisible(Hud_GetChild(menu,"InfantryIcon"))&&Hud_IsVisible(Hud_GetChild(menu,"DronesIcon")),"UI native support icons visible")
        if(GetConVarBool("fd_command_pointer")) waitthread FDCommand_UIClick(menu,"chassis0"); else FDRL_CommandClick(0,"chassis")
        wait 0.5
        FDCommand_Check(!Hud_IsEnabled(Hud_GetChild(menu,"call0")),"UI chassis alone cannot call")
        if(GetConVarBool("fd_command_pointer")) waitthread FDCommand_UIClick(menu,"kit0"); else FDRL_CommandClick(0,"kit")
        wait 0.5
        FDCommand_Check(Hud_IsEnabled(Hud_GetChild(menu,"call0")),"UI both choices enable call")
        waitthread FDCommand_UIFrame("reserve")
        if(GetConVarBool("fd_command_pointer")) waitthread FDCommand_UIClick(menu,"call0"); else FDRL_CommandClick(0,"call")
        wait 1.0
        FDCommand_Check(!Hud_IsEnabled(Hud_GetChild(menu,"call0")) && Hud_IsVisible(Hud_GetChild(menu,"status0")) && !Hud_IsVisible(Hud_GetChild(menu,"status1")),"UI only deployed Titan shows status")
        waitthread FDCommand_UIFrame("deployed")
        CloseActiveMenu()
        FDRL_OpenShopSection(1)
        deadline=Time()+10.0
        var shop=GetMenu("FDRLShopMenu")
        while(GetTopNonDialogMenu()!=shop && Time()<deadline) wait 0.1
        FDCommand_Check(GetTopNonDialogMenu()==shop,"UI shop opens from gameplay")
        FDCommand_Check(!Hud_IsVisible(Hud_GetChild(shop,"UpgradeDescription")),"UI redundant shop description panel removed")
        for(int i=6;i<8;i++) FDCommand_Check(!Hud_IsVisible(Hud_GetChild(shop,"UpgradeSelect"+i)) && !Hud_IsVisible(Hud_GetChild(shop,"UpgradeTitle"+i)) && !FDRL_UpgradeAllowed(i),"UI support unit removed from Upgrades "+i)
        FDRL_ShopClick(6); FDRL_ShopClick(7)
        FDCommand_Check(Hud_GetX(Hud_GetChild(shop,"UpgradeSelect3"))>Hud_GetX(Hud_GetChild(shop,"UpgradeSelect2")) && Hud_GetY(Hud_GetChild(shop,"UpgradeSelect4"))>Hud_GetY(Hud_GetChild(shop,"UpgradeSelect0")),"UI upgrade grid uses four columns")
        waitthread FDCommand_UIFrame("upgrades")
        FDRL_ShopClick(0); wait 0.5
        if(GetConVarBool("fd_command_pointer"))
        {
            waitthread FDCommand_UIClick(shop,"Tab2"); wait 0.3
            FDCommand_Check(Hud_IsVisible(Hud_GetChild(shop,"CatalogPane")),"UI pointer switches to Augments")
            waitthread FDCommand_UIClick(shop,"Tab1"); wait 0.3
            FDCommand_Check(Hud_IsVisible(Hud_GetChild(shop,"UpgradeSelect0")),"UI pointer switches to Upgrades")
            waitthread FDCommand_UIClick(shop,"Tab0"); wait 0.3
            FDCommand_Check(GetTopNonDialogMenu()==GetMenu("BoostStoreMenu"),"UI pointer opens Armory")
            FDRL_OpenShopSection(2); wait 0.5
        }
        else FDRL_SetShopSection(2)
        wait 0.3
        FDCommand_Check(Hud_IsVisible(Hud_GetChild(shop,"CatalogPane")),"UI augment catalog remains available")
        for(int i=0;i<5;i++)
        {
            FDCommand_Check(Hud_IsVisible(Hud_GetChild(shop,"CategoryIcon"+i)),"UI sidebar category icon "+i)
            FDCommand_Check(Hud_GetUTF8Text(Hud_GetChild(shop,"CategoryBonus"+i))=="","UI no unearned buff description "+i)
        }
        waitthread FDCommand_UIFrame("augments")
        table preview=clone FDRL_CommandTestState()
        preview.counts=clone preview.counts
        preview.counts.Defense=2; preview.counts.Mobility=4
        FDRL_DrawCatalog(shop,preview,true)
        FDCommand_Check(Hud_GetUTF8Text(Hud_GetChild(shop,"CategoryBonus0"))=="Take 15% less damage.","UI earned category buff shown")
        waitthread FDCommand_UIFrame("buffs")
        CloseActiveMenu()
        SetConVarInt("fd_command_stage",2)
        print("[FD-COMMAND] PASS UI presentation and purchase")
    }
    catch(ex) { print("[FD-COMMAND] FAIL UI "+ex); FDCommand_PointerFlush(); SetConVarInt("fd_command_stage",-1) }
}
#endif
#if CLIENT
void function FDCommand_ClientInit()
{
    print("[FD-COMMAND] PASS CLIENT compile")
    AddServerToClientStringCommandCallback("fd_command_ui_hud",void function(array<string> args)
    {
        try { FDCommand_Check(EntityStatus_TestFriendlyCount()==args[0].tointeger(),"CLIENT called-only health rows "+args[0]) }
        catch(ex) { print("[FD-COMMAND] FAIL CLIENT "+ex) }
    })
}
#endif
#if SERVER
void function FDCommand_ServerInit()
{
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddCallback_EntitiesDidLoad(void function() { thread FDCommand_UIRun() })
}
void function FDCommand_UIRun()
{
    try
    {
        float deadline=Time()+100.0
        while((GetGameState()!=eGameState.Playing || !GetPlayerArrayOfTeam(TEAM_MILITIA).len()) && Time()<deadline) wait 0.1
        entity player=GetPlayerArrayOfTeam(TEAM_MILITIA)[0]
        while((!IsAlive(player) || FDRL_Run(player)==null || FDRL_Run(player).prepared!=4) && Time()<deadline) wait 0.1
        var run=FDRL_Run(player)
        FDCommand_Check(run!=null && run.prepared==4,"test preparation ready")
        // Reward acquisition is covered by its own fixture.
        run.claimed=run.prepared; run.reward.active=false
        FDRL_PushUI(player,"chosen")
        wait 0.5
        ServerToClientStringCommand(player,"fd_command_ui_hud 0")
        foreach(int coins in [0,999])
        {
            AddMoneyToPlayer(player,coins-GetPlayerMoney(player))
            FDRL_Command(player,["mortar_hunter",string(run.prepared)])
            FDCommand_Check(!FDRL_MortarOwned(run) && FDRL_MortarSnapshot(run).len()==0 && GetPlayerMoney(player)==coins,"server rejects Mortar Hunters at "+coins+" coins")
        }
        AddMoneyToPlayer(player,1000-GetPlayerMoney(player))
        FDRL_Command(player,["mortar_hunter",string(run.prepared)])
        FDCommand_Check(FDRL_MortarOwned(run) && FDRL_MortarSnapshot(run).len()==4 && GetPlayerMoney(player)==0,"server charges exactly 1000 for four Mortar Hunters")
        FDRL_Command(player,["mortar_hunter",string(run.prepared)])
        FDCommand_Check(GetPlayerMoney(player)==0 && FDRL_MortarSnapshot(run).len()==4,"server rejects duplicate drone purchase")
        FDRL_MortarDestroyRun(run); run.mortarHunter=false
        AddMoneyToPlayer(player,5000-GetPlayerMoney(player))
        FDRL_PushUI(player,"update")
        SetConVarInt("fd_command_stage",1)
        deadline=Time()+(GetConVarBool("fd_command_pointer")?800.0:30.0)
        while(GetConVarInt("fd_command_stage")>=0 && GetConVarInt("fd_command_stage")!=2 && Time()<deadline) wait 0.1
        FDCommand_Check(GetConVarInt("fd_command_stage")==2,"presentation finished")
        array rows=FDTitanTeam_Status()
        FDCommand_Check(rows[0].called && !rows[1].called && !rows[2].called,"only requested slot called")
        FDCommand_Check(run.shared.ranks.magazine==1 && GetPlayerMoney(player)==4800,"restyled shop still buys one upgrade at normal price")
        ServerToClientStringCommand(player,"fd_command_ui_hud 1")
        wait 0.5
        print("[FD-COMMAND] PASS SERVER finished")
    }
    catch(ex) { print("[FD-COMMAND] FAIL SERVER "+ex) }
    wait 0.5
    ServerCommand("quit")
}
#endif
