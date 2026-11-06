untyped
globalize_all_functions
table<entity,table> fdRoninHits

void function FDArmyVerify_Init()
{
    AddPostDamageCallback("npc_titan",FDRoninVerify_Damage)
    AddCallback_EntitiesDidLoad(void function() { thread FDRoninVerify_Run() })
}
void function FDRoninVerify_Damage(entity victim,var info)
{
    entity attacker=DamageInfo_GetAttacker(info)
    if(!(attacker in fdRoninHits) || DamageInfo_GetDamage(info)<=0.0) return
    if(DamageInfo_GetCustomDamageType(info)&DF_MELEE) fdRoninHits[attacker].melee++
    if(DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId.mp_titanweapon_leadwall) fdRoninHits[attacker].gun++
}
void function FDRoninVerify_Run()
{
    wait 2.0
    array<entity> created
    try
    {
        array<entity> points=GetEntArrayByClass_Expensive("info_spawnpoint_titan")
        vector origin=points[0].GetOrigin()
        foreach(float distance in [180.0,850.0])
        {
            entity titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset("ronin"),origin,<0,0,0>,"Ronin combat fixture",false)
            created.append(titan)
            fdRoninHits[titan] <- {melee=0,gun=0}
            titan.SetInvulnerable()
            // No Core during these ordinary attack checks.
            SoulTitanCore_SetNextAvailableTime(titan.GetTitanSoul(),0.0)
            entity enemy=CreateNPCTitan("titan_atlas_tracker",TEAM_IMC,origin+<distance,0,0>,<0,180,0>)
            created.append(enemy)
            DispatchSpawn(enemy)
            TakeAllWeapons(enemy)
            enemy.SetMaxHealth(100000)
            enemy.SetHealth(100000)
            enemy.ai.buddhaMode=true
            enemy.EnableNPCFlag(NPC_IGNORE_ALL)
            enemy.SetEfficientMode(false)
            enemy.SetNPCMoveSpeedScale(0.01)
            titan.SetEnemy(enemy)
            titan.LockEnemy(enemy)
            float deadline=Time()+18.0
            while(Time()<deadline && (distance<300.0?fdRoninHits[titan].melee==0:fdRoninHits[titan].gun==0)) wait 0.1
            print("[FD-ARMY] Ronin ordinary combat distance="+distance+" melee="+fdRoninHits[titan].melee+" gun="+fdRoninHits[titan].gun+" active="+titan.GetActiveWeapon().GetWeaponClassName()+" range="+Distance(titan.GetOrigin(),enemy.GetOrigin()))
            if(distance<300.0 && fdRoninHits[titan].melee==0) throw "Ronin actual sword hit missing"
            if(distance>300.0 && fdRoninHits[titan].gun==0) throw "Ronin actual Leadwall hit missing"
            titan.Destroy(); enemy.Destroy()
            wait 0.5
        }
        print("[FD-ARMY] PASS finished")
    }
    catch(ex) { print("[FD-ARMY] FAIL "+ex) }
    foreach(entity npc in created) if(IsValid(npc)) npc.Destroy()
    wait 0.5
    ServerCommand("quit")
}
