untyped
globalize_all_functions

entity function FDRL_InfantryTechnician(table squad)
{
    return FDRL_INFANTRY_TECHNICIAN in squad.bodies ? expect entity(squad.bodies[FDRL_INFANTRY_TECHNICIAN]) : null
}

entity function FDRL_InfantryOffer(table squad)
{
    return squad.offer==null?null:expect entity(squad.offer)
}

bool function FDRL_InfantryPatient(entity titan)
{
    if(!(IsValid(titan) && IsAlive(titan) && titan.IsTitan() && titan.GetTeam()==TEAM_MILITIA &&
        IsValid(titan.GetTitanSoul()) && !titan.IsPhaseShifted() && GetHealthFrac(titan)<0.6 &&
        DistanceSqr(titan.GetOrigin(),FDRL_InfantryHome())<=1200.0*1200.0)) return false
    int cap=GetDoomedState(titan)?int(GetTitanSoulDoomedHealth(titan.GetTitanSoul())):titan.GetMaxHealth()
    return titan.GetHealth()<cap
}

bool function FDRL_InfantryLooking(entity player,entity npc)
{
    vector delta=npc.GetWorldSpaceCenter()-player.EyePosition()
    return LengthSqr(delta)>1.0 && DotProduct(AnglesToForward(player.EyeAngles()),Normalize(delta))>=0.75
}

bool function FDRL_InfantryCanAccept(entity player)
{
    if(!FDRL_InfantryOwned() || !IsValidPlayer(player) || !IsAlive(player) || player.GetTeam()!=TEAM_MILITIA ||
        player.ContextAction_IsActive() || player.IsPhaseShifted() || FDRL_CheckpointBusy()) return false
    table squad=expect table(fdrlInfantry.active)
    entity npc=FDRL_InfantryTechnician(squad)
    if(squad.offer!=player || squad.servicing || !IsValid(npc) || !IsAlive(npc) || Time()<squad.batteryReady || Time()>squad.offerUntil ||
        !FDRL_InfantryPatient(expect entity(squad.patient))) return false
    entity titan=expect entity(squad.patient)
    if(titan.IsPlayer() && titan!=player) return false
    return Length(titan.GetVelocity())<100.0 && DistanceSqr(npc.GetOrigin(),titan.GetOrigin())<260.0*260.0 &&
        DistanceSqr(player.GetOrigin(),npc.GetOrigin())<320.0*320.0 && FDRL_InfantryLooking(player,npc)
}

void function FDRL_InfantryUsePressed(entity player)
{
    if("fdrlInfantryPress" in player.s) delete player.s.fdrlInfantryPress
    if(FDRL_InfantryCanAccept(player)) player.s.fdrlInfantryPress <- {at=Time(),squad=fdrlInfantry.active,patient=fdrlInfantry.active.patient}
}

void function FDRL_InfantryUseReleased(entity player)
{
    if(!("fdrlInfantryPress" in player.s)) return
    var press=player.s.fdrlInfantryPress
    delete player.s.fdrlInfantryPress
    if(Time()-press.at>0.3 || fdrlInfantry.active!=press.squad || !FDRL_InfantryCanAccept(player) || fdrlInfantry.active.patient!=press.patient) return
    table squad=expect table(fdrlInfantry.active)
    squad.servicing=true
    thread FDRL_InfantryBatteryService(squad,player,expect entity(squad.patient))
}

void function FDRL_InfantryCancelOffer(table squad)
{
    if(IsValidPlayer(FDRL_InfantryOffer(squad))) ServerToClientStringCommand(expect entity(squad.offer),"fd_rl_infantry_hint 0")
    squad.offer=null
    squad.patient=null
    squad.offerUntil=0.0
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
    // Deliberately do not call Rodeo_ApplyBatteryToTitan: it also grants Core and undoom.
    return true
}

void function FDRL_InfantryBatteryService(table squad,entity player,entity titan)
{
    entity npc=FDRL_InfantryTechnician(squad)
    OnThreadEnd(void function() : (squad,npc)
    {
        squad.servicing=false
        squad.nextApproach=Time()+4.0
        if(IsValid(npc)) npc.SetEfficientMode(false)
        FDRL_InfantryCancelOffer(squad)
    })
    float end=Time()+2.0
    int previousHealth=titan.GetHealth()
    if(IsValid(npc)) npc.SetEfficientMode(true)
    while(Time()<end)
    {
        if(!FDRL_InfantryCurrent(squad) || FDRL_CheckpointBusy() || !IsValid(npc) || !IsAlive(npc) || !FDRL_InfantryPatient(titan) ||
            !IsValidPlayer(player) || !IsAlive(player) || player.ContextAction_IsActive() ||
            titan.GetHealth()>previousHealth ||
            Length(titan.GetVelocity())>=100.0 || DistanceSqr(npc.GetOrigin(),titan.GetOrigin())>=260.0*260.0 ||
            ("fdrlUnderFireUntil" in npc.s && npc.s.fdrlUnderFireUntil>Time())) return
        npc.kv.grenadeWeaponName=""
        previousHealth=titan.GetHealth()
        wait 0.1
    }
    if(FDRL_InfantryHeal(titan))
    {
        squad.batteryReady=Time()+60.0
        EmitSoundOnEntity(titan,"UI_TitanBattery_Pilot_Give_TitanBattery")
    }
}

