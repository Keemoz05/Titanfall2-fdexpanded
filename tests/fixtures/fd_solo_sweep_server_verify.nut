global function FDSoloLifecycleVerify_Init
void function FDSoloLifecycleVerify_Init()
{
    thread FDSoloSweepServer_Run()
}
void function FDSoloSweepServer_Run()
{
    wait 2.0
    float deadline = Time() + 60.0
    while ( Time() < deadline )
    {
        foreach ( entity p in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
        {
            if ( !p.hasConnected ) continue
            if ( !NSIsPlayerLocalPlayer( p ) || !GetConVarBool( "fd_solo_active" ) || WaveSpawnEvents.len() == 0 ) throw "Sweep host/wave registry wrong"
            array<string> difficulties = [ "fd_easy", "fd_normal", "fd_hard", "fd_master", "fd_insane" ]
            int expectedDifficulty = difficulties.find( GetConVarString( "fd_solo_playlist" ) )
            if ( !FDSolo_ValidPair( GetMapName(), GetCurrentPlaylistName() ) || expectedDifficulty < 0 || difficultyLevel != expectedDifficulty || FD_GetDifficultyLevel() != expectedDifficulty ) throw "Selected difficulty wrong: expected=" + expectedDifficulty + " actual=" + difficultyLevel
            print( "[FDSOLO-VERIFY] PASS native wave registry " + GetMapName() + " / " + GetCurrentPlaylistName() + " waves=" + WaveSpawnEvents.len() + " LAN=" + FDSolo_Address() )
            SetConVarInt( "fd_solo_verify_done", 1 )
            return
        }
        wait 0.1
    }
    throw "FDSOLO-VERIFY sweep server timed out"
}
