entity mortarVerifyMissile

void function FDAIVerify_MissileFired( entity missile, entity owner )
{
    mortarVerifyMissile = missile
    MortarMissileFiredCallback( missile, owner )
}

void function FDAIVerify_Init()
{
    if ( GetConVarInt( "hostport" ) == 37018 )
        AddCallback_EntitiesDidLoad( FDAIVerify_Loaded )
}

void function FDAIVerify_Loaded()
{
    thread FDAIVerify_Run()
}

void function FDAIVerify_Check( bool passed, string name )
{
    if ( !passed ) aiVerify.failures++
    print( "[FDAI-VERIFY] " + ( passed ? "PASS " : "FAIL " ) + name )
}

void function FDAIVerify_Run()
{
    wait 1.0
    print( "[FDAI-VERIFY] BEGIN mortar weapons map=" + GetMapName() )
    array<entity> spawns = GetEntArrayByClass_Expensive( "info_spawnpoint_human" )
    FDAIVerify_Check( spawns.len() > 0, "human spawn available" )
    if ( !spawns.len() ) return
    vector origin = spawns[0].GetOrigin() + < 0, 0, 100 >
    entity npc = CreateNPCFromAISettings( "npc_spectre_mortar", TEAM_IMC, origin, < 0, 0, 0 > )
    DispatchSpawn( npc )
    npc.DisableNPCFlag( NPC_ALLOW_INVESTIGATE | NPC_ALLOW_PATROL )
    foreach ( entity gun in npc.GetMainWeapons() ) npc.TakeWeapon( gun.GetWeaponClassName() )
    entity original = npc.GiveWeapon( "mp_weapon_mastiff", [ "pas_fast_swap" ] )
    int primaryType = original.GetWeaponType()
    entity spare1 = npc.GiveWeapon( "mp_weapon_rspn101" )
    entity spare2 = npc.GiveWeapon( "mp_weapon_car" )
    entity proxy = CreateInfoTarget( origin + < 150, 0, 320 >, < 0, 0, 0 > )
    SetTeam( proxy, TEAM_UNASSIGNED )
    proxy.EnableAttackableByAI( 0, 0, AI_AP_FLAG_NONE )
    npc.ai.carryBarrel = proxy
    npc.ai.mortarTarget = proxy
    npc.SetEnemy( proxy )
    npc.LockEnemy( proxy )
    FDAIVerify_Check( IsAlive( npc ), "live Mortar Spectre with Mastiff" )
    for ( int cycle = 0; cycle < 5; cycle++ )
    {
        npc.SetEnemy( proxy )
        npc.LockEnemy( proxy )
        thread MortarSpectreHarvesterSiege( npc )
        wait 0.7
        array<entity> guns = npc.GetMainWeapons()
        FDAIVerify_Check( guns.len() == 3 && guns[0].GetWeaponClassName() == "mp_weapon_fdrl_spectre_mortar", "production siege equips mortar launcher with occupied spare slots" )
        FDAIVerify_Check( guns.contains( spare1 ) && guns.contains( spare2 ), "spare guns survive siege swap" )
        if ( guns.len() )
        {
            FDAIVerify_Check( guns[0].GetMods().contains( "fd_mortar_mode" ), "mortar mode retained" )
            FDAIVerify_Check( guns[0].GetWeaponType() == primaryType, "mortar uses NPC primary slot" )
            if ( cycle == 0 )
            {
                guns[0].w.missileFiredCallback = FDAIVerify_MissileFired
                WeaponPrimaryAttackParams attack
                attack.pos = npc.EyePosition()
                attack.dir = < 0, 0, 1 >
                OnWeaponNpcPrimaryAttack_weapon_rocket_launcher( guns[0], attack )
                WaitFrame()
                FDAIVerify_Check( IsValid( mortarVerifyMissile ), "native Archer fire creates missile and runs mortar controller" )
                if ( IsValid( mortarVerifyMissile ) ) mortarVerifyMissile.Destroy()
            }
        }
        npc.Signal( "OnLeeched" )
        wait 0.1
        guns = npc.GetMainWeapons()
        FDAIVerify_Check( guns.len() == 3 && guns[0].GetWeaponClassName() == "mp_weapon_mastiff" && guns[0].GetMods().contains( "pas_fast_swap" ), "siege cleanup restores exact original gun and mods" )
    }
    entity pilotArcher = CreateWeaponEntityByName( "mp_weapon_rocket_launcher", origin, < 0, 0, 0 > )
    FDAIVerify_Check( pilotArcher.GetWeaponType() == WT_ANTITITAN, "ordinary Pilot Archer remains Anti-Titan" )
    pilotArcher.Destroy()
    npc.Destroy()
    // Exercise both production offset loops with more than four members.
    array<entity> squad
    for(int member=0;member<5;member++)
    {
        entity spectre=CreateNPCFromAISettings("npc_spectre_mortar",TEAM_IMC,origin+<0,member*70,0>,<0,0,0>)
        DispatchSpawn(spectre)
        if(!spectre.GetMainWeapons().len()) spectre.GiveWeapon("mp_weapon_mastiff")
        squad.append(spectre)
    }
    thread MortarSpectreSquadThink(squad,proxy)
    wait 0.2
    entity marker=GetEntByScriptName("mortarPosition")
    FDAIVerify_Check(IsValid(marker),"five-member mortar squad finishes first offset loop")
    if(IsValid(marker)) marker.Signal("BeginMortarAttack")
    wait 5.5
    bool allStarted=true
    foreach(entity spectre in squad)
        allStarted=allStarted && IsValid(spectre) && expect table(spectre.s).rawin("fdReviewSiegeStarted")
    FDAIVerify_Check(allStarted,"five-member mortar squad finishes second offset loop")
    foreach(entity spectre in squad) if(IsValid(spectre)) spectre.Destroy()
    proxy.Destroy()
    print( "[FDAI-VERIFY] FINISHED failures=" + aiVerify.failures )
    wait 0.2
    ServerCommand( "quit" )
}
