untyped
globalize_all_functions

#if SERVER
void function FDArmory_ServerInit()
{
    AddCallback_EntitiesDidLoad(void function() { thread FDArmory_ServerWait() })
}
void function FDArmory_ServerWait()
{
    float deadline=Time()+140.0
    while(Time()<deadline)
    {
        foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA))
            if(IsAlive(player) && !player.ContextAction_IsActive() && GetGameState()==eGameState.Playing && FDRL_Run(player)!=null && FDRL_Run(player).prepared>=0)
            {
                player.SetInvulnerable()
                SetConVarInt("fd_armory_ready",1)
                return
            }
        wait 0.1
    }
    print("[FD-ARMORY] FAIL server preparation timed out")
}
#endif

#if UI
table<var,void functionref(var)> fdArmoryClicks
table<var,int> fdArmoryNativeClicks
bool fdArmoryStarted=false
void function FDArmory_Register( var button, int event, void functionref(var) callback )
{
    if(event!=UIE_CLICK) { AddButtonEventHandler(button,event,callback); return }
    fdArmoryClicks[button] <- callback
    fdArmoryNativeClicks[button] <- 0
    AddButtonEventHandler(button,event,void function(var control) : (callback)
    {
        fdArmoryNativeClicks[control]++
        print("[FD-ARMORY] NATIVE CLICK "+Hud_GetHudName(control))
        callback(control)
    })
}
void function FDArmory_UIInit()
{
    AddMenuEventHandler(GetMenu("MainMenu"),eUIEvent.MENU_OPEN,void function() { thread FDArmory_UIRun() })
    RegisterButtonPressedCallback(MOUSE_LEFT,void function(var unused)
    {
        if(!GetConVarBool("fd_armory_busy")) return
        vector ornull cursor=NSGetCursorPosition()
        string point="null"
        if(cursor!=null) { vector p=expect vector(cursor); point=p.x+","+p.y }
        print("[FD-ARMORY] MOUSE focus="+(GetFocus()==null ? "null" : Hud_GetHudName(GetFocus()))+" cursor="+point)
        FDArmory_Flush()
    })
}
void function FDArmory_Check( bool condition, string message ) { if(!condition) throw message }
void function FDArmory_Flush() { for(int i=0;i<80;i++) print("[FD-ARMORY] flush diagnostic records ........................................ "+i) }
// Callback-only coverage. This bypasses native pointer hit testing.
void function FDArmory_InvokeCallback( var menu, string name )
{
    var button=Hud_GetChild(menu,name)
    FDArmory_Check(Hud_IsVisible(button) && Hud_IsEnabled(button),"Inactive click target: "+name)
    FDArmory_Check(button in fdArmoryClicks,"Missing production click handler: "+name)
    if(GetConVarBool("fd_armory_pointer"))
    {
        int before=fdArmoryNativeClicks[button]
        print("[FD-ARMORY] WAIT NATIVE CLICK "+name+" locked="+Hud_IsLocked(button))
        FDArmory_Flush()
        float deadline=Time()+300.0
        while(fdArmoryNativeClicks[button]==before && Time()<deadline) wait 0.05
        FDArmory_Check(fdArmoryNativeClicks[button]>before,"Real input did not click: "+name)
        return
    }
    Hud_SetFocused(button)
    wait 0.05
    print("[FD-ARMORY] FOCUS "+name+" actual="+(GetFocus()==null ? "null" : Hud_GetHudName(GetFocus())))
    FDArmory_Check(GetFocus()==button,"Native focus rejected: "+name)
    void functionref(var) callback=fdArmoryClicks[button]
    callback(button)
}
void function FDArmory_HeaderBounds()
{
    var menu=GetMenu("BoostStoreMenu")
    var title=Hud_GetChild(menu,"MenuTitle")
    var cash=Hud_GetChild(menu,"CashSymbol")
    int right=Hud_GetAbsX(title)+Hud_GetTextWidth(title)
    foreach(string name in ["FDRLUpgrades","FDRLAugments"])
    {
        var button=Hud_GetChild(menu,name)
        var label=Hud_GetChild(menu,name+"Label")
        print("[FD-ARMORY] BOUNDS "+name+" label="+Hud_GetAbsX(label)+","+Hud_GetAbsY(label)+","+Hud_GetWidth(label)+","+Hud_GetHeight(label)+" button="+Hud_GetAbsX(button)+","+Hud_GetAbsY(button)+","+Hud_GetWidth(button)+","+Hud_GetHeight(button)+" title="+Hud_GetAbsX(title)+","+Hud_GetAbsY(title)+" text="+Hud_GetTextWidth(label)+" cash="+Hud_GetAbsX(cash))
        FDArmory_Check(!Hud_IsVisible(label) && Hud_IsVisible(button),"Section missing or caption overlay still visible: "+name)
        FDArmory_Check(Hud_GetAbsX(label)>right && Hud_GetAbsX(label)+Hud_GetWidth(label)<Hud_GetAbsX(cash),"Header overlap or edge clipping: "+name)
        FDArmory_Check(fabs(float(2*Hud_GetAbsY(button)+Hud_GetHeight(button)-2*Hud_GetAbsY(title)-Hud_GetHeight(title)))<=2.0,"Button not centered in heading row: "+name)
        FDArmory_Check(fabs(float(Hud_GetHeight(button))-Hud_GetWidth(button)*(40.0/288.0))<1.1,"Native button caption stretched: "+name)
        // Hidden measurement labels report zero rendered glyph width. Review
        // the native RUI captions in the captured frame instead.
        FDArmory_Check(Hud_GetAbsX(button)==Hud_GetAbsX(label) && Hud_GetAbsY(button)==Hud_GetAbsY(label) && Hud_GetWidth(button)==Hud_GetWidth(label) && Hud_GetHeight(button)==Hud_GetHeight(label),"Label and hit target differ: "+name)
        right=Hud_GetAbsX(label)+Hud_GetWidth(label)
    }
}
void function FDArmory_WaitFor( string name )
{
    float deadline=Time()+8.0
    while(GetTopNonDialogMenu()!=GetMenu(name) && Time()<deadline) wait 0.05
    FDArmory_Check(GetTopNonDialogMenu()==GetMenu(name),"Section did not open: "+name)
    wait 0.3
}
void function FDArmory_Screenshot( string suffix )
{
    ClientCommand("jpeg fd_armory_"+GetConVarString("fd_armory_label")+"-"+suffix)
    wait 0.3
}
void function FDArmory_UIRun()
{
    if(fdArmoryStarted) return
    fdArmoryStarted=true
    try
    {
        wait 2.0
        FDSolo_Open(null)
        SetConVarInt("fd_solo_port",GetConVarInt("fd_armory_port"))
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist","fd_easy")
        FDSolo_Draw()
        FDSolo_Start()
        float deadline=Time()+150.0
        while((!IsFullyConnected() || GetConVarInt("fd_armory_ready")!=1) && Time()<deadline) wait 0.1
        FDArmory_Check(IsFullyConnected() && GetConVarInt("fd_armory_ready")==1,"Connected player not ready")
        SetConVarInt("fd_armory_busy",1)
        if(GetConVarBool("fd_armory_pointer"))
        {
            ClientCommand("bind F10 toggleconsole")
            ClientCommand("hideconsole")
        }
        // Keep the native delayed first-visit tutorial from taking focus during
        // the button check. This changes tutorial bits only in the test profile.
        ClientCommand("FD_SetTutorialBit "+eFDTutorials.BOOST_STORE_INTRO)
        ClientCommand("FD_SetTutorialBit "+eFDTutorials.TEAM_RESERVE)
        wait 0.3
        CloseAllInGameMenus()
        ServerCallback_OpenBoostStore()
        waitthread FDArmory_WaitFor("BoostStoreMenu")
        var armory=GetMenu("BoostStoreMenu")
        print("[FD-ARMORY] VIEWPORT "+Hud_GetWidth(armory)+"x"+Hud_GetHeight(armory))
        FDArmory_HeaderBounds()
        waitthread FDArmory_Screenshot("armory")
        // The native cash icon moves as its auto-sized balance gains digits.
        ServerCallback_UpdateMoney(5000)
        wait 0.3
        FDArmory_HeaderBounds()
        ServerCallback_UpdateMoney(0)
        wait 0.3
        FDArmory_InvokeCallback(armory,"FDRLUpgrades")
        waitthread FDArmory_WaitFor("FDRLShopMenu")
        var shop=GetMenu("FDRLShopMenu")
        FDArmory_Check(Hud_IsVisible(Hud_GetChild(shop,"Item0")),"Upgrades did not display")
        for(int i=0;i<3;i++)
        {
            var text=Hud_GetChild(shop,"TabLabel"+i)
            FDArmory_Check(!Hud_IsVisible(text),"Custom caption overlay still visible")
            var tab=Hud_GetChild(shop,"Tab"+i)
            FDArmory_Check(fabs(float(Hud_GetHeight(tab))-Hud_GetWidth(tab)*(40.0/288.0))<1.1,"Custom tab caption stretched")
        }
        var balance=Hud_GetChild(shop,"Summary")
        var symbol=Hud_GetChild(shop,"ShopCashIcon")
        FDArmory_Check(Hud_GetAbsX(balance)>Hud_GetAbsX(symbol)+Hud_GetWidth(symbol),"Custom balance overlaps its coin symbol")
        FDArmory_Check(Hud_GetTextWidth(balance)>0 && Hud_GetTextWidth(balance)<=Hud_GetWidth(balance),"Custom balance clipped")
        waitthread FDArmory_Screenshot("upgrades")
        FDArmory_InvokeCallback(shop,"Tab0")
        waitthread FDArmory_WaitFor("BoostStoreMenu")
        FDArmory_HeaderBounds()
        FDArmory_InvokeCallback(armory,"FDRLAugments")
        waitthread FDArmory_WaitFor("FDRLShopMenu")
        FDArmory_Check(Hud_IsVisible(Hud_GetChild(shop,"CatalogPane")),"Augments did not display")
        waitthread FDArmory_Screenshot("augments")
        FDArmory_InvokeCallback(shop,"Tab0")
        waitthread FDArmory_WaitFor("BoostStoreMenu")
        FDArmory_HeaderBounds()
        print("[FD-ARMORY] PASS layout/focus/section/server/return checks; nativeInput="+GetConVarBool("fd_armory_pointer"))
        ClientCommand("quit")
    }
    catch(ex) { print("[FD-ARMORY] FAIL "+ex); ClientCommand("quit") }
}
#endif
