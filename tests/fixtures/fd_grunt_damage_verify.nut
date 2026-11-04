// Appended to _gamemode_fd.nut only inside the runner's disposable profile.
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
    // Use the native Harvester setup and its registered final/shield callbacks.
    FD_createHarvester()
    SetGlobalNetBool( "FD_waveActive", true )
    wait 0.1
    float masterScalar = 2.5 // Runner injects this controlled scalar in its copy.
    print( "[FD-GRUNT] Controlled damage scalar=" + masterScalar + "; playlist=" + GetCurrentPlaylistName() )

    foreach ( int level in [ eFDDifficultyLevel.EASY, eFDDifficultyLevel.NORMAL, eFDDifficultyLevel.HARD, eFDDifficultyLevel.MASTER, eFDDifficultyLevel.INSANE ] )
    {
        difficultyLevel = level
        float baseline = FDGruntVerify_TitanHit( titan, grunt, 3 )
        FDGruntVerify_Check( baseline > 0, "positive baseline Titan damage, difficulty " + level )
        foreach ( int waveIndex in [ 0, 1, 2, 3, 4 ] )
        {
            float amount = FDGruntVerify_TitanHit( titan, grunt, waveIndex )
            float expected = level == eFDDifficultyLevel.MASTER && waveIndex < 3 ? baseline / masterScalar : baseline
            FDGruntVerify_Check( fabs( amount - expected ) < 1.1, "Titan damage difficulty=" + level + " wave=" + ( waveIndex + 1 ) + " actual=" + amount + " expected=" + expected )
        }
        foreach ( bool shields in [ true, false ] )
        {
            float baseHarvester = FDGruntVerify_HarvesterHit( grunt, 3, shields )
            FDGruntVerify_Check( baseHarvester > 0, "positive Harvester baseline shields=" + shields )
            foreach ( int waveIndex in [ 0, 1, 2, 3, 4 ] )
            {
                float amount = FDGruntVerify_HarvesterHit( grunt, waveIndex, shields )
                float expected = level == eFDDifficultyLevel.MASTER && waveIndex < 3 ? baseHarvester * 0.5 : baseHarvester
                FDGruntVerify_Check( fabs( amount - expected ) < 1.1, "Harvester damage difficulty=" + level + " wave=" + ( waveIndex + 1 ) + " shields=" + shields + " actual=" + amount + " expected=" + expected )
            }
        }
    }
    difficultyLevel = eFDDifficultyLevel.MASTER
    foreach ( int source in [ eDamageSourceId.mp_weapon_grenade_emp, eDamageSourceId.mp_weapon_smr ] )
    foreach ( bool shields in [ true, false ] )
    {
        float baseHarvester = FDGruntVerify_HarvesterHit( grunt, 3, shields, source )
        float reduced = FDGruntVerify_HarvesterHit( grunt, 0, shields, source )
        FDGruntVerify_Check( baseHarvester > 0 && fabs( reduced - baseHarvester * 0.5 ) < 1.1, "fixed weapon damage halved source=" + source + " shields=" + shields )
    }
    float spectreBase = FDGruntVerify_TitanHit( titan, spectre, 3 )
    FDGruntVerify_Check( spectreBase > 0 && FDGruntVerify_TitanHit( titan, spectre, 0 ) == spectreBase, "Spectre Titan damage unchanged" )
    foreach ( bool shields in [ true, false ] )
    {
        float baseHarvester = FDGruntVerify_HarvesterHit( spectre, 3, shields )
        FDGruntVerify_Check( baseHarvester > 0 && FDGruntVerify_HarvesterHit( spectre, 0, shields ) == baseHarvester, "Spectre Harvester damage unchanged shields=" + shields )
    }
    SetGlobalNetInt( "FD_currentWave", -1 )
    FDGruntVerify_Check( !FD_IsEarlyMasterGruntAttack( grunt ), "negative wave rejected" )
    SetGlobalNetInt( "FD_currentWave", 0 )
    FDGruntVerify_Check( !FD_IsEarlyMasterGruntAttack( null ), "invalid attacker rejected" )
    SetTeam( grunt, TEAM_MILITIA )
    FDGruntVerify_Check( !FD_IsEarlyMasterGruntAttack( grunt ), "friendly grunt rejected" )
    SetGlobalNetBool( "FD_waveActive", false )
    print( "[FD-GRUNT] PASS finished" )
    ServerCommand( "quit" )
}
