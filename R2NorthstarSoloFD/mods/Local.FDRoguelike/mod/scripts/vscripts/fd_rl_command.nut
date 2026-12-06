untyped
globalize_all_functions

global const int FDRL_COMMAND_TITAN_PRICE = 400
global const int FDRL_MORTAR_PRICE = 1000
global const int FDRL_COMMAND_TETHER_LIMIT = 5
global const float FDRL_COMMAND_TETHER_COOLDOWN = 12.0

// Team Titan purchases cost 400, then 800, then 1200. Free returns never count.
int function FDRL_CommandTitanPrice(int bought) { return FDRL_COMMAND_TITAN_PRICE*(bought<0?1:bought>2?3:bought+1) }
int function FDRL_CommandTitansBought(table command)
{
    int bought=0
    foreach(row in command.rows) if(expect bool(row.called)) bought++
    return bought
}
array<string> function FDRL_CommandChassis() { return ["ion","scorch","northstar","ronin","tone","legion","vanguard"] }
array<string> function FDRL_CommandKits() { return ["arc","core","tether","health","nuke"] }
bool function FDRL_FlexibleBackup()
{
    #if UI
    return FDFW_IsFDContext()
    #else
    return GAMETYPE=="fd"
    #endif
}
string function FDRL_BackupFeature(string parentRef,string feature)
{
    if(FDRL_FlexibleBackup() && GetItemType(parentRef)==eItemTypes.PILOT_PRIMARY)
        return "primary"+feature.slice(9)
    return feature
}
string function FDRL_CommandChassisName(string type) { return type==""?"Choose chassis":type=="vanguard"?"Monarch":type.slice(0,1).toupper()+type.slice(1) }
string function FDRL_CommandKitName(string kit)
{
    switch(kit) { case "arc": return "Arc Field"; case "core": return "Core Accelerator"; case "tether": return "Tether Layer"; case "health": return "Reinforced Chassis"; case "nuke": return "Nuclear Ejection" }
    return "Choose Kit"
}
string function FDRL_CommandKitDetail(string kit)
{
    switch(kit)
    {
        case "arc": return "An electric field damages nearby enemies."
        case "core": return "Earn Core charge 50% faster."
        case "tether": return "Deploy a tether every 12 seconds, up to five active traps."
        case "health": return "Double maximum health."
        case "nuke": return "Self Destruct blasts enemies and spares allies. The Titan returns in 30 seconds."
    }
    return ""
}

#if SERVER
bool function FDRL_CommandPayTitan(entity player,int slot,int bought)
{
    int price=FDRL_CommandTitanPrice(bought)
    if(FDRL_Run(player)==null || GetPlayerMoney(player)<price) return false
    AddMoneyToPlayer(player,-price)
    FDRL_RecordPaid(player,"command_titan",string(slot),price)
    return true
}

void function FDRL_MigratePilotBackup(entity player,int index)
{
    if(!FDRL_FlexibleBackup()) return
    string prefix="pilotLoadouts["+index+"]."
    string secondary=expect string(player.GetPersistentVar(prefix+"secondary"))
    string backup=expect string(player.GetPersistentVar(prefix+"weapon3"))
    if(!IsRefValid(secondary) || !IsRefValid(backup) || GetItemType(secondary)!=eItemTypes.PILOT_PRIMARY || GetItemType(backup)!=eItemTypes.PILOT_SECONDARY) return
    // Keep guns, mods and cosmetics selected under the earlier wrong-slot version.
    foreach(string suffix in ["","Mod1","Mod2","Mod3","SkinIndex","CamoIndex"])
    {
        var oldSecondary=player.GetPersistentVar(prefix+"secondary"+suffix)
        var oldBackup=player.GetPersistentVar(prefix+"weapon3"+suffix)
        player.SetPersistentVar(prefix+"weapon3"+suffix,oldSecondary)
        player.SetPersistentVar(prefix+"secondary"+suffix,oldBackup)
    }
}
string function FDRL_TitanTypeFromPreset(string preset)
{
    foreach(string type in FDRL_CommandChassis()) if(FDTitanGuard_Preset(type)==preset) return type
    return "ion"
}
void function FDRL_CommandInit()
{
    if(GAMETYPE!="fd") return
    AddClientCommandCallback("fd_command",FDRL_CommandRequest)
    PrecacheWeapon("mp_weapon_fd_command_tether")
    PrecacheParticleSystem($"P_xo_emp_field")
}

bool function FDRL_CommandRequest(entity player,array<string> args)
{
    if(!IsValidPlayer(player) || player.GetTeam()!=TEAM_MILITIA || FDRL_Run(player)==null) return true
    if(args.len()==1 && args[0]=="open") { player.s.fdrlShopMessage <- ""; FDRL_PushUI(player,"command"); return true }
    if(args.len()!=4) return true
    try
    {
        bool accepted=false
        if(args[0]=="infantry_upgrade") accepted=args[1]=="-1" && FDRL_InfantryBuyUpgrade(player,args[2].tointeger(),args[3].tointeger())
        else if(args[0]=="infantry") accepted=args[1]=="-1" && FDRL_InfantryCommand(player,args[2].tointeger(),args[3])
        else accepted=FDTitanTeam_Command(player,args[1].tointeger(),args[2].tointeger(),args[0],args[3])
        if(!accepted)
            FDRL_Message(player,args[0]=="infantry_upgrade"?"Upgrade unavailable. Check squad status and coins.":"Order unavailable. Check this unit's current state.")
        else player.s.fdrlShopMessage <- ""
    }
    catch(ex) { print("[FD-COMMAND] Rejected order: "+ex) }
    FDRL_PushUI(player,"command")
    return true
}

