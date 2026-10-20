untyped
globalize_all_functions

#if CLIENT
void function FDBalance_ClientInit()
{
    if(!["balance","missile-volley"].contains(GetConVarString("fd_next_mode"))) return
    AddServerToClientStringCommandCallback("fd_balance_cast",void function(array<string> args)
    {
        if(args.len()==2) GetLocalClientPlayer().ClientCommand("fd_ability "+args[0]+(args[1]=="up" ? " up" : ""))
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
    foreach(entity gun in guns) gun.SetWeaponPrimaryClipCount(2)
    entity right=player.GetOffhandWeapon(OFFHAND_RIGHT)
    string rightName=IsValid(right) ? right.GetWeaponClassName() : ""
    player.SnapEyeAngles(< -80,0,0>)
    wait 0.3
    waitthread FDBalance_Cast(player,10,null)
    FDNext_Check(player.s.fdBalanceCastPassed,"Native no-lock child check did not finish")
    foreach(entity gun in guns) FDNext_Check(IsValid(gun) && player.GetMainWeapons().contains(gun) && gun.GetWeaponPrimaryClipCount()==2,"Missile carrier lost a gun or changed ammo")
    FDNext_Check(rightName=="" || player.GetOffhandWeapon(OFFHAND_RIGHT).GetWeaponClassName()==rightName,"Missile carrier replaced native ordnance")
    FDNext_Check(run.shared.powerReady.multi_missiles>Time(),"Missile use did not start independent recharge")
    print("[FD-NEXT] PASS missiles: native client input, full no-lock volley, three exact guns/ammo, native ordnance and cooldown")

    // A real hostile Titan verifies the native SmartAmmo acquisition path.
    vector targetOrigin=player.GetOrigin()+<1100,0,0>
    entity target=FDTitanTeam_CreateNPC("titan_atlas_tracker",targetOrigin,<0,180,0>,"Missile lock target",false)
    SetTeam(target,TEAM_IMC)
    target.EnableNPCFlag(NPC_IGNORE_ALL)
    target.SetMaxHealth(50000)
    target.SetHealth(50000)
    player.SnapEyeAngles(VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition()))
    run.shared.powerReady.multi_missiles=Time()
    run.shared.timers.missile_delay <- Time()
    wait 0.3
    waitthread FDBalance_Cast(player,10,target)
    FDNext_Check(player.s.fdBalanceCastPassed,"Native lock child check did not finish")
    target.Destroy()
    target=FDTitanTeam_CreateNPC("titan_atlas_tracker",targetOrigin,<0,180,0>,"Partial missile lock target",false)
    SetTeam(target,TEAM_IMC)
    target.EnableNPCFlag(NPC_IGNORE_ALL)
    target.SetMaxHealth(50000)
    target.SetHealth(50000)
    player.SnapEyeAngles(VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition()))
    wait 0.3
    run.shared.powerReady.multi_missiles=Time()
    run.shared.timers.missile_delay=Time()
    waitthread FDBalance_Cast(player,3,target)
    FDNext_Check(player.s.fdBalanceCastPassed,"Partial-lock child check did not finish")
    print("[FD-NEXT] PASS missiles: releasing partial locks fires an incomplete volley and keeps unused charge")
    target.Destroy()
    print("[FD-NEXT] PASS missiles: native ten-lock single-target volley")

    target=FDTitanTeam_CreateNPC("titan_atlas_tracker",targetOrigin,<0,180,0>,"Disappearing missile target",false)
    SetTeam(target,TEAM_IMC)
    target.EnableNPCFlag(NPC_IGNORE_ALL)
    target.SetMaxHealth(50000)
    target.SetHealth(50000)
    target.s.fdBalanceInvalidate <- true
    player.SnapEyeAngles(VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition()))
    run.shared.powerReady.multi_missiles=Time()
    run.shared.timers.missile_delay=Time()
    waitthread FDBalance_Cast(player,10,target)
    FDNext_Check(player.s.fdBalanceCastPassed,"Target-loss child check did not finish")
    print("[FD-NEXT] PASS missiles: target removed after third shot; all ten actual projectiles still launch")

    foreach(string ai in ["npc_spectre_mortar","npc_drone_rocket"])
    {
        target=CreateNPCFromAISettings(ai,TEAM_IMC,targetOrigin+(ai=="npc_drone_rocket" ? <0,0,250> : <0,0,0>),<0,180,0>)
        DispatchSpawn(target)
        target.EnableNPCFlag(NPC_IGNORE_ALL)
        target.SetMaxHealth(50000)
        target.SetHealth(50000)
        player.SnapEyeAngles(VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition()))
        run.shared.powerReady.multi_missiles=Time()
        run.shared.timers.missile_delay=Time()
        wait 0.3
        waitthread FDBalance_Cast(player,10,target)
        FDNext_Check(player.s.fdBalanceCastPassed,"Infantry/drone lock child check did not finish")
        print("[FD-NEXT] PASS native hostile missile locks and full volley: "+ai+" class="+target.GetClassName())
        target.Destroy()
    }

    array<entity> group
    foreach(float side in [-80.0,80.0])
    {
        entity enemy=CreateNPCFromAISettings("npc_spectre_mortar",TEAM_IMC,targetOrigin+<0,side,0>,<0,180,0>)
        DispatchSpawn(enemy)
        enemy.EnableNPCFlag(NPC_IGNORE_ALL)
        enemy.SetMaxHealth(50000)
        enemy.SetHealth(50000)
        group.append(enemy)
    }
    group[0].s.fdBalanceSecond <- group[1]
    player.SnapEyeAngles(VectorToAngles(group[0].GetWorldSpaceCenter()-player.EyePosition()))
    run.shared.powerReady.multi_missiles=Time()
    run.shared.timers.missile_delay=Time()
    waitthread FDBalance_Cast(player,10,group[0])
    FDNext_Check(player.s.fdBalanceCastPassed,"Multi-target child check did not finish")
    foreach(entity enemy in group) enemy.Destroy()
    print("[FD-NEXT] PASS missiles: two native locked targets share ten total missiles")

    run.shared.powerReady.multi_missiles=Time()+7.3
    run.shared.timers.missile_delay=Time()+1.0
    player.SnapEyeAngles(< -80,0,0>)
    waitthread FDBalance_Cast(player,-1,null)
    FDNext_Check(player.s.fdBalanceCastPassed,"Partial-charge child check did not finish")
    print("[FD-NEXT] PASS missiles: partial charge can fire before full recharge without exceeding available budget")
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

