#if CLIENT
void function FDSharedAnnouncementTest()
{
    try
    {
        float deadline = Time() + 60.0
        while ( Time() < deadline && ( client.announcementQueue.len() || clGlobal.isAnnouncementActive || clGlobal.announcementQueue.len() ) ) WaitFrame()
        if ( Time() >= deadline ) throw "Native queue did not become idle"
        foreach ( string title in [ "FD queue A", "FD queue B", "FD queue C" ] )
        {
            tempMessage message
            message.title = title
            message.description = "Isolated native queue test"
            message.color = <1,1,1>
            message.priority = 25
            message.style = 8
            message.image = "rui/titan_loadout/tactical/titan_tactical_rearm"
            client.announcementQueue.append( message )
        }
        deadline = Time() + 10.0
        while ( Time() < deadline && ( !clGlobal.isAnnouncementActive || clGlobal.activeAnnouncement.messageText != "FD queue A" ) ) WaitFrame()
        if ( Time() >= deadline ) throw "First queued acquisition never started"
        if ( Announcement_GetPurge( clGlobal.activeAnnouncement ) ) throw "Acquisition purges native announcements"
        wait 0.2
        AnnouncementData interrupt = Announcement_Create( "FD native interrupt" )
        Announcement_SetPriority( interrupt, 1000 )
        Announcement_SetPurge( interrupt, true )
        Announcement_SetDuration( interrupt, 1.0 )
        AnnouncementFromClass( GetLocalClientPlayer(), interrupt )
        wait 0.2
        if ( !clGlobal.isAnnouncementActive || clGlobal.activeAnnouncement.messageText != "FD native interrupt" || client.announcementQueue.len() != 3 ) throw "Queued category advanced while native interruption remained active"
        array<string> observed
        string last = ""
        deadline = Time() + 35.0
        while ( Time() < deadline && client.announcementQueue.len() )
        {
            if ( clGlobal.isAnnouncementActive )
            {
                string title = clGlobal.activeAnnouncement.messageText
                if ( title != last && title.find( "FD queue" ) == 0 )
                {
                    if ( observed.contains( title ) ) throw "Acquisition/category replayed"
                    observed.append( title )
                    if ( clGlobal.announcementQueue.len() != 1 ) throw "Multiple acquisition/category animations submitted together"
                }
                last = title
            }
            WaitFrame()
        }
        if ( client.announcementQueue.len() || observed.len() != 2 || observed[0] != "FD queue B" || observed[1] != "FD queue C" ) throw "Interrupted queue did not complete B then C"
        print( "[FDRL-REWORK] QUEUE PASS actual native completion, interruption, serial acquisition/category messages" )
    }
    catch ( ex ) { print( "[FDRL-REWORK] FAIL QUEUE " + ex ) }
    for ( int i = 0; i < 80; i++ ) print( "[FDRL-REWORK] queue log flush " + i )
}
#endif
