untyped
globalize_all_functions

void function FDNext_Check(var ok,string message) { if(!ok) throw message }
#if CLIENT
void function FDNext_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_next_money",void function(array<string> args)
    {
        if(args.len()!=1) return
        int expected=args[0].tointeger()
        FDNext_Check(GetPlayerMoney(GetLocalClientPlayer())==expected,"Client money replication differs at "+expected)
        RunUIScript("FDNext_MoneyUI",expected)
        GetLocalClientPlayer().ClientCommand("fd_next_money_ack "+expected)
        print("[FD-NEXT] PASS client money="+expected)
    })
    AddServerToClientStringCommandCallback("fd_next_ready",void function(array<string> args)
    {
        if(args.len()!=1) return
        if(args[0]=="capture") { RunUIScript("FDNext_ReadyCapture"); return }
        GetLocalClientPlayer().ClientCommand("FD_ToggleReady "+args[0])
    })
    AddServerToClientStringCommandCallback("fd_next_bank",void function(array<string> args)
    {
        if(args.len()==1 && ["TeamReserveWithdraw","TeamReserveDeposit"].contains(args[0])) GetLocalClientPlayer().ClientCommand(args[0])
    })
}
#endif
#if UI
bool fdNextStarted=false
void function FDNext_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDNext_Start() })
}
void function FDNext_Start()
{
    if(fdNextStarted)
    {
        if(GetConVarString("fd_next_mode")=="shop-rework" && GetConVarInt("fd_rework_stage")==9) { waitthread FDRework_Returned(); return }
        if(GetConVarString("fd_next_mode")=="paused-exit" && GetConVarInt("fd_next_leaving")==1)
        {
            wait 2.0
            try
            {
                table profile=FDRL_StoreLoad("profile")
                FDNext_Check(profile.ok && !profile.absent && profile.payload.aegis.archon>=1.125,"Paused Abandon lost verified fractional Aegis")
                FDNext_Check(!FDRL_RunStorageAvailable(),"Paused Abandon enabled saving")
                FDSolo_Open(null)
                FDNext_Check(!FDSolo_ResumeAvailable() && !Hud_IsVisible(Hud_GetChild(GetMenu("FDSoloMenu"),"Resume")),"Paused Resume action is visible")
                print("[FD-NEXT] PASS finished paused-exit; permanent Aegis verified on disk, native frontend returned, Resume hidden")
            }
            catch(ex) { print("[FD-NEXT] FAIL paused-exit UI "+ex) }
            for(int i=0;i<30;i++) print("[FD-NEXT] flush "+i)
            wait 0.5
            ClientCommand("quit")
        }
        return
    }
    fdNextStarted=true
    wait 2.0
    // Fresh test profiles open the first-profile choice. Every mode needs it closed.
    if(GetConVarString("fd_next_mode")!="normal-start")
    {
        if(FDRL_ProfileNeedsChoice())
        {
            FDRL_CreateProfileChoice(false)
            waitthread FDRL_ProfileSubmitName()
        }
        while(FDRL_ProfileChanging()) WaitFrame()
        CloseAllDialogs()
    }
    FDSolo_Open(null)
    SetConVarInt("fd_solo_port",GetConVarInt("fd_next_port"))
    SetConVarString("fd_solo_map","mp_homestead")
    SetConVarString("fd_solo_playlist","fd_easy")
    FDSolo_Draw()
    FDSolo_Start()
    if(GetConVarString("fd_next_mode")=="shop-rework") thread FDRework_UI()
    if(GetConVarString("fd_next_mode")=="upgrade-clicks") thread FDClick_UI()
    if(GetConVarString("fd_next_mode")=="squad") thread FDNext_ShopUI()
    if(GetConVarString("fd_next_mode")=="normal-start") thread FDNormal_UI()
}
#endif
#if SERVER
void function FDNext_ServerInit()
{
    AddClientCommandCallback("fd_next_money_ack",bool function(entity player,array<string> args)
    { if(args.len()==1) player.s.fdNextMoneyAck <- args[0].tointeger(); return true })
    // These checks cover progression and deployed NPCs, not dropship presentation.
    // Skip only the disposable copy's intro using the native supported setup.
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddCallback_EntitiesDidLoad(void function(){thread FDNext_Run()})
}
void function FDNext_Run()
{
    try
    {
        entity player=null
        float deadline=Time()+170.0
        while(Time()<deadline)
        {
            foreach(entity p in GetPlayerArrayOfTeam(TEAM_MILITIA))
                if(IsAlive(p) && p.GetParent()==null && p.IsOnGround() && !p.ContextAction_IsActive() && FDRL_Run(p)!=null && FDRL_Run(p).prepared>=0 && GetGameState()==eGameState.Playing) player=p
            if(IsValid(player)) break
            wait 0.1
        }
        FDNext_Check(IsValid(player),"Local player timed out")
        player.SetInvulnerable()
        if(GetConVarString("fd_next_mode")=="normal-start") {waitthread FDNormal_Server(player); return}
        if(GetConVarString("fd_next_mode")=="paused-exit") {waitthread FDNext_PausedExit(player); return}
        if(GetConVarString("fd_next_mode")=="shop-rework") {waitthread FDRework_Server(player); return}
        if(GetConVarString("fd_next_mode")=="upgrade-clicks") {waitthread FDClick_Server(player); return}
        if(GetConVarString("fd_next_mode")=="ion-core") waitthread FDIonCore_Verify(player)
        else if(GetConVarString("fd_next_mode")=="augment-revision") waitthread FDRevision_Server(player)
        else if(GetConVarString("fd_next_mode")=="laser-jump") waitthread FDLaserJump_Server(player)
        else if(GetConVarString("fd_next_mode")=="friendly-ride") waitthread FDFriendlyRide_Server(player)
        else if(["evolutions","combat-fixes"].contains(GetConVarString("fd_next_mode"))) {waitthread FDEvolution_Verify(player);FDNext_Check("fdEvoVerifyPassed" in player.s && player.s.fdEvoVerifyPassed,"Evolution child checks failed");SetConVarInt("fd_next_done",1)}
        else if(GetConVarString("fd_next_mode")=="aegis") waitthread FDNext_Aegis(player)
        else if(GetConVarString("fd_next_mode")=="squad") waitthread FDNext_Squad(player)
        else if(GetConVarString("fd_next_mode")=="legion") waitthread FDNext_Legion(player)
        else if(["balance","missile-volley"].contains(GetConVarString("fd_next_mode"))) waitthread FDNext_Balance(player)
        else if(GetConVarString("fd_next_mode")=="ability-hud") waitthread FDNext_AbilityHUD(player)
        else if(GetConVarString("fd_next_mode")=="monarch-missiles") waitthread FDNext_MonarchMissiles(player)
        else if(GetConVarString("fd_next_mode")=="monarch-rearm") waitthread FDNext_MonarchRearm(player)
        else if(GetConVarString("fd_next_mode")=="economy") waitthread FDNext_Economy(player)
        else if(GetConVarString("fd_next_mode")=="ready-waves") waitthread FDNext_Ready(player)
        else if(GetConVarString("fd_next_mode")=="final-wave") waitthread FDNext_FinalWave(player)
        else waitthread FDNext_Drone(player)
        FDNext_Check(GetConVarInt("fd_next_done")==1,"Child verification did not complete")
        print("[FD-NEXT] PASS finished "+GetConVarString("fd_next_mode"))
    }
    catch(ex) { print("[FD-NEXT] FAIL "+ex) }
    for(int i=0;i<30;i++) print("[FD-NEXT] flush "+i)
    wait 0.5
    ServerCommand("quit")
}

