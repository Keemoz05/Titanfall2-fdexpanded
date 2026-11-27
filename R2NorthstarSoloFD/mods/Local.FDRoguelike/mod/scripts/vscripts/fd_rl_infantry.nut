untyped
globalize_all_functions

global table fdrlInfantry = { active=null, start=null, retry=null, wave=-1, intermission=true, epoch=0,revision=0 }
const int FDRL_INFANTRY_NATIVE_SEATS = 6

void function FDRL_InfantryInit()
{
    if(GAMETYPE!="fd") return
    RegisterSignal("FDRL_InfantryStopFlight")
    foreach(string weapon in ["mp_weapon_fd_support_rifle","mp_weapon_rocket_launcher","mp_weapon_fd_infantry_frag"]) PrecacheWeapon(weapon)
    RegisterWeaponDamageSources({mp_weapon_fd_infantry_frag="Militia frag grenade",mp_weapon_fd_support_rifle="Militia rifle"})
    foreach(asset model in [$"models/humans/grunts/mlt_grunt_rifle.mdl",$"models/humans/pilots/pilot_medium_geist_m.mdl",RODEO_BATTERY_MODEL]) PrecacheModel(model)
    AddDamageCallback("npc_soldier",FDRL_InfantryDamage)
    AddDeathCallback("npc_soldier",FDRL_InfantryDied)
}

bool function FDRL_InfantryOwned() { return fdrlInfantry.active!=null && !expect bool(fdrlInfantry.active.state.refunded) }
bool function FDRL_InfantryPurchased() { return FDRL_InfantryOwned() || fdrlInfantry.retry!=null }
bool function FDRL_InfantryCurrent(table squad) { return fdrlInfantry.active==squad && !FDRL_IsCleanup() }

table function FDRL_InfantryAttach(table state)
{
    state=FDRL_InfantryUpgradeState(state)
    table squad={state=state,bodies={},aboard={},posts={},ships=[],busy=false,epoch=++fdrlInfantry.epoch,
        domeReady=Time()+FDRL_Number(state.dome),batteryReady=Time()+FDRL_Number(state.battery),
        shield=null,shieldUntil=0.0,offer=null,patient=null,offerUntil=0.0,servicing=false,
        nextApproach=0.0,grenadeReady={},buyerRun=null,combatAt=0.0,control=CreateScriptRef(),orderRevision=++fdrlInfantry.revision,
        groundBattery=null,batteryUntil=0.0}
    squad.resupplyAt <- Time()+min(FDRL_InfantryInterval(state),FDRL_Number(state.reinforce))
    squad.routeRetryAt <- Time()+min(FDRL_INFANTRY_ROUTE_RETRY,FDRL_Number(state.routeRetry))
    squad.reserved <- []
    squad.arrivals <- null
    if(!("deliveryFailures" in state))
    {
        array failures
        for(int i=0;i<FDRL_INFANTRY_SIZE;i++) failures.append(0)
        state.deliveryFailures <- failures
    }
    for(int i=0;i<FDRL_INFANTRY_SIZE;i++) squad.grenadeReady[i] <- Time()+("grenades" in state?FDRL_Number(state.grenades[i]):float(i))
    fdrlInfantry.active=squad
    entity control=expect entity(squad.control)
    SetTeam(control,TEAM_MILITIA)
    thread FDRL_InfantryThink(squad)
    FDRL_InfantryRequest(squad)
    thread FDRL_InfantryDeliveryLoop(squad)
    return squad
}

entity function FDRL_InfantryBuyer(table squad)
{
    foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA))
        if(FDRL_Run(player)!=null && FDRL_PlayerIdentity(player)==squad.state.buyer) return player
    return null
}

void function FDRL_InfantryNotify(string text)
{
    foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA))
        if(FDRL_Run(player)!=null) { FDRL_Message(player,text); FDRL_PushUI(player,"update") }
}

bool function FDRL_InfantryBuy(entity player)
{
    if(!FDRL_CanBuySupport(player)) return false
    if(FDRL_InfantryPurchased()) { FDRL_Message(player,"Militia Support Squad is already owned by the team."); return false }
    // Reserve before payment; this path must not yield.
    var run=FDRL_Run(player)
    table squad=FDRL_InfantryAttach(FDRL_InfantryNewState(FDRL_PlayerIdentity(player),expect int(run.prepared)))
    squad.buyerRun=run
    if(!FDRL_PayInfantry(player)) { FDRL_InfantryClear(false); return false }
    FDRL_RecordPaid(player,"infantry","militia_squad",FDRL_INFANTRY_PRICE)
    FDRL_InfantryNotify("Militia Support Squad ordered.")
    return true
}

bool function FDRL_InfantryUpgradeAvailable(entity player)
{
    return IsValidPlayer(player) && player.GetTeam()==TEAM_MILITIA &&
        FDRL_Run(player)!=null && GetGameState()==eGameState.Playing && FDRL_InfantryOwned() &&
        fdrlInfantry.active.state.rank<2 && !FDRL_CheckpointBusy() && !FDRL_IsCleanup()
}

bool function FDRL_InfantryBuyUpgrade(entity player,int revision,int rank)
{
    if(!FDRL_InfantryUpgradeAvailable(player)) return false
    table squad=expect table(fdrlInfantry.active)
    if(revision!=squad.orderRevision || rank!=squad.state.rank+1) return false
    // No yields between validation, payment, rank and revision: stale requests
    // cannot buy the same level, or accidentally buy the next level too.
    int price=FDRL_InfantryUpgradePrice(rank)
    if(!FDRL_PayInfantry(player,price)) return false
    squad.state.reinforce=squad.state.refill?max(0.0,expect float(squad.resupplyAt)-Time()):0.0
    FDRL_InfantryApplyUpgrade(expect table(squad.state))
    squad.resupplyAt=Time()+FDRL_Number(squad.state.reinforce)
    squad.orderRevision=++fdrlInfantry.revision
    FDRL_RecordPaid(player,"infantry","militia_upgrade_"+rank,price)
    if(rank==1) foreach(entity npc in squad.bodies)
    {
        if(!IsValid(npc) || !IsAlive(npc)) continue
        npc.GiveWeapon("mp_weapon_rocket_launcher")
        FDRL_InfantryEnemyChanged(npc)
    }
    FDRL_InfantryNotify("Infantry upgrade "+rank+" purchased.")
    return true
}

