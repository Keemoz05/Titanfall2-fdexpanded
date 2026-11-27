// Test-only probe added beside an extracted standalone package. Waits for the
// native main menu, then prints enough lines to flush Northstar's buffered log.
global function FDPackageProbe_Init

void function FDPackageProbe_Init()
{
    thread FDPackageProbe_Wait()
}

void function FDPackageProbe_Wait()
{
    float deadline = Time() + 90.0
    bool reached = false
    while ( Time() < deadline )
    {
        var menu = GetActiveMenu()
        if ( menu != null && menu == GetMenu( "MainMenu" ) )
        {
            reached = true
            break
        }
        WaitFrame()
    }
    if ( reached )
        print( "[FD-PKG] PASS main menu active" )
    else
        print( "[FD-PKG] FAIL main menu not active after 90 seconds" )
    for ( int i = 0; i < 200; i++ )
        print( "[FD-PKG] flush " + i )
}
