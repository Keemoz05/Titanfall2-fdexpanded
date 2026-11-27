untyped
globalize_all_functions

// Native Titan, weapon and faction XP use private generation caps of 99.
const int FDRL_PROFILE_ITEM_MAX_GEN = 99

bool function FDRL_ProfileSlotValid(string slot)
{
    if (slot == "legacy") return true
    if (slot.len() < 2 || slot.len() > 40 || slot.slice(0,1) != "p") return false
    for (int i=1; i<slot.len(); i++)
        if ((slot[i]<48 || slot[i]>57) && slot[i]!=95) return false
    return true
}

bool function FDRL_ProfileCatalogValid(var data)
{
    try
    {
        if (typeof data!="table" || data.schema!=1 || typeof data.active!="string" || typeof data.entries!="array" || data.entries.len()>100) return false
        table seen
        bool active = data.active=="" && data.entries.len()==0
        foreach (var row in data.entries)
        {
            if (typeof row!="table" || typeof row.slot!="string" || !FDRL_ProfileSlotValid(expect string(row.slot)) || row.slot in seen ||
                typeof row.name!="string" || row.name.len()<1 || row.name.len()>48 || typeof row.identity!="string" || row.identity.len()<1 || row.identity.len()>80 ||
                typeof row.mode!="string" || !["existing","normal","maxed"].contains(expect string(row.mode))) return false
            seen[row.slot] <- true
            if (row.slot==data.active) active=true
        }
        return active
    }
    catch(ex) { return false }
}

bool function FDRL_ProfileIsMaxed(table profile)
{
    return "creation" in profile && profile.creation=="maxed"
}

bool function FDRL_ProfileCosmeticField(string path)
{
    foreach (string part in ["Skins","Decals","CallingCards","Callsign","Executions","Prime","Suits"])
        if (path.find(part)!=null) return true
    return false
}

// The disconnected frontend has not initialized the native XP caches yet.
// Read their source tables directly, using the same total and generation cap.
int function FDRL_ProfileXPTableTotal(asset source,string column="xpPerLevel",int generations=1)
{
    var data=GetDataTable(source)
    int total=0
    int index=GetDataTableColumnByName(data,column)
    for (int row=0; row<GetDatatableRowCount(data); row++)
        total+=GetDataTableInt(data,row,index)
    return total*generations
}

// Used once for a newly created profile, and by its frontend before first play.
// Never read the last connected player's statistics when making another profile.
table function FDRL_FreshProgression(bool maxed)
{
    table values
    foreach (string path in FDRL_ProgressionPaths())
    {
        string kind=FDRL_ProfileFieldType(path)
        var value=kind=="float" ? 0.0 : kind=="bool" ? false : kind=="string" ? "" : 0
        if (kind=="int" && (maxed || FDRL_ProfileCosmeticField(path)) && path.find("unlocked")!=null) value=-1
        values[path] <- value
    }
    values.gen=maxed ? MAX_GEN : 1
    values.credits=20
    values.netWorth=20
    values.unlockedTitanChassis=127
    if (!maxed) return values
    values.xp=FDRL_ProfileXPTableTotal($"datatable/xp_per_player_level.rpak")
    int titanXP=FDRL_ProfileXPTableTotal($"datatable/xp_per_titan_level.rpak","xpPerLevel",FDRL_PROFILE_ITEM_MAX_GEN)
    int aegisXP=FDRL_ProfileXPTableTotal($"datatable/xp_per_fd_titan_level.rpak")
    int aegisLevel=GetDatatableRowCount(GetDataTable($"datatable/xp_per_fd_titan_level.rpak"))
    foreach (string type in ["ion","scorch","northstar","ronin","tone","legion","vanguard"])
    {
        values["titanXP["+type+"]"]=titanXP
        values["fdTitanXP["+type+"]"]=aegisXP
        values["titanFDUnlockPoints["+type+"]"]=aegisLevel-1
    }
    int factionXP=FDRL_ProfileXPTableTotal($"datatable/xp_per_faction_level.rpak","xpPerLevel",FDRL_PROFILE_ITEM_MAX_GEN)
    foreach (string faction in ["faction_apex","faction_64","faction_vinson","faction_marauder","faction_aces","faction_ares","faction_marvin"])
        values["factionXP["+faction+"]"]=factionXP
    var weapons=GetDataTable($"datatable/pilot_weapons.rpak")
    for (int row=0; row<GetDatatableRowCount(weapons); row++)
    {
        string type=GetDataTableString(weapons,row,GetDataTableColumnByName(weapons,"type"))
        if (!["PILOT_PRIMARY","PILOT_SECONDARY"].contains(type)) continue
        string path="pilotWeapons["+row+"].weaponXP"
        string column=GetDataTableString(weapons,row,GetDataTableColumnByName(weapons,"xpPerLevelType"))
        if (path in values) values[path]=FDRL_ProfileXPTableTotal($"datatable/xp_per_weapon_level.rpak",column,FDRL_PROFILE_ITEM_MAX_GEN)
    }
    values["fdStats.highestTitanFDLevel"]=aegisLevel
    return values
}

table function FDRL_NewLocalProfile(string identity, bool maxed)
{
    table profile=FDRL_EmptyProfile(identity)
    profile.creation <- maxed ? "maxed" : "normal"
    if (maxed)
    {
        int aegisXP=FDRL_ProfileXPTableTotal($"datatable/xp_per_fd_titan_level.rpak")
        int titanXP=FDRL_ProfileXPTableTotal($"datatable/xp_per_titan_level.rpak","xpPerLevel",FDRL_PROFILE_ITEM_MAX_GEN)
        foreach (string type in FDRL_TYPES) profile.aegis[type]=aegisXP
        profile.customXP["#DEFAULT_TITAN_1"] <- titanXP
        profile.customXP["#DEFAULT_TITAN_6"] <- titanXP
    }
    return profile
}