string function FDRL_InfantryStatus()
{
    if(!FDRL_InfantryOwned()) return fdrlInfantry.retry!=null?"Militia Support Squad (retry pending)":"Militia Support Squad"
    int count=0
    foreach(entity npc in fdrlInfantry.active.bodies) if(IsValid(npc) && IsAlive(npc)) count++
    return "Militia Support Squad ("+count+"/"+FDRL_InfantryCapacity(expect table(fdrlInfantry.active.state))+(fdrlInfantry.active.state.pending?", pending":"")+")"
}

asset function FDRL_InfantryModel(int slot)
{
    if(slot==FDRL_INFANTRY_ENGINEER) return $"models/humans/pilots/pilot_medium_geist_m.mdl"
    return $"models/humans/grunts/mlt_grunt_rifle.mdl"
}

entity function FDRL_InfantryCreate(table squad,table landed,int slot,int team,vector origin,vector angles)
{
    if(!FDRL_InfantryCurrent(squad) || squad.arrivals!=landed || !squad.reserved.contains(slot) ||
        (slot in squad.aboard) || (slot in squad.bodies))
        throw "Stale infantry delivery"
    entity npc=FDRL_InfantryCreateBody(squad,slot,team,origin,angles)
    npc.Minimap_Hide(TEAM_MILITIA,null)
    squad.aboard[slot] <- npc
    thread FDRL_InfantryDeployed(squad,landed,npc,slot)
    return npc
}

entity function FDRL_InfantryCreateBody(table squad,int slot,int team,vector origin,vector angles)
{
    entity npc=CreateNPCFromAISettings(FDRL_InfantrySettings(slot),team,origin,angles)
    // Set before native deployment can select a cover path.
    npc.DisableNPCFlag(NPC_USE_SHOOTING_COVER)
    npc.s.fdrlInfantrySlot <- slot
    npc.s.fdrlInfantryEpoch <- squad.epoch
    npc.s.fdrlInfantryDeployed <- false
    SetSpawnOption_Weapon(npc,"mp_weapon_fd_support_rifle")
    npc.kv.grenadeWeaponName="mp_weapon_fd_infantry_frag"
    return npc
}

string function FDRL_InfantrySettings(int slot)
{
    if(slot==FDRL_INFANTRY_ENGINEER) return "npc_fd_support_engineer"
    if(slot==FDRL_INFANTRY_TECHNICIAN) return "npc_fd_support_technician"
    return "npc_fd_militia_support"
}

void function FDRL_InfantryConfigure(table squad,entity npc,int slot,int health)
{
    npc.SetModel(FDRL_InfantryModel(slot))
    // Retain the native grunt appearance if a Pilot lacks the transport sequence.
    if(npc.LookupSequence("pt_dropship_rider_L_A_idle")<0) npc.SetModel($"models/humans/grunts/mlt_grunt_rifle.mdl")
    npc.SetMaxHealth(FDRL_InfantryHealth(slot))
    npc.SetHealth(minint(FDRL_InfantryHealth(slot),health))
    npc.SetTitle(FDRL_InfantryRole(slot))
    npc.SetEfficientMode(false)
    SetTargetName(npc,"fd_militia_support")
    npc.EnableNPCFlag(NPC_COMPLETE_ASSAULT_ON_FOUND_ENEMY | NPC_NO_WEAPON_DROP)
    npc.DisableBehavior("Follow")
    npc.s.fdrlInfantryDefending <- squad.state.order=="defend"
    // Native cover movement can dereference a cleared shootingCover hint.
    // Keep this custom squad on ordinary assault/combat movement throughout.
    npc.DisableNPCFlag(NPC_ALLOW_FLEE | NPC_ALLOW_PATROL | NPC_ALLOW_INVESTIGATE | NPC_USE_SHOOTING_COVER)
    foreach(entity weapon in npc.GetMainWeapons()) if(weapon.GetWeaponType()==WT_ANTITITAN) npc.TakeWeapon(weapon.GetWeaponClassName())
    if(FDRL_InfantryArchers(expect table(squad.state))) npc.GiveWeapon("mp_weapon_rocket_launcher")
    // Keep native heavy-weapon switching, with friendly aim independent of
    // enemy difficulty. The native callback would overwrite it on every target.
    npc.SetEnemyChangeCallback(FDRL_InfantryEnemyChanged)
    FDRL_InfantryEnemyChanged(npc)
    npc.Minimap_AlwaysShow(TEAM_MILITIA,null)
    npc.Minimap_SetAlignUpright(true)
    npc.Minimap_SetCustomState(eMinimapObject_npc.AI_TDM_AI)
    npc.s.fdrlInfantryDeployed=true
    squad.bodies[slot] <- npc
}

void function FDRL_InfantryDeployed(table squad,table landed,entity npc,int slot)
{
    npc.EndSignal("OnDestroy")
    npc.EndSignal("OnDeath")
    WaitSignal(npc,"npc_deployed")
    if(!FDRL_InfantryCurrent(squad) || squad.arrivals!=landed || !squad.reserved.contains(slot) ||
        !(slot in squad.aboard) || squad.aboard[slot]!=npc) { npc.Destroy(); return }
    delete squad.aboard[slot]
    vector origin=npc.GetOrigin()
    vector ornull ground=NavMesh_ClampPointForHullWithExtents(origin,HULL_HUMAN,<64,64,96>)
    if(ground==null || DistanceSqr(origin,expect vector(ground))>128.0*128.0 || !FDRL_InfantryLandingClear(origin,npc))
    {
        npc.Destroy()
        return
    }
    FDRL_InfantryFinishArrival(squad,landed,npc,slot)
}

