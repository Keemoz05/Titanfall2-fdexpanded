// Appended to the HUD script only in a fresh disposable native profile.
#if SERVER
void function FDAbility_Stage(entity player,int stage)
{
    SetConVarInt("fd_ability_stage",0)
    wait 0.7
    ServerToClientStringCommand(player,"fd_ability_verify "+stage)
    float deadline=Time()+15.0
    while(Time()<deadline && GetConVarInt("fd_ability_stage")!=stage) wait 0.1
    if(GetConVarInt("fd_ability_stage")!=stage) throw "Ability HUD client stage timed out: "+stage
}

void function FDNext_AbilityHUD(entity player)
{
    GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
    var run=FDRL_Run(player)
    run.pilotAugments=["movement_demon"]
    FDRL_PilotPower(player,4,false)
    waitthread FDAbility_Stage(player,1)
    vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist("tone"),origin,<0,0,0>)
    DispatchSpawn(npc)
    PilotBecomesTitan(player,npc)
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    run.shared.augments=["phase_dash","tether_trap","cluster_missile","fire_wall"]
    run.shared.abilityKeys={phase_dash=4,tether_trap=5,cluster_missile=1,fire_wall=3}
    FDRL_Apply(player)
    run.shared.powerReady.fire_wall <- Time()+8.0
    array rows=FDRL_AbilityRows(player)
    if(rows.len()!=4 || rows[0].key!=1 || rows[1].key!=2 || rows[2].key!=3 || rows[3].key!=4 || rows[0].id!="phase_dash") throw "Server did not assign acquisition-order keys 1,2,3,4"
    string original=EncodeJSON(run.shared.abilityKeys)
    waitthread FDAbility_Stage(player,2)
    if(EncodeJSON(run.shared.abilityKeys)!=original) throw "HUD changed saved bindings"
    array ids
    foreach(string id in ["phase_dash","tether_trap","cluster_missile","fire_wall","ion_flight","legion_wall","energy_siphon","heat_shield","multi_missiles"]) ids.append(id)
    run.shared.augments=ids
    run.shared.abilityKeys={}
    foreach(string id in ["encore","core_guard","core_conduit","core_aftershock"]) run.shared.augments.append(id)
    FDRL_Apply(player)
    run.builds.tone.encoreReady=true
    if(FDRL_BorrowedPowerCount(run.shared)!=9 || FDRL_Grant(player,"tripwire","tone",true) || FDRL_Grant(player,"tripwire","tone",false)) throw "A tenth paid/free borrowed power bypassed the cap"
    run.shared.powerReady.multi_missiles <- Time()+5.0
    run.shared.timers.missile_delay <- Time()
    FDRL_ExpansionPower(player,"heat_shield",false)
    waitthread FDAbility_Stage(player,3)
    FDRL_StopCarriers(player)
    entity old=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
    DispatchSpawn(old)
    TitanBecomesPilot(player,old)
    wait 1.0
    old.Destroy()
    run.pilotAugments=["cloak_phase"]
    waitthread FDAbility_Stage(player,4)
    run.pilotAugments=[]
    waitthread FDAbility_Stage(player,5)
    if(!FDRL_RunStorageAvailable()) throw "Ability HUD disabled saving"
    print("[FD-NEXT] PASS ability HUD: native icons/bounds, nine-power cap, acquisition-order keys without gaps, ready/active/cooldown/missile/Core states, scoreboard and Pilot/Titan/empty lifecycle; saving enabled")
    SetConVarInt("fd_next_done",1)
}
#endif

#if CLIENT
void function FDAbility_VerifyCommand(array<string> args)
{
    if(args.len()==1) thread FDAbility_Verify(args[0].tointeger())
}

void function FDAbility_Require(bool ok,string message) {if(!ok) throw message}

