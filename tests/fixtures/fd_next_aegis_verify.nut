// Appended to the real FD gamemode only in a disposable profile.
void function FDNext_Aegis(entity player)
{
    waitthread FDRate_Verify(player)
    int oldDouble=GetCurrentPlaylistVarInt("double_xp_enabled",0)
    bool oldLiveFire=file.isLiveFireMap
    int oldDifficulty=difficultyLevel
    int oldWave=GetGlobalNetInt("FD_currentWave")
    int oldCompleted=file.players[player].wavesCompleted
    int oldRemaining=GetGlobalNetInt("FD_restartsRemaining")
    int checks=0
    foreach(int doubled in [oldDouble]) foreach(bool composition in [false,true]) foreach(int waves in [1,5,20])
        foreach(int diff in [0,1,2,3,4]) foreach(int boost in [0,1])
        {
            file.isLiveFireMap=!composition
            difficultyLevel=diff
            file.players[player].wavesCompleted=waves
            SetGlobalNetInt("FD_currentWave",waves-1)
            SetGlobalNetInt("FD_AICount_Total",100)
            SetGlobalNetInt("FD_AICount_Current",0)
            int retries=diff==4 ? 0 : 2
            SetGlobalNetInt("FD_restartsRemaining",retries)
            player.SetPlayerNetInt("xpMultiplier",boost)
            FDRate_Reset(player)
            FDRL_AegisAward(player,2*waves,{ion=1.0})
            int bonus=diff==3 ? 10 : diff==4 ? 15 : 5
            if(diff==0 && doubled>0 && boost>0) bonus*=2
            if(diff>=2) { if(doubled>0) bonus*=2; if(boost>0) bonus*=2 }
            int victory=diff<2 ? 1+(boost>0 || doubled>0 ? bonus : 0) : diff==2 ? FD_XP_HARD_WIN+FD_XP_HARD_WAVE_BONUS+bonus : diff==3 ? FD_XP_MASTER_WIN+FD_XP_MASTER_WAVE_BONUS+bonus : FD_XP_INSANE_WIN+FD_XP_INSANE_WAVE_BONUS+bonus
            int expected=retries+2*waves+(composition ? 1 : 0)+victory
            RegisterPostSummaryScreenForMatch(true)
            FDNext_Check(fabs(FDRate_Total(player)-float(expected))<0.0001,"Extended native summary mismatch difficulty="+diff+" waves="+waves+" double="+doubled+" boost="+boost+" expected="+expected+" actual="+FDRate_Total(player))
            RegisterPostSummaryScreenForMatch(true)
            FDNext_Check(fabs(FDRate_Total(player)-float(expected))<0.0001,"Extended summary repeated payment")
            if(waves==5 && doubled==0 && boost==0 && composition) print("[FD-NEXT] native five-wave solo win difficulty="+diff+" XP="+expected+" retries="+retries)
            checks++
        }
    file.isLiveFireMap=oldLiveFire
    difficultyLevel=oldDifficulty
    file.players[player].wavesCompleted=oldCompleted
    SetGlobalNetInt("FD_currentWave",oldWave)
    SetGlobalNetInt("FD_restartsRemaining",oldRemaining)
    player.SetPlayerNetInt("xpMultiplier",0)
    SetUIVar(level,"showGameSummary",false)
    print("[FD-NEXT] PASS "+checks+" additional actual summaries: 1/5/20 waves, boosts, composition and duplicate calls; native double XP="+oldDouble)
    waitthread FDNext_AegisDamage(player)
    FDNext_Check(GetConVarInt("fd_next_done")==2,"Damage audit child did not complete")
    FDNext_Check(FD_TitanGetXPForLevel("ion",20)==340,"Loaded rank-20 threshold differs")
    FDNext_Check(FD_TitanGetXPForLevel("ion",24)==420,"Loaded max-rank threshold differs")
    FDNext_Check(FD_TitanGetMaxXP("ion")==440,"Loaded stored XP cap differs")
    print("[FD-NEXT] PASS loaded thresholds rank20=340 rank24=420 storedCap=440; retries="+FD_GetNumRestartsLeft()+" roundscorelimit="+GetCurrentPlaylistVarInt("roundscorelimit",3))
    FDRate_Reset(player)
    FDRL_AegisBegin()
    SetGlobalNetInt("FD_AICount_Total",100)
    SetGlobalNetInt("FD_AICount_Current",51)
    FDRL_AegisMilestone()
    FDNext_Check(FDRate_Total(player)==0.0,"Premature half milestone")
    SetGlobalNetInt("FD_AICount_Current",50)
    FDRL_AegisMilestone()
    FDRL_AegisMilestone()
    FDNext_Check(FDRate_Total(player)==1.0,"Half milestone not once-only")
    FDRL_AegisFail()
    FDRL_AegisFail()
    FDNext_Check(FDRate_Total(player)==1.0,"Failure duplicated milestone")
    FDRL_AegisBegin()
    FDNext_Check(FDRate_Total(player)==1.0 && FDRL_AegisPlayerState(player).awarded==0,"Retry lost permanent XP or kept failed attempt deduction")
    FDRL_AegisWaveComplete()
    FDRL_AegisWaveComplete()
    FDNext_Check(FDRate_Total(player)==3.0,"Replay milestone/completion not once-only")
    FDRL_AegisSummary(player,14)
    FDRL_AegisSummary(player,14)
    FDNext_Check(FDRate_Total(player)==15.0,"Summary did not pay just final attempt balance")
    FDNext_Check(!FDRL_RunStorageAvailable(),"Live run saving is not paused")
    FDNext_Check(FDRL_ProfileFlushCurrent(player),"Permanent XP failed verified flush while run saving paused")
    print("[FD-NEXT] PASS half/completion/fail/retry/summary deduplication and paused-run permanent XP flush")
    SetConVarInt("fd_next_done",1)
}

