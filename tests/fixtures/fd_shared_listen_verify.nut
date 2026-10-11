untyped
global function FDSharedListen_Init
void function FDSharedListen_Init()
{
    AddCallback_EntitiesDidLoad( void function() { thread FDSharedListen_Run() } )
}
void function FDSharedListen_Run()
{
    float deadline = Time() + 150.0
    entity player = null
    while ( Time() < deadline )
    {
        foreach ( entity candidate in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
            if ( IsAlive( candidate ) && !candidate.ContextAction_IsActive() && GetGameState() == eGameState.Playing && FDRL_Run( candidate ) != null && FDRL_Run( candidate ).prepared >= 0 ) player = candidate
        if ( IsValid( player ) ) break
        wait 0.1
    }
    try
    {
        if ( !IsValid( player ) ) throw "Live player/wave preparation timed out"
        player.SetInvulnerable()
        FDRL_TestModel()
        FDRL_TestAssets()
        waitthread FDRL_VerifySharedPlayer( player )
        if ( GetConVarInt( "fd_shared_player_done" ) != 1 ) throw "Player test thread did not finish successfully"
        print( "[FDRL-REWORK] FINISHED PLAYER" )
    }
    catch ( ex ) { print( "[FDRL-REWORK] FAIL PLAYER " + ex ) }
    for ( int i = 0; i < 80; i++ ) print( "[FDRL-REWORK] player log flush " + i )
}
