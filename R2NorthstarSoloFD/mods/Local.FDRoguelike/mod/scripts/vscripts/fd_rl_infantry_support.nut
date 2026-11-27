untyped
globalize_all_functions

entity function FDRL_InfantryTechnician(table squad)
{
    return FDRL_INFANTRY_TECHNICIAN in squad.bodies ? expect entity(squad.bodies[FDRL_INFANTRY_TECHNICIAN]) : null
}

bool function FDRL_InfantryPatient(entity titan)
{
    if(!(IsValid(titan) && IsAlive(titan) && titan.IsTitan() && titan.GetTeam()==TEAM_MILITIA &&
        IsValid(titan.GetTitanSoul()) && !titan.IsPhaseShifted() && !titan.ContextAction_IsActive())) return false
    if(titan.IsNPC() && titan.e.isHotDropping) return false
    return true
}

void function FDRL_InfantryCancelOffer(table squad)
{
    // Old offers are never resumed. Support now uses a real ground battery.
    squad.offer=null
    squad.patient=null
    squad.offerUntil=0.0
    squad.servicing=false
}

bool function FDRL_InfantryHeal(entity titan)
{
    if(!FDRL_InfantryPatient(titan)) return false
    entity soul=titan.GetTitanSoul()
    int cap=titan.GetMaxHealth()
    if(GetDoomedState(titan)) cap=minint(cap,int(GetTitanSoulDoomedHealth(soul)))
    int amount=int(GetSegmentHealthForTitan(titan)*GetCurrentPlaylistVarFloat("battery_health_frac",0.5))
    titan.SetHealth(minint(cap,titan.GetHealth()+amount))
    soul.SetShieldHealth(soul.GetShieldHealthMax())
    // Keep the existing service amount, no Core grant and no undoom.
    return true
}

array<entity> function FDRL_InfantryTitans()
{
    array<entity> result=GetNPCArrayByClass("npc_titan")
    foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA)) if(player.IsTitan()) result.append(player)
    return result
}

entity function FDRL_InfantryCreateBattery(table squad,vector origin,float remaining=60.0)
{
    entity battery=Rodeo_CreateBatteryPack()
    // This squad owns ground expiry and Titan service. Suppress native touch
    // until a Pilot carries it, so it cannot also grant a native Titan service.
    battery.s.touchEnabledTime=Time()+remaining+1.0
    battery.SetOrigin(origin)
    SetTeam(battery,TEAM_MILITIA)
    SetTargetName(battery,"fd_militia_battery")
    squad.groundBattery=battery
    squad.batteryUntil=Time()+remaining
    return battery
}

