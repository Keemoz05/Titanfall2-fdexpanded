untyped
globalize_all_functions
void function FDArmyVerify_Init()
{
    AddCallback_EntitiesDidLoad(void function() { thread FDCommandKits_Run() })
}
void function FDCommandKits_Check(bool ok,string message)
{
    if(!ok) throw message
    print("[FD-ARMY] PASS "+message)
}
array<entity> function FDCommandKits_Traps(entity owner)
{
    array<entity> result
    foreach(entity projectile in GetProjectileArray())
        if(IsValid(projectile) && projectile.GetOwner()==owner && projectile.ProjectileGetWeaponClassName()=="mp_weapon_fd_command_tether") result.append(projectile)
    return result
}
void function FDCommandKits_Run()
{
    wait 2.0
    array<entity> created
    try
    {
        vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        if(!GetConVarBool("fd_army_nuke_only")) FDCommandKits_Other(origin,created)
        FDCommandKits_Nuclear(origin,created)
        print("[FD-ARMY] PASS finished")
    }
    catch(ex) { print("[FD-ARMY] FAIL "+ex) }
    foreach(entity body in created) if(IsValid(body)) body.Destroy()
    wait 0.5
    ServerCommand("quit")
}

void function FDCommandKits_Other(vector origin,array<entity> created)
{
    entity titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset("ion"),origin,<0,0,0>,"Kit test",false)
    created.append(titan)
    titan.EnableNPCFlag(NPC_IGNORE_ALL)
    titan.SetInvulnerable()
    int baseline=titan.GetMaxHealth()
    FDRL_CommandKitAttach(titan,"health")
    FDCommandKits_Check(titan.GetMaxHealth()==baseline*2,"Reinforced Chassis doubles max health")
    FDCommandKits_Check(!FDRL_CommandNuke(titan),"A Titan with another Kit cannot self destruct")
    waitthread FDCommandKits_Smoke(titan)
    titan.SetHealth(int(titan.GetMaxHealth()*0.4))
    int damaged=titan.GetHealth()
    FDRL_CommandKitAttach(titan,"health",false)
    FDCommandKits_Check(titan.GetMaxHealth()==baseline*2 && titan.GetHealth()==damaged,"restored health Kit does not multiply or heal again")
    titan.s.fdrlCommandKit="core"
    FDCommandKits_Check(FDRL_TitanAI_CoreGain(titan)==7.5,"Core Kit increases native 5x gain by 50 percent")
    titan.Destroy()
    titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset("legion"),origin,<0,0,0>,"Smart Core test",false)
    created.append(titan)
    FDCommandKits_SmartCore(titan)
    titan.Destroy()
    titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset("ion"),origin,<0,0,0>,"Arc test",false)
    created.append(titan)
    titan.EnableNPCFlag(NPC_IGNORE_ALL)
    titan.SetInvulnerable()
    entity enemy=CreateNPCTitan("titan_atlas_tracker",TEAM_IMC,origin+<250,0,0>,<0,180,0>)
    created.append(enemy)
    DispatchSpawn(enemy)
    TakeAllWeapons(enemy)
    enemy.EnableNPCFlag(NPC_IGNORE_ALL)
    enemy.SetMaxHealth(100000)
    enemy.SetHealth(100000)
    enemy.GetTitanSoul().SetShieldHealth(0)
    titan.Freeze()
    enemy.Freeze()
    enemy.SetOrigin(titan.GetOrigin()+<300,0,0>)
    wait 0.5
    int before=enemy.GetHealth()
    FDRL_CommandKitAttach(titan,"arc")
    wait 1.2
    print("[FD-ARMY] Arc probe HP="+enemy.GetHealth()+" before="+before+" distance="+Distance(titan.GetOrigin(),enemy.GetOrigin())+" visible="+titan.CanSee(enemy)+" alive="+IsAlive(titan)+" cleanup="+FDRL_IsCleanup())
    FDCommandKits_Check(enemy.GetHealth()<before,"Arc Field deals actual enemy Titan damage")
    entity field=expect entity(titan.s.fdrlArcField)
    FDCommandKits_Check(IsValid(field) && field.GetParent()==titan,"Arc Field is attached to the equipped Titan")
    wait 31.0
    FDCommandKits_Check(IsValid(field) && field.GetParent()==titan && enemy.GetHealth()<before-150,"Arc Field persists past the one-shot lifetime")
    before=enemy.GetHealth()
    wait 1.0
    FDCommandKits_Check(enemy.GetHealth()<before,"Arc Field still deals damage after 30 seconds")
    enemy.Destroy()
    titan.Destroy()
    wait 0.1
    FDCommandKits_Check(!IsValid(field),"Arc Field cleans up when its Titan is removed")
    foreach(string type in ["ion","northstar"])
    {
        titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset(type),origin,<0,0,0>,"Tether test",false)
        created.append(titan)
        titan.EnableNPCFlag(NPC_IGNORE_ALL)
        titan.SetInvulnerable()
        entity primary=titan.GetActiveWeapon()
        entity special=titan.GetOffhandWeapon(OFFHAND_LEFT)
        int ammo=special.GetWeaponPrimaryClipCount()
        FDRL_CommandKitAttach(titan,"tether",true,0.0)
        float deadline=Time()+8.0
        while(FDCommandKits_Traps(titan).len()==0 && Time()<deadline) wait 0.1
        array<entity> traps=FDCommandKits_Traps(titan)
        FDCommandKits_Check(traps.len()==1,"Tether Kit creates a native trap for "+type)
        FDCommandKits_Check(titan.GetActiveWeapon()==primary && titan.GetOffhandWeapon(OFFHAND_LEFT)==special && special.GetWeaponPrimaryClipCount()==ammo,"Tether Kit keeps native weapons and ammo for "+type)
        float cooldown=FDRL_CommandKitRemaining(titan)
        FDCommandKits_Check(cooldown>11.0 && cooldown<=12.0,"Tether Kit uses a 12-second cooldown")
        // Observe real cooldowns and planting on Ion. The Northstar check
        // advances only the cooldown to verify native and kit weapons coexist.
        for(int expected=2;expected<=5;expected++)
        {
            titan.SetAngles(<0,(expected-1)*72,0>)
            if(type=="northstar") titan.s.fdrlKitReady=Time()
            deadline=Time()+14.0
            while(FDCommandKits_Traps(titan).len()<expected && Time()<deadline) wait 0.1
            FDCommandKits_Check(FDCommandKits_Traps(titan).len()==expected,"Tether Kit kept "+expected+" traps for "+type)
        }
        traps=FDCommandKits_Traps(titan)
        titan.s.fdrlKitReady=Time()
        wait 0.7
        FDCommandKits_Check(FDCommandKits_Traps(titan).len()==5,"Tether Kit rejects a sixth active trap for "+type)
        titan.Destroy()
        wait 0.1
        foreach(entity trap in traps) FDCommandKits_Check(!IsValid(trap),"Tether Kit removes traps with its body")
    }
}

