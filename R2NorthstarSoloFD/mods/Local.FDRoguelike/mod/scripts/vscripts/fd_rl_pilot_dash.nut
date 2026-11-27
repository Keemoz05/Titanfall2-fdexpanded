untyped
globalize_all_functions

#if SERVER
void function FDRL_PilotDashUsed(entity player)
{
    if(!IsAlive(player) || player.IsTitan() || !FDRL_PilotHasAugment(player,"pilot_dash")) return
    EmitSoundOnEntityOnlyToPlayer(player,player,"Jumpjet_Jet_Start_1P")
    EmitSoundOnEntityExceptToPlayer(player,player,"Jumpjet_Jet_Start_3P")
}
void function FDRL_PilotDashServerInit()
{
    if(GAMETYPE!="fd") return
    AddCallback_OnPlayerKilled(void function(entity victim,entity attacker,var info)
    {
        if(victim.IsTitan() || !FDRL_PilotHasAugment(victim,"pilot_dash")) return
        var run=FDRL_Run(victim)
        if(run!=null) run.pilotDashPower <- clamp(victim.GetDodgePower(),0.0,100.0)
    })
}
void function FDRL_PilotDashSnapshot(entity player)
{
    var run=FDRL_Run(player)
    if(run==null || !FDRL_PilotHasAugment(player,"pilot_dash") || player.IsTitan() || !IsAlive(player)) return
    if(player.GetPlayerSettingsMods().contains("fdrl_pilot_dash")) run.pilotDashPower <- clamp(player.GetDodgePower(),0.0,100.0)
}
void function FDRL_PilotDashRestore(entity player)
{
    var run=FDRL_Run(player)
    if(run!=null && !player.IsTitan() && FDRL_PilotHasAugment(player,"pilot_dash") && "pilotDashPower" in run)
        player.Server_SetDodgePower(FDRL_Number(run.pilotDashPower))
}
#endif

#if CLIENT
struct
{
    float pressed=-1.0
    bool held=false
    bool owned=false
    array<var> tracks
    array<var> bars
    array arcs
    bool ready=false
    bool wingman=false
} fdPilotDash

table function FDRL_ReticleArcCreate(string trackName,string barName,int start,int count)
{
    table arc={track=HudElement(trackName),bar=HudElement(barName),segments=[],bases=[],widths=[],shown=false}
    for(int i=0;i<count;i++)
    {
        var base=HudElement(trackName+"Segment"+i)
        var fill=HudElement(barName+"Segment"+i)
        // Native image rotation is counterclockwise in screen coordinates.
        float rotation=-45.0+(float(start+i)+0.5)*90.0/40.0
        Hud_SetRotation(base,rotation)
        Hud_SetRotation(fill,rotation)
        arc.segments.append(fill)
        arc.bases.append(base)
        arc.widths.append(Hud_GetBaseWidth(fill))
    }
    return arc
}

// Native image panels share one curve and an unlit solid HUD material.
void function FDRL_ReticleArcPaint(table arc,bool visible,float charge,vector readyColor)
{
    Hud_SetVisible(arc.track,visible)
    Hud_SetVisible(arc.bar,visible && charge>0.0)
    if(!visible && !arc.shown) return
    arc.shown=visible
    foreach(var base in arc.bases) Hud_SetVisible(base,visible)
    if(!visible) foreach(var segment in arc.segments) Hud_Hide(segment)
    if(!visible) return
    for(int i=0;i<arc.segments.len();i++)
    {
        float portion=clamp(charge*float(arc.segments.len())-float(i),0.0,1.0)
        var segment=arc.segments[i]
        Hud_SetVisible(segment,portion>0.0)
        Hud_SetWidth(segment,maxint(1,int(float(arc.widths[i])*portion)))
        if(charge>=0.999) Hud_SetColor(segment,int(readyColor.x),int(readyColor.y),int(readyColor.z),255)
        else Hud_SetColor(segment,235,235,235,255)
    }
}
void function FDRL_PilotDashClientInit()
{
    if(GAMETYPE!="fd") return
    PrecacheHUDMaterial($"vgui/fdrl/reticle_white")
    AddCallback_OnClientScriptInit(FDRL_PilotDashHUDCreate)
    RegisterButtonPressedCallback(KEY_LSHIFT,void function(entity player)
    {
        if(fdPilotDash.held) return
        fdPilotDash.held=true
        fdPilotDash.pressed=Time()
    })
    RegisterButtonReleasedCallback(KEY_LSHIFT,void function(entity player)
    {
        bool tap=fdPilotDash.held && Time()-fdPilotDash.pressed<=0.18
        fdPilotDash.held=false
        if(tap && fdPilotDash.owned && IsValid(player) && IsAlive(player) && !player.IsTitan() &&
            !player.IsPhaseShifted() && player.GetParent()==null && !player.ContextAction_IsActive() &&
            !clGlobal.isMenuOpen && !clGlobal.isSoloDialogMenuOpen && !clGlobal.showingScoreboard)
            thread FDRL_PilotDashInput(player)
    })
}
void function FDRL_PilotDashPacket(table packet)
{
    fdPilotDash.owned="pilotAugments" in packet && expect bool(packet.pilotAugments.contains("pilot_dash"))
    fdPilotDash.wingman="titanless" in packet && expect bool(packet.titanless)
}
void function FDRL_PilotDashHUDCreate(entity unused)
{
    if(fdPilotDash.ready) return
    for(int i=0;i<2;i++)
    {
        fdPilotDash.tracks.append(HudElement("FDRLPilotDashTrack"+i))
        fdPilotDash.bars.append(HudElement("FDRLPilotDashBar"+i))
        fdPilotDash.arcs.append(FDRL_ReticleArcCreate("FDRLPilotDashTrack"+i,"FDRLPilotDashBar"+i,i==0?0:21,19))
    }
    fdPilotDash.ready=true
    thread FDRL_PilotDashHUDThink()
}
void function FDRL_PilotDashHUDThink()
{
    while(true)
    {
        entity player=GetLocalClientPlayer()
        bool visible=fdPilotDash.owned && IsValid(player) && IsAlive(player) && !player.IsTitan() &&
            GetLocalViewPlayer()==player && !clGlobal.isMenuOpen && !clGlobal.isSoloDialogMenuOpen &&
            !clGlobal.showingScoreboard && (player.GetCinematicEventFlags() & CE_FLAG_HIDE_MAIN_HUD)==0
        for(int i=0;i<2;i++)
        {
            float charge=visible?clamp((player.GetDodgePower()-i*50.0)/50.0,0.0,1.0):0.0
            FDRL_ReticleArcPaint(expect table(fdPilotDash.arcs[i]),visible,charge,<0,235,245>)
        }
        WaitFrame()
    }
}
bool function FDRL_ClientWingman() { return fdPilotDash.wingman }
void function FDRL_PilotDashInput(entity player)
{
    if(!IsValid(player) || player.GetDodgePower()<50.0) return
    bool forward=fabs(player.GetInputAxisForward())<0.01 && fabs(player.GetInputAxisRight())<0.01
    OnThreadEnd(void function() : (player,forward)
    {
        if(!IsValid(player)) return
        player.ClientCommand("-dodge")
        if(forward) player.ClientCommand("-forward -9")
    })
    // Use a separate virtual button so releasing this fallback cannot release
    // a physical movement key that the player presses during the dash.
    if(forward) player.ClientCommand("+forward -9")
    player.ClientCommand("+dodge")
    // Keep the native input edge across several simulation ticks. A single
    // rendered frame can merge press/release and swallow the next tap.
    wait 0.12
}
#endif
