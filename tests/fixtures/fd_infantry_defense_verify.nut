untyped
globalize_all_functions

void function FDArmyVerify_Init()
{
    AddCallback_EntitiesDidLoad(void function() { thread FDDefense_Run() })
}

void function FDDefense_Check(bool passed,string message)
{
    if(!passed) throw message
    print("[FD-ARMY] PASS "+message)
}

vector function FDDefense_FindPoint(vector home,float minRange,float maxRange,entity npc=null)
{
    for(int angle=0;angle<360;angle+=15)
    {
        vector desired=home+AnglesToForward(<0,float(angle),0>)*((minRange+maxRange)*0.5)
        vector ornull point=NavMesh_ClampPointForHullWithExtents(desired,HULL_HUMAN,<160,160,384>)
        if(point==null) continue
        expect vector(point)
        float range=Distance2D(point,home)
        if(range<minRange || range>maxRange || !FDRL_InfantryClearOfHarvester(point,100.0)) continue
        if(IsValid(npc) && !NavMesh_IsPosReachableForAI(npc,point)) continue
        return point
    }
    throw "No reachable fixture ground for range "+minRange+" to "+maxRange
    unreachable
}

void function FDDefense_Run()
{
    entity enemy=null
    try
    {
        wait 2.0
        FD_createHarvester()
        entity harvester=GetGlobalNetEnt("FD_activeHarvester")
        FDDefense_Check(IsValid(harvester),"native Harvester")
        vector home=harvester.GetOrigin()
        vector start=FDDefense_FindPoint(home,375.0,600.0)
        table state=FDRL_InfantryNewState("defense_test",0)
        foreach(var record in state.slots) record.pending=false
        FDRL_InfantryArrived(state,0)
        state.slots[0].origin=FDRL_VectorData(start)
        FDRL_InfantryRestore(state)
        table squad=expect table(fdrlInfantry.active)
        entity rifle=expect entity(squad.bodies[0])
        rifle.SetInvulnerable()
        float ready=Time()+25.0
        while(rifle.s.fdrlInfantryReturning && Time()<ready) wait 0.1
        FDDefense_Check(!expect bool(rifle.s.fdrlInfantryReturning) && !rifle.GetNPCFlag(NPC_DISABLE_SENSING),
            "Restored defender reaches its post and can sense enemies")

        vector far=FDDefense_FindPoint(home,1950.0,2300.0,rifle)
        enemy=CreateNPCFromAISettings("npc_soldier",TEAM_IMC,far,<0,0,0>)
        DispatchSpawn(enemy)
        enemy.EnableNPCFlag(NPC_IGNORE_ALL)
        TakeAllWeapons(enemy)
        enemy.Freeze()
        rifle.SetEnemy(enemy)
        FDDefense_Check(!IsValid(rifle.GetEnemy()),"Defend rejects far native targets")
        vector nearby=FDDefense_FindPoint(home,850.0,1100.0,rifle)
        enemy.SetOrigin(nearby)
        wait 0.25
        rifle.SetEnemy(enemy)
        wait 0.1
        FDDefense_Check(rifle.GetEnemy()==enemy,"Defend can engage nearby enemies: range="+Distance2D(enemy.GetOrigin(),home)+
            " returning="+rifle.s.fdrlInfantryReturning+" eligible="+FDRL_InfantryDefenseTarget(enemy,home))
        vector before=rifle.GetOrigin()
        float beforeRange=Distance2D(before,enemy.GetOrigin())
        float approachDeadline=Time()+8.0
        while(Distance2D(rifle.GetOrigin(),enemy.GetOrigin())>beforeRange-80.0 && Time()<approachDeadline) wait 0.1
        FDDefense_Check(Distance2D(rifle.GetOrigin(),enemy.GetOrigin())<=beforeRange-80.0 &&
            Distance2D(rifle.GetOrigin(),home)<=800.0,"Defender moves toward a nearby threat inside the guard boundary: moved="+
            Distance2D(before,rifle.GetOrigin())+" home="+Distance2D(rifle.GetOrigin(),home)+" schedule="+rifle.GetCurScheduleName())
        enemy.SetOrigin(far)
        wait 0.1
        wait 0.65
        FDDefense_Check(!IsValid(rifle.GetEnemy()),"Defend drops an enemy that moved beyond range: range="+
            Distance2D(enemy.GetOrigin(),home)+" eligible="+FDRL_InfantryDefenseTarget(enemy,home))

        squad.state.order="attack"
        rifle.s.fdrlInfantryDefending=false
        rifle.SetEnemy(enemy)
        FDDefense_Check(FDRL_InfantryPost(squad,rifle,0) &&
            Distance2D(expect vector(rifle.s.fdrlInfantryGoal),home)>1800.0,"Attack still selects a distant pursuit goal")
        squad.state.order="defend"
        rifle.s.fdrlInfantryDefending=true
        // Simulate a soldier crossing the guard boundary with a stale pursuit
        // goal. Let the normal think loop detect and recover from it.
        rifle.SetOrigin(nearby)
        rifle.s.fdTestBlockPosts <- true
        wait 0.65
        FDDefense_Check(rifle.s.fdrlInfantryReturning==true && !IsValid(rifle.GetEnemy()) && rifle.GetNPCFlag(NPC_DISABLE_SENSING) &&
            Distance2D(expect vector(rifle.s.fdrlInfantryGoal),nearby)<120.0,"Defend interrupts pursuit within one second and holds when no post is reachable")

        delete rifle.s.fdTestBlockPosts
        float deadline=Time()+30.0
        while(rifle.s.fdrlInfantryReturning && Time()<deadline) wait 0.1
        FDDefense_Check(!expect bool(rifle.s.fdrlInfantryReturning) && !rifle.GetNPCFlag(NPC_DISABLE_SENSING) &&
            Distance2D(rifle.GetOrigin(),home)<=800.0 && !rifle.GetNPCFlag(NPC_USE_SHOOTING_COVER),
            "Native infantry walks back inside defense range and resumes sensing")
        print("[FD-ARMY] PASS finished")
    }
    catch(ex) { print("[FD-ARMY] FAIL "+ex) }
    if(IsValid(enemy)) enemy.Destroy()
    FDRL_InfantryClear()
    wait 0.5
    ServerCommand("quit")
}
