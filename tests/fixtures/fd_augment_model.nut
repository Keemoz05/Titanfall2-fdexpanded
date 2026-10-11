global function FDRL_TestSelectionModel
global function FDRL_TestSelectionStats
global function FDRL_TestSecondWind
void function FDRL_TestSecondWind( entity titan )
{
    entity soul = titan.GetTitanSoul()
    int health = titan.GetHealth()
    soul.SetShieldHealth( 0 )
    FDRL_SecondWindRepair( soul )
    FDSelectionCheck( soul.GetShieldHealth() == soul.GetShieldHealthMax() && titan.GetHealth() == health, "Second Wind refills native shields without healing health" )
    soul.SetShieldHealth( 100 )
    FDRL_SecondWindRepair( soul )
    FDSelectionCheck( soul.GetShieldHealth() == 100, "Duplicate core callback cannot refill shields twice" )
    soul.s.fdrlLastRepair = Time() - 2.0
    FDRL_SecondWindRepair( soul )
    FDSelectionCheck( soul.GetShieldHealth() == soul.GetShieldHealthMax(), "Later core activation refills partially depleted shields" )
    soul.s.fdrlCoreSerial <- 101
    soul.SetShieldHealth( 0 )
    FDRL_SecondWindRepair( soul )
    FDSelectionCheck( soul.GetShieldHealth() == soul.GetShieldHealthMax(), "Core serial identifies a real activation" )
    soul.SetShieldHealth( 100 )
    FDRL_SecondWindRepair( soul )
    FDSelectionCheck( soul.GetShieldHealth() == 100, "Same core serial cannot refill twice" )
    soul.s.fdrlCoreSerial = 102
    FDRL_SecondWindRepair( soul )
    FDSelectionCheck( soul.GetShieldHealth() == soul.GetShieldHealthMax(), "A rapid Encore activation still receives Second Wind" )
}

void function FDRL_TestSelectionModel()
{
    FDRL_TestModel()
    array<string> rolled
    string existing = file.teamDefender
    for ( int seed = 0; seed < 100; seed++ )
    {
        file.teamDefender = ""
        table run = FDRL_NewRun()
        run.seed = seed
        string type = FDRL_EnsureDefender( run )
        FDSelectionCheck( FDRL_NATIVE_TYPES.contains( type ), "Ownerless defender uses native pool" )
        if ( !rolled.contains( type ) ) rolled.append( type )
        int retainedSeed = expect int( run.seed )
        FDSelectionCheck( FDRL_EnsureDefender( run ) == type && run.seed == retainedSeed, "Retry does not reroll defender" )
        table teammate = FDRL_NewRun()
        FDSelectionCheck( FDRL_EnsureDefender( teammate ) == type, "Team shares one defender roll" )
    }
    file.teamDefender = existing
    FDSelectionCheck( rolled.len() == 7, "All seven native defender types reachable" )
    print( "[FDSELECT-VERIFY] PASS shared collection, nine compatibility views and seven defender outcomes" )
}

void function FDRL_TestSelectionStats( entity titan )
{
    local ranks = FDRL_NewRun().shared.ranks
    ranks.ability = 5
    entity gun = titan.GetMainWeapons()[0]
    float reload = gun.GetWeaponSettingFloat( eWeaponVar.reload_time )
    entity offhand = titan.GetOffhandWeapon( OFFHAND_SPECIAL )
    float rate = IsValid( offhand ) ? offhand.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate ) : 0.0
    FDRL_ApplyEntityStats( titan, ranks, "" )
    FDSelectionCheck( gun.GetWeaponSettingFloat( eWeaponVar.reload_time ) == reload, "Shared rows do not alter Titan reload" )
    if ( IsValid( offhand ) ) FDSelectionCheck( fabs( offhand.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate ) - rate / 0.6 ) < 0.01, "Five points use reciprocal 40% cooldown time" )
    ranks.ability = 0
    FDRL_ApplyEntityStats( titan, ranks, "" )
    if ( IsValid( offhand ) ) FDSelectionCheck( !offhand.HasMod( "fdrl_cd_titan_5" ), "Old cooldown point mod removed on refresh" )
    FDRL_TestRetryHealth( titan )
}

void function FDRL_TestRetryHealth( entity titan )
{
    local ranks = FDRL_NewRun().shared.ranks
    entity soul = titan.GetTitanSoul()
    int nativeHealth = titan.GetMaxHealth()
    titan.SetHealth( 1234 )
    soul.SetShieldHealth( 123 )
    FDRL_ApplyEntityStats( titan, ranks, "" )
    FDSelectionCheck( titan.GetMaxHealth() == nativeHealth, "Removed health shop preserves native capacity" )
    FDRL_RefillRetryTitan( titan, titan )
    FDSelectionCheck( titan.GetHealth() == 1234 && soul.GetShieldHealth() == 123, "Ordinary refresh does not heal" )
    file.retryTitanHealth[titan] <- true
    file.cleanup = true
    FDRL_RefillRetryTitan( titan, titan )
    FDSelectionCheck( titan in file.retryTitanHealth && titan.GetHealth() == 1234, "Cleanup cannot consume retry refill" )
    file.cleanup = false
    FDRL_RefillRetryTitan( titan, titan )
    FDSelectionCheck( titan.GetHealth() == titan.GetMaxHealth() && soul.GetShieldHealth() == soul.GetShieldHealthMax() && !( titan in file.retryTitanHealth ), "First retry restores native capacity exactly once" )
    titan.SetHealth( 1234 )
    soul.SetShieldHealth( 123 )
    FDRL_RefillRetryTitan( titan, titan )
    FDSelectionCheck( titan.GetHealth() == 1234 && soul.GetShieldHealth() == 123, "Later damage remains after retry refill" )
    print( "[FDSELECT-VERIFY] PASS native one-time retry refill with shared ranks" )
}