#if UI
const int FDRL_PROFILES_PER_PAGE = 6
struct
{
    table catalog = {schema=1,active="",entries=[]}
    bool ready=false
    bool busy=false
    string error=""
    var menu
    var nameMenu
    int selected=0
    int page=0
    bool renaming=false
    bool maxed=false
    string draft=""
    table<var,void functionref(var)> actions
    var pressedMenu
    var pressedButton
    int pressedKey=-1
    int inputRevision=0
    bool inputReady=false
} fdrlProfileSlots

bool function FDRL_ProfilesReady() { return fdrlProfileSlots.ready && fdrlProfileSlots.catalog.active!="" && !fdrlProfileSlots.busy && fdrlProfileSlots.error=="" }
bool function FDRL_ProfileNeedsChoice() { return fdrlProfileSlots.ready && !fdrlProfileSlots.catalog.entries.len() }
bool function FDRL_ProfileChanging() { return fdrlProfileSlots.busy }
string function FDRL_ProfileSelectionError() { return fdrlProfileSlots.error }
string function FDRL_ProfileSelectionName()
{
    foreach (var row in fdrlProfileSlots.catalog.entries)
        if (row.slot==fdrlProfileSlots.catalog.active) return expect string(row.name)
    return "Choose a profile"
}

bool function FDRL_ProfilesInitialize()
{
    if (fdrlProfileSlots.ready) return true
    table stored=FDRL_StoreLoad("profiles")
    if (!stored.ok) { fdrlProfileSlots.error="Could not read your profiles. Your saved files were kept."; return false }
    if (stored.absent)
    {
        // Adopt the existing files in place, including their run and finish markers.
        table legacy=FDRL_StoreLoad("profile",false,"legacy")
        if (!legacy.ok) { fdrlProfileSlots.error="Could not read your existing progress. Your saved files were kept."; return false }
        table catalog={schema=1,active="",entries=[]}
        if (!legacy.absent)
        {
            catalog.active="legacy"
            catalog.entries.append({slot="legacy",name="Profile 1",identity=legacy.identity,mode="existing"})
        }
        if (!FDRL_StoreSave("profiles","local_profiles",catalog)) { fdrlProfileSlots.error="Could not save the profile list. Your saved files were kept."; return false }
        stored.payload=catalog
    }
    fdrlProfileSlots.catalog=expect table(stored.payload)
    SetConVarString("fd_rl_profile_slot",expect string(stored.payload.active))
    fdrlProfileSlots.ready=true
    return true
}

bool function FDRL_ProfileMenuAvailable()
{
    return !IsConnected() && !GetConVarBool("fd_solo_active") && !FDSolo_ProfileSelectionBusy() && !fdrlProfileSlots.busy && !FDRL_LobbySavePending() && !FDRL_LobbyApplying() && !FDRL_StorageBusy()
}

void function FDRL_FirstProfileChoice()
{
    wait 0.5
    if (!fdrlProfileSlots.ready || fdrlProfileSlots.catalog.entries.len() || IsConnected() || GetActiveMenu()==fdrlProfileSlots.nameMenu) return
    FDRL_CreateProfileDialog(true)
}

void function FDRL_CreateProfileDialog(bool first=false)
{
    if (!FDRL_ProfileMenuAvailable() || IsDialog(GetActiveMenu())) return
    DialogData data
    data.header=first ? "CHOOSE YOUR FIRST PROFILE" : "CREATE NEW PROFILE"
    string normal="Earn levels and unlock equipment as you play."
    string maxed="Start with permanent levels and equipment unlocked. Earn run upgrades during play."
    data.message=fdrlProfileSlots.maxed?maxed:normal
    data.forceChoice=first
    AddDialogButton(data,"Normal Progression",void function() { thread FDRL_ProfileModeConfirmed(false) },normal,!fdrlProfileSlots.maxed)
    AddDialogButton(data,"Fully Maxed",void function() { thread FDRL_ProfileModeConfirmed(true) },maxed,fdrlProfileSlots.maxed)
    if (!first) AddDialogButton(data,"#CANCEL",FDRL_ProfileOpenInput)
    OpenDialog(data)
}

void function FDRL_ProfileModeConfirmed(bool maxed)
{
    var origin=GetTopNonDialogMenu()
    // Let the native dialog finish its click before opening the name form.
    WaitFrame()
    if(GetActiveMenu()==origin) FDRL_CreateProfileChoice(maxed)
}

void function FDRL_CreateProfileChoice(bool maxed)
{
    if (IsDialog(GetActiveMenu())) CloseActiveMenu()
    fdrlProfileSlots.maxed=maxed
    fdrlProfileSlots.renaming=false
    if(fdrlProfileSlots.draft=="") fdrlProfileSlots.draft=FDRL_DefaultProfileName()
    AdvanceMenu(fdrlProfileSlots.nameMenu)
}

string function FDRL_DefaultProfileName() { return "Profile "+(fdrlProfileSlots.catalog.entries.len()+1) }

string function FDRL_ProfileCleanName(string name)
{
    int start=0, end=name.len()
    while(start<end && " \t\r\n".find(name.slice(start,start+1))!=null) start++
    while(end>start && " \t\r\n".find(name.slice(end-1,end))!=null) end--
    return name.slice(start,end)
}

bool function FDRL_ProfileNameValid(string name)
{
    return name.len()>0 && name.len()<=48 && name.find("\r")==null && name.find("\n")==null && name.find("\t")==null
}

