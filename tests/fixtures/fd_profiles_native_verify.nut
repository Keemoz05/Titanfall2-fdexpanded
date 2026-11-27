untyped
globalize_all_functions

#if UI
bool fdProfilesNativeStarted = false
int fdProfilesClickStep=0
bool fdProfilesPointerComplete=false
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

void function FDProfilesNative_ConfirmDialog(var dialog,int choice)
{
    FDProfilesNative_Check(GetActiveMenu()==dialog,"Expected a confirmation dialog")
    void functionref() activate = uiGlobal.dialogButtonData[choice].activateFunc
    CloseActiveMenu()
    activate()
}

void function FDProfilesNative_LeaveSelectionAndDelete()
{
    string keepSlot=GetConVarString("fd_rl_profile_slot")
    waitthread FDRL_CreateProfile(false,"Leave test")
    string deleteSlot=GetConVarString("fd_rl_profile_slot")
    FDProfilesNative_Check(deleteSlot!=keepSlot && FDRL_ProfilesReady(),"Could not create a disposable active profile")
    SetConVarString("fd_solo_map","mp_homestead")
    SetConVarString("fd_solo_playlist","fd_master")
    FDSolo_Start()
    var selection=GetMenu("TeamTitanSelectMenu")
    var dialog=GetMenu("Dialog")
    var header=Hud_GetChild(dialog,"DialogHeader")
    float deadline=Time()+65.0
    while((GetActiveMenu()!=selection || !FDSolo_HasConnection()) && Time()<deadline) wait 0.1
    FDProfilesNative_Check(GetActiveMenu()==selection && FDSolo_HasConnection(),"Normal Start did not reach Titan selection")
    // Leave the selection screen while preserving an existing run record.
    table run={shared={augments=[],ranks={magazine=0,sprint=0,ability=0,meter=0,pilot=0}},
        builds={},pilotAugments=[],reward={},cash=500,nextWave=0,completed=0,unfinished=true}
    table saved={schema=2,spawn="fresh_pilot",phase="intermission",identity="setup-leave-test",unfinished=true,
        map="mp_homestead",playlist="fd_master",wave=0,retries=2,reserve=0,harvester={},friendlies={},equipment=[],
        players={test={run=run,inventory=[],shields=0,rodeo=0,aegis={}}}}
    FDProfilesNative_Check(FDRL_StoreSave("run","setup-leave-test",saved,deleteSlot),"Could not seed the disposable run")
    UICodeCallback_NavigateBack()
    wait 0.3
    FDProfilesNative_Check(GetActiveMenu()==dialog && Hud_GetUTF8Text(header)=="END LOCAL MATCH?","Titan selection Back bypassed the local exit dialog")
    FDProfilesNative_ConfirmDialog(dialog,1)
    var main=GetMenu("MainMenu")
    deadline=Time()+45.0
    while((IsConnected() || GetActiveMenu()!=main) && Time()<deadline) wait 0.1
    FDProfilesNative_Check(!IsConnected() && GetActiveMenu()==main,"Titan selection exit did not return to Main Menu")
    FDProfilesNative_Check(FDRL_JSONEqual(FDRL_StoreLoad("run",true,deleteSlot).payload,saved),"Leaving setup changed the saved run")
    FDSolo_Open(null)
    deadline=Time()+12.0
    while(!FDRL_ProfileMenuAvailable() && Time()<deadline) wait 0.1
    FDProfilesNative_Check(FDSolo_ResumeAvailable(),"Returning from setup did not offer the preserved run")
    FDRL_ProfileMenu()
    FDRL_ConfirmDeleteProfile()
    FDProfilesNative_ConfirmDialog(dialog,1)
    deadline=Time()+12.0
    while((!FDRL_ProfilesReady() || GetConVarString("fd_rl_profile_slot")!=keepSlot) && Time()<deadline) wait 0.1
    FDProfilesNative_Check(FDRL_ProfilesReady() && GetConVarString("fd_rl_profile_slot")==keepSlot &&
        expect bool(FDRL_StoreLoad("profile",false,deleteSlot).absent) && expect bool(FDRL_StoreLoad("run",false,deleteSlot).absent),
        "Profile deletion after leaving Titan selection did not finish cleanly")
    print("[FD-PROFILES-NATIVE] PASS Titan selection exit, saved run kept, and active profile deleted after return")
}

