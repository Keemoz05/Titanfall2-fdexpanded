// Appended to _gamemode_fd.nut only inside the runner's disposable profile.
const bool FD_GRUNT_VERIFY_INSANE = false

void function FDGruntVerify_Loaded()
{
    thread FDGruntVerify_Run()
}

void function FDGruntVerify_Check( bool passed, string name )
{
    if ( !passed ) throw "[FD-GRUNT] FAIL " + name
    print( "[FD-GRUNT] PASS " + name )
}

float function FDGruntVerify_TitanHit( entity titan, entity attacker, int waveIndex )
{
    SetGlobalNetInt( "FD_currentWave", waveIndex )
    titan.GetTitanSoul().SetShieldHealth( 0 )
    titan.SetHealth( titan.GetMaxHealth() )
    int before = titan.GetHealth()
    titan.TakeDamage( 100, attacker, attacker, { scriptType = DF_SKIP_DAMAGE_PROT, damageSourceId = eDamageSourceId.mp_weapon_defender } )
    return float( before - titan.GetHealth() )
}

float function FDGruntVerify_PropHit( entity prop, entity attacker, int source )
{
    prop.SetHealth( prop.GetMaxHealth() )
    int before = prop.GetHealth()
    prop.TakeDamage( 100, attacker, attacker, { scriptType = DF_SKIP_DAMAGE_PROT, damageSourceId = source } )
    return float( before - prop.GetHealth() )
}

float function FDGruntVerify_HarvesterHit( entity attacker, int waveIndex, bool shields, int source = eDamageSourceId.mp_weapon_defender )
{
    entity harvester = fd_harvester.harvester
    SetGlobalNetInt( "FD_currentWave", waveIndex )
    harvester.SetHealth( harvester.GetMaxHealth() )
    harvester.SetShieldHealth( shields ? harvester.GetShieldHealthMax() : 0 )
    int before = shields ? harvester.GetShieldHealth() : harvester.GetHealth()
    harvester.TakeDamage( 400, attacker, attacker, { scriptType = DF_SKIP_DAMAGE_PROT, damageSourceId = source } )
    return float( before - ( shields ? harvester.GetShieldHealth() : harvester.GetHealth() ) )
}