void function FDAbility_Verify(int stage)
{
    try
    {
        float closeUntil=Time()+0.5
        while(Time()<closeUntil) {RunUIScript("FDAbility_CloseMenus");wait 0.02}
        GetLocalClientPlayer().ClientCommand("jpeg fd_ability_"+GetConVarString("fd_next_label")+"-"+stage+"-bounds")
        wait 0.1
        FDAbility_Require(fdrlAbilityHUD.ready && FDRL_AbilityVisible(),"Native ability HUD not ready/visible")
        int expected=stage==2?4:stage==3?9:stage==5?0:2
        FDAbility_Require(fdrlAbilityHUD.rows.len()==expected,"Wrong live row count stage="+stage+" actual="+fdrlAbilityHUD.rows.len())
        // Measuring an already-elided Label can hide truncation. Measure at a
        // generous width, then restore all columns before testing their bounds.
        array<var> measured
        array<int> widths
        for(int i=0;i<expected;i++) foreach(var label in [fdrlAbilityHUD.keys[i],fdrlAbilityHUD.names[i],fdrlAbilityHUD.states[i]])
        {
            measured.append(label)
            widths.append(Hud_GetWidth(label))
            Hud_SetWidth(label,1000)
        }
        WaitFrame()
        string clipped=""
        foreach(int i,var label in measured)
        {
            if(Hud_GetTextWidth(label)>widths[i]) clipped=Hud_GetUTF8Text(label)
            Hud_SetWidth(label,widths[i])
        }
        WaitFrame()
        FDAbility_Require(clipped=="","Elided label: "+clipped)
        int previous=(stage==1 || stage==4)?3:0
        foreach(int i,var row in fdrlAbilityHUD.rows)
        {
            FDAbility_Require(row.key==previous+1,"Keys not consecutive")
            previous=expect int(row.key)
            FDAbility_Require(Hud_IsVisible(fdrlAbilityHUD.icons[i]) && FDRL_AbilityIcon(expect string(row.id))!="","Missing per-ability native icon")
            foreach(var label in [fdrlAbilityHUD.keys[i],fdrlAbilityHUD.names[i],fdrlAbilityHUD.states[i]])
            {
                FDAbility_Require(Hud_GetTextWidth(label)<=Hud_GetWidth(label),"Clipped text: "+Hud_GetUTF8Text(label)+" width="+Hud_GetTextWidth(label)+" limit="+Hud_GetWidth(label))
                FDAbility_Require(Hud_GetAbsX(label)>=0 && Hud_GetAbsY(label)>=0 && Hud_GetAbsX(label)+Hud_GetWidth(label)<=GetScreenSize()[0] && Hud_GetAbsY(label)+Hud_GetHeight(label)<=GetScreenSize()[1],"Row outside viewport: "+Hud_GetUTF8Text(label)+" bounds="+Hud_GetAbsX(label)+","+Hud_GetAbsY(label)+","+Hud_GetWidth(label)+","+Hud_GetHeight(label)+" screen="+GetScreenSize()[0]+"x"+GetScreenSize()[1])
            }
            FDAbility_Require(abs(Hud_GetWidth(fdrlAbilityHUD.icons[i])-Hud_GetHeight(fdrlAbilityHUD.icons[i]))<=1,"Ability icon stretched")
        }
        if(stage==1) FDAbility_Require(fdrlAbilityHUD.rows[0].id=="stim" && fdrlAbilityHUD.rows[1].id=="grapple","Pilot combo order/icons")
        if(stage==2)
        {
            FDAbility_Require(Hud_GetUTF8Text(fdrlAbilityHUD.keys[0])=="[1]" && Hud_GetUTF8Text(fdrlAbilityHUD.keys[3])=="[4]","Acquisition order has a gap")
            FDAbility_Require(Hud_GetUTF8Text(fdrlAbilityHUD.names[0])=="Phase Dash" && Hud_GetUTF8Text(fdrlAbilityHUD.states[3]).find("s")!=null,"Short names/cooldown missing")
        }
        if(stage==3)
        {
            FDAbility_Require(Hud_GetUTF8Text(fdrlAbilityHUD.keys[8])=="[9]","Ninth binding missing")
            FDAbility_Require(Hud_GetUTF8Text(fdrlAbilityHUD.states[7])=="Active","Held-shield active state missing")
            FDAbility_Require(Hud_GetUTF8Text(fdrlAbilityHUD.states[8]).find("/10")!=null,"Missile capacity missing")
            FDAbility_Require(Hud_IsVisible(fdrlAbilityHUD.footer) && Hud_GetUTF8Text(fdrlAbilityHUD.footer).find("Encore")!=null && Hud_GetUTF8Text(fdrlAbilityHUD.footer).find("Core")!=null,"Core/Encore status was lost")
            FDAbility_Require(Hud_GetTextWidth(fdrlAbilityHUD.footer)<=Hud_GetWidth(fdrlAbilityHUD.footer),"Core footer clipped")
        }
        if(stage==4) FDAbility_Require(fdrlAbilityHUD.rows[0].id=="cloak" && fdrlAbilityHUD.rows[1].id=="phase","Titan rows leaked into Pilot body")
        if(stage==5) foreach(var element in fdrlAbilityHUD.icons) FDAbility_Require(!Hud_IsVisible(element),"Removed power remains visible")
        clGlobal.showingScoreboard=true
        wait 0.1
        foreach(var element in fdrlAbilityHUD.names) FDAbility_Require(!Hud_IsVisible(element),"Ability HUD overlaps scoreboard")
        clGlobal.showingScoreboard=false
        wait 0.1
        GetLocalClientPlayer().ClientCommand("jpeg fd_ability_"+GetConVarString("fd_next_label")+"-"+stage)
        wait 0.25
        print("[FD-NEXT] PASS ability HUD client stage="+stage+" rows="+expected+" viewport="+GetScreenSize()[0]+"x"+GetScreenSize()[1])
        SetConVarInt("fd_ability_stage",stage)
    }
    catch(ex) {print("[FD-NEXT] FAIL ability HUD client "+ex)}
}
#endif