void function FDNext_FinalWave(entity player)
{
    var run=FDRL_Run(player)
    int wave=WaveSpawnEvents.len()-1
    FDNext_Check(!FDRL_DEVELOPMENT_ENABLED && GetConVarBool("fd_rl_test_final_wave") && FDRL_TestFinalWaveStart() && !FDRL_IsResumedMatch(),"Fresh final-wave start must work with development grants disabled")
    FDNext_Check(GetGlobalNetInt("FD_currentWave")==wave && run.prepared==wave && run.nextWave==wave && run.completed==wave,"Wrong final-wave metadata")
    FDNext_Check(GetPlayerMoney(player)==5000 && run.cash==5000 && run.waveEarnings==0 && GetTeamReserve()==0,"Starting balance must be exactly 5000 without earnings or bank")
    FDNext_Check(run.shared.augments.len()==0 && run.pilotAugments.len()==0 && run.claimed==-1,"New start inherited an old build or skipped-wave reward")
    FDNext_Check(FD_GetNumRestartsLeft()==2 && FDRL_RunStorageAvailable(),"Easy's unused-retry XP bonus and saving must stay enabled")
    table before=FDRL_CaptureCheckpoint()
    FDNext_Check(FDRL_CheckpointValid(before) && before.wave==wave,"Final-wave intermission checkpoint is invalid")
    FDRL_Command(player,["reward_open"])
    FDRL_Command(player,["choose",string(wave),"0",FDRL_Type(player),string(run.reward.opening),string(run.reward.revisions[0]),expect string(run.reward.cards[0])])
    FDNext_Check(run.claimed==wave,"Final-wave reward claim failed")
    float deadline=Time()+10.0
    while(Time()<deadline && !GetGlobalNetBool("FD_waitingForReady")) wait 0.1
    FDNext_Check(GetGlobalNetInt("FD_waveState")==WAVE_STATE_BREAK && GetGlobalNetBool("FD_waitingForReady"),"No Ready gate before final-wave combat")
    FDRL_Command(player,["upgrade","shared","magazine",FDRL_Type(player)])
    FDNext_Check(GetPlayerMoney(player)==4800 && run.shared.ranks.magazine==1,"Starting coins cannot buy normal-price upgrades")
    table snapshot=FDRL_CaptureCheckpoint()
    FDNext_Check(FDRL_CheckpointValid(snapshot) && snapshot.wave==wave && snapshot.players[FDRL_PlayerIdentity(player)].run.cash==4800,"Purchased final-wave checkpoint is invalid")
    FDNext_Check(FDRL_StoreSave("run",expect string(snapshot.identity),snapshot),"Final-wave checkpoint write failed")
    table loaded=FDRL_StoreLoad("run",true)
    FDNext_Check(loaded.ok && FDRL_JSONEqual(loaded.payload,snapshot),"Final-wave save changed purchases or cash")
    // Exercise the same state restoration used by manual Resume while the test setting is on.
    SetConVarBool("fd_rl_resume",true)
    FDRL_BeforeMatch()
    FDNext_Check(FDRL_IsResumedMatch() && GetPlayerMoney(player)==4800 && FDRL_Run(player).shared.ranks.magazine==1,"Resume was reset to a fresh 5000-coin test run")
    print("[FD-NEXT] PASS final wave="+(wave+1)+" exact 5000 coins, fresh build, opening shop, purchases and verified Resume without reseeding")
    SetConVarInt("fd_next_done",1)
}

