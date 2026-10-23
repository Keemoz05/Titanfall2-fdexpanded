global function FDRL_TestTestingPause

void function FDRL_TestTestingPause()
{
    FDSelectionCheck( !FDRL_LOCAL_CHECKPOINTS_ENABLED, "Local persistence disabled" )
    string uid = "testing_pause"
    table stale = FDRL_NewDocument( uid )
    stale.generation = 9
    stale.run.completed = 3
    stale.run.nextWave = 3
    stale.run.cash = 1234
    stale.run.shared.augments = [ "shield_gate" ]
    stale.run.shared.ranks.magazine = 5
    stale.profile.pdata = { xp = 999 }
    file.loading[uid] <- true
    FDRL_Loaded( uid, stale )
    local live = file.stateByUID[uid]
    FDSelectionCheck( live.generation == 0 && live.run.completed == 0 && live.run.nextWave == 0 && live.run.cash == 0, "Stale wave and cash ignored" )
    FDSelectionCheck( live.run.shared.augments.len() == 0 && live.run.shared.ranks.magazine == 0 && live.profile.pdata.len() == 0, "Old custom build and saved profile ignored" )
    FDSelectionCheck( !( uid in file.loading ), "Fresh initialization finishes synchronously" )
    FDRL_WriteCheckpoint( null, stale )
    FDSelectionCheck( !( uid in file.writing ) && file.documents[uid].generation == 0, "Writer returns before starting I/O" )
    file.loading[uid] <- true
    FDRL_LoadPrevious( uid )
    FDSelectionCheck( file.stateByUID[uid].run.completed == 0, "Previous-file fallback also disabled" )
    FDRL_TestIO( "write" )
    FDSelectionCheck( !file.verifyIO, "Diagnostic cannot write while persistence is paused" )
    live = file.stateByUID[uid]
    live.run.shared.augments.append( "shield_gate" )
    live.run.shared.ranks.magazine = 2
    FDRL_SyncBuilds( live.run )
    live.run.claimed = 1
    FDRL_Cleanup()
    FDRL_Playing()
    FDSelectionCheck( file.stateByUID[uid].run.shared.augments.contains( "shield_gate" ) && file.stateByUID[uid].run.shared.ranks.magazine == 2 && file.stateByUID[uid].run.claimed == 1, "Retry cleanup keeps live ownership, purchases and claim marker" )
    FDSelectionCheck( FDTitanTeam_RespawnDeadline( false, 0.0, 10.0 ) == 0.0, "Initial/retry drop has no delay" )
    FDSelectionCheck( FDTitanTeam_RespawnDeadline( true, 0.0, 10.0 ) == -1.0, "Living slot arms death detection" )
    float deadline = FDTitanTeam_RespawnDeadline( false, -1.0, 10.0 )
    FDSelectionCheck( deadline == 40.0, "Destruction starts 30-second deadline" )
    FDSelectionCheck( FDTitanTeam_RespawnDeadline( false, deadline, 39.99 ) == deadline && 39.99 < deadline, "Repeated checks keep deadline; no early replacement" )
    FDSelectionCheck( FDTitanTeam_RespawnDeadline( false, deadline, 40.0 ) == deadline && 40.0 >= deadline, "Replacement eligible at thirty seconds" )
    FDSelectionCheck( FDTitanTeam_RespawnDeadline( false, deadline, 90.0 ) == deadline, "Blocked landing does not restart countdown" )
    FDSelectionCheck( FDTitanTeam_RespawnDeadline( false, -1.0, 25.0 ) == 55.0 && deadline == 40.0, "Slots have independent deadlines" )
    FDSelectionCheck( FDTitanTeam_RespawnDeadline( false, FDTitanTeam_RespawnDeadline( true, deadline, 80.0 ), 100.0 ) == 130.0, "Later destruction gets a fresh thirty seconds" )
    delete file.stateByUID[uid]
    delete file.documents[uid]
    print( "[FDSELECT-VERIFY] PASS testing pause: stale saves ignored, writer disabled, retry state retained, independent 30s replacement deadlines" )
}
