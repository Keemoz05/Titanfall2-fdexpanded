untyped
globalize_all_functions

#if CLIENT
void function FDBalance_ClientInit()
{
    if(!["balance","missile-volley"].contains(GetConVarString("fd_next_mode"))) return
    AddServerToClientStringCommandCallback("fd_balance_cast",void function(array<string> args)
    {
        if(args.len()!=2) return
        if(args[0]=="attack") GetLocalClientPlayer().ClientCommand(args[1]=="up" ? "-attack" : "+attack")
        else GetLocalClientPlayer().ClientCommand("fd_ability "+args[0]+(args[1]=="up" ? " up" : ""))
    })
}
#endif

#if SERVER
void function FDNext_Balance(entity player)
{
    GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
    vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    TitanLoadoutDef kit=GetBaseTitanByClassNoPersist("tone")
    entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,origin,<0,0,0>)
    DispatchSpawn(npc)
    PilotBecomesTitan(player,npc)
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    var run=FDRL_Run(player)
    // Isolate this disposable component test from friendly Titan executions.
    // Invulnerable targets are intentionally excluded by native SmartAmmo.
    foreach(entity ally in GetNPCArrayOfTeam(TEAM_MILITIA))
        if(ally.IsTitan() && ally.GetTitanSoul()!=player.GetTitanSoul()) ally.Destroy()
    run.shared.augments=["multi_missiles","backup_xo16","backup_leadwall"]
    run.shared.abilityKeys={multi_missiles=1}
    FDRL_Apply(player)
    array<entity> guns=player.GetMainWeapons()
    entity right=player.GetOffhandWeapon(OFFHAND_RIGHT)
    string rightName=IsValid(right) ? right.GetWeaponClassName() : ""
    vector front=<1100,0,0>
    // Expedition rules on the borrowed key: tap, full/partial locks, lost
    // target, small targets, two Titans, a partly empty pool and primary fire.
    foreach(string scenario in ["tap","full","partial-locks","target-loss","npc_spectre_mortar","npc_drone_rocket","two-targets","partial-pool","fire-gun"])
    {
        run.shared.powerReady.multi_missiles <- Time()
        run.shared.timers.missile_delay <- Time()
        if(scenario=="partial-pool")
        {
            // Five of twelve rockets left, still inside the two-second delay.
            run.shared.timers.missile_delay=Time()+2.0
            run.shared.powerReady.multi_missiles=Time()+2.0+(7.0/12.0)*expect float(FDRL_MissileTimes(run.shared).recharge)
        }
        foreach(entity gun in guns) gun.SetWeaponPrimaryClipCount(2)
        array<entity> targets
        if(scenario=="two-targets") foreach(float side in [-160.0,160.0]) targets.append(FDBalance_Target(player,front+<0,side,0>,"titan"))
        else if(scenario=="npc_spectre_mortar") targets.append(FDBalance_Target(player,<900,0,0>,scenario))
        else if(scenario=="npc_drone_rocket") targets.append(FDBalance_Target(player,<900,0,250>,scenario))
        else if(scenario!="tap") targets.append(FDBalance_Target(player,front,"titan"))
        waitthread FDBalance_Cast(player,scenario,targets,guns)
        FDNext_Check(player.s.fdBalanceCastPassed,"Borrowed missile check did not finish: "+scenario)
        foreach(entity target in targets) if(IsValid(target)) target.Destroy()
        foreach(entity gun in guns) FDNext_Check(IsValid(gun) && player.GetMainWeapons().contains(gun),"Missile carrier lost a gun: "+scenario)
        if(scenario!="fire-gun") foreach(entity gun in guns) FDNext_Check(gun.GetWeaponPrimaryClipCount()==2,"Missiles changed gun ammo: "+scenario)
        FDNext_Check(rightName=="" || player.GetOffhandWeapon(OFFHAND_RIGHT).GetWeaponClassName()==rightName,"Missile carrier replaced native ordnance")
        FDNext_Check(run.shared.powerReady.multi_missiles>Time(),"Missile use did not start the shared refill")
    }
    print("[FD-NEXT] PASS borrowed Expedition missiles: tap, 12 locks, partial locks, lost target, one lock on infantry/drones, two Titans, partial pool and primary fire while painting; guns, ammo and ordnance kept")
    if(GetConVarString("fd_next_mode")=="missile-volley") {SetConVarInt("fd_next_done",1);return}

    FDRL_StopCarriers(player)
    entity old=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
    DispatchSpawn(old)
    TitanBecomesPilot(player,old)
    wait 2.0
    old.Destroy()
    kit=GetBaseTitanByClassNoPersist("vanguard")
    npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,origin,<0,0,0>)
    DispatchSpawn(npc)
    PilotBecomesTitan(player,npc)
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    entity soul=player.GetTitanSoul()
    array<int> passives=[ePassives.PAS_VANGUARD_CORE1,ePassives.PAS_VANGUARD_CORE2,ePassives.PAS_VANGUARD_CORE3,ePassives.PAS_VANGUARD_CORE4,ePassives.PAS_VANGUARD_CORE5,ePassives.PAS_VANGUARD_CORE6,ePassives.PAS_VANGUARD_CORE7,ePassives.PAS_VANGUARD_CORE8,ePassives.PAS_VANGUARD_CORE9]
    foreach(int passive in passives) if(SoulHasPassive(soul,passive)) TakePassive(soul,passive)
    foreach(int id in [2,4,7]) GivePassive(soul,passives[id-1])
    run.shared.augments=["encore","overdrive","extended_operation","core_guard"]
    run.monarch={count=0,owned=[],scaling=0}
    FDRL_Apply(player)
    int shieldMax=soul.GetShieldHealthMax()
    entity core=player.GetOffhandWeapon(OFFHAND_EQUIPMENT)
    WeaponPrimaryAttackParams attack
    attack.pos=player.EyePosition()
    attack.dir=player.GetPlayerOrNPCViewVector()
    for(int use=0;use<11;use++)
    {
        run.builds.vanguard.encoreReady=false
        player.SetHealth(1234)
        soul.SetShieldHealth(0)
        SoulTitanCore_SetNextAvailableTime(soul,4.0)
        FDNext_Check(OnWeaponPrimaryAttack_UpgradeCore(core,attack)==1,"Native normal Monarch Core rejected")
        FDNext_Check(player.GetHealth()==1234 && soul.GetShieldHealth()==shieldMax && soul.GetShieldHealthMax()==shieldMax && run.monarch.scaling==0,"Core healed health or changed shield capacity")
        if(use==2) FDNext_Check(run.monarch.owned.contains(7),"Third selected native Core did not grant missiles")
        wait core.GetCoreDuration()+0.3
        FDNext_Check(fabs(soul.GetNextCoreChargeAvailable()-3.0)<0.001,"Normal Monarch use did not spend exactly 100 percent")
    }
    FDNext_Check(run.monarch.owned.len()==9 && run.monarch.count==9,"Monarch did not exhaust exactly nine native upgrades")
    // Recreate the other native tier-3 selection with all other upgrades present.
    // Only ID 7 remains in the later Core pool, including pre-owned native effects.
    TakePassive(soul,ePassives.PAS_VANGUARD_CORE7)
    GivePassive(soul,ePassives.PAS_VANGUARD_CORE8)
    player.TakeOffhandWeapon(OFFHAND_RIGHT)
    player.GiveOffhandWeapon("mp_titanweapon_salvo_rockets",OFFHAND_RIGHT,["missile_racks","fd_balance"])
    entity salvo=player.GetOffhandWeapon(OFFHAND_RIGHT)
    salvo.SetWeaponPrimaryClipCount(int(float(salvo.GetWeaponPrimaryClipCountMax())*0.4))
    float expectedCharge=1.0-float(salvo.GetWeaponPrimaryClipCount())/float(salvo.GetWeaponPrimaryClipCountMax())
    FDNext_Check(expectedCharge>0.5 && expectedCharge<0.7,"Later grant fixture must start partly recharging")
    print("[FD-NEXT] Later grant source charged="+salvo.IsChargeWeapon()+" debt="+expectedCharge+" clip="+salvo.GetWeaponPrimaryClipCount())
    run.monarch={count=3,scaling=0,owned=[1,2,3,4,5,6,8,9]}
    run.builds.vanguard.encoreReady=false
    SoulTitanCore_SetNextAvailableTime(soul,4.0)
    FDNext_Check(OnWeaponPrimaryAttack_UpgradeCore(core,attack)==1 && run.monarch.owned.contains(7),"Later normal Core failed to grant missing ID 7")
    entity upgraded=player.GetOffhandWeapon(OFFHAND_RIGHT)
    print("[FD-NEXT] Later grant result mods="+EncodeJSON({items=upgraded.GetMods()})+" debt="+upgraded.GetWeaponChargeFraction()+" expected="+expectedCharge)
    FDNext_Check(upgraded.GetWeaponClassName()=="mp_titanweapon_shoulder_rockets" && upgraded.HasMod("upgradeCore_MissileRack_Vanguard") && fabs(upgraded.GetWeaponChargeFraction()-expectedCharge)<0.001,"Later tier-3 grant lost Missile Racks or spent missile charge")
    wait core.GetCoreDuration()+0.3
    print("[FD-NEXT] PASS later native ID-7 Core grant with other tier-3 selection, pre-owned upgrades, Missile Racks and retained charge")
    string progression=EncodeJSON(run.monarch)
    int seed=expect int(run.seed)
    run.builds.vanguard.encoreReady=true
    soul.SetShieldHealth(0)
    FDNext_Check(OnWeaponPrimaryAttack_UpgradeCore(core,attack)==1 && player.GetHealth()==1234 && soul.GetShieldHealth()==shieldMax/2,"Encore health/shield rule")
    wait core.GetCoreDuration()+0.3
    FDNext_Check(progression==EncodeJSON(run.monarch) && seed==run.seed && fabs(soul.GetNextCoreChargeAvailable()-3.0)<0.001,"Encore changed progression/random seed/charge")
    run.shared.augments.append("second_wind")
    FDRL_Apply(player)
    run.builds.vanguard.encoreReady=true
    soul.SetShieldHealth(0)
    FDNext_Check(OnWeaponPrimaryAttack_UpgradeCore(core,attack)==1 && soul.GetShieldHealth()==shieldMax && player.GetHealth()==1234,"Independent Second Wind full-shield effect changed")
    wait core.GetCoreDuration()+0.3
    print("[FD-NEXT] PASS Monarch: 12 native normal Cores, selected/later missiles, all nine upgrades, exhaustion shields, no healing/scaling, 100-percent spending, free half-shield Encore and independent Second Wind")
    SetConVarInt("fd_next_done",1)
}