table function FDRL_CommandState(entity player)
{
    var infantry=FDRL_InfantryOwned()?fdrlInfantry.active.state:fdrlInfantry.retry
    int rank=infantry!=null && "rank" in infantry?expect int(infantry.rank):infantry!=null?2:0
    float remaining=0.0
    bool inbound=false
    bool queued=false
    bool blocked=false
    int infantryCount=0
    if(FDRL_InfantryOwned())
    {
        table squad=expect table(fdrlInfantry.active)
        inbound=expect bool(squad.busy)
        queued=expect bool(squad.state.pending)
        foreach(entity npc in squad.bodies) if(IsValid(npc) && IsAlive(npc)) infantryCount++
        if(squad.state.refill && !FDRL_InfantryImmediate(expect table(squad.state))) remaining=max(0.0,expect float(squad.resupplyAt)-Time())
        blocked=queued && Time()<squad.routeRetryAt && squad.routeRetryAt>=Time()+remaining
        remaining=max(remaining,max(0.0,expect float(squad.routeRetryAt)-Time()))
    }
    // Every player commands the shared units; the key stays for a future room leader.
    return {canCommand=true,rows=FDTitanTeam_Status(),mortarCount=FDRL_MortarTeamCount(),
        infantryActive=FDRL_InfantryOwned(),infantryOrder=FDRL_InfantryOwned()?fdrlInfantry.active.state.order:"defend",infantryRevision=FDRL_InfantryOwned()?fdrlInfantry.active.orderRevision:0,
        infantryRank=rank,infantryRemaining=remaining,infantryInbound=inbound,infantryQueued=queued,infantryBlocked=blocked,
        infantryCount=infantryCount,infantryCapacity=infantry!=null?FDRL_InfantryCapacity(expect table(infantry)):10,
        supportBuy=FDRL_CanBuySupport(player),infantryUpgrade=FDRL_InfantryUpgradeAvailable(player)}
}

float function FDRL_CommandKitRemaining(entity titan)
{
    return IsValid(titan)&&"fdrlKitReady" in titan.s?clamp(FDRL_Number(titan.s.fdrlKitReady)-Time(),0.0,FDRL_COMMAND_TETHER_COOLDOWN):FDRL_COMMAND_TETHER_COOLDOWN
}

bool function FDRL_CommandNukeReady(entity titan)
{
    if(!IsValid(titan) || !IsAlive(titan) || !("fdrlCommandKit" in titan.s) || titan.s.fdrlCommandKit!="nuke" ||
        "fdrlCommandNuking" in titan.s || titan.e.isHotDropping || !titan.IsOnGround() || titan.IsPhaseShifted() ||
        titan.ContextAction_IsActive() || TitanCoreInUse(titan)) return false
    entity soul=titan.GetTitanSoul()
    return IsValid(soul) && !soul.IsEjecting()
}

bool function FDRL_CommandNuke(entity titan)
{
    if(!FDRL_CommandNukeReady(titan)) return false
    titan.s.fdrlCommandNuking <- true
    NPC_SetNuclearPayload(titan)
    AutoTitan_SelfDestruct(titan)
    return true
}

void function FDRL_CommandKitAttach(entity titan,string kit,bool fresh=true,float remaining=FDRL_COMMAND_TETHER_COOLDOWN)
{
    if(!IsValid(titan)) return
    titan.s.fdrlCommandKit <- kit
    titan.s.fdrlKitReady <- Time()+clamp(remaining,0.0,FDRL_COMMAND_TETHER_COOLDOWN)
    if(fresh && kit=="health")
    {
        titan.SetMaxHealth(titan.GetMaxHealth()*2)
        titan.SetHealth(titan.GetMaxHealth())
    }
    if(kit=="arc" || kit=="tether") thread FDRL_CommandKitThink(titan)
}

void function FDRL_CommandKitThink(entity titan)
{
    titan.EndSignal("OnDeath")
    titan.EndSignal("OnDestroy")
    svGlobal.levelEnt.EndSignal("CleanUpEntitiesForRoundEnd")
    WaitTillHotDropComplete(titan)
    if(FDRL_IsCleanup()) return
    array<entity> traps
    entity field=null
    if(titan.s.fdrlCommandKit=="arc")
    {
        field=PlayLoopFXOnEntity($"P_xo_emp_field",titan,"hijack")
        titan.s.fdrlArcField <- field
        EmitSoundOnEntity(titan,"EMP_Titan_Electrical_Field")
    }
    OnThreadEnd(void function() : (traps,field,titan)
    {
        foreach(entity trap in traps) if(IsValid(trap)) trap.Destroy()
        if(IsValid(titan) && "fdrlArcField" in titan.s) StopSoundOnEntity(titan,"EMP_Titan_Electrical_Field")
        if(IsValid(field)) field.Destroy()
    })
    float arcReady=Time()
    while(IsAlive(titan) && !FDRL_IsCleanup())
    {
        if(titan.s.fdrlCommandKit=="arc" && !titan.IsPhaseShifted() && Time()>=arcReady)
        {
            // Native enemy Arc Titan field, falloff and tick; friendly rodeo stays enabled.
            vector origin=titan.GetAttachmentOrigin(titan.LookupAttachment("hijack"))
            RadiusDamage(origin,titan,titan,40,150,ARC_TITAN_EMP_FIELD_INNER_RADIUS,
                ARC_TITAN_EMP_FIELD_RADIUS,SF_ENVEXPLOSION_NO_DAMAGEOWNER,0,40,
                DF_ELECTRICAL | DF_STOPS_TITAN_REGEN,eDamageSourceId.titanEmpField)
            arcReady=Time()+0.3
        }
        if(titan.s.fdrlCommandKit=="tether" && Time()>=titan.s.fdrlKitReady &&
            titan.IsOnGround() && !titan.IsPhaseShifted() && !titan.ContextAction_IsActive() && !TitanCoreInUse(titan))
        {
            array<entity> living
            foreach(entity trap in traps) if(IsValid(trap)) living.append(trap)
            traps.clear()
            foreach(entity trap in living) traps.append(trap)
            if(traps.len()<FDRL_COMMAND_TETHER_LIMIT)
            {
                entity carrier=FDRL_NativeCarrier(titan,"mp_weapon_fd_command_tether")
                vector forward=AnglesToForward(<0,titan.GetAngles().y,0>)
                entity trap=FireTether(carrier,titan.GetOrigin()+<0,0,80>+forward*100.0,Normalize(forward+<0,0,-0.3>),PROJECTILE_NOT_PREDICTED,350.0)
                if(IsValid(trap))
                {
                    SetTeam(trap,titan.GetTeam())
                    trap.e.spawnTime=Time(); trap.e.noOwnerFriendlyFire=true
                    SetCustomSmartAmmoTarget(trap,true)
                    traps.append(trap)
                }
                FDRL_RemoveCarrier(carrier)
            }
            titan.s.fdrlKitReady=Time()+FDRL_COMMAND_TETHER_COOLDOWN
        }
        wait 0.1
    }
}

