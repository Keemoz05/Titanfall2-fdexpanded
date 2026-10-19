// Appended only to _gamemode_fd.nut so this exercises its real summary function.
void function FDRate_Verify( entity player )
{
    table saved=FDRate_Capture(player)
    int oldDifficulty=difficultyLevel
    int oldCompleted=file.players[player].wavesCompleted
    int oldWave=GetGlobalNetInt("FD_currentWave")
    int oldRemaining=GetGlobalNetInt("FD_restartsRemaining")
    int oldCount=GetGlobalNetInt("FD_AICount_Current")
    int oldTotal=GetGlobalNetInt("FD_AICount_Total")
    int oldMultiplier=player.GetPlayerNetInt("xpMultiplier")
    OnThreadEnd(void function() : (player,saved,oldDifficulty,oldCompleted,oldWave,oldRemaining,oldCount,oldTotal,oldMultiplier)
    {
        FDRate_Restore(player,saved)
        difficultyLevel=oldDifficulty
        file.players[player].wavesCompleted=oldCompleted
        SetGlobalNetInt("FD_currentWave",oldWave)
        SetGlobalNetInt("FD_restartsRemaining",oldRemaining)
        SetGlobalNetInt("FD_AICount_Current",oldCount)
        SetGlobalNetInt("FD_AICount_Total",oldTotal)
        player.SetPlayerNetInt("xpMultiplier",oldMultiplier)
        SetUIVar(level,"showGameSummary",false)
    })
    try
    {
        int checks=0
        foreach(int diff in [eFDDifficultyLevel.EASY,eFDDifficultyLevel.NORMAL,eFDDifficultyLevel.HARD,eFDDifficultyLevel.MASTER,eFDDifficultyLevel.INSANE])
            foreach(bool won in [false,true])
                foreach(int retries in [0,3])
                    foreach(bool halfway in [false,true])
                        foreach(int boost in [0,1])
                        {
                            if(won && !halfway) continue
                            FDRate_Reset(player)
                            difficultyLevel=diff
                            player.SetPlayerNetInt("xpMultiplier",boost)
                            int completed=won ? 5 : 2
                            file.players[player].wavesCompleted=completed
                            SetGlobalNetInt("FD_currentWave",won ? 4 : 2)
                            SetGlobalNetInt("FD_restartsRemaining",retries)
                            SetGlobalNetInt("FD_AICount_Total",100)
                            SetGlobalNetInt("FD_AICount_Current",halfway ? 50 : 51)
                            int incremental=2*completed+(!won && halfway ? 1 : 0)
                            table contribution
                            contribution[FDFW_Type(GetActiveTitanLoadout(player).titanClass)] <- 1.0
                            FDRL_AegisAward(player,incremental,contribution)
                            int expected=retries+completed+(won ? 4 : 2)+(halfway ? 1 : 0)+1
                            if(won)
                            {
                                bool doubleXP=GetCurrentPlaylistVarInt("double_xp_enabled",0)!=0
                                int bonus=diff==eFDDifficultyLevel.MASTER ? 10 : diff==eFDDifficultyLevel.INSANE ? 15 : 5
                                if(diff==eFDDifficultyLevel.EASY) { if(doubleXP && boost>0) bonus*=2 }
                                else if(diff>=eFDDifficultyLevel.HARD) { if(doubleXP) bonus*=2; if(boost>0) bonus*=2 }
                                if(diff==eFDDifficultyLevel.EASY || diff==eFDDifficultyLevel.NORMAL) expected+=1+(boost>0 || doubleXP ? bonus : 0)
                                else if(diff==eFDDifficultyLevel.HARD) expected+=FD_XP_HARD_WIN+FD_XP_HARD_WAVE_BONUS+bonus
                                else if(diff==eFDDifficultyLevel.MASTER) expected+=FD_XP_MASTER_WIN+FD_XP_MASTER_WAVE_BONUS+bonus
                                else expected+=FD_XP_INSANE_WIN+FD_XP_INSANE_WAVE_BONUS+bonus
                            }
                            RegisterPostSummaryScreenForMatch(won)
                            if(fabs(FDRate_Total(player)-float(expected))>0.0001) throw "Native total differs: difficulty="+diff+" victory="+won+" halfway="+halfway+" retries="+retries+" boost="+boost+" expected="+expected+" actual="+FDRate_Total(player)
                            RegisterPostSummaryScreenForMatch(won)
                            if(fabs(FDRate_Total(player)-float(expected))>0.0001) throw "Repeated native summary awarded twice"
                            checks++
                        }
        FDRate_Reset(player)
        FDRL_AegisAward(player,1,{archon=1.0,brute4=3.0})
        if(fabs(FDRate_Total(player)-1.0)>0.0001 || FDRL_ServerAegisXP(player,"archon")!=0 || FDRL_ServerAegisXP(player,"brute4")!=0) throw "Fractional contribution credit was lost"
        FDRL_AegisAward(player,3,{archon=1.0,brute4=3.0})
        if(FDRL_ServerAegisXP(player,"archon")!=1 || FDRL_ServerAegisXP(player,"brute4")!=3) throw "Fractional XP did not accumulate"
        FDRL_AegisBegin()
        if(FDRL_AegisPlayerState(player).awarded!=0 || fabs(FDRate_Total(player)-4.0)>0.0001) throw "Retry removed permanent Aegis XP or retained failed-attempt summary deduction"
        print("[FD-AEGIS-RATE] PASS "+checks+" actual native summaries across five difficulties, wins/failures, halfway, retries and boosts; duplicate prevention, contribution fractions and permanent retry XP")
    }
    catch(ex) { print("[FD-AEGIS-RATE] FAIL "+ex) }
    for(int i=0;i<40;i++) print("[FD-AEGIS-RATE] flush "+i)
}
