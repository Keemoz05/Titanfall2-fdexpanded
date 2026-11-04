untyped
globalize_all_functions

global table fdrlInfantry = { active=null, start=null, retry=null, wave=-1, intermission=true, epoch=0 }

void function FDRL_InfantryInit()
{
    if(GAMETYPE!="fd") return
    RegisterSignal("FDRL_InfantryStopFlight")
    foreach(string weapon in ["mp_weapon_fd_support_rifle","mp_weapon_fd_support_lmg","mp_weapon_rocket_launcher","mp_weapon_fd_infantry_frag"]) PrecacheWeapon(weapon)
    RegisterWeaponDamageSources({mp_weapon_fd_infantry_frag="Militia frag grenade",mp_weapon_fd_support_rifle="Militia rifle",mp_weapon_fd_support_lmg="Militia Spitfire"})
    foreach(asset model in [$"models/humans/grunts/mlt_grunt_rifle.mdl",$"models/humans/grunts/imc_grunt_shield_captain.mdl",$"models/humans/pilots/pilot_medium_geist_m.mdl"]) PrecacheModel(model)
    AddDamageCallback("npc_soldier",FDRL_InfantryDamage)
    AddDeathCallback("npc_soldier",FDRL_InfantryDied)
}

bool function FDRL_InfantryOwned() { return fdrlInfantry.active!=null && !expect bool(fdrlInfantry.active.state.refunded) }
bool function FDRL_InfantryPurchased() { return FDRL_InfantryOwned() || fdrlInfantry.retry!=null }
bool function FDRL_InfantryCurrent(table squad) { return fdrlInfantry.active==squad && !FDRL_IsCleanup() }

table function FDRL_InfantryAttach(table state)
{
    table squad={state=state,bodies={},aboard={},ships=[],busy=false,epoch=++fdrlInfantry.epoch,
        domeReady=Time()+FDRL_Number(state.dome),batteryReady=Time()+FDRL_Number(state.battery),
        shield=null,shieldUntil=0.0,offer=null,patient=null,offerUntil=0.0,servicing=false,
        nextApproach=0.0,grenadeReady={},buyerRun=null,combatAt=0.0,control=CreateScriptRef()}
    for(int i=0;i<9;i++) squad.grenadeReady[i] <- Time()+("grenades" in state?FDRL_Number(state.grenades[i]):float(i*2))
    fdrlInfantry.active=squad
    entity control=expect entity(squad.control)
    SetTeam(control,TEAM_MILITIA)
    thread FDRL_InfantryThink(squad)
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
    if(FDRL_InfantryPurchased()) { FDRL_Message(player,"Militia Support Squad is already owned by the team."); return false }
    // Reserve before payment; this path must not yield.
    var run=FDRL_Run(player)
    table squad=FDRL_InfantryAttach(FDRL_InfantryNewState(FDRL_PlayerIdentity(player),expect int(run.prepared)))
    squad.buyerRun=run
    if(!FDRL_PayInfantry(player)) { FDRL_InfantryClear(false); return false }
    FDRL_RecordPaid(player,"infantry","militia_squad",FDRL_INFANTRY_PRICE)
    FDRL_InfantryNotify(fdrlInfantry.intermission ? "Militia Support Squad ordered." : "Militia Support Squad will arrive between waves.")
    if(fdrlInfantry.intermission) thread FDRL_InfantryDeliver(squad)
    return true
}

string function FDRL_InfantryStatus()
{
    if(!FDRL_InfantryOwned()) return fdrlInfantry.retry!=null?"Militia Support Squad (retry pending)":"Militia Support Squad"
    int count=0
    foreach(entity npc in fdrlInfantry.active.bodies) if(IsValid(npc) && IsAlive(npc)) count++
    return "Militia Support Squad ("+count+"/9"+(fdrlInfantry.active.state.pending?", pending":"")+")"
}

asset function FDRL_InfantryModel(int slot)
{
    if(slot==5) return $"models/humans/grunts/imc_grunt_shield_captain.mdl"
    if(slot==6) return $"models/humans/pilots/pilot_medium_geist_m.mdl"
    return $"models/humans/grunts/mlt_grunt_rifle.mdl"
}