#endif

#if CLIENT
void function FDRL_CommandClientInit()
{
    if(GAMETYPE!="fd") return
    RegisterButtonPressedCallback(KEY_H,void function(entity player)
    {
        if(IsValid(player)) RunUIScript("FDRL_CommandToggle")
    })
}
#endif

#if UI
array<ItemDisplayData> function FDRL_BackupItemsForCategory(int category)
{
    array<ItemDisplayData> items=category<0?GetVisibleItemsOfType(eItemTypes.PILOT_PRIMARY):GetVisibleItemsOfTypeForCategory(eItemTypes.PILOT_PRIMARY,category)
    if(category<0 || category==ePrimaryWeaponCategory.HANDGUN) items.extend(GetVisibleItemsOfTypeForCategory(eItemTypes.PILOT_SECONDARY,eSecondaryWeaponCategory.PISTOL))
    if(category<0 || category==ePrimaryWeaponCategory.SPECIAL) items.extend(GetVisibleItemsOfTypeForCategory(eItemTypes.PILOT_SECONDARY,eSecondaryWeaponCategory.AT))
    return items
}
struct
{
    var menu
    table state
    bool waiting=false
    float infantryDeadline=0.0
    int infantryTimerSerial=0
    int infantryPressRevision=-1
    string infantryOrderPress=""
    string actionTarget=""
    string feedback=""
    float nextToggle=0.0
} fdCommandUI
void function FDRL_CommandAddMenu()
{
    AddMenu("FDRLCommandMenu",$"resource/ui/menus/fd_rl_command.menu",FDRL_CommandMenuInit)
}
bool function FDRL_CommandVisible() { return fdCommandUI.menu!=null && GetTopNonDialogMenu()==fdCommandUI.menu }
void function FDRL_CommandInfantryTimer()
{
    int serial=++fdCommandUI.infantryTimerSerial
    while(serial==fdCommandUI.infantryTimerSerial)
    {
        if(FDRL_CommandVisible() && fdCommandUI.state.len()) FDRL_CommandDrawInfantryStatus()
        wait 0.2
    }
}

void function FDRL_CommandDrawInfantryStatus()
{
    table state=fdCommandUI.state
    var status=Hud_GetChild(fdCommandUI.menu,"InfantryStatus")
    int seconds=int(ceil(max(0.0,fdCommandUI.infantryDeadline-Time())))
    string text=""
    if(state.command.infantryInbound) text="Inbound"
    else if(state.command.infantryBlocked) text=seconds>0?"Retry in "+seconds+"s":"Waiting for landing"
    else if(seconds>0) text="Resupply in "+seconds+"s"
    else if(state.command.infantryQueued) text="Queued"
    Hud_SetText(status,text)
    Hud_SetVisible(status,state.infantryOwned && text!="")
}