void function FDCommandKits_Nuclear(vector origin,array<entity> created)
{
    entity titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset("ion"),origin,<0,0,0>,"Nuclear Ejection test",false)
    created.append(titan)
    entity ally=CreateSoldier(TEAM_MILITIA,origin+<0,160,0>,<0,0,0>)
    DispatchSpawn(ally)
    created.append(ally)
    ally.EnableNPCFlag(NPC_IGNORE_ALL)
    ally.Freeze()
    ally.SetOrigin(origin+<0,160,0>)
    entity allyTitan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset("ion"),origin+<0,-230,0>,<0,0,0>,"Ally blast test",false)
    created.append(allyTitan)
    allyTitan.EnableNPCFlag(NPC_IGNORE_ALL)
    allyTitan.Freeze()
    allyTitan.SetOrigin(origin+<0,-230,0>)
    int allyHealth=ally.GetHealth()
    int allyTitanHealth=allyTitan.GetHealth()
    entity allySoul=allyTitan.GetTitanSoul()
    allySoul.SetShieldHealth(allySoul.GetShieldHealthMax())
    int allyShields=allySoul.GetShieldHealth()
    HarvesterStruct objective=SpawnHarvester(origin+< -340,0,0>,<0,0,0>,25000,6000,TEAM_MILITIA)
    created.extend([objective.harvester,objective.rings])
    objective.harvester.SetTakeDamageType(DAMAGE_EVENTS_ONLY)
    entity enemy=CreateNPCTitan("titan_atlas_tracker",TEAM_IMC,origin+<240,0,0>,<0,180,0>)
    DispatchSpawn(enemy)
    created.append(enemy)
    enemy.EnableNPCFlag(NPC_IGNORE_ALL)
    enemy.Freeze()
    enemy.SetOrigin(origin+<240,0,0>)
    enemy.SetMaxHealth(70000)
    enemy.SetHealth(70000)
    enemy.GetTitanSoul().SetShieldHealth(0)
    FDRL_CommandKitAttach(titan,"nuke")
    wait 0.3
    int harvesterHealth=objective.harvester.GetHealth()
    int harvesterShields=objective.harvester.GetShieldHealth()
    FDCommandKits_Check(NPC_GetNuclearPayload(titan)==0 && FDRL_CommandNukeReady(titan),"Nuclear Ejection waits for the remote order")
    FDCommandKits_Check(FDRL_CommandNuke(titan) && !FDRL_CommandNuke(titan),"Nuclear Ejection accepts exactly one order")
    float deadline=Time()+12.0
    while(IsValid(titan) && IsAlive(titan) && Time()<deadline) wait 0.1
    FDCommandKits_Check(!IsValid(titan) || !IsAlive(titan),"Native nuclear ejection destroys the friendly Titan")
    wait 1.8
    print("[FD-ARMY] blast health: ally="+ally.GetHealth()+"/"+allyHealth+
        " titan="+allyTitan.GetHealth()+"/"+allyTitanHealth+
        " shield="+allySoul.GetShieldHealth()+"/"+allyShields+" enemy="+enemy.GetHealth())
    FDCommandKits_Check(IsValid(ally) && IsAlive(ally) && ally.GetHealth()==allyHealth && IsValid(allyTitan) &&
        IsAlive(allyTitan) && allyTitan.GetHealth()==allyTitanHealth && allySoul.GetShieldHealth()==allyShields,
        "All blast pulses preserve allied infantry health and Titan health and shields")
    FDCommandKits_Check(IsValid(enemy) && enemy.GetHealth()<70000,"Friendly nuclear ejection still damages enemies")
    FDCommandKits_Check(IsValid(objective.harvester) && objective.harvester.GetHealth()==harvesterHealth &&
        objective.harvester.GetShieldHealth()==harvesterShields,"Nuclear blast spares the Harvester's health and shields")
    FDCommandKits_Check(FDTitanTeam_RespawnDeadline(false,-1.0,100.0)==130.0,"Replacement wait remains 30 seconds")
}