entity function FDRL_InfantryCreate(table squad,int slot,int team,vector origin,vector angles)
{
    if(!FDRL_InfantryCurrent(squad) || !fdrlInfantry.intermission) throw "Stale infantry delivery"
    entity npc=CreateNPCFromAISettings(FDRL_InfantrySettings(slot),team,origin,angles)
    npc.s.fdrlInfantrySlot <- slot
    npc.s.fdrlInfantryEpoch <- squad.epoch
    npc.s.fdrlInfantryDeployed <- false
    SetSpawnOption_Weapon(npc,slot==5?"mp_weapon_fd_support_lmg":"mp_weapon_fd_support_rifle")
    npc.kv.squadname="fd_militia_support"
    npc.kv.grenadeWeaponName="mp_weapon_fd_infantry_frag"
    npc.Minimap_Hide(TEAM_MILITIA,null)
    squad.aboard[slot] <- npc
    thread FDRL_InfantryDeployed(squad,npc,slot)
    return npc
}

string function FDRL_InfantrySettings(int slot)
{
    return slot<5?"npc_fd_militia_support":"npc_fd_support_"+["heavy","engineer","technician","antititan"][slot-5]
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
    npc.EnableNPCFlag(NPC_STAY_CLOSE_TO_SQUAD | NPC_USE_SHOOTING_COVER | NPC_COMPLETE_ASSAULT_ON_FOUND_ENEMY | NPC_NO_WEAPON_DROP)
    npc.DisableNPCFlag(NPC_ALLOW_FLEE | NPC_ALLOW_PATROL | NPC_ALLOW_INVESTIGATE)
    if(slot==8)
    {
        foreach(entity weapon in npc.GetMainWeapons()) if(weapon.GetWeaponType()==WT_ANTITITAN) npc.TakeWeapon(weapon.GetWeaponClassName())
        npc.GiveWeapon("mp_weapon_rocket_launcher")
        SetupMinionForRPGs(npc)
    }
    else
    {
        foreach(entity weapon in npc.GetMainWeapons()) if(weapon.GetWeaponType()==WT_ANTITITAN) npc.TakeWeapon(weapon.GetWeaponClassName())
        DisableMinionUsesHeavyWeapons(npc)
    }
    // Keep native heavy-weapon switching, with friendly aim independent of
    // enemy difficulty. The native callback would overwrite it on every target.
    npc.SetEnemyChangeCallback(FDRL_InfantryEnemyChanged)
    FDRL_InfantryEnemyChanged(npc)
    npc.Minimap_AlwaysShow(TEAM_MILITIA,null)
    npc.Minimap_SetCustomState(eMinimapObject_npc.AI_PVEOBJECTIVE)
    npc.s.fdrlInfantryDeployed=true
    squad.bodies[slot] <- npc
}

void function FDRL_InfantryDeployed(table squad,entity npc,int slot)
{
    npc.EndSignal("OnDestroy")
    npc.EndSignal("OnDeath")
    WaitSignal(npc,"npc_deployed")
    if(!FDRL_InfantryCurrent(squad)) { npc.Destroy(); return }
    FDRL_InfantryConfigure(squad,npc,slot,FDRL_InfantryHealth(slot))
    FDRL_InfantryArrived(expect table(squad.state),slot)
    if(slot in squad.aboard) delete squad.aboard[slot]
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
        if(slot==7) FDRL_InfantryCancelOffer(expect table(fdrlInfantry.active))
    }
    delaythread(10.0) FDRL_InfantryRemoveCorpse(npc)
}

void function FDRL_InfantryRemoveCorpse(entity npc) { if(IsValid(npc) && !IsAlive(npc)) npc.Destroy() }

vector function FDRL_InfantryHome()
{
    entity harvester=GetGlobalNetEnt("FD_activeHarvester")
    return IsValid(harvester)?harvester.GetOrigin():<0,0,0>
}

