// Appended only to the copied native FD script to exercise the real payout sequence.
void function FDNext_Economy(entity player)
{
    int basePayout=GetCurrentPlaylistVarInt("fd_money_per_round",600)
    print("[FD-NEXT] native base wave payout="+basePayout+" solo="+FD_ScaleWavePayout(basePayout,1))
    FDNext_Check(basePayout>0,"Native playlist must provide a positive base wave payout")
    foreach(int humans in [1,2,3,4])
    {
        int expected=[2400,1200,800,600][humans-1]
        FDNext_Check(FD_ScaleWavePayout(600,humans)==expected,"Wrong base payout for "+humans+" humans")
    }
    FDNext_Check(FD_ScaleWavePayout(101,3)==134 && FD_ScaleWavePayout(0,1)==0 && FD_ScaleWavePayout(600,0)==2400 && FD_ScaleWavePayout(600,5)==600,"Custom-base rounding and count limits")
    array<entity> roster=GetPlayerArrayOfTeam(TEAM_MILITIA)
    FDNext_Check(FD_CountPayoutHumans(roster)==1,"Native solo roster must count one human")
    foreach(entity npc in GetNPCArrayByClass("npc_titan")) roster.append(npc)
    FDNext_Check(FD_CountPayoutHumans(roster)==1,"Friendly/enemy NPC Titans must not reduce the human multiplier")
    GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
    table prices
    foreach(BoostStoreData data in GetAvailableBoosts()) prices[data.itemRef] <- GetPlaylistBoostCost(data.itemRef,data.cost)
    foreach(bool bonuses in [false,true])
    {
        SetMoneyForPlayer(player,0)
        file.players[player].diedThisRound=!bonuses
        file.harvesterWasDamaged=!bonuses
        waitthread WaveBreak_ShowPlayerBonus()
        // MVP is always one native 100-coin bonus for the only human.
        int expected=FD_ScaleWavePayout(basePayout,1)+(bonuses ? 300 : 100)
        FDNext_Check(GetPlayerMoney(player)==expected,"Native payout or unchanged achievement bonuses differ: expected="+expected+" actual="+GetPlayerMoney(player))
        print("[FD-NEXT] PASS real wave payout="+expected+" optional bonuses="+bonuses)
    }
    foreach(int balance in [5001,10000,65536,16777217])
    {
        SetMoneyForPlayer(player,balance)
        wait 0.4
        ServerToClientStringCommand(player,"fd_next_money "+balance)
        float deadline=Time()+3.0
        while(Time()<deadline && (!("fdNextMoneyAck" in player.s) || player.s.fdNextMoneyAck!=balance)) wait 0.05
        FDNext_Check("fdNextMoneyAck" in player.s && player.s.fdNextMoneyAck==balance,"Native client money check did not finish")
    }
    SetMoneyForPlayer(player,10000)
    UpdateTeamReserve(200)
    player.SetOrigin(GetBoostStores()[0].GetOrigin()+<0,0,32>)
    ServerToClientStringCommand(player,"fd_next_bank TeamReserveWithdraw")
    float bankDeadline=Time()+3.0
    while(GetPlayerMoney(player)!=10100 && Time()<bankDeadline) wait 0.05
    FDNext_Check(GetPlayerMoney(player)==10100 && GetTeamReserve()==100,"Native bank withdrawal still caps the wallet")
    ServerToClientStringCommand(player,"fd_next_bank TeamReserveDeposit")
    bankDeadline=Time()+3.0
    while(GetPlayerMoney(player)!=10000 && Time()<bankDeadline) wait 0.05
    FDNext_Check(GetPlayerMoney(player)==10000 && GetTeamReserve()==200,"Native large-wallet deposit lost money")
    print("[FD-NEXT] PASS native bank withdraw/deposit above 5000")
    int kept=GetPlayerMoney(player)
    AddMoneyToPlayer(player,17)
    FDNext_Check(GetPlayerMoney(player)==kept+17,"Ordinary positive cash must not be multiplied")
    AddMoneyToPlayer(player,-17)
    foreach(BoostStoreData data in GetAvailableBoosts()) FDNext_Check(GetPlaylistBoostCost(data.itemRef,data.cost)==prices[data.itemRef],"Armory price changed")
    FDNext_Check(FDRL_UpgradePrice()==200 && FDRL_ShopPrice(GetConVarInt("fd_rl_augment_price"))==350 && FDRL_MORTAR_PRICE==1000,"Custom shop prices changed")
    // Complete the controlled payout, then fail the next attempt with banked earnings.
    FDRL_WaveEnd(0,false)
    var run=FDRL_Run(player)
    FDRL_Prepare(run,1)
    FDRL_RetryBegin(player,1)
    SetGlobalNetInt("FD_currentWave",1)
    FDRL_StartWave(1)
    UpdateTeamReserve(0)
    FDRL_AddWaveMoney(player,250)
    FDNext_Check(GetPlayerMoney(player)==kept+250 && run.waveEarnings==250,"Combat income remains unscaled")
    FDRL_TransferWaveMoney(player,"deposit",100)
    AddMoneyToPlayer(player,-100)
    UpdateTeamReserve(100)
    FDRL_FailWave()
    FDNext_Check(GetPlayerMoney(player)==kept && GetTeamReserve()==0 && run.waveEarnings==0,"Retry must keep the completed wave payout and remove failed-attempt earnings/bank transfers")
    FDRL_FailWave()
    FDNext_Check(GetPlayerMoney(player)==kept,"Repeated failure must not duplicate the wave payout")
    table snapshot=FDRL_CaptureCheckpoint()
    FDNext_Check(FDRL_CheckpointValid(snapshot) && snapshot.players[FDRL_PlayerIdentity(player)].run.cash==kept,"Scaled payout forms a valid checkpoint")
    FDNext_Check(FDRL_StoreSave("run",expect string(snapshot.identity),snapshot),"Scaled-payout checkpoint write failed")
    table loaded=FDRL_StoreLoad("run",true)
    FDNext_Check(loaded.ok && FDRL_JSONEqual(loaded.payload,snapshot) && GetPlayerMoney(player)==kept,"Verified save/read must preserve cash without paying again")
    SetMoneyForPlayer(player,4900)
    AddMoneyToPlayer(player,FD_ScaleWavePayout(basePayout,1))
    FDNext_Check(GetPlayerMoney(player)==4900+FD_ScaleWavePayout(basePayout,1),"Wave payout still has a wallet cap")
    print("[FD-NEXT] PASS uncapped wallet/client/shop, 1/2/3/4-human payouts, unchanged prices, retry/bank rollback and verified checkpoint")
    SetConVarInt("fd_next_done",1)
}
