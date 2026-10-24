// Appended to the disposable native FD script. Empty wave 1 only in this test
// lets the real wave loop reach its next break without synthetic completion.
void function FDNext_Ready(entity player)
{
    var run=FDRL_Run(player)
    GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
    for(int wave=0;wave<2;wave++)
    {
        float deadline=Time()+70.0
        while(Time()<deadline && run.prepared!=wave) wait 0.1
        FDNext_Check(run.prepared==wave,"Next native wave did not prepare")
        if(run.claimed!=wave)
        {
            FDRL_Command(player,["reward_open"])
            FDRL_Command(player,["choose",string(wave),"0",FDRL_Type(player),string(run.reward.opening),string(run.reward.revisions[0]),expect string(run.reward.cards[0])])
        }
        deadline=Time()+10.0
        while(!GetGlobalNetBool("FD_waitingForReady") && Time()<deadline) wait 0.1
        FDNext_Check(GetGlobalNetBool("FD_waitingForReady") && !player.GetPlayerNetBool("FD_readyForNextWave"),"Ready gate did not reset at wave "+wave)
        if(wave==0) FDNext_Check(PlayerEarnMeter_GetOwnedFrac(player)<1.0 && !IsValid(player.GetPetTitan()),"Fresh wave-1 pause granted a free Titan")
        int cash=GetPlayerMoney(player)
        string cards=EncodeJSON(run.reward)
        for(int second=0;second<80;second++)
        {
            FDNext_Check(GetGlobalNetBool("FD_waitingForReady") && !GetGlobalNetBool("FD_waveActive") && GetGlobalNetInt("FD_waveState")==WAVE_STATE_BREAK,"Wave started without Ready")
            FDNext_Check(GetGlobalNetTime("FD_nextWaveStartTime")==0.0,"Manual break has a countdown")
            wait 1.0
        }
        FDNext_Check(FDRL_CaptureCheckpoint().phase=="intermission","Waiting checkpoint is not an intermission")
        FDNext_Check(GetPlayerMoney(player)==cash && EncodeJSON(run.reward)==cards,"Waiting duplicated cash or changed reward choices")
        if(wave==0) FDNext_Check(PlayerEarnMeter_GetOwnedFrac(player)<1.0,"Waiting for Ready granted a free Titan")
        ServerToClientStringCommand(player,"fd_next_ready capture")
        wait 0.4
        if(wave==0)
        {
            WaveSpawnEvents[0].clear()
            SetGlobalNetInt("FD_AICount_Current",0)
            SetGlobalNetInt("FD_AICount_Total",0)
        }
        ServerToClientStringCommand(player,"fd_next_ready true")
        deadline=Time()+10.0
        while(!GetGlobalNetBool("FD_waveActive") && Time()<deadline) wait 0.05
        FDNext_Check(GetGlobalNetBool("FD_waveActive") && !GetGlobalNetBool("FD_waitingForReady"),"Native Ready command did not start the wave")
        ServerToClientStringCommand(player,"fd_next_ready true")
        wait 0.2
        FDNext_Check(!player.GetPlayerNetBool("FD_readyForNextWave"),"Combat accepted a Ready command for the next break")
        print("[FD-NEXT] PASS native Ready gate wave="+wave+" waited 80 seconds, no countdown or duplicate rewards, Ready starts combat")
    }
    SetConVarInt("fd_next_done",1)
}