void function FDRL_ProfileMenu()
{
    if (!FDRL_ProfileMenuAvailable() || !fdrlProfileSlots.ready) return
    if (!fdrlProfileSlots.catalog.entries.len()) { FDRL_CreateProfileDialog(true); return }
    foreach(int index,var row in fdrlProfileSlots.catalog.entries)
        if(row.slot==fdrlProfileSlots.catalog.active) fdrlProfileSlots.selected=index
    fdrlProfileSlots.page=fdrlProfileSlots.selected/FDRL_PROFILES_PER_PAGE
    AdvanceMenu(fdrlProfileSlots.menu)
}

void function FDRL_ProfileMenuError(string message,bool affectsSelection=true)
{
    if(affectsSelection) fdrlProfileSlots.error=message
    if(GetActiveMenu()==fdrlProfileSlots.menu) FDRL_ProfileDrawList()
    DialogData data
    data.header="PROFILE COULD NOT BE LOADED"
    data.message=message+" Your saved files were kept."
    AddDialogButton(data,"#OK",FDRL_ProfileOpenInput)
    OpenDialog(data)
}

void function FDRL_CreateProfile(bool maxed,string name="",bool fromMenu=false)
{
    if (!FDRL_ProfileMenuAvailable() || !fdrlProfileSlots.ready || fdrlProfileSlots.catalog.entries.len()>=100) return
    fdrlProfileSlots.busy=true
    OnThreadEnd(void function() { fdrlProfileSlots.busy=false })
    bool created=false
    try
    {
        name=FDRL_ProfileCleanName(name)
        if(name=="" && !fromMenu) name=FDRL_DefaultProfileName()
        if(!FDRL_ProfileNameValid(name)) throw "Enter a valid profile name."
        string slot="p"+RandomIntRange(1,1000000000)+"_"+RandomIntRange(1,1000000000)
        table existing=FDRL_StoreLoad("profile",false,slot)
        table run=FDRL_StoreLoad("run",true,slot)
        if (!existing.ok || !existing.absent || !run.ok || !run.absent) throw "Could not create a new save slot. Try again."
        table profile=FDRL_NewLocalProfile("profile_"+slot,maxed)
        if (!FDRL_StoreSave("profile",expect string(profile.identity),profile,slot)) throw "Could not save the new profile."
        table catalog=DecodeJSON(EncodeJSON(fdrlProfileSlots.catalog),true)
        catalog.entries.append({slot=slot,name=name,identity=profile.identity,mode=maxed ? "maxed" : "normal"})
        catalog.active=slot
        if (!FDRL_StoreSave("profiles","local_profiles",catalog)) throw "Could not save the profile list."
        fdrlProfileSlots.catalog=catalog
        created=true
        waitthread FDRL_ActivateProfile(slot,profile)
        if(fromMenu) FDRL_ProfileReturn()
    }
    catch(ex)
    {
        if(created)
        {
            fdrlProfileSlots.error=string(ex)
            FDSolo_ProfileChanged()
            if(fromMenu) FDRL_ProfileReturn()
            FDRL_ProfileMenuError("Your new profile was saved. Open Profiles and choose Load Profile to try again.")
        }
        else if(fromMenu) FDRL_ProfileNameError(string(ex))
        else FDRL_ProfileMenuError(string(ex),false)
    }
}

void function FDRL_SelectProfile(string slot,bool fromMenu=false)
{
    if (!FDRL_ProfileMenuAvailable()) return
    fdrlProfileSlots.busy=true
    OnThreadEnd(void function() { fdrlProfileSlots.busy=false })
    try
    {
        var entry=null
        foreach (var row in fdrlProfileSlots.catalog.entries) if (row.slot==slot) entry=row
        if (entry==null) throw "This profile is not in the profile list."
        table loaded=FDRL_StoreLoad("profile",false,slot)
        if (!loaded.ok || loaded.absent || loaded.identity!=entry.identity) throw "Could not read the selected profile."
        table run=FDRL_StoreLoad("run",true,slot)
        if (!run.ok) throw "Could not read this profile's saved run."
        table catalog=DecodeJSON(EncodeJSON(fdrlProfileSlots.catalog),true)
        catalog.active=slot
        if (!FDRL_StoreSave("profiles","local_profiles",catalog)) throw "Could not save the selected profile."
        fdrlProfileSlots.catalog=catalog
        waitthread FDRL_ActivateProfile(slot,expect table(loaded.payload))
        if(fromMenu) FDRL_ProfileReturn()
    }
    catch(ex) { FDRL_ProfileMenuError(string(ex),!fromMenu || fdrlProfileSlots.catalog.active==slot) }
}

bool function FDRL_RenameProfile(string slot,string name)
{
    name=FDRL_ProfileCleanName(name)
    if(!FDRL_ProfileMenuAvailable() || !fdrlProfileSlots.ready || !FDRL_ProfileNameValid(name)) return false
    table catalog=DecodeJSON(EncodeJSON(fdrlProfileSlots.catalog),true)
    foreach(var row in catalog.entries)
    {
        if(row.slot!=slot) continue
        if(row.name==name) return true
        fdrlProfileSlots.busy=true
        row.name=name
        bool saved=false
        try { saved=FDRL_StoreSave("profiles","local_profiles",catalog) }
        catch(ex) { print("[FDRL] Profile rename failed: "+ex) }
        if(saved) fdrlProfileSlots.catalog=catalog
        fdrlProfileSlots.busy=false
        return saved
    }
    return false
}

