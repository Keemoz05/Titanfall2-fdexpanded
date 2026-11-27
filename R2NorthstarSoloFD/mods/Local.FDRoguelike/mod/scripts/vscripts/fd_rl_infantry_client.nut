untyped
globalize_all_functions

table<entity,var> fdrlInfantryBatteryIcons

void function FDRL_InfantryClientInit()
{
    if(GAMETYPE!="fd") return
    RegisterMinimapPackage("npc_soldier",eMinimapObject_npc.FD_TURRET,$"ui/minimap_object.rpak",FDRL_InfantryMinimap)
    RegisterMinimapPackage("npc_drone",eMinimapObject_npc.AI_PVEOBJECTIVE,$"ui/minimap_object.rpak",FDRL_MortarHunterMinimap)
    thread FDRL_InfantryBatteryIcons()
}

void function FDRL_InfantryMinimap(entity npc,var rui)
{
    RuiSetImage(rui,"defaultIcon",$"rui/hud/minimap/compass_icon_small_dot")
    RuiSetImage(rui,"clampedDefaultIcon",$"")
    RuiSetBool(rui,"useTeamColor",true)
    RuiSetBool(rui,"alwaysShowOnMinimap",true)
}

void function FDRL_MortarHunterMinimap(entity npc,var rui)
{
    FDRL_SupportMinimap(rui,FDRL_MORTAR_HUNTER_ICON)
}

void function FDRL_SupportMinimap(var rui,asset icon)
{
    RuiSetImage(rui,"defaultIcon",icon)
    RuiSetImage(rui,"clampedDefaultIcon",$"")
    RuiSetBool(rui,"useTeamColor",false)
    RuiSetBool(rui,"alwaysShowOnMinimap",true)
    RuiSetFloat3(rui,"iconColor",<0.15,1.0,0.25>)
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
        if(IsValid(viewer)) foreach(entity battery in GetClientEntArrayBySignifier("item_titan_battery"))
        {
            if(battery.GetTeam()!=viewer.GetTeam() || battery.GetTargetName()!="fd_militia_battery" || IsValid(battery.GetParent())) continue
            ready.append(battery)
            if(battery in fdrlInfantryBatteryIcons) continue
            var rui=CreateCockpitRui($"ui/battery_overhead_indicator_hud.rpak")
            RuiSetImage(rui,"imageName",$"rui/hud/battery/battery_capture_friendly")
            RuiSetBool(rui,"shouldFadeOut",false)
            RuiSetGameTime(rui,"startTime",Time())
            RuiTrackFloat3(rui,"pos",battery,RUI_TRACK_ABSORIGIN_FOLLOW)
            fdrlInfantryBatteryIcons[battery] <- rui
        }
        foreach(entity npc,var rui in clone fdrlInfantryBatteryIcons)
            if(!ready.contains(npc)) { RuiDestroy(rui); delete fdrlInfantryBatteryIcons[npc] }
        wait 0.2
    }
}
