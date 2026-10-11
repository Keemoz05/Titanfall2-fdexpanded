untyped
global function FDSoloLifecycleVerify_Init
void function FDSoloLifecycleVerify_Init()
{
    array<string> difficulties = [ "fd_easy", "fd_normal", "fd_hard", "fd_master", "fd_insane" ]
    int expectedDifficulty = difficulties.find( GetConVarString( "fd_solo_playlist" ) )
    if ( expectedDifficulty < 0 || difficultyLevel != expectedDifficulty || FD_GetDifficultyLevel() != expectedDifficulty )
        throw "FDSOLO-VERIFY selected difficulty mismatch: expected=" + expectedDifficulty + " actual=" + difficultyLevel + " playlistVar=" + FD_GetDifficultyLevel()
    print( "[FDSOLO-VERIFY] PASS selected difficulty " + expectedDifficulty + " / " + GetCurrentPlaylistName() )
    FDRL_VerifySoloIdentities()
    AddClientCommandCallback( "fd_solo_verify_postmatch", bool function( entity p, array<string> args ) { SetGameState( eGameState.Postmatch ); return true } )
    thread FDSoloLifecycleVerify_Run()
}
void function FDSoloLifecycleVerify_Run()
{
    wait 5.0
    float deadline = Time() + 65.0
    while ( Time() < deadline )
    {
        foreach ( entity p in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
        {
            local r = FDRL_Run( p )
            if ( r == null || !PlayerHasModdedTitanLoadout( p ) ) continue
            if ( !NSIsPlayerLocalPlayer( p ) || !GetConVarBool( "fd_solo_active" ) ) throw "Local host not identified"
            if ( r.cash != 0 || r.completed != 0 || r.monarch.count != 0 || r.pilotAugments.len() != 0 || r.titanless ) throw "New Start retained a previous run"
            foreach ( string type, var b in r.builds ) if ( b.augments.len() != 0 || b.ranks.magazine != 0 ) throw "New Start retained a Titan build"
            if ( GetConVarBool( "ns_report_server_to_masterserver" ) || GetConVarInt( "ns_fd_min_numplayers_to_start" ) != 1 ) throw "Solo host configuration wrong"
            print( "[FDSOLO-VERIFY] PASS fresh personal state, Militia host, unlisted solo settings; LAN=" + FDSolo_Address() )
            r.cash = 777
            r.shared.augments.append( "shield_gate" )
            r.shared.ranks.magazine = 3
            FDRL_SyncBuilds( r )
            r.prepared = 0
            r.claimed = 0
            r.equipped = FDFW_Type( GetActiveTitanLoadout( p ).titanClass )
            string before = EncodeJSON( r )
            FDRL_PreWave( 0, true )
            if ( EncodeJSON( r ) != before ) throw "Production retry hook changed ownership"
            print( "[FDSOLO-VERIFY] PASS actual retry preparation retains cash, build/ranks and reward markers" )
            SetConVarInt( "fd_solo_verify_done", 1 )
            for ( int i = 0; i < 80; i++ ) print( "[FDSOLO-VERIFY] lifecycle flush " + i )
            return
        }
        wait 0.1
    }
    throw "FDSOLO-VERIFY lifecycle server check timed out"
}