void function FDRL_ConfirmDeleteProfile()
{
    if(GetActiveMenu()!=fdrlProfileSlots.menu || !FDRL_ProfileMenuAvailable() || FDRL_SelectedProfileSlot()=="") return
    var row=fdrlProfileSlots.catalog.entries[fdrlProfileSlots.selected]
    string slot=expect string(row.slot)
    DialogData data
    data.header="DELETE PROFILE?"
    data.message="Delete \""+row.name+"\"? Its progress, loadouts, and saved run will be removed."
    AddDialogButton(data,"#CANCEL",FDRL_ProfileOpenInput,"",true)
    AddDialogButton(data,"Delete",void function() : (slot) { thread FDRL_DeleteProfile(slot) })
    OpenDialog(data)
}

void function FDRL_DeleteProfile(string slot)
{
    WaitFrame()
    if(GetActiveMenu()!=fdrlProfileSlots.menu || !FDRL_ProfileMenuAvailable() || !fdrlProfileSlots.ready) return
    fdrlProfileSlots.busy=true
    OnThreadEnd(void function() { fdrlProfileSlots.busy=false })
    array<var> entries
    int index=-1
    foreach(var row in fdrlProfileSlots.catalog.entries)
    {
        if(row.slot==slot) index=entries.len()
        else entries.append(row)
    }
    if(index<0) return
    table catalog={schema=1,active=fdrlProfileSlots.catalog.active,entries=entries}
    bool switching=catalog.active==slot
    int next=minint(index,entries.len()-1)
    table replacement={}
    try
    {
        if(switching)
        {
            catalog.active=next<0?"":catalog.entries[next].slot
            if(next>=0)
            {
                var row=catalog.entries[next]
                table loaded=FDRL_StoreLoad("profile",false,expect string(row.slot))
                if(!loaded.ok || loaded.absent || loaded.identity!=row.identity || !FDRL_StoreLoad("run",true,expect string(row.slot)).ok)
                    throw "Could not read the next profile."
                replacement=expect table(loaded.payload)
            }
        }
        if(!FDRL_StoreSave("profiles","local_profiles",catalog)) throw "Could not update the profile list."
        fdrlProfileSlots.catalog=catalog
    }
    catch(ex) { FDRL_ProfileDeleteMessage("Profile could not be deleted",string(ex)); return }

    // Commit to both catalog banks before removing save files. Recovery must
    // never re-list a slot whose records have already been removed.
    bool cleaned=false
    try { cleaned=FDRL_StoreSave("profiles","local_profiles",catalog) && FDRL_RemoveProfileFiles(slot) }
    catch(cleanupError) { print("[FDRL] Profile cleanup failed: "+cleanupError) }

    string loadError=""
    if(switching)
    {
        try
        {
            if(next>=0) waitthread FDRL_ActivateProfile(expect string(catalog.active),replacement)
            else waitthread FDRL_ActivateProfile("",FDRL_EmptyProfile("lobby_defaults"))
        }
        catch(activationError)
        {
            loadError=string(activationError)
            fdrlProfileSlots.error=loadError
            FDSolo_ProfileChanged()
        }
    }
    if(GetActiveMenu()==fdrlProfileSlots.menu)
    {
        fdrlProfileSlots.selected=maxint(next,0)
        fdrlProfileSlots.page=fdrlProfileSlots.selected/FDRL_PROFILES_PER_PAGE
        FDRL_ProfileDrawList()
        FDRL_ProfileFocusRow()
    }
    if(next<0)
    {
        fdrlProfileSlots.draft=""
        fdrlProfileSlots.maxed=false
    }
    string warning=cleaned?"":"Some save files could not be cleared."
    if(loadError!="") warning+=(warning==""?"":"\n")+"Could not load the profile settings. "+loadError
    if(warning!="") FDRL_ProfileDeleteMessage("Profile removed",warning)
    else if(next<0) thread FDRL_FirstProfileChoice()
}

void function FDRL_ProfileDeleteMessage(string title,string message)
{
    DialogData data
    data.header=title
    data.message=message
    AddDialogButton(data,"#OK",void function()
    {
        FDRL_ProfileOpenInput()
        if(FDRL_ProfileNeedsChoice()) thread FDRL_FirstProfileChoice()
    })
    OpenDialog(data)
}

void function FDRL_ActivateProfile(string slot,table profile)
{
    SetConVarString("fd_rl_profile_slot",slot)
    fdrlProfileSlots.error=""
    waitthread FDRL_ApplySelectedProfile(profile)
    FDSolo_ProfileChanged()
}

void function FDRL_ProfileAddMenus()
{
    AddMenu("FDRLProfilesMenu",$"resource/ui/menus/fd_rl_profiles.menu",FDRL_ProfileInitMenu)
    AddMenu("FDRLProfileNameMenu",$"resource/ui/menus/fd_rl_profile_name.menu",FDRL_ProfileInitNameMenu)
}

void function FDRL_ProfileBindAction(var button,void functionref(var) callback)
{
    fdrlProfileSlots.actions[button] <- callback
}

var function FDRL_ProfileInputTarget(var menu,int key)
{
    if(menu==null || (menu!=fdrlProfileSlots.menu && menu!=fdrlProfileSlots.nameMenu)) return null
    if(key!=MOUSE_LEFT)
    {
        var focus=GetFocus()
        return focus!=null && focus in fdrlProfileSlots.actions && Hud_GetParent(focus)==menu && Hud_IsVisible(focus) && Hud_IsEnabled(focus)?focus:null
    }
    vector ornull cursor=NSGetCursorPosition()
    if(cursor==null) return null
    foreach(var button,void functionref(var) callback in fdrlProfileSlots.actions)
        if(Hud_GetParent(button)==menu && Hud_IsVisible(button) && Hud_IsEnabled(button) && FDRL_CatalogPointInside(button,expect vector(cursor))) return button
    return null
}

