// Appended to the permanent-profile script in fresh save-path audit copies only.
#if SERVER
void function FDAegisExit_Check(entity player)
{
    if(FDRL_ServerAegisExactXP(player,"archon")<13.625 || FDRL_ServerAegisExactXP(player,"brute4")<7.0) throw "[FD-AEGIS-EXIT] FAIL newer permanent Aegis rolled back"
    print("[FD-AEGIS-EXIT] PASS newer fractional Aegis survives checkpoint rollback/restart; archon="+FDRL_ServerAegisExactXP(player,"archon")+" brute4="+FDRL_ServerAegisExactXP(player,"brute4"))
}
void function FDAegisExit_Seed(entity player)
{
    FDRL_AddAegisXP(player,"archon",12.375)
    FDRL_AddAegisXP(player,"brute4",6.625)
    SetConVarBool("fd_aegis_fail_profile",true)
    if(FDRL_ProfileFlushCurrent(player)) throw "[FD-AEGIS-EXIT] FAIL injected permanent write failure accepted"
    FDRL_AddAegisXP(player,"archon",1.25)
    FDRL_AddAegisXP(player,"brute4",0.375)
    SetConVarBool("fd_aegis_fail_profile",false)
    if(!FDRL_ProfileFlushCurrent(player)) throw "[FD-AEGIS-EXIT] FAIL permanent write did not recover"
    FDAegisExit_Check(player)
    print("[FD-AEGIS-EXIT] PASS failed permanent write retains XP; new earnings verified after retry")
}
#endif
