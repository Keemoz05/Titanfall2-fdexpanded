untyped
globalize_all_functions

// Keep the integer XP APIs used by native progression unchanged. This read-only
// display uses the profile's fractional XP and the game's actual rank thresholds.
table function FDRL_AegisProgress( float xp )
{
    float maximum = float(FD_TitanGetMaxXP("ion"))
    xp = clamp(xp, 0.0, maximum)
    int rank = FD_TitanGetLevelForXP("ion", int(floor(xp + 0.00001)))
    bool capped = rank >= FD_TitanGetMaxLevel("ion")
    float start = float(FD_TitanGetXPForLevel("ion", rank))
    float goal = capped ? maximum : float(FD_TitanGetXPForLevel("ion", rank + 1))
    return {rank=rank, xp=xp, earned=xp-start, needed=goal-start, remaining=max(0.0,goal-xp), fraction=capped ? 1.0 : clamp((xp-start)/max(1.0,goal-start),0.0,1.0), capped=capped}
}

string function FDRL_StatusTitanName( string type )
{
    if ( type == "vanguard" ) return "MONARCH"
    return type.toupper()
}

#if SERVER
void function FDRL_StatusServerInit()
{
    if ( GAMETYPE == "fd" ) thread FDRL_StatusManager()
}

void function FDRL_StatusManager()
{
    table<entity,table> sent
    while ( true )
    {
        foreach ( entity old, table unused in clone sent ) if ( !IsValid(old) ) delete sent[old]
        array friendlies = FDTitanTeam_Status()
        foreach ( entity player in GetPlayerArrayOfTeam(TEAM_MILITIA) )
        {
            if ( !(player in sent) ) sent[player] <- {aegis="", xp={}, friendly=["","",""], refreshed=0.0}
            local previous = sent[player]
            bool refresh = Time() >= previous.refreshed
            foreach ( string chassis in FDRL_TYPES )
            {
                string xp = format("%.6f",FDRL_ServerAegisExactXP(player,chassis))
                if ( refresh || !(chassis in previous.xp) || previous.xp[chassis] != xp )
                {
                    ServerToClientStringCommand(player,"fd_rl_aegis_xp " + chassis + " " + xp)
                    previous.xp[chassis] <- xp
                }
            }
            string type = FDRL_Type(player)
            entity pet = player.GetPetTitan()
            if ( !player.IsTitan() && IsValid(pet) && IsAlive(pet) ) type = FDRL_TitanType(pet)
            if ( FDRL_TYPES.contains(type) )
            {
                string aegis = type + " " + format("%.6f",FDRL_ServerAegisExactXP(player,type)) + " " + (GetConVarBool("fd_rl_local_progression") ? "1" : "0")
                if ( refresh || previous.aegis != aegis )
                {
                    ServerToClientStringCommand(player,"fd_rl_aegis_hud " + aegis)
                    previous.aegis = aegis
                }
            }
            for ( int i = 0; i < 3; i++ )
            {
                string row = i < friendlies.len() ? FDRL_HexEncode(EncodeJSON(friendlies[i])) : "clear"
                if ( refresh || previous.friendly[i] != row )
                {
                    ServerToClientStringCommand(player,"fd_rl_friendly " + i + " " + row)
                    previous.friendly[i] = row
                }
            }
            if ( refresh ) previous.refreshed = Time() + 5.0
        }
        wait 0.25
    }
}
#endif

#if CLIENT
struct {
    bool ready = false
    string type = ""
    float xp = 0.0
    bool enabled = false
    var title
    var progress
    var detail
    var track
    var bar
} fdrlAegisHUD

void function FDRL_StatusClientInit()
{
    if ( GAMETYPE != "fd" ) return
    AddServerToClientStringCommandCallback("fd_rl_aegis_hud", FDRL_AegisHUDCommand)
    AddServerToClientStringCommandCallback("fd_rl_aegis_xp", FDRL_AegisXPCommand)
    AddCallback_OnClientScriptInit(FDRL_AegisHUDCreate)
}

void function FDRL_AegisXPCommand( array<string> args )
{
    if ( args.len() != 2 || !FDRL_TYPES.contains(args[0]) ) return
    try
    {
        float xp = args[1].tofloat()
        if ( !(xp >= 0.0 && xp <= float(FD_TitanGetMaxXP("ion"))) ) return
        FDRL_SetAegisDisplayValue(args[0],xp)
        RunUIScript("FDRL_AegisDisplayXP",args[0],xp)
    }
    catch ( ex ) { print("[FD-STATUS] Rejected Aegis XP packet: " + ex) }
}

void function FDRL_AegisHUDCommand( array<string> args )
{
    if ( args.len() != 3 || !FDRL_TYPES.contains(args[0]) || !["0","1"].contains(args[2]) ) return
    try
    {
        float xp = args[1].tofloat()
        if ( !(xp >= 0.0 && xp <= float(FD_TitanGetMaxXP("ion"))) ) return
        fdrlAegisHUD.type = args[0]
        fdrlAegisHUD.xp = xp
        fdrlAegisHUD.enabled = args[2] == "1"
    }
    catch ( ex ) { print("[FD-STATUS] Rejected Aegis packet: " + ex) }
}

