void function FDRL_VerifySoloIdentities()
{
    string a = FDRL_Identity( "0", "fixture same name", [] )
    string b = FDRL_Identity( "0", "fixture same name", [ a ] )
    string c = FDRL_Identity( "", "fixture other name", [ a, b ] )
    if ( a == b || a == c || b == c ) throw "Offline identities merged"
    if ( FDRL_Identity( "0", "fixture same name", [ b ] ) != a ) throw "Offline reconnect did not reuse released slot"
    if ( FDRL_Identity( "123456", "first name", [] ) != FDRL_Identity( "123456", "renamed", [] ) ) throw "Stable identity depended on display name"
    local first = FDRL_NewRun()
    local second = FDRL_NewRun()
    first.cash = 777
    first.builds.ion.augments.append( "shield_gate" )
    if ( second.cash != 0 || second.builds.ion.augments.len() != 0 ) throw "Personal run state shared references"
    if ( FDRL_EnsureDefender( first ) != FDRL_EnsureDefender( second ) ) throw "Team defender rerolled for second player"
    print( "[FDSOLO-VERIFY] PASS native offline identity allocation/released-slot reuse, stable UID, independent builds/cash and shared team defender" )
}
