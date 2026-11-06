untyped
globalize_all_functions

array<string> function FDRL_CommandChassis() { return ["ion","scorch","northstar","ronin","tone","legion","vanguard"] }
array<string> function FDRL_CommandKits() { return ["arc","core","tether","health"] }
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
    switch(kit) { case "arc": return "Arc Field"; case "core": return "Core Accelerator"; case "tether": return "Tether Layer"; case "health": return "Reinforced Chassis" }
    return "Choose Kit"
}
string function FDRL_CommandKitDetail(string kit)
{
    switch(kit)
    {
        case "arc": return "An electric field damages nearby enemies."
        case "core": return "Earn Core charge 25% faster."
        case "tether": return "Deploy a tether every 20 seconds, up to two active traps."
        case "health": return "Gain 25% more maximum health."
    }
    return "Select a chassis and Kit before calling in."
}

#if SERVER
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
        if(!FDTitanTeam_Command(player,args[1].tointeger(),args[2].tointeger(),args[0],args[3]))
            FDRL_Message(player,NSIsPlayerLocalPlayer(player)?"Order unavailable. Check this Titan's current state.":"Only the host can configure and call team Titans.")
        else player.s.fdrlShopMessage <- ""
    }
    catch(ex) { print("[FD-COMMAND] Rejected order: "+ex) }
    FDRL_PushUI(player,"command")
    return true
}

table function FDRL_CommandState(entity player)
{
    return {host=NSIsPlayerLocalPlayer(player),rows=FDTitanTeam_Status(),mortarCount=FDRL_MortarSnapshot(FDRL_Run(player)).len()}
}

float function FDRL_CommandKitRemaining(entity titan)
{
    return IsValid(titan)&&"fdrlKitReady" in titan.s?clamp(FDRL_Number(titan.s.fdrlKitReady)-Time(),0.0,20.0):20.0
}

void function FDRL_CommandKitAttach(entity titan,string kit,bool fresh=true,float remaining=20.0)
{
    if(!IsValid(titan)) return
    titan.s.fdrlCommandKit <- kit
    titan.s.fdrlKitReady <- Time()+remaining
    if(fresh && kit=="health")
    {
        titan.SetMaxHealth(int(titan.GetMaxHealth()*1.25))
        titan.SetHealth(titan.GetMaxHealth())
    }
    thread FDRL_CommandKitThink(titan)
}

void function FDRL_CommandKitThink(entity titan)
{
    titan.EndSignal("OnDeath")
    titan.EndSignal("OnDestroy")
    svGlobal.levelEnt.EndSignal("CleanUpEntitiesForRoundEnd")
    array<entity> traps
    table visual={field=null}
    OnThreadEnd(void function() : (traps,visual,titan)
    {
        foreach(entity trap in traps) if(IsValid(trap)) trap.Destroy()
        if(IsValid(visual.field)) visual.field.Destroy()
        if(IsValid(titan)) StopSoundOnEntity(titan,"EMP_Titan_Electrical_Field")
    })
    WaitTillHotDropComplete(titan)
    if(titan.s.fdrlCommandKit=="arc")
    {
        visual.field=PlayFXOnEntity($"P_xo_emp_field",titan,"hijack")
        EmitSoundOnEntity(titan,"EMP_Titan_Electrical_Field")
    }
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
            if(traps.len()<2)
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
                    thread FDRL_CommandTrapExpire(trap)
                }
                FDRL_RemoveCarrier(carrier)
            }
            titan.s.fdrlKitReady=Time()+20.0
        }
        wait 0.1
    }
}

void function FDRL_CommandTrapExpire(entity trap)
{
    trap.EndSignal("OnDestroy")
    wait 30.0
    if(IsValid(trap)) trap.Destroy()
}
#endif

