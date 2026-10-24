untyped
globalize_all_functions

#if CLIENT
void function FDIonCore_ClientInit()
{
    if(GetConVarString("fd_next_mode")!="ion-core") return
    AddServerToClientStringCommandCallback("fd_ion_input",void function(array<string> args)
    {
        if(args.len()!=1) return
        RunUIScript("CloseAllInGameMenus")
        entity player=GetLocalClientPlayer()
        if(args[0]=="core") { player.ClientCommand("+ability 1"); thread FDIonCore_Release(player,1) }
        else if(args[0]=="dash") { player.ClientCommand("+forward -3"); player.ClientCommand("+ability 3 -3"); thread FDIonCore_Release(player,3) }
        else if(args[0]=="stop") { player.ClientCommand("-forward -3"); player.ClientCommand("-ability 3 -3") }
        else player.ClientCommand("fd_ability "+args[0])
    })
}
void function FDIonCore_Release(entity player,int button)
{
    wait 0.1
    if(IsValid(player)) player.ClientCommand(button==1?"-ability 1":"-ability 3 -3")
}
#endif

#if SERVER
void function FDIonCore_Verify(entity player)
{
    try
    {
        FDNext_Check(!FDRL_DEVELOPMENT_ENABLED && !FDRL_TestFinalWaveStart(),"Ion Core test must keep normal live starts/helpers")
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        TitanLoadoutDef kit=GetBaseTitanByClassNoPersist("ion")
        vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,origin,<0,0,0>)
        DispatchSpawn(npc)
        PilotBecomesTitan(player,npc)
        wait 3.0
        while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
        FDNext_Check(player.IsTitan() && FDRL_TitanType(player)=="ion","Ion transfer failed")
        var run=FDRL_Run(player)
        run.shared.augments=["ion_flight","energy_siphon","extended_operation"]
        run.shared.abilityKeys={ion_flight=1,energy_siphon=2}
        FDRL_Apply(player)
        FDNext_Check(!FDRL_HasAugment(player,"afterburner"),"Core air dash must work without Afterburner")
        entity soul=player.GetTitanSoul()
        entity core=player.GetOffhandWeapon(OFFHAND_EQUIPMENT)
        FDNext_Check(core.GetWeaponClassName()=="mp_titancore_laser_cannon","Laser Core missing")
        entity primary=player.GetMainWeapons()[0]
        int ammo=primary.GetWeaponPrimaryClipCount()
        float gravity=expect float(player.GetPlayerSettingsField("gravityScale"))

        waitthread FDIonCore_Start(player,core)
        FDNext_Check(FDRL_IonLaserCoreActive(player) && !expect bool(core.s.fdrlLaserOwnsDodgeLock),"Ion Laser Core still owns a dash lock")
        float expires=soul.GetCoreChargeExpireTime()
        waitthread FDIonCore_Dash(player)
        FDNext_Check("fdIonDashPassed" in player.s && player.s.fdIonDashPassed,"Ground dash failed")
        ServerToClientStringCommand(player,"fd_ion_input 2")
        wait 0.15
        FDNext_Check(!("energy_siphon" in run.shared.powerReady),"Unrelated borrowed attack bypassed the Core lock")
        ServerToClientStringCommand(player,"fd_ion_input 1")
        wait 0.25
        FDNext_Check(FDPowers_BuffState(player).flight>Time(),"Numbered Borrowed Flight did not start during Laser Core")
        FDNext_Check(player.GetVelocity().z>0.0,"Flight did not lift Ion")
        player.Server_SetDodgePower(100.0)
        waitthread FDIonCore_Dash(player)
        FDNext_Check(player.s.fdIonDashPassed,"Air dash failed")
        FDNext_Check(FDRL_IonLaserCoreActive(player) && fabs(soul.GetCoreChargeExpireTime()-expires)<0.05,"Dash/Flight canceled or extended Laser Core")
        FDNext_Check(primary.GetWeaponPrimaryClipCount()==ammo,"Movement changed primary ammunition")
        ServerToClientStringCommand(player,"fd_ion_input 1")
        wait 0.2
        FDNext_Check(FDPowers_BuffState(player).flight==0.0 && "flight" in run.shared.timers && run.shared.timers.flight>Time()+17.0,"Flight cancel lost normal cooldown")
        FDNext_Check(fabs(string(player.kv.gravity).tofloat()-gravity)<0.01,"Flight cancel did not restore gravity")
        print("[FD-NEXT] PASS native Laser Core ground/air dash, numbered Flight start/cancel, normal cooldown, blocked borrowed attack and unchanged Core expiry/ammo")
        while(FDRL_CoreControlsWeapons(player)) wait 0.1
        FDNext_Check(!FDRL_IonLaserCoreActive(player),"Laser Core exception survived its end")
        player.Server_SetDodgePower(100.0)
        waitthread FDIonCore_Dash(player)
        FDNext_Check(player.s.fdIonDashPassed,"Dash stayed locked after Core end")

        // Use the real cooldown before testing flight-before-Core order.
        wait max(0.1,expect float(run.shared.timers.flight)-Time()+0.2)
        ServerToClientStringCommand(player,"fd_ion_input 1")
        wait 0.25
        FDNext_Check(FDPowers_BuffState(player).flight>Time(),"Ready Flight did not restart")
        if("fdrlLaserOwnsDodgeLock" in core.s) delete core.s.fdrlLaserOwnsDodgeLock
        waitthread FDIonCore_Start(player,core)
        FDNext_Check(FDPowers_BuffState(player).flight>Time() && FDRL_IonLaserCoreActive(player),"Starting Laser Core canceled existing Flight")
        ServerToClientStringCommand(player,"fd_ion_input 1")
        wait 0.2
        FDNext_Check(FDPowers_BuffState(player).flight==0.0 && FDRL_IonLaserCoreActive(player),"Flight cancel stopped Laser Core")
        while(FDRL_CoreControlsWeapons(player)) wait 0.1
        FDNext_Check(FDRL_RunStorageAvailable(),"Saving disabled")
        print("[FD-NEXT] PASS Flight-before-Core order, normal Core end, post-Core dash, movement cleanup and enabled saving")
        SetConVarInt("fd_next_done",1)
    }
    catch(ex) { print("[FD-NEXT] FAIL Ion Core "+ex) }
}

