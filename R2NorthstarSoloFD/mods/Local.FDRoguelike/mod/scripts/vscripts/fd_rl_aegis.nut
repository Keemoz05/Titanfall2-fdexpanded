untyped
globalize_all_functions

table fdrlLocalAegis

int function FDRL_AegisXP( entity player, string type )
{
    type = FDFW_Type( type )
    #if SERVER
        return FDRL_ServerAegisXP( player, type )
    #else
        return type in fdrlLocalAegis ? int( floor( FDRL_AegisNumber( fdrlLocalAegis[type] ) + 0.00001 ) ) : 0
    #endif
}

float function FDRL_AegisNumber( var value ) { return typeof value == "int" ? float( expect int( value ) ) : expect float( value ) }

float function FDRL_AegisExactXP( entity player, string type )
{
    type = FDFW_Type(type)
    #if SERVER
        return FDRL_ServerAegisExactXP(player,type)
    #else
        return type in fdrlLocalAegis ? FDRL_AegisNumber(fdrlLocalAegis[type]) : 0.0
    #endif
}

void function FDRL_SetLocalAegis( string encoded ) { fdrlLocalAegis = DecodeJSON( FDRL_HexDecode( encoded ), true ) }

void function FDRL_SetAegisDisplayValue( string type, float xp ) { fdrlLocalAegis[type] <- xp }

#if SERVER
struct
{
    table<entity, table> interval
    table<entity, table> matchDamage
    table<entity, int> awarded
    table<entity, int> attempt
    table<entity, bool> summary
    bool milestone = false
    bool combat = false
} fdrlAegis

void function FDRL_AegisBegin()
{
    // XP from failed attempts stays permanent. The native summary represents
    // cleared waves and the final attempt only, so old failed milestones must
    // not reduce its remaining completion bonus.
    foreach(entity player,int amount in fdrlAegis.attempt)
        if(player in fdrlAegis.awarded) fdrlAegis.awarded[player]=maxint(0,fdrlAegis.awarded[player]-amount)
    fdrlAegis.attempt.clear()
    fdrlAegis.interval.clear()
    fdrlAegis.milestone = false
    fdrlAegis.combat = true
}

void function FDRL_RecordAegisDamage( entity victim, var damageInfo, float shields )
{
    if ( !GetConVarBool( "fd_rl_local_progression" ) || !fdrlAegis.combat || victim.GetTeam() != TEAM_IMC || DamageInfo_GetForceKill( damageInfo ) || IsInstantDeath( damageInfo ) ) return
    local context = FDRL_DamageContext( DamageInfo_GetInflictor( damageInfo ) )
    if ( context == null ) context = FDRL_DamageContext( DamageInfo_GetAttacker( damageInfo ) )
    if ( context == null ) return
    entity player = FDRL_PlayerForRun( context.run )
    if ( !IsValidPlayer( player ) ) return
    float amount = max( 0.0, shields ) + min( float( victim.GetHealth() ), max( 0.0, DamageInfo_GetDamage( damageInfo ) ) )
    if ( amount <= 0.0 ) return
    string type = context.pilot ? "pilot" : expect string( context.type )
    foreach ( table<entity, table> counters in [ fdrlAegis.interval, fdrlAegis.matchDamage ] )
    {
        if ( !( player in counters ) ) counters[player] <- {}
        local damage = counters[player]
        damage[type] <- ( type in damage ? FDRL_AegisNumber( damage[type] ) : 0.0 ) + amount
    }
}

void function FDRL_AegisAward( entity player, int amount, table contribution )
{
    if ( amount <= 0 ) return
    float total = 0.0
    foreach ( type, damage in contribution ) if ( type != "pilot" ) total += FDRL_AegisNumber( damage )
    if ( total == 0.0 ) FDRL_AddAegisXP( player, FDFW_Type( GetActiveTitanLoadout( player ).titanClass ), float( amount ) )
    else foreach ( type, damage in contribution )
        if ( type != "pilot" ) FDRL_AddAegisXP( player, expect string( type ), amount * FDRL_AegisNumber( damage ) / total )
    fdrlAegis.awarded[player] <- ( player in fdrlAegis.awarded ? fdrlAegis.awarded[player] : 0 ) + amount
    fdrlAegis.attempt[player] <- ( player in fdrlAegis.attempt ? fdrlAegis.attempt[player] : 0 ) + amount
}

