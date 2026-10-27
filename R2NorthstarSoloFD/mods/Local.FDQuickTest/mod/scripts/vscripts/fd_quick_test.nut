global function FDQuickTest_Init

void function FDQuickTest_Init()
{
    if ( GAMETYPE != "fd" )
        return
    AddClientCommandCallback( "fd_test_titan", FDQuickTest_DropTitan )
    if ( !FDRL_DEVELOPMENT_ENABLED )
        return
    AddClientCommandCallback( "fd_test_bot", FDQuickTest_PilotTestRetired )
    AddClientCommandCallback( "fd_test_mode", FDQuickTest_PilotTestRetired )
    AddClientCommandCallback( "fd_test_status", FDQuickTest_Status )
    print( "[FDTEST] Ready v0.3.0. Pilot bot tests retired. Human Titan helper: fd_test_titan. NPC team status: fd_titan_status." )
}

bool function FDQuickTest_Allowed( entity player )
{
    return GAMETYPE == "fd" && IsValidPlayer( player ) && player.GetTeam() == TEAM_MILITIA && GetGameState() == eGameState.Playing
}

bool function FDQuickTest_PilotTestRetired( entity player, array<string> args )
{
    if ( !FDRL_DEVELOPMENT_ENABLED || !FDQuickTest_Allowed( player ) )
        return true
    print( "[FDTEST] AI pilot spawning and mode tests are retired. The NPC Titan team spawns automatically. Use cmd fd_titan_status." )
    SendHudMessage( player, "NPC Titan team active; use cmd fd_titan_status", -1, 0.4, 255, 255, 255, 255, 0.2, 4.0, 0.2 )
    return true
}

bool function FDQuickTest_DropTitan( entity player, array<string> args )
{
    if ( !FDQuickTest_Allowed( player ) || !IsAlive( player ) || player.GetParent() )
        return true
    if ( player.IsTitan() || IsValid( player.GetPetTitan() ) )
    {
        print( "[FDTEST] This player already has a Titan." )
        return true
    }
    Point spawnPoint = GetTitanReplacementPoint( player, false )
    thread CreateTitanForPlayerAndHotdrop( player, spawnPoint )
    print( "[FDTEST] Dropping selected Titan for " + player.GetPlayerName() + "; no wave completion required." )
    return true
}

bool function FDQuickTest_Status( entity player, array<string> args )
{
    if ( !FDRL_DEVELOPMENT_ENABLED || !FDQuickTest_Allowed( player ) )
        return true
    foreach ( entity member in GetPlayerArray() )
        print( "[FDTEST] " + member.GetPlayerName() + " team=" + member.GetTeam() + " bot=" + member.IsBot() + " alive=" + IsAlive( member ) + " titan=" + member.IsTitan() + " position=" + member.GetOrigin() )
    return true
}
