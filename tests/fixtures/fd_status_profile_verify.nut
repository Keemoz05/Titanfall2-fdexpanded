// Appended to fd_rl_profile.nut only in the disposable test profile.
#if SERVER
void function FDStatus_SeedAegis( entity player )
{
    FDStatus_Check(player in fdrlProfiles.profiles,"Local profile not ready")
    foreach(string type in FDRL_PROFILE_TYPES)
    {
        fdrlProfiles.profiles[player].aegis[type]=float(FD_TitanGetXPForLevel("ion",3)) + 0.375
        float exact=FDRL_ServerAegisExactXP(player,type)
        FDStatus_Check(fabs(exact-floor(exact)-0.375)<0.0001,"Fractional XP lost for "+type)
        FDStatus_Check(FDRL_ServerAegisXP(player,type)==int(floor(exact)),"Native integer XP changed for "+type)
        table progress=FDRL_AegisProgress(exact)
        FDStatus_Check(progress.rank==3 && fabs(progress.earned-0.375)<0.0001 && progress.remaining>0.0,"Native rank threshold mismatch for "+type)
    }
    for(int rank=1;rank<=FD_TitanGetMaxLevel("ion");rank++)
    {
        table progress=FDRL_AegisProgress(float(FD_TitanGetXPForLevel("ion",rank)))
        FDStatus_Check(progress.rank==rank,"Boundary rank mismatch "+rank)
    }
    table capped=FDRL_AegisProgress(float(FD_TitanGetMaxXP("ion")))
    FDStatus_Check(expect bool(capped.capped) && capped.fraction==1.0 && capped.remaining==0.0,"Max rank handling")
    print("[FD-STATUS-VERIFY] PASS nine fractional XP records, native integer APIs, every rank boundary and max rank")
}
#endif