void function FDNext_AegisDamage(entity player)
{
    FDRate_Reset(player)
    FDRL_AegisBegin()
    entity victim=CreateNPC("npc_soldier",TEAM_IMC,player.GetOrigin()+<500,0,0>,<0,0,0>)
    DispatchSpawn(victim)
    victim.EnableNPCFlag(NPC_IGNORE_ALL)
    victim.SetMaxHealth(1000)
    victim.SetHealth(1000)
    entity attack=CreateEntity("info_target")
    attack.s.fdrlDamageContext <- {run=FDRL_Run(player),type="archon",pilot=false}
    DispatchSpawn(attack)
    int health=victim.GetHealth()
    victim.TakeDamage(100,player,attack,{damageSourceId=eDamageSourceId.mp_weapon_rspn101})
    int actual=health-victim.GetHealth()
    table first=FDRL_AegisPlayerState(player)
    FDNext_Check(actual>0 && fabs(FDRL_AegisNumber(first.interval.archon)-float(actual))<0.001,"Actual owned health damage ledger differs")
    attack.s.fdrlDamageContext={run=FDRL_Run(player),type="brute4",pilot=false}
    victim.SetHealth(20)
    victim.TakeDamage(1000,player,attack,{damageSourceId=eDamageSourceId.mp_weapon_rspn101})
    table lethal=FDRL_AegisPlayerState(player)
    FDNext_Check(fabs(FDRL_AegisNumber(lethal.interval.brute4)-20.0)<0.001,"Overkill inflated combat contribution")
    FDRL_AegisAward(player,1,expect table(lethal.interval))
    FDNext_Check(fabs(FDRL_ServerAegisExactXP(player,"archon")-float(actual)/float(actual+20))<0.0001,"Fractional multi-chassis damage split differs")
    attack.Destroy()
    if(IsValid(victim)) victim.Destroy()
    print("[FD-NEXT] PASS real owned hits, effective health damage, overkill clamp and fractional chassis split")
    entity titan=FDTitanTeam_CreateNPC("titan_atlas_tracker",player.GetOrigin()+<800,0,0>,<0,0,0>,"Aegis shield fixture",false)
    SetTeam(titan,TEAM_IMC)
    titan.EnableNPCFlag(NPC_IGNORE_ALL)
    titan.SetMaxHealth(100000)
    titan.SetHealth(100000)
    entity helper=CreateEntity("info_target")
    DispatchSpawn(helper)
    foreach(string type in FDRL_TYPES)
    {
        FDRate_Reset(player)
        FDRL_AegisBegin()
        helper.s.fdrlDamageContext <- {run=FDRL_Run(player),type=type,pilot=false}
        titan.GetTitanSoul().SetShieldHealth(50)
        int before=titan.GetHealth()+titan.GetTitanSoul().GetShieldHealth()
        titan.TakeDamage(100,player,helper,{damageSourceId=eDamageSourceId.mp_titanweapon_40mm})
        int loss=before-titan.GetHealth()-titan.GetTitanSoul().GetShieldHealth()
        table state=FDRL_AegisPlayerState(player)
        FDNext_Check(loss>0 && fabs(FDRL_AegisNumber(state.interval[type])-float(loss))<0.001,"Effective shield/health credit differs for "+type)
    }
    FDRate_Reset(player)
    FDRL_AegisBegin()
    entity ally=FDTitanTeam_CreateNPC("titan_atlas_tracker",player.GetOrigin()+<0,800,0>,<0,0,0>,"Unowned Aegis fixture",false)
    ally.EnableNPCFlag(NPC_IGNORE_ALL)
    titan.TakeDamage(100,ally,ally,{damageSourceId=eDamageSourceId.mp_titanweapon_40mm})
    FDNext_Check(FDRL_AegisPlayerState(player).interval.len()==0,"Unowned friendly damage entered player contribution")
    TitanLoadoutDef kit=GetBaseTitanByClassNoPersist("ronin")
    entity auto=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,player.GetOrigin()+<0,400,0>,<0,0,0>)
    DispatchSpawn(auto)
    wait 0.2
    auto.EnableNPCFlag(NPC_IGNORE_ALL)
    string autoType=FDRL_TitanType(auto)
    FDNext_Check(FDRL_TitanOwner(auto)==player && autoType=="ronin","Actual Auto-Titan fixture lacks native owner/loadout")
    titan.TakeDamage(100,auto,auto,{damageSourceId=eDamageSourceId.mp_titanweapon_40mm})
    table owned=FDRL_AegisPlayerState(player)
    FDNext_Check(autoType in owned.interval && owned.interval[autoType]>0,"Actual Auto-Titan damage lost chassis credit; context="+EncodeJSON(owned.interval))
    FDRate_Reset(player)
    FDRL_AegisBegin()
    FDRL_AegisAward(player,1,{pilot=100.0})
    FDNext_Check(FDRL_ServerAegisExactXP(player,FDFW_Type(GetActiveTitanLoadout(player).titanClass))==1.0,"Pilot-only interval did not use selected-next-Titan fallback")
    helper.Destroy()
    titan.Destroy()
    ally.Destroy()
    auto.Destroy()
    print("[FD-NEXT] PASS actual shields/health across nine chassis, unowned-friendly exclusion, Auto-Titan and selected fallback")
    SetConVarInt("fd_next_done",2)
}
