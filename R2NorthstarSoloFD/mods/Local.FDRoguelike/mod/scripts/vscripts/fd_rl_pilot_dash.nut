untyped
globalize_all_functions

#if SERVER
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
    bool wingman=false
} fdPilotDash
void function FDRL_PilotDashClientInit()
{
    if(GAMETYPE!="fd") return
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
