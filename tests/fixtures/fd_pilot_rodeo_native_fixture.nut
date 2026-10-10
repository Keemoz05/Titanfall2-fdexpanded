global function FDRODEOFixture_Damage
bool function FDRODEOFixture_HasBattery( entity attacker )
{
    if ( "fdrlFixtureCount" in attacker.s ) return expect int( attacker.s.fdrlFixtureCount ) > 0
    return PlayerHasBattery( attacker )
}
bool function FDRODEOFixture_MaxBattery( entity attacker )
{
    if ( "fdrlFixtureCount" in attacker.s ) return expect int( attacker.s.fdrlFixtureCount ) >= FDRL_PilotBatteryCapacity( attacker, 1 )
    return PlayerHasMaxBatteryCount( attacker )
}
void function FDRODEOFixture_Damage( entity attacker, entity titan )
{
    RodeoBatteryPackRemovalDamage( attacker, titan, titan.GetTitanSoul() )
}
