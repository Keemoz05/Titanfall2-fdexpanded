// Appended to the profile script only in isolated test copies.
void function FDReview_Check(var condition, string message)
{
    if(!condition) throw "[FD-REVIEW] FAIL " + message
}

#if SERVER
void function FDReview_Server(entity player, string stage)
{
    table profile = FDRL_ProfileCapture(player)
    FDReview_Check(FDRL_ProfileValid(profile),"native full profile validates")
    array<string> paths = FDRL_ProfilePaths()
    foreach(int index, string path in paths)
        FDReview_Check(FDRL_ProfileFieldType(path)==typeof FDRL_ProfileValue(player,path),"native field type " + path)
    profile.values[paths.find("xp")].v = "bad"
    FDReview_Check(!FDRL_ProfileValid(profile),"XP string rejected before backup selection")
    table first = FDRL_EmptyProfile("test")
    first.lobbyEdits <- { ["pilotSpawnLoadout.index"] = "bad" }
    FDReview_Check(!FDRL_ProfileValid(first),"first-boot wrong field type rejected")
    print("[FD-REVIEW] PASS native field types and malformed profile rejection")
    local run = FDRL_Run(player)
    if(stage=="write")
    {
        table captured = FDRL_PlayerCheckpoint(player)
        FDReview_Check(typeof captured.run.monarch.scaling=="int","new checkpoint Monarch zero is integer")
        captured.run.monarch.scaling = 0.0
        FDReview_Check(FDRL_ValidateRunSnapshot(captured.run),"old float-zero checkpoint stays supported")
        captured.run.monarch.scaling = 0.5
        FDReview_Check(!FDRL_ValidateRunSnapshot(captured.run),"malformed Monarch scaling rejected")
        array previous = clone expect array(run.pilotAugments)
        run.pilotAugments = ["pulse_holo"]
        FDRL_PilotApply(player,run)
        FDReview_Check(PlayerHasPassive(player,ePassives.PAS_FAST_EMBARK),"augment passive acquired")
        GivePilotLoadout(player,GetActivePilotLoadout(player))
        FDReview_Check(!PlayerHasPassive(player,ePassives.PAS_FAST_EMBARK),"native loadout removed passive")
        FDRL_PilotApply(player,run)
        FDReview_Check(PlayerHasPassive(player,ePassives.PAS_FAST_EMBARK),"augment passive restored after native reset")
        run.pilotAugments = previous
        FDRL_PilotApply(player,run)
        print("[FD-REVIEW] PASS passive restoration after actual GivePilotLoadout")
    }
    if(stage=="read-combat")
    {
        table saved = FDRL_StoreLoad("run",true)
        FDReview_Check(typeof saved.payload.players[FDRL_PlayerIdentity(player)].run.monarch.scaling=="float","fixture loaded legacy float zero")
        FDReview_Check(typeof run.monarch.scaling=="int" && run.monarch.scaling==0,"resume normalized old Monarch life state")
        TitanLoadoutDef kit = GetBaseTitanByClassNoPersist("vanguard")
        entity pet = CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin(),<0,0,0>)
        DispatchSpawn(pet)
        FDRL_Apply(player)
        entity soul = pet.GetTitanSoul()
        FDReview_Check(typeof soul.s.fdrlMonarchScaling=="int","real Monarch applies resumed integer stats")
        run.monarch = {count=4,owned=[1,2,3],scaling=1}
        FDRL_MonarchRestore(pet,run)
        FDRL_MonarchSoulDied(soul,null)
        FDReview_Check(run.monarch.count==4,"null damage preserves cleanup progression")
        pet.Die(svGlobal.worldspawn,svGlobal.worldspawn,{scriptType=DF_SKIP_DAMAGE_PROT|DF_SKIPS_DOOMED_STATE|DF_GIB,damageSourceId=eDamageSourceId.damagedef_suicide})
        WaitFrame()
        FDReview_Check(run.monarch.count==0 && typeof run.monarch.scaling=="int","actual death still resets Monarch progression")
        print("[FD-REVIEW] PASS legacy Monarch resume, real Auto-Titan stats, null damage and actual death")
    }
}
#endif

#if UI
void function FDReview_WaitLobby()
{
    float deadline = Time()+25.0
    while(fdrlLobbyProfile.committing)
    {
        FDReview_Check(Time()<deadline,"lobby worker timed out")
        WaitFrame()
    }
}

void function FDReview_EditDuringWrite()
{
    SetCachedLoadoutValue(GetUIPlayer(),"pilot",0,"name","ReviewNewest")
}

void function FDReview_BeforeStart()
{
    table initial = FDRL_EmptyProfile("review_profile")
    FDReview_Check(FDRL_StoreSave("profile",expect string(initial.identity),initial),"seed first-boot baseline")
    SetConVarBool("fd_review_fail_lobby",true)
    SetCachedLoadoutValue(GetUIPlayer(),"pilot",0,"name","ReviewPending")
    waitthread FDReview_WaitLobby()
    FDReview_Check(fdrlLobbyProfile.slots.contains("pilotLoadouts[0]."),"failed saves retain dirty slot")
    FDReview_Check(!("lobbyEdits" in FDRL_StoreLoad("profile").payload),"failed head preserves prior record")
    CloseAllDialogs()
    SetConVarBool("fd_review_fail_lobby",false)
    UpdateAllCachedPilotLoadouts()
    FDReview_Check(GetCachedPilotLoadout(0).name=="ReviewPending","refresh preserves pending menu edit")
    waitthread FDReview_WaitLobby()
    FDReview_Check(!fdrlLobbyProfile.slots.len() && FDRL_StoreLoad("profile").payload.lobbyEdits["pilotLoadouts[0].name"]=="ReviewPending","menu refresh retries and verifies pending edit")
    SetConVarBool("fd_review_edit_during_write",true)
    SetCachedLoadoutValue(GetUIPlayer(),"pilot",0,"name","ReviewOlder")
    waitthread FDReview_WaitLobby()
    FDReview_Check(!fdrlLobbyProfile.slots.len() && FDRL_StoreLoad("profile").payload.lobbyEdits["pilotLoadouts[0].name"]=="ReviewNewest","edit made during write receives another verified snapshot")
    print("[FD-REVIEW] PASS failed lobby writes, pending cache protection, retry and concurrent edits")
}

void function FDReview_AfterExit()
{
    table current = FDRL_StoreLoad("profile")
    FDReview_Check(current.ok && current.payload.initialized,"full profile after exit")
    FDReview_Check(FDRL_StoreSave("profile",expect string(current.identity),expect table(current.payload)),"create known valid previous head")
    current = FDRL_StoreLoad("profile")
    string path = "fd_profile_v1."+current.slot+".json"
    table record = FDRL_ReadRecord(path)
    record.data.payload.values[FDRL_ProfilePaths().find("xp")].v = "corrupt"
    FDReview_Check(FDRL_VerifiedWrite(path,expect table(record.data)),"inject wrong field type into newest test record")
    table recovered = FDRL_StoreLoad("profile")
    FDReview_Check(recovered.ok && recovered.generation<current.generation && FDRL_ProfileValid(recovered.payload),"wrong type falls back to valid previous head")
    FDReview_Check(FDRL_StoreSave("profile",expect string(recovered.identity),expect table(recovered.payload)),"repair newest test record before restart")
    print("[FD-REVIEW] PASS profile fallback from wrong-type current record to verified backup")
}
#endif