void function FDRL_ProfileInputPressed(int key)
{
    if(fdrlProfileSlots.pressedKey!=-1 || !fdrlProfileSlots.inputReady) return
    var menu=GetActiveMenu()
    var button=FDRL_ProfileInputTarget(menu,key)
    if(button==null) return
    fdrlProfileSlots.pressedMenu=menu
    fdrlProfileSlots.pressedButton=button
    fdrlProfileSlots.pressedKey=key
    if(key==MOUSE_LEFT) Hud_SetFocused(button)
}

void function FDRL_ProfileInputReleased(int key)
{
    if(key!=fdrlProfileSlots.pressedKey) return
    var menu=fdrlProfileSlots.pressedMenu
    var button=fdrlProfileSlots.pressedButton
    FDRL_ProfileClearPress()
    if(menu!=GetActiveMenu() || button!=FDRL_ProfileInputTarget(menu,key)) return
    // Finish the input event before an action can open another screen under it.
    thread FDRL_ProfileRunAction(menu,button,fdrlProfileSlots.inputRevision)
}

void function FDRL_ProfileClearPress()
{
    fdrlProfileSlots.pressedKey=-1
    fdrlProfileSlots.pressedMenu=null
    fdrlProfileSlots.pressedButton=null
}

void function FDRL_ProfileRunAction(var menu,var button,int revision)
{
    WaitFrame()
    if(menu!=GetActiveMenu() || revision!=fdrlProfileSlots.inputRevision || !Hud_IsEnabled(button)) return
    void functionref(var) action=fdrlProfileSlots.actions[button]
    action(button)
}

void function FDRL_ProfileOpenInput()
{
    FDRL_ProfileClearPress()
    fdrlProfileSlots.inputReady=false
    thread FDRL_ProfileArmInput(++fdrlProfileSlots.inputRevision)
}

void function FDRL_ProfileArmInput(int revision)
{
    WaitFrame()
    while(revision==fdrlProfileSlots.inputRevision && (InputIsButtonDown(MOUSE_LEFT) || InputIsButtonDown(KEY_ENTER) || InputIsButtonDown(BUTTON_A))) WaitFrame()
    if(revision==fdrlProfileSlots.inputRevision) fdrlProfileSlots.inputReady=true
}

void function FDRL_ProfileInitAction(var menu,string id)
{
    var button=Hud_GetChild(menu,id)
    Hud_SetAlpha(button,255)
    RuiSetBool(Hud_GetRui(button),"isVisible",false)
    AddButtonEventHandler(button,UIE_GET_FOCUS,void function(var unused) : (menu,id) { FDRL_ProfilePaintAction(menu,id,true) })
    AddButtonEventHandler(button,UIE_LOSE_FOCUS,void function(var unused) : (menu,id) { FDRL_ProfilePaintAction(menu,id,false) })
}

void function FDRL_ProfilePaintAction(var menu,string id,bool focused)
{
    bool enabled=Hud_IsEnabled(Hud_GetChild(menu,id))
    bool primary=enabled && (id=="Load" || id=="Save")
    bool danger=enabled && id=="Delete"
    bool highlight=enabled && focused
    FDRL_PanelTint(menu,id+"Border",highlight?<0.85,0.9,0.92>:danger?<0.52,0.14,0.11>:primary?<0.27,0.34,0.38>:<0.12,0.12,0.12>,1.0)
    FDRL_PanelTint(menu,id+"Fill",danger?<0.12,0.025,0.019>:primary?<0.06,0.085,0.10>:highlight?<0.10,0.11,0.12>:<0.035,0.035,0.035>,0.99)
    int shade=enabled?245:135
    Hud_SetColor(Hud_GetChild(menu,id+"Text"),danger?255:shade,danger?208:shade,danger?201:shade,255)
}

void function FDRL_ProfileAction(var menu,string id,string text,float x,float y,float width,float height,bool visible,bool enabled)
{
    foreach(string suffix in ["","Border","Fill","Text"]) Hud_SetVisible(Hud_GetChild(menu,id+suffix),visible)
    var button=Hud_GetChild(menu,id)
    Hud_SetEnabled(button,enabled)
    if(!visible) return
    foreach(string suffix in ["","Border","Text"]) FDRL_UIRect(Hud_GetChild(menu,id+suffix),x,y,width,height)
    float s=Hud_GetHeight(menu)/1080.0
    FDRL_UIRect(Hud_GetChild(menu,id+"Fill"),x+s,y+s,width-2*s,height-2*s)
    Hud_SetText(Hud_GetChild(menu,id+"Text"),text)
    FDRL_ProfilePaintAction(menu,id,GetFocus()==button)
}

void function FDRL_ProfileLabel(var menu,string id,string text)
{
    var label=Hud_GetChild(menu,id)
    Hud_SetUTF8Text(label,text)
    Hud_SetVisible(label,text!="")
}

void function FDRL_ProfileRowName(var menu,string id,string name,float x,float y,float width,float height)
{
    var label=Hud_GetChild(menu,id+"Name")
    var continuation=Hud_GetChild(menu,id+"NameContinuation")
    // Two lines of up to half the 48-byte limit leave room for the
    // status even with wide glyphs. Keep UTF-8 characters whole.
    int splitAt=minint(name.len(),24)
    bool wrapped=splitAt<name.len()
    if(wrapped)
        while((name[splitAt] & 0xc0)==0x80) splitAt--
    float lineHeight=wrapped?height*0.5:height
    FDRL_UIRect(label,x,y,width,lineHeight)
    Hud_SetUTF8Text(label,name.slice(0,splitAt))
    Hud_SetUTF8Text(continuation,name.slice(splitAt))
    Hud_SetVisible(continuation,wrapped)
    if(!wrapped) return
    FDRL_UIRect(continuation,x,y+lineHeight,width,lineHeight)
}