bool function FDRL_CommandAvailable() { return IsFullyConnected() && FDRL_FlexibleBackup() }
void function FDRL_CommandFromMenu(var unused)
{
    CloseAllInGameMenus()
    ClientCommand("cmd fd_command open")
}
void function FDRL_CommandToggle()
{
    if(Time()<fdCommandUI.nextToggle) return
    fdCommandUI.nextToggle=Time()+0.15
    if(FDRL_CommandVisible()) { CloseActiveMenu(); return }
    if(!IsFullyConnected() || IsDialog(uiGlobal.activeMenu) || GetActiveMenu()!=null) return
    ClientCommand("cmd fd_command open")
}
void function FDRL_CommandMenuInit()
{
    fdCommandUI.menu=GetMenu("FDRLCommandMenu")
    for(int i=0;i<3;i++)
    {
        int slot=i
        foreach(string kind in ["chassis","kit","attack","defend","call","self_destruct"])
        {
            string action=kind
            var target=Hud_GetChild(fdCommandUI.menu,kind+i)
            Hud_SetAlpha(target,255)
            RuiSetBool(Hud_GetRui(target),"isVisible",false)
            AddButtonEventHandler(target,UIE_GET_FOCUS,void function(var button) : (slot,action) { FDRL_CommandPaint(action+slot,true) })
            AddButtonEventHandler(target,UIE_LOSE_FOCUS,void function(var button) : (slot,action) { FDRL_CommandPaint(action+slot,false) })
            AddButtonEventHandler(target,UIE_CLICK,void function(var button) : (slot,action) { FDRL_CommandClick(slot,action) })
        }
        foreach(string suffix in ["","Frame","Fill"]) Hud_SetVisible(Hud_GetChild(fdCommandUI.menu,"order"+i+suffix),false)
    }
    foreach(string name in ["Infantry","InfantryAttack","InfantryDefend","InfantryUpgrade","Drones","Close"])
    {
        string id=name
        var button=Hud_GetChild(fdCommandUI.menu,name)
        Hud_SetAlpha(button,255)
        RuiSetBool(Hud_GetRui(button),"isVisible",false)
        AddButtonEventHandler(button,UIE_GET_FOCUS,void function(var unused) : (id) { FDRL_CommandPaint(id,true) })
        AddButtonEventHandler(button,UIE_LOSE_FOCUS,void function(var unused) : (id) { FDRL_CommandPaint(id,false) })
    }
    AddButtonEventHandler(Hud_GetChild(fdCommandUI.menu,"Close"),UIE_CLICK,void function(var unused) { CloseActiveMenu() })
    AddButtonEventHandler(Hud_GetChild(fdCommandUI.menu,"Infantry"),UIE_CLICK,void function(var button) { FDRL_CommandBuyUnit("militia_squad") })
    AddButtonEventHandler(Hud_GetChild(fdCommandUI.menu,"InfantryAttack"),UIE_CLICK,void function(var button) { FDRL_CommandInfantryOrder("attack") })
    AddButtonEventHandler(Hud_GetChild(fdCommandUI.menu,"InfantryDefend"),UIE_CLICK,void function(var button) { FDRL_CommandInfantryOrder("defend") })
    RegisterButtonPressedCallback(MOUSE_LEFT,void function(var unused) { FDRL_CommandInfantryUpgradePress() })
    RegisterButtonReleasedCallback(MOUSE_LEFT,void function(var unused) { FDRL_CommandInfantryUpgradeRelease() })
    foreach(int key in [KEY_ENTER,BUTTON_A])
        RegisterButtonPressedCallback(key,void function(var unused)
        {
            if(GetActiveMenu()==fdCommandUI.menu && GetFocus()==Hud_GetChild(fdCommandUI.menu,"InfantryUpgrade"))
                FDRL_CommandInfantryUpgrade()
        })
    AddButtonEventHandler(Hud_GetChild(fdCommandUI.menu,"Drones"),UIE_CLICK,void function(var button) { FDRL_CommandBuyUnit("mortar_hunter") })
    AddMenuEventHandler(fdCommandUI.menu,eUIEvent.MENU_OPEN,void function() { SetBlurEnabled(true); FDRL_CommandDraw(); thread FDRL_CommandInfantryTimer() })
    AddMenuEventHandler(fdCommandUI.menu,eUIEvent.MENU_CLOSE,void function()
    {
        fdCommandUI.actionTarget=""
        fdCommandUI.feedback=""
        fdCommandUI.infantryPressRevision=-1
        fdCommandUI.infantryOrderPress=""
        fdCommandUI.infantryTimerSerial++
        FDRL_CommandTooltip("","")
    })
    AddMenuFooterOption(fdCommandUI.menu,BUTTON_B,"#B_BUTTON_BACK","#BACK")
    RegisterButtonPressedCallback(KEY_H,void function(var unused) { if(FDRL_CommandVisible()) FDRL_CommandToggle() })
}
void function FDRL_CommandUIState(table state,bool open=false)
{
    if(fdCommandUI.waiting && fdCommandUI.actionTarget!="") fdCommandUI.feedback=expect string(state.message)
    fdCommandUI.state=state
    fdCommandUI.infantryDeadline=Time()+FDRL_InfantrySeconds(state.command.infantryRemaining)
    fdCommandUI.waiting=false
    if(open && !FDRL_CommandVisible() && GetActiveMenu()==null && !IsDialog(uiGlobal.activeMenu))
    {
        var openNative=AdvanceMenu.bindenv(getroottable())
        openNative(fdCommandUI.menu)
    }
    if(FDRL_CommandVisible()) FDRL_CommandDraw()
}
void function FDRL_CommandClick(int slot,string action)
{
    if(fdCommandUI.waiting || !fdCommandUI.state.command.canCommand) return
    table row=expect table(fdCommandUI.state.command.rows[slot])
    FDRL_CommandBeginAction(action+slot)
    string choice="-"
    if(action=="attack" || action=="defend") { choice=action; action="order" }
    else if(action!="call" && action!="self_destruct")
    {
        array<string> pool=action=="chassis"?FDRL_CommandChassis():action=="order"?["defend","attack"]:FDRL_CommandKits()
        string old=action=="chassis"?expect string(row.nextType):action=="order"?expect string(row.order):expect string(row.kit)
        int index=pool.find(old)
        choice=pool[(index+1)%pool.len()]
    }
    ClientCommand("cmd fd_command "+action+" "+slot+" "+row.revision+" "+choice)
    FDRL_CommandDraw()
}
void function FDRL_CommandBeginAction(string target)
{
    fdCommandUI.actionTarget=target
    fdCommandUI.feedback=""
    fdCommandUI.waiting=true
}

void function FDRL_CommandInfantryOrder(string order)
{
    table state=fdCommandUI.state
    if(fdCommandUI.waiting || !state.infantryOwned || !FDRL_CommandInfantryActive() || !state.command.canCommand || state.command.infantryOrder==order) return
    FDRL_CommandBeginAction(order=="attack"?"InfantryAttack":"InfantryDefend")
    ClientCommand("cmd fd_command infantry -1 "+state.command.infantryRevision+" "+order)
    FDRL_CommandDraw()
}

