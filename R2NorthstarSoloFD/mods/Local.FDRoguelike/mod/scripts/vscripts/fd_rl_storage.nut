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

table function FDRL_StoreLoad( string kind )
{
    string base = "fd_" + kind + "_v1"
    table absent = { ok = true, absent = true, slot = "b", generation = 0, identity = "", payload = {} }
    bool exists = NSDoesFileExist( base + ".head.json" ) || NSDoesFileExist( base + ".head.previous.json" ) ||
        NSDoesFileExist( base + ".a.json" ) || NSDoesFileExist( base + ".b.json" )
    if ( !exists ) return absent
    foreach ( string suffix in [ ".head.json", ".head.previous.json" ] )
    {
        table head = FDRL_ReadRecord( base + suffix )
        if ( !head.ok ) continue
        try
        {
            if ( head.data.schema != 1 || head.data.kind != kind || ![ "a", "b" ].contains( expect string( head.data.slot ) ) ) continue
            table read = FDRL_ReadRecord( base + "." + head.data.slot + ".json" )
            if ( !read.ok || !FDRL_EnvelopeValid( read.data, kind ) || read.data.generation != head.data.generation || read.data.identity != head.data.identity ) continue
            if ( kind == "profile" && ( !FDRL_ProfileValid( read.data.payload ) || read.data.payload.identity != read.data.identity ) ) continue
            // A corrupt finish marker blocks recovery rather than reviving a run.
            if ( kind == "run" && NSDoesFileExist( base + ".finished.json" ) )
            {
                table finish = FDRL_ReadRecord( base + ".finished.json" )
                if ( !finish.ok || !FDRL_FinishRecordValid( finish.data ) ) return { ok = false, absent = false }
                if ( ( finish.data.schema == 1 && finish.data.identity == read.data.identity ) ||
                    ( finish.data.schema == 2 && read.data.identity in finish.data.identities ) ) read.data.payload.unfinished <- false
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
    table old = FDRL_StoreLoad( kind )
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

bool function FDRL_StoreFinish( string identity )
{
    table identities
    if ( NSDoesFileExist( "fd_run_v1.finished.json" ) )
    {
        table old = FDRL_ReadRecord( "fd_run_v1.finished.json" )
        if ( !old.ok || !FDRL_FinishRecordValid( old.data ) ) return false
        if ( old.data.schema == 1 ) identities[old.data.identity] <- true
        else identities = clone expect table( old.data.identities )
    }
    identities[identity] <- true
    return FDRL_VerifiedWrite( "fd_run_v1.finished.json", { schema = 2, identities = identities } )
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
