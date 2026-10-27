untyped
globalize_all_functions

#if CLIENT
void function FDAfterburner_ClientInit()
{
    if(GetConVarString("fd_next_mode")!="afterburner") return
    AddServerToClientStringCommandCallback("fd_afterburner_input",void function(array<string> args)
    {
        if(args.len()<1) return
        RunUIScript("FDAbility_CloseMenus")
        string command=args[0]
        for(int i=1;i<args.len();i++) command+=" "+args[i]
        GetLocalClientPlayer().ClientCommand(command)
    })
}
#endif

#if SERVER
void function FDAfterburner_Input(entity player,string command)
{
    ServerToClientStringCommand(player,"fd_afterburner_input "+command)
}

void function FDAfterburner_Verify(entity player)
{
    FDNext_Check(!FDRL_DEVELOPMENT_ENABLED && FDRL_RunStorageAvailable(),"Live helpers/saving changed")
    FDRL_TestModel()
    table fresh=FDRL_NewRun()
    fresh.equipped="northstar"
    FDNext_Check(FDRL_BuyBlocked(fresh,"afterburner")=="" && FDRL_OfferEligible(fresh,"northstar","afterburner"),"Native VTOL prerequisite failed")
    fresh.equipped="ion"
    FDNext_Check(FDRL_BuyBlocked(fresh,"afterburner")!="" && !FDRL_OfferEligible(fresh,"ion","afterburner"),"Flight prerequisite missing")
    fresh.shared.augments=["ion_flight","afterburner"]
    FDRL_SyncBuilds(fresh)
    FDNext_Check(fresh.builds.northstar.augments.contains("afterburner") && fresh.builds.ion.augments.contains("afterburner") &&
        fresh.shared.abilityKeys.len()==1 && !FDRL_IsBorrowedPower("afterburner"),"Afterburner compatibility/key budget failed")
    GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
    var run=FDRL_Run(player)

    // Actual native VTOL input with and without the augment.
    foreach(bool augmented in [false,true])
    {
        run.shared.augments=[]
        if(augmented) run.shared.augments.append("afterburner")
        waitthread FDRevision_Titan(player,"northstar")
        player.SetInvulnerable()
        FDAfterburner_Arena(player)
        entity hover=player.GetOffhandWeapon(OFFHAND_ANTIRODEO)
        FDNext_Check(hover.GetWeaponClassName()=="mp_titanability_hover","Native hover offhand missing")
        float gravity=expect float(player.GetPlayerSettingsField("gravityScale"))
        FDAfterburner_Input(player,"+offhand2")
        wait 0.2
        FDAfterburner_Input(player,"-offhand2")
        FDNext_Check(fabs(string(player.kv.gravity).tofloat())<0.01 && player.GetVelocity().z>0.0,"Native VTOL input failed")
        FDNext_Check(fabs(string(player.kv.airAcceleration).tofloat()-(augmented?1080.0:540.0))<0.1,"Native flight steering acceleration failed")
        waitthread FDAfterburner_Dash(player,augmented)
        wait 3.2
        FDNext_Check(fabs(string(player.kv.gravity).tofloat()-gravity)<0.01 &&
            fabs(string(player.kv.airAcceleration).tofloat()-(expect float(player.GetPlayerSettingsField("airAcceleration"))))<0.01,"Native hover movement not restored")
        print("[FD-NEXT] PASS native VTOL "+(augmented?"Afterburner dash burst/steering":"baseline dash lock")+" and movement cleanup")
    }

    // Borrowed Flight retains its duration, cruise limit, normal cooldown and cancel.
    run.shared.augments=["ion_flight"]
    waitthread FDRevision_Titan(player,"ion")
    player.SetInvulnerable()
    foreach(bool augmented in [false,true])
    {
        if(augmented) run.shared.augments.append("afterburner")
        waitthread FDRevision_Titan(player,"ion")
        player.SetInvulnerable()
        FDAfterburner_Arena(player)
        FDAfterburner_Input(player,"fd_ability 1")
        wait 0.25
        FDNext_Check(FDPowers_BuffState(player).flight>Time()+5.0,"Borrowed Flight input/duration failed")
        FDNext_Check(fabs(string(player.kv.airSpeed).tofloat()-250.0)<0.01 &&
            fabs(string(player.kv.airAcceleration).tofloat()-(augmented?1080.0:540.0))<0.1,"Borrowed cruise/steering changed incorrectly")
        waitthread FDAfterburner_Dash(player,augmented)
        if(augmented)
            for(int repeat=0;repeat<2;repeat++) waitthread FDAfterburner_Dash(player,true)
        FDAfterburner_Input(player,"+moveleft")
        wait 0.4
        FDAfterburner_Input(player,"-moveleft")
        vector velocity=player.GetVelocity()
        FDNext_Check(Length(<velocity.x,velocity.y,0>)>50.0 && Length(<velocity.x,velocity.y,0>)<=251.0,"Flight steering/cruise cap failed")
        FDAfterburner_Input(player,"fd_ability 1")
        wait 0.2
        FDNext_Check(FDPowers_BuffState(player).flight==0.0 && run.shared.timers.flight>Time()+17.0 &&
            fabs(string(player.kv.gravity).tofloat()-(expect float(player.GetPlayerSettingsField("gravityScale"))))<0.01,"Borrowed cancel/cooldown/gravity failed")
        if(!augmented) wait max(0.1,expect float(run.shared.timers.flight)-Time()+0.2)
        print("[FD-NEXT] PASS Borrowed Flight "+(augmented?"Afterburner dash/steering":"baseline dash lock")+", duration, cruise, cancel and cooldown")
    }
    // The controller must release only its own lock when interrupted.
    wait max(0.1,expect float(run.shared.timers.flight)-Time()+0.2)
    FDAfterburner_Arena(player)
    FDAfterburner_Input(player,"fd_ability 1")
    wait 0.25
    player.Signal("OnSyncedMelee")
    wait 0.1
    FDNext_Check(FDPowers_BuffState(player).flight==0.0 &&
        fabs(string(player.kv.gravity).tofloat()-(expect float(player.GetPlayerSettingsField("gravityScale"))))<0.01 &&
        fabs(string(player.kv.airAcceleration).tofloat()-(expect float(player.GetPlayerSettingsField("airAcceleration"))))<0.01,"Interrupted flight movement stayed active")
    float landing=Time()+4.0
    while(Time()<landing && !player.IsOnGround()) WaitFrame()
    FDNext_Check(player.IsOnGround(),"Interrupted flight did not land normally")
    FDAfterburner_Arena(player)
    wait 0.3
    waitthread FDAfterburner_Dash(player,true)
    table checkpoint=FDRL_CaptureCheckpoint()
    FDNext_Check(FDRL_CheckpointValid(checkpoint) && FDRL_StoreSave("run",expect string(checkpoint.identity),checkpoint),"Afterburner checkpoint write failed")
    table loaded=FDRL_StoreLoad("run",true)
    FDNext_Check(loaded.ok && FDRL_JSONEqual(loaded.payload,checkpoint),"Afterburner checkpoint disk round trip failed")
    print("[FD-NEXT] PASS 45-ID model, native/Borrowed Flight prerequisites, shared passive keys, interruption cleanup and saved ownership disk round trip")
    SetConVarInt("fd_next_done",1)
}

