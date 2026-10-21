untyped
globalize_all_functions

#if CLIENT
void function FDMonarchMissiles_ClientInit()
{
    if(GetConVarString("fd_next_mode")!="monarch-missiles") return
    AddServerToClientStringCommandCallback("fd_monarch_missile_input",void function(array<string> args)
    {
        if(args.len()==1) thread FDMonarchMissiles_Input(args[0])
    })
}

void function FDMonarchMissiles_Input(string action)
{
    if(action=="down")
    {
        float until=Time()+0.4
        while(Time()<until) {RunUIScript("FDAbility_CloseMenus");wait 0.02}
    }
    print("[FD-NEXT] Monarch native input="+action+" menu="+clGlobal.isMenuOpen)
    GetLocalClientPlayer().ClientCommand(action=="down"?"+offhand0":"-offhand0")
}
#endif

#if SERVER
void function FDNext_MonarchMissiles(entity player)
{
    GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
    vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist("vanguard"),origin,<0,0,0>)
    DispatchSpawn(npc)
    PilotBecomesTitan(player,npc)
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    foreach(entity ally in GetNPCArrayOfTeam(TEAM_MILITIA))
        if(ally.IsTitan() && ally.GetTitanSoul()!=player.GetTitanSoul()) ally.Destroy()
    var run=FDRL_Run(player)
    run.shared.augments=[]
    foreach(int capacity in [6,12])
    {
        run.monarch={count=3,owned=capacity==6?[7]:[2,7],scaling=0}
        player.TakeOffhandWeapon(OFFHAND_RIGHT)
        player.GiveOffhandWeapon("mp_titanweapon_shoulder_rockets",OFFHAND_RIGHT,[capacity==6?"upgradeCore_Vanguard":"upgradeCore_MissileRack_Vanguard","fd_balance"])
        FDRL_Apply(player)
        entity weapon=player.GetOffhandWeapon(OFFHAND_RIGHT)
        FDNext_Check(weapon.GetWeaponSettingInt(eWeaponVar.smart_ammo_max_targeted_burst)==capacity,"Monarch native capacity changed")
        foreach(string scenario in ["alive","repeat","turn-away","target-loss","partial-locks","partial-charge","no-lock"])
        {
            waitthread FDMonarchMissiles_Cast(player,weapon,capacity,scenario)
            FDNext_Check("fdMonarchMissilePassed" in player.s && player.s.fdMonarchMissilePassed,"Monarch native cast did not finish: "+scenario)
        }
    }
    FDNext_Check(FDRL_RunStorageAvailable(),"Monarch missile fix disabled saving")
    print("[FD-NEXT] PASS Monarch native six/twelve actual volleys: surviving/repeated/turn-away/lost targets, partial locks/charge, no-lock fallback and persistent offhand; saving enabled")
    SetConVarInt("fd_next_done",1)
}

void function FDMonarchMissiles_Cast(entity player,entity weapon,int capacity,string scenario)
{
    player.s.fdMonarchMissilePassed <- false
    weapon.SetWeaponChargeFractionForced(scenario=="partial-charge"?0.5:0.0)
    weapon.s.fdrlNativeMissileShots <- 0
    entity primary=player.GetActiveWeapon()
    int ammo=primary.GetWeaponPrimaryClipCount()
    entity target=null
    bool locked=!["partial-charge","no-lock"].contains(scenario)
    if(locked)
    {
        target=FDTitanTeam_CreateNPC("titan_atlas_tracker",player.GetOrigin()+<1100,0,0>,<0,180,0>,"Monarch volley target",false)
        SetTeam(target,TEAM_IMC)
        target.EnableNPCFlag(NPC_IGNORE_ALL)
        target.SetMaxHealth(500000)
        target.SetHealth(500000)
        player.SnapEyeAngles(VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition()))
    }
    else player.SnapEyeAngles(< -80,0,0>)
    wait 0.3
    array<entity> previous=GetProjectileArray()
    array<entity> launched
    ServerToClientStringCommand(player,"fd_monarch_missile_input down")
    int locks=0
    float deadline=Time()+7.0
    if(locked)
    {
        int desired=scenario=="partial-locks"?2:capacity
        while(Time()<deadline)
        {
            player.SnapEyeAngles(VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition()))
            locks=0
            if(weapon.SmartAmmo_IsEnabled()) foreach(var mark in weapon.SmartAmmo_GetTargets())
                if(mark.ent==target && mark.fraction>=1.0) locks+=int(floor(expect float(mark.fraction)))
            if(locks>=desired) break
            wait 0.01
        }
        print("[FD-NEXT] Monarch native acquired="+locks+" capacity="+capacity+" scenario="+scenario+" enabled="+weapon.SmartAmmo_IsEnabled()+" ready="+weapon.IsReadyToFire()+" debt="+weapon.GetWeaponChargeFraction())
        FDNext_Check(locks>=desired,"Native Monarch offhand failed to acquire locks")
    }
    else wait 1.0
    ServerToClientStringCommand(player,"fd_monarch_missile_input up")
    deadline=Time()+3.0
    bool changed=false
    while(Time()<deadline)
    {
        foreach(entity missile in GetProjectileArray())
            if(missile.GetOwner()==player && !previous.contains(missile) && !launched.contains(missile)) launched.append(missile)
        if(!changed && weapon.s.fdrlNativeMissileShots>=2)
        {
            if(scenario=="target-loss") {target.Destroy();changed=true}
            if(scenario=="turn-away") {player.SnapEyeAngles(< -80,180,0>);changed=true}
        }
        wait 0.01
    }
    int shots=expect int(weapon.s.fdrlNativeMissileShots)
    int budget="fdrlNativeMissileBudget" in weapon.s?expect int(weapon.s.fdrlNativeMissileBudget):0
    bool partial=scenario=="partial-locks"
    bool partialCharge=scenario=="partial-charge"
    print("[FD-NEXT] Monarch native volley capacity="+capacity+" scenario="+scenario+" locks="+locks+" shots="+shots+" budget="+budget+" actualProjectiles="+launched.len()+" debt="+weapon.GetWeaponChargeFraction())
    FDNext_Check(partial || partialCharge?shots>=(partial?2:1) && shots<capacity && shots==budget:shots==capacity && budget==capacity,"Native Monarch volley was shortened or exceeded available charge")
    FDNext_Check(launched.len()==shots,"Native Monarch callback count differs from actual projectiles")
    FDNext_Check(weapon.GetBurstFireShotsPending()==0,"Completed Monarch volley left pending shots")
    if(!partial && !partialCharge) FDNext_Check(weapon.GetWeaponChargeFraction()<0.99,"Completed Monarch volley did not start recharge")
    if(locked && scenario!="target-loss") FDNext_Check(IsValid(target) && IsAlive(target),"Surviving-target fixture died")
    if(scenario=="target-loss" || scenario=="turn-away") FDNext_Check(changed,"Target/aim change did not occur during volley")
    if(partial) FDNext_Check(weapon.GetWeaponChargeFraction()<0.99,"Partial locks spent a full charge")
    FDNext_Check(player.GetOffhandWeapon(OFFHAND_RIGHT)==weapon && player.GetActiveWeapon()==primary && primary.GetWeaponPrimaryClipCount()==ammo,"Monarch offhand or primary/ammo changed")
    foreach(entity missile in launched) if(IsValid(missile)) missile.Destroy()
    if(IsValid(target)) target.Destroy()
    print("[FD-NEXT] PASS Monarch native "+scenario+" capacity="+capacity+" actual="+launched.len())
    player.s.fdMonarchMissilePassed=true
}
#endif
