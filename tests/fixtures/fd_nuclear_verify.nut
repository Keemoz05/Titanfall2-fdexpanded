untyped
globalize_all_functions

void function FDCommand_Check(var ok,string message)
{
    if(!ok) throw message
    print("[FD-COMMAND] PASS "+message)
}
#if UI
bool fdNuclearTestStarted=false
void function FDCommand_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDNuclear_Start() })
}
void function FDNuclear_Start()
{
    if(fdNuclearTestStarted) return
    fdNuclearTestStarted=true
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
        ClientCommand("fd_test_run")
        print("[FD-COMMAND] PASS UI test launch")
    }
    catch(ex) { print("[FD-COMMAND] FAIL UI "+ex); ClientCommand("quit") }
}
#endif
#if CLIENT
void function FDCommand_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_nuclear_test",void function(array<string> args)
    {
        entity player=GetLocalClientPlayer()
        if(!IsValid(player)) return
        if(args.len()==4 && args[0]=="aim")
        {
            player.ClientCommand("setang "+args[1]+" "+args[2]+" "+args[3])
            return
        }
        if(args.len()!=1) return
        if(["charge","charge-stable","ready","hidden","dash-full","dash-partial"].contains(args[0])) { thread FDNuclear_HUD(player,args[0]); return }
        RunUIScript("CloseAllDialogs")
        RunUIScript("CloseAllInGameMenus")
        if(args[0]=="arm") { FDRL_NuclearActivate(player); return }
        if(args[0]=="cooldown") { thread FDNuclear_CooldownHint(); return }
        if(args[0]=="dash") { thread FDRL_PilotDashInput(player); return }
        if(args[0]=="frame") { player.ClientCommand("jpeg fd_command_"+GetConVarString("fd_command_label")+"-nuclear"); return }
        if(["+zoom","-zoom","+attack","-attack","+reload","-reload"].contains(args[0])) player.ClientCommand(args[0])
    })
    print("[FD-COMMAND] PASS CLIENT compile")
}
void function FDNuclear_CooldownHint()
{
    wait 0.6
    string text=FDRL_NuclearHintText()
    print("[FD-COMMAND] HINT "+text)
    FDCommand_Check(text.len()>2 && text.find("Nuclear Supershot in cooldown (")==0 && text.slice(text.len()-2)=="s)","CLIENT cooldown hint shows the timer in brackets: "+text)
    print("[FD-COMMAND] PASS CLIENT cooldown hint")
}
void function FDNuclear_HUD(entity player,string stage)
{
    wait 0.1
    bool pilot=stage=="dash-full" || stage=="dash-partial"
    bool charging=stage=="charge" || stage=="charge-stable" || stage=="ready"
    FDCommand_Check(Hud_IsVisible(HudElement("FDRLNuclearTrack"))==charging,"CLIENT nuclear arc visibility "+stage)
    FDCommand_Check(Hud_IsVisible(HudElement("FDRLPilotDashTrack0"))==pilot && Hud_IsVisible(HudElement("FDRLPilotDashTrack1"))==pilot,"CLIENT dash arc visibility "+stage)
    if(stage=="charge" || stage=="charge-stable")
    {
        float remaining=player.GetPlayerNetTime("fdrlNuclearReadyAt")-Time()
        int filled=0
        for(int i=0;i<40;i++) if(Hud_IsVisible(HudElement("FDRLNuclearBarSegment"+i))) filled++
        print("[FD-COMMAND] HUD "+EncodeJSON({remaining=remaining,shownSegments=filled,color=Hud_GetColor(HudElement("FDRLNuclearBarSegment0")),alpha=Hud_GetAlpha(HudElement("FDRLNuclearBarSegment0"))}))
        FDCommand_Check(player.GetPlayerNetInt("fdrlNuclearState")==1 && remaining>0.0 && remaining<5.0,"CLIENT charge bar uses the synchronized four-second timer")
        var startColor=Hud_GetColor(HudElement("FDRLNuclearBarSegment0"))
        FDCommand_Check(startColor[0]>=230 && startColor[0]<=245 && !Hud_IsVisible(HudElement("FDRLNuclearBarSegment39")),"CLIENT charge arc is partly filled grey before ready")
        FDCommand_Check(Hud_GetWidth(HudElement("FDRLNuclearBarSegment0"))>1,"CLIENT filled arc segments retain their original width")
    }
    player.ClientCommand("jpeg fd_command_"+GetConVarString("fd_command_label")+"-"+stage)
}
#endif
#if SERVER
void function FDCommand_ServerInit()
{
    PrecacheWeapon("mp_titanweapon_xo16_vanguard")
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddCallback_EntitiesDidLoad(void function() { thread FDNuclear_Run() })
}
void function FDNuclear_Input(entity player,string command) { ServerToClientStringCommand(player,"fd_nuclear_test "+command) }
void function FDNuclear_Point(entity player,entity target)
{
    vector angles=VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition())
    player.SnapEyeAngles(angles)
    // Background client usercmds can restore their old view after server Snap.
    // Set the test client's own native view too; never change live user settings.
    ServerToClientStringCommand(player,"fd_nuclear_test aim "+angles.x+" "+angles.y+" "+angles.z)
    wait 0.3
}
void function FDNuclear_Aim(entity player,entity gun)
{
    FDNuclear_Input(player,"+zoom")
    float deadline=Time()+10.0
    while((player.GetZoomFrac()<0.99 || gun.GetWeaponChargeFraction()<0.999 || !gun.IsReadyToFire()) && Time()<deadline) wait 0.05
    FDCommand_Check(player.GetZoomFrac()>=0.99 && gun.GetWeaponChargeFraction()>=0.999,"native aim reaches full Railgun charge")
}
void function FDNuclear_Arm(entity player,entity gun)
{
    FDNuclear_Input(player,"arm")
    float deadline=Time()+2.0
    while(!("fdrlNuclearCharge" in gun.s) && Time()<deadline) wait 0.05
    FDCommand_Check("fdrlNuclearCharge" in gun.s && player.GetPlayerNetInt("fdrlNuclearState")==1,"client B path starts server-validated charge")
}
entity function FDNuclear_Target(entity player,vector pos,table hit)
{
    entity npc=CreateNPCTitan("titan_atlas",TEAM_IMC,pos,<0,180,0>)
    SetSpawnOption_AISettings(npc,"npc_titan_atlas_tracker")
    DispatchSpawn(npc)
    npc.EnableNPCFlag(NPC_IGNORE_ALL)
    TakeAllWeapons(npc)
    npc.SetMaxHealth(100000)
    npc.SetHealth(100000)
    npc.GetTitanSoul().SetShieldHealth(0)
    thread FDNuclear_Hold(npc,pos)
    AddEntityCallback_OnPostDamaged(npc,void function(entity victim,var info) : (hit)
    {
        print("[FD-COMMAND] HIT source="+DamageInfo_GetDamageSourceIdentifier(info)+" damage="+DamageInfo_GetDamage(info)+" type="+DamageInfo_GetDamageType(info))
        if(DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId["fd_nuclear_railgun"])
        { hit.hits++; hit.damage=DamageInfo_GetDamage(info); hit.skip <- (DamageInfo_GetCustomDamageType(info)&DF_SKIPS_DOOMED_STATE)!=0 }
        if(DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId.mp_titanweapon_sniper)
        { hit.normal++; hit.normalDamage <- DamageInfo_GetDamage(info); hit.normalSkip <- (DamageInfo_GetCustomDamageType(info)&DF_SKIPS_DOOMED_STATE)!=0 }
    })
    return npc
}
int function FDNuclear_Flashes()
{
    int count=0
    foreach(entity fx in GetEntArrayByClass_Expensive("info_particle_system"))
        if(fx.GetTargetName()=="fdrl_nuclear_flash") count++
    return count
}
void function FDNuclear_Hold(entity target,vector origin)
{
    target.EndSignal("OnDestroy")
    target.EndSignal("OnDeath")
    while(true)
    {
        target.SetVelocity(<0,0,0>)
        target.SetOrigin(origin)
        WaitFrame()
    }
}
table function FDNuclear_Lane()
{
    foreach(entity point in GetEntArrayByClass_Expensive("info_spawnpoint_titan"))
    {
        vector ornull start=NavMesh_ClampPointForHullWithExtents(point.GetOrigin(),HULL_TITAN,<320,320,512>)
        if(start==null) continue
        vector origin=expect vector(start)
        for(int heading=0;heading<360;heading+=15)
        {
            vector direction=AnglesToForward(<0,float(heading),0>)
            vector ornull finish=NavMesh_ClampPointForHullWithExtents(origin+direction*1000.0,HULL_TITAN,<128,128,256>)
            if(finish==null || fabs(expect vector(finish).z-origin.z)>20.0) continue
            vector target=expect vector(finish)
            vector ornull side=NavMesh_ClampPointForHullWithExtents(target+AnglesToRight(<0,float(heading),0>)*250.0,HULL_TITAN,<64,64,128>)
            if(side==null || fabs(expect vector(side).z-target.z)>20.0) continue
            bool clear=true
            foreach(vector offset in [<0,0,32>,<0,0,180>,<0,0,350>])
            {
                TraceResults ray=TraceLine(origin+offset,target+offset,[],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
                TraceResults splash=TraceLine(target+offset,expect vector(side)+offset,[],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
                if(ray.startSolid || ray.fraction<0.999 || splash.startSolid || splash.fraction<0.999) { clear=false; break }
            }
            if(clear) return {origin=origin,target=target,side=expect vector(side)}
        }
    }
    throw "No flat clear nuclear test lane"
    unreachable
}
void function FDNuclear_Run()
{
    array<entity> created
    try
    {
        float deadline=Time()+100.0
        while((GetGameState()!=eGameState.Playing || !GetPlayerArrayOfTeam(TEAM_MILITIA).len()) && Time()<deadline) wait 0.1
        entity player=GetPlayerArrayOfTeam(TEAM_MILITIA)[0]
        SetConVarBool("sv_cheats",true)
        while((!IsAlive(player) || FDRL_Run(player)==null || FDRL_Run(player).prepared!=4) && Time()<deadline) wait 0.1
        var run=FDRL_Run(player)
        run.claimed=run.prepared; run.reward.active=false
        FDRL_PushUI(player,"chosen")
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        string type=FDRL_Type(player)
        AddMoneyToPlayer(player,349-GetPlayerMoney(player))
        FDRL_Command(player,["buy",string(run.prepared),type,"shield_gate"])
        FDCommand_Check(GetPlayerMoney(player)==349 && !run.shared.augments.contains("shield_gate"),"349 coins cannot buy an augment")
        AddMoneyToPlayer(player,1)
        FDRL_Command(player,["buy",string(run.prepared),type,"shield_gate"])
        FDCommand_Check(GetPlayerMoney(player)==0 && run.shared.augments.contains("shield_gate"),"350 coins buys an augment")
        FDCommand_Check(run.retry.paid[run.retry.paid.len()-1].cost==350,"augment ledger records actual 350-coin payment")
        fdrlInfantry.intermission=false // A paid combat order can now start a flight immediately.
        AddMoneyToPlayer(player,499)
        FDRL_Command(player,["militia_squad",string(run.prepared)])
        FDCommand_Check(!FDRL_InfantryPurchased() && GetPlayerMoney(player)==499,"499 coins cannot buy infantry")
        AddMoneyToPlayer(player,1)
        FDRL_Command(player,["militia_squad",string(run.prepared)])
        FDCommand_Check(FDRL_InfantryPurchased() && FDRL_INFANTRY_SIZE==20 && GetPlayerMoney(player)==0,"500 coins buys the unchanged 20-soldier squad")
        FDRL_Command(player,["militia_squad",string(run.prepared)])
        FDCommand_Check(GetPlayerMoney(player)==0,"duplicate infantry purchase costs nothing")
        FDRL_InfantryClear(false)
        table legacy=FDRL_InfantryNewState("nuclear_legacy",4)
        legacy.price=1500
        FDCommand_Check(FDRL_InfantryStateValid(legacy),"older 1500-coin infantry saves remain valid")
        table current=FDRL_InfantryNewState("nuclear_current",4)
        FDCommand_Check(FDRL_InfantryStateValid(current) && current.price==500,"new infantry saves record 500 coins")
        foreach(int paid in [500,1500])
        {
            table refund=FDRL_InfantryAttach(FDRL_InfantryNewState(FDRL_PlayerIdentity(player),4))
            refund.state.price=paid; refund.buyerRun=run
            FDRL_InfantryRefund(refund)
            FDCommand_Check(GetPlayerMoney(player)==paid,"failed delivery refunds recorded price "+paid)
            AddMoneyToPlayer(player,-GetPlayerMoney(player))
        }

        entity old=player.GetPetTitan()
        if(IsValid(old)) old.Destroy()
        vector spawn=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist("northstar"),spawn,<0,0,0>)
        DispatchSpawn(npc)
        wait 0.3
        PilotBecomesTitan(player,npc)
        wait 3.0
        while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
        table lane=FDNuclear_Lane()
        player.SetOrigin(expect vector(lane.origin)+<0,0,24>)
        player.SetInvulnerable()
        FDRL_Apply(player)
        entity gun=player.GetMainWeapons()[0]
        FDCommand_Check(gun.GetWeaponClassName()=="mp_titanweapon_sniper","native Northstar Railgun equipped")
        table batterySquad={groundBattery=null,batteryUntil=0.0,bodies={}}
        foreach(float fraction in [0.4,0.6,0.9,1.0])
        {
            player.SetHealth(int(player.GetMaxHealth()*fraction))
            player.GetTitanSoul().SetShieldHealth(0)
            int health=player.GetHealth()
            float core=player.GetTitanSoul().GetNextCoreChargeAvailable()
            entity battery=FDRL_InfantryCreateBattery(batterySquad,player.GetOrigin()+<0,0,8>)
            WaitFrame()
            FDRL_InfantryPickupBattery(batterySquad)
            int amount=int(GetSegmentHealthForTitan(player)*GetCurrentPlaylistVarFloat("battery_health_frac",0.5))
            FDCommand_Check(!IsValid(battery) && player.GetHealth()==minint(player.GetMaxHealth(),health+amount) &&
                player.GetTitanSoul().GetShieldHealth()==player.GetTitanSoul().GetShieldHealthMax() &&
                fabs(player.GetTitanSoul().GetNextCoreChargeAvailable()-core)<0.001,"player Titan collects battery at health fraction "+fraction)
        }
        gun.SetWeaponPrimaryClipCount(4)
        FDRL_NuclearCommand(player,[])
        FDCommand_Check(!("fdrlNuclearCharge" in gun.s),"unscoped or unevolved Railgun cannot arm")
        waitthread FDNuclear_Aim(player,gun)
        FDNuclear_Input(player,"arm"); wait 0.3
        FDCommand_Check(!("fdrlNuclearCharge" in gun.s),"full normal Railgun without Evolution cannot arm")
        run.shared.evolutions.append("railgun_nuke")
        FDRL_Apply(player)
        waitthread FDNuclear_Arm(player,gun)
        float start=Time()
        WeaponPrimaryAttackParams shot
        shot.pos=player.EyePosition(); shot.dir=<0,0,1>
        FDCommand_Check(OnWeaponNpcPrimaryAttack_titanweapon_sniper(gun,shot)==0 && gun.GetWeaponPrimaryClipCount()==4,"early nuclear discharge rejected without spending ammo")
        FDNuclear_Input(player,"+attack"); wait 0.15; FDNuclear_Input(player,"-attack")
        wait 0.25
        FDCommand_Check("fdrlNuclearCharge" in gun.s && gun.GetWeaponPrimaryClipCount()==4,"native early fire input retains the charge and ammunition")
        wait 2.0
        FDNuclear_Input(player,"charge")
        wait 1.5
        if(GetConVarBool("fd_command_hud_probe"))
        {
            print("[FD-COMMAND] PASS SERVER finished")
            ServerCommand("quit")
            return
        }
        FDNuclear_Input(player,"-zoom"); wait 0.4
        FDCommand_Check(!("fdrlNuclearCharge" in gun.s) && player.GetPlayerNetInt("fdrlNuclearState")==0 && gun.GetWeaponPrimaryClipCount()==4,"unscoping cancels without spending ammo")
        FDNuclear_Input(player,"hidden")
        waitthread FDNuclear_Aim(player,gun)
        waitthread FDNuclear_Arm(player,gun)
        FDNuclear_Input(player,"+reload"); wait 0.15; FDNuclear_Input(player,"-reload")
        wait 0.3
        FDCommand_Check(!("fdrlNuclearCharge" in gun.s) && player.GetPlayerNetInt("fdrlNuclearState")==0,"native reload cancels nuclear charging")
        deadline=Time()+8.0
        while(gun.IsReloading() && Time()<deadline) wait 0.1
        gun.SetWeaponPrimaryClipCount(4)
        waitthread FDNuclear_Aim(player,gun)
        waitthread FDNuclear_Arm(player,gun)
        start=Time()
        float readyAt=expect float(gun.s.fdrlNuclearCharge.readyAt)
        wait 2.5
        FDNuclear_Input(player,"charge-stable")
        wait 0.7
        FDCommand_Check(FDRL_NuclearAttackState(gun)==-1 && Time()<readyAt,"nuclear round is unavailable before four seconds")
        deadline=Time()+2.0
        while(player.GetPlayerNetInt("fdrlNuclearState")!=2 && Time()<deadline) wait 0.02
        FDCommand_Check(Time()>=readyAt && Time()-start<4.5 && FDRL_NuclearAttackState(gun)==1,"nuclear round becomes ready after four seconds")
        table direct={hits=0,damage=0.0,normal=0}, splash={hits=0,damage=0.0,normal=0}
        entity target=FDNuclear_Target(player,expect vector(lane.target)+<0,0,24>,direct)
        created.append(target)
        target.GetTitanSoul().SetShieldHealth(target.GetTitanSoul().GetShieldHealthMax())
        entity neighbor=FDNuclear_Target(player,expect vector(lane.side)+<0,0,24>,splash)
        created.append(neighbor)
        table lethalHit={hits=0,damage=0.0,normal=0}, doomedHit={hits=0,damage=0.0,normal=0}
        entity lethal=FDNuclear_Target(player,expect vector(lane.side)+<0,0,96>,lethalHit)
        created.append(lethal)
        lethal.SetHealth(3000)
        entity doomed=FDNuclear_Target(player,expect vector(lane.side)+<32,0,96>,doomedHit)
        created.append(doomed)
        doomed.SetDoomed(); doomed.SetHealth(1000)
        wait 0.5
        waitthread FDNuclear_Point(player,target)
        print("[FD-COMMAND] AIM eyes="+player.EyePosition()+" angles="+player.EyeAngles()+" target="+target.GetWorldSpaceCenter()+" invulnerable="+target.IsInvulnerable())
        int reserve=gun.GetWeaponPrimaryAmmoCount()
        FDNuclear_Input(player,"ready")
        wait 0.2
        FDNuclear_Input(player,"+attack"); wait 0.2; FDNuclear_Input(player,"-attack")
        FDCommand_Check(FDNuclear_Flashes()>0,"actual nuclear shot creates its brief fire flash")
        wait 0.8
        FDCommand_Check(gun.GetWeaponPrimaryClipCount()==0 && gun.GetWeaponPrimaryAmmoCount()==reserve,"native nuclear shot empties only the remaining magazine")
        FDCommand_Check(!IsAlive(target) && direct.normal==1 && direct.normalSkip,"shielded 100,000-health direct target dies in one shot without doom")
        FDCommand_Check(direct.hits<=1 && splash.hits==1 && splash.damage>0.0,"actual collision creates exactly one nuclear blast")
        FDCommand_Check(fabs(FDRL_Number(splash.damage)-FDRL_NUCLEAR_HEAVY_DAMAGE)<2.0,"nearby armored enemy receives configured nuclear splash")
        FDCommand_Check(direct.normalSkip && splash.skip,"nuclear direct and blast damage carry the native doom-bypass flag")
        FDCommand_Check(!IsAlive(lethal) && !IsAlive(doomed),"nuclear blast kills a low-health Titan without entering doom and kills an already-doomed Titan")
        FDCommand_Check(!("fdrlNuclearCharge" in gun.s) && player.GetPlayerNetInt("fdrlNuclearState")==0,"firing clears nuclear readiness")
        float cooldownLeft=player.GetPlayerNetTime("fdrlNuclearCooldownEnd")-Time()
        FDCommand_Check(cooldownLeft>FDRL_NUCLEAR_COOLDOWN-3.0 && cooldownLeft<=FDRL_NUCLEAR_COOLDOWN,"Supershot starts the 30-second cooldown: "+cooldownLeft)
        wait 0.5
        FDCommand_Check(FDNuclear_Flashes()==0,"actual discharge and impact fire emitters expire")
        FDNuclear_Input(player,"frame")
        FDNuclear_Input(player,"-zoom")
        FDNuclear_Input(player,"+reload"); wait 0.15; FDNuclear_Input(player,"-reload")
        deadline=Time()+8.0
        while((gun.IsReloading() || gun.GetWeaponPrimaryClipCount()==0) && Time()<deadline) wait 0.1
        FDCommand_Check(gun.GetWeaponPrimaryClipCount()>0,"native reload restores the empty magazine")
        direct={hits=0,damage=0.0,normal=0}
        target=FDNuclear_Target(player,expect vector(lane.target)+<0,0,24>,direct)
        created.append(target)
        int normalBefore=expect int(direct.normal)
        wait 0.5
        waitthread FDNuclear_Aim(player,gun)
        waitthread FDNuclear_Point(player,target)
        FDNuclear_Input(player,"+attack"); wait 0.2; FDNuclear_Input(player,"-attack")
        wait 0.8
        FDCommand_Check(direct.normal>normalBefore && direct.hits==0 && splash.hits==1,"normal Railgun fire works after reload without another nuclear blast; hits="+direct.normal+" before="+normalBefore+" clip="+gun.GetWeaponPrimaryClipCount())
        FDCommand_Check(!direct.normalSkip,"ordinary Railgun shots retain normal doomed-state rules")
        FDCommand_Check(NPC_GetNuclearPayload(target)==0,"ordinary hits do not install the retired nuclear-ejection payload")
        waitthread FDNuclear_Aim(player,gun)
        FDCommand_Check(player.GetPlayerNetTime("fdrlNuclearCooldownEnd")>Time(),"cooldown still running for the block check")
        FDNuclear_Input(player,"cooldown")
        FDNuclear_Input(player,"arm"); wait 0.3
        FDRL_NuclearCommand(player,[])
        FDCommand_Check(!("fdrlNuclearCharge" in gun.s) && player.GetPlayerNetInt("fdrlNuclearState")==0,"B and the server command cannot charge during the cooldown")
        wait 0.6
        // Test only: skip the rest of the wait so the switch-cancel check can arm.
        player.SetPlayerNetTime("fdrlNuclearCooldownEnd",0.0)
        wait 0.2
        waitthread FDNuclear_Arm(player,gun)
        player.GiveWeapon("mp_titanweapon_xo16_vanguard",[])
        player.SetActiveWeaponByName("mp_titanweapon_xo16_vanguard")
        player.DeployWeapon()
        wait 0.3
        FDCommand_Check(!("fdrlNuclearCharge" in gun.s) && player.GetPlayerNetInt("fdrlNuclearState")==0,"switching weapons cancels nuclear charging")
        entity pet=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
        DispatchSpawn(pet); TitanBecomesPilot(player,pet)
        wait 1.0
        FDNuclear_Input(player,"-zoom")
        run.pilotAugments.append("pilot_dash")
        FDRL_Apply(player); FDRL_PushUI(player,"chosen")
        player.Server_SetDodgePower(100.0)
        wait 0.5
        FDNuclear_Input(player,"dash-full")
        wait 0.3
        player.SetOrigin(expect vector(lane.origin)+<0,0,500>)
        player.SetVelocity(<0,0,0>)
        FDNuclear_Input(player,"dash")
        wait 0.6
        FDCommand_Check(player.GetDodgePower()<75.0,"native Pilot dash consumes one charge")
        FDNuclear_Input(player,"dash-partial")
        wait 0.3
        FDNuclear_Input(player,"dash")
        wait 0.6
        FDNuclear_Input(player,"dash")
        wait 0.4
        FDCommand_Check(player.GetDodgePower()<25.0 && player.s.fdrlTestDashSounds==2 && DoesAliasExist("Jumpjet_Jet_Start_1P"),"two native dashes use the Pilot jump-jet sound; empty dash stays silent")
        print("[FD-COMMAND] PASS SERVER finished")
    }
    catch(ex) { print("[FD-COMMAND] FAIL SERVER "+ex) }
    foreach(entity ent in created) if(IsValid(ent)) ent.Destroy()
    wait 0.5
    ServerCommand("quit")
}
#endif
