// Appended only to a disposable profile script, with access to its private data.
#if SERVER
void function FDRL_ProfileTestCheck( bool condition, string message )
{
    if ( !condition ) throw "[FDRL-PROFILE] FAIL " + message
}

void function FDRL_VerifyAegisThresholds(entity player)
{
    table ledger=FDRL_AegisPlayerState(player)
    table original=clone expect table(fdrlProfiles.profiles[player].aegis)
    FDRL_RestoreAegisState(player,{interval={},damage={},awarded=0,attempt=0,summary=false})
    foreach(string type in FDRL_PROFILE_TYPES) fdrlProfiles.profiles[player].aegis[type]=0
    FDRL_AegisBegin()
    FDRL_AegisAward(player,4,{archon=100.0,brute4=300.0,pilot=9000.0})
    FDRL_ProfileTestCheck(FDRL_ServerAegisXP(player,"archon")==1 && FDRL_ServerAegisXP(player,"brute4")==3,"Titan damage splits Aegis independently of Pilot damage")
    FDRL_AegisFail()
    FDRL_AegisBegin()
    FDRL_ProfileTestCheck(FDRL_AegisPlayerState(player).awarded==0 && FDRL_ServerAegisXP(player,"archon")==1 && FDRL_ServerAegisXP(player,"brute4")==3,"Retry keeps earned XP without deducting failed milestones from final bonuses")
    string selected=FDFW_Type(GetActiveTitanLoadout(player).titanClass)
    float before=FDRL_Number(fdrlProfiles.profiles[player].aegis[selected])
    FDRL_AegisAward(player,2,{pilot=1000.0})
    FDRL_ProfileTestCheck(FDRL_Number(fdrlProfiles.profiles[player].aegis[selected])==before+2.0,"Pilot-only credit uses the selected next Titan")
    FDRL_AegisSummary(player,5)
    float after=FDRL_Number(fdrlProfiles.profiles[player].aegis[selected])
    FDRL_ProfileTestCheck(after==before+5.0,"Summary only pays the remaining bonus")
    FDRL_AegisSummary(player,5)
    FDRL_ProfileTestCheck(FDRL_Number(fdrlProfiles.profiles[player].aegis[selected])==after,"Repeated match summary cannot award again")
    fdrlProfiles.profiles[player].aegis=original
    foreach(string type in FDRL_PROFILE_TYPES)
        if(!["archon","brute4"].contains(type)) player.SetPersistentVar("fdTitanXP["+type+"]",FDRL_ServerAegisXP(player,type))
    FDRL_RestoreAegisState(player,ledger)
    foreach(string type in FDRL_PROFILE_TYPES)
    {
        var saved=fdrlProfiles.profiles[player].aegis[type]
        foreach(int rank in [1,2,5,8,11,14,17,20])
        {
            fdrlProfiles.profiles[player].aegis[type]=FD_TitanGetXPForLevel("ion",rank)
            FDRL_ProfileTestCheck(FDRL_EarnedAegisRank(player,type)==rank,"Independent rank threshold for "+type+" rank "+rank)
        }
        fdrlProfiles.profiles[player].aegis[type]=saved
    }
    foreach(string type in ["#DEFAULT_TITAN_1","#DEFAULT_TITAN_6"])
    {
        int baseShield=0
        foreach(int rank in [1,2,5,8,11,14,17,20])
        {
            TitanLoadoutDef kit=FDFW_DefaultLoadout(type).loadout
            entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,player.GetOrigin()+<0,600,0>,player.GetAngles())
            npc.s.fdrlSavedAegisRank <- rank
            DispatchSpawn(npc)
            entity soul=npc.GetTitanSoul()
            entity main=npc.GetMainWeapons()[0]
            entity core=npc.GetOffhandWeapon(OFFHAND_EQUIPMENT)
            if(rank==1) baseShield=soul.GetShieldHealthMax()
            FDRL_ProfileTestCheck(soul.GetShieldHealthMax()==int(baseShield*(rank>=14?1.5:1.0)),"Custom shield threshold "+type+" rank "+rank)
            FDRL_ProfileTestCheck(soul.soul.titanLoadout.setFileMods.contains("fd_health_upgrade")==(rank>=5),"Custom chassis health threshold "+type+" rank "+rank)
            if(type=="#DEFAULT_TITAN_1")
            {
                FDRL_ProfileTestCheck(main.HasMod("fd_crit_multiplier")== (rank>=2),"Archon Critical Overload threshold")
                FDRL_ProfileTestCheck(npc.GetOffhandWeapon(OFFHAND_SPECIAL).HasMod("fd_eye_of_the_storm")== (rank>=8),"Archon Eye of the Storm threshold")
                FDRL_ProfileTestCheck(main.HasMod("fd_terminator")== (rank>=11),"Archon Terminator threshold")
                FDRL_ProfileTestCheck(npc.GetOffhandWeapon(OFFHAND_RIGHT).HasMod("fd_extra_capacitor")== (rank>=17),"Archon Extra Capacitor threshold")
                FDRL_ProfileTestCheck(core.HasMod("fd_rolling_thunder")== (rank>=20),"Archon Rolling Thunder threshold")
            }
            else
            {
                FDRL_ProfileTestCheck(main.HasMod("agile_frame")== (rank>=2),"Brute4 Agile Frame threshold")
                FDRL_ProfileTestCheck(main.HasMod("rocket_stream")== (rank>=8),"Brute4 Rocket Stream threshold")
                FDRL_ProfileTestCheck(core.HasMod("gliders")== (rank>=11),"Brute4 Gliders threshold")
                FDRL_ProfileTestCheck(npc.GetOffhandWeapon(OFFHAND_RIGHT).HasMod("grenade_swarm")== (rank>=17),"Brute4 Grenade Swarm threshold")
                FDRL_ProfileTestCheck(main.HasMod("pyrotechnics")== (rank>=20),"Brute4 Pyrotechnics threshold")
            }
            npc.Destroy()
        }
    }
    print("[FDRL-PROFILE] PASS nine independent rank thresholds and native Archon/Brute4 packages")
}
void function FDRL_VerifyProfilePlayer( entity player )
{
    float deadline = Time() + 100.0
    while ( !( player in fdrlProfiles.profiles ) && Time() < deadline ) WaitFrame()
    FDRL_ProfileTestCheck( player in fdrlProfiles.profiles, "Native first boot must attach the local profile" )
    if(GetConVarString("fd_profile_verify_stage")=="read")
    {
        FDRL_ProfileTestCheck(player.GetPersistentVarAsInt("xp")==GetXPForLevel(5),"Restart restores earned Pilot XP")
        FDRL_ProfileTestCheck(player.GetPersistentVar("pilotLoadouts[0].name")=="Stored Pilot" && player.GetPersistentVar("titanLoadouts[0].name")=="Stored Ion", "Restart restores edited native kits")
        FDRL_ProfileTestCheck(fdrlProfiles.profiles[player].custom.len()==2 && PlayerHasModdedTitanLoadout(player), "Restart restores custom library and selected kit")
        FDRL_ProfileTestCheck(GetPlayerActiveModdedLoadout(player).loadoutName=="Stored Archon", "Restart retains selected Archon name")
        FDRL_ProfileTestCheck(FDRL_ServerAegisXP(player,"archon")==7 && FDRL_ServerAegisXP(player,"ion")==2 && FDRL_ServerAegisXP(player,"brute4")==0,"Restart retains independent Aegis")
        FDRL_ProfileTestCheck(FDRL_ProfileFlush(player), "Restart verifies another disk write")
        print("[FDRL-PROFILE] PASS restart, earned XP, edited native kits, full custom library and separate Aegis")
        return
    }
    FDRL_ProfileTestCheck( player.GetPersistentVarAsInt("xp") == 0 && player.GetPersistentVarAsInt("unlockedTitanChassis") == 127, "First boot has default XP and all native chassis" )
    FDRL_ProfileTestCheck( FDRL_ProfileValid( FDRL_ProfileCapture(player) ), "Native progression and every loadout field validate" )
    FDRL_ProfileTestCheck(fdrlProfiles.profiles[player].custom.len()==2 && frameworkPlayerLoadouts.playerLoadouts[player].len()==2,"First boot provides basic Archon and Brute4 kits")
    FDRL_AddAegisXP(player,"archon",7.5)
    FDRL_AddAegisXP(player,"ion",2.5)
    FDRL_ProfileTestCheck( FDRL_ServerAegisXP(player,"archon") == 7 && FDRL_ServerAegisXP(player,"ion") == 2 && FDRL_ServerAegisXP(player,"brute4") == 0, "Nine chassis have independent fractional Aegis credit" )
    if(GetConVarString("fd_profile_verify_stage")=="write")
    {
        player.SetPersistentVar("xp",GetXPForLevel(5))
        player.XPChanged()
        player.SetPersistentVar("pilotLoadouts[0].name","Stored Pilot")
        player.SetPersistentVar("titanLoadouts[0].name","Stored Ion")
        frameworkPersistentTitanLoadout stored=frameworkPlayerLoadouts.playerLoadouts[player]["T_LOADOUT_0.json"]
        stored.loadoutName="Stored Archon"
        FDFW_RestoreServer(player,FDFW_Snapshot(stored))
    }
    FDRL_ProfileTestCheck( FDRL_ProfileFlush(player), "Native client receives, writes and acknowledges permanent profile" )
    print("[FDRL-PROFILE] PASS first boot, all fields, independent Aegis and verified client acknowledgement")
}
#endif

