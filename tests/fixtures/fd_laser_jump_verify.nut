untyped
globalize_all_functions

#if CLIENT
void function FDLaserJump_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_jump_cycle",void function(array<string> args)
    {
        if(args.len()==1) thread FDLaserJump_Input(args[0].tofloat())
    })
}

void function FDLaserJump_Input(float gap)
{
    RunUIScript("FDAbility_CloseMenus")
    entity player=GetLocalClientPlayer()
    player.ClientCommand("+ability 3")
    wait 0.05
    player.ClientCommand("-ability 3")
    wait 0.15
    player.ClientCommand("+ability 3")
    WaitFrame()
    player.ClientCommand("-ability 3")
    wait gap
    player.ClientCommand("+ability 3")
    wait 0.10
    player.ClientCommand("-ability 3")
}
#endif

#if SERVER
void function FDLaserJump_Server(entity player)
{
    var run=FDRL_Run(player)
    run.pilotAugments=["triple_jump"]
    FDRL_Apply(player)
    // Real client input at three cadences. Check velocity after movement has
    // processed, not just the flag set inside the input callback.
    foreach(float gap in [0.016,0.08,0.22])
    {
        float deadline=Time()+5.0
        while(!player.IsOnGround() && Time()<deadline) WaitFrame()
        FDNext_Check(player.IsOnGround(),"jump fixture did not land")
        FDRL_PilotPassivesReset(player)
        ServerToClientStringCommand(player,"fd_jump_cycle "+gap)
        deadline=Time()+2.0
        while(!player.s.fdrlTripleUsed && Time()<deadline) WaitFrame()
        FDNext_Check(player.s.fdrlTripleUsed,"third jump missed at gap="+gap)
        WaitFrame()
        float elapsed=Time()-FDRL_Number(player.s.fdTestJumpAt)
        float expected=270.0-600.0*elapsed // Native pilot gravity: 750 * 0.8.
        print("[FD-NEXT] Jump motion gap="+gap+" before="+player.s.fdTestJumpBefore+" applied="+player.s.fdTestJumpAfter+" after="+player.GetVelocity()+" dt="+elapsed+" expectedZ="+expected)
        FDNext_Check(fabs((expect vector(player.s.fdTestJumpAfter)).z-270.0)<0.01 && player.GetVelocity().z>0.0 && fabs(player.GetVelocity().z-expected)<30.0,
            "third jump flag set without gravity-adjusted lift at gap="+gap+" velocity="+player.GetVelocity())
        float before=player.GetVelocity().z
        FDRL_PilotJumpPressed(player)
        FDNext_Check(fabs(player.GetVelocity().z-before)<0.01,"held/fourth jump added lift")
        wait 0.15
        print("[FD-NEXT] PASS actual client third-jump lift and fourth-jump rejection gap="+gap)
    }
    float deadline=Time()+5.0
    while(!player.IsOnGround() && Time()<deadline) WaitFrame()
    FDNext_Check(player.IsOnGround() && !player.s.fdrlTripleUsed,"landing failed to refill extra jump")
    player.SetOrigin(player.GetOrigin()+<0,0,200>)
    player.SetVelocity(<150,75,0>)
    wait 0.05
    FDRL_PilotDoubleJump(player)
    FDRL_PilotJumpPressed(player)
    FDNext_Check(!player.s.fdrlTripleUsed,"native double-jump press consumed third jump")
    FDRL_PilotJumpReleased(player)
    vector before=player.GetVelocity()
    FDRL_PilotJumpPressed(player)
    FDNext_Check(player.s.fdrlTripleUsed && fabs(player.GetVelocity().z-270.0)<0.01 &&
        fabs(player.GetVelocity().x-before.x)<0.01 && fabs(player.GetVelocity().y-before.y)<0.01,"fresh fast press lost lift or horizontal momentum")
    FDRL_PilotNativeJump(player)
    FDRL_PilotDoubleJump(player)
    FDRL_PilotJumpReleased(player)
    FDNext_Check(player.s.fdrlTripleUsed && !player.s.fdrlTripleArmed,"wall jump refilled extra budget")
    run.pilotAugments=[]
    FDRL_PilotPassivesReset(player)
    FDRL_PilotDoubleJump(player)
    FDRL_PilotJumpReleased(player)
    FDRL_PilotJumpPressed(player)
    FDNext_Check(!player.s.fdrlTripleUsed,"unowned extra jump accepted")
    print("[FD-NEXT] PASS fresh-press ordering, horizontal momentum, landing budget, wall-jump budget and ownership")
    waitthread FDEvolution_Laser(player)
    FDNext_Check("fdEvoLaserPassed" in player.s && player.s.fdEvoLaserPassed,"Laser child did not complete")
    SetConVarInt("fd_next_done",1)
}
#endif
