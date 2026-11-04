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
struct
{
    table catalog = {schema=1,active="",entries=[]}
    bool ready=false
    bool busy=false
    bool prompting=false
    string error=""
} fdrlProfileSlots

bool function FDRL_ProfilesReady() { return fdrlProfileSlots.ready && fdrlProfileSlots.catalog.active!="" && !fdrlProfileSlots.busy && fdrlProfileSlots.error=="" }
bool function FDRL_ProfileNeedsChoice() { return fdrlProfileSlots.ready && !fdrlProfileSlots.catalog.entries.len() }
bool function FDRL_ProfileChanging() { return fdrlProfileSlots.busy }
string function FDRL_ProfileSelectionError() { return fdrlProfileSlots.error }
string function FDRL_ProfileSelectionName()
{
    foreach (int index,var row in fdrlProfileSlots.catalog.entries)
        if (row.slot==fdrlProfileSlots.catalog.active) return "Profile "+(index+1)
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
    if (!fdrlProfileSlots.ready || fdrlProfileSlots.catalog.entries.len() || IsConnected()) return
    FDRL_CreateProfileDialog(true)
}

void function FDRL_CreateProfileDialog(bool first=false)
{
    if (!FDRL_ProfileMenuAvailable() || fdrlProfileSlots.prompting) return
    fdrlProfileSlots.prompting=true
    DialogData data
    data.header=first ? "CHOOSE YOUR FIRST PROFILE" : "CREATE PROFILE"
    data.message="Earn progress normally, or start with all permanent levels and equipment unlocked. Each profile has its own saved run."
    data.forceChoice=true
    AddDialogButton(data,"Normal Progression",void function() { FDRL_CreateProfileChoice(false) })
    AddDialogButton(data,"Fully Maxed",void function() { FDRL_CreateProfileChoice(true) })
    if (!first) AddDialogButton(data,"#CANCEL",void function() { fdrlProfileSlots.prompting=false; CloseAllDialogs() })
    OpenDialog(data)
}

void function FDRL_CreateProfileChoice(bool maxed)
{
    fdrlProfileSlots.prompting=false
    CloseAllDialogs()
    thread FDRL_CreateProfile(maxed)
}

void function FDRL_ProfileMenu(int page=0)
{
    if (!FDRL_ProfileMenuAvailable() || !fdrlProfileSlots.ready) return
    if (!fdrlProfileSlots.catalog.entries.len()) { FDRL_CreateProfileDialog(true); return }
    DialogData data
    data.header="PROFILES"
    data.message="Choose a profile to load its progress and saved run."
    int count=expect int(fdrlProfileSlots.catalog.entries.len())
    int capacity=GetElementsByClassname(GetMenu("Dialog"),"DialogButtonClass").len()
    int pageSize=maxint(1,capacity-3)
    if (count<=capacity-2) pageSize=maxint(1,count)
    int pages=int(ceil(float(count)/pageSize))
    page=maxint(0,minint(page,pages-1))
    for (int i=page*pageSize; i<minint(count,page*pageSize+pageSize); i++)
    {
        string slot=expect string(fdrlProfileSlots.catalog.entries[i].slot)
        string name="Profile "+(i+1)
        if (slot==fdrlProfileSlots.catalog.active) name+=" (Current)"
        AddDialogButton(data,name,void function() : (slot) { CloseAllDialogs(); thread FDRL_SelectProfile(slot) })
    }
    if (pages>1)
    {
        int next=(page+1)%pages
        AddDialogButton(data,"Next page",void function() : (next) { CloseAllDialogs(); FDRL_ProfileMenu(next) })
    }
    if (count<100) AddDialogButton(data,"Create Profile",void function() { CloseAllDialogs(); FDRL_CreateProfileDialog() })
    if (capacity>=4) AddDialogButton(data,"#BACK")
    else AddDialogFooter(data,"#B_BUTTON_BACK")
    OpenDialog(data)
}

void function FDRL_ProfileMenuError(string message)
{
    fdrlProfileSlots.error=message
    DialogData data
    data.header="PROFILE COULD NOT BE LOADED"
    data.message=message+" Your saved files were kept."
    AddDialogButton(data,"#OK")
    OpenDialog(data)
}

void function FDRL_CreateProfile(bool maxed)
{
    if (!FDRL_ProfileMenuAvailable() || !fdrlProfileSlots.ready || fdrlProfileSlots.catalog.entries.len()>=100) return
    fdrlProfileSlots.busy=true
    OnThreadEnd(void function() { fdrlProfileSlots.busy=false })
    try
    {
        string slot="p"+RandomIntRange(1,1000000000)+"_"+RandomIntRange(1,1000000000)
        table existing=FDRL_StoreLoad("profile",false,slot)
        table run=FDRL_StoreLoad("run",true,slot)
        if (!existing.ok || !existing.absent || !run.ok || !run.absent) throw "Could not create a new save slot. Try again."
        table profile=FDRL_NewLocalProfile("profile_"+slot,maxed)
        if (!FDRL_StoreSave("profile",expect string(profile.identity),profile,slot)) throw "Could not save the new profile."
        table catalog=DecodeJSON(EncodeJSON(fdrlProfileSlots.catalog),true)
        string name="Profile "+(catalog.entries.len()+1)
        catalog.entries.append({slot=slot,name=name,identity=profile.identity,mode=maxed ? "maxed" : "normal"})
        catalog.active=slot
        if (!FDRL_StoreSave("profiles","local_profiles",catalog)) throw "Could not save the profile list."
        fdrlProfileSlots.catalog=catalog
        waitthread FDRL_ActivateProfile(slot,profile)
    }
    catch(ex) { FDRL_ProfileMenuError(string(ex)) }
}

void function FDRL_SelectProfile(string slot)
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
    }
    catch(ex) { FDRL_ProfileMenuError(string(ex)) }
}

void function FDRL_ActivateProfile(string slot,table profile)
{
    SetConVarString("fd_rl_profile_slot",slot)
    fdrlProfileSlots.error=""
    waitthread FDRL_ApplySelectedProfile(profile)
    FDSolo_ProfileChanged()
}
#endif
