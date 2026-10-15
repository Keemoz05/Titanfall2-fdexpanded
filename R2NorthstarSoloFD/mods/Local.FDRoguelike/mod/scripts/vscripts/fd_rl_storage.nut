untyped

globalize_all_functions

// The profile is local to each client. Only the listen host owns the team run.
// A verified head names a verified slot. The inactive slot is the only data
// overwritten by a write; the last committed slot survives an interrupted write.
table fdrlStorageBusy
int fdrlStorageSerial = 0

bool function FDRL_JSONEqual( var a, var b )
{
    if ( typeof a != typeof b ) return false
    if ( typeof a == "table" || typeof a == "array" )
    {
        if ( a.len() != b.len() ) return false
        foreach ( key, value in a )
        {
            if ( typeof a == "table" && !( key in b ) ) return false
            if ( !FDRL_JSONEqual( value, b[key] ) ) return false
        }
        return true
    }
    return a == b
}

table function FDRL_ReadRecord( string path )
{
    table result = { done = false, ok = false, data = {} }
    NSLoadJSONFile( path, void function( table data ) : ( result )
    { result.data = data; result.ok = true; result.done = true },
        void function() : ( result ) { result.done = true } )
    float deadline = Time() + 12.0
    while ( !result.done && Time() < deadline ) WaitFrame()
    return result
}

bool function FDRL_VerifiedWrite( string path, table data )
{
    try { NSSaveJSONFile( path, data ) }
    catch ( ex ) { print( "[FDRL-STORAGE] WRITE FAILED " + path + ": " + ex ); return false }
    float deadline = Time() + 12.0
    while ( Time() < deadline )
    {
        wait 0.1
        table read = FDRL_ReadRecord( path )
        if ( read.ok && FDRL_JSONEqual( data, read.data ) ) return true
    }
    print( "[FDRL-STORAGE] READ-BACK FAILED " + path )
    return false
}

bool function FDRL_EnvelopeValid( var value, string kind )
{
    try
    {
        return typeof value == "table" && value.schema == 1 && value.kind == kind &&
            typeof value.generation == "int" && value.generation > 0 &&
            typeof value.identity == "string" && value.identity.len() > 0 && value.identity.len() <= 80 &&
            typeof value.payload == "table"
    }
    catch ( ex ) { return false }
}

table function FDRL_StoreLoad( string kind, bool validateCheckpoint = false )
{
    string base = "fd_" + kind + "_v1"
    table absent = { ok = true, absent = true, slot = "b", generation = 0, identity = "", payload = {} }
    bool exists = NSDoesFileExist( base + ".head.json" ) || NSDoesFileExist( base + ".head.previous.json" ) ||
        NSDoesFileExist( base + ".a.json" ) || NSDoesFileExist( base + ".b.json" )
    if ( !exists ) return absent
    foreach ( string suffix in [ ".head.json", ".head.previous.json", ".initial" ] )
    {
        table head
        if ( suffix == ".initial" )
        {
            // A failed first head write has no older commit. Recover its only
            // complete generation-one slot, after the normal payload checks.
            bool a = NSDoesFileExist(base+".a.json")
            bool b = NSDoesFileExist(base+".b.json")
            if ( a == b ) continue
            string slot = a ? "a" : "b"
            table orphan = FDRL_ReadRecord(base+"."+slot+".json")
            if ( !orphan.ok || !FDRL_EnvelopeValid(orphan.data,kind) || orphan.data.generation!=1 ) continue
            head = {ok=true,data={schema=1,kind=kind,slot=slot,generation=1,identity=orphan.data.identity}}
        }
        else head = FDRL_ReadRecord( base + suffix )
        if ( !head.ok ) continue
        try
        {
            if ( head.data.schema != 1 || head.data.kind != kind || ![ "a", "b" ].contains( expect string( head.data.slot ) ) ) continue
            table read = FDRL_ReadRecord( base + "." + head.data.slot + ".json" )
            if ( !read.ok || !FDRL_EnvelopeValid( read.data, kind ) || read.data.generation != head.data.generation || read.data.identity != head.data.identity ) continue
            if ( kind == "profile" && ( !FDRL_ProfileValid( read.data.payload ) || read.data.payload.identity != read.data.identity ) ) continue
            #if SERVER
                if ( kind == "run" && validateCheckpoint && ( !FDRL_CheckpointValid(read.data.payload) || read.data.payload.identity != read.data.identity ) ) continue
            #else
                if ( kind == "run" && validateCheckpoint && ( !FDRL_RunMetadataValid(read.data.payload) || read.data.payload.identity != read.data.identity ) ) continue
            #endif
            // A corrupt finish marker blocks recovery rather than reviving a run.
            if ( kind == "run" && NSDoesFileExist( base + ".finished.json" ) )
            {
                table finish = FDRL_ReadRecord( base + ".finished.json" )
                if ( !finish.ok || !FDRL_FinishRecordValid( finish.data ) ) return { ok = false, absent = false }
                if ( ( finish.data.schema == 1 && finish.data.identity == read.data.identity ) ||
                    ( finish.data.schema == 2 && read.data.identity in finish.data.identities ) ) read.data.payload.unfinished <- false
            }
            if ( kind == "run" )
            {
                string marker = FDRL_FinishPath(expect string(read.data.identity))
                if ( NSDoesFileExist(marker) )
                {
                    table finish = FDRL_ReadRecord(marker)
                    if ( !finish.ok || !FDRL_FinishRecordValid(finish.data) || finish.data.identity != read.data.identity ) return {ok=false,absent=false}
                    read.data.payload.unfinished <- false
                }
            }
            return { ok = true, absent = false, slot = head.data.slot, generation = read.data.generation,
                identity = read.data.identity, payload = read.data.payload, head = head.data }
        }
        catch ( ex ) { print( "[FDRL-STORAGE] INVALID " + base + suffix + ": " + ex ) }
    }
    print( "[FDRL-STORAGE] LOAD FAILED " + kind + "; existing files preserved" )
    return { ok = false, absent = false }
}