void function FDRL_AegisMilestone()
{
    if ( !GetConVarBool( "fd_rl_local_progression" ) || !fdrlAegis.combat || fdrlAegis.milestone || GetGlobalNetInt( "FD_AICount_Total" ) <= 0 || GetGlobalNetInt( "FD_AICount_Current" ) > GetGlobalNetInt( "FD_AICount_Total" ) / 2 ) return
    fdrlAegis.milestone = true
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
        FDRL_AegisAward( player, 1, player in fdrlAegis.interval ? fdrlAegis.interval[player] : {} )
    fdrlAegis.interval.clear()
}

void function FDRL_AegisWaveComplete()
{
    if ( !GetConVarBool( "fd_rl_local_progression" ) || !fdrlAegis.combat ) return
    FDRL_AegisMilestone()
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
        FDRL_AegisAward( player, 1, player in fdrlAegis.interval ? fdrlAegis.interval[player] : {} )
    fdrlAegis.combat = false
    fdrlAegis.attempt.clear()
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) ) FDRL_ProfileQueue( player )
}

void function FDRL_AegisFail()
{
    FDRL_AegisMilestone()
    fdrlAegis.combat = false
    foreach ( entity player in GetPlayerArrayOfTeam( TEAM_MILITIA ) ) FDRL_ProfileQueue( player )
}

table function FDRL_AegisPlayerState(entity player)
{
    return {interval=player in fdrlAegis.interval ? clone fdrlAegis.interval[player] : {}, damage=player in fdrlAegis.matchDamage ? clone fdrlAegis.matchDamage[player] : {},
        awarded=player in fdrlAegis.awarded ? fdrlAegis.awarded[player] : 0, attempt=player in fdrlAegis.attempt ? fdrlAegis.attempt[player] : 0,
        summary=player in fdrlAegis.summary && fdrlAegis.summary[player]}
}

bool function FDRL_AegisStateValid(var data)
{
    try
    {
        if(typeof data!="table" || typeof data.awarded!="int" || data.awarded<0 || data.awarded>100000 || typeof data.attempt!="int" || data.attempt<0 || data.attempt>data.awarded || typeof data.summary!="bool") return false
        foreach(var amounts in [data.interval,data.damage])
        {
            if(typeof amounts!="table" || amounts.len()>10) return false
            foreach(type,amount in amounts)
                if(typeof type!="string" || (type!="pilot" && !FDRL_TYPES.contains(expect string(type))) || !FDRL_SnapshotNumber(amount,0.0,1000000000000.0)) return false
        }
        return true
    }
    catch(ex) { return false }
}

void function FDRL_RestoreAegisState(entity player,table data)
{
    fdrlAegis.interval[player] <- clone expect table(data.interval)
    fdrlAegis.matchDamage[player] <- clone expect table(data.damage)
    fdrlAegis.awarded[player] <- expect int(data.awarded)
    fdrlAegis.attempt[player] <- expect int(data.attempt)
    fdrlAegis.summary[player] <- expect bool(data.summary)
}

bool function FDRL_AegisSummary( entity player, int amount )
{
    if ( !GetConVarBool( "fd_rl_local_progression" ) ) return false
    if ( player in fdrlAegis.summary && fdrlAegis.summary[player] ) return true
    fdrlAegis.summary[player] <- true
    int remaining = maxint( 0, amount - ( player in fdrlAegis.awarded ? fdrlAegis.awarded[player] : 0 ) )
    FDRL_AegisAward( player, remaining, player in fdrlAegis.matchDamage ? fdrlAegis.matchDamage[player] : {} )
    FDRL_ProfileQueue( player )
    return true
}

int function FDRL_CustomAegisRank( entity titan, string type )
{
    if ( !GetConVarBool( "fd_rl_local_progression" ) ) return GetCurrentPlaylistVarInt( "aegis_upgrades", 0 ) == 1 ? 20 : 1
    if ( "fdrlSavedAegisRank" in titan.s ) return expect int( titan.s.fdrlSavedAegisRank )
    entity player = FDRL_TitanOwner( titan )
    if ( !IsValidPlayer( player ) && IsValid( titan.mySpawnOptions_ownerPlayer ) ) player = expect entity( titan.mySpawnOptions_ownerPlayer )
    return IsValidPlayer( player ) ? FDRL_EarnedAegisRank( player, type ) : 1
}
#endif