void function FDRL_ProfileInitMenu()
{
    var menu=GetMenu("FDRLProfilesMenu")
    fdrlProfileSlots.menu=menu
    // The custom button art can miss native clicks. Use the same panel bounds
    // for pointer input as the shop, and the native focus for keyboard/controller.
    foreach(int key in [MOUSE_LEFT,KEY_ENTER,BUTTON_A])
    {
        RegisterButtonPressedCallback(key,void function(var unused) : (key) { FDRL_ProfileInputPressed(key) })
        RegisterButtonReleasedCallback(key,void function(var unused) : (key) { FDRL_ProfileInputReleased(key) })
    }
    for(int i=0;i<FDRL_PROFILES_PER_PAGE;i++)
    {
        int row=i
        var button=Hud_GetChild(menu,"Row"+i)
        RuiSetBool(Hud_GetRui(button),"isVisible",false)
        AddButtonEventHandler(button,UIE_GET_FOCUS,void function(var unused) : (row) { FDRL_ProfilePaintRow(row,true) })
        AddButtonEventHandler(button,UIE_LOSE_FOCUS,void function(var unused) : (row) { FDRL_ProfilePaintRow(row,false) })
        FDRL_ProfileBindAction(button,void function(var unused) : (row) { FDRL_ProfileSelectRow(row) })
    }
    foreach(string id in ["Previous","Next","Load","Rename","Create","Delete","Back"]) FDRL_ProfileInitAction(menu,id)
    FDRL_ProfileBindAction(Hud_GetChild(menu,"Previous"),void function(var unused) { FDRL_ProfilePage(-1) })
    FDRL_ProfileBindAction(Hud_GetChild(menu,"Next"),void function(var unused) { FDRL_ProfilePage(1) })
    FDRL_ProfileBindAction(Hud_GetChild(menu,"Load"),void function(var unused)
    {
        if(!FDRL_ProfileMenuAvailable()) return
        string slot=FDRL_SelectedProfileSlot()
        if(slot=="") return
        if(slot==fdrlProfileSlots.catalog.active && fdrlProfileSlots.error=="") FDRL_ProfileBack()
        else thread FDRL_SelectProfile(slot,true)
    })
    FDRL_ProfileBindAction(Hud_GetChild(menu,"Rename"),void function(var unused)
    {
        if(!FDRL_ProfileMenuAvailable() || FDRL_SelectedProfileSlot()=="") return
        fdrlProfileSlots.renaming=true
        fdrlProfileSlots.draft=expect string(fdrlProfileSlots.catalog.entries[fdrlProfileSlots.selected].name)
        AdvanceMenu(fdrlProfileSlots.nameMenu)
    })
    FDRL_ProfileBindAction(Hud_GetChild(menu,"Create"),void function(var unused)
    {
        if(fdrlProfileSlots.catalog.entries.len()>=100) return
        fdrlProfileSlots.maxed=false
        fdrlProfileSlots.draft=""
        FDRL_CreateProfileDialog(!fdrlProfileSlots.catalog.entries.len())
    })
    FDRL_ProfileBindAction(Hud_GetChild(menu,"Back"),void function(var unused) { FDRL_ProfileBack() })
    FDRL_ProfileBindAction(Hud_GetChild(menu,"Delete"),void function(var unused) { FDRL_ConfirmDeleteProfile() })
    AddMenuEventHandler(menu,eUIEvent.MENU_NAVIGATE_BACK,FDRL_ProfileBack)
    AddMenuEventHandler(menu,eUIEvent.MENU_OPEN,void function()
    {
        FDRL_ProfileOpenInput()
        FDRL_ProfileDrawList()
        FDRL_ProfileFocusRow()
    })
}

void function FDRL_ProfileSelectRow(int row)
{
    int index=fdrlProfileSlots.page*FDRL_PROFILES_PER_PAGE+row
    if(!FDRL_ProfileMenuAvailable() || row<0 || row>=FDRL_PROFILES_PER_PAGE || index>=fdrlProfileSlots.catalog.entries.len() || index==fdrlProfileSlots.selected) return
    fdrlProfileSlots.selected=index
    FDRL_ProfileDrawList()
}

string function FDRL_SelectedProfileSlot()
{
    if(fdrlProfileSlots.selected>=fdrlProfileSlots.catalog.entries.len()) return ""
    return expect string(fdrlProfileSlots.catalog.entries[fdrlProfileSlots.selected].slot)
}

void function FDRL_ProfileFocusRow()
{
    int row=fdrlProfileSlots.selected%FDRL_PROFILES_PER_PAGE
    Hud_SetFocused(Hud_GetChild(fdrlProfileSlots.menu,FDRL_SelectedProfileSlot()==""?"Create":"Row"+row))
}

void function FDRL_ProfilePage(int change)
{
    if(!FDRL_ProfileMenuAvailable()) return
    int first=(fdrlProfileSlots.page+change)*FDRL_PROFILES_PER_PAGE
    if(first<0 || first>=fdrlProfileSlots.catalog.entries.len()) return
    fdrlProfileSlots.page+=change
    fdrlProfileSlots.selected=first
    FDRL_ProfileDrawList()
    FDRL_ProfileFocusRow()
}