void function FDRL_AegisHUDCreate( entity player )
{
    if ( fdrlAegisHUD.ready ) return
    fdrlAegisHUD.title = HudElement("FDRLAegisTitle")
    fdrlAegisHUD.progress = HudElement("FDRLAegisProgress")
    fdrlAegisHUD.detail = HudElement("FDRLAegisDetail")
    fdrlAegisHUD.track = HudElement("FDRLAegisTrack")
    fdrlAegisHUD.bar = HudElement("FDRLAegisBar")
    fdrlAegisHUD.ready = true
    thread FDRL_AegisHUDRender()
}

void function FDRL_AegisHUDRender()
{
    while ( true )
    {
        entity viewer = GetLocalViewPlayer()
        bool visible = fdrlAegisHUD.enabled && fdrlAegisHUD.type != "" && IsValid(viewer) && IsAlive(viewer) && GetGameState() == eGameState.Playing && !clGlobal.showingScoreboard && !clGlobal.isMenuOpen && !clGlobal.isSoloDialogMenuOpen && !IsWatchingReplay() && !(viewer.GetCinematicEventFlags() & CE_FLAG_HIDE_MAIN_HUD)
        foreach ( var element in [fdrlAegisHUD.title,fdrlAegisHUD.progress,fdrlAegisHUD.detail,fdrlAegisHUD.track,fdrlAegisHUD.bar] ) Hud_SetVisible(element,visible)
        if ( visible )
        {
            table p = FDRL_AegisProgress(fdrlAegisHUD.xp)
            Hud_SetText(fdrlAegisHUD.title,"AEGIS - " + FDRL_StatusTitanName(fdrlAegisHUD.type) + "  |  RANK " + p.rank)
            Hud_SetText(fdrlAegisHUD.progress,p.capped ? "MAX RANK" : format("%.3f / %.0f XP  |  %.1f%%",p.earned,p.needed,p.fraction*100.0))
            Hud_SetText(fdrlAegisHUD.detail,p.capped ? format("%.3f total XP",p.xp) : format("%.3f XP to rank %d",p.remaining,p.rank+1))
            Hud_SetScaleX(fdrlAegisHUD.bar,p.fraction)
        }
        wait 0.1
    }
}
#endif

#if UI
table<var,string> fdrlAegisMenus

void function FDRL_AegisDisplayXP( string type, float xp )
{
    FDRL_SetAegisDisplayValue(type,xp)
    foreach ( var menu, string chassis in fdrlAegisMenus )
        if ( chassis == type ) FDRL_AegisMenuLabel(menu,chassis)
}

void function FDRL_AegisMenuProgress( var panel, string type )
{
    var menu = Hud_GetParent(Hud_GetParent(panel))
    FDRL_AegisMenuLabel(menu,type)
    if ( !Hud_HasChild(menu,"FDFWAegisProgress") ) return
    var label = Hud_GetChild(menu,"FDFWAegisProgress")
    float scale = float(Hud_GetWidth(panel))/800.0
    Hud_SetPos(label,Hud_GetAbsX(panel)-Hud_GetAbsX(menu)+int(20.0*scale),Hud_GetAbsY(panel)-Hud_GetAbsY(menu)+int(99.0*scale))
    Hud_SetSize(label,int(760.0*scale),int(26.0*scale))
}

void function FDRL_AegisMenuLabel( var menu, string type )
{
    type = FDFW_Type(type)
    if ( !Hud_HasChild(menu,"FDFWAegisProgress") ) return
    var label = Hud_GetChild(menu,"FDFWAegisProgress")
    bool visible = FDFW_IsFDContext() && GetConVarBool("fd_rl_local_progression")
    Hud_SetVisible(label,visible)
    fdrlAegisMenus[menu] <- type
    if ( !visible ) return
    table p = FDRL_AegisProgress(FDRL_AegisExactXP(GetUIPlayer(),type))
    string progress = p.capped ? format("MAX RANK  |  %.3f total XP",p.xp) : format("%.3f / %.0f XP  |  %.1f%%  |  %.3f XP to rank %d",p.earned,p.needed,p.fraction*100.0,p.remaining,p.rank+1)
    Hud_SetText(label,progress)
    if ( Hud_HasChild(menu,"TitanName") && Hud_HasChild(menu,"BtnSub0") )
    {
        var name = Hud_GetChild(menu,"TitanName")
        float scale = float(Hud_GetWidth(name))/550.0
        Hud_SetPos(label,Hud_GetAbsX(name)-Hud_GetAbsX(menu),Hud_GetAbsY(Hud_GetChild(menu,"BtnSub0"))-Hud_GetAbsY(menu)-int(32.0*scale))
        Hud_SetSize(label,Hud_GetWidth(name),int(26.0*scale))
    }
}
#endif
