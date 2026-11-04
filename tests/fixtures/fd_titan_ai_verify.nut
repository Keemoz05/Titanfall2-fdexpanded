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


void function FDArmyVerify_Run()
{
    wait 2.0
    array<entity> created
    try
    {
        array<entity> points=GetEntArrayByClass_Expensive("info_spawnpoint_titan")
        FDArmyVerify_Check(points.len()>0,"native Titan spawn point")
        vector origin=points[0].GetOrigin()
        entity titan=FDTitanTeam_CreateNPC("titan_atlas_stickybomb",origin,<0,0,0>,"Core fixture",false)
        created.append(titan)
        titan.SetInvulnerable()
        FDArmyVerify_Check(FDRL_TitanAI_CoreGain(titan)==5.0,"friendly NPC 5x damage gain")
        entity enemy=CreateNPCTitan("titan_atlas_tracker",TEAM_IMC,origin+<1000,0,0>,<0,180,0>)
        created.append(enemy)
        DispatchSpawn(enemy)
        TakeAllWeapons(enemy)
        enemy.SetInvulnerable()
        FDArmyVerify_Check(FDRL_TitanAI_CoreGain(enemy)==1.0,"enemy gain unchanged")
        entity soul=titan.GetTitanSoul()
        SoulTitanCore_SetNextAvailableTime(soul,0.0)
        AddCreditToTitanCoreBuilderForTitanDamageInflicted(titan,100.0)
        float boosted=soul.GetNextCoreChargeAvailable()
        SetTeam(titan,TEAM_IMC)
        SoulTitanCore_SetNextAvailableTime(soul,0.0)
        AddCreditToTitanCoreBuilderForTitanDamageInflicted(titan,100.0)
        float baseline=soul.GetNextCoreChargeAvailable()
        FDArmyVerify_Check(baseline>0.0 && fabs(boosted-baseline*5.0)<0.0001,"native damage credit exactly 5x")
        SetTeam(titan,TEAM_MILITIA)
        foreach(string settings in ["npc_soldier","npc_super_spectre"])
        {
            entity victim=CreateNPCFromAISettings(settings,TEAM_IMC,origin+<0,900,0>,<0,180,0>)
            created.append(victim)
            DispatchSpawn(victim)
            SoulTitanCore_SetNextAvailableTime(soul,0.0)
            victim.TakeDamage(10.0,titan,titan,{damageSourceId=eDamageSourceId.mp_titanweapon_particle_accelerator})
            FDArmyVerify_Check(soul.GetNextCoreChargeAvailable()>0.0,"actual damage earns Core from "+settings)
            victim.Destroy()
        }
        titan.Destroy()
        enemy.Destroy()
        string types=GetConVarString("fd_army_types")
        if(types=="") types="ion,scorch,northstar,ronin,tone,legion,vanguard"
        foreach(string type in split(types,","))
        {
            float distance=type=="scorch" || type=="ronin"?650.0:1000.0
            table lane=FDArmyVerify_FlatLane(points,distance)
            origin=expect vector(lane.origin)
            array<entity> players=GetPlayerArrayOfTeam(TEAM_MILITIA)
            if(players.len())
            {
                string reference=type=="archon"?"#DEFAULT_TITAN_1":type=="brute4"?"#DEFAULT_TITAN_6":type
                frameworkPersistentTitanLoadout loadout=FDFW_DefaultLoadout(reference)
                players[0].SetOrigin(origin+<0,-300,0>)
                players[0].SetPetTitanMode(GetConVarInt("fd_army_guard")?eNPCTitanMode.STAY:eNPCTitanMode.FOLLOW)
                titan=CreateAutoTitanForPlayer_FromTitanLoadout(players[0],loadout.loadout,origin,<0,0,0>)
                DispatchSpawn(titan)
                SetTargetName(titan,"fd_personal_auto_fixture")
                TakePassive(titan.GetTitanSoul(),ePassives.PAS_ENHANCED_TITAN_AI)
                FDRL_TitanAI_Attach(titan)
                FDArmyVerify_Check(FDRL_TitanAI_Eligible(titan) && FDRL_TitanAI_CoreGain(players[0])==1.0,"personal Auto-Titan without Enhanced kit; player gain unchanged")
            }
            else titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset(type),origin,<0,0,0>,type+" core fixture",false)
            created.append(titan)
            titan.SetMaxHealth(100000)
            titan.SetHealth(100000)
            wait 0.5
            vector ornull target=expect vector(lane.target)
            FDArmyVerify_Check(target!=null,"clear Core lane "+type+" origin="+origin+" eye="+titan.EyePosition())
            enemy=CreateNPCTitan("titan_atlas_tracker",TEAM_IMC,expect vector(target),<0,180,0>)
            created.append(enemy)
            DispatchSpawn(enemy)
            TakeAllWeapons(enemy)
            enemy.SetMaxHealth(100000)
            enemy.SetHealth(100000)
            enemy.ai.buddhaMode=true
            enemy.EnableNPCFlag(NPC_IGNORE_ALL)
            enemy.SetEfficientMode(false)
            enemy.SetNoTarget(false)
            enemy.SetNPCMoveSpeedScale(0.01)
            enemy.AssaultPointClamped(enemy.GetOrigin())
            wait 0.5
            enemy.SetMaxHealth(100000)
            enemy.SetHealth(100000)
            titan.SetEnemy(enemy)
            titan.LockEnemy(enemy)
            vector facing=VectorToAngles(enemy.GetOrigin()-titan.GetOrigin())
            facing.x=0.0
            titan.SetAngles(facing)
            // Keep normal friendly movement and turning during native combat.
            soul=titan.GetTitanSoul()
            entity core=titan.GetOffhandWeapon(OFFHAND_EQUIPMENT)
            FDArmyVerify_Check(IsValid(core),"installed Core "+type)
            foreach(entity ability in titan.GetOffhandWeapons())
                print("[FD-ARMY] equipment "+type+" "+ability.GetWeaponClassName())
            float before=soul.GetCoreChargeStartTime()
            SoulTitanCore_SetNextAvailableTime(soul,1.0)
            float deadline=Time()+45.0
            float traceAt=0.0
            while(Time()<deadline && soul.GetCoreChargeStartTime()==before)
            {
                if(!IsValid(enemy) || !IsAlive(enemy)) throw "Core target died "+type
                enemy.SetHealth(100000)
                if(Time()>=traceAt)
                {
                    traceAt=Time()+3.0
                    entity primary=titan.GetActiveWeapon()
                    print("[FD-ARMY] Core probe "+type+" policy="+FDRL_TitanAI_CoreTarget(titan)+" ready="+CheckCoreAvailable(core)+" state="+titan.GetNPCState()+" charge="+soul.GetNextCoreChargeAvailable()+" game="+GetGameState()+" busy="+titan.ContextAction_IsActive()+" parent="+titan.GetParent()+" using="+TitanCoreInUse(titan)+" expire="+soul.GetCoreChargeExpireTime()+" attack="+core.GetNextAttackAllowedTime()+" targetSame="+(titan.GetEnemy()==enemy)+" targetHP="+enemy.GetHealth()+" canSee="+titan.CanSee(enemy)+" gun="+(IsValid(primary)?primary.GetWeaponClassName():"none")+" ammo="+(IsValid(primary)?primary.GetWeaponPrimaryClipCount():-1))
                }
                wait 0.25
            }
            FDArmyVerify_Check(soul.GetCoreChargeStartTime()!=before,"actual native Core activation "+type)
            deadline=Time()+20.0
            while(Time()<deadline && TitanCoreInUse(titan)) wait 0.25
            FDArmyVerify_Check(!TitanCoreInUse(titan),"native Core cleanup "+type)
            if(players.len() && type=="vanguard")
            {
                local run=FDRL_Run(players[0])
                FDArmyVerify_Check(run.monarch.count==1,"personal Monarch first configured upgrade saved")
                for(int tier=2;tier<=3;tier++)
                {
                    SoulTitanCore_SetNextAvailableTime(soul,1.0)
                    deadline=Time()+3.0
                    while(Time()<deadline && run.monarch.count<tier) wait 0.1
                    FDArmyVerify_Check(run.monarch.count==tier && run.monarch.owned.len()==tier,"personal Monarch configured upgrade saved tier "+tier)
                    deadline=Time()+3.0
                    while(Time()<deadline && TitanCoreInUse(titan)) wait 0.1
                }
            }
            titan.Destroy()
            enemy.Destroy()
            wait 0.2
        }
        print("[FD-ARMY] PASS finished")
    }
    catch(ex) { print("[FD-ARMY] FAIL "+ex) }
    foreach(entity body in created) if(IsValid(body)) body.Destroy()
    wait 0.5
    ServerCommand("quit")
}

table function FDArmyVerify_FlatLane(array<entity> points,float distance)
{
    foreach(entity point in points)
    {
        vector ornull start=NavMesh_ClampPointForHullWithExtents(point.GetOrigin(),HULL_TITAN,<320,320,512>)
        if(start==null) continue
        vector origin=expect vector(start)
        for(int heading=0;heading<360;heading+=15)
        {
            vector direction=AnglesToForward(<0,float(heading),0>)
            vector side=AnglesToRight(<0,float(heading),0>)*80.0
            vector ornull end=NavMesh_ClampPointForHullWithExtents(origin+direction*distance,HULL_TITAN,<128,128,256>)
            if(end==null || fabs(expect vector(end).z-origin.z)>20.0) continue
            bool clear=true
            foreach(vector offset in [<0,0,32>,<0,0,180>,<0,0,350>,side+<0,0,80>,-side+<0,0,80>])
            {
                TraceResults ray=TraceLine(origin+offset,expect vector(end)+offset,[],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
                if(ray.startSolid || ray.fraction<0.999) { clear=false; break }
            }
            if(clear) return {origin=origin,target=expect vector(end)}
        }
    }
    throw "No flat, clear native combat lane"
    unreachable
}
