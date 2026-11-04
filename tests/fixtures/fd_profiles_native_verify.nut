untyped
globalize_all_functions

#if UI
bool fdProfilesNativeStarted = false
void function FDProfilesNative_Init()
{
    var main = GetMenu("MainMenu")
    void functionref() normalOpen = uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (normalOpen)
    {
        thread normalOpen()
        thread FDProfilesNative_Run()
    })
}
void function FDProfilesNative_Quit() { ClientCommand("quit") }
void function FDProfilesNative_Check(bool ok,string message)
{
    if (!ok) throw message
}
void function FDProfilesNative_Run()
{
    if (fdProfilesNativeStarted) return
    fdProfilesNativeStarted=true
    try
    {
        wait 3.0
        FDProfilesNative_Check(FDRL_LobbyProfileReady(),"Fresh frontend did not finish loading")
        FDProfilesNative_Check(FDRL_ProfileNeedsChoice(),"Fresh profile choice missing")
        FDProfilesNative_Check(GetActiveMenu()==GetMenu("Dialog"),"First profile dialog missing")
        // These are the real dialog action and disk/apply paths in an empty test profile.
        FDRL_CreateProfileChoice(false)
        while (FDRL_ProfileChanging()) WaitFrame()
        FDProfilesNative_Check(FDRL_ProfilesReady(),"Normal profile failed: "+FDRL_ProfileSelectionError())
        string normalSlot=GetConVarString("fd_rl_profile_slot")
        FDSolo_Open(null)
        wait 0.5
        var menu=GetMenu("FDSoloMenu")
        FDProfilesNative_Check(GetTopNonDialogMenu()==menu,"FD setup menu did not open")
        foreach (string name in ["Start","ButtonRow0x0","ButtonRow0x1","ButtonRow0x2","MapImage"])
            FDProfilesNative_Check(Hud_IsVisible(Hud_GetChild(menu,name)),"Missing FD control: "+name)
        FDProfilesNative_Check(!Hud_IsVisible(Hud_GetChild(menu,"Resume")),"Fresh profile offered an absent run")
        FDProfilesNative_Check(Hud_IsEnabled(Hud_GetChild(menu,"Start")),"Normal profile cannot start")
        FDRL_ProfileMenu()
        FDProfilesNative_Check(GetActiveMenu()==GetMenu("Dialog"),"Profiles menu missing")
        CloseAllDialogs()
        waitthread FDRL_CreateProfile(true)
        FDProfilesNative_Check(FDRL_ProfilesReady(),"Maxed profile failed: "+FDRL_ProfileSelectionError())
        FDProfilesNative_Check(GetConVarString("fd_rl_profile_slot")!=normalSlot,"Maxed profile reused normal slot")
        table loaded=FDRL_StoreLoad("profile")
        FDProfilesNative_Check(FDRL_ProfileIsMaxed(expect table(loaded.payload)),"Maxed profile marker missing")
        waitthread FDRL_SelectProfile(normalSlot)
        FDProfilesNative_Check(FDRL_ProfilesReady() && GetConVarString("fd_rl_profile_slot")==normalSlot,"Normal profile switch failed")
        print("[FD-PROFILES-NATIVE] PASS UI: first choice, both profile modes, profile switching and FD controls")
        // Loading one isolated match compiles the same shared script in SERVER and CLIENT.
        CloseAllDialogs()
        ClientCommand("setplaylist fd_easy")
        ClientCommand("map mp_homestead")
    }
    catch(ex)
    {
        print("[FD-PROFILES-NATIVE] FAIL "+ex)
        ClientCommand("quit")
    }
}
#endif

#if SERVER
void function FDProfilesNative_ServerInit()
{
    try
    {
        table values=FDRL_FreshProgression(true)
        if (values.xp!=PlayerGetMaxXPPerGen() || values["titanXP[ion]"]!=TitanGetMaxXP("ion") ||
            values["fdTitanXP[ion]"]!=FD_TitanGetMaxXP("ion") || values["titanFDUnlockPoints[ion]"]!=FD_TitanGetMaxLevel("ion")-1 ||
            values["factionXP[faction_apex]"]!=FactionGetMaxXP("faction_apex")) throw "Profile XP limits differ from native values"
        foreach (string weapon in GetAllWeaponXPItemRefs())
        {
            string path=GetItemPersistenceStruct(weapon)+".weaponXP"
            if (path in values && values[path]!=WeaponGetMaxXP(weapon)) throw "Weapon XP differs: "+weapon
        }
        print("[FD-PROFILES-NATIVE] PASS SERVER compile, init and native XP limits")
    }
    catch(ex) { print("[FD-PROFILES-NATIVE] FAIL "+ex) }
}
#endif
#if CLIENT
void function FDProfilesNative_ClientInit()
{
    thread FDProfilesNative_ClientDone()
}
void function FDProfilesNative_ClientDone()
{
    wait 3.0
    print("[FD-PROFILES-NATIVE] PASS CLIENT compile and init")
    RunUIScript("FDProfilesNative_Quit")
}
#endif