void function FDGruntVerify_Run()
{
    wait 2
    int expectedDifficulty = FD_GRUNT_VERIFY_INSANE ? eFDDifficultyLevel.INSANE : eFDDifficultyLevel.MASTER
    string expectedPlaylist = FD_GRUNT_VERIFY_INSANE ? "fd_insane" : "fd_master"
    FDGruntVerify_Check( difficultyLevel == expectedDifficulty && GetCurrentPlaylistName() == expectedPlaylist, "native match initialization for " + expectedPlaylist )
    array<entity> points = GetEntArrayByClass_Expensive( "info_spawnpoint_titan" )
    FDGruntVerify_Check( points.len() > 0, "native Titan spawnpoint" )
    vector origin = points[0].GetOrigin()
    entity grunt = CreateNPCFromAISettings( "npc_soldier", TEAM_IMC, origin + < 1800, 0, 0 >, < 0, 0, 0 > )
    DispatchSpawn( grunt )
    TakeAllWeapons( grunt )
    entity spectre = CreateNPCFromAISettings( "npc_spectre", TEAM_IMC, origin + < 2200, 0, 0 >, < 0, 0, 0 > )
    DispatchSpawn( spectre )
    TakeAllWeapons( spectre )
    entity titan = CreateNPCTitan( "titan_atlas_stickybomb", TEAM_MILITIA, origin, < 0, 0, 0 > )
    titan.ai.titanSpawnLoadout.setFile = "titan_atlas_stickybomb"
    OverwriteLoadoutWithDefaultsForSetFile( titan.ai.titanSpawnLoadout )
    SetSpawnOption_NPCTitan( titan, TITAN_MERC )
    DispatchSpawn( titan )
    titan.ClearBossPlayer()
    titan.GetTitanSoul().ClearBossPlayer()
    TakeAllWeapons( titan )
    titan.SetMaxHealth( 50000 )
    entity prop = CreatePropScript( $"models/dev/empty_model.mdl", origin + < 800, 0, 0 > )
    SetTeam( prop, TEAM_MILITIA )
    prop.SetMaxHealth( 1000 )
    prop.SetTakeDamageType( DAMAGE_YES )
    // Use the native Harvester setup and its registered final/shield callbacks.
    FD_createHarvester()
    wait 0.1
    print( "[FD-GRUNT] Controlled playlist damage scalar=2.5; playlist=" + GetCurrentPlaylistName() )

    SetGlobalNetBool( "FD_waveActive", true )
    float expectedTitanDamage = FD_GRUNT_VERIFY_INSANE ? 250.0 : 75.0
    float expectedOtherDamage = FD_GRUNT_VERIFY_INSANE ? 100.0 : 30.0
    FDGruntVerify_Check( FDGruntVerify_TitanHit( titan, grunt, 0 ) == expectedTitanDamage, expectedPlaylist + " Titan damage=" + expectedTitanDamage )
    FDGruntVerify_Check( FDGruntVerify_PropHit( prop, grunt, eDamageSourceId.mp_weapon_defender ) == expectedOtherDamage, expectedPlaylist + " prop damage=" + expectedOtherDamage )
    foreach ( bool shields in [ true, false ] )
        FDGruntVerify_Check( FDGruntVerify_HarvesterHit( grunt, 0, shields ) == expectedOtherDamage, expectedPlaylist + " Harvester damage=" + expectedOtherDamage + " shields=" + shields )

    if ( FD_GRUNT_VERIFY_INSANE )
    {
        print( "[FD-GRUNT] PASS finished" )
        ServerCommand( "quit" )
        return
    }

    difficultyLevel = eFDDifficultyLevel.INSANE
    float fullTitanDamage = FDGruntVerify_TitanHit( titan, grunt, 0 )
    float fullPropDamage = FDGruntVerify_PropHit( prop, grunt, eDamageSourceId.mp_weapon_defender )
    FDGruntVerify_Check( fullTitanDamage > 0 && fullPropDamage > 0, "positive Titan and prop baselines" )
    array<float> fullHarvesterDamage
    foreach ( bool shields in [ true, false ] )
    {
        float damage = FDGruntVerify_HarvesterHit( grunt, 0, shields )
        FDGruntVerify_Check( damage > 0, "positive Harvester baseline shields=" + shields )
        fullHarvesterDamage.append( damage )
    }

    foreach ( int level in [ eFDDifficultyLevel.EASY, eFDDifficultyLevel.NORMAL, eFDDifficultyLevel.HARD, eFDDifficultyLevel.MASTER, eFDDifficultyLevel.INSANE ] )
    {
        difficultyLevel = level
        bool master = level == eFDDifficultyLevel.MASTER
        float titanBaseline = level < eFDDifficultyLevel.MASTER ? fullTitanDamage / 2.5 : fullTitanDamage
        foreach ( int waveIndex in [ 0, 1, 2, 3, 4 ] )
        {
            float amount = FDGruntVerify_TitanHit( titan, grunt, waveIndex )
            float expected = titanBaseline * ( master ? 0.3 : 1.0 )
            FDGruntVerify_Check( fabs( amount - expected ) < 1.1, "Titan damage difficulty=" + level + " wave=" + ( waveIndex + 1 ) + " actual=" + amount + " expected=" + expected )
            amount = FDGruntVerify_PropHit( prop, grunt, eDamageSourceId.mp_weapon_defender )
            expected = fullPropDamage * ( master ? 0.3 : 1.0 )
            FDGruntVerify_Check( fabs( amount - expected ) < 1.1, "prop damage difficulty=" + level + " wave=" + ( waveIndex + 1 ) + " actual=" + amount + " expected=" + expected )
        }
        foreach ( int layer, bool shields in [ true, false ] )
        {
            float scale = master ? 0.3 : ( level == eFDDifficultyLevel.EASY ? 0.8 : 1.0 )
            float expected = fullHarvesterDamage[layer] * scale
            foreach ( int waveIndex in [ 0, 1, 2, 3, 4 ] )
            {
                float amount = FDGruntVerify_HarvesterHit( grunt, waveIndex, shields )
                FDGruntVerify_Check( fabs( amount - expected ) < 1.1, "Harvester damage difficulty=" + level + " wave=" + ( waveIndex + 1 ) + " shields=" + shields + " actual=" + amount + " expected=" + expected )
            }
        }
    }
    foreach ( int source in [ eDamageSourceId.mp_weapon_grenade_emp, eDamageSourceId.mp_weapon_smr ] )
    foreach ( bool shields in [ true, false ] )
    {
        difficultyLevel = eFDDifficultyLevel.INSANE
        float baseHarvester = FDGruntVerify_HarvesterHit( grunt, 3, shields, source )
        difficultyLevel = eFDDifficultyLevel.MASTER
        float reduced = FDGruntVerify_HarvesterHit( grunt, 0, shields, source )
        FDGruntVerify_Check( baseHarvester > 0 && fabs( reduced - baseHarvester * 0.3 ) < 1.1, "Harvester weapon rule followed by grunt reduction source=" + source + " shields=" + shields )
    }
    difficultyLevel = eFDDifficultyLevel.INSANE
    float spectreBase = FDGruntVerify_TitanHit( titan, spectre, 3 )
    difficultyLevel = eFDDifficultyLevel.MASTER
    FDGruntVerify_Check( spectreBase > 0 && FDGruntVerify_TitanHit( titan, spectre, 0 ) == spectreBase, "Spectre Titan damage unchanged" )
    foreach ( bool shields in [ true, false ] )
    {
        difficultyLevel = eFDDifficultyLevel.INSANE
        float baseHarvester = FDGruntVerify_HarvesterHit( spectre, 3, shields )
        difficultyLevel = eFDDifficultyLevel.MASTER
        FDGruntVerify_Check( baseHarvester > 0 && FDGruntVerify_HarvesterHit( spectre, 0, shields ) == baseHarvester, "Spectre Harvester damage unchanged shields=" + shields )
    }
    SetGlobalNetBool( "FD_waveActive", false )
    FDGruntVerify_Check( fabs( FDGruntVerify_TitanHit( titan, grunt, -1 ) - fullTitanDamage * 0.3 ) < 1.1, "Titan damage reduced during preparation" )
    FDGruntVerify_Check( fabs( FDGruntVerify_PropHit( prop, grunt, eDamageSourceId.mp_weapon_defender ) - fullPropDamage * 0.3 ) < 1.1, "prop damage reduced during preparation" )
    FDGruntVerify_Check( !FD_IsMasterGruntAttack( null ), "invalid attacker rejected" )
    SetTeam( grunt, TEAM_MILITIA )
    FDGruntVerify_Check( !FD_IsMasterGruntAttack( grunt ), "friendly grunt rejected" )
    print( "[FD-GRUNT] PASS finished" )
    ServerCommand( "quit" )
}