bool function FDRL_InfantryPost(table squad,entity npc,int slot)
{
    vector ornull point=null
    foreach(int offset in [0,-30,30,-60,60])
    {
        vector direction=AnglesToForward(<0,slot*40.0+offset,0>)
        vector ornull candidate=NavMesh_ClampPointForHullWithExtents(FDRL_InfantryHome()+direction*(slot<6?420.0:280.0),HULL_HUMAN,<160,160,384>)
        if(candidate!=null && NavMesh_IsPosReachableForAI(npc,expect vector(candidate))) { point=candidate; break }
    }
    if(point==null)
    {
        if(!("fdrlPostWarning" in npc.s) || npc.s.fdrlPostWarning<Time())
        {
            print("[FDRL-INFANTRY] "+FDRL_InfantryRole(slot)+" cannot reach a Harvester defense post.")
            npc.s.fdrlPostWarning <- Time()+30.0
        }
        return false
    }
    entity enemy=npc.GetEnemy()
    if(FDRL_ArmyEnemy(enemy) && npc.CanSee(enemy) && DistanceSqr(npc.GetOrigin(),FDRL_InfantryHome())<800.0*800.0 && DistanceSqr(enemy.GetOrigin(),FDRL_InfantryHome())<1800.0*1800.0) return true
    if(DistanceSqr(npc.GetOrigin(),expect vector(point))<240.0*240.0) return true
    npc.AssaultPoint(expect vector(point))
    npc.AssaultSetGoalRadius(160.0)
    return true
}

bool function FDRL_InfantryRoute(CallinData drop)
{
    vector home=drop.origin
    // The native nearest search samples a few candidates. Try nearby rear areas
    // too, rather than declaring the whole Harvester area unsafe after one sample.
    foreach(vector offset in [<0,0,0>,<600,0,0>,< -600,0,0>,<0,600,0>,<0,-600,0>])
    {
      drop.origin=home+offset
      foreach(string animation in GetRandomDropshipDropoffAnims())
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
                if(ground==null || DistanceSqr(node.origin,home)>2200.0*2200.0 || DistanceSqr(node.origin,expect vector(ground))>128.0*128.0) safe=false
            }
        if(!safe) continue
        // Pin exactly the path already checked above; native dispatch must not
        // choose a different, unchecked landing zone on its second search.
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
    drop.origin=home
    return false
}

void function FDRL_InfantryDeliver(table squad)
{
    if(!FDRL_InfantryCurrent(squad) || !fdrlInfantry.intermission || squad.busy || FDRL_CheckpointBusy()) return
    entity control=expect entity(squad.control)
    array missing=FDRL_InfantryReserve(expect table(squad.state),expect int(fdrlInfantry.wave))
    if(!missing.len()) return
    squad.busy=true
    OnThreadEnd(void function() : (squad) { squad.busy=false })
    foreach(var manifest in FDRL_InfantryManifests(missing))
    {
        if(!FDRL_InfantryCurrent(squad) || !fdrlInfantry.intermission) break
        CallinData drop
        drop.origin=FDRL_InfantryHome()
        drop.team=TEAM_MILITIA
        drop.style=eDropStyle.NEAREST
        drop.squadname="fd_militia_support"
        drop.side="both"
        if(!FDRL_InfantryRoute(drop)) continue
        if(!FDRL_InfantryCurrent(squad) || !fdrlInfantry.intermission) break
        drop.npcSpawnFuncs.clear()
        foreach(var value in manifest)
        {
            int slot=expect int(value)
            drop.npcSpawnFuncs.append(entity function(int team,vector origin,vector angles) : (squad,slot)
            { return FDRL_InfantryCreate(squad,slot,team,origin,angles) })
        }
        table flight={done=false,error=""}
        thread FDRL_InfantryFlight(drop,flight,squad)
        float deadline=Time()+35.0
        while(FDRL_InfantryCurrent(squad) && fdrlInfantry.intermission && !flight.done && Time()<deadline)
        {
            if(IsValid(drop.dropship) && !squad.ships.contains(drop.dropship)) squad.ships.append(drop.dropship)
            wait 0.1
        }
        // End an unfinished arrival when combat starts. Undelivered slots stay pending.
        foreach(var value in manifest)
        {
            int slot=expect int(value)
            if(slot in squad.aboard)
            {
                entity npc=expect entity(squad.aboard[slot])
                if(IsValid(npc)) { npc.Signal("OnDeath"); npc.Destroy() }
                delete squad.aboard[slot]
            }
        }
        if(IsValid(control)) control.Signal("FDRL_InfantryStopFlight")
        if(IsValid(drop.dropship)) drop.dropship.Destroy()
        if(flight.error!="") print("[FDRL-INFANTRY] Transport: "+flight.error)
        if(FDRL_InfantryCurrent(squad) && fdrlInfantry.intermission && FDRL_InfantryRefundable(expect table(squad.state)) && (flight.error!="" || drop.success))
        {
            FDRL_InfantryRefund(squad)
            return
        }
    }
    if(!FDRL_InfantryCurrent(squad)) return
    if(squad.state.pending)
        FDRL_InfantryNotify("Some soldiers are awaiting a safe between-wave arrival.")
    else FDRL_InfantryNotify("Militia Support Squad deployed.")
}