void function FDIonCore_Start(entity player,entity core)
{
    SoulTitanCore_SetNextAvailableTime(player.GetTitanSoul(),1.0)
    ServerToClientStringCommand(player,"fd_ion_input core")
    float deadline=Time()+5.0
    while(Time()<deadline && !("fdrlLaserOwnsDodgeLock" in core.s)) wait 0.01
    FDNext_Check("fdrlLaserOwnsDodgeLock" in core.s && IsTitanCoreFiring(player),"Native Laser Core input did not reach sustained firing")
}

void function FDIonCore_Dash(entity player)
{
    player.s.fdIonDashPassed <- false
    float before=player.GetDodgePower()
    ServerToClientStringCommand(player,"fd_ion_input dash")
    float deadline=Time()+0.35
    float fastest=0.0
    while(Time()<deadline)
    {
        vector velocity=player.GetVelocity()
        fastest=max(fastest,Length(<velocity.x,velocity.y,0>))
        if(player.GetDodgePower()<before-10.0) player.s.fdIonDashPassed=true
        WaitFrame()
    }
    ServerToClientStringCommand(player,"fd_ion_input stop")
    print("[FD-NEXT] Ion dash charge="+before+" -> "+player.GetDodgePower()+" horizontal peak="+fastest)
    FDNext_Check(player.s.fdIonDashPassed && fastest>250.0,"Native dash input did not spend charge or preserve burst speed")
}
#endif
