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

string function FDRL_AegisProgressText( float xp )
{
    table p = FDRL_AegisProgress(xp)
    return p.capped ? "Max Aegis rank" : format("%d XP to rank %d",int(ceil(p.remaining)),p.rank+1)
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
            if (!FDRL_ServerProfileReady(player)) continue
            if ( !(player in sent) ) sent[player] <- {xp={}, friendly=["","",""], refreshed=0.0}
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
            for ( int i = 0; i < 3; i++ )
            {
                string row = "clear"
                if(i < friendlies.len() && friendlies[i].called)
                {
                    // Keep Command-only fields out of EntityStatus's bounded packet.
                    table hudRow={called=true}
                    foreach(string key in ["name","role","type","doomed","health","maximum","shield","shieldMax","remaining"])
                        hudRow[key] <- friendlies[i][key]
                    row=FDRL_HexEncode(EncodeJSON(hudRow))
                }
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
void function FDRL_StatusClientInit()
{
    if ( GAMETYPE != "fd" ) return
    AddServerToClientStringCommandCallback("fd_rl_aegis_xp", FDRL_AegisXPCommand)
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
    Hud_SetText(label,FDRL_AegisProgressText(FDRL_AegisExactXP(GetUIPlayer(),type)))
    if ( Hud_HasChild(menu,"TitanName") && Hud_HasChild(menu,"BtnSub0") )
    {
        var name = Hud_GetChild(menu,"TitanName")
        float scale = float(Hud_GetWidth(name))/550.0
        Hud_SetPos(label,Hud_GetAbsX(name)-Hud_GetAbsX(menu),Hud_GetAbsY(Hud_GetChild(menu,"BtnSub0"))-Hud_GetAbsY(menu)-int(32.0*scale))
        Hud_SetSize(label,Hud_GetWidth(name),int(26.0*scale))
    }
}
#endif