void function FDAfterburner_Arena(entity player)
{
    foreach(entity spawn in GetEntArrayByClass_Expensive("info_spawnpoint_titan"))
    {
        foreach(float yaw in [0.0,45.0,90.0,135.0,180.0,225.0,270.0,315.0])
        {
            vector candidate=spawn.GetOrigin()
            TraceResults ground=TraceLine(candidate+<0,0,256>,candidate-<0,0,512>,player,TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
            if(ground.fraction==1.0) continue
            vector origin=ground.endPos+<0,0,8>
            vector end=origin+AnglesToForward(<0,yaw,0>)*1300.0
            TraceResults room=TraceHull(origin+<0,0,32>,end+<0,0,32>,< -80,-80,0>,<80,80,700>,player,TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
            if(room.fraction<0.99) continue
            player.SetOrigin(origin)
            player.SetVelocity(<0,0,0>)
            player.SnapEyeAngles(<0,yaw,0>)
            print("[FD-NEXT] Afterburner clear flight corridor origin="+origin+" yaw="+yaw)
            return
        }
    }
    throw "No clear native flight corridor for Afterburner speed checks"
}

void function FDAfterburner_Dash(entity player,bool allowed)
{
    player.Server_SetDodgePower(100.0)
    float before=player.GetDodgePower()
    float previousEvent="fdrlFlightDashUntil" in player.s ? expect float(player.s.fdrlFlightDashUntil) : 0.0
    FDAfterburner_Input(player,"+forward")
    wait 0.1
    print("[FD-NEXT] Afterburner pre-dash velocity="+player.GetVelocity()+" origin="+player.GetOrigin()+" angles="+player.CameraAngles())
    FDAfterburner_Input(player,"+ability 3 -3")
    float deadline=Time()+0.3
    float fastest=0.0
    while(Time()<deadline)
    {
        vector velocity=player.GetVelocity()
        fastest=max(fastest,Length(<velocity.x,velocity.y,0>))
        WaitFrame()
    }
    FDAfterburner_Input(player,"-ability 3 -3")
    FDAfterburner_Input(player,"-forward")
    print("[FD-NEXT] Afterburner dash allowed="+allowed+" charge="+before+" -> "+player.GetDodgePower()+" peak="+fastest)
    FDNext_Check(allowed?(player.GetDodgePower()<before-10.0 && fastest>300.0):(player.GetDodgePower()>before-1.0),"Native dash input charge/burst mismatch")
    if(allowed) FDNext_Check("fdrlFlightDashUntil" in player.s && player.s.fdrlFlightDashUntil>previousEvent,"Native dash event did not mark a fresh burst")
    wait 0.15
}
#endif
