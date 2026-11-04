untyped
globalize_all_functions

table<entity,var> fdrlInfantryBatteryIcons

void function FDRL_InfantryClientInit()
{
    if(GAMETYPE!="fd") return
    RegisterMinimapPackage("npc_soldier",eMinimapObject_npc.AI_PVEOBJECTIVE,$"ui/minimap_object.rpak",FDRL_InfantryMinimap)
    RegisterMinimapPackage("npc_soldier",eMinimapObject_npc.FD_TURRET,$"ui/minimap_object.rpak",FDRL_InfantryMinimap)
    AddServerToClientStringCommandCallback("fd_rl_infantry_hint",FDRL_InfantryHint)
    thread FDRL_InfantryBatteryIcons()
}

void function FDRL_InfantryMinimap(entity npc,var rui)
{
    RuiSetImage(rui,"defaultIcon",$"rui/hud/minimap/compass_icon_small_dot")
    RuiSetImage(rui,"clampedDefaultIcon",$"")
    RuiSetBool(rui,"useTeamColor",false)
    RuiSetFloat3(rui,"iconColor",<0.15,1.0,0.25>)
}

void function FDRL_InfantryHint(array<string> args)
{
    string offer="Tap %use% to accept battery"
    string approach="Titan technician approaching"
    HidePlayerHint(offer)
    HidePlayerHint(approach)
    if(args.len()!=1 || clGlobal.isMenuOpen || clGlobal.isSoloDialogMenuOpen) return
    if(args[0]=="1") AddPlayerHint(0.6,0.0,$"",offer)
    else if(args[0]=="2") AddPlayerHint(0.6,0.0,$"",approach)
}

void function FDRL_InfantryBatteryIcons()
{
    while(true)
    {
        array<entity> ready
        entity viewer=GetLocalViewPlayer()
        if(IsValid(viewer)) foreach(entity npc in GetClientEntArrayBySignifier("npc_soldier"))
        {
            if(!IsAlive(npc) || npc.GetTeam()!=viewer.GetTeam() || npc.GetTargetName()!="fd_militia_support" ||
                npc.Minimap_GetCustomState()!=eMinimapObject_npc.FD_TURRET) continue
            ready.append(npc)
            if(npc in fdrlInfantryBatteryIcons) continue
            var rui=CreateCockpitRui($"ui/battery_overhead_indicator_hud.rpak")
            RuiSetImage(rui,"imageName",$"rui/hud/battery/battery_capture_friendly")
            RuiSetBool(rui,"shouldFadeOut",false)
            RuiSetGameTime(rui,"startTime",Time())
            RuiTrackFloat3(rui,"pos",npc,RUI_TRACK_OVERHEAD_FOLLOW)
            fdrlInfantryBatteryIcons[npc] <- rui
        }
        foreach(entity npc,var rui in clone fdrlInfantryBatteryIcons)
            if(!ready.contains(npc)) { RuiDestroy(rui); delete fdrlInfantryBatteryIcons[npc] }
        wait 0.2
    }
}