void function FDCommandKits_SmartCore(entity titan)
{
    entity gun=titan.GetMainWeapons()[0]
    entity soul=titan.GetTitanSoul()
    FDRL_EvolutionMod(gun,"Smart_Core",true)
    FDRL_EvolutionMod(gun,"fd_evo_shotgun",true)
    gun.SetWeaponPrimaryClipCount(25)
    int clip=gun.GetWeaponPrimaryClipCount()
    float finish=Time()+5.0
    soul.SetCoreChargeExpireTime(finish)
    WeaponPrimaryAttackParams attack
    attack.pos=titan.GetOrigin()+<0,0,96>
    attack.dir=<0,0,1>
    var fired=OnWeaponPrimaryAttack_titanweapon_predator_cannon(gun,attack)
    FDCommandKits_Check(fired==1 && fabs(soul.GetCoreChargeExpireTime()-(finish-2.0))<0.05 && gun.GetWeaponPrimaryClipCount()==clip,
        "Smart Core shotgun spends exactly two seconds and preserves the magazine")
    soul.SetCoreChargeExpireTime(Time()+1.9)
    FDCommandKits_Check(OnWeaponPrimaryAttack_titanweapon_predator_cannon(gun,attack)==0,"Smart Core rejects a blast with less than two seconds left")
}

void function FDCommandKits_Smoke(entity titan)
{
    entity soul=titan.GetTitanSoul()
    titan.GiveOffhandWeapon("mp_titanability_electric_smoke",OFFHAND_INVENTORY)
    entity weapon=titan.GetOffhandWeapon(OFFHAND_INVENTORY)
    FDCommandKits_Check(IsValid(weapon),"Electric Smoke test weapon")
    titan.Freeze()
    soul.SetShieldHealth(0)
    titan.s.fdrlDamageContext <- {run={builds={ion={augments=["recharging_smoke"]}}},type="ion",pilot=false}
    SmokescreenStruct smoke
    smoke.attacker=titan
    smoke.inflictor=titan
    smoke.ownerTeam=titan.GetTeam()
    smoke.origin=titan.GetOrigin()+<0,0,60>
    smoke.weaponOrProjectile=weapon
    smoke.fxOffsets=[<0,0,0>]
    smoke.dpsPilot=45
    smoke.dpsTitan=450
    smoke.lifetime=2.0
    Smokescreen(smoke)
    FDCommandKits_Check(smoke.dpsPilot==90 && smoke.dpsTitan==1350,"Recharging Smoke applies Maelstrom damage once")
    wait 1.1
    int gained=soul.GetShieldHealth()
    FDCommandKits_Check(gained>=int(soul.GetShieldHealthMax()*0.075) && gained<=int(soul.GetShieldHealthMax()*0.125),"Recharging Smoke restores about 10 percent per second inside the cloud")
    vector origin=titan.GetOrigin()
    titan.SetOrigin(origin+<0,0,425>)
    wait 0.5
    FDCommandKits_Check(soul.GetShieldHealth()==gained,"Recharging Smoke stops outside the cloud")
    delete titan.s.fdrlDamageContext
    titan.TakeOffhandWeapon(OFFHAND_INVENTORY)
    titan.SetOrigin(origin)
    titan.Unfreeze()
}
