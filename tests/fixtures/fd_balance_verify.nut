#if SERVER
void function FDBalance_Model()
{
    FDRL_MonarchTest()
    table capped=FDRL_NewRun()
    capped.shared.augments=["phase_dash","tether_trap","cluster_missile","fire_wall","ion_flight","legion_wall","energy_siphon","heat_shield","multi_missiles","shield_breaker","backup_xo16"]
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
    // Expedition pool: 12 rockets, 30s from empty after a 2s delay.
    run.shared.powerReady.multi_missiles <- Time()+32.0
    run.shared.timers.missile_delay <- Time()+2.0
    FDRL_Check(FDRL_MissileCapacity(FDRL_MissileDebt(run.shared))==0,"Empty pool waits two seconds before refilling")
    run.shared.powerReady.multi_missiles=Time()+17.0
    FDRL_Check(FDRL_MissileCapacity(FDRL_MissileDebt(run.shared))==6,"Half-spent pool keeps six rockets during the delay")
    FDRL_Check(FDRL_MissileCapacity(0.0)==12 && FDRL_MissileCapacity(0.7)==3 && FDRL_MissileCapacity(0.0,FDRL_MISSILE_RACK_COUNT)==18,"Twelve/eighteen rocket pools and partial rounding")
    table order={entries=[{name="a",locks=3},{name="b",locks=1},{name="c",locks=0}]}
    string sequence=""
    foreach(var shot in FDRL_MissileVolleyOrder(order)) sequence+=expect string(shot.name)
    FDRL_Check(sequence=="abaa","Volley spreads rockets across locked targets first: "+sequence)
    table legacy={count=10,scaling=7,owned=[1,2,3,4,5,6,7,8,9]}
    FDRL_Check(FDRL_MonarchSnapshotValid(legacy),"Supported old Monarch scaling record is readable")
    run.monarch=legacy
    int seed=expect int(run.seed)
    FDRL_Check(FDRL_MonarchAdvance(run,0)==0 && run.monarch.count==9 && run.monarch.scaling==0 && run.seed==seed,"Old tenth stat step disappears without a random roll")
    run.monarch={count=3,scaling=0,owned=[1,2,3,4,5,6,8,9]}
    FDRL_Check(FDRL_MonarchAdvance(run,0)==0 && run.monarch.owned.len()==8,"Later Cores keep the three-upgrade rule and roll nothing")
    run.monarch={count=0,scaling=0,owned=[]}
    foreach(int id in [2,4,7]) FDRL_MonarchAdvance(run,id)
    FDRL_Check(run.monarch.count==3 && run.monarch.owned.contains(7),"Selected third Core grants ID 7")
    print("[FD-BALANCE] PASS state: Monarch no stat step, selected/later missiles, compatibility, keys and partial recharge")

    vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    entity titan=FDTitanTeam_CreateNPC("titan_atlas_vanguard",origin,<0,0,0>,"Missile fixture")
    foreach(string variant in ["upgradeCore_Vanguard","upgradeCore_MissileRack_Vanguard"])
    {
        titan.TakeOffhandWeapon(OFFHAND_RIGHT)
        titan.GiveOffhandWeapon("mp_titanweapon_shoulder_rockets",OFFHAND_RIGHT,[variant,"fd_balance"])
        entity weapon=titan.GetOffhandWeapon(OFFHAND_RIGHT)
        FDRL_Check(fabs(weapon.GetWeaponSettingFloat(eWeaponVar.explosionradius)-120.0)<0.01,"Native tier-3 base-game radius")
        FDRL_Check(FDRL_MissileCount(weapon)==(variant=="upgradeCore_Vanguard" ? 12 : 18),"Monarch pool is 12, or 18 with Missile Racks")
        // Auto-Titans keep the native weapon; only a piloted FD Monarch paints.
        FDRL_Check(!FDRL_IsMonarchMissilePlayer(weapon) && OnWeaponAttemptOffhandSwitch_fdrl_monarch_missiles(weapon)==OnWeaponAttemptOffhandSwitch_titanweapon_shoulder_rockets(weapon),"NPC Monarch keeps native missile switching")
    }
    titan.TakeOffhandWeapon(OFFHAND_RIGHT)
    foreach(entity old in titan.GetMainWeapons()) if(old.GetWeaponClassName()=="mp_titanweapon_fdrl_multi_missiles") titan.TakeWeaponNow(old.GetWeaponClassName())
    titan.GiveWeapon("mp_titanweapon_fdrl_multi_missiles",["fdrl_addon","fd_balance"])
    entity carrier=null
    foreach(entity gun in titan.GetMainWeapons()) if(gun.GetWeaponClassName()=="mp_titanweapon_fdrl_multi_missiles") carrier=gun
    FDRL_Check(fabs(carrier.GetWeaponSettingFloat(eWeaponVar.explosionradius)-120.0)<0.01,"Borrowed base-game radius")
    array<entity> before=GetProjectileArray()
    WeaponPrimaryAttackParams attack
    attack.pos=origin+<0,0,600>
    attack.dir=<0,0,1>
    attack.burstIndex=0
    FDRL_Check(OnWeaponPrimaryAttack_fdrl_missiles(carrier,attack)==0 && !OnWeaponChargeBegin_fdrl_missiles(carrier),"Borrowed carrier cannot fire through input")
    int count=0
    foreach(entity missile in GetProjectileArray()) if(!before.contains(missile) && missile.GetOwner()==titan) {count++;missile.Destroy()}
    FDRL_Check(count==0,"Borrowed carrier input fired projectiles")
    titan.Destroy()
    print("[FD-BALANCE] PASS missile data: 12/18 pools, 30s + 2s timing, volley spread, native NPC weapon, 120 radius and script-only borrowed carrier")
}
#endif