void function FDRL_InfantrySupport(table squad)
{
    if(FDRL_CheckpointBusy()) { FDRL_InfantryCancelOffer(squad); return }
    foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA))
    {
        if(!("fdrlInfantryUseBound" in player.s))
        {
            AddButtonPressedPlayerInputCallback(player,IN_USE,FDRL_InfantryUsePressed)
            AddButtonReleasedPlayerInputCallback(player,IN_USE,FDRL_InfantryUseReleased)
            player.s.fdrlInfantryUseBound <- true
        }
    }
    // Only one soldier has a grenade opportunity at a time. Native selection,
    // safety, trajectories, animations and ordinary per-NPC cooldowns still apply.
    int grenadeSlot=int(floor(Time()/3.0))%FDRL_INFANTRY_SIZE
    foreach(int slot,entity body in squad.bodies)
    {
        entity npc=body
        bool supporting=(slot==FDRL_INFANTRY_TECHNICIAN && (expect bool(squad.servicing) || squad.patient!=null))
        npc.kv.grenadeWeaponName=slot==grenadeSlot && !supporting && Time()>=squad.grenadeReady[slot] ? "mp_weapon_fd_infantry_frag" : ""
        if(!supporting) npc.DisableNPCFlag(NPC_DISABLE_SENSING)
    }
    if(FDRL_INFANTRY_ENGINEER in squad.bodies && Time()>=squad.domeReady && !IsValid(squad.shield))
    {
        entity engineer=expect entity(squad.bodies[FDRL_INFANTRY_ENGINEER])
        int threatened=0
        foreach(entity body in squad.bodies)
            if("fdrlUnderFireUntil" in body.s && body.s.fdrlUnderFireUntil>Time() && DistanceSqr(engineer.GetOrigin(),body.GetOrigin())<700.0*700.0) threatened++
        if(threatened>=2)
        {
            squad.shield=FDRL_InfantryDome(squad,engineer.GetOrigin(),8.0)
            squad.shieldUntil=Time()+8.0
            squad.domeReady=Time()+45.0
        }
    }
    entity npc=FDRL_InfantryTechnician(squad)
    if(!IsValid(npc) || !IsAlive(npc)) { FDRL_InfantryCancelOffer(squad); return }
    npc.Minimap_SetCustomState(Time()>=squad.batteryReady?eMinimapObject_npc.FD_TURRET:eMinimapObject_npc.AI_PVEOBJECTIVE)
    if(squad.servicing) return
    if("fdrlUnderFireUntil" in npc.s && npc.s.fdrlUnderFireUntil>Time())
    { FDRL_InfantryCancelOffer(squad); squad.nextApproach=Time()+4.0; return }
    if(Time()<squad.batteryReady) { FDRL_InfantryCancelOffer(squad); return }
    if(squad.patient!=null && (!FDRL_InfantryPatient(expect entity(squad.patient)) || Time()>squad.offerUntil))
    { FDRL_InfantryCancelOffer(squad); squad.nextApproach=Time()+4.0 }
    if(squad.patient==null && Time()>=squad.nextApproach)
    {
        array<entity> titans=GetNPCArrayByClass("npc_titan")
        foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA)) if(player.IsTitan()) titans.append(player)
        entity selected=null
        vector selectedSide=<0,0,0>
        foreach(entity titan in titans)
        {
            if(!FDRL_InfantryPatient(titan)) continue
            vector ornull side=NavMesh_ClampPointForHullWithExtents(titan.GetOrigin()+AnglesToRight(titan.GetAngles())*160.0,HULL_HUMAN,<100,100,160>)
            if(side==null || !FDRL_InfantryClearOfHarvester(expect vector(side),80.0) || !NavMesh_IsPosReachableForAI(npc,expect vector(side))) continue
            if(IsValid(selected) && GetHealthFrac(titan)>=GetHealthFrac(selected)) continue
            selected=titan
            selectedSide=expect vector(side)
        }
        if(IsValid(selected))
        {
            squad.patient=selected
            squad.offerUntil=Time()+20.0
            npc.AssaultPoint(selectedSide)
            npc.AssaultSetGoalRadius(80.0)
        }
        else squad.nextApproach=Time()+2.0
    }
    if(squad.patient==null) return
    entity titan=expect entity(squad.patient)
    entity recipient=titan.IsPlayer()?titan:null
    if(!IsValid(recipient))
        foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA))
            if(IsAlive(player) && DistanceSqr(player.GetOrigin(),npc.GetOrigin())<320.0*320.0 && FDRL_InfantryLooking(player,npc)) { recipient=player; break }
    if(squad.offer!=recipient)
    {
        if(IsValidPlayer(FDRL_InfantryOffer(squad))) ServerToClientStringCommand(expect entity(squad.offer),"fd_rl_infantry_hint 0")
        squad.offer=recipient
    }
    if(IsValidPlayer(recipient)) ServerToClientStringCommand(recipient,"fd_rl_infantry_hint "+(FDRL_InfantryCanAccept(recipient)?"1":"2"))
}

entity function FDRL_InfantryDome(table squad,vector origin,float duration)
{
    entity control=expect entity(squad.control)
    entity shield=CreateBubbleShieldWithSettings(TEAM_MILITIA,origin,<0,0,0>,control,duration)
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