// A squad waiting for its retry drop is bought but cannot take orders yet.
bool function FDRL_CommandInfantryActive()
{
    table command=expect table(fdCommandUI.state.command)
    return !("infantryActive" in command) || expect bool(command.infantryActive)
}

void function FDRL_CommandBuyUnit(string kind)
{
    if(fdCommandUI.waiting) return
    if(kind=="militia_squad" && fdCommandUI.state.infantryOwned) return
    if(kind=="mortar_hunter" && fdCommandUI.state.mortarOwned) return
    int price=kind=="militia_squad"?FDRL_INFANTRY_PRICE:kind=="mortar_hunter"?FDRL_MORTAR_PRICE:0
    if(!fdCommandUI.state.command.supportBuy || price==0 || fdCommandUI.state.cash<price) return
    FDRL_CommandBeginAction(kind=="militia_squad"?"Infantry":"Drones")
    ClientCommand("cmd fd_rl "+kind+" "+fdCommandUI.state.wave)
    FDRL_CommandDraw()
}
bool function FDRL_CommandInfantryUpgradePointed()
{
    if(fdCommandUI.menu==null || GetActiveMenu()!=fdCommandUI.menu) return false
    var button=Hud_GetChild(fdCommandUI.menu,"InfantryUpgrade")
    vector ornull cursor=NSGetCursorPosition()
    return cursor!=null && Hud_IsVisible(button) && Hud_IsEnabled(button) &&
        FDRL_CatalogPointInside(button,expect vector(cursor))
}

// Attack and Defend use the cursor position like Upgrade. A button that was
// disabled while an order was in flight does not regain focus until the mouse
// leaves and re-enters, so its native click could be lost.
string function FDRL_CommandInfantryOrderPointed()
{
    if(fdCommandUI.menu==null || GetActiveMenu()!=fdCommandUI.menu || !fdCommandUI.state.len()) return ""
    vector ornull cursor=NSGetCursorPosition()
    if(cursor==null) return ""
    foreach(string order in ["attack","defend"])
    {
        var button=Hud_GetChild(fdCommandUI.menu,order=="attack"?"InfantryAttack":"InfantryDefend")
        if(Hud_IsVisible(button) && FDRL_CatalogPointInside(button,expect vector(cursor))) return order
    }
    return ""
}

void function FDRL_CommandInfantryUpgradePress()
{
    if(FDRL_CommandInfantryUpgradePointed())
        fdCommandUI.infantryPressRevision=expect int(fdCommandUI.state.command.infantryRevision)
    fdCommandUI.infantryOrderPress=FDRL_CommandInfantryOrderPointed()
}

void function FDRL_CommandInfantryUpgradeRelease()
{
    int revision=fdCommandUI.infantryPressRevision
    fdCommandUI.infantryPressRevision=-1
    if(revision>=0 && FDRL_CommandInfantryUpgradePointed() && revision==fdCommandUI.state.command.infantryRevision)
        FDRL_CommandInfantryUpgrade()
    string order=fdCommandUI.infantryOrderPress
    fdCommandUI.infantryOrderPress=""
    // The waiting check in FDRL_CommandInfantryOrder stops a second send if the native click also fires.
    if(order!="" && FDRL_CommandInfantryOrderPointed()==order) FDRL_CommandInfantryOrder(order)
}

void function FDRL_CommandInfantryUpgrade()
{
    table state=fdCommandUI.state
    if(fdCommandUI.waiting || !state.command.infantryUpgrade || state.cash<FDRL_InfantryUpgradePrice(expect int(state.command.infantryRank)+1)) return
    FDRL_CommandBeginAction("InfantryUpgrade")
    ClientCommand("cmd fd_command infantry_upgrade -1 "+state.command.infantryRevision+" "+(state.command.infantryRank+1))
    FDRL_CommandDraw()
}
void function FDRL_CommandTooltip(string target,string text)
{
    FDRL_ControlTooltip(fdCommandUI.menu,"CommandTip",target,text,target=="InfantryUpgrade")
}

void function FDRL_ControlTooltip(var menu,string id,string target,string text,bool above=false)
{
    var label=Hud_GetChild(menu,id)
    var background=Hud_GetChild(menu,id+"Back")
    bool visible=text!=""
    Hud_SetVisible(label,visible)
    Hud_SetVisible(background,visible)
    if(!visible) return
    var button=Hud_GetChild(menu,target)
    float s=Hud_GetHeight(menu)/1080.0
    float width=424*s, height=74*s
    float x=Hud_GetX(button)+Hud_GetWidth(button)+8*s
    float y=float(Hud_GetY(button))
    if(above || x+width>Hud_GetWidth(menu)-12*s)
    {
        x=clamp(Hud_GetX(button)+Hud_GetWidth(button)-width,12*s,Hud_GetWidth(menu)-width-12*s)
        y=Hud_GetY(button)-height-8*s
    }
    if(y<12*s) y=Hud_GetY(button)+Hud_GetHeight(button)+8*s
    FDRL_UIRect(background,x,y,width,height)
    FDRL_UIRect(label,x+12*s,y+4*s,width-24*s,height-8*s)
    FDRL_PanelTint(menu,id+"Back",<0.005,0.005,0.005>,0.98)
    Hud_SetText(label,text)
}

