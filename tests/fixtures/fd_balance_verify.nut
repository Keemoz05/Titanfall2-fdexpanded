#if SERVER
void function FDBalance_Model()
{
    FDRL_MonarchTest()
    table capped=FDRL_NewRun()
    capped.shared.augments=["phase_dash","tether_trap","cluster_missile","fire_wall","ion_flight","legion_wall","energy_siphon","heat_shield","multi_missiles","salvage_drones","backup_xo16"]
    capped.shared.abilityKeys={phase_dash=18,tether_trap=3,cluster_missile=7}
    FDRL_SyncBuilds(capped)
    FDRL_Check(FDRL_BorrowedPowerCount(capped.shared)==9 && FDRL_ValidAbilityKeys(capped.shared),"Nine owned borrowed powers; passives/backups do not count")
    FDRL_Check(capped.shared.abilityKeys.phase_dash==1 && capped.shared.abilityKeys.multi_missiles==9,"Acquisition order replaces old gapped keys")
    FDRL_Check(!("ion_flight" in capped.builds.northstar.abilityKeys) && capped.builds.northstar.abilityKeys.legion_wall==5,"Incompatible power leaves no active-key gap")
    FDRL_Check(FDRL_BuyBlocked(capped,"arc_wave")!="" && !FDRL_OfferEligible(capped,"ion","arc_wave"),"Paid/free tenth borrowed power blocked")
    FDRL_Check(FDRL_BuyBlocked(capped,"core_guard")=="" && FDRL_OfferEligible(capped,"ion","movement_demon"),"Passive/Pilot choices remain available at nine")
    capped.retry <- FDRL_NewRetryRecord(0)
    capped.retry.paid=[{kind="augment",ref="tether_trap",cost=500}]
    FDRL_Check(FDRL_RetryRefundRun(capped)==500 && capped.shared.abilityKeys.cluster_missile==2 && FDRL_BuyBlocked(capped,"arc_wave")=="","Retry removes failed purchase and closes key gaps; ninth slot reopens")
    capped.shared.augments.append("arc_wave")
    capped.shared.augments.append("laser_shot")
    capped.shared.augments.append("tether_trap")
    capped.shared.augments.append("vortex_shield")
    FDRL_SyncBuilds(capped)
    FDRL_Check(FDRL_BorrowedPowerCount(capped.shared)==11 && FDRL_ValidAbilityKeys(capped.shared) && capped.shared.augments.contains("vortex_shield") && !("vortex_shield" in capped.shared.abilityKeys) && !capped.builds.ion.augments.contains("vortex_shield"),"Legacy over-cap ownership stays intact; only first nine powers are active")
    table run=FDRL_NewRun()
    run.shared.augments=["multi_missiles","backup_xo16"]
    FDRL_AssignAbilityKey(run.shared,"multi_missiles")
    FDRL_SyncBuilds(run)
    foreach(string type in FDRL_TYPES)
    {
        FDRL_Check(run.builds[type].augments.contains("multi_missiles")== (type!="vanguard"),"Missile compatibility: "+type)
        FDRL_Check(FDRL_CategoryStep(run.builds[type],"Firepower")== (type=="vanguard" ? 0 : 2),"Compatible missile count")
    }
    run.equipped="vanguard"
    FDRL_Check(FDRL_BuyBlocked(run,"multi_missiles")!="" && !FDRL_OfferEligible(FDRL_NewRun(),"vanguard","multi_missiles"),"Monarch cannot acquire missiles through paid/free pools")
    run.shared.powerReady.multi_missiles <- Time()+10.0
    run.shared.timers.missile_delay <- Time()+1.0
    FDRL_Check(FDRL_MissileCapacity(FDRL_MissileDebt(run.shared))==0,"Full volley has one-second delay before recharge")
    run.shared.powerReady.multi_missiles=Time()+3.7
    FDRL_Check(FDRL_MissileCapacity(FDRL_MissileDebt(run.shared))==7,"Partial volley retains seven missiles during delay")
    FDRL_Check(FDRL_MissileCapacity(0.0)==10 && FDRL_MissileCapacity(0.7)==3,"Ten-missile and partial capacity rounding")
    table legacy={count=10,scaling=7,owned=[1,2,3,4,5,6,7,8,9]}
    FDRL_Check(FDRL_MonarchSnapshotValid(legacy),"Supported old Monarch scaling record is readable")
    run.monarch=legacy
    int seed=expect int(run.seed)
    FDRL_Check(FDRL_MonarchAdvance(run,0)==0 && run.monarch.count==9 && run.monarch.scaling==0 && run.seed==seed,"Old tenth stat step disappears without a random roll")
    run.monarch={count=3,scaling=0,owned=[1,2,3,4,5,6,8,9]}
    FDRL_Check(FDRL_MonarchAdvance(run,0)==7 && run.monarch.owned.len()==9,"Later unowned upgrade roll can grant ID 7")
    run.monarch={count=0,scaling=0,owned=[]}
    foreach(int id in [2,4,7]) FDRL_MonarchAdvance(run,id)
    FDRL_Check(run.monarch.count==3 && run.monarch.owned.contains(7),"Selected third Core grants ID 7")
    print("[FD-BALANCE] PASS state: Monarch no stat step, selected/later missiles, compatibility, keys and partial recharge")

    vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    entity titan=FDTitanTeam_CreateNPC("titan_atlas_vanguard",origin,<0,0,0>,"Missile fixture")
    foreach(string variant in ["upgradeCore_Vanguard","upgradeCore_MissileRack_Vanguard"])
        foreach(int rank in [0,5])
        {
            titan.TakeOffhandWeapon(OFFHAND_RIGHT)
            array<string> mods=[variant,"fd_balance"]
            if(rank>0) mods.append("fdrl_cd_titan_"+rank)
            titan.GiveOffhandWeapon("mp_titanweapon_shoulder_rockets",OFFHAND_RIGHT,mods)
            entity weapon=titan.GetOffhandWeapon(OFFHAND_RIGHT)
            float scale=rank==0 ? 1.0 : 0.6
            FDRL_Check(fabs(weapon.GetWeaponSettingFloat(eWeaponVar.explosionradius)-180.0)<0.01,"Native tier-3 loaded MP radius")
            FDRL_Check(fabs(weapon.GetWeaponSettingFloat(eWeaponVar.charge_cooldown_time)-9.0*scale)<0.01 && fabs(weapon.GetWeaponSettingFloat(eWeaponVar.charge_cooldown_delay)-scale)<0.01,"Native tier-3 recharge/rank timing")
            FDRL_Check(fabs(weapon.GetWeaponSettingFloat(eWeaponVar.smart_ammo_targeting_time_min)-0.15)<0.001 && fabs(weapon.GetWeaponSettingFloat(eWeaponVar.smart_ammo_new_target_delay)-0.15)<0.001,"Native tier-3 acquisition timing")
            FDRL_Check(weapon.GetWeaponSettingInt(eWeaponVar.smart_ammo_max_targeted_burst)==(variant=="upgradeCore_Vanguard" ? 6 : 12),"Native six/twelve capacities retained")
        }
    titan.TakeOffhandWeapon(OFFHAND_RIGHT)
    foreach(int rank in [0,5])
    {
        foreach(entity old in titan.GetMainWeapons()) if(old.GetWeaponClassName()=="mp_titanweapon_fdrl_multi_missiles") titan.TakeWeaponNow(old.GetWeaponClassName())
        array<string> mods=["fdrl_addon","fd_balance"]
        if(rank>0) mods.append("fdrl_cd_titan_"+rank)
        titan.GiveWeapon("mp_titanweapon_fdrl_multi_missiles",mods)
        entity weapon=null
        foreach(entity gun in titan.GetMainWeapons()) if(gun.GetWeaponClassName()=="mp_titanweapon_fdrl_multi_missiles") weapon=gun
        FDRL_Check(weapon.GetWeaponSettingInt(eWeaponVar.smart_ammo_max_targeted_burst)==10 && fabs(weapon.GetWeaponSettingFloat(eWeaponVar.smart_ammo_target_max_locks_heavy)-10.0)<0.001 && fabs(weapon.GetWeaponSettingFloat(eWeaponVar.smart_ammo_target_max_locks_normal)-10.0)<0.001,"Borrowed total and per-target lock budgets are ten")
        FDRL_Check(fabs(weapon.GetWeaponSettingFloat(eWeaponVar.explosionradius)-180.0)<0.01 && fabs(weapon.GetWeaponSettingFloat(eWeaponVar.charge_cooldown_time)-(rank==0 ? 9.0 : 5.4))<0.01,"Borrowed MP radius and recharge basis")
    }
    foreach(float debt in [0.0,0.7])
    {
        foreach(entity old in titan.GetMainWeapons()) if(old.GetWeaponClassName()=="mp_titanweapon_fdrl_multi_missiles") titan.TakeWeaponNow(old.GetWeaponClassName())
        titan.GiveWeapon("mp_titanweapon_fdrl_multi_missiles",["fdrl_addon","fd_balance"])
        entity weapon=null
        foreach(entity gun in titan.GetMainWeapons()) if(gun.GetWeaponClassName()=="mp_titanweapon_fdrl_multi_missiles") weapon=gun
        weapon.SetWeaponChargeFractionForced(debt)
        array<entity> before=GetProjectileArray()
        WeaponPrimaryAttackParams attack
        attack.pos=origin+<0,0,600>
        attack.dir=<0,0,1>
        for(int i=0;i<12;i++)
        {
            attack.burstIndex=i
            OnWeaponPrimaryAttack_fdrl_missiles(weapon,attack)
        }
        int count=0
        foreach(entity missile in GetProjectileArray())
            if(!before.contains(missile) && missile.GetOwner()==titan) {count++;missile.Destroy()}
        FDRL_Check(count==(debt==0.0 ? 10 : 3) && fabs(weapon.GetWeaponChargeFraction()-1.0)<0.001,"Actual native no-lock projectiles obey full/partial charge budget: "+count)
        attack.burstIndex=0
        FDRL_Check(OnWeaponPrimaryAttack_fdrl_missiles(weapon,attack)==0,"A carrier cannot fire a second volley")
    }
    titan.Destroy()
    print("[FD-BALANCE] PASS native weapon data: radius, acquisition, rank timing, native 6/12, borrowed 10 and actual 10/3 no-lock projectiles")
}
#endif