void function FDBalance_Cast(entity player,int expected,entity target)
{
    player.s.fdBalanceCastPassed <- false
    ServerToClientStringCommand(player,"fd_balance_cast 1 down")
    entity weapon=null
    float deadline=Time()+2.0
    while(Time()<deadline)
    {
        foreach(entity gun in player.GetMainWeapons()) if(gun.GetWeaponClassName()=="mp_titanweapon_fdrl_multi_missiles") weapon=gun
        if(IsValid(weapon)) break
        wait 0.01
    }
    FDNext_Check(IsValid(weapon),"Missile carrier was not equipped")
    if(IsValid(target))
    {
        float locks=0.0
        array<entity> targets=[target]
        if("fdBalanceSecond" in target.s) targets.append(expect entity(target.s.fdBalanceSecond))
        int distinct=0
        int look=0
        float nextLook=Time()+0.35
        deadline=Time()+6.0
        while(Time()<deadline)
        {
            locks=0.0
            distinct=0
            if(targets.len()==1)
                player.SnapEyeAngles(VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition()))
            if(targets.len()>1 && Time()>=nextLook)
            {
                look=(look+1)%targets.len()
                player.SnapEyeAngles(VectorToAngles(targets[look].GetWorldSpaceCenter()-player.EyePosition()))
                nextLook=Time()+0.35
            }
            if(weapon.SmartAmmo_IsEnabled())
                foreach(var mark in weapon.SmartAmmo_GetTargets()) if(targets.contains(expect entity(mark.ent)) && mark.fraction>=1.0) {locks+=floor(mark.fraction);distinct++}
            if(locks>=float(expected) && distinct==targets.len()) break
            wait 0.05
        }
        print("[FD-NEXT] Missile native locks="+locks+" enabled="+weapon.SmartAmmo_IsEnabled()+" active="+player.GetActiveWeapon())
        FDNext_Check(locks>=float(expected) && distinct==targets.len(),"Native carrier failed to acquire requested locks")
    }
    else wait 0.8
    bool invalidate=IsValid(target) && "fdBalanceInvalidate" in target.s
    array<entity> projectiles
    array<entity> previousProjectiles=GetProjectileArray()
    ServerToClientStringCommand(player,"fd_balance_cast 1 up")
    deadline=Time()+5.0
    int shots=0
    int budget=0
    while(IsValid(weapon) && Time()<deadline)
    {
        if("fdrlMissileShots" in weapon.s) shots=maxint(shots,expect int(weapon.s.fdrlMissileShots))
        if("fdrlMissileBudget" in weapon.s) budget=expect int(weapon.s.fdrlMissileBudget)
        foreach(entity missile in GetProjectileArray())
            if(missile.GetOwner()==player && !previousProjectiles.contains(missile) && !projectiles.contains(missile)) projectiles.append(missile)
        if(invalidate && shots>=3 && IsValid(target)) {target.Destroy();print("[FD-NEXT] Removed stored target at shot="+shots)}
        wait 0.01
    }
    // Client command delivery can acquire another lock before release arrives.
    // Verify a genuine partial volley, not a fixed lock count at an earlier sample.
    FDNext_Check(expected<0 ? shots>0 && shots<10 && shots==budget : expected==3 ? shots>=3 && shots<10 : shots==expected,"Native client volley expected "+expected+" missiles; fired="+shots+" budget="+budget)
    if(invalidate) FDNext_Check(projectiles.len()==10,"Invalid-target volley did not launch ten actual projectiles: "+projectiles.len())
    print("[FD-NEXT] Native volley shots="+shots+" capacity="+budget)
    FDNext_Check(!IsValid(weapon),"Missile carrier did not clean up")
    player.s.fdBalanceCastPassed = true
}
#endif