void function FDRL_ProfilePaintRow(int row,bool focused)
{
    int index=fdrlProfileSlots.page*FDRL_PROFILES_PER_PAGE+row
    if(index>=fdrlProfileSlots.catalog.entries.len()) return
    var menu=fdrlProfileSlots.menu
    bool active=fdrlProfileSlots.catalog.entries[index].slot==fdrlProfileSlots.catalog.active
    bool selected=index==fdrlProfileSlots.selected
    string id="Row"+row
    var button=Hud_GetChild(menu,id)
    float inset=(focused?4.0:2.0)*Hud_GetHeight(menu)/1080.0
    FDRL_UIRect(Hud_GetChild(menu,id+"Fill"),Hud_GetX(button)+inset,Hud_GetY(button)+inset,
        Hud_GetWidth(button)-2*inset,Hud_GetHeight(button)-2*inset)
    FDRL_PanelTint(menu,id+"Border",active?<1.0,0.48,0.025>:focused?<0.85,0.9,0.92>:<0.10,0.10,0.10>,1.0)
    FDRL_PanelTint(menu,id+"Fill",selected?<0.03,0.12,0.16>:<0.023,0.023,0.023>,1.0)
    FDRL_ProfileLabel(menu,id+"Status",selected?(active?"Current Profile  /  Selected":"Selected"):active?"Current Profile":"")
    Hud_SetColor(Hud_GetChild(menu,id+"Status"),selected?170:255,selected?235:195,selected?255:105,255)
}

void function FDRL_ProfileDrawList()
{
    var menu=fdrlProfileSlots.menu
    float s=Hud_GetHeight(menu)/1080.0
    float width=min(1100*s,Hud_GetWidth(menu)-80*s)
    float x=(Hud_GetWidth(menu)-width)*0.5
    int total=expect int(fdrlProfileSlots.catalog.entries.len())
    int slots=maxint(1,minint(FDRL_PROFILES_PER_PAGE,total))
    bool paged=total>FDRL_PROFILES_PER_PAGE
    float pageY=(96+slots*78)*s
    float actionY=pageY+(paged?72:14)*s
    float height=actionY+90*s
    float y=(Hud_GetHeight(menu)-height)*0.5
    FDRL_UIRect(Hud_GetChild(menu,"Panel"),x-28*s,y-20*s,width+56*s,height+20*s)
    Hud_SetVisible(Hud_GetChild(menu,"Panel"),true)
    FDRL_PanelTint(menu,"Panel",<0.008,0.008,0.008>,0.97)
    FDRL_UIRect(Hud_GetChild(menu,"Title"),x,y,width,80*s)
    FDRL_ProfileLabel(menu,"Title","PROFILES")
    FDRL_UIRect(Hud_GetChild(menu,"Empty"),x,y+96*s,width,68*s)
    FDRL_ProfileLabel(menu,"Empty",total==0?"No profiles. Create a new profile to play.":"")
    int start=fdrlProfileSlots.page*FDRL_PROFILES_PER_PAGE
    int count=minint(FDRL_PROFILES_PER_PAGE,total-start)
    array<var> rows
    for(int i=0;i<FDRL_PROFILES_PER_PAGE;i++)
    {
        string id="Row"+i
        float top=y+(96+i*78)*s
        var button=Hud_GetChild(menu,id)
        bool visible=i<count
        foreach(string suffix in ["","Border","Fill","Name","Status"]) Hud_SetVisible(Hud_GetChild(menu,id+suffix),visible)
        Hud_SetEnabled(button,visible)
        if(!visible)
        {
            Hud_SetVisible(Hud_GetChild(menu,id+"NameContinuation"),false)
            continue
        }
        FDRL_UIRect(button,x,top,width,68*s)
        FDRL_UIRect(Hud_GetChild(menu,id+"Border"),x,top,width,68*s)
        float statusWidth=310*s
        float statusX=x+width-20*s-statusWidth
        FDRL_UIRect(Hud_GetChild(menu,id+"Status"),statusX,top+2*s,statusWidth,64*s)
        FDRL_ProfileRowName(menu,id,expect string(fdrlProfileSlots.catalog.entries[start+i].name),
            x+20*s,top+2*s,width-statusWidth-56*s,64*s)
        FDRL_ProfilePaintRow(i,GetFocus()==button)
        rows.append(button)
    }
    FDRL_UIRect(Hud_GetChild(menu,"Page"),x+205*s,y+pageY,width-410*s,54*s)
    FDRL_ProfileLabel(menu,"Page",paged?"Page "+(fdrlProfileSlots.page+1)+" / "+int(ceil(float(total)/FDRL_PROFILES_PER_PAGE)):"")
    var previous=Hud_GetChild(menu,"Previous")
    var next=Hud_GetChild(menu,"Next")
    FDRL_ProfileAction(menu,"Previous","Previous",x,y+pageY,184*s,54*s,start>0,start>0)
    FDRL_ProfileAction(menu,"Next","Next",x+width-184*s,y+pageY,184*s,54*s,start+count<total,start+count<total)
    if(start>0) rows.append(previous)
    if(start+count<total) rows.append(next)
    array<var> actions
    array<string> labels=["Load Profile","Rename","Create New Profile","Delete","Back"]
    array<float> widths=[0.23,0.16,0.29,0.16,0.16]
    float left=x
    foreach(int index,string id in ["Load","Rename","Create","Delete","Back"])
    {
        var button=Hud_GetChild(menu,id)
        float w=(width-32*s)*widths[index]
        bool enabled=id=="Create"?total<100:id=="Back" || total>0
        FDRL_ProfileAction(menu,id,labels[index],left,y+actionY,w,64*s,true,enabled)
        if(enabled) actions.append(button)
        left+=w+8*s
    }
    SetNavLeftRight(actions)
    if(!rows.len()) return
    SetNavUpDown(rows,false)
    Hud_SetNavDown(rows.top(),actions[0])
    foreach(var button in actions) Hud_SetNavUp(button,rows.top())
}