entity function FDBalance_Target(entity player,vector offset,string ai)
{
    entity target
    if(ai=="titan") target=FDTitanTeam_CreateNPC("titan_atlas_tracker",player.GetOrigin()+offset,<0,180,0>,"Missile target",false)
    else
    {
        target=CreateNPCFromAISettings(ai,TEAM_IMC,player.GetOrigin()+offset,<0,180,0>)
        DispatchSpawn(target)
    }
    SetTeam(target,TEAM_IMC)
    target.EnableNPCFlag(NPC_IGNORE_ALL)
    target.SetMaxHealth(50000)
    target.SetHealth(50000)
    return target
}

void function FDBalance_Cast(entity player,string scenario,array<entity> targets,array<entity> guns)
{
    player.s.fdBalanceCastPassed <- false
    var run=FDRL_Run(player)
    entity primary=player.GetActiveWeapon()
    int ammo=primary.GetWeaponPrimaryClipCount()
    vector aimPoint=<0,0,0>
    foreach(entity target in targets) aimPoint+=target.GetWorldSpaceCenter()
    if(targets.len()) {aimPoint*=1.0/float(targets.len());player.SnapEyeAngles(VectorToAngles(aimPoint-player.EyePosition()))}
    else player.SnapEyeAngles(< -80,0,0>)
    wait 0.3
    int available=FDRL_MissileCapacity(FDRL_MissileDebt(run.shared))
    bool small=scenario=="npc_spectre_mortar" || scenario=="npc_drone_rocket"
    int desired=scenario=="partial-locks"?3:small?1:available
    array<entity> previous=GetProjectileArray()
    ServerToClientStringCommand(player,"fd_balance_cast 1 down")
    float deadline=Time()+2.0
    while(!("fdrlPaint" in player.s) && Time()<deadline) wait 0.01
    FDNext_Check("fdrlPaint" in player.s,"Power key did not start painting: "+scenario)
    table paint=expect table(player.s.fdrlPaint)
    bool fired=false
    if(scenario=="tap") wait 0.05
    else
    {
        deadline=Time()+(small?1.5:float(FDRL_BORROWED_MISSILE_COUNT)*FDRL_MISSILE_LOCK_TIME+3.0)
        while(Time()<deadline && "fdrlPaint" in player.s)
        {
            player.SnapEyeAngles(VectorToAngles(aimPoint-player.EyePosition()))
            FDNext_Check(player.GetActiveWeapon()==primary,"Painting changed the active weapon: "+scenario)
            int total=expect int(paint.total)
            if(scenario=="fire-gun" && !fired && total>=2) {ServerToClientStringCommand(player,"fd_balance_cast attack down");wait 0.8;ServerToClientStringCommand(player,"fd_balance_cast attack up");fired=true}
            if(small) FDNext_Check(total<=1,"A small target took more than one lock: "+scenario)
            else if(total>=desired && (scenario!="fire-gun" || fired)) break
            wait 0.02
        }
        int total=expect int(paint.total)
        print("[FD-NEXT] Borrowed paint scenario="+scenario+" locks="+total+" desired="+desired+" available="+available)
        FDNext_Check("fdrlPaint" in player.s && total>=desired && total<=available,"Borrowed painting did not reach "+desired+" locks: "+scenario)
        if(scenario=="two-targets")
        {
            int locked=0
            foreach(var entry in paint.entries) if(entry.locks>0) locked++
            FDNext_Check(locked==2,"Both Titans did not get borrowed locks")
        }
        if(scenario=="fire-gun") FDNext_Check(primary.GetWeaponPrimaryClipCount()<ammo,"Primary did not fire while painting")
    }
    ServerToClientStringCommand(player,"fd_balance_cast 1 up")
    deadline=Time()+2.0
    while(Time()<deadline && !("fdrlMissileVolley" in player.s)) wait 0.01
    FDNext_Check("fdrlMissileVolley" in player.s,"Release did not start a borrowed volley: "+scenario)
    int expected=scenario=="tap"?1:expect int(paint.total)
    array<entity> launched
    bool removed=false
    int shots=0
    deadline=Time()+6.0
    while(Time()<deadline)
    {
        foreach(entity gun in player.GetMainWeapons())
            if(gun.GetWeaponClassName()=="mp_titanweapon_fdrl_multi_missiles" && "fdrlMissileShots" in gun.s) shots=maxint(shots,expect int(gun.s.fdrlMissileShots))
        foreach(entity missile in GetProjectileArray())
            if(missile.GetOwner()==player && !previous.contains(missile) && !launched.contains(missile)) launched.append(missile)
        if(scenario=="target-loss" && !removed && shots>=3) {targets[0].Destroy();removed=true;print("[FD-NEXT] Removed stored target at shot="+shots)}
        FDNext_Check(player.GetActiveWeapon()==primary,"Borrowed volley changed the active weapon: "+scenario)
        if(!("fdrlMissileVolley" in player.s)) break
        wait 0.01
    }
    foreach(entity missile in GetProjectileArray())
        if(missile.GetOwner()==player && !previous.contains(missile) && !launched.contains(missile)) launched.append(missile)
    print("[FD-NEXT] Borrowed volley scenario="+scenario+" expected="+expected+" actual="+launched.len()+" shots="+shots)
    FDNext_Check(!("fdrlMissileVolley" in player.s),"Borrowed volley did not finish: "+scenario)
    FDNext_Check(launched.len()==expected,"Borrowed volley fired "+launched.len()+" rockets, expected "+expected+": "+scenario)
    if(scenario=="partial-locks") FDNext_Check(expected<FDRL_BORROWED_MISSILE_COUNT,"Partial locks fired a full volley")
    if(scenario=="target-loss") FDNext_Check(removed,"Target was not removed during the borrowed volley")
    foreach(entity gun in player.GetMainWeapons()) FDNext_Check(gun.GetWeaponClassName()!="mp_titanweapon_fdrl_multi_missiles","Missile carrier did not clean up")
    foreach(entity missile in launched) if(IsValid(missile)) missile.Destroy()
    player.s.fdBalanceCastPassed = true
}
#endif
