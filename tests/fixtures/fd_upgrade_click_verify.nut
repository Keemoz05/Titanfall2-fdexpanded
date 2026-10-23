untyped
globalize_all_functions

// Test setup and observations only. Purchases must come from real UI input.
#if SERVER
void function FDClick_Server(entity player)
{
    try
    {
        var run=FDRL_Run(player)
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        SetGlobalNetTime("FD_nextWaveStartTime",Time()+1200.0)
        FDRL_Command(player,["reward_open"])
        FDRL_Command(player,["choose",string(run.prepared),"0",FDRL_Type(player),string(run.reward.opening),string(run.reward.revisions[0]),expect string(run.reward.cards[0])])
        SetMoneyForPlayer(player,5000)
        FDRL_PushUI(player,"update")
        SetConVarInt("fd_click_ready",1)
        float deadline=Time()+720.0
        string previous=""
        bool lowCash=false
        while(Time()<deadline && GetConVarInt("fd_click_finish")==0)
        {
            string state=EncodeJSON({cash=GetPlayerMoney(player),ranks=run.shared.ranks,squad=FDRL_MortarOwned(run)})
            if(state!=previous) { print("[FD-CLICK] SERVER "+state);previous=state;FDClick_Flush() }
            if(GetConVarBool("fd_click_baseline") && GetConVarInt("fd_click_attempted")>0)
            {
                wait 1.0
                FDNext_Check(run.shared.ranks.magazine==0 && GetPlayerMoney(player)==5000,"Baseline unexpectedly bought an upgrade")
                throw "Baseline reproduced: real mouse click on the visible plus did not buy a rank"
            }
            if(GetConVarInt("fd_click_low_cash")==1 && !lowCash)
            {
                FDNext_Check(GetPlayerMoney(player)==2000,"Clicks did not spend exactly 3000 coins")
                SetMoneyForPlayer(player,199)
                FDRL_PushUI(player,"update")
                lowCash=true
            }
            wait 0.1
        }
        FDNext_Check(GetConVarInt("fd_click_finish")==1 && lowCash,"E2E input sequence did not finish")
        foreach(string stat in FDRL_STATS) FDNext_Check(run.shared.ranks[stat]==(stat=="fire_rate"?5:1),"Unexpected purchased rank: "+stat)
        FDNext_Check(FDRL_MortarOwned(run) && GetPlayerMoney(player)==199,"Squad or disabled purchase guard failed")
        table input=DecodeJSON(GetConVarString("fd_click_counts"),true)
        array clicks=expect array(input.counts)
        foreach(int i,var count in clicks) FDNext_Check(count>=(i==0?2:i==5?6:1),"Missing actual pointer coverage for plus "+i)
        print("[FD-NEXT] PASS finished upgrade-clicks; actual pointer purchases, exact ranks/payments, squad, cap and insufficient-cash guards")
    }
    catch(ex) { print("[FD-NEXT] FAIL upgrade-clicks "+ex) }
    FDClick_Flush()
    wait 0.5
    ServerCommand("quit")
}

void function FDClick_Flush() { for(int i=0;i<80;i++) print("[FD-CLICK] flush ................................ "+i) }
#endif

#if UI
void function FDClick_UI()
{
    float deadline=Time()+180.0
    while(GetConVarInt("fd_click_ready")!=1 && Time()<deadline) wait 0.1
    CloseAllDialogs()
    FDRL_OpenShopSection(1)
    wait 1.0
    FDNext_Check(GetTopNonDialogMenu()==GetMenu("FDRLShopMenu"),"E2E shop did not open")
    RegisterButtonPressedCallback(MOUSE_LEFT,void function(var unused)
    {
        if(GetTopNonDialogMenu()!=GetMenu("FDRLShopMenu")) return
        vector ornull point=NSGetCursorPosition()
        if(point==null) return
        table input=DecodeJSON(GetConVarString("fd_click_counts"),true)
        array clicks=expect array(input.counts)
        for(int i=0;i<7;i++)
        {
            var item=Hud_GetChild(GetMenu("FDRLShopMenu"),"Item"+i)
            if(!FDRL_CatalogPointInside(item,expect vector(point))) continue
            clicks[i]++
            SetConVarString("fd_click_counts",EncodeJSON({counts=clicks}))
            SetConVarInt("fd_click_attempted",1)
            print("[FD-CLICK] POINTER plus="+i+" focus="+(GetFocus()==null?"null":Hud_GetHudName(GetFocus()))+" enabled="+Hud_IsEnabled(item)+" counts="+EncodeJSON({counts=clicks}))
            thread FDClick_Capture("plus"+i+"-"+clicks[i])
            for(int n=0;n<80;n++) print("[FD-CLICK] input flush ................... "+n)
        }
    })
    RegisterButtonPressedCallback(KEY_F9,void function(var unused) { SetConVarInt("fd_click_low_cash",1) })
    RegisterButtonPressedCallback(KEY_F10,void function(var unused) { thread FDClick_Finish() })
    print("[FD-CLICK] READY for real input; F9 sets 199 coins after purchases; F10 verifies and ends")
    ClientCommand("jpeg fd_next_"+GetConVarString("fd_next_label")+"-before")
}

void function FDClick_Capture(string name)
{
    wait 0.2
    ClientCommand("jpeg fd_next_"+GetConVarString("fd_next_label")+"-"+name)
}

void function FDClick_Finish()
{
    waitthread FDClick_Capture("after")
    wait 0.3
    SetConVarInt("fd_click_finish",1)
}
#endif
