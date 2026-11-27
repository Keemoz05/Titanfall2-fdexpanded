untyped
globalize_all_functions

void function FDArmyVerify_Init()
{
    AddCallback_EntitiesDidLoad(void function() { thread FDShieldBreakerVerify_Run() })
}

void function FDShieldBreakerVerify_Check(var passed,string name)
{
    if(!passed) throw name
    print("[FD-ARMY] PASS "+name)
}

void function FDShieldBreakerVerify_Run()
{
    wait 2.0
    array<entity> bodies
    try
    {
        table run=FDRL_NewRun()
        run.shared.augments.append("salvage_drones")
        FDRL_SyncBuilds(run)
        FDShieldBreakerVerify_Check(run.shared.augments.len()==1 && run.shared.augments[0]=="shield_breaker" &&
            run.builds.ion.augments.contains("shield_breaker") && FDRL_POOL.contains("shield_breaker") &&
            !FDRL_POOL.contains("salvage_drones"),"Old ownership converts and only Shield Breaker is offered")
        table refundRun=FDRL_NewRun()
        refundRun.shared.augments.append("salvage_drones")
        refundRun.retry <- FDRL_NewRetryRecord(0)
        refundRun.retry.paid.append({kind="augment",ref="salvage_drones",cost=350})
        FDShieldBreakerVerify_Check(FDRL_RetryRefundRun(refundRun)==350 && refundRun.shared.augments.len()==0,
            "An old same-attempt purchase refunds its original price and removes the converted augment")
        vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        entity titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset("ion"),origin,<0,0,0>,"Shield Breaker test",false)
        bodies.append(titan)
        titan.EnableNPCFlag(NPC_IGNORE_ALL)
        titan.Freeze()
        entity gun=titan.GetMainWeapons()[0]
        entity wall=CreateTurretParticleWall(origin+<0,0,100>,<0,180,0>,8.0)
        bodies.append(wall)
        titan.s.fdrlDamageContext <- {run=run,type="ion",pilot=false}
        wall.SetHealth(1000)
        VortexSphereDrainHealthForDamage(wall,100.0,titan,gun)
        FDShieldBreakerVerify_Check(wall.GetHealth()==900,"Untagged shields take ordinary damage")
        wall.s.fdrlPhysicalShieldTeam <- TEAM_MILITIA
        VortexSphereDrainHealthForDamage(wall,100.0,titan,gun)
        FDShieldBreakerVerify_Check(wall.GetHealth()==800,"Friendly barriers take ordinary damage")
        wall.s.fdrlPhysicalShieldTeam=TEAM_IMC
        VortexSphereDrainHealthForDamage(wall,100.0,titan,gun)
        FDShieldBreakerVerify_Check(wall.GetHealth()==500,"Enemy physical barriers take triple damage")
        VortexSphereDrainHealthForDamage(wall,100.0)
        FDShieldBreakerVerify_Check(wall.GetHealth()==400,"Native damage outside the bullet and projectile paths stays unchanged")
        entity missile=gun.FireWeaponBolt(origin+<0,0,150>,<0,0,1>,1000,DF_BULLET,DF_BULLET,PROJECTILE_NOT_PREDICTED,0)
        FDShieldBreakerVerify_Check(IsValid(missile),"Created a real weapon projectile")
        bodies.append(missile)
        int baseDamage=missile.GetProjectileWeaponSettingInt(eWeaponVar.damage_near_value)
        wall.SetMaxHealth(3000)
        wall.SetHealth(3000)
        CodeCallback_OnVortexHitProjectile(gun,wall,titan,missile,wall.GetOrigin())
        FDShieldBreakerVerify_Check(baseDamage>0 && wall.GetHealth()==3000-3*baseDamage,"Projectile impact callback applies triple damage")
        if(IsValid(missile)) missile.Destroy()
        entity enemy=CreateNPCTitan("titan_atlas_tracker",TEAM_IMC,origin+<460,0,0>,<0,180,0>)
        DispatchSpawn(enemy)
        bodies.append(enemy)
        enemy.EnableNPCFlag(NPC_IGNORE_ALL)
        enemy.Freeze()
        enemy.SetOrigin(origin+<560,0,0>)
        wall.SetOrigin(origin+<0,0,60>)
        wall.SetHealth(400)
        VortexSphereDrainHealthForDamage(wall,200.0,titan,gun)
        wait 0.45
        FDShieldBreakerVerify_Check(!IsValid(wall) || wall.GetHealth()<=0,"Hit depletes the barrier")
        FDShieldBreakerVerify_Check(StatusEffect_Get(enemy,eStatusEffect.move_slow)>0.0 ||
            StatusEffect_Get(enemy.GetTitanSoul(),eStatusEffect.move_slow)>0.0,"Arc stun reaches an enemy beyond the normal trap radius")
        print("[FD-ARMY] PASS finished")
    }
    catch(error) { print("[FD-ARMY] FAIL "+error) }
    foreach(entity body in bodies) if(IsValid(body)) body.Destroy()
    wait 0.25
    ServerCommand("quit")
}
