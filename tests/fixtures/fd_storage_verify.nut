untyped
global function FDRL_TestStorage

void function FDRL_StorageCheck( var ok, string detail ) { if ( !ok ) throw "Storage: " + detail }

void function FDRL_TestStorage()
{
    table first = FDRL_StoreLoad( "profile" )
    FDRL_StorageCheck( first.ok && first.absent, "isolated profile starts absent" )
    table profile = FDRL_EmptyProfile( "local_test_identity" )
    FDRL_StorageCheck( FDRL_StoreSave( "profile", "local_test_identity", profile ), "first verified profile write" )
    first = FDRL_StoreLoad( "profile" )
    FDRL_StorageCheck( first.ok && !first.absent && first.generation == 1 && FDRL_JSONEqual( first.payload, profile ), "read-back retains identity and nine independent values" )
    profile.aegis.archon = 7
    FDRL_StorageCheck( FDRL_StoreSave( "profile", "local_test_identity", profile ), "second verified profile write" )
    table second = FDRL_StoreLoad( "profile" )
    FDRL_StorageCheck( second.generation == 2 && second.payload.aegis.archon == 7 && second.payload.aegis.ion == 0, "Archon never shares Ion" )
    FDRL_StorageCheck( FDRL_VerifiedWrite( "fd_profile_v1.head.json", { schema = -1 } ), "simulate damaged head" )
    table recovered = FDRL_StoreLoad( "profile" )
    FDRL_StorageCheck( recovered.ok && recovered.generation == 1 && recovered.payload.aegis.archon == 0, "valid previous commit recovers" )
    FDRL_StorageCheck( FDRL_VerifiedWrite( "fd_profile_v1.head.previous.json", { schema = -1 } ), "simulate damaged backup" )
    FDRL_StorageCheck( !FDRL_StoreLoad( "profile" ).ok && !FDRL_StoreSave( "profile", "replacement", FDRL_EmptyProfile( "replacement" ) ), "unknown files refuse reset and overwrite" )
    // Run tombstones cannot revive an abandoned/finished checkpoint.
    table run = { schema = 1, identity = "run_test", unfinished = true, wave = 0 }
    FDRL_StorageCheck(FDRL_VerifiedWrite("fd_run_v1.a.json",{schema=1,kind="run",identity="run_test",generation=1,payload=run}),"simulate interrupted first head write")
    table initial=FDRL_StoreLoad("run")
    FDRL_StorageCheck(initial.ok && !initial.absent && initial.generation==1 && FDRL_JSONEqual(initial.payload,run),"a complete first slot recovers without resetting or overwriting unknown files")
    FDRL_StorageCheck( FDRL_StoreSave( "run", "run_test", run ), "verified run write" )
    FDRL_StorageCheck( FDRL_StoreFinish( "run_test" ), "verified finish marker" )
    table finished = FDRL_StoreLoad( "run" )
    FDRL_StorageCheck( finished.ok && !finished.payload.unfinished, "finished run cannot resume" )
    FDRL_StorageCheck(FDRL_VerifiedWrite(FDRL_FinishPath("run_test"),{schema=-1}),"simulate interrupted finish marker")
    FDRL_StorageCheck(!FDRL_StoreLoad("run").ok && FDRL_StoreFinish("run_test") && !FDRL_StoreLoad("run").payload.unfinished,"corrupt marker blocks resume and a completion retry safely repairs it")
    table replacement = { schema=1, identity="run_replacement", unfinished=true, wave=1 }
    FDRL_StorageCheck(FDRL_StoreSave("run","run_replacement",replacement) && FDRL_StoreFinish("run_replacement"),"replacement finishes independently")
    FDRL_StorageCheck(FDRL_VerifiedWrite("fd_run_v1.head.json",{schema=-1}),"simulate replacement head corruption")
    table older=FDRL_StoreLoad("run")
    FDRL_StorageCheck(older.ok && older.identity=="run_test" && !older.payload.unfinished,"older backup remains finished after later replacement")
    table booleans = { values = [ { v = false }, { v = true } ] }
    FDRL_StorageCheck( FDRL_VerifiedWrite( "wrapped_booleans.json", booleans ), "wrapped native persistence booleans retain their type" )
    print( "[FDRL-STORAGE] PASS native writes/read-back, backup recovery, refused corrupt reset, independent chassis, finish markers and wrapped booleans" )
}
