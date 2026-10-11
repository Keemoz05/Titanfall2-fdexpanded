untyped
global function FDSharedAnnouncement_Init
void function FDSharedAnnouncement_Init()
{
    AddCallback_EntitiesDidLoad( void function() { thread FDSharedAnnouncement_Run() } )
}
void function FDSharedAnnouncement_Run()
{
    while ( !IsValid( GetLocalClientPlayer() ) || !IsAlive( GetLocalClientPlayer() ) || GetGameState() != eGameState.Playing ) wait 0.1
    wait 5.0
    waitthread FDSharedAnnouncementTest()
}
