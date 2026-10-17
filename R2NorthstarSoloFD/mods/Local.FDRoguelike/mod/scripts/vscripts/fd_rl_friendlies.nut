untyped

global function FDRL_FriendlyNamesInit

// Native targetinfo flags: friendly, player-name presentation, Titan and valid
// health-bar target. These only control the RUI; the entity stays an ownerless NPC.
const int FDRL_FRIENDLY_TARGETINFO_FLAGS = 1 | 32 | 64 | 8192

struct {
    table<entity,var> plates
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
    friendlyNames.ready = true
    thread FDRL_FriendlyNamesUpdate()
}

var function FDRL_FriendlyNameplate( entity titan )
{
    // Reuse the complete player Titan nameplate: name, health and shield bars,
    // native font, colors, scaling and position. Do not add a separate text label.
    var plate = RuiCreate( $"ui/targetinfo_titan.rpak", clGlobal.topoFullScreen, RUI_DRAW_HUD, 0 )
    RuiSetString( plate, "targetName", titan.GetTitleForUI() )
    RuiSetString( plate, "targetBossName", titan.GetTitleForUI() )
    RuiSetString( plate, "targetTitle", "" )
    RuiSetString( plate, "targetClanName", "" )
    RuiTrackFloat3( plate, "worldPos", titan, RUI_TRACK_OVERHEAD_FOLLOW )
    RuiTrackFloat( plate, "healthFrac", titan, RUI_TRACK_HEALTH )
    RuiTrackFloat( plate, "shieldFrac", titan, RUI_TRACK_SHIELD_FRACTION )
    return plate
}

void function FDRL_FriendlyNamesUpdate()
{
    while ( true )
    {
        entity viewer = GetLocalViewPlayer()
        array<entity> visible
        if ( IsValid( viewer ) && IsAlive( viewer ) && !( viewer.GetCinematicEventFlags() & CE_FLAG_HIDE_MAIN_HUD ) && !clGlobal.showingScoreboard && !IsWatchingReplay() )
        {
            foreach ( entity titan in GetClientEntArrayBySignifier( "npc_titan" ) )
            {
                if ( !IsAlive( titan ) || titan.IsPhaseShifted() || IsCloaked( titan ) || titan.GetTeam() != viewer.GetTeam() || titan.GetTargetName() != "fd_friendly_npc_titan" || titan.GetTitleForUI() == "" ) continue
                TraceResults sight = TraceLine( viewer.EyePosition(), titan.GetWorldSpaceCenter(), [viewer,titan], TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_NONE )
                if ( sight.fraction < 1.0 ) continue
                visible.append( titan )
                if ( !( titan in friendlyNames.plates ) ) friendlyNames.plates[titan] <- FDRL_FriendlyNameplate( titan )
                var plate = friendlyNames.plates[titan]
                entity soul = titan.GetTitanSoul()
                int flags = FDRL_FRIENDLY_TARGETINFO_FLAGS
                if ( IsValid( soul ) && soul.IsDoomed() ) flags = flags | 256
                RuiSetInt( plate, "tiFlags", flags )
                RuiSetInt( plate, "maxHealth", titan.GetMaxHealth() )
                RuiSetFloat( plate, "worldPosEyeDist", Distance( viewer.EyePosition(), titan.GetWorldSpaceCenter() ) )
                RuiSetGameTime( plate, "lastVisibleTime", Time() )
                RuiSetGameTime( plate, "lastCrosshairTargetTime", Time() )
            }
        }
        array<entity> removed
        foreach ( entity titan, var plate in friendlyNames.plates )
        {
            if ( visible.contains( titan ) ) continue
            RuiDestroy( plate )
            removed.append( titan )
        }
        foreach ( entity titan in removed ) delete friendlyNames.plates[titan]
        wait 0.1
    }
}
