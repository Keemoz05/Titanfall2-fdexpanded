// Appended to the profile script in an isolated listen test only.
#if SERVER
void function FDProfileBatch_Verify( entity player )
{
    if ( !FDRL_ProfileFlushCurrent( player ) ) throw "[FD-PROFILE-BATCH] FAIL initial verified profile"
    int damageIndex = FDRL_ProfilePaths().find( "titanStats[northstar].titanDamage" )
    int originalDamage = player.GetPersistentVarAsInt( "titanStats[northstar].titanDamage" )
    int baselineSerial = fdrlProfiles.committedSerial[player]
    if ( !FDRL_ProfileFlush( player ) || fdrlProfiles.committedSerial[player] != baselineSerial )
        throw "[FD-PROFILE-BATCH] FAIL unchanged profile wrote another generation"
    float captureAt = Time()
    table paced = FDRL_ProfileCapture( player, true )
    if ( !FDRL_ProfileValid( paced ) || Time() <= captureAt ) throw "[FD-PROFILE-BATCH] FAIL paced collection did not yield"
    print( "[FD-PROFILE-BATCH] PASS unchanged saves skipped; paced collection fields=" + paced.values.len() )

    // Sustained changes must not restart a debounce timer forever. Use the real
    // manager and real client storage/acknowledgement, with a known due time.
    fdrlProfiles.nextRoutine[player] <- Time() + FDRL_PROFILE_COMBAT_INTERVAL
    float started = Time()
    int increments = 0
    while ( Time() - started < 29.0 )
    {
        player.SetPersistentVar( "titanStats[northstar].titanDamage", originalDamage + ++increments )
        wait 1.0
        if ( fdrlProfiles.committedSerial[player] != baselineSerial )
            throw "[FD-PROFILE-BATCH] FAIL routine save ran before 30-second interval"
    }
    float deadline = started + 40.0
    while ( fdrlProfiles.committedSerial[player] == baselineSerial && Time() < deadline )
    {
        player.SetPersistentVar( "titanStats[northstar].titanDamage", originalDamage + ++increments )
        wait 0.2
    }
    if ( fdrlProfiles.committedSerial[player] == baselineSerial || fdrlProfiles.committed[player].values[damageIndex].v <= originalDamage )
        throw "[FD-PROFILE-BATCH] FAIL continuous changes were not saved at the bounded interval"
    print( "[FD-PROFILE-BATCH] PASS 30-second continuous-stat save elapsed=" + (Time()-started) )

    // Same-frame boundary requests share one queue; they bypass the routine due
    // time and retain progress from the failed attempt.
    FDRL_ProfileFlushCurrent( player )
    baselineSerial = fdrlProfiles.committedSerial[player]
    player.SetPersistentVar( "titanStats[northstar].titanDamage", originalDamage + 1000 )
    FDRL_AegisFail()
    table request = fdrlProfiles.queued[player]
    FDRL_ProfileQueue( player )
    if ( fdrlProfiles.queued[player] != request ) throw "[FD-PROFILE-BATCH] FAIL boundary requests created separate workers"
    deadline = Time() + 8.0
    while ( player in fdrlProfiles.queued && Time() < deadline ) wait 0.1
    if ( player in fdrlProfiles.queued || fdrlProfiles.committedSerial[player] == baselineSerial || fdrlProfiles.committed[player].values[damageIndex].v != originalDamage+1000 )
        throw "[FD-PROFILE-BATCH] FAIL boundary save did not verify the latest failed-attempt stats"
    baselineSerial = fdrlProfiles.committedSerial[player]
    if ( !FDRL_ProfileFlush( player ) || fdrlProfiles.committedSerial[player] != baselineSerial )
        throw "[FD-PROFILE-BATCH] FAIL coalesced requests produced an empty repeat save"
    print( "[FD-PROFILE-BATCH] PASS urgent failure save, single worker and no duplicate generation" )

    // A boundary arriving during a routine transfer must be saved again from a
    // fresh capture, rather than being lost behind the older queued snapshot.
    player.SetPersistentVar( "titanStats[northstar].titanDamage", originalDamage + 1500 )
    FDRL_ProfileQueue( player, true )
    deadline = Time() + 8.0
    while ( !(player in fdrlProfiles.pendingAck) && Time() < deadline ) WaitFrame()
    if ( !(player in fdrlProfiles.pendingAck) ) throw "[FD-PROFILE-BATCH] FAIL routine transfer never started"
    request = fdrlProfiles.queued[player]
    player.SetPersistentVar( "titanStats[northstar].titanDamage", originalDamage + 1750 )
    FDRL_ProfileQueue( player )
    if ( fdrlProfiles.queued[player] != request || request.revision != 1 || request.spread )
        throw "[FD-PROFILE-BATCH] FAIL in-flight boundary did not update the existing request"
    deadline = Time() + 12.0
    while ( player in fdrlProfiles.queued && Time() < deadline ) wait 0.1
    if ( player in fdrlProfiles.queued || fdrlProfiles.committed[player].values[damageIndex].v != originalDamage+1750 )
        throw "[FD-PROFILE-BATCH] FAIL in-flight boundary lost newer stats"
    print( "[FD-PROFILE-BATCH] PASS in-flight boundary recaptured and verified newer stats" )

    table verifiedBaseline = fdrlProfiles.committed[player]
    SetConVarBool( "fd_profile_fail_write", true )
    player.SetPersistentVar( "titanStats[northstar].titanDamage", originalDamage + 2000 )
    if ( FDRL_ProfileFlush( player ) || !FDRL_JSONEqual(fdrlProfiles.committed[player],verifiedBaseline) || player in fdrlProfiles.flushing )
        throw "[FD-PROFILE-BATCH] FAIL failed profile commit advanced baseline or retained lock"
    SetConVarBool( "fd_profile_fail_write", false )
    if ( !FDRL_ProfileFlushCurrent( player ) || fdrlProfiles.committed[player].values[damageIndex].v != originalDamage+2000 )
        throw "[FD-PROFILE-BATCH] FAIL retry after failed profile commit"
    print( "[FD-PROFILE-BATCH] PASS failed-write baseline, unlocked retry and verified latest profile" )
}
#endif