#if CLIENT
void function FDRL_CommandClientInit()
{
    if(GAMETYPE!="fd") return
    RegisterButtonPressedCallback(KEY_H,void function(entity player)
    {
        if(IsValid(player)&&IsAlive(player)) RunUIScript("FDRL_CommandToggle")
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
    float nextToggle=0.0
} fdCommandUI
void function FDRL_CommandAddMenu()
{
    AddMenu("FDRLCommandMenu",$"resource/ui/menus/fd_rl_command.menu",FDRL_CommandMenuInit)
}
bool function FDRL_CommandVisible() { return fdCommandUI.menu!=null && GetTopNonDialogMenu()==fdCommandUI.menu }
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
        foreach(string kind in ["chassis","kit","call"])
        {
            string action=kind
            var target=Hud_GetChild(fdCommandUI.menu,kind+i)
            Hud_SetAlpha(target,255)
            RuiSetBool(Hud_GetRui(target),"isVisible",false)
            AddButtonEventHandler(target,UIE_GET_FOCUS,void function(var button) : (slot,action) { FDRL_CommandPaint(action+slot,true) })
            AddButtonEventHandler(target,UIE_LOSE_FOCUS,void function(var button) : (slot,action) { FDRL_CommandPaint(action+slot,false) })
            AddButtonEventHandler(target,UIE_CLICK,void function(var button) : (slot,action) { FDRL_CommandClick(slot,action) })
        }
    }
    foreach(string name in ["Infantry","Drones","Close"])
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
    AddButtonEventHandler(Hud_GetChild(fdCommandUI.menu,"Drones"),UIE_CLICK,void function(var button) { FDRL_CommandBuyUnit("mortar_hunter") })
    AddMenuEventHandler(fdCommandUI.menu,eUIEvent.MENU_OPEN,void function() { SetBlurEnabled(true); FDRL_CommandDraw() })
    AddMenuFooterOption(fdCommandUI.menu,BUTTON_B,"#B_BUTTON_BACK","#BACK")
    RegisterButtonPressedCallback(KEY_H,void function(var unused) { if(FDRL_CommandVisible()) FDRL_CommandToggle() })
}
void function FDRL_CommandUIState(table state,bool open=false)
{
    fdCommandUI.state=state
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
    if(fdCommandUI.waiting || !fdCommandUI.state.command.host) return
    table row=expect table(fdCommandUI.state.command.rows[slot])
    string choice="-"
    if(action!="call")
    {
        array<string> pool=action=="chassis"?FDRL_CommandChassis():FDRL_CommandKits()
        string old=action=="chassis"?expect string(row.nextType):expect string(row.kit)
        int index=pool.find(old)
        choice=pool[(index+1)%pool.len()]
    }
    fdCommandUI.waiting=true
    ClientCommand("cmd fd_command "+action+" "+slot+" "+row.revision+" "+choice)
    FDRL_CommandDraw()
}
void function FDRL_CommandBuyUnit(string kind)
{
    if((kind=="militia_squad" && fdCommandUI.state.infantryOwned) || (kind=="mortar_hunter" && fdCommandUI.state.mortarOwned))
    {
        DialogData dialog
        dialog.header=kind=="militia_squad"?"MILITIA SUPPORT SQUAD":"MORTAR HUNTER DRONES"
        dialog.message=kind=="militia_squad"?fdCommandUI.state.infantryStatus+"\nDefends the Harvester. Survivors heal and missing soldiers return between new waves. Tap Use to accept a technician's battery offer.":"Four drones hunt mortar enemies. New waves restore the squad; repair it free near the Harvester with Use."
        dialog.showPCBackButton=true
        AddDialogButton(dialog,"Back")
        OpenDialog(dialog)
        return
    }
    int price=kind=="militia_squad"?1500:kind=="mortar_hunter"?1000:0
    if(fdCommandUI.waiting || !fdCommandUI.state.canBuy || price==0 || fdCommandUI.state.cash<price) return
    fdCommandUI.waiting=true
    ClientCommand("cmd fd_rl "+kind+" "+fdCommandUI.state.wave)
    FDRL_CommandDraw()
}
asset function FDRL_UnitIcon(string kind)
{
    return kind=="infantry"?$"rui/hud/gametype_icons/fd/fd_icon_grunt":$"rui/hud/gametype_icons/fd/fd_icon_drone"
}
void function FDRL_CommandPaint(string name,var hover=null)
{
    var menu=fdCommandUI.menu
    bool enabled=Hud_IsEnabled(Hud_GetChild(menu,name))
    bool focused=enabled && (hover==null?GetFocus()==Hud_GetChild(menu,name):expect bool(hover))
    FDRL_PanelTint(menu,name+"Frame",focused?<1.0,0.48,0.025>:<0.10,0.10,0.10>,focused?1.0:0.75)
    FDRL_PanelTint(menu,name+"Fill",focused?<0.085,0.065,0.025>:<0.035,0.035,0.035>,0.97)
    Hud_SetColor(Hud_GetChild(menu,name+"Text"),enabled?245:145,focused?184:enabled?245:145,focused?0:enabled?245:145,255)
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
    float left=(Hud_GetWidth(menu)-1100*s)*0.5
    float top=(Hud_GetHeight(menu)-760*s)*0.5
    FDRL_UIRect(Hud_GetChild(menu,"Backdrop"),0,0,Hud_GetWidth(menu),Hud_GetHeight(menu))
    FDRL_PanelTint(menu,"Backdrop",<0,0,0>,0.25)
    FDRL_UIRect(Hud_GetChild(menu,"Surface"),left,top,1100*s,760*s)
    FDRL_PanelTint(menu,"Surface",<0.008,0.008,0.008>,0.92)
    FDRL_UIRect(Hud_GetChild(menu,"Accent"),left,top,4*s,760*s)
    FDRL_PanelTint(menu,"Accent",<1.0,0.48,0.025>,1.0)
    FDRL_UIRect(Hud_GetChild(menu,"Title"),left+32*s,top+22*s,700*s,62*s)
    FDRL_UIRect(Hud_GetChild(menu,"Cash"),left+882*s,top+34*s,124*s,34*s)
    FDRL_UIRect(Hud_GetChild(menu,"CashIcon"),left+840*s,top+33*s,30*s,30*s)
    RuiSetImage(Hud_GetRui(Hud_GetChild(menu,"CashIcon")),"basicImage",$"rui/hud/gametype_icons/bounty_hunt/bh_bonus_icon")
    FDRL_Tint(menu,"CashIcon",<1.0,0.48,0.025>,1.0)
    FDRL_CommandButtonRect("Close",left+1024*s,top+28*s,44*s,44*s)
    Hud_SetText(Hud_GetChild(menu,"CloseText"),"X")
    FDRL_CommandPaint("Close")
    Hud_SetText(Hud_GetChild(menu,"Title"),"REINFORCEMENT COMMAND")
    Hud_SetText(Hud_GetChild(menu,"Cash"),string(state.cash))
    Hud_SetColor(Hud_GetChild(menu,"Cash"),255,184,0,255)
    for(int i=0;i<3;i++)
    {
        table row=expect table(state.command.rows[i])
        float y=top+(104+i*154)*s
        FDRL_UIRect(Hud_GetChild(menu,"Row"+i),left+28*s,y,1044*s,140*s)
        FDRL_PanelTint(menu,"Row"+i,<0.019,0.019,0.019>,0.90)
        FDRL_UIRect(Hud_GetChild(menu,"image"+i),left+42*s,y+14*s,110*s,110*s)
        FDRL_CommandButtonRect("chassis"+i,left+174*s,y+14*s,380*s,48*s)
        FDRL_CommandButtonRect("kit"+i,left+174*s,y+78*s,380*s,48*s)
        FDRL_CommandButtonRect("call"+i,left+838*s,y+14*s,214*s,48*s)
        FDRL_UIRect(Hud_GetChild(menu,"status"+i),left+582*s,y+74*s,470*s,58*s)
        bool alive=row.maximum>0
        bool queuedChassis=alive && row.nextType!=row.type
        bool queuedKit=alive && row.kit!=row.activeKit
        Hud_SetText(Hud_GetChild(menu,"chassis"+i+"Text"),(queuedChassis?"Next: ":"")+FDRL_CommandChassisName(expect string(row.nextType))+"  >")
        Hud_SetText(Hud_GetChild(menu,"kit"+i+"Text"),(queuedKit?"Next: ":"")+FDRL_CommandKitName(expect string(row.kit))+"  >")
        Hud_SetText(Hud_GetChild(menu,"call"+i+"Text"),row.called?(alive?"DEPLOYED":"INBOUND"):"CALL IN")
        foreach(string kind in ["chassis","kit"]) Hud_SetEnabled(Hud_GetChild(menu,kind+i),state.command.host&&!fdCommandUI.waiting)
        Hud_SetEnabled(Hud_GetChild(menu,"call"+i),state.command.host&&!fdCommandUI.waiting&&!row.called&&row.nextType!=""&&row.kit!="")
        string info=""
        if(row.called) info=row.name+(alive?"  /  "+FDRL_CommandChassisName(expect string(row.type))+"\nHP "+row.health+"/"+row.maximum+"   Shield "+row.shield+"/"+row.shieldMax:"  /  "+row.status)
        Hud_SetText(Hud_GetChild(menu,"status"+i),info)
        Hud_SetVisible(Hud_GetChild(menu,"status"+i),row.called)
        string type=alive?expect string(row.type):expect string(row.nextType)
        RuiSetImage(Hud_GetRui(Hud_GetChild(menu,"image"+i)),"basicImage",GetItemImage(type==""?"ion":type))
        FDRL_Tint(menu,"image"+i,<1,1,1>,type==""?0.22:1.0)
        foreach(string kind in ["chassis","kit","call"]) FDRL_CommandPaint(kind+i)
    }
    foreach(int index,string name in ["Infantry","Drones"])
    {
        float x=left+(28+index*532)*s
        float y=top+584*s
        FDRL_CommandButtonRect(name,x,y,512*s,112*s,true)
        FDRL_UIRect(Hud_GetChild(menu,name+"Icon"),x+18*s,y+22*s,64*s,64*s)
        FDRL_UIRect(Hud_GetChild(menu,name+"Detail"),x+100*s,y+56*s,396*s,36*s)
        RuiSetImage(Hud_GetRui(Hud_GetChild(menu,name+"Icon")),"basicImage",FDRL_UnitIcon(index==0?"infantry":"drones"))
        FDRL_Tint(menu,name+"Icon",<1,1,1>,1.0)
    }
    Hud_SetText(Hud_GetChild(menu,"InfantryText"),"INFANTRY")
    Hud_SetText(Hud_GetChild(menu,"DronesText"),"MORTAR HUNTERS")
    Hud_SetText(Hud_GetChild(menu,"InfantryDetail"),state.infantryOwned?"Owned "+state.infantryStatus.slice("Militia Support Squad".len()):"1,500 coins")
    Hud_SetText(Hud_GetChild(menu,"DronesDetail"),state.mortarOwned?state.command.mortarCount+" / 4 drones":"1,000 coins")
    Hud_SetEnabled(Hud_GetChild(menu,"Infantry"),!fdCommandUI.waiting&&(state.infantryOwned || (state.canBuy&&state.cash>=1500)))
    Hud_SetEnabled(Hud_GetChild(menu,"Drones"),!fdCommandUI.waiting&&(state.mortarOwned || (state.canBuy&&state.cash>=1000)))
    FDRL_CommandPaint("Infantry"); FDRL_CommandPaint("Drones")
    FDRL_UIRect(Hud_GetChild(menu,"Footer"),left+32*s,top+712*s,1036*s,32*s)
    Hud_SetText(Hud_GetChild(menu,"Footer"),state.message!=""?state.message:state.command.host?"":"Host controls Titan calls.")
}
#endif
