untyped
globalize_all_functions

void function FDArmyVerify_Init()
{
    AddCallback_EntitiesDidLoad(void function() { thread FDArmyVerify_Run() })
}

void function FDArmyVerify_Check(bool ok,string text)
{
    if(!ok) throw text
    print("[FD-ARMY] PASS "+text)
}

entity function FDArmyVerify_Target(vector point)
{
    entity npc=CreateNPCFromAISettings("npc_soldier",TEAM_IMC,point,<0,180,0>)
    DispatchSpawn(npc)
    TakeAllWeapons(npc)
    npc.EnableNPCFlag(NPC_IGNORE_ALL)
    npc.SetEfficientMode(false)
    npc.SetMaxHealth(100000)
    npc.SetHealth(100000)
    wait 0.5
    npc.SetNPCMoveSpeedScale(0.01)
    npc.SetOrigin(point)
    npc.SetNoTarget(false)
    npc.AssaultPoint(point)
    thread FDArmyVerify_HoldTarget(npc,point)
    return npc
}

void function FDArmyVerify_HoldTarget(entity npc,vector point)
{
    npc.EndSignal("OnDestroy")
    npc.EndSignal("OnDeath")
    // A stationary range target. Friendly movement, vision, attack callbacks
    // and projectile damage all remain native and run at normal speed.
    while(true) { npc.SetOrigin(point); npc.SetVelocity(<0,0,0>); wait 0.25 }
}