string function FDRL_CommandHelp(string name)
{
    table state=fdCommandUI.state
    for(int i=0;i<3;i++)
    {
        table row=expect table(state.command.rows[i])
        if(name=="chassis"+i || name=="kit"+i)
            return row.called?"Changes apply to the next Titan drop.":row.nextType=="" || row.kit==""?"Choose a chassis and Kit to buy this Titan.":""
        if(name=="attack"+i) return "Hunt enemies across the map."
        if(name=="defend"+i) return "Hold a post near the Harvester."
        if(name=="call"+i) return "Destroyed Titans return free after 30 seconds."
        if(name=="self_destruct"+i) return "Trigger this Titan's nuclear ejection."
    }
    switch(name)
    {
        case "Infantry": return "Ten soldiers arrive by dropship."
        case "InfantryAttack": return "Advance toward enemies."
        case "InfantryDefend": return "Hold near the Harvester."
        case "InfantryUpgrade": return state.command.infantryRank==0?"Adds shield and battery specialists. Unlocks Archers and 40s resupply.":"Raise capacity to 20. Resupply drops to 30 seconds."
        case "Drones": return "Press Use near the Harvester to repair drones for free."
    }
    return ""
}

void function FDRL_CommandPaint(string name,var hover=null)
{
    var menu=fdCommandUI.menu
    bool enabled=Hud_IsEnabled(Hud_GetChild(menu,name))
    bool focused=enabled && (hover==null?GetFocus()==Hud_GetChild(menu,name):expect bool(hover))
    bool selected=false
    bool infantryOrder=name=="InfantryAttack" || name=="InfantryDefend"
    for(int i=0;i<3;i++)
        if((name=="attack"+i || name=="defend"+i) && fdCommandUI.state.len())
            selected=name==fdCommandUI.state.command.rows[i].order+i
    if(fdCommandUI.state.len() && fdCommandUI.state.infantryOwned)
        selected=selected || (name=="InfantryAttack" && fdCommandUI.state.command.infantryOrder=="attack") || (name=="InfantryDefend" && fdCommandUI.state.command.infantryOrder=="defend")
    bool accent=selected || (focused && !infantryOrder)
    bool neutralHover=focused && infantryOrder
    FDRL_PanelTint(menu,name+"Frame",accent?<1.0,0.48,0.025>:neutralHover?<0.50,0.55,0.57>:<0.10,0.10,0.10>,accent||neutralHover?1.0:0.75)
    FDRL_PanelTint(menu,name+"Fill",accent?<0.16,0.08,0.015>:neutralHover?<0.075,0.085,0.09>:<0.035,0.035,0.035>,0.97)
    int labelShade=enabled || (name=="Infantry" && fdCommandUI.state.len() && fdCommandUI.state.infantryOwned)?245:145
    Hud_SetColor(Hud_GetChild(menu,name+"Text"),accent?255:labelShade,accent?184:labelShade,accent?0:labelShade,255)
    if(hover!=null && fdCommandUI.state.len())
    {
        if(focused && name!=fdCommandUI.actionTarget) fdCommandUI.feedback=""
        if(fdCommandUI.feedback!="") FDRL_CommandTooltip(fdCommandUI.actionTarget,fdCommandUI.feedback)
        else FDRL_CommandTooltip(name,focused?FDRL_CommandHelp(name):"")
    }
}
void function FDRL_CommandButtonRect(string name,float x,float y,float width,float height,bool unit=false)
{
    var menu=fdCommandUI.menu
    float s=Hud_GetHeight(menu)/1080.0
    FDRL_UIRect(Hud_GetChild(menu,name),x,y,width,height)
    FDRL_UIRect(Hud_GetChild(menu,name+"Frame"),x,y,width,height)
    FDRL_UIRect(Hud_GetChild(menu,name+"Fill"),x+s,y+s,width-2*s,height-2*s)
    FDRL_UIRect(Hud_GetChild(menu,name+"Text"),x+(unit?100:name=="Close"?12:16)*s,y+8*s,width-(unit?116:name=="Close"?24:32)*s,unit?34*s:height-16*s)
}
void function FDRL_CommandDraw()
{
    if(!fdCommandUI.state.len()) return
    table state=fdCommandUI.state
    var menu=fdCommandUI.menu
    float s=Hud_GetHeight(menu)/1080.0
    float left=(Hud_GetWidth(menu)-1200*s)*0.5
    float top=(Hud_GetHeight(menu)-956*s)*0.5
    FDRL_UIRect(Hud_GetChild(menu,"Backdrop"),0,0,Hud_GetWidth(menu),Hud_GetHeight(menu))
    FDRL_PanelTint(menu,"Backdrop",<0,0,0>,0.25)
    FDRL_UIRect(Hud_GetChild(menu,"Surface"),left,top,1200*s,956*s)
    FDRL_PanelTint(menu,"Surface",<0.008,0.008,0.008>,0.92)
    FDRL_UIRect(Hud_GetChild(menu,"Accent"),left,top,4*s,956*s)
    FDRL_PanelTint(menu,"Accent",<1.0,0.48,0.025>,1.0)
    FDRL_UIRect(Hud_GetChild(menu,"Title"),left+32*s,top+22*s,700*s,62*s)
    FDRL_UIRect(Hud_GetChild(menu,"Cash"),left+982*s,top+34*s,124*s,34*s)
    FDRL_UIRect(Hud_GetChild(menu,"CashIcon"),left+940*s,top+33*s,30*s,30*s)
    RuiSetImage(Hud_GetRui(Hud_GetChild(menu,"CashIcon")),"basicImage",$"rui/hud/gametype_icons/bounty_hunt/bh_bonus_icon")
    FDRL_Tint(menu,"CashIcon",<1.0,0.48,0.025>,1.0)
    FDRL_CommandButtonRect("Close",left+1124*s,top+28*s,44*s,44*s)
    Hud_SetText(Hud_GetChild(menu,"CloseText"),"X")
    FDRL_CommandPaint("Close")
    Hud_SetText(Hud_GetChild(menu,"Title"),"COMMAND CENTRE")
    Hud_SetText(Hud_GetChild(menu,"Cash"),string(state.cash))
    Hud_SetColor(Hud_GetChild(menu,"Cash"),255,184,0,255)
    for(int i=0;i<3;i++)
    {
        table row=expect table(state.command.rows[i])
        int titanPrice=FDRL_CommandTitanPrice(FDRL_CommandTitansBought(expect table(state.command)))
        float y=top+(104+i*206)*s
        FDRL_UIRect(Hud_GetChild(menu,"Row"+i),left+28*s,y,1144*s,192*s)
        FDRL_PanelTint(menu,"Row"+i,<0.019,0.019,0.019>,0.90)
        FDRL_UIRect(Hud_GetChild(menu,"image"+i),left+42*s,y+40*s,110*s,110*s)
        FDRL_CommandButtonRect("chassis"+i,left+174*s,y+14*s,620*s,48*s)
        FDRL_CommandButtonRect("kit"+i,left+174*s,y+72*s,620*s,48*s)
        FDRL_UIRect(Hud_GetChild(menu,"KitDescription"+i),left+190*s,y+130*s,604*s,52*s)
        Hud_SetText(Hud_GetChild(menu,"KitDescription"+i),FDRL_CommandKitDetail(expect string(row.kit)))
        Hud_SetVisible(Hud_GetChild(menu,"order"+i+"Text"),false)
        foreach(int j,string order in ["attack","defend"])
        {
            FDRL_CommandButtonRect(order+i,left+(836+j*162)*s,y+72*s,150*s,48*s)
            Hud_SetText(Hud_GetChild(menu,order+i+"Text"),order.toupper())
            Hud_SetEnabled(Hud_GetChild(menu,order+i),state.command.canCommand&&!fdCommandUI.waiting&&row.order!=order)
        }
        FDRL_CommandButtonRect("call"+i,left+836*s,y+130*s,312*s,48*s)
        FDRL_CommandButtonRect("self_destruct"+i,left+836*s,y+130*s,312*s,48*s)
        bool alive=row.maximum>0
        bool nuke=alive && row.activeKit=="nuke"
        foreach(string part in ["","Frame","Fill","Text"])
        {
            Hud_SetVisible(Hud_GetChild(menu,"call"+i+part),!nuke)
            Hud_SetVisible(Hud_GetChild(menu,"self_destruct"+i+part),nuke)
        }
        Hud_SetText(Hud_GetChild(menu,"self_destruct"+i+"Text"),"Self Destruct")
        Hud_SetEnabled(Hud_GetChild(menu,"self_destruct"+i),nuke&&row.nukeReady&&state.command.canCommand&&!fdCommandUI.waiting)
        bool queuedChassis=alive && row.nextType!=row.type
        bool queuedKit=alive && row.kit!=row.activeKit
        Hud_SetText(Hud_GetChild(menu,"chassis"+i+"Text"),(queuedChassis?"Next: ":"")+FDRL_CommandChassisName(expect string(row.nextType))+"  >")
        Hud_SetText(Hud_GetChild(menu,"kit"+i+"Text"),(queuedKit?"Next: ":"")+FDRL_CommandKitName(expect string(row.kit))+"  >")
        Hud_SetText(Hud_GetChild(menu,"call"+i+"Text"),row.called?(alive?"DEPLOYED":row.remaining>0?"RETURNS IN "+row.remaining+"s":"INBOUND"):"BUY TITAN - "+titanPrice)
        foreach(string kind in ["chassis","kit"]) Hud_SetEnabled(Hud_GetChild(menu,kind+i),state.command.canCommand&&!fdCommandUI.waiting)
        Hud_SetEnabled(Hud_GetChild(menu,"call"+i),state.command.canCommand&&!fdCommandUI.waiting&&!row.called&&row.nextType!=""&&row.kit!=""&&state.cash>=titanPrice)
        var buyer=Hud_GetChild(menu,"status"+i)
        string buyerName="buyer" in row?expect string(row.buyer):""
        FDRL_UIRect(buyer,left+836*s,y+20*s,312*s,36*s)
        Hud_SetText(buyer,row.called && buyerName!=""?"Bought by "+buyerName:"")
        Hud_SetColor(buyer,170,170,170,255)
        Hud_SetVisible(buyer,row.called && buyerName!="")
        string type=alive?expect string(row.type):expect string(row.nextType)
        RuiSetImage(Hud_GetRui(Hud_GetChild(menu,"image"+i)),"basicImage",GetItemImage(type==""?"ion":type))
        FDRL_Tint(menu,"image"+i,<1,1,1>,type==""?0.22:1.0)
        foreach(string kind in ["chassis","kit","attack","defend","call","self_destruct"]) FDRL_CommandPaint(kind+i)
    }
    float y=top+732*s
    foreach(int index,string name in ["Infantry","Drones"])
    {
        float x=left+(index==0?28:682)*s
        float width=(index==0?634:490)*s
        FDRL_CommandButtonRect(name,x,y,width,196*s,true)
        FDRL_UIRect(Hud_GetChild(menu,name+"Text"),x+98*s,y+18*s,246*s,44*s)
        FDRL_UIRect(Hud_GetChild(menu,name+"Icon"),x+20*s,y+18*s,60*s,60*s)
        FDRL_UIRect(Hud_GetChild(menu,name+"Detail"),x+98*s,y+72*s,width-116*s,30*s)
        RuiSetImage(Hud_GetRui(Hud_GetChild(menu,name+"Icon")),"basicImage",index==0?FDRL_INFANTRY_ICON:FDRL_MORTAR_HUNTER_ICON)
        FDRL_Tint(menu,name+"Icon",<1,1,1>,1.0)
    }
    Hud_SetText(Hud_GetChild(menu,"InfantryText"),"INFANTRY")
    Hud_SetText(Hud_GetChild(menu,"DronesText"),"MORTAR HUNTERS")
    bool owned=expect bool(state.infantryOwned)
    bool upgradeVisible=owned && state.command.infantryRank<2
    int upgradePrice=FDRL_InfantryUpgradePrice(expect int(state.command.infantryRank)+1)
    float x=left+28*s
    var soldiers=Hud_GetChild(menu,"InfantryDetail")
    var rank=Hud_GetChild(menu,"InfantryRank")
    var status=Hud_GetChild(menu,"InfantryStatus")
    Hud_SetText(soldiers,owned?state.command.infantryCount+" / "+state.command.infantryCapacity+" soldiers":FDRL_INFANTRY_PRICE+" coins")
    if(owned)
    {
        FDRL_UIRect(soldiers,x+98*s,y+130*s,180*s,28*s)
        FDRL_UIRect(rank,x+280*s,y+130*s,155*s,28*s)
        FDRL_UIRect(status,x+441*s,y+130*s,175*s,28*s)
        Hud_SetText(rank,state.command.infantryRank+" / 2 upgrades")
    }
    Hud_SetVisible(rank,owned)
    FDRL_CommandDrawInfantryStatus()
    foreach(int index,string name in ["InfantryAttack","InfantryDefend"])
    {
        string order=index==0?"attack":"defend"
        bool current=state.command.infantryOrder==order
        foreach(string suffix in ["","Frame","Fill","Text"]) Hud_SetVisible(Hud_GetChild(menu,name+suffix),owned)
        float buttonX=x+(98+index*264)*s
        FDRL_CommandButtonRect(name,buttonX,y+74*s,254*s,44*s)
        if(current) FDRL_UIRect(Hud_GetChild(menu,name+"Fill"),buttonX+3*s,y+77*s,248*s,38*s)
        Hud_SetText(Hud_GetChild(menu,name+"Text"),order.toupper())
        Hud_SetEnabled(Hud_GetChild(menu,name),owned && FDRL_CommandInfantryActive() && state.command.canCommand && !fdCommandUI.waiting && !current)
        FDRL_CommandPaint(name)
    }
    foreach(string suffix in ["","Frame","Fill","Text"]) Hud_SetVisible(Hud_GetChild(menu,"InfantryUpgrade"+suffix),upgradeVisible)
    if(upgradeVisible)
    {
        FDRL_CommandButtonRect("InfantryUpgrade",x+418*s,y+18*s,198*s,44*s)
        Hud_SetText(Hud_GetChild(menu,"InfantryUpgradeText"),"UPGRADE "+upgradePrice)
    }
    string blocked=""
    if(upgradeVisible)
    {
        if(!state.command.infantryUpgrade) blocked="Upgrade temporarily unavailable."
        else if(state.cash<upgradePrice) blocked="Need "+upgradePrice+" coins."
    }
    FDRL_UIRect(Hud_GetChild(menu,"InfantryBlock"),x+98*s,y+160*s,518*s,24*s)
    Hud_SetText(Hud_GetChild(menu,"InfantryBlock"),blocked)
    Hud_SetVisible(Hud_GetChild(menu,"InfantryBlock"),blocked!="")
    Hud_SetEnabled(Hud_GetChild(menu,"InfantryUpgrade"),upgradeVisible && !fdCommandUI.waiting && state.command.infantryUpgrade && state.cash>=upgradePrice)
    FDRL_CommandPaint("InfantryUpgrade")
    Hud_SetText(Hud_GetChild(menu,"DronesDetail"),state.mortarOwned?state.command.mortarCount+" / 4 drones":"1,000 coins")
    Hud_SetVisible(Hud_GetChild(menu,"Infantry"),!owned)
    Hud_SetEnabled(Hud_GetChild(menu,"Infantry"),!fdCommandUI.waiting&&!state.infantryOwned&&state.command.supportBuy&&state.cash>=FDRL_INFANTRY_PRICE)
    Hud_SetEnabled(Hud_GetChild(menu,"Drones"),!fdCommandUI.waiting&&(state.mortarOwned||state.command.supportBuy&&state.cash>=FDRL_MORTAR_PRICE))
    array<var> supportButtons
    foreach(string name in ["Infantry","InfantryAttack","InfantryDefend","InfantryUpgrade","Drones"])
    {
        var button=Hud_GetChild(menu,name)
        if(Hud_IsVisible(button) && Hud_IsEnabled(button)) supportButtons.append(button)
    }
    if(supportButtons.len()>1) SetNavLeftRight(supportButtons)
    FDRL_CommandPaint("Infantry"); FDRL_CommandPaint("Drones")
    FDRL_CommandTooltip("","")
    if(fdCommandUI.feedback!="") FDRL_CommandTooltip(fdCommandUI.actionTarget,fdCommandUI.feedback)
    else if(GetFocus()!=null)
    {
        string name=Hud_GetHudName(GetFocus())
        if(name!="" && Hud_IsEnabled(GetFocus())) FDRL_CommandTooltip(name,FDRL_CommandHelp(name))
    }
}
#endif
