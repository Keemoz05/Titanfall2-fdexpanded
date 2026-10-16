untyped

global function FDRL_FriendlyNamesInit

struct {
    array<var> labels
    bool ready = false
} friendlyNames

void function FDRL_FriendlyNamesInit()
{
    if ( GAMETYPE != "fd" ) return
    AddCallback_OnClientScriptInit( FDRL_FriendlyNamesCreate )
}

void function FDRL_FriendlyNamesCreate( entity player )
{
    if ( friendlyNames.ready ) return
    for ( int i = 0; i < 3; i++ )
    {
        var label = HudElement( "FDRLFriendlyName" + i )
        label.SetClampToScreen( CLAMP_NONE )
        label.SetHideOnEntityOverheadCloak( true )
        friendlyNames.labels.append( label )
    }
    friendlyNames.ready = true
    thread FDRL_FriendlyNamesUpdate()
}

void function FDRL_FriendlyNamesUpdate()
{
    while ( true )
    {
        entity viewer = GetLocalViewPlayer()
        int slot = 0
        if ( IsValid( viewer ) && IsAlive( viewer ) && !( viewer.GetCinematicEventFlags() & CE_FLAG_HIDE_MAIN_HUD ) && !clGlobal.showingScoreboard && !IsWatchingReplay() )
        {
            foreach ( entity titan in GetClientEntArrayBySignifier( "npc_titan" ) )
            {
                if ( slot >= friendlyNames.labels.len() ) break
                if ( !IsAlive( titan ) || titan.GetTeam() != viewer.GetTeam() || titan.GetTargetName() != "fd_friendly_npc_titan" ) continue
                string name = titan.GetTitleForUI()
                if ( name == "" ) continue
                TraceResults sight = TraceLine( viewer.EyePosition(), titan.GetWorldSpaceCenter(), [viewer,titan], TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_NONE )
                if ( sight.fraction < 1.0 ) continue
                var label = friendlyNames.labels[slot++]
                // Use the native overhead anchor and font. The bottom of the
                // label sits above the existing health bar, without replacing it.
                label.SetEntityOverhead( titan, <0,0,28>, 0.5, 1.0 )
                Hud_SetText( label, name )
                Hud_Show( label )
            }
        }
        for ( int i = slot; i < friendlyNames.labels.len(); i++ ) Hud_Hide( friendlyNames.labels[i] )
        wait 0.1
    }
}
