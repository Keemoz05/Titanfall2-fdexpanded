// Appended to the isolated native intro client script to inspect actual overlays.
global function FDTestRun_IntroClient
void function FDTestRun_IntroClient()
{
    entity player=GetLocalClientPlayer()
    float deadline=Time()+3.0
    while(Time()<deadline && (player.ContextAction_IsActive() || player.GetParent()!=null || player.IsWeaponDisabled() ||
        (player.GetCinematicEventFlags() & (CE_FLAG_CLASSIC_MP_SPAWNING | CE_FLAG_INTRO)))) WaitFrame()
    if(!FDSolo_FastIntroClient() || file.introJumpingRUI!=null || file.countdownRUI!=null || file.loadoutsRUI!=null ||
        player.ContextAction_IsActive() || player.GetParent()!=null || player.IsWeaponDisabled() ||
        (player.GetCinematicEventFlags() & (CE_FLAG_CLASSIC_MP_SPAWNING | CE_FLAG_INTRO)))
        throw "Fast intro state: fast="+FDSolo_FastIntroClient()+" jump="+(file.introJumpingRUI!=null)+
            " countdown="+(file.countdownRUI!=null)+" loadouts="+(file.loadoutsRUI!=null)+
            " context="+player.ContextAction_IsActive()+" parent="+player.GetParent()+" weaponLock="+player.IsWeaponDisabled()+
            " flags="+player.GetCinematicEventFlags()
    player.ClientCommand("fd_test_run_ack intro")
    print("[FD-TEST-RUN] PASS client intro overlays and Pilot control state")
}
