untyped
global function FDSharedVerify_Init

void function FDSharedVerify_Init()
{
    AddCallback_EntitiesDidLoad( FDSharedVerify_Loaded )
}

void function FDSharedVerify_Loaded()
{
    thread FDSharedVerify_Run()
}

void function FDSharedVerify_Run()
{
    wait 1.0
    try
    {
        FDRL_TestModel()
        FDRL_TestAssets()
        print( "[FDRL-REWORK] FINISHED" )
    }
    catch ( ex ) { print( "[FDRL-REWORK] FAIL " + ex ) }
    // Flush the native log before ending this isolated server.
    wait 1.0
    ServerCommand( "quit" )
}