#if UI
void function FDRL_ProfileVerifyLobby()
{
    if(GetConVarString("fd_profile_verify_stage")!="read") return
    float deadline=Time()+25.0
    while(!("xp" in fdrlProfileView) && Time()<deadline) WaitFrame()
    if(!("xp" in fdrlProfileView)) throw "[FDRL-PROFILE] FAIL lobby profile not loaded"
    entity player=GetUIPlayer()
    if(FDRL_ProfileInt(player,"xp")!=GetXPForLevel(5) || FDRL_ProfilePlayerLevel(player)!=5)
        throw "[FDRL-PROFILE] FAIL lobby level does not use restored XP"
    if(GetCachedPilotLoadout(0).name!="Stored Pilot" || GetCachedTitanLoadout(0).name!="Stored Ion")
        throw "[FDRL-PROFILE] FAIL lobby native loadouts did not restore"
    if(clientframeworkPersistentTitanLoadouts.loadouts.len()!=2 || GetCurrentModdedPersistentTitanLoadout().loadoutName!="Stored Archon")
        throw "[FDRL-PROFILE] FAIL lobby custom library did not restore"
    if(FDRL_AegisXP(player,"archon")!=7 || FDRL_AegisXP(player,"ion")!=2 || FDRL_AegisXP(player,"brute4")!=0)
        throw "[FDRL-PROFILE] FAIL lobby Aegis ranks are not independent"
    print("[FDRL-PROFILE] UI PASS restored menus, loadouts, level and independent Aegis")
}
#endif
