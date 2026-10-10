global function FDSoloLifecycleVerify_Init
void function FDSoloLifecycleVerify_Init()
{
    thread FDPlayingServer_Run()
}
void function FDPlayingServer_Run()
{
    wait 5.0
    float deadline = Time() + 125.0
    while ( Time() < deadline )
    {
        foreach ( entity p in GetPlayerArrayOfTeam( TEAM_MILITIA ) )
        {
            bool spawnSweep = GetConVarInt( "fd_solo_verify_spawn_sweep" ) == 1
            if ( GetGameState() != eGameState.Playing || !IsAlive( p ) || p.GetParent() || ( !spawnSweep && !PlayerHasModdedTitanLoadout( p ) ) ) continue
            int friends = 0
            int landed = 0
            foreach ( entity npc in GetNPCArray() )
                if ( IsAlive( npc ) && npc.IsTitan() && npc.GetTeam() == TEAM_MILITIA && !IsValid( npc.GetBossPlayer() ) )
                {
                    friends++
                    if ( !npc.e.isHotDropping ) landed++
                }
            if ( friends != 3 || ( spawnSweep && landed != 3 ) ) continue
            entity harvester = GetGlobalNetEnt( "FD_activeHarvester" )
            if ( !IsValid( harvester ) || !IsHarvesterAlive( harvester ) ) throw "No living Harvester"
            if ( spawnSweep )
            {
                if ( GetCurrentPlaylistName() != "fd_normal" ) throw "Spawn sweep difficulty mismatch"
                print( "[FDSOLO-VERIFY] PASS three landed ownerless friendly Titans, living pilot/Harvester in Playing " + GetMapName() + " / fd_normal" )
                SetConVarInt( "fd_solo_verify_done", 1 )
                return
            }
            string expectedType = GetConVarString( "fd_solo_verify_map" ) == "" && GetMapName() == "mp_homestead" ? "#DEFAULT_TITAN_1" : "#DEFAULT_TITAN_6"
            frameworkPersistentTitanLoadout kit = GetPlayerActiveModdedLoadout( p )
            if ( kit.titanName != expectedType ) continue
            print( "[FDSOLO-VERIFY] PASS normal listen Playing, living pilot/Harvester and exactly three ownerless friendly NPC Titans " + GetMapName() )
            Point landing = GetTitanReplacementPoint( p, false )
            thread CreateTitanForPlayerAndHotdrop( p, landing )
            float dropDeadline = Time() + 25.0
            while ( !IsValid( p.GetPetTitan() ) && Time() < dropDeadline ) wait 0.1
            if ( !IsValid( p.GetPetTitan() ) ) throw "Selected Titan hotdrop did not create pet"
            entity titan = p.GetPetTitan()
            wait 2.0
            array<entity> weapons = titan.GetMainWeapons()
            string weapon = expectedType == "#DEFAULT_TITAN_1" ? "mp_titanweapon_archon_arc_cannon" : "mp_titanweapon_brute4_quad_rocket"
            if ( weapons.len() == 0 || weapons[0].GetWeaponClassName() != weapon ) throw "Native selected Titan weapon wrong"
            print( "[FDSOLO-VERIFY] PASS actual selected player Auto-Titan hotdrop " + expectedType + " / " + weapon )
            SetConVarInt( "fd_solo_verify_done", 1 )
            for ( int i = 0; i < 80; i++ ) print( "[FDSOLO-VERIFY] native playing flush " + i )
            return
        }
        wait 0.25
    }
    throw "FDSOLO-VERIFY actual Playing timed out"
}
