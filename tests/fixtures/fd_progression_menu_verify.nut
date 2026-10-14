// Appended to the profile script only in copied native test profiles.
#if SERVER
void function FDProgression_Resume(entity player)
{
    int saved = expect int(fdrlProfiles.profiles[player].values[FDRL_ProfilePaths().find("credits")].v)
    if (GetAvailableCredits(player) != saved) throw "[FD-PROGRESSION] FAIL resume changed saved credit balance"
    print("[FD-PROGRESSION] PASS saved coins restored without another XP payment")
}

void function FDProgression_Server(entity player)
{
    if (GetActivePilotLoadout(player).primary != "mp_weapon_smr" || player.GetMainWeapons()[0].GetWeaponClassName() != "mp_weapon_smr")
        throw "[FD-PROGRESSION] FAIL first spawn ignores saved SMR"
    if (!FDRL_ProfileFlushCurrent(player)) throw "[FD-PROGRESSION] FAIL initial profile"
    int credits = GetAvailableCredits(player)
    int xp = player.GetPersistentVarAsInt("xp")
    AddXP(player,1)
    if (GetAvailableCredits(player) != credits+1) throw "[FD-PROGRESSION] FAIL immediate Pilot credit"
    credits = GetAvailableCredits(player)
    AddWeaponXP(player,1)
    if (GetAvailableCredits(player) != credits+1) throw "[FD-PROGRESSION] FAIL immediate weapon credit"
    credits = GetAvailableCredits(player)
    AddTitanXP(player,1)
    if (GetAvailableCredits(player) != credits+1) throw "[FD-PROGRESSION] FAIL immediate Titan credit"
    credits = GetAvailableCredits(player)
    FDRL_PayMatchCredits()
    FDRL_PayMatchCredits()
    AddXP(player,0)
    FDRL_AddAegisXP(player,"ion",1.0)
    AddFactionXP(player,1)
    if (GetAvailableCredits(player) != credits) throw "[FD-PROGRESSION] FAIL double payout or excluded XP"
    player.SetPersistentVar("xp",PlayerGetMaxXPPerGen()-1)
    AddXP(player,5)
    if (GetAvailableCredits(player) != credits+1) throw "[FD-PROGRESSION] FAIL capped XP overpayment"
    AddXP(player,5)
    if (GetAvailableCredits(player) != credits+1) throw "[FD-PROGRESSION] FAIL max-level XP overpayment"
    player.SetPersistentVar("xp",xp+1)
    player.XPChanged()
    credits = GetAvailableCredits(player)
    FDFW_RestoreServer(player,expect table(fdrlProfiles.profiles[player].custom["T_LOADOUT_0.json"]))
    AddTitanXP(player,3)
    if (GetAvailableCredits(player) != credits+3) throw "[FD-PROGRESSION] FAIL custom Titan credit"
    FDFW_RestoreServer(player,{})
    wait 0.5
    if (!FDRL_ProfileFlushCurrent(player)) throw "[FD-PROGRESSION] FAIL credited profile save"
    if (fdrlProfiles.committed[player].values[FDRL_ProfilePaths().find("credits")].v != GetAvailableCredits(player))
        throw "[FD-PROGRESSION] FAIL credit acknowledgement"
    print("[FD-PROGRESSION] PASS immediate XP credits, custom Titan, cap, exclusions, no match-end duplication and verified save")
}
#endif

#if UI
void function FDProgression_WaitLobbySave()
{
    float deadline=Time()+30.0
    while (fdrlLobbyProfile.committing || fdrlLobbyProfile.slots.len())
    {
        if (Time()>deadline) throw "[FD-PROGRESSION] FAIL lobby save did not finish"
        WaitFrame()
    }
}

void function FDProgression_ConnectedMenu()
{
    wait 0.5
    UpdateAllCachedPilotLoadouts()
    if (GetCachedPilotLoadout(0).primary != "mp_weapon_smr") throw "[FD-PROGRESSION] FAIL connected SMR menu refresh"
    print("[FD-PROGRESSION] PASS connected native menu agrees with SMR spawn")
}