void function FDRL_InfantryFinishArrival(table squad,table landed,entity npc,int slot)
{
    FDRL_InfantryConfigure(squad,npc,slot,FDRL_InfantryHealth(slot))
    FDRL_InfantryArrived(expect table(squad.state),slot)
    landed[slot] <- true
    FDRL_InfantryPost(squad,npc,slot)
}

void function FDRL_InfantryDamage(entity npc,var info)
{
    if(!("fdrlInfantryEpoch" in npc.s)) return
    entity attacker=DamageInfo_GetAttacker(info)
    if(IsValid(attacker) && attacker.GetTeam()==TEAM_MILITIA) DamageInfo_SetDamage(info,0.0)
    else if(DamageInfo_GetDamage(info)>0.0) npc.s.fdrlUnderFireUntil <- Time()+4.0
}

void function FDRL_InfantryDied(entity npc,var info)
{
    if(!("fdrlInfantryEpoch" in npc.s)) return
    npc.Minimap_Hide(TEAM_MILITIA,null)
    if(FDRL_InfantryOwned() && npc.s.fdrlInfantryEpoch==fdrlInfantry.active.epoch && npc.s.fdrlInfantryDeployed)
    {
        int slot=expect int(npc.s.fdrlInfantrySlot)
        FDRL_InfantryLost(expect table(fdrlInfantry.active.state),slot)
        if(slot in fdrlInfantry.active.bodies) delete fdrlInfantry.active.bodies[slot]
        if(slot in fdrlInfantry.active.posts) delete fdrlInfantry.active.posts[slot]
        if(slot==FDRL_INFANTRY_TECHNICIAN) FDRL_InfantryCancelOffer(expect table(fdrlInfantry.active))
        FDRL_InfantryRequest(expect table(fdrlInfantry.active))
    }
    delaythread(10.0) FDRL_InfantryRemoveCorpse(npc)
}

void function FDRL_InfantryRemoveCorpse(entity npc) { if(IsValid(npc) && !IsAlive(npc)) npc.Destroy() }

vector function FDRL_InfantryHome()
{
    entity harvester=GetGlobalNetEnt("FD_activeHarvester")
    return IsValid(harvester)?harvester.GetOrigin():<0,0,0>
}

bool function FDRL_InfantryClearOfHarvester(vector point,float tolerance)
{
    entity harvester=GetGlobalNetEnt("FD_activeHarvester")
    if(!IsValid(harvester)) return false
    vector offset=point-harvester.GetOrigin()
    vector localOffset=<DotProduct(offset,AnglesToForward(harvester.GetAngles())),DotProduct(offset,AnglesToRight(harvester.GetAngles())),offset.z>
    vector mins=harvester.GetBoundingMins()
    vector maxs=harvester.GetBoundingMaxs()
    float margin=tolerance+24.0
    return localOffset.x<mins.x-margin || localOffset.x>maxs.x+margin ||
        localOffset.y<mins.y-margin || localOffset.y>maxs.y+margin
}

void function FDRL_InfantryReturnMode(entity npc,bool returning)
{
    bool wasReturning="fdrlInfantryReturning" in npc.s && expect bool(npc.s.fdrlInfantryReturning)
    npc.s.fdrlInfantryReturning <- returning
    npc.DisableNPCFlag(NPC_USE_SHOOTING_COVER)
    if(!returning) { npc.DisableNPCFlag(NPC_DISABLE_SENSING); return }
    npc.EnableNPCFlag(NPC_DISABLE_SENSING)
    if(wasReturning) return
    npc.ClearEnemy()
    npc.ClearEnemyMemory()
    npc.AssaultSetFightRadius(0.0)
    if("fdrlInfantryGoal" in npc.s) delete npc.s.fdrlInfantryGoal
}

bool function FDRL_InfantryOutsideDefense(entity npc,vector home)
{
    return Distance2D(npc.GetOrigin(),home)>800.0
}

bool function FDRL_InfantryDefenseTarget(entity enemy,vector home)
{
    return FDRL_ArmyEnemy(enemy) && Distance2D(enemy.GetOrigin(),home)<=1800.0
}

bool function FDRL_InfantryDropDefenseTarget(entity npc,vector home)
{
    entity enemy=npc.GetEnemy()
    if(!IsValid(enemy) || FDRL_InfantryDefenseTarget(enemy,home)) return false
    npc.ClearEnemy()
    npc.ClearEnemyMemory()
    return true
}

bool function FDRL_InfantryDefensePostValid(entity npc,vector point,vector home)
{
    return Distance2D(point,home)<=750.0 && FDRL_InfantryClearOfHarvester(point,90.0) &&
        NavMesh_IsPosReachableForAI(npc,point)
}

vector ornull function FDRL_InfantryFallbackPost(table squad,entity npc,vector home)
{
    // A spare or shared post is better than retaining a goal across the map.
    foreach(vector post in squad.posts)
        if(FDRL_InfantryDefensePostValid(npc,post,home)) return post
    for(int yaw=0;yaw<360;yaw+=45)
    {
        vector ornull point=NavMesh_ClampPointForHullWithExtents(home+AnglesToForward(<0,float(yaw),0>)*480.0,HULL_HUMAN,<160,160,256>)
        if(point!=null && FDRL_InfantryDefensePostValid(npc,expect vector(point),home)) return point
    }
    return null
}

void function FDRL_InfantryDefendEnemy(entity npc,entity enemy,vector home)
{
    npc.AssaultSetFightRadius(600.0)
    if(!FDRL_InfantryDefenseTarget(enemy,home) || IsAirDrone(enemy)) return
    vector origin=npc.GetOrigin()
    vector target=enemy.GetOrigin()
    float distance=Distance2D(origin,target)
    if(distance<=360.0) return
    // Move toward the threat but stop short of it and of the return boundary.
    vector toward=Normalize(<target.x-origin.x,target.y-origin.y,0>)
    vector flank=< -toward.y,toward.x,0>
    foreach(float side in [0.0,300.0,-300.0])
    {
        vector desired=target-toward*300.0+flank*side
        vector offset=<desired.x-home.x,desired.y-home.y,0>
        if(Length(offset)>640.0) desired=<home.x,home.y,desired.z>+Normalize(offset)*640.0
        vector ornull point=NavMesh_ClampPointForHullWithExtents(desired,HULL_HUMAN,<160,160,384>)
        if(point==null) continue
        expect vector(point)
        if(!FDRL_InfantryDefensePostValid(npc,point,home) ||
            Distance2D(origin,point)<100.0 || Distance2D(point,target)>distance-80.0) continue
        npc.AssaultSetFightRadius(0.0)
        FDRL_InfantryMoveGoal(npc,point,75.0)
        return
    }
}

