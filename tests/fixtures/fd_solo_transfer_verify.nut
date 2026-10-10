global function FDSoloTransferVerify_Init
void function FDSoloTransferVerify_Init()
{
    thread FDSoloTransferVerify_Run()
}
void function FDSoloTransferVerify_Run()
{
    wait 3.0
    print( "[FDSOLO-VERIFY] polling actual server kits" )
    float deadline = Time() + 65.0
    while ( Time() < deadline )
    {
        foreach ( entity player in GetPlayerArray() )
        {
            if ( !( player in frameworkPlayerLoadouts.playerLoadouts ) ) continue
            foreach ( string ref, frameworkPersistentTitanLoadout loadout in frameworkPlayerLoadouts.playerLoadouts[player] )
            {
                if ( loadout.titanName != "#DEFAULT_TITAN_6" || !PlayerHasModdedTitanLoadout( player ) ) continue
                if ( loadout.loadout.primary != "mp_titanweapon_brute4_quad_rocket" ) throw "Transferred primary is wrong"
                if ( GetPlayerActiveModdedLoadoutName( player ) != ref ) continue
                if ( !( player in frameworkPlayerLoadouts.playerPilotLoadoutOverrides ) || frameworkPlayerLoadouts.playerPilotLoadoutOverrides[player].len() != NUM_PERSISTENT_PILOT_LOADOUTS ) throw "Empty pilot slots not accepted"
                print( "[FDSOLO-VERIFY] PASS actual listen-server Brute4 kit accepted/selected, primary correct and all ten empty pilot slots accepted" )
                // Installed logger buffers its last file block; force the verdict onto disk.
                for ( int flush = 0; flush < 80; flush++ ) print( "[FDSOLO-VERIFY] transfer complete; diagnostic flush " + flush )
                return
            }
        }
        wait 0.1
    }
    foreach ( entity player in GetPlayerArray() )
    {
        print( "[FDSOLO-VERIFY] selected=" + GetPlayerActiveModdedLoadoutName( player ) )
        if ( player in frameworkPlayerLoadouts.playerLoadouts )
            foreach ( string ref, frameworkPersistentTitanLoadout kit in frameworkPlayerLoadouts.playerLoadouts[player] ) print( "[FDSOLO-VERIFY] received=" + ref + " type=" + kit.titanName )
    }
    for ( int flush = 0; flush < 80; flush++ ) print( "[FDSOLO-VERIFY] transfer timed out; diagnostic flush " + flush )
    throw "FDSOLO-VERIFY actual selected kit transfer timed out"
}