void function FDProfilesNative_CheckRow(var list,int row,string status)
{
    var label=Hud_GetChild(list,"Row"+row+"Status")
    FDProfilesNative_Check(Hud_GetUTF8Text(label)==status && Hud_IsVisible(label)==(status!=""),
        "Wrong profile status on row "+row+": "+Hud_GetUTF8Text(label))
    FDProfilesNative_Check(Hud_GetTextWidth(label)<=Hud_GetWidth(label),"Profile status does not fit on row "+row)
}

void function FDProfilesNative_Click(var menu,var button,bool functionref() changed)
{
    string id=Hud_GetHudName(button)
    wait 0.2
    FDProfilesNative_Check(GetActiveMenu()==menu,"Menu changed before click: "+id)
    FDProfilesNative_Check(Hud_IsVisible(button) && Hud_IsEnabled(button),"Pointer target unavailable: "+id)
    var pos=Hud_GetAbsPos(button)
    print("[FD-PROFILES-NATIVE] CLICK "+(++fdProfilesClickStep)+" "+id+" "+
        int(pos[0]+Hud_GetWidth(button)*0.5)+" "+int(pos[1]+Hud_GetHeight(button)*0.5)+" "+
        Hud_GetWidth(menu)+" "+Hud_GetHeight(menu))
    // Flush the native log while the test runner waits for this request.
    for(int i=0;i<80;i++) print("Profile pointer log flush ........................................................................")
    float deadline=Time()+18.0
    while(!changed() && Time()<deadline) wait 0.05
    FDProfilesNative_Check(changed(),"Pointer action did not finish: "+id)
    print("[FD-PROFILES-NATIVE] PASS POINTER "+id)
}