void function FDRL_InfantryMoveGoal(entity npc,vector point,float radius)
{
    bool changed=!("fdrlInfantryGoal" in npc.s) || DistanceSqr(expect vector(npc.s.fdrlInfantryGoal),point)>48.0*48.0 ||
        npc.s.fdrlInfantryGoalRadius!=radius
    bool stalled=false
    if(!changed && Time()>=npc.s.fdrlInfantryGoalSampleAt+6.0)
    {
        stalled=DistanceSqr(npc.GetOrigin(),expect vector(npc.s.fdrlInfantryGoalSample))<48.0*48.0 &&
            DistanceSqr(npc.GetOrigin(),point)>radius*radius
        npc.s.fdrlInfantryGoalSample <- npc.GetOrigin()
        npc.s.fdrlInfantryGoalSampleAt <- Time()
        entity enemy=npc.GetEnemy()
        if(!expect bool(npc.s.fdrlInfantryReturning) && FDRL_ArmyEnemy(enemy) && npc.CanSee(enemy)) stalled=false
    }
    if(!changed && !stalled) return
    npc.s.fdrlInfantryGoal <- point
    npc.s.fdrlInfantryGoalRadius <- radius
    npc.s.fdrlInfantryGoalSample <- npc.GetOrigin()
    npc.s.fdrlInfantryGoalSampleAt <- Time()
    npc.AssaultPoint(point)
    npc.AssaultSetGoalRadius(radius)
}

bool function FDRL_InfantryPost(table squad,entity npc,int slot)
{
    bool defend=squad.state.order=="defend"
    if(!defend && FDRL_InfantryAdvance(squad,npc,slot)) return true
    vector home=FDRL_InfantryHome()
    if(defend) FDRL_InfantryDropDefenseTarget(npc,home)
    bool wasReturning="fdrlInfantryReturning" in npc.s && expect bool(npc.s.fdrlInfantryReturning)
    bool outside=defend && FDRL_InfantryOutsideDefense(npc,home)
    bool returning=outside || (defend && wasReturning && Distance2D(npc.GetOrigin(),home)>720.0)
    FDRL_InfantryReturnMode(npc,returning)
    bool inner=slot<10
    float radius=inner?430.0:650.0
    float yaw=float(slot%10)*36.0+(inner?0.0:18.0)
    bool clear=FDRL_InfantryClearOfHarvester(npc.GetOrigin(),28.0)
    entity enemy=npc.GetEnemy()
    if(!returning && clear && FDRL_InfantryDefenseTarget(enemy,home) && npc.CanSee(enemy) &&
        !FDRL_InfantryOutsideDefense(npc,home)) return true
    if(!outside && clear && slot in squad.posts && DistanceSqr(npc.GetOrigin(),expect vector(squad.posts[slot]))<150.0*150.0)
    { FDRL_InfantryReturnMode(npc,false); npc.AssaultSetFightRadius(600.0); FDRL_InfantryMoveGoal(npc,expect vector(squad.posts[slot]),90.0); return true }
    bool stalled=slot in squad.posts && "fdrlPostOrigin" in npc.s && DistanceSqr(npc.GetOrigin(),expect vector(npc.s.fdrlPostOrigin))<48.0*48.0
    npc.s.fdrlPostOrigin <- npc.GetOrigin()
    if(stalled && !clear && (!("fdrlPostWarning" in npc.s) || Time()>=npc.s.fdrlPostWarning))
    {
        print("[FDRL-INFANTRY] Stalled near Harvester, slot="+slot+" schedule="+npc.GetCurScheduleName()+
            " previous="+npc.GetPrevScheduleName()+" origin="+npc.GetOrigin()+" post="+squad.posts[slot])
        npc.s.fdrlPostWarning <- Time()+30.0
    }
    if(!stalled) npc.s.fdrlPostShift <- 0
    else npc.s.fdrlPostShift <- (expect int(npc.s.fdrlPostShift)+1)%5
    array<int> offsets=[0,-16,16,-32,32]
    vector ornull point=null
    for(int i=0;i<offsets.len();i++)
    {
        float angle=yaw+offsets[(i+expect int(npc.s.fdrlPostShift))%offsets.len()]
        vector direction=AnglesToForward(<0,angle,0>)
        vector ornull candidate=NavMesh_ClampPointForHullWithExtents(home+direction*radius,HULL_HUMAN,<160,160,256>)
        if(candidate==null) continue
        expect vector(candidate)
        if(defend && !FDRL_InfantryDefensePostValid(npc,candidate,home)) continue
        if(!defend && (!FDRL_InfantryClearOfHarvester(candidate,90.0) || !NavMesh_IsPosReachableForAI(npc,candidate))) continue
        bool reserved=false
        foreach(int other,vector post in squad.posts)
            if(other!=slot && DistanceSqr(candidate,post)<96.0*96.0) { reserved=true; break }
        if(reserved) continue
        point=candidate
        break
    }
    if(point==null && defend) point=FDRL_InfantryFallbackPost(squad,npc,home)
    if(point==null)
    {
        if(!("fdrlPostWarning" in npc.s) || npc.s.fdrlPostWarning<Time())
        {
            print("[FDRL-INFANTRY] "+FDRL_InfantryRole(slot)+" cannot reach a Harvester defense post.")
            npc.s.fdrlPostWarning <- Time()+30.0
        }
        if(!defend) return false
        // Cancel any outward goal while waiting for a reachable path.
        if(slot in squad.posts) delete squad.posts[slot]
        npc.AssaultSetFightRadius(returning?0.0:600.0)
        FDRL_InfantryMoveGoal(npc,npc.GetOrigin(),90.0)
        return true
    }
    squad.posts[slot] <- expect vector(point)
    if(!outside && clear && DistanceSqr(npc.GetOrigin(),expect vector(point))<150.0*150.0)
    { FDRL_InfantryReturnMode(npc,false); npc.AssaultSetFightRadius(600.0); FDRL_InfantryMoveGoal(npc,expect vector(point),90.0); return true }
    npc.AssaultSetFightRadius(returning?0.0:600.0)
    FDRL_InfantryMoveGoal(npc,expect vector(point),90.0)
    return true
}

