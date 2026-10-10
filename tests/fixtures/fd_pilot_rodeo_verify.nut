untyped
global function FDPilotRodeoVerify_Init

void function FDPilotRodeoVerify_Init()
{
    AddCallback_EntitiesDidLoad( FDPilotRodeoVerify_Loaded )
}
void function FDPilotRodeoVerify_Loaded() { thread FDPilotRodeoVerify_Run() }
void function FDPilotRodeoVerify_Run()
{
    FDRL_TestPilotRodeo()
    FDRL_TestPilotRodeoUI()
    array<entity> points = GetEntArrayByClass_Expensive( "info_spawnpoint_titan" )
    if ( !points.len() ) throw "Missing native fixture point"
    string preset = FDTitanGuard_Preset( "ion" )
    entity titan = CreateNPCTitan( preset, TEAM_MILITIA, points[0].GetOrigin(), points[0].GetAngles() )
    SetSpawnOption_AISettings( titan, "npc_" + preset )
    titan.ai.titanSpawnLoadout.setFile = preset
    OverwriteLoadoutWithDefaultsForSetFile( titan.ai.titanSpawnLoadout )
    DispatchSpawn( titan )
    OnThreadEnd( function() : ( titan ) { if ( IsValid( titan ) ) titan.Destroy() } )
    titan.SetPlaybackRate( 2.0 )
    titan.SetPlaybackRate( 1.0 )
    if ( FDRL_PilotBatteryCapacity( titan, 1 ) != 1 || FDRL_PilotRodeoScale( titan, titan ) != 1.0 ) throw "Non-player acquired pilot effects"
    FirstPersonSequenceStruct defaults
    if ( defaults.playbackRate != 1.0 ) throw "Native sequences no longer default to 1x"
    print( "[FDRODEO-VERIFY] PASS native playback API, default sequence rate and non-player isolation" )
    entity attacker = CreateNPC( "npc_soldier", TEAM_IMC, points[0].GetOrigin() + <100, 0, 0>, points[0].GetAngles() )
    DispatchSpawn( attacker )
    OnThreadEnd( function() : ( attacker ) { if ( IsValid( attacker ) ) attacker.Destroy() } )
    attacker.s.fdrlFixtureRaider <- false
    attacker.s.fdrlFixtureCount <- 0
    titan.SetMaxHealth( 40000 )
    foreach ( bool owned in [ false, true ] )
    {
        attacker.s.fdrlFixtureRaider = owned
        if ( FDRL_PilotBatteryCapacity( attacker, 1 ) != ( owned ? 3 : 1 ) ) throw "Owner capacity lookup failed"
        foreach ( int count in [ 0, 1, 2, 3 ] )
        {
            if ( !owned && count > 1 ) continue
            attacker.s.fdrlFixtureCount = count
            titan.SetHealth( 40000 )
            titan.GetTitanSoul().SetShieldHealth( 0 )
            SetSoulBatteryCount( titan.GetTitanSoul(), 5 )
            int base = GetSegmentHealthForTitan( titan )
            int expected = count >= ( owned ? 3 : 1 ) ? base / 2 : base
            if ( owned ) expected *= 2
            FDRODEOFixture_Damage( attacker, titan )
            int actual = 40000 - titan.GetHealth()
            if ( actual != expected ) throw format( "Native rodeo damage mismatch owner=%d count=%d actual=%d expected=%d", int( owned ), count, actual, expected )
        }
    }
    print( "[FDRODEO-VERIFY] PASS native damage on enemy Titan: unowned steal/grenade, owned 0/1/2-battery steals, full-capacity grenade; per-owner capacity" )
    // Empty-server props do not establish player animation timing. The native
    // playback setter is checked above; visible timing and interruption cleanup
    // are deliberately left to a connected human gameplay check.
    print( "[FDRODEO-VERIFY] MANUAL player 1P/3P steal timing, interruption cleanup, real battery pickup/use/drop and Tab appearance" )
    print( "[FDRODEO-VERIFY] FINISHED" )
}