void function FDNext_Drone(entity player)
{
    entity harvester=GetGlobalNetEnt("FD_activeHarvester")
    vector origin=player.GetOrigin()
    vector roof=origin
    bool foundRoof=false
    for(int i=0;i<64;i++)
    {
        vector probe=origin+AnglesToForward(<0,(i%16)*22.5,0>)*(800.0+float(i/16)*800.0)
        TraceResults surface=TraceLine(probe+<0,0,1600>,probe-<0,0,200>,[],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
        if(!surface.startSolid && surface.fraction<1.0 && surface.endPos.z>origin.z+150.0)
        {roof=surface.endPos+<0,0,8>; foundRoof=true; break}
    }
    FDNext_Check(foundRoof,"No real elevated world surface found for rooftop flight check; origin="+origin)
    print("[FD-NEXT] rooftop origin="+origin+" roof="+roof)
    FDRL_AegisBegin()
    table metrics={first=-1.0,hits=0,owned=0,health=0}
    array<entity> targets
    for(int i=0;i<4;i++)
    {
        entity npc=CreateNPCFromAISettings("npc_spectre_mortar",TEAM_IMC,roof+<0,i*65.0,0>,<0,180,0>)
        DispatchSpawn(npc)
        npc.EnableNPCFlag(NPC_IGNORE_ALL)
        metrics.health+=npc.GetHealth()
        AddEntityCallback_OnPostDamaged(npc,void function(entity victim,var info) : (metrics,player)
        {
            if(DamageInfo_GetDamage(info)<=0.0) return
            if(metrics.first<0.0) metrics.first=Time()
            metrics.hits++
            var context=FDRL_DamageContext(DamageInfo_GetInflictor(info))
            if(DamageInfo_GetAttacker(info)==player && context!=null && context.run==FDRL_Run(player) && !context.pilot) metrics.owned++
        })
        targets.append(npc)
    }
    table squad=FDRL_MortarCreate(player,origin)
    FDNext_Check(FDRL_MortarLiving(squad).len()==4,"Four separate rocket drone variants required")
    entity first=expect entity(squad.units[0])
    vector start=first.GetOrigin()
    float deadline=Time()+60.0
    float nextDiagnostic=Time()
    while(Time()<deadline)
    {
        foreach(entity ally in GetNPCArrayByClass("npc_titan")) if(ally.GetTeam()==TEAM_MILITIA) {ally.EnableNPCFlag(NPC_IGNORE_ALL); ally.ClearEnemy()}
        int alive=0
        foreach(entity target in targets) if(IsValid(target) && IsAlive(target)) alive++
        if(alive==0) break
        if(Time()>=nextDiagnostic)
        {
            foreach(entity drone in squad.units) if(IsValid(drone)) print("[FD-NEXT] drone origin="+drone.GetOrigin()+" enemy="+drone.GetEnemy()+" owner="+drone.GetOwner()+" shots="+("fdNextShots" in drone.s ? drone.s.fdNextShots : 0))
            print("[FD-NEXT] targets alive="+alive+" hits="+metrics.hits+" owned="+metrics.owned)
            foreach(entity target in targets) if(IsValid(target) && IsAlive(target)) print("[FD-NEXT] target origin="+target.GetOrigin()+" center="+target.GetWorldSpaceCenter()+" priority="+FDRL_MortarPriority(target)+" sight="+FDRL_MortarSight(first,target,first.GetWorldSpaceCenter()))
            nextDiagnostic=Time()+10.0
        }
        wait 0.25
    }
    int alive=0
    foreach(entity target in targets) if(IsValid(target) && IsAlive(target)) alive++
    FDNext_Check(Distance(start,first.GetOrigin())>50.0,"No actual native drone flight")
    FDNext_Check(alive==0,"Native rocket squad failed to kill mortar Spectres in 60 seconds; survivors="+alive)
    FDNext_Check(metrics.hits>0 && metrics.hits==metrics.owned,"Squad hits are missing buyer/source attribution: "+metrics.owned+"/"+metrics.hits)
    FDNext_Check(FDRL_AegisPlayerState(player).damage.len()>0,"Native drone attacks did not enter the Aegis damage ledger")
    foreach(entity unit in squad.units) print("[FD-NEXT] completed rooftop unit="+unit.GetOrigin()+" shots="+("fdNextShots" in unit.s ? unit.s.fdNextShots : 0))
    print("[FD-NEXT] PASS native rooftop four-drone flight and owned rocket attacks; total="+(60.0-(deadline-Time()))+" afterFirstHit="+(Time()-metrics.first)+" targetHealth="+metrics.health+" hits="+metrics.hits+" roof="+roof)
    waitthread FDNext_Shield(player,squad,roof)
    FDNext_Check("shieldPassed" in squad && squad.shieldPassed,"Shield child did not complete")
    entity mortarTitan=FDTitanTeam_CreateNPC("titan_atlas_tracker",roof+<700,0,0>,<0,0,0>,"Mortar priority fixture",false)
    SetTeam(mortarTitan,TEAM_IMC)
    SetTargetName(mortarTitan,"npc_titan_mortar")
    mortarTitan.EnableNPCFlag(NPC_IGNORE_ALL)
    FDNext_Check(FDRL_MortarPriority(mortarTitan)==2 && FDRL_MortarTarget(first.GetOrigin(),null)==mortarTitan,"Mortar Titan priority missing after Spectre dies")
    float switchDeadline=Time()+5.0
    while(Time()<switchDeadline && first.GetEnemy()!=mortarTitan) wait 0.1
    FDNext_Check(first.GetEnemy()==mortarTitan,"Native drone failed target change from Spectre to Mortar Titan")
    mortarTitan.Destroy()
    print("[FD-NEXT] PASS strict mortar priority and actual target change to Mortar Titan")
    waitthread FDNext_DroneModifiers(player,squad,roof)
    FDNext_Check("modifiersPassed" in squad && squad.modifiersPassed,"Native rocket modifier child did not complete")
    foreach(entity drone in squad.units) if(IsValid(drone)) drone.Destroy()
    SetConVarInt("fd_next_done",1)
}

void function FDNext_DroneModifiers(entity player,table squad,vector roof)
{
    foreach(entity enemy in GetNPCArrayOfTeam(TEAM_IMC)) if(IsValid(enemy)) enemy.Destroy()
    foreach(entity unit in squad.units) {unit.SetAttackMode(false); unit.ClearEnemy(); unit.EnableNPCFlag(NPC_IGNORE_ALL)}
    wait 2.0 // Let earlier AI rockets finish before measuring controlled shots.
    entity drone=expect entity(squad.units[0])
    entity weapon=drone.GetMainWeapons()[0]
    var run=FDRL_Run(player)
    array original=clone expect array(run.shared.augments)
    entity victim=CreateNPCFromAISettings("npc_spectre_mortar",TEAM_IMC,roof,<0,0,0>)
    DispatchSpawn(victim)
    victim.EnableNPCFlag(NPC_IGNORE_ALL)
    victim.SetNPCMoveSpeedScale(0.01)
    victim.SetMaxHealth(10000)
    victim.SetHealth(10000)
    table metrics={damage=0.0,hits=0,owned=0}
    AddEntityCallback_OnPostDamaged(victim,void function(entity target,var info) : (metrics,player)
    {
        if(DamageInfo_GetDamage(info)<=0) return
        // Direct impact is larger than this weapon's splash. Compare that hit
        // rather than the variable sum of impacts/splash after native knockback.
        metrics.damage=max(metrics.damage,DamageInfo_GetDamage(info))
        metrics.hits++
        var source=FDRL_DamageContext(DamageInfo_GetInflictor(info))
        if(DamageInfo_GetAttacker(info)==player && source!=null && source.run==FDRL_Run(player) && !source.pilot) metrics.owned++
    })
    array values
    foreach(array ids in [[],["backup_xo16","backup_leadwall"]])
    {
        run.shared.augments=ids
        FDRL_SyncBuilds(run)
        metrics.damage=0.0; metrics.hits=0; metrics.owned=0
        victim.SetOrigin(roof)
        victim.SetVelocity(<0,0,0>)
        WeaponPrimaryAttackParams attack
        attack.pos=victim.GetWorldSpaceCenter()+<0,0,300>
        attack.dir=<0,0,-1>
        FDNext_Check(FDRL_MortarSight(drone,victim,attack.pos),"Controlled native rocket measurement has no clear shot")
        OnWeaponNpcPrimaryAttack_fd_mortar_hunter(weapon,attack)
        wait 0.5
        FDNext_Check(metrics.damage>0 && metrics.hits==metrics.owned,"Actual isolated rocket lost damage or owner context: "+EncodeJSON(metrics))
        values.append(metrics.damage)
    }
    FDNext_Check(fabs(FDRL_Number(values[0])-40.0)<0.01 && fabs(FDRL_Number(values[1])-46.0)<0.01,"Owned rocket Firepower modifier did not apply once: "+EncodeJSON({damage=values}))
    run.shared.augments=original
    FDRL_SyncBuilds(run)
    victim.Destroy()
    print("[FD-NEXT] PASS real native rocket Firepower scaling applied once; "+EncodeJSON({damage=values}))
    squad.modifiersPassed <- true
}

void function FDNext_Shield(entity player,table squad,vector roof)
{
    foreach(entity enemy in GetNPCArrayOfTeam(TEAM_IMC)) if(IsValid(enemy)) enemy.Destroy()
    entity first=expect entity(squad.units[0])
    entity target=CreateNPCFromAISettings("npc_spectre_mortar",TEAM_IMC,roof,<0,180,0>)
    DispatchSpawn(target)
    target.EnableNPCFlag(NPC_IGNORE_ALL)
    target.SetNPCMoveSpeedScale(0.01)
    target.SetMaxHealth(1000)
    target.SetHealth(1000)
    // Controlled setup in this disposable fixture, outside the native wall.
    // Live combat never moves drones with SetOrigin.
    vector direction=<1,0,0>
    array<entity> ignore
    foreach(entity unit in squad.units) ignore.append(unit)
    array<vector> starts
    bool found=false
    for(int sample=0;sample<48;sample++)
    {
        vector candidateDirection=AnglesToForward(<0,float(sample%8)*45.0,0>)
        vector side=CrossProduct(candidateDirection,<0,0,1>)
        array<vector> points
        bool clear=true
        for(int index=0;index<4;index++)
        {
            vector point=target.GetWorldSpaceCenter()+candidateDirection*(700.0+float(sample/24)*200.0)+side*(float(index)*120.0-180.0)+<0,0,120.0+float((sample/8)%3)*120.0>
            TraceResults room=TraceHull(point,point,< -24,-24,-24>,<24,24,24>,ignore,TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
            if(room.startSolid || room.allSolid || !FDRL_MortarSight(first,target,point)) {clear=false;break}
            points.append(point)
        }
        if(clear) {starts=points; direction=candidateDirection; found=true; break}
    }
    FDNext_Check(found,"Controlled shield fixture found no clear four-drone starting area")
    foreach(int index,entity unit in squad.units)
    {
        unit.SetOrigin(starts[index])
        unit.SetVelocity(<0,0,0>)
    }
    vector wallOrigin=target.GetOrigin()+direction*100.0-<0,0,64>
    entity shield=CreateShieldWithSettings(wallOrigin,VectorToAngles(direction),180,400,180,50.0,100000,SHIELD_WALL_FX)
    SetTeam(shield,TEAM_IMC)
    shield.SetOwner(target)
    wait 0.3
    bool blocked=!FDRL_MortarSight(first,target,first.GetWorldSpaceCenter())
    print("[FD-NEXT] shield start blocked="+blocked+" drone="+first.GetOrigin()+" wall="+wallOrigin+" target="+target.GetOrigin())
    FDNext_Check(blocked,"Native shield not recognized by drone line-of-fire test")
    vector start=first.GetOrigin()
    float deadline=Time()+40.0
    while(Time()<deadline && IsValid(target) && IsAlive(target) && target.GetHealth()==1000) wait 0.1
    FDNext_Check(IsValid(shield) && IsValid(target) && target.GetHealth()<1000 && Distance(first.GetOrigin(),start)>50.0,"No native shield flanking hit while wall survives")
    print("[FD-NEXT] PASS shield flanking with native surviving wall; targetHP="+target.GetHealth()+" wallHP="+shield.GetHealth())
    squad.shieldPassed <- true
    shield.Destroy()
    if(IsValid(target)) target.Destroy()
}

void function FDNext_PausedExit(entity player)
{
    FDNext_Check(!FDRL_RunStorageAvailable(),"Run saving must stay paused")
    FDRL_LeaveCommand(player,["save"])
    FDNext_Check(!FDRL_CheckpointBusy() && player.s.fdrlShopMessage.find("paused")!=null,"Paused save command did not reject clearly")
    SetConVarBool("fd_next_fail_profile",true)
    FDRL_AddAegisXP(player,"archon",0.625)
    waitthread FDRL_VerifiedLeave(player,false)
    FDNext_Check(IsValidPlayer(player) && !FDRL_CheckpointBusy() && FDRL_ServerAegisExactXP(player,"archon")>=0.625,"Failed permanent write exited or lost Aegis XP")
    FDNext_Check(!FDRL_VerifyTerminalCheckpoint(),"Finished-match automatic exit ignored a failed permanent write")
    print("[FD-NEXT] PASS paused save rejection; failed Abandon write keeps player connected and retains earned XP")
    SetConVarBool("fd_next_fail_profile",false)
    FDRL_AddAegisXP(player,"archon",0.5)
    FDNext_Check(FDRL_VerifyTerminalCheckpoint(),"Finished-match permanent flush failed after storage recovery")
    SetConVarInt("fd_next_leaving",1)
    waitthread FDRL_VerifiedLeave(player,false)
}

void function FDNext_Squad(entity player)
{
    var run=FDRL_Run(player)
    entity harvester=GetGlobalNetEnt("FD_activeHarvester")
    FDNext_Check(IsValid(harvester),"Native Harvester missing")
    harvester.SetInvulnerable()
    SetMoneyForPlayer(player,999)
    FDRL_Command(player,["mortar_hunter",string(run.prepared)])
    FDNext_Check(!FDRL_MortarOwned(run) && FDRL_MortarCount(run)==0 && GetPlayerMoney(player)==999,"Unaffordable squad purchase changed state")
    FDRL_Command(player,["mortar_hunter",string(run.prepared+1)])
    FDNext_Check(!FDRL_MortarOwned(run),"Stale-wave purchase accepted")
    SetConVarInt("fd_next_shop",1)
    float deadline=Time()+20.0
    while(Time()<deadline && GetConVarInt("fd_next_shop")!=2) wait 0.1
    FDNext_Check(GetConVarInt("fd_next_shop")==2,"Native Upgrades affordability check timed out")
    SetMoneyForPlayer(player,2500)
    FDRL_PushUI(player,"update")
    SetConVarInt("fd_next_shop",3)
    deadline=Time()+20.0
    while(Time()<deadline && GetConVarInt("fd_next_shop")!=4) wait 0.1
    FDNext_Check(GetConVarInt("fd_next_shop")==4 && FDRL_MortarOwned(run) && FDRL_MortarCount(run)==4 && GetPlayerMoney(player)==1500,"Native squad purchase timed out or incorrect")
    FDRL_Command(player,["mortar_hunter",string(run.prepared)])
    FDNext_Check(FDRL_MortarCount(run)==4 && GetPlayerMoney(player)==1500,"Duplicate squad charged coins or added units")
    table squad=expect table(FDRL_MortarSquad(run))
    FDNext_Check(!("terminal" in squad) && "fdrlMortarUse" in player.s,"Repair should use the native use callback without a world terminal")
    foreach(entity unit in squad.units) unit.EnableNPCFlag(NPC_IGNORE_ALL)
    entity first=expect entity(squad.units[0])
    first.SetHealth(87)
    entity removed=expect entity(squad.units[1])
    removed.Destroy()
    player.SetOrigin(harvester.GetOrigin()+<300,0,24>)
    FDNext_Check(first.GetMaxHealth()==250,"Mortar Hunter native health differs from 250 HP")
    FDNext_Check(FDRL_MortarCanRepair(player,squad),"Partial/damaged squad repair not available")
    SetConVarInt("fd_next_shop",5)
    deadline=Time()+10.0
    while(GetConVarInt("fd_next_shop")!=6 && Time()<deadline) wait 0.1
    FDNext_Check(GetConVarInt("fd_next_shop")==6,"Repair hint capture timed out")
    CodeCallback_OnPlayerInputCommandChanged(player,IN_USE,IN_USE,0)
    FDNext_Check(FDRL_MortarCount(run)==4 && IsValid(first) && first.GetHealth()==250 && GetPlayerMoney(player)==1500,"Native use callback did not repair partial squad free while retaining survivors")
    array sectors
    foreach(entity drone in FDRL_MortarLiving(squad))
    {
        int sector=expect int(drone.s.fdrlMortarSlot)
        FDNext_Check(!sectors.contains(sector),"Partial repair assigned duplicate flight sectors")
        sectors.append(sector)
    }
    FDNext_Check(!FDRL_MortarRebuild(player,squad),"Full healthy squad accepted repeated repair")
    first.SetHealth(87)
    FDNext_Check(FDRL_MortarRebuild(player,squad) && first.GetHealth()==250,"Health-only repair failed")
    first.SetHealth(87)
    removed=expect entity(squad.units[3])
    removed.Destroy()
    FDRL_RetryFreeze()
    print("[FD-NEXT] retry purchase record "+EncodeJSON(run.retry))
    FDNext_Check(FDRL_RetryDataValid(run.retry),"New squad purchase retry record invalid")
    FDRL_FailWave()
    FDNext_Check(!FDRL_MortarOwned(run) && FDRL_MortarCount(run)==0 && GetPlayerMoney(player)==2500,"Failed-wave purchase did not refund/remove exactly once")
    FDRL_FailWave()
    waitthread FDRL_RetryRestoreEquipment()
    FDNext_Check(GetPlayerMoney(player)==2500 && FDRL_MortarCount(run)==0,"Repeated failure/restoration duplicated refund or squad")
    print("[FD-NEXT] PASS native price, one purchase, partial/health-only free repair, failure refund/removal and repeated restoration")
    FDRL_Command(player,["mortar_hunter",string(run.prepared)])
    FDNext_Check(FDRL_MortarCount(run)==4,"Repurchase after refunded attempt failed")
    squad=expect table(FDRL_MortarSquad(run))
    foreach(entity unit in squad.units) unit.EnableNPCFlag(NPC_IGNORE_ALL)
    first=expect entity(squad.units[0])
    first.SetHealth(87)
    removed=expect entity(squad.units[3])
    removed.Destroy()
    FDRL_WaveEnd(expect int(run.prepared),false)
    FDNext_Check(FDRL_MortarOwned(run) && FDRL_MortarCount(run)==3 && IsValid(first) && first.GetHealth()==87,"Successful wave replaced surviving squad or changed its health")
    FDRL_RetryBegin(player,expect int(run.prepared))
    FDRL_StartWave(expect int(run.prepared))
    FDNext_Check(FDRL_MortarCount(run)==4 && IsValid(first) && first.GetHealth()==250,"New wave did not restore four full-health drones or replaced surviving body")
    first.SetHealth(87)
    removed=expect entity(squad.units[3])
    removed.Destroy()
    FDRL_MortarStartWave(player,expect int(run.prepared))
    FDNext_Check(FDRL_MortarCount(run)==3 && first.GetHealth()==87,"Repeated new-wave callback refilled combat losses")
    FDRL_RetryFreeze()
    FDNext_Check(run.retry.mortarOwned && run.retry.mortar.len()==3 && FDRL_RetryDataValid(run.retry),"Earlier partial squad combat-start condition missing")
    foreach(entity unit in squad.units) if(IsValid(unit)) unit.Destroy()
    int money=GetPlayerMoney(player)
    FDNext_Check(FDRL_MortarRebuild(player,squad) && FDRL_MortarCount(run)==4 && GetPlayerMoney(player)==money,"Full wipe did not rebuild four free at the Harvester")
    FDNext_Check(!FDRL_MortarRebuild(player,squad) && FDRL_MortarCount(run)==4,"Repeated rebuild created extra units")
    FDRL_FailWave()
    waitthread FDRL_RetryRestoreEquipment()
    FDNext_Check(!FDRL_MortarRebuild(player,squad),"A stale terminal rebuilt a duplicate squad after retry")
    FDNext_Check(FDRL_MortarOwned(run) && FDRL_MortarCount(run)==3 && GetPlayerMoney(player)==money,"Retry did not restore earlier partial squad without refund")
    squad=expect table(FDRL_MortarSquad(run))
    first=expect entity(squad.units[0])
    FDNext_Check(first.GetHealth()==87 && Distance(first.GetOrigin(),FDRL_DataVector(run.retry.mortar[0].origin))<1.0,"Retry changed earlier squad health/position")
    FDRL_MortarStartWave(player,expect int(run.prepared))
    FDNext_Check(FDRL_MortarCount(run)==3 && first.GetHealth()==87,"Retry was treated as a new wave and healed combat-start condition")
    waitthread FDRL_RetryRestoreEquipment()
    FDNext_Check(FDRL_MortarCount(run)==3,"Repeated earlier-squad restoration created duplicates")
    foreach(entity unit in squad.units) if(IsValid(unit)) unit.Destroy()
    delete run.retry
    run.prepared++
    FDRL_RetryBegin(player,expect int(run.prepared))
    FDRL_RetryFreeze()
    FDNext_Check(run.retry.mortar.len()==0,"Wiped earlier squad snapshot gained units")
    FDRL_FailWave()
    waitthread FDRL_RetryRestoreEquipment()
    FDNext_Check(FDRL_MortarOwned(run) && FDRL_MortarCount(run)==0,"Retry automatically rebuilt a wiped squad")
    squad=expect table(FDRL_MortarSquad(run))
    FDNext_Check(FDRL_MortarRebuild(player,squad),"Wiped restored squad lost its free rebuild")
    FDRL_MortarClearAll()
    FDNext_Check(FDRL_MortarCount(run)==0 && FDRL_MortarSquad(run)==null,"Terminal cleanup left native squad units")
    FDNext_Check(!FDRL_RunStorageAvailable(),"Squad tests enabled live-style saving")
    print("[FD-NEXT] PASS new-wave full restoration once, free partial/full-wipe repair, earlier count/HP/position retry restoration, wiped retry, duplicate guards and cleanup")
    SetConVarInt("fd_next_done",1)
}
#endif