void function FDRL_InfantryRefund(table squad)
{
    if(!FDRL_InfantryCurrent(squad) || !FDRL_InfantryMarkRefunded(expect table(squad.state))) return
    entity buyer=FDRL_InfantryBuyer(squad)
    if(IsValidPlayer(buyer)) AddMoneyToPlayer(buyer,FDRL_INFANTRY_PRICE)
    else if(squad.buyerRun!=null) squad.buyerRun.cash+=FDRL_INFANTRY_PRICE
    FDRL_InfantryNotify("Squad delivery failed. The buyer's coins were returned.")
    FDRL_InfantryClear()
}

void function FDRL_InfantryFlight(CallinData drop,table result,table squad)
{
    entity control=expect entity(squad.control)
    control.EndSignal("OnDestroy")
    control.EndSignal("FDRL_InfantryStopFlight")
    try { waitthread RunDropshipDropoff(drop) }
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
    thread FDRL_InfantryDeliver(squad)
}

void function FDRL_InfantryStartWave()
{
    fdrlInfantry.intermission=false
    if(FDRL_InfantryOwned()) FDRL_InfantryStopFlights(expect table(fdrlInfantry.active))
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
}

void function FDRL_InfantryFailWave()
{
    fdrlInfantry.retry=fdrlInfantry.start!=null?fdrlInfantry.start:FDRL_InfantryCapture()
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
        else { FDRL_InfantryLost(expect table(squad.state),slot); delete squad.bodies[slot] }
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
    data.grenades <- []
    for(int i=0;i<9;i++) data.grenades.append(max(0.0,FDRL_Number(squad.grenadeReady[i])-Time()))
    if(IsValid(squad.shield)) data.shield <- {origin=FDRL_VectorData((expect entity(squad.shield)).GetOrigin()),remaining=max(0.0,expect float(squad.shieldUntil)-Time())}
    else if("shield" in data) delete data.shield
    return data
}

void function FDRL_InfantryRestore(var data)
{
    FDRL_InfantryClear(false)
    if(data==null) return
    if(!FDRL_InfantryStateValid(data)) throw "Invalid infantry state"
    table squad=FDRL_InfantryAttach(DecodeJSON(EncodeJSON(data),true))
    if("shield" in data && data.shield.remaining>0.0)
    {
        squad.shield=FDRL_InfantryDome(squad,FDRL_DataVector(data.shield.origin),FDRL_Number(data.shield.remaining))
        squad.shieldUntil=Time()+FDRL_Number(data.shield.remaining)
    }
    // Resume pending reservations, preserving the once-per-wave upkeep marker.
    squad.state.dispatchWave=-1
    foreach(int slot,var record in squad.state.slots)
    {
        if(record.health<=0) continue
        entity npc=CreateNPCFromAISettings(FDRL_InfantrySettings(slot),TEAM_MILITIA,FDRL_DataVector(record.origin),FDRL_DataVector(record.angles))
        npc.s.fdrlInfantrySlot <- slot
        npc.s.fdrlInfantryEpoch <- squad.epoch
        npc.s.fdrlInfantryDeployed <- true
        SetSpawnOption_Weapon(npc,slot==5?"mp_weapon_fd_support_lmg":"mp_weapon_fd_support_rifle")
        npc.kv.squadname="fd_militia_support"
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
}

void function FDRL_InfantryThink(table squad)
{
    float nextPost=0.0
    while(FDRL_InfantryCurrent(squad))
    {
        FDRL_InfantrySync(squad)
        FDRL_InfantryCombat(squad)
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
            if(Time()>=nextPost && (slot!=7 || (!squad.servicing && squad.patient==null))) FDRL_InfantryPost(squad,npc,slot)
        }
        if(Time()>=nextPost) nextPost=Time()+6.0
        FDRL_InfantrySupport(squad)
        wait 0.25
    }
}