void function FDRL_InfantryPickupBattery(table squad)
{
    entity battery=expect entity(squad.groundBattery)
    if(!IsValid(battery)) return
    // A carried battery belongs to native inventory, never ground expiry.
    if(IsValid(battery.GetParent())) { squad.groundBattery=null; squad.batteryUntil=0.0; return }
    if(Time()>=squad.batteryUntil) { battery.Destroy(); squad.groundBattery=null; return }
    foreach(entity pilot in GetPlayerArrayOfTeam(TEAM_MILITIA))
    {
        if(!IsAlive(pilot) || pilot.IsTitan() || pilot.IsPhaseShifted() || PlayerHasMaxBatteryCount(pilot) ||
            Distance2D(pilot.GetOrigin(),battery.GetOrigin())>64.0 || fabs(pilot.GetOrigin().z-battery.GetOrigin().z)>96.0) continue
        array<entity> ignored=[battery,pilot]
        foreach(entity body in squad.bodies) if(IsValid(body)) ignored.append(body)
        TraceResults trace=TraceLine(battery.GetOrigin()+<0,0,16>,pilot.GetWorldSpaceCenter(),ignored,TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
        if(trace.startSolid || trace.fraction<0.999) continue
        // Hand ownership to native rodeo before the next support/save tick.
        // Carried batteries use normal carry, install, throw and death rules.
        squad.groundBattery=null
        squad.batteryUntil=0.0
        Rodeo_PilotPicksUpBattery_Silent(pilot,battery)
        battery.s.touchEnabledTime=0.0
        EmitSoundOnEntityOnlyToPlayer(pilot,pilot,"UI_TitanBattery_Pilot_PickUp")
        return
    }
    entity selected=null
    foreach(entity titan in FDRL_InfantryTitans())
    {
        if(!FDRL_InfantryPatient(titan) || Distance2D(titan.GetOrigin(),battery.GetOrigin())>260.0 || fabs(titan.GetOrigin().z-battery.GetOrigin().z)>128.0) continue
        array<entity> ignored=[battery,titan]
        foreach(entity body in squad.bodies) if(IsValid(body)) ignored.append(body)
        TraceResults trace=TraceLine(battery.GetOrigin()+<0,0,16>,titan.GetOrigin()+<0,0,48>,ignored,TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
        if(trace.startSolid || trace.fraction<0.999) continue
        if(!IsValid(selected) || GetHealthFrac(titan)<GetHealthFrac(selected)) selected=titan
    }
    if(IsValid(selected) && FDRL_InfantryHeal(selected))
    {
        // Consume before the next think; one battery can never heal two Titans.
        squad.groundBattery=null
        battery.Destroy()
        EmitSoundOnEntity(selected,"UI_TitanBattery_Pilot_Give_TitanBattery")
    }
}

void function FDRL_InfantryBatterySupport(table squad)
{
    FDRL_InfantryPickupBattery(squad)
    entity npc=FDRL_InfantryTechnician(squad)
    if(!IsValid(npc) || !IsAlive(npc)) { FDRL_InfantryCancelOffer(squad); return }
    bool ready=Time()>=squad.batteryReady && !IsValid(squad.groundBattery)
    npc.Minimap_SetCustomState(ready?eMinimapObject_npc.FD_TURRET:eMinimapObject_npc.AI_TDM_AI)
    if(!ready) { FDRL_InfantryCancelOffer(squad); return }
    // Supply must not depend on chasing a moving Titan or a single approach
    // point. Drop at the technician; eligible Titans collect it nearby.
    FDRL_InfantryCancelOffer(squad)
    if(Time()<squad.nextApproach) return
    squad.nextApproach=Time()+2.0
    foreach(vector offset in [<0,0,0>,<80,0,0>,< -80,0,0>,<0,80,0>,<0,-80,0>])
    {
        vector ornull ground=NavMesh_ClampPointForHullWithExtents(npc.GetOrigin()+offset,HULL_HUMAN,<64,64,96>)
        if(ground==null || !FDRL_InfantryClearOfHarvester(expect vector(ground),28.0)) continue
        FDRL_InfantryCreateBattery(squad,expect vector(ground)+<0,0,8>)
        squad.batteryReady=Time()+60.0
        npc.Minimap_SetCustomState(eMinimapObject_npc.AI_TDM_AI)
        print("[FDRL-INFANTRY] Technician dropped a battery; recharging for 60 seconds.")
        return
    }
}

bool function FDRL_InfantryTryDome(table squad)
{
    if(!(FDRL_INFANTRY_ENGINEER in squad.bodies) || Time()<squad.domeReady || IsValid(squad.shield)) return false
    entity engineer=expect entity(squad.bodies[FDRL_INFANTRY_ENGINEER])
    if(!IsValid(engineer) || !IsAlive(engineer)) return false
    entity threatened=null
    foreach(entity body in squad.bodies)
    {
        if(!IsValid(body) || !IsAlive(body) || !("fdrlUnderFireUntil" in body.s) || body.s.fdrlUnderFireUntil<=Time() ||
            DistanceSqr(engineer.GetOrigin(),body.GetOrigin())>=700.0*700.0) continue
        // Place protection at the soldier actually taking fire. The old two-hit
        // gate and placement at a distant engineer often left no useful dome.
        array<entity> ignored
        foreach(entity ally in squad.bodies) if(IsValid(ally)) ignored.append(ally)
        if(body!=engineer)
        {
            TraceResults trace=TraceLine(engineer.EyePosition(),body.EyePosition(),ignored,TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
            if(trace.startSolid || trace.fraction<0.999) continue
        }
        if(!IsValid(threatened) || GetHealthFrac(body)<GetHealthFrac(threatened)) threatened=body
    }
    if(!IsValid(threatened)) return false
    vector ornull ground=NavMesh_ClampPointForHullWithExtents(threatened.GetOrigin(),HULL_HUMAN,<64,64,96>)
    if(ground==null || !FDRL_InfantryClearOfHarvester(expect vector(ground),28.0)) return false
    squad.shield=FDRL_InfantryDome(squad,expect vector(ground),16.0)
    squad.shieldUntil=Time()+16.0
    squad.domeReady=Time()+25.0
    print("[FDRL-INFANTRY] Engineer dome deployed; recharging for 30 seconds.")
    return true
}

void function FDRL_InfantrySupport(table squad)
{
    if(FDRL_CheckpointBusy()) { FDRL_InfantryCancelOffer(squad); return }
    int grenadeSlot=int(floor(Time()/3.0))%FDRL_INFANTRY_SIZE
    foreach(int slot,entity npc in squad.bodies)
    {
        bool supporting=slot==FDRL_INFANTRY_TECHNICIAN && squad.patient!=null
        npc.kv.grenadeWeaponName=slot==grenadeSlot && !supporting && Time()>=squad.grenadeReady[slot] ? "mp_weapon_fd_infantry_frag" : ""
        if(!supporting && !("fdrlInfantryReturning" in npc.s && npc.s.fdrlInfantryReturning)) npc.DisableNPCFlag(NPC_DISABLE_SENSING)
    }
    FDRL_InfantryTryDome(squad)
    FDRL_InfantryBatterySupport(squad)
}

entity function FDRL_InfantryDome(table squad,vector origin,float duration)
{
    entity control=expect entity(squad.control)
    entity shield=CreateBubbleShieldWithSettings(TEAM_MILITIA,origin,<0,0,0>,control,duration)
    FDRL_InfantryDomeAbsorber(shield)
    // Match the Roguelike elite's yellow on both native team effects.
    foreach(string key in ["friendlyColoredFX","enemyColoredFX"])
        if(key in shield.s && IsValid(expect entity(shield.s[key])))
            EffectSetControlPointVector(expect entity(shield.s[key]),1,<255,255,0>)
    FDRL_CaptureDamageSource(shield,control)
    return shield
}

void function FDRL_InfantryGrenadeCreated(entity grenade)
{
    thread FDRL_InfantryGrenadeOwner(grenade)
}

void function FDRL_InfantryGrenadeOwner(entity grenade)
{
    WaitFrame()
    if(!IsValid(grenade) || !FDRL_InfantryOwned()) return
    entity npc=grenade.GetOwner()
    FDRL_InfantryRecordGrenade(npc,grenade)
}

void function FDRL_InfantryRecordGrenade(entity npc,entity grenade)
{
    if(!IsValid(grenade) || !FDRL_InfantryOwned() || "fdrlInfantryGrenadeRecorded" in grenade.s) return
    if(!IsValid(npc) || !("fdrlInfantrySlot" in npc.s) || npc.s.fdrlInfantryEpoch!=fdrlInfantry.active.epoch) return
    grenade.s.fdrlInfantryGrenadeRecorded <- true
    fdrlInfantry.active.grenadeReady[npc.s.fdrlInfantrySlot]=Time()+18.0
    npc.s.fdrlInfantryGrenades <- ("fdrlInfantryGrenades" in npc.s?expect int(npc.s.fdrlInfantryGrenades):0)+1
    FDRL_CaptureDamageSource(grenade,npc)
}