void function FDArmyVerify_Run()
{
    wait 2.0
    array<entity> created
    try
    {
        table state=FDRL_InfantryNewState("army_fixture",0)
        FDRL_InfantryApplyUpgrade(state); FDRL_InfantryApplyUpgrade(state)
        FDArmyVerify_Check(FDRL_InfantryStateValid(state),"existing squad state remains valid")
        table squad=FDRL_InfantryAttach(state)
        fdrlInfantry.intermission=false
        FD_createHarvester()
        entity harvester=GetGlobalNetEnt("FD_activeHarvester")
        FDArmyVerify_Check(IsValid(harvester),"native Harvester defense area")
        harvester.SetInvulnerable()
        vector ornull defense=NavMesh_ClampPointForHullWithExtents(harvester.GetOrigin()+<420,0,0>,HULL_TITAN,<256,256,512>)
        FDArmyVerify_Check(defense!=null,"native defense position")
        vector origin=expect vector(defense)
        vector ornull targetPoint=null
        for(int heading=0;heading<360;heading+=30)
        {
            vector ornull ground=NavMesh_ClampPointForHullWithExtents(origin+AnglesToForward(<0,float(heading),0>)*800.0,HULL_HUMAN,<128,128,256>)
            if(ground==null) continue
            TraceResults ray=TraceLine(origin+<0,0,60>,expect vector(ground)+<0,0,45>,[],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
            TraceResults highRay=TraceLine(origin+<0,0,190>,expect vector(ground)+<0,0,45>,[],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
            if(ray.fraction>=0.999 && highRay.fraction>=0.999) { targetPoint=ground; break }
        }
        FDArmyVerify_Check(targetPoint!=null,"clear native combat lane")
        entity enemy=CreateNPCFromAISettings("npc_soldier",TEAM_IMC,expect vector(targetPoint),<0,180,0>)
        created.append(enemy)
        DispatchSpawn(enemy)
        TakeAllWeapons(enemy)
        enemy.EnableNPCFlag(NPC_IGNORE_ALL)
        enemy.SetMaxHealth(100000)
        enemy.SetHealth(100000)
        thread FDArmyVerify_HoldTarget(enemy,expect vector(targetPoint))
        entity rifle=CreateNPCFromAISettings(FDRL_InfantrySettings(0),TEAM_MILITIA,origin,<0,0,0>)
        created.append(rifle)
        rifle.s.fdrlInfantrySlot <- 0
        rifle.s.fdrlInfantryEpoch <- squad.epoch
        rifle.s.fdrlInfantryDeployed <- false
        SetSpawnOption_Weapon(rifle,"mp_weapon_fd_support_rifle")
        DispatchSpawn(rifle)
        FDRL_InfantryConfigure(squad,rifle,0,500)
        FDRL_InfantryArrived(state,0)
        entity weapon=rifle.GetActiveWeapon()
        FDArmyVerify_Check(IsValid(weapon) && weapon.GetWeaponSettingInt(eWeaponVar.npc_damage_near_value)==18 && weapon.GetWeaponSettingInt(eWeaponVar.npc_damage_near_value_titanarmor)==2,"native friendly rifle damage fields")
        rifle.SetEnemy(enemy)
        wait 0.35
        FDArmyVerify_Check(int(rifle.kv.WeaponProficiency)==eWeaponProficiency.VERYGOOD,"friendly target callback keeps proficiency")
        FDArmyVerify_Check(rifle.GetNPCFlag(NPC_AIM_DIRECT_AT_ENEMY),"small-target direct aiming enabled")
        // Record actual native rifle hits; no locked target or scripted firing.
        rifle.SetEnemy(enemy)
        rifle.AssaultPoint(rifle.GetOrigin())
        rifle.SetInvulnerable()
        table hits={rifle=0,titan=0}
        AddEntityCallback_OnDamaged(enemy,void function(entity victim,var info) : (hits,rifle)
        {
            entity attacker=DamageInfo_GetAttacker(info)
            if(attacker==rifle) hits.rifle++
            else if(IsValid(attacker) && attacker.GetTargetName()=="fd_friendly_npc_titan") hits.titan++
        })
        float deadline=Time()+30.0
        while(Time()<deadline && hits.rifle<3) wait 0.25
        FDArmyVerify_Check(hits.rifle>=3,"actual native friendly rifle hits="+hits.rifle)
        rifle.Destroy()
        // Separate native model/weapon checks from formation orders. The full
        // squad service and lifecycle checks run in the integration fixture.
        fdrlInfantry.active=null
        wait 0.3
        bool archerSwitch=false
        bool archerHit=false
        bool rifleSwitch=false
        foreach(int slot in [0,5,6,7,8])
        {
            if(IsValid(enemy)) enemy.Destroy()
            enemy=FDArmyVerify_Target(expect vector(targetPoint))
            created.append(enemy)
            entity specialist=CreateNPCFromAISettings(FDRL_InfantrySettings(slot),TEAM_MILITIA,origin,<0,0,0>)
            created.append(specialist)
            specialist.s.fdrlInfantrySlot <- slot
            specialist.s.fdrlInfantryEpoch <- squad.epoch
            specialist.s.fdrlInfantryDeployed <- false
            SetSpawnOption_Weapon(specialist,"mp_weapon_fd_support_rifle")
            DispatchSpawn(specialist)
            FDRL_InfantryConfigure(squad,specialist,slot,FDRL_InfantryHealth(slot))
            FDRL_InfantryArrived(state,slot)
            wait 0.5
            specialist.SetEnemy(enemy)
            specialist.AssaultPoint(specialist.GetOrigin())
            specialist.SetInvulnerable()
            specialist.SetOrigin(origin)
            specialist.SetAngles(VectorToAngles(enemy.GetOrigin()-specialist.GetOrigin()))
            table roleHits={count=0}
            AddEntityCallback_OnDamaged(enemy,void function(entity victim,var info) : (roleHits,specialist)
            {
                if(DamageInfo_GetAttacker(info)==specialist) roleHits.count++
            })
            deadline=Time()+24.0
            float nextRoleTrace=0.0
            while(Time()<deadline && roleHits.count<1)
            {
                if(!IsValid(enemy) || !IsAlive(enemy)) throw "Specialist target died, role "+slot
                enemy.SetMaxHealth(100000)
                enemy.SetHealth(100000)
                if(Time()>=nextRoleTrace)
                {
                    nextRoleTrace=Time()+3.0
                    entity roleGun=specialist.GetActiveWeapon()
                    TraceResults shot=TraceLine(specialist.EyePosition(),enemy.GetWorldSpaceCenter(),[specialist,enemy],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
                    print("[FD-ARMY] role "+slot+" state="+specialist.GetNPCState()+" targetSame="+(specialist.GetEnemy()==enemy)+" targetHP="+enemy.GetHealth()+" see="+specialist.CanSee(enemy)+" origin="+specialist.GetOrigin()+" enemy="+enemy.GetOrigin()+" sight="+shot.fraction+" clip="+(IsValid(roleGun)?roleGun.GetWeaponPrimaryClipCount():-1)+" model="+specialist.GetModelName())
                }
                wait 0.25
            }
            FDArmyVerify_Check(roleHits.count>0,"native specialist fires at infantry, role "+slot)
            if(slot==8)
            {
                enemy.Destroy()
                entity armored=CreateNPCTitan("titan_atlas_tracker",TEAM_IMC,expect vector(targetPoint),<0,0,0>)
                created.append(armored)
                DispatchSpawn(armored)
                TakeAllWeapons(armored)
                armored.EnableNPCFlag(NPC_IGNORE_ALL)
                wait 0.5
                armored.SetMaxHealth(100000)
                armored.SetHealth(100000)
                armored.ai.buddhaMode=true
                armored.SetNoTarget(false)
                thread FDArmyVerify_HoldTarget(armored,armored.GetOrigin())
                table rockets={hits=0}
                AddEntityCallback_OnDamaged(armored,void function(entity victim,var info) : (rockets,specialist)
                {
                    if(DamageInfo_GetAttacker(info)==specialist && DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId.mp_weapon_rocket_launcher) rockets.hits++
                })
                specialist.SetOrigin(origin)
                specialist.AssaultPoint(origin)
                specialist.SetAngles(VectorToAngles(armored.GetOrigin()-origin))
                specialist.SetEnemy(armored)
                specialist.LockEnemy(armored)
                float switchDeadline=Time()+6.0
                while(Time()<switchDeadline)
                {
                    FDRL_InfantryWeaponForEnemy(specialist)
                    if(IsValid(specialist.GetActiveWeapon()) && specialist.GetActiveWeapon().GetWeaponClassName()=="mp_weapon_rocket_launcher") break
                    wait 0.2
                }
                entity active=specialist.GetActiveWeapon()
                TraceResults lockPath=TraceLine(specialist.EyePosition(),armored.GetWorldSpaceCenter(),[specialist,armored],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
                print("[FD-ARMY] Archer probe enemy="+specialist.GetEnemy()+" expected="+armored+" valid="+FDRL_ArmyEnemy(armored)+" clear="+lockPath.fraction+" hit="+lockPath.hitEnt+" weapon="+active)
                archerSwitch=IsValid(active) && active.GetWeaponClassName()=="mp_weapon_rocket_launcher"
                deadline=Time()+20.0
                float nextArcherTrace=0.0
                while(Time()<deadline && rockets.hits==0)
                {
                    FDRL_InfantryWeaponForEnemy(specialist)
                    if(Time()>=nextArcherTrace)
                    {
                        nextArcherTrace=Time()+4.0
                        entity gun=specialist.GetActiveWeapon()
                        print("[FD-ARMY] Archer schedule="+specialist.GetCurScheduleName()+" prev="+specialist.GetPrevScheduleName()+
                            " see="+specialist.CanSee(armored)+" distance="+Distance(specialist.GetOrigin(),armored.GetOrigin())+
                            " clip="+(IsValid(gun)?gun.GetWeaponPrimaryClipCount():-1)+" rockets="+rockets.hits)
                    }
                    wait 0.25
                }
                archerHit=rockets.hits>0
                armored.Destroy()
                enemy=FDArmyVerify_Target(expect vector(targetPoint))
                created.append(enemy)
                specialist.SetEnemy(enemy)
                wait 0.5
                active=specialist.GetActiveWeapon()
                rifleSwitch=IsValid(active) && active.GetWeaponClassName()=="mp_weapon_fd_support_rifle"
            }
            specialist.Destroy()
        }
        FDArmyVerify_Check(archerSwitch,"native Archer switch against Titan armor")
        FDArmyVerify_Check(archerHit,"actual native Archer hit against Titan")
        FDArmyVerify_Check(rifleSwitch,"soldier returns to rifle for infantry")
        if(!GetConVarBool("fd_army_weapons_only"))
        {
        if(IsValid(enemy)) enemy.Destroy()
        enemy=FDArmyVerify_Target(expect vector(targetPoint))
        created.append(enemy)
        AddEntityCallback_OnDamaged(enemy,void function(entity victim,var info) : (hits)
        {
            entity attacker=DamageInfo_GetAttacker(info)
            if(IsValid(attacker) && attacker.GetTargetName()=="fd_friendly_npc_titan") hits.titan++
        })
        entity titan=FDTitanTeam_CreateNPC("titan_atlas_stickybomb",origin,<0,0,0>,"Army fixture",false)
        created.append(titan)
        titan.SetInvulnerable()
        titan.SetEnemy(enemy)
        titan.AssaultPointClamped(titan.GetOrigin())
        deadline=Time()+15.0
        float nextTrace=0.0
        while(Time()<deadline && hits.titan<3 && IsValid(enemy) && IsAlive(enemy))
        {
            if(Time()>=nextTrace)
            {
                nextTrace=Time()+3.0
                entity gun=titan.GetActiveWeapon()
                TraceResults sight=TraceLine(titan.EyePosition(),enemy.GetWorldSpaceCenter(),[titan,enemy],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
                print("[FD-ARMY] combat Titan state="+titan.GetNPCState()+" hits="+hits.titan+" sight="+sight.fraction+" weapon="+(IsValid(gun)?gun.GetWeaponClassName():"none")+" proficiency="+titan.kv.WeaponProficiency+" direct="+titan.GetNPCFlag(NPC_AIM_DIRECT_AT_ENEMY))
            }
            wait 0.25
        }
        FDArmyVerify_Check(hits.titan>=3 || (hits.titan>0 && (!IsValid(enemy) || !IsAlive(enemy))),"actual native Titan hits="+hits.titan+", target killed="+(!IsValid(enemy) || !IsAlive(enemy)))
        FDArmyVerify_Check(!IsValid(titan.GetBossPlayer()),"team Titan remains ownerless")
        if(IsValid(enemy)) enemy.Destroy()
        titan.Destroy()
        vector ornull meleePoint=null
        for(int heading=0;heading<360;heading+=30)
        {
            vector desired=origin+AnglesToForward(<0,float(heading),0>)*120.0
            vector ornull ground=NavMesh_ClampPointForHullWithExtents(desired,HULL_HUMAN,<32,32,64>)
            if(ground==null || Distance2D(origin,expect vector(ground))<95.0 || Distance(origin,expect vector(ground))>140.0) continue
            TraceResults swing=TraceLine(origin+<0,0,64>,expect vector(ground)+<0,0,40>,[],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
            if(swing.fraction>=0.999) { meleePoint=ground; break }
        }
        FDArmyVerify_Check(meleePoint!=null,"clear close infantry melee lane")
        vector meleeFacing=VectorToAngles(expect vector(meleePoint)-origin)
        meleeFacing.x=0.0
        titan=FDTitanTeam_CreateNPC("titan_atlas_stickybomb",origin,meleeFacing,"Melee fixture",false)
        created.append(titan)
        titan.SetInvulnerable()
        entity meleeEnemy=FDArmyVerify_Target(expect vector(meleePoint))
        created.append(meleeEnemy)
        table swings={hits=0}
        AddEntityCallback_OnDamaged(meleeEnemy,void function(entity victim,var info) : (swings,titan)
        {
            if(DamageInfo_GetAttacker(info)==titan && (DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId.auto_titan_melee ||
                (DamageInfo_GetCustomDamageType(info) & DF_MELEE))) swings.hits++
        })
        titan.SetAngles(VectorToAngles(meleeEnemy.GetOrigin()-titan.GetOrigin()))
        deadline=Time()+12.0
        float meleeTrace=0.0
        while(Time()<deadline && swings.hits==0 && IsAlive(meleeEnemy))
        {
            if(Time()>=meleeTrace)
            {
                meleeTrace=Time()+2.0
                print("[FD-ARMY] Melee probe schedule="+titan.GetCurScheduleName()+" previous="+titan.GetPrevScheduleName()+
                    " allowed="+titan.GetAllowMelee()+" grounded="+titan.IsOnGround()+" inReach="+
                    (FDRL_ArmyTitanMeleeTarget(titan,[meleeEnemy])==meleeEnemy)+" enemy="+(titan.GetEnemy()==meleeEnemy)+
                    " distance="+Distance(titan.GetOrigin(),meleeEnemy.GetOrigin())+" selector="+titan.Dev_GetAISettingByKeyField("BehaviorSelector"))
            }
            wait 0.1
        }
        FDArmyVerify_Check(swings.hits>0,"actual team Titan melee hit against close infantry")
        }
        print("[FD-ARMY] PASS finished")
    }
    catch(ex) { print("[FD-ARMY] FAIL "+ex) }
    FDRL_InfantryClear()
    foreach(entity npc in created) if(IsValid(npc)) npc.Destroy()
    wait 0.5
    ServerCommand("quit")
}