void function FDProfilesNative_PointerRun()
{
    var dialog=GetMenu("Dialog")
    var setup=GetMenu("FDSoloMenu")
    var list=GetMenu("FDRLProfilesMenu")
    var form=GetMenu("FDRLProfileNameMenu")
    var field=Hud_GetChild(form,"Name")
    array<var> modes=GetElementsByClassname(dialog,"DialogButtonClass")
    var header=Hud_GetChild(dialog,"DialogHeader")
    waitthread FDProfilesNative_Click(dialog,modes[0],bool function() : (form) { return GetActiveMenu()==form })
    FDProfilesNative_Check(Hud_GetUTF8Text(field)=="Profile 1","First profile default name missing")
    Hud_SetUTF8Text(field,"Solo test")
    waitthread FDProfilesNative_Click(form,Hud_GetChild(form,"Save"),bool function() { return FDRL_ProfilesReady() })
    FDProfilesNative_Check(GetActiveMenu()==GetMenu("MainMenu") && Hud_IsVisible(GetMenu("MainMenu")),"First creation left the frontend hidden")
    string normalSlot=GetConVarString("fd_rl_profile_slot")
    FDSolo_Open(null)
    wait 0.4
    waitthread FDProfilesNative_Click(setup,Hud_GetChild(setup,"ButtonRow0x2"),bool function() : (list) { return GetActiveMenu()==list })
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Create"),bool function() : (dialog) { return GetActiveMenu()==dialog })
    waitthread FDProfilesNative_Click(dialog,modes[2],bool function() : (list) { return GetActiveMenu()==list })
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Create"),bool function() : (dialog) { return GetActiveMenu()==dialog })
    waitthread FDProfilesNative_Click(dialog,modes[1],bool function() : (form) { return GetActiveMenu()==form })
    waitthread FDProfilesNative_Click(form,Hud_GetChild(form,"Back"),bool function() : (dialog) { return GetActiveMenu()==dialog })
    waitthread FDProfilesNative_Click(dialog,modes[1],bool function() : (form) { return GetActiveMenu()==form })
    Hud_SetUTF8Text(field,"Maxed test")
    ClientCommand("jpeg fd_profiles_"+GetConVarString("fd_profiles_test_label")+"-name")
    wait 0.3
    waitthread FDProfilesNative_Click(form,Hud_GetChild(form,"Save"),bool function() : (setup) { return GetActiveMenu()==setup && FDRL_ProfilesReady() })
    string maxedSlot=GetConVarString("fd_rl_profile_slot")
    FDProfilesNative_Check(maxedSlot!=normalSlot && FDRL_ProfileSelectionName()=="Maxed test","New profile did not load")
    table loaded=FDRL_StoreLoad("profile")
    FDProfilesNative_Check(FDRL_ProfileIsMaxed(expect table(loaded.payload)),"Maxed profile marker missing")
    wait 0.3
    waitthread FDProfilesNative_Click(setup,Hud_GetChild(setup,"ButtonRow0x2"),bool function() : (list) { return GetActiveMenu()==list })
    FDProfilesNative_CheckRow(list,1,"Current Profile  /  Selected")
    Hud_SetFocused(Hud_GetChild(list,"Row0"))
    FDProfilesNative_Check(FDRL_SelectedProfileSlot()==maxedSlot,"Focus changed the action target")
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Row0"),bool function() : (normalSlot) { return FDRL_SelectedProfileSlot()==normalSlot })
    FDProfilesNative_CheckRow(list,0,"Selected")
    FDProfilesNative_CheckRow(list,1,"Current Profile")
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Rename"),bool function() : (form) { return GetActiveMenu()==form })
    Hud_SetUTF8Text(field,"Discard this")
    waitthread FDProfilesNative_Click(form,Hud_GetChild(form,"Cancel"),bool function() : (list) { return GetActiveMenu()==list })
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Rename"),bool function() : (form) { return GetActiveMenu()==form })
    FDProfilesNative_Check(Hud_GetUTF8Text(field)=="Solo test","Cancel changed the profile name")
    Hud_SetUTF8Text(field,"Renamed test")
    waitthread FDProfilesNative_Click(form,Hud_GetChild(form,"Save"),bool function() : (list) { return GetActiveMenu()==list })
    FDProfilesNative_Check(GetConVarString("fd_rl_profile_slot")==maxedSlot && Hud_GetUTF8Text(Hud_GetChild(list,"Row0Name"))=="Renamed test","Rename changed the active slot or failed to update the list")
    ClientCommand("jpeg fd_profiles_"+GetConVarString("fd_profiles_test_label")+"-list")
    wait 0.3
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Load"),bool function() : (setup,normalSlot) { return GetActiveMenu()==setup && FDRL_ProfilesReady() && GetConVarString("fd_rl_profile_slot")==normalSlot })
    wait 0.3
    waitthread FDProfilesNative_Click(setup,Hud_GetChild(setup,"ButtonRow0x2"),bool function() : (list) { return GetActiveMenu()==list })
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Load"),bool function() : (setup) { return GetActiveMenu()==setup })
    waitthread FDProfilesNative_Click(setup,Hud_GetChild(setup,"ButtonRow0x2"),bool function() : (list) { return GetActiveMenu()==list })
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Back"),bool function() : (setup) { return GetActiveMenu()==setup })
    waitthread FDProfilesNative_Click(setup,Hud_GetChild(setup,"ButtonRow0x2"),bool function() : (list) { return GetActiveMenu()==list })
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Row1"),bool function() : (maxedSlot) { return FDRL_SelectedProfileSlot()==maxedSlot })
    string savedRun=FDRL_StoreBase("run",maxedSlot)+".head.json"
    string finish=FDRL_FinishPath("delete-test",maxedSlot)
    FDProfilesNative_Check(FDRL_StoreSave("run","delete-test",{sample=true},maxedSlot) &&
        FDRL_VerifiedWrite(finish,{schema=1,identity="delete-test"}),"Could not seed files for deletion")
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Delete"),bool function() : (dialog) { return GetActiveMenu()==dialog })
    FDProfilesNative_Check(Hud_GetUTF8Text(GetSingleElementByClassname(dialog,"DialogMessageClass")).find("\"Maxed test\"")!=null,
        "Delete confirmation did not name the selected inactive profile")
    ClientCommand("jpeg fd_profiles_"+GetConVarString("fd_profiles_test_label")+"-delete")
    waitthread FDProfilesNative_Click(dialog,modes[0],bool function() : (list) { return GetActiveMenu()==list })
    FDProfilesNative_Check(FDRL_SelectedProfileSlot()==maxedSlot && NSDoesFileExist(savedRun) && NSDoesFileExist(finish),"Cancel removed the selected profile or save")
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Delete"),bool function() : (dialog) { return GetActiveMenu()==dialog })
    waitthread FDProfilesNative_Click(dialog,modes[1],bool function() : (list) { return GetActiveMenu()==list && !Hud_IsVisible(Hud_GetChild(list,"Row1")) && !FDRL_ProfileChanging() })
    FDProfilesNative_Check(!NSDoesFileExist(savedRun) && !NSDoesFileExist(finish) && expect bool(FDRL_StoreLoad("profile",false,maxedSlot).absent),"Deleted profile files remain")
    FDProfilesNative_Check(GetConVarString("fd_rl_profile_slot")==normalSlot && !expect bool(FDRL_StoreLoad("profile").absent),"Inactive deletion changed the loaded profile")
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Create"),bool function() : (dialog) { return GetActiveMenu()==dialog })
    waitthread FDProfilesNative_Click(dialog,modes[1],bool function() : (form) { return GetActiveMenu()==form })
    Hud_SetUTF8Text(field,"Temporary maxed")
    waitthread FDProfilesNative_Click(form,Hud_GetChild(form,"Save"),bool function() : (setup) { return GetActiveMenu()==setup && FDRL_ProfilesReady() })
    waitthread FDProfilesNative_Click(setup,Hud_GetChild(setup,"ButtonRow0x2"),bool function() : (list) { return GetActiveMenu()==list })
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Delete"),bool function() : (dialog) { return GetActiveMenu()==dialog })
    waitthread FDProfilesNative_Click(dialog,modes[1],bool function() : (list,normalSlot) { return GetActiveMenu()==list && FDRL_ProfilesReady() && GetConVarString("fd_rl_profile_slot")==normalSlot })
    FDProfilesNative_Check(FDRL_ProfileSelectionName()=="Renamed test","Active deletion did not load the remaining profile")
    waitthread FDProfilesNative_Click(list,Hud_GetChild(list,"Delete"),bool function() : (dialog) { return GetActiveMenu()==dialog })
    waitthread FDProfilesNative_Click(dialog,modes[1],bool function() : (dialog,header) { return GetActiveMenu()==dialog && Hud_GetUTF8Text(header)=="CHOOSE YOUR FIRST PROFILE" && FDRL_ProfileNeedsChoice() && !FDRL_ProfileChanging() })
    FDProfilesNative_Check(FDRL_StoreLoad("profiles").payload.entries.len()==0 && expect bool(FDRL_StoreLoad("profile",false,normalSlot).absent),"Last profile deletion did not persist")
    ClientCommand("jpeg fd_profiles_"+GetConVarString("fd_profiles_test_label")+"-empty")
    waitthread FDProfilesNative_Click(dialog,modes[0],bool function() : (form) { return GetActiveMenu()==form })
    FDProfilesNative_Check(Hud_GetUTF8Text(field)=="Profile 1","Last deletion did not reset the default name")
    waitthread FDProfilesNative_Click(form,Hud_GetChild(form,"Back"),bool function() : (dialog,header) { return GetActiveMenu()==dialog && Hud_GetUTF8Text(header)=="CHOOSE YOUR FIRST PROFILE" })
    waitthread FDProfilesNative_Click(dialog,modes[0],bool function() : (form) { return GetActiveMenu()==form })
    Hud_SetUTF8Text(field," ")
    waitthread FDProfilesNative_Click(form,Hud_GetChild(form,"Save"),bool function() : (form) { return Hud_IsVisible(Hud_GetChild(form,"Error")) })
    FDProfilesNative_Check(GetActiveMenu()==form && FDRL_ProfileNeedsChoice(),"Invalid name closed the form or created a profile")
    Hud_SetUTF8Text(field,"Fresh start")
    waitthread FDProfilesNative_Click(form,Hud_GetChild(form,"Save"),bool function() : (setup) { return FDRL_ProfilesReady() && GetActiveMenu()==setup && Hud_IsVisible(setup) })
    print("[FD-PROFILES-NATIVE] PASS deletion cancel, inactive, active, last, and recreate")
    fdProfilesPointerComplete=true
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
        if(GetConVarBool("fd_profiles_test_pointer"))
        {
            waitthread FDProfilesNative_PointerRun()
            FDProfilesNative_Check(fdProfilesPointerComplete,"Pointer workflow did not complete profile recreation")
            print("[FD-PROFILES-NATIVE] PASS UI pointer workflow")
            ClientCommand("setplaylist fd_easy")
            ClientCommand("map mp_homestead")
            return
        }
        // These are the real dialog action and disk/apply paths in an empty test profile.
        FDRL_CreateProfileChoice(false)
        var nameMenu=GetMenu("FDRLProfileNameMenu")
        FDProfilesNative_Check(GetActiveMenu()==nameMenu,"First profile name menu missing")
        FDProfilesNative_Check(Hud_GetUTF8Text(Hud_GetChild(nameMenu,"Name"))=="Profile 1","First profile default name missing")
        Hud_SetUTF8Text(Hud_GetChild(nameMenu,"Name"),"Solo test")
        ClientCommand("jpeg fd_profiles_"+GetConVarString("fd_profiles_test_label")+"-name")
        wait 0.4
        waitthread FDRL_ProfileSubmitName()
        while (FDRL_ProfileChanging()) WaitFrame()
        FDProfilesNative_Check(FDRL_ProfilesReady(),"Normal profile failed: "+FDRL_ProfileSelectionError())
        FDProfilesNative_Check(GetActiveMenu()==GetMenu("MainMenu") && Hud_IsVisible(GetMenu("MainMenu")),"First creation left the frontend hidden")
        string normalSlot=GetConVarString("fd_rl_profile_slot")
        FDProfilesNative_Check(FDRL_ProfileSelectionName()=="Solo test","Named profile did not become active")
        FDSolo_Open(null)
        wait 0.5
        var menu=GetMenu("FDSoloMenu")
        FDProfilesNative_Check(GetTopNonDialogMenu()==menu,"FD setup menu did not open")
        foreach (string name in ["Start","ButtonRow0x0","ButtonRow0x1","ButtonRow0x2","MapImage"])
            FDProfilesNative_Check(Hud_IsVisible(Hud_GetChild(menu,name)),"Missing FD control: "+name)
        FDProfilesNative_Check(!Hud_IsVisible(Hud_GetChild(menu,"Resume")),"Fresh profile offered an absent run")
        FDProfilesNative_Check(Hud_IsEnabled(Hud_GetChild(menu,"Start")),"Normal profile cannot start")
        FDRL_ProfileMenu()
        var list=GetMenu("FDRLProfilesMenu")
        FDProfilesNative_Check(GetActiveMenu()==list,"Profiles menu missing")
        FDProfilesNative_Check(Hud_GetUTF8Text(Hud_GetChild(list,"Row0Name"))=="Solo test","Named profile row missing")
        FDProfilesNative_Check(Hud_GetY(Hud_GetChild(list,"Load"))==Hud_GetY(Hud_GetChild(list,"Rename")) &&
            Hud_GetY(Hud_GetChild(list,"Load"))==Hud_GetY(Hud_GetChild(list,"Create")) &&
            Hud_GetY(Hud_GetChild(list,"Load"))==Hud_GetY(Hud_GetChild(list,"Back")) &&
            Hud_GetY(Hud_GetChild(list,"Load"))==Hud_GetY(Hud_GetChild(list,"Delete")),"Profile actions do not share a row")
        foreach(string id in ["Load","Rename","Create","Delete","Back"])
        {
            var label=Hud_GetChild(list,id+"Text")
            FDProfilesNative_Check(Hud_IsVisible(label) && Hud_GetTextWidth(label)<=Hud_GetWidth(label),"Profile action text does not fit: "+id)
        }
        FDRL_CreateProfileDialog()
        FDRL_CreateProfileChoice(true)
        Hud_SetUTF8Text(Hud_GetChild(nameMenu,"Name"),"Maxed test")
        waitthread FDRL_ProfileSubmitName()
        FDProfilesNative_Check(FDRL_ProfilesReady(),"Maxed profile failed: "+FDRL_ProfileSelectionError())
        FDProfilesNative_Check(GetConVarString("fd_rl_profile_slot")!=normalSlot,"Maxed profile reused normal slot")
        table loaded=FDRL_StoreLoad("profile")
        FDProfilesNative_Check(FDRL_ProfileIsMaxed(expect table(loaded.payload)),"Maxed profile marker missing")
        string maxedSlot=GetConVarString("fd_rl_profile_slot")
        bool renamed=FDRL_RenameProfile(normalSlot,"Renamed test")
        FDProfilesNative_Check(renamed && GetConVarString("fd_rl_profile_slot")==maxedSlot,"Rename changed the active profile")
        FDProfilesNative_Check(FDRL_StoreLoad("profiles").payload.entries[0].name=="Renamed test","Renamed profile did not persist")
        FDRL_ProfileMenu()
        FDProfilesNative_Check(Hud_GetUTF8Text(Hud_GetChild(list,"Row0Name"))=="Renamed test" &&
            Hud_GetUTF8Text(Hud_GetChild(list,"Row1Name"))=="Maxed test","Profile rows do not show saved names")
        FDProfilesNative_CheckRow(list,1,"Current Profile  /  Selected")
        Hud_SetFocused(Hud_GetChild(list,"Row0"))
        FDProfilesNative_Check(FDRL_SelectedProfileSlot()==maxedSlot,"Focus changed the action target")
        FDRL_ProfileSelectRow(0)
        FDProfilesNative_CheckRow(list,0,"Selected")
        FDProfilesNative_CheckRow(list,1,"Current Profile")
        ClientCommand("jpeg fd_profiles_"+GetConVarString("fd_profiles_test_label")+"-list")
        wait 0.4
        var rowName=Hud_GetChild(list,"Row1Name")
        var continuation=Hud_GetChild(list,"Row1NameContinuation")
        string longName="WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW"
        FDProfilesNative_Check(FDRL_RenameProfile(maxedSlot,longName),"Could not save a maximum-length profile name")
        FDRL_ProfileSelectRow(1)
        FDProfilesNative_CheckRow(list,1,"Current Profile  /  Selected")
        FDProfilesNative_Check(Hud_IsVisible(continuation) && Hud_GetUTF8Text(rowName)+Hud_GetUTF8Text(continuation)==longName,
            "Profile list did not wrap and show the full name")
        FDProfilesNative_Check(Hud_GetTextWidth(rowName)<=Hud_GetWidth(rowName) &&
            Hud_GetTextWidth(continuation)<=Hud_GetWidth(continuation),"Long profile name overlaps its status")
        ClientCommand("jpeg fd_profiles_"+GetConVarString("fd_profiles_test_label")+"-long-name")
        wait 0.4
        FDProfilesNative_Check(FDRL_RenameProfile(maxedSlot,"Maxed test"),"Could not restore short profile name")
        FDRL_ProfileDrawList()
        FDProfilesNative_Check(!Hud_IsVisible(continuation),"A short name left its continuation visible")
        CloseActiveMenu()
        waitthread FDRL_CreateProfile(false,"Disposable profile")
        string disposableSlot=GetConVarString("fd_rl_profile_slot")
        waitthread FDRL_SelectProfile(normalSlot)
        FDProfilesNative_Check(FDRL_ProfilesReady() && GetConVarString("fd_rl_profile_slot")==normalSlot,"Normal profile switch failed")
        wait 0.4
        FDRL_ProfileMenu()
        FDRL_ProfileSelectRow(2)
        FDProfilesNative_Check(FDRL_SelectedProfileSlot()==disposableSlot,"Could not select the inactive profile")
        string runHead=FDRL_StoreBase("run",disposableSlot)+".head.json"
        string finish=FDRL_FinishPath("delete-test",disposableSlot)
        FDProfilesNative_Check(FDRL_StoreSave("run","delete-test",{sample=true},disposableSlot) &&
            FDRL_VerifiedWrite(finish,{schema=1,identity="delete-test"}),"Could not seed inactive profile save files")
        FDRL_ConfirmDeleteProfile()
        var dialog=GetMenu("Dialog")
        array<var> confirmButtons=GetElementsByClassname(dialog,"DialogButtonClass")
        FDProfilesNative_Check(GetActiveMenu()==dialog && Hud_IsVisible(confirmButtons[0]) && Hud_IsVisible(confirmButtons[1]),"Delete confirmation is missing")
        FDProfilesNative_Check(Hud_GetUTF8Text(GetSingleElementByClassname(dialog,"DialogMessageClass")).find("\"Disposable profile\"")!=null,
            "Delete confirmation did not name the selected inactive profile")
        ClientCommand("jpeg fd_profiles_"+GetConVarString("fd_profiles_test_label")+"-delete")
        wait 0.4
        CloseActiveMenu()
        FDProfilesNative_Check(GetActiveMenu()==list && NSDoesFileExist(runHead) && NSDoesFileExist(finish),"Dismissing confirmation changed saved files")
        waitthread FDRL_DeleteProfile(disposableSlot)
        FDProfilesNative_Check(GetConVarString("fd_rl_profile_slot")==normalSlot && !NSDoesFileExist(runHead) && !NSDoesFileExist(finish) &&
            expect bool(FDRL_StoreLoad("profile",false,disposableSlot).absent),"Deleting the inactive profile touched the loaded slot or left save files")
        waitthread FDRL_DeleteProfile(normalSlot)
        FDProfilesNative_Check(FDRL_ProfilesReady() && GetConVarString("fd_rl_profile_slot")==maxedSlot &&
            expect bool(FDRL_StoreLoad("profile",false,normalSlot).absent),"Deleting the active slot did not load the saved replacement")
        wait 0.4
        waitthread FDRL_DeleteProfile(maxedSlot)
        wait 0.8
        FDProfilesNative_Check(FDRL_ProfileNeedsChoice() && GetActiveMenu()==GetMenu("Dialog") &&
            expect bool(FDRL_StoreLoad("profile",false,maxedSlot).absent),"Deleting the last slot did not return to first-profile setup")
        FDProfilesNative_Check(Hud_IsVisible(Hud_GetChild(list,"Empty")) && !Hud_IsEnabled(Hud_GetChild(list,"Delete")) &&
            Hud_IsEnabled(Hud_GetChild(list,"Create")) && FDRL_SelectedProfileSlot()=="","Empty profile list does not offer safe actions")
        ClientCommand("jpeg fd_profiles_"+GetConVarString("fd_profiles_test_label")+"-empty")
        wait 0.3
        FDRL_CreateProfileChoice(false)
        FDProfilesNative_Check(Hud_GetUTF8Text(Hud_GetChild(nameMenu,"Name"))=="Profile 1","Last deletion did not reset the default name")
        waitthread FDRL_ProfileSubmitName()
        FDProfilesNative_Check(FDRL_ProfilesReady() && GetActiveMenu()==menu && Hud_IsVisible(menu) &&
            Hud_IsEnabled(Hud_GetChild(menu,"Start")),"Profile recreation did not restore the FD setup screen")
        waitthread FDProfilesNative_LeaveSelectionAndDelete()
        print("[FD-PROFILES-NATIVE] PASS UI: first choice, both modes, switching, deletion, recreation and FD controls")
        ClientCommand("quit")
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
    if (GetConVarBool("fd_profiles_test_pointer"))
        RunUIScript("FDProfilesNative_Quit")
}
#endif