bool function FDRL_StoreSave( string kind, string identity, table payload )
{
    while ( kind in fdrlStorageBusy ) WaitFrame()
    int token = ++fdrlStorageSerial
    fdrlStorageBusy[kind] <- token
    OnThreadEnd( void function() : ( kind, token )
    { if ( kind in fdrlStorageBusy && fdrlStorageBusy[kind] == token ) delete fdrlStorageBusy[kind] } )
    bool ok = false
    try { ok = FDRL_StoreSaveLocked( kind, identity, payload ) }
    catch ( ex ) { print( "[FDRL-STORAGE] SAVE FAILED " + kind + ": " + ex ) }
    if ( kind in fdrlStorageBusy && fdrlStorageBusy[kind] == token ) delete fdrlStorageBusy[kind]
    return ok
}

bool function FDRL_StoreSaveLocked( string kind, string identity, table payload )
{
    // Real checkpoint writes recover a valid older head before choosing a slot.
    table old = FDRL_StoreLoad( kind, kind=="run" && FDRL_RunMetadataValid(payload) )
    if ( !old.ok ) return false
    string base = "fd_" + kind + "_v1"
    string slot = old.slot == "a" ? "b" : "a"
    int generation = expect int( old.generation ) + 1
    table envelope = { schema = 1, kind = kind, identity = identity, generation = generation, payload = payload }
    if ( !FDRL_VerifiedWrite( base + "." + slot + ".json", envelope ) ) return false
    if ( !old.absent && !FDRL_VerifiedWrite( base + ".head.previous.json", expect table( old.head ) ) ) return false
    table head = { schema = 1, kind = kind, identity = identity, generation = generation, slot = slot }
    if ( !FDRL_VerifiedWrite( base + ".head.json", head ) ) return false
    print( "[FDRL-STORAGE] VERIFIED " + kind + " generation=" + generation )
    return true
}

string function FDRL_FinishPath( string identity )
{
    // Hex encoding keeps arbitrary validated identities inside this mod's save folder.
    return "fd_run_finished_" + FDRL_HexEncode(identity) + ".json"
}

bool function FDRL_StoreFinish( string identity )
{
    if ( identity.len()<1 || identity.len()>80 ) return false
    string path = FDRL_FinishPath(identity)
    if ( NSDoesFileExist(path) )
    {
        table previous = FDRL_ReadRecord(path)
        if ( previous.ok && FDRL_FinishRecordValid(previous.data) && previous.data.identity == identity ) return true
        // Retrying completion may repair this run's interrupted marker. It can
        // only finish the same identity; it never makes a run resumable.
    }
    // Each run has an immutable marker. Finishing another run cannot overwrite
    // earlier markers and allow a recovered backup to revive a finished run.
    return FDRL_VerifiedWrite(path,{schema=1,identity=identity})
}

bool function FDRL_FinishRecordValid( var data )
{
    try
    {
        if ( data.schema == 1 ) return typeof data.identity == "string" && data.identity.len() > 0
        if ( data.schema != 2 || typeof data.identities != "table" ) return false
        foreach ( key, value in data.identities ) if ( typeof key != "string" || typeof value != "bool" || !value ) return false
        return true
    }
    catch ( ex ) { return false }
}