void function FDRL_ProfileInitNameMenu()
{
    var menu=GetMenu("FDRLProfileNameMenu")
    fdrlProfileSlots.nameMenu=menu
    foreach(string id in ["Save","Back","Cancel"]) FDRL_ProfileInitAction(menu,id)
    FDRL_ProfileBindAction(Hud_GetChild(menu,"Save"),void function(var unused) { thread FDRL_ProfileSubmitName() })
    FDRL_ProfileBindAction(Hud_GetChild(menu,"Back"),void function(var unused) { FDRL_ProfileNameBack() })
    FDRL_ProfileBindAction(Hud_GetChild(menu,"Cancel"),void function(var unused) { FDRL_ProfileBack() })
    AddMenuEventHandler(menu,eUIEvent.MENU_NAVIGATE_BACK,FDRL_ProfileNameBack)
    AddMenuEventHandler(menu,eUIEvent.MENU_OPEN,FDRL_ProfileDrawName)
}

void function FDRL_ProfileDrawName()
{
    var menu=fdrlProfileSlots.nameMenu
    FDRL_ProfileOpenInput()
    bool rename=fdrlProfileSlots.renaming
    bool canCancel=fdrlProfileSlots.catalog.entries.len()>0
    float s=Hud_GetHeight(menu)/1080.0
    float width=min(920*s,Hud_GetWidth(menu)-80*s)
    float x=(Hud_GetWidth(menu)-width)*0.5
    float y=(Hud_GetHeight(menu)-360*s)*0.5
    FDRL_UIRect(Hud_GetChild(menu,"Panel"),x-28*s,y-20*s,width+56*s,400*s)
    Hud_SetVisible(Hud_GetChild(menu,"Panel"),true)
    FDRL_PanelTint(menu,"Panel",<0.008,0.008,0.008>,0.97)
    FDRL_UIRect(Hud_GetChild(menu,"Title"),x,y,width,82*s)
    FDRL_UIRect(Hud_GetChild(menu,"Mode"),x,y+84*s,width,46*s)
    FDRL_UIRect(Hud_GetChild(menu,"Error"),x,y+213*s,width,58*s)
    FDRL_ProfileLabel(menu,"Title",rename?"RENAME PROFILE":"NAME YOUR PROFILE")
    FDRL_ProfileLabel(menu,"Mode",rename?"":fdrlProfileSlots.maxed?"Fully Maxed":"Normal Progression")
    FDRL_ProfileNameError("")
    var input=Hud_GetChild(menu,"Name")
    FDRL_UIRect(input,x,y+136*s,width,70*s)
    Hud_SetUTF8Text(input,fdrlProfileSlots.draft)
    array<var> actions
    array<string> labels=[rename?"Save Name":"Create","Back","Cancel"]
    foreach(int index,string id in ["Save","Back","Cancel"])
    {
        var button=Hud_GetChild(menu,id)
        bool visible=id=="Save" || (id=="Back" && !rename) || (id=="Cancel" && canCancel)
        FDRL_ProfileAction(menu,id,labels[index],x+actions.len()*(width/3.0),y+280*s,width/3.0-8*s,64*s,visible,visible)
        if(visible) actions.append(button)
    }
    SetNavLeftRight(actions)
    Hud_SetNavDown(input,actions[0])
    foreach(var button in actions) Hud_SetNavUp(button,input)
    Hud_SetFocused(input)
    Hud_SelectAll(input)
}

void function FDRL_ProfileNameError(string message)
{
    FDRL_ProfileLabel(fdrlProfileSlots.nameMenu,"Error",message)
}

void function FDRL_ProfileSubmitName()
{
    if(!FDRL_ProfileMenuAvailable()) return
    string name=FDRL_ProfileCleanName(Hud_GetUTF8Text(Hud_GetChild(fdrlProfileSlots.nameMenu,"Name")))
    if(!FDRL_ProfileNameValid(name))
    {
        FDRL_ProfileNameError(name==""?"Enter a profile name.":"Enter a shorter, single-line name.")
        return
    }
    if(!fdrlProfileSlots.renaming)
    {
        waitthread FDRL_CreateProfile(fdrlProfileSlots.maxed,name,true)
        return
    }
    string slot=FDRL_SelectedProfileSlot()
    if(!FDRL_RenameProfile(slot,name)) { FDRL_ProfileNameError("Could not save the name. Try again."); return }
    CloseActiveMenu()
}

void function FDRL_ProfileBack()
{
    if(fdrlProfileSlots.busy) return
    fdrlProfileSlots.draft=""
    CloseActiveMenu()
}

void function FDRL_ProfileNameBack()
{
    if(fdrlProfileSlots.busy) return
    if(fdrlProfileSlots.renaming) { FDRL_ProfileBack(); return }
    fdrlProfileSlots.draft=Hud_GetUTF8Text(Hud_GetChild(fdrlProfileSlots.nameMenu,"Name"))
    CloseActiveMenu()
    FDRL_CreateProfileDialog(!fdrlProfileSlots.catalog.entries.len())
}

void function FDRL_ProfileReturn()
{
    fdrlProfileSlots.draft=""
    // A first-profile form sits directly over the frontend. Reopen that
    // screen, and skip reopening Profiles only when we are also closing it.
    if(GetActiveMenu()==fdrlProfileSlots.nameMenu) CloseActiveMenu(false,!IsMenuInMenuStack(fdrlProfileSlots.menu))
    if(GetActiveMenu()==fdrlProfileSlots.menu) CloseActiveMenu()
}
#endif
