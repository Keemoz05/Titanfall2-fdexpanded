// Appended only to fd_rl_profile.nut in a disposable test profile.
#if SERVER
table function FDRate_Capture( entity player )
{
    return {xp=clone expect table(fdrlProfiles.profiles[player].aegis),ledger=FDRL_AegisPlayerState(player)}
}
void function FDRate_Reset( entity player )
{
    foreach(string type in FDRL_PROFILE_TYPES) fdrlProfiles.profiles[player].aegis[type]=0
    FDRL_RestoreAegisState(player,{interval={},damage={},awarded=0,attempt=0,summary=false})
}
float function FDRate_Total( entity player )
{
    float total=0.0
    foreach(string type in FDRL_PROFILE_TYPES) total+=FDRL_Number(fdrlProfiles.profiles[player].aegis[type])
    return total
}
void function FDRate_Restore( entity player, table saved )
{
    fdrlProfiles.profiles[player].aegis=clone expect table(saved.xp)
    FDRL_RestoreAegisState(player,expect table(saved.ledger))
}
void function FDRate_Wait()
{
    float deadline=Time()+170.0
    while(Time()<deadline)
    {
        foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA))
            if(player in fdrlProfiles.profiles && IsAlive(player) && GetGameState()==eGameState.Playing && !player.ContextAction_IsActive())
            {
                SetConVarInt("fd_catalog_native_ready",1)
                if(GetConVarInt("fd_catalog_presentation_done")==1)
                {
                    FDRate_Verify(player)
                    SetConVarInt("fd_catalog_done",1)
                    return
                }
            }
        wait 0.1
    }
    print("[FD-AEGIS-RATE] FAIL player/profile/presentation timed out")
}
#endif