void function FDProgression_BeforeStart()
{
    wait 1.0
    table loaded = FDRL_StoreLoad("profile")
    if (GetConVarString("fd_resume_stage") == "write")
    {
        if (!loaded.absent) throw "[FD-PROGRESSION] FAIL fresh test already has a profile"
        SetCachedLoadoutValue(GetUIPlayer(),"pilot",0,"primary","mp_weapon_smr")
        waitthread FDProgression_WaitLobbySave()
        loaded = FDRL_StoreLoad("profile")
        if (!loaded.ok || loaded.absent || loaded.payload.initialized || loaded.payload.lobbyEdits["pilotLoadouts[0].primary"] != "mp_weapon_smr")
            throw "[FD-PROGRESSION] FAIL first-boot menu edit"
        UpdateAllCachedPilotLoadouts()
        if (GetCachedPilotLoadout(0).primary != "mp_weapon_smr") throw "[FD-PROGRESSION] FAIL first-boot native refresh erased SMR"
        print("[FD-PROGRESSION] PASS first-boot SMR edit saved without importing old progression")
    }
    else
    {
        waitthread FDRL_ApplyLocalLoadouts(FDRL_HexEncode(EncodeJSON(loaded.payload)))
        UpdateAllCachedPilotLoadouts()
        InitUISpawnLoadoutIndexes()
        if (GetCachedPilotLoadout(0).primary != "mp_weapon_smr" || uiGlobal.pilotSpawnLoadoutIndex != 0)
            throw "[FD-PROGRESSION] FAIL restart menu/selected slot"
        if (FDRL_ProfileInt(GetUIPlayer(),"credits") != loaded.payload.values[FDRL_ProfilePaths().find("credits")].v)
            throw "[FD-PROGRESSION] FAIL restart credits display source"
        print("[FD-PROGRESSION] PASS restart SMR menu, selected slot and saved credits")
    }
}

void function FDProgression_AfterExit()
{
    table loaded = FDRL_StoreLoad("profile")
    if (!loaded.ok || loaded.absent || !loaded.payload.initialized) throw "[FD-PROGRESSION] FAIL saved exit profile"
    int credits = expect int(loaded.payload.values[FDRL_ProfilePaths().find("credits")].v)
    waitthread FDRL_ApplyLocalLoadouts(FDRL_HexEncode(EncodeJSON(loaded.payload)))
    // Reproduce the late native refresh that previously displayed the old R-201.
    UpdateAllCachedPilotLoadouts()
    if (GetCachedPilotLoadout(0).primary != "mp_weapon_smr") throw "[FD-PROGRESSION] FAIL exit menu reverted SMR"
    string secondary = GetCachedPilotLoadout(0).secondary
    string weapon3 = GetCachedPilotLoadout(0).weapon3
    SwapSecondaryAndWeapon3LoadoutData(GetUIPlayer(),0)
    WaitFrame()
    UpdateAllCachedPilotLoadouts()
    waitthread FDProgression_WaitLobbySave()
    loaded = FDRL_StoreLoad("profile")
    if (loaded.payload.values[FDRL_ProfilePaths().find("pilotLoadouts[0].secondary")].v != weapon3 ||
        loaded.payload.values[FDRL_ProfilePaths().find("pilotLoadouts[0].weapon3")].v != secondary)
        throw "[FD-PROGRESSION] FAIL standalone weapon swap not saved"
    SwapSecondaryAndWeapon3LoadoutData(GetUIPlayer(),0)
    waitthread FDProgression_WaitLobbySave()
    FDProgression_SelectPilot(1)
    waitthread FDProgression_WaitLobbySave()
    loaded = FDRL_StoreLoad("profile")
    if (loaded.payload.values[FDRL_ProfilePaths().find("pilotSpawnLoadout.index")].v != 1)
        throw "[FD-PROGRESSION] FAIL actual menu slot selection not saved"
    FDProgression_SelectPilot(0)
    waitthread FDProgression_WaitLobbySave()
    SetCachedLoadoutValue(GetUIPlayer(),"pilot",0,"primary","mp_weapon_rspn101")
    WaitFrame()
    UpdateAllCachedPilotLoadouts()
    waitthread FDProgression_WaitLobbySave()
    UpdateAllCachedPilotLoadouts()
    if (GetCachedPilotLoadout(0).primary != "mp_weapon_rspn101") throw "[FD-PROGRESSION] FAIL ordinary lobby edit overwritten"
    SetCachedLoadoutValue(GetUIPlayer(),"pilot",0,"primary","mp_weapon_smr")
    waitthread FDProgression_WaitLobbySave()
    UpdateAllCachedPilotLoadouts()
    loaded = FDRL_StoreLoad("profile")
    if (GetCachedPilotLoadout(0).primary != "mp_weapon_smr" || loaded.payload.values[FDRL_ProfilePaths().find("pilotLoadouts[0].primary")].v != "mp_weapon_smr")
        throw "[FD-PROGRESSION] FAIL SMR menu/save mismatch"
    if (loaded.payload.values[FDRL_ProfilePaths().find("credits")].v != credits)
        throw "[FD-PROGRESSION] FAIL lobby edits changed saved credits"
    print("[FD-PROGRESSION] PASS exit SMR menu, standalone swap, actual slot selection and offline edits")
}
#endif
