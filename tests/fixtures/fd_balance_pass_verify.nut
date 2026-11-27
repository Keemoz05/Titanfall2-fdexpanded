untyped
globalize_all_functions

void function FDCommand_Check(var ok,string message)
{
    if(!ok) throw message
    print("[FD-COMMAND] PASS "+message)
}
#if UI
bool fdBalanceStarted=false
void function FDCommand_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDBalance_Start() })
}
void function FDBalance_Start()
{
    if(fdBalanceStarted) return
    fdBalanceStarted=true
    wait 3.0
    try
    {
        if(FDRL_ProfileNeedsChoice())
        {
            FDRL_CreateProfileChoice(false)
            waitthread FDRL_ProfileSubmitName()
        }
        while(FDRL_ProfileChanging()) WaitFrame()
        CloseAllDialogs()
        FDSolo_Open(null)
        SetConVarInt("fd_solo_port",GetConVarInt("fd_command_port"))
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist","fd_easy")
        FDSolo_Start()
        print("[FD-COMMAND] PASS UI regular wave-1 launch")
    }
    catch(ex) { print("[FD-COMMAND] FAIL UI "+ex); ClientCommand("quit") }
}
#endif
#if CLIENT
void function FDCommand_ClientInit() { print("[FD-COMMAND] PASS CLIENT balance scripts compiled") }
#endif
#if SERVER
void function FDCommand_ServerInit()
{
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddCallback_EntitiesDidLoad(void function() { thread FDBalance_Run() })
}
void function FDBalance_Run()
{
    array<entity> created
    try
    {
        float deadline=Time()+100.0
        while((GetGameState()!=eGameState.Playing || !GetPlayerArrayOfTeam(TEAM_MILITIA).len()) && Time()<deadline) wait 0.1
        entity player=GetPlayerArrayOfTeam(TEAM_MILITIA)[0]
        while((!IsAlive(player) || FDRL_Run(player)==null || FDRL_Run(player).prepared!=0) && Time()<deadline) wait 0.1
        var run=FDRL_Run(player)
        FDCommand_Check(run.prepared==0 && run.initialCoins && GetPlayerMoney(player)==500,"regular new run starts wave 1 with exactly 500 coins")
        FDRL_InitialCoins(player,0)
        FDCommand_Check(GetPlayerMoney(player)==500,"repeated preparation cannot repeat starting coins")
        delete run.initialCoins
        FDRL_InitialCoins(player,0)
        FDCommand_Check(GetPlayerMoney(player)==500,"older run without initial-grant eligibility receives no top-up")
        run.initialCoins <- true
        FDCommand_Check(!FDRL_CardsEnabled(run) && FDRL_AugmentPrice(run)==350,"default Cards Off augment price is 350")
        FDCommand_Check(FDRL_AugmentPrice({rewardCards=true})==350,"Cards On augment price remains 350")
        run.claimed=run.prepared; run.reward.active=false
        string type=FDRL_Type(player)
        SetMoneyForPlayer(player,349)
        FDRL_Command(player,["buy",string(run.prepared),type,"shield_recovery"])
        FDCommand_Check(GetPlayerMoney(player)==349 && !run.shared.augments.contains("shield_recovery"),"actual shop rejects 349 coins")
        AddMoneyToPlayer(player,1)
        FDRL_Command(player,["buy",string(run.prepared),type,"shield_recovery"])
        FDCommand_Check(GetPlayerMoney(player)==0 && run.shared.augments.contains("shield_recovery") && run.retry.paid[run.retry.paid.len()-1].cost==350,"actual shop charges and records exactly 350 coins")

        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        entity old=player.GetPetTitan()
        if(IsValid(old)) old.Destroy()
        vector spawn=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist("ion"),spawn,<0,0,0>)
        DispatchSpawn(npc)
        wait 0.3
        PilotBecomesTitan(player,npc)
        wait 3.0
        while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
        player.SetInvulnerable()
        FDRL_Apply(player)
        entity soul=player.GetTitanSoul()
        int health=int(player.GetMaxHealth()*0.5)
        player.SetHealth(health)
        soul.SetShieldHealth(0)
        soul.s.fdrlLastDamageAt <- Time()
        soul.s.fdrlShieldTickAt <- Time()
        wait 9.7
        FDCommand_Check(soul.GetShieldHealth()==0 && player.GetHealth()==health,"no shield or health restoration before ten seconds")
        wait 1.3
        FDCommand_Check(soul.GetShieldHealth()>0 && soul.GetShieldHealth()<int(soul.GetShieldHealthMax()*0.10) && player.GetHealth()==health,"live passive starts shield-only recovery after ten seconds")
        int before=soul.GetShieldHealth()
        float start=Time()
        wait 2.0
        float expected=soul.GetShieldHealthMax()*0.05*(Time()-start)
        FDCommand_Check(fabs(float(soul.GetShieldHealth()-before)-expected)<soul.GetShieldHealthMax()*0.025 && player.GetHealth()==health,"live recovery rate is five percent maximum shields per second")
        soul.SetShieldHealth(soul.GetShieldHealthMax()-1)
        wait 1.0
        FDCommand_Check(soul.GetShieldHealth()==soul.GetShieldHealthMax() && player.GetHealth()==health,"shield cap absorbs excess without healing Titan health")
        wait 1.0
        FDCommand_Check(soul.GetShieldHealth()==soul.GetShieldHealthMax() && player.GetHealth()==health,"full shields never spill into Titan health")

        entity enemy=CreateNPCTitan("titan_atlas",TEAM_IMC,spawn+<600,0,0>,<0,180,0>)
        DispatchSpawn(enemy)
        created.append(enemy)
        TakeAllWeapons(enemy); enemy.EnableNPCFlag(NPC_IGNORE_ALL)
        player.ClearInvulnerable()
        float hitAt=Time()
        player.TakeDamage(100,enemy,enemy,{scriptType=DF_BULLET,damageSourceId=eDamageSourceId.mp_titanweapon_xo16})
        FDCommand_Check(FDRL_Number(soul.s.fdrlLastDamageAt)>=hitAt && soul.GetShieldHealth()<soul.GetShieldHealthMax(),"actual enemy damage restarts shield-recovery delay")
        player.SetInvulnerable()
        before=soul.GetShieldHealth()
        wait 2.0
        FDCommand_Check(soul.GetShieldHealth()==before && player.GetHealth()==health,"fresh damage blocks recovery without affecting Titan health")
        print("[FD-COMMAND] PASS SERVER finished")
    }
    catch(ex) { print("[FD-COMMAND] FAIL SERVER "+ex) }
    foreach(entity ent in created) if(IsValid(ent)) ent.Destroy()
    wait 0.5
    ServerCommand("quit")
}
#endif
