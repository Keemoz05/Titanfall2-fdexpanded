global function FDBarrageClientVerify_Init

void function FDBarrageClientVerify_Init()
{
    AddServerToClientStringCommandCallback( "fd_barrage_verify", FDBarrageClientVerify_Command )
}

void function FDBarrageClientVerify_Command( array<string> args )
{
    if ( args.len() != 1 ) return
    entity player = GetLocalClientPlayer()
    if ( !IsValid( player ) || !player.IsTitan() ) return
    thread FDBarrageClientVerify_Input( player, args[0] )
}

void function FDBarrageClientVerify_Input( entity player, string action )
{
    player.EndSignal( "OnDestroy" )
    if ( action == "core" ) print( "[FDBARRAGE-CLIENT] core minimum=" + FDRL_ClientCoreMinimum( player ) + "; active=" + player.GetActiveWeapon() + "; disabled=" + player.IsWeaponDisabled() )
    if ( action == "fire-main" )
    {
        float deadline = Time() + 3.0
        while ( Time() < deadline && ( !IsValid( player.GetActiveWeapon() ) || player.GetActiveWeapon().GetWeaponClassName() != "mp_titanweapon_brute4_quad_rocket" || !player.GetActiveWeapon().IsReadyToFire() ) ) WaitFrame()
        entity active = player.GetActiveWeapon()
        print( "[FDBARRAGE-CLIENT] post-core active=" + active + "; disabled=" + player.IsWeaponDisabled() )
        if ( !IsValid( active ) || active.GetWeaponClassName() != "mp_titanweapon_brute4_quad_rocket" || !active.IsReadyToFire() ) throw "Client main gun not restored after core"
    }
    string command = action == "core" ? "ability 1" : action == "ordnance" ? "offhand0" : "attack"
    OnThreadEnd( void function() : ( player, command ) { if ( IsValid( player ) ) player.ClientCommand( "-" + command + " -3" ) } )
    player.ClientCommand( "+" + command + " -3" )
    wait action == "fire-main" ? 0.5 : 0.2
}