bool function FDRL_InfantryCommand(entity player,int revision,string order)
{
    if(!IsAlive(player) || !FDRL_InfantryOwned() || FDRL_CheckpointBusy() ||
        FDRL_IsCleanup() || GetGameState()!=eGameState.Playing || !["attack","defend"].contains(order)) return false
    table squad=expect table(fdrlInfantry.active)
    if(revision!=squad.orderRevision) return false
    squad.state.order=order
    squad.orderRevision=++fdrlInfantry.revision
    squad.posts.clear()
    FDRL_InfantryCancelOffer(squad)
    foreach(int slot,entity npc in squad.bodies)
    {
        if(!IsValid(npc) || !IsAlive(npc)) continue
        npc.s.fdrlInfantryDefending <- order=="defend"
        FDRL_InfantryReturnMode(npc,order=="defend")
        npc.ClearEnemy()
        npc.ClearEnemyMemory()
        if("fdrlInfantryGoal" in npc.s) delete npc.s.fdrlInfantryGoal
        npc.AssaultSetFightRadius(order=="defend"?0.0:600.0)
        if(!FDRL_InfantryPost(squad,npc,slot)) FDRL_InfantryMoveGoal(npc,npc.GetOrigin(),90.0)
    }
    return true
}

bool function FDRL_InfantryAdvance(table squad,entity npc,int slot)
{
    FDRL_InfantryReturnMode(npc,false)
    entity target=null
    float nearest=99999999.0
    foreach(entity enemy in GetNPCArrayOfTeam(TEAM_IMC))
    {
        if(!FDRL_ArmyEnemy(enemy) || IsAirDrone(enemy)) continue
        float distance=DistanceSqr(npc.GetOrigin(),enemy.GetOrigin())
        if(distance>=nearest) continue
        vector ornull point=NavMesh_ClampPointForHullWithExtents(enemy.GetOrigin(),HULL_HUMAN,<160,160,180>)
        if(point==null || !FDRL_InfantryClearOfHarvester(expect vector(point),90.0) || !NavMesh_IsPosReachableForAI(npc,expect vector(point))) continue
        target=enemy; nearest=distance
    }
    if(!IsValid(target)) return false
    // A reachable firing/approach point, never a rooftop or flying destination.
    vector ornull goal=NavMesh_ClampPointForHullWithExtents(target.GetOrigin(),HULL_HUMAN,<160,160,180>)
    if(goal==null) return false
    npc.AssaultSetFightRadius(600.0)
    FDRL_InfantryMoveGoal(npc,expect vector(goal),180.0)
    squad.posts[slot] <- expect vector(goal)
    return true
}

bool function FDRL_InfantryLandingClear(vector point,entity passenger=null)
{
    if(!FDRL_InfantryClearOfHarvester(point,28.0)) return false
    array<entity> ignore
    if(IsValid(passenger)) ignore.append(passenger)
    TraceResults room=TraceHull(point+<0,0,4>,point+<0,0,5>,GetBoundsMin(HULL_HUMAN),GetBoundsMax(HULL_HUMAN),ignore,TRACE_MASK_NPCSOLID,TRACE_COLLISION_GROUP_NONE)
    return !room.startSolid && room.fraction>=0.999
}

bool function FDRL_InfantryRoute(CallinData drop)
{
    vector home=drop.origin
    array<string> animations=GetRandomDropshipDropoffAnims()
    animations.sort()
    array<vector> origins=[home,home+<700,0,0>,home+< -700,0,0>,home+<0,700,0>,home+<0,-700,0>]
    foreach(vector candidate in origins)
    {
        drop.origin=candidate
        foreach(string animation in animations)
        {
            FlightPath path=GetAnalysisForModel(DROPSHIP_MODEL,animation)
            SpawnPointFP spawn=GetSpawnPointForStyle(path,drop)
            if(!spawn.valid || DistanceSqr(spawn.origin,home)>2200.0*2200.0) continue
            table<string,table<string,NodeFP> > nodes=DropshipFindDropNodes(path,spawn.origin,spawn.angles.y,"both",false,IsLegalFlightPath,true)
            if(nodes.len()!=2) continue
            bool safe=true
            foreach(string side,table<string,NodeFP> sideNodes in nodes)
                foreach(string key,NodeFP node in sideNodes)
                {
                    vector ornull ground=NavMesh_ClampPointForHullWithExtents(node.origin,HULL_HUMAN,<64,64,96>)
                    if(ground==null || DistanceSqr(node.origin,home)>2200.0*2200.0 || DistanceSqr(node.origin,expect vector(ground))>128.0*128.0 ||
                        !FDRL_InfantryLandingClear(node.origin)) safe=false
                }
            if(!safe) continue
            drop.origin=spawn.origin
            drop.yaw=spawn.angles.y
            drop.yawSet=true
            drop.style=eDropStyle.FORCED
            drop.styleSet=true
            drop.forcedPosition=true
            drop.anim=animation
            drop.dropTable.nodes=nodes
            drop.dropTable.valid=true
            return true
        }
    }
    return false
}

array<vector> function FDRL_InfantryExtraLandings(CallinData drop,int passengers)
{
    array<vector> extra
    if(passengers<=FDRL_INFANTRY_NATIVE_SEATS) return extra

    table<string,NodeFP> byAttachment
    array<vector> occupied
    foreach(table<string,NodeFP> side in drop.dropTable.nodes)
        foreach(NodeFP node in side)
        {
            byAttachment[node.attachName] <- node
            occupied.append(node.origin)
        }
    vector home=FDRL_InfantryHome()
    for(int i=0;i<passengers-FDRL_INFANTRY_NATIVE_SEATS;i++)
    {
        string rope=expect string(CreateDropshipAnimTable(null,"both",i).shipAttach)
        if(!(rope in byAttachment)) break
        NodeFP node=byAttachment[rope]
        vector away=node.origin-node.attachOrigin
        away.z=0.0
        away.Norm()
        vector ornull point=FDRL_InfantryExtraLanding(node,away,home,occupied)
        if(point==null) break
        extra.append(expect vector(point))
        occupied.append(expect vector(point))
    }
    return extra
}

vector ornull function FDRL_InfantryExtraLanding(NodeFP node,vector away,vector home,array<vector> occupied)
{
    vector across = < -away.y,away.x,0 >
    foreach(float forward in [160.0,245.0,330.0])
        foreach(float side in [0.0,100.0,-100.0,200.0,-200.0])
        {
            vector desired=node.origin+away*forward+across*side
            vector ornull ground=NavMesh_ClampPointForHullWithExtents(desired,HULL_HUMAN,<72,72,128>)
            if(ground==null) continue
            expect vector(ground)
            if(DistanceSqr(ground,home)>2200.0*2200.0 || !FDRL_InfantryLandingClear(ground)) continue
            bool separated=true
            foreach(vector used in occupied)
                if(Distance2D(ground,used)<112.0) { separated=false; break }
            if(!separated) continue
            TraceResults path=TraceHull(node.attachOrigin,ground+<0,0,4>,GetBoundsMin(HULL_HUMAN),GetBoundsMax(HULL_HUMAN),null,TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
            if(!path.startSolid && path.fraction>=0.999) return ground
        }
    return null
}

bool function FDRL_InfantryGroundArrival(table squad,table landed,int slot)
{
    vector home=FDRL_InfantryHome()
    foreach(float radius in [460.0,600.0,700.0])
        for(int step=0;step<12;step++)
        {
            float yaw=float((slot+step)%12)*30.0
            vector direction=AnglesToForward(<0,yaw,0>)
            vector ornull ground=NavMesh_ClampPointForHullWithExtents(home+direction*radius,HULL_HUMAN,<96,96,256>)
            if(ground==null) continue
            vector point=expect vector(ground)
            if(Distance2D(point,home)>740.0 || !FDRL_InfantryLandingClear(point)) continue
            entity npc=FDRL_InfantryCreateBody(squad,slot,TEAM_MILITIA,point,<0,yaw,0>)
            DispatchSpawn(npc)
            if(!FDRL_InfantryLandingClear(npc.GetOrigin(),npc) || FDRL_InfantryFallbackPost(squad,npc,home)==null)
            {
                npc.Destroy()
                continue
            }
            FDRL_InfantryFinishArrival(squad,landed,npc,slot)
            return true
        }
    return false
}


bool function FDRL_InfantryRequest(table squad)
{
    if(!FDRL_InfantryReinforce(expect table(squad.state))) return false
    squad.resupplyAt=Time()+FDRL_Number(squad.state.reinforce)
    return true
}

void function FDRL_InfantryDeliveryLoop(table squad)
{
    entity control=expect entity(squad.control)
    control.EndSignal("OnDestroy")
    while(FDRL_InfantryCurrent(squad))
    {
        wait 0.25
        if(!FDRL_CheckpointBusy() && squad.state.pending && !squad.busy &&
            Time()>=squad.routeRetryAt && (FDRL_InfantryImmediate(expect table(squad.state)) ||
                (squad.state.refill && Time()>=squad.resupplyAt)))
            waitthread FDRL_InfantryDeliver(squad)
    }
}

void function FDRL_InfantryDeliver(table squad)
{
    if(!FDRL_InfantryCurrent(squad) || squad.busy || FDRL_CheckpointBusy() ||
        !squad.state.pending || Time()<squad.routeRetryAt || !IsValid(GetGlobalNetEnt("FD_activeHarvester"))) return
    bool replacements=!FDRL_InfantryImmediate(expect table(squad.state))
    squad.state.reinforce=squad.state.refill?max(0.0,expect float(squad.resupplyAt)-Time()):0.0
    array missing=FDRL_InfantryReserve(expect table(squad.state),expect int(fdrlInfantry.wave),replacements)
    if(!missing.len()) return
    squad.busy=true
    squad.reserved=missing
    table landed={}
    squad.arrivals=landed
    OnThreadEnd(void function() : (squad)
    {
        squad.busy=false
        squad.reserved=[]
        squad.arrivals=null
    })
    array<int> passengers
    foreach(int slot in missing)
    {
        if(squad.state.deliveryFailures[slot]>=2 && FDRL_InfantryGroundArrival(squad,landed,slot)) continue
        passengers.append(slot)
    }
    if(passengers.len())
    {
        CallinData drop
        drop.origin=FDRL_InfantryHome()
        drop.team=TEAM_MILITIA
        drop.style=eDropStyle.NEAREST
        drop.side="both"
        if(FDRL_InfantryRoute(drop))
        {
            if(!FDRL_InfantryCurrent(squad) || FDRL_CheckpointBusy()) return
            drop.npcSpawnFuncs.clear()
            foreach(int slot in passengers)
                drop.npcSpawnFuncs.append(entity function(int team,vector origin,vector angles) : (squad,landed,slot)
                { return FDRL_InfantryCreate(squad,landed,slot,team,origin,angles) })
            table flight={done=false,error=""}
            thread FDRL_InfantryFlight(drop,flight,squad,FDRL_InfantryExtraLandings(drop,passengers.len()))
            float deadline=Time()+35.0
            while(FDRL_InfantryCurrent(squad) && Time()<deadline)
            {
                if(IsValid(drop.dropship) && !squad.ships.contains(drop.dropship)) squad.ships.append(drop.dropship)
                if(flight.done) break
                wait 0.1
            }
            FDRL_InfantryStopFlights(squad)
            if(IsValid(drop.dropship)) drop.dropship.Destroy()
            if(flight.error!="") print("[FDRL-INFANTRY] Transport: "+flight.error)
        }
    }
    if(!FDRL_InfantryCurrent(squad)) return
    bool missingPassengers=false
    foreach(int slot in missing)
    {
        if(slot in landed) continue
        missingPassengers=true
        squad.state.deliveryFailures[slot]=minint(2,expect int(squad.state.deliveryFailures[slot])+1)
    }
    if(missingPassengers)
        print("[FDRL-INFANTRY] Delivery landed "+landed.len()+"/"+missing.len()+"; retrying the missing slots.")
    squad.routeRetryAt=missingPassengers?Time()+FDRL_INFANTRY_ROUTE_RETRY:Time()
    FDRL_InfantryRequest(squad)
    // Unlanded slots retry the same batch before the next casualty cooldown.
    if(replacements && squad.state.refill && !missingPassengers)
        squad.resupplyAt=Time()+FDRL_InfantryInterval(expect table(squad.state))
    squad.busy=false
    FDRL_InfantryNotify(squad.state.pending?(missingPassengers?"Waiting for safe arrival.":"Infantry reinforcements queued."):"Militia Support Squad deployed.")
}


void function FDRL_InfantryRefund(table squad)
{
    if(!FDRL_InfantryCurrent(squad) || !FDRL_InfantryMarkRefunded(expect table(squad.state))) return
    entity buyer=FDRL_InfantryBuyer(squad)
    if(IsValidPlayer(buyer)) AddMoneyToPlayer(buyer,expect int(squad.state.price))
    else if(squad.buyerRun!=null) squad.buyerRun.cash+=expect int(squad.state.price)
    FDRL_InfantryNotify("Squad delivery failed. The buyer's coins were returned.")
    FDRL_InfantryClear()
}

void function FDRL_InfantryFlight(CallinData drop,table result,table squad,array<vector> extraLandings)
{
    entity control=expect entity(squad.control)
    control.EndSignal("OnDestroy")
    control.EndSignal("FDRL_InfantryStopFlight")
    try { waitthread RunDropshipDropoff(drop,extraLandings) }
    catch(ex) { result.error=string(ex) }
    result.done=true
}

void function FDRL_InfantryPreWave(int wave,bool retry)
{
    fdrlInfantry.wave=wave
    fdrlInfantry.intermission=true
    if(retry && fdrlInfantry.retry!=null)
    {
        FDRL_InfantryRestore(fdrlInfantry.retry)
        fdrlInfantry.retry=null
    }
    if(!FDRL_InfantryOwned()) return
    table squad=expect table(fdrlInfantry.active)
    if(!retry)
    {
        FDRL_InfantrySync(squad)
        if(FDRL_InfantryNewWave(expect table(squad.state),wave,false))
            foreach(int key,entity body in squad.bodies)
                if(IsValid(body) && IsAlive(body)) body.SetHealth(FDRL_InfantryHealth(key))
    }
    FDRL_InfantryRequest(squad)
}

void function FDRL_InfantryStartWave()
{
    fdrlInfantry.intermission=false
    fdrlInfantry.start=FDRL_InfantryCapture()
}

void function FDRL_InfantryStopFlights(table squad)
{
    foreach(int slot,entity npc in clone expect table(squad.aboard))
    {
        if(IsValid(npc)) { npc.Signal("OnDeath"); npc.Destroy() }
        delete squad.aboard[slot]
    }
    entity control=expect entity(squad.control)
    if(IsValid(control)) control.Signal("FDRL_InfantryStopFlight")
    foreach(entity ship in squad.ships) if(IsValid(ship)) ship.Destroy()
    squad.ships.clear()
}

void function FDRL_InfantryFailWave()
{
    var current=FDRL_InfantryCapture()
    fdrlInfantry.retry=fdrlInfantry.start!=null?DecodeJSON(EncodeJSON(fdrlInfantry.start),true):null
    if(current!=null && fdrlInfantry.retry==null)
    {
        table fresh=FDRL_InfantryNewState(expect string(current.buyer),expect int(current.serviceWave))
        fresh.price=current.price
        fdrlInfantry.retry=fresh
    }
    if(current!=null && fdrlInfantry.retry!=null)
    {
        table retry=FDRL_InfantryUpgradeState(expect table(fdrlInfantry.retry))
        while(retry.rank<current.rank) FDRL_InfantryApplyUpgrade(retry)
    }
    FDRL_InfantryClear(false)
}

void function FDRL_InfantrySync(table squad)
{
    foreach(int slot,entity body in clone expect table(squad.bodies))
    {
        if(IsValid(body) && IsAlive(body))
        {
            var record=squad.state.slots[slot]
            record.health=minint(FDRL_InfantryHealth(slot),body.GetHealth())
            record.origin=FDRL_VectorData(body.GetOrigin())
            record.angles=FDRL_VectorData(body.GetAngles())
        }
        else
        {
            FDRL_InfantryLost(expect table(squad.state),slot)
            delete squad.bodies[slot]
            if(slot in squad.posts) delete squad.posts[slot]
            FDRL_InfantryRequest(squad)
        }
    }
}

var function FDRL_InfantryCapture()
{
    if(!FDRL_InfantryOwned()) return fdrlInfantry.retry==null?null:DecodeJSON(EncodeJSON(fdrlInfantry.retry),true)
    table squad=expect table(fdrlInfantry.active)
    FDRL_InfantrySync(squad)
    table data=DecodeJSON(EncodeJSON(squad.state),true)
    data.dome=max(0.0,expect float(squad.domeReady)-Time())
    data.battery=max(0.0,expect float(squad.batteryReady)-Time())
    data.reinforce=data.refill?max(0.0,expect float(squad.resupplyAt)-Time()):0.0
    data.routeRetry=max(0.0,expect float(squad.routeRetryAt)-Time())
    data.grenades <- []
    for(int i=0;i<FDRL_INFANTRY_SIZE;i++) data.grenades.append(max(0.0,FDRL_Number(squad.grenadeReady[i])-Time()))
    if(IsValid(squad.shield)) data.shield <- {origin=FDRL_VectorData((expect entity(squad.shield)).GetOrigin()),remaining=max(0.0,expect float(squad.shieldUntil)-Time())}
    else if("shield" in data) delete data.shield
    if(IsValid(squad.groundBattery) && !IsValid((expect entity(squad.groundBattery)).GetParent())) data.groundBattery <- {origin=FDRL_VectorData((expect entity(squad.groundBattery)).GetOrigin()),remaining=max(0.0,expect float(squad.batteryUntil)-Time())}
    else if("groundBattery" in data) delete data.groundBattery
    return data
}

void function FDRL_InfantryRestore(var data)
{
    FDRL_InfantryClear(false)
    if(data==null) return
    if(!FDRL_InfantryStateValid(data)) throw "Invalid infantry state"
    table squad=FDRL_InfantryAttach(FDRL_InfantryUpgradeState(DecodeJSON(EncodeJSON(data),true)))
    if("shield" in data && data.shield.remaining>0.0)
    {
        squad.shield=FDRL_InfantryDome(squad,FDRL_DataVector(data.shield.origin),FDRL_Number(data.shield.remaining))
        squad.shieldUntil=Time()+FDRL_Number(data.shield.remaining)
    }
    if("groundBattery" in data && data.groundBattery.remaining>0.0)
        FDRL_InfantryCreateBattery(squad,FDRL_DataVector(data.groundBattery.origin),FDRL_Number(data.groundBattery.remaining))
    // Resume pending reservations, preserving the once-per-wave upkeep marker.
    squad.state.dispatchWave=-1
    foreach(int slot,var record in squad.state.slots)
    {
        if(record.health<=0) continue
        entity npc=FDRL_InfantryCreateBody(squad,slot,TEAM_MILITIA,FDRL_DataVector(record.origin),FDRL_DataVector(record.angles))
        DispatchSpawn(npc)
        FDRL_InfantryConfigure(squad,npc,slot,expect int(record.health))
        FDRL_InfantryPost(squad,npc,slot)
    }
}

void function FDRL_InfantryClear(bool terminal=true)
{
    var current=fdrlInfantry.active
    fdrlInfantry.active=null
    fdrlInfantry.epoch++
    if(terminal) { fdrlInfantry.start=null; fdrlInfantry.retry=null }
    if(current==null) return
    table squad=expect table(current)
    FDRL_InfantryStopFlights(squad)
    entity control=expect entity(squad.control)
    if(IsValid(control)) control.Destroy()
    FDRL_InfantryCancelOffer(squad)
    foreach(entity body in squad.bodies) if(IsValid(body)) body.Destroy()
    foreach(entity body in squad.aboard) if(IsValid(body)) body.Destroy()
    foreach(entity ship in squad.ships) if(IsValid(ship)) ship.Destroy()
    if(IsValid(squad.shield)) DestroyBubbleShield(expect entity(squad.shield))
    if(IsValid(squad.groundBattery) && !IsValid((expect entity(squad.groundBattery)).GetParent())) (expect entity(squad.groundBattery)).Destroy()
}

void function FDRL_InfantryThink(table squad)
{
    float nextPost=0.0
    while(FDRL_InfantryCurrent(squad))
    {
        FDRL_InfantrySync(squad)
        bool defend=squad.state.order=="defend"
        vector home=FDRL_InfantryHome()
        entity buyer=FDRL_InfantryBuyer(squad)
        entity control=expect entity(squad.control)
        if(IsValidPlayer(buyer))
        {
            control.SetOwner(buyer)
            entity titan=buyer.IsTitan()?buyer:buyer.GetPetTitan()
            string type=IsValid(titan) && IsAlive(titan)?FDRL_TitanType(titan):FDFW_Type(GetActiveTitanLoadout(buyer).titanClass)
            control.s.fdrlDamageContext <- {run=FDRL_Run(buyer),type=type,pilot=false}
        }
        else
        {
            control.SetOwner(null)
            if("fdrlDamageContext" in control.s) delete control.s.fdrlDamageContext
        }
        foreach(int slot,entity body in squad.bodies)
        {
            entity npc=body
            if(IsValidPlayer(buyer))
            {
                squad.buyerRun=FDRL_Run(buyer)
                npc.SetOwner(buyer)
                npc.SetBossPlayer(buyer)
                entity titan=buyer.IsTitan()?buyer:buyer.GetPetTitan()
                string type=IsValid(titan) && IsAlive(titan)?FDRL_TitanType(titan):FDFW_Type(GetActiveTitanLoadout(buyer).titanClass)
                npc.s.fdrlDamageContext <- {run=FDRL_Run(buyer),type=type,pilot=false}
            }
            else
            {
                npc.SetOwner(null)
                npc.ClearBossPlayer()
                if("fdrlDamageContext" in npc.s) delete npc.s.fdrlDamageContext
            }
            bool outside=defend && FDRL_InfantryOutsideDefense(npc,home)
            bool returning="fdrlInfantryReturning" in npc.s && expect bool(npc.s.fdrlInfantryReturning)
            bool backInside=defend && returning && Distance2D(npc.GetOrigin(),home)<=720.0
            if(defend && !returning) FDRL_InfantryDropDefenseTarget(npc,home)
            if((outside && !returning) || backInside || (Time()>=nextPost && (slot!=FDRL_INFANTRY_TECHNICIAN || (!squad.servicing && squad.patient==null))))
                FDRL_InfantryPost(squad,npc,slot)
        }
        if(Time()>=nextPost) nextPost=Time()+6.0
        FDRL_InfantryCombat(squad)
        FDRL_InfantrySupport(squad)
        wait 0.25
    }
}
