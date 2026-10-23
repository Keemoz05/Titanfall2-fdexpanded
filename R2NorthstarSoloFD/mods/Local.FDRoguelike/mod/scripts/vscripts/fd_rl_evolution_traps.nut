untyped
globalize_all_functions
#if SERVER
struct
{
    array sets
    int serial=0
} fdEvoTrips

void function FDRL_EvolutionTripInit()
{
    PrecacheModel($"models/weapons/titan_trip_wire/titan_trip_wire.mdl")
    PrecacheParticleSystem($"P_wpn_lasertrip_beam")
    PrecacheParticleSystem($"P_wpn_lasertrip_base")
    PrecacheParticleSystem($"P_impact_exp_XLG_metal")
}

void function FDRL_EvolutionTripDelete(var set)
{
    if(set.removed) return
    set.removed=true
    foreach(entity fx in set.beams) if(IsValid(fx)) fx.Destroy()
    foreach(entity prop in set.props) if(IsValid(prop)) prop.Destroy()
    if(IsValid(set.source)) set.source.Destroy()
}

void function FDRL_EvolutionTripRemoveOwner(string owner)
{
    foreach(var set in fdEvoTrips.sets) if(set.owner==owner) FDRL_EvolutionTripDelete(set)
}

void function FDRL_EvolutionTripClear()
{
    foreach(var set in fdEvoTrips.sets) FDRL_EvolutionTripDelete(set)
    fdEvoTrips.sets=[]
}

var function FDRL_EvolutionTripCast(entity weapon,WeaponPrimaryAttackParams attack)
{
    entity titan=weapon.GetWeaponOwner()
    entity player=FDRL_TitanOwner(titan)
    if(!IsValidPlayer(player)) return 0
    vector forward=attack.dir
    forward.z=0
    if(LengthSqr(forward)<0.01) forward=AnglesToForward(<0,titan.GetAngles().y,0>)
    forward=Normalize(forward)
    vector right=CrossProduct(forward,<0,0,1>)
    TraceResults aim=TraceLine(attack.pos,attack.pos+attack.dir*900.0,[titan],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
    vector center=aim.endPos
    array points
    foreach(vector offset in [right*-110.0-forward*60.0,forward*100.0,right*110.0-forward*60.0])
    {
        vector probe=center+offset
        TraceResults ground=TraceLine(probe+<0,0,140>,probe-<0,0,800>,[titan],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
        TraceResults clear=TraceLine(titan.GetOrigin()+<0,0,60>,ground.endPos+<0,0,20>,[titan],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
        if(ground.startSolid || ground.fraction>=1.0 || ground.surfaceNormal.z<0.5 || clear.fraction<0.99) return 0
        points.append(FDRL_VectorData(ground.endPos+<0,0,2>))
    }
    string owner=FDRL_PlayerIdentity(player)
    array owned
    foreach(var set in fdEvoTrips.sets) if(!set.removed && set.owner==owner) owned.append(set)
    if(owned.len()>=3) FDRL_EvolutionTripDelete(owned[0])
    table record={kind="evo_trip",id="evo_trip_"+RandomIntRange(1,1000000000)+"_"+(++fdEvoTrips.serial),owner=owner,
        points=points,health=[300,300,300],remaining=1.0,type=FDRL_TitanType(titan)}
    FDRL_EvolutionTripRestore(player,record)
    if(titan.IsPlayer()) PlayerUsedOffhand(titan,weapon)
    return weapon.GetWeaponSettingInt(eWeaponVar.ammo_min_to_fire)
}

void function FDRL_EvolutionTripRestore(entity player,table record)
{
    foreach(var existing in fdEvoTrips.sets) if(!existing.removed && existing.id==record.id) return
    entity source=CreateDamageInflictorHelper(-1.0)
    source.e.onlyDamageEntitiesOnce=true
    source.SetOwner(player)
    source.s.fdrlDamageContext <- {run=FDRL_Run(player),type=record.type,pilot=false}
    table set={id=record.id,owner=record.owner,type=record.type,source=source,points=record.points,props=[],beams=[],removed=false,
        ready=Time()+FDRL_Number(record.remaining),armed=false}
    for(int i=0;i<3;i++)
    {
        entity prop=CreatePropScript($"models/weapons/titan_trip_wire/titan_trip_wire.mdl",FDRL_DataVector(record.points[i]),<0,0,0>,SOLID_VPHYSICS)
        prop.kv.collisionGroup=TRACE_COLLISION_GROUP_BLOCK_WEAPONS
        prop.EnableAttackableByAI(20,0,AI_AP_FLAG_NONE)
        SetTeam(prop,player.GetTeam())
        prop.SetOwner(player)
        prop.SetMaxHealth(300)
        prop.SetHealth(expect int(record.health[i]))
        prop.ClearInvulnerable()
        prop.SetTakeDamageType(DAMAGE_YES)
        prop.SetDamageNotifications(true)
        prop.SetDeathNotifications(true)
        prop.SetArmorType(ARMOR_TYPE_HEAVY)
        prop.e.noOwnerFriendlyFire=true
        prop.Anim_Play("trip_wire_closed_to_open")
        prop.Anim_DisableUpdatePosition()
        AddEntityCallback_OnDamaged(prop,void function(entity pylon,var info)
        {
            entity attacker=DamageInfo_GetAttacker(info)
            if(!IsValid(attacker) || !IsEnemyTeam(pylon.GetTeam(),attacker.GetTeam())) DamageInfo_SetDamage(info,0.0)
        })
        prop.s.fdEvoTrip <- true
        set.props.append(prop)
        PlayLoopFXOnEntity($"P_wpn_lasertrip_base",prop)
    }
    fdEvoTrips.sets.append(set)
}

bool function FDRL_EvolutionTripRecordValid(var record)
{
    try
    {
        if(typeof record!="table" || typeof record.type!="string" || !FDRL_TYPES.contains(expect string(record.type)) ||
            typeof record.points!="array" || record.points.len()!=3 || typeof record.health!="array" || record.health.len()!=3 ||
            !FDRL_SnapshotNumber(record.remaining,0.0,10.0)) return false
        foreach(var point in record.points) if(!FDRL_VectorValid(point)) return false
        foreach(var health in record.health) if(typeof health!="int" || health<1 || health>300) return false
        return true
    }
    catch(ex) {return false}
}

entity function FDRL_EvolutionTripOwner(var set)
{
    if(!IsValid(set.source)) return null
    entity source=expect entity(set.source)
    entity owner=source.GetOwner()
    if(IsValidPlayer(owner) && owner.GetTeam()==TEAM_MILITIA && FDRL_PlayerIdentity(owner)==set.owner) return owner
    foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA))
        if(FDRL_PlayerIdentity(player)==set.owner)
        {
            set.source.SetOwner(player)
            foreach(entity prop in set.props) if(IsValid(prop)) prop.SetOwner(player)
            return player
        }
    return null
}

array function FDRL_EvolutionTripCapture()
{
    array data
    foreach(var set in fdEvoTrips.sets)
    {
        // Offline equipment cannot refer to a missing player in a checkpoint.
        // Keep it in this live session and rebind it if that player reconnects.
        if(set.removed || !IsValidPlayer(FDRL_EvolutionTripOwner(set))) continue
        array health
        bool valid=true
        foreach(entity prop in set.props)
        {
            if(!IsValid(prop) || prop.GetHealth()<=0) {valid=false;break}
            health.append(prop.GetHealth())
        }
        if(!valid) continue
        data.append({kind="evo_trip",id=set.id,owner=set.owner,type=set.type,points=set.points,health=health,remaining=max(0.0,FDRL_Number(set.ready)-Time())})
    }
    return data
}

void function FDRL_EvolutionTripBeams(var set,bool active)
{
    set.armed=active
    // Keep control-point entities alive while the set rearms. Reuse each
    // particle system rather than deleting its endpoint during a running effect.
    if(set.beams.len()>0)
    {
        for(int i=0;i<set.beams.len();i+=2)
            if(IsValid(set.beams[i])) EntFireByHandle(set.beams[i],active?"Start":"Stop","",0.0,null,null)
        return
    }
    if(!active) return
    for(int i=0;i<2;i++)
    {
        entity a=expect entity(set.props[i])
        entity b=expect entity(set.props[i+1])
        entity endpoint=CreateEntity("info_placement_helper")
        SetTargetName(endpoint,UniqueString("fd_evo_trip_end"))
        endpoint.SetOrigin(b.GetOrigin()+<0,0,45>)
        endpoint.SetParent(b,"",true,0.0)
        DispatchSpawn(endpoint)
        entity beam=CreateEntity("info_particle_system")
        beam.kv.cpoint1=endpoint.GetTargetName()
        beam.SetValueForEffectNameKey($"P_wpn_lasertrip_beam")
        beam.kv.start_active=1
        beam.kv.VisibilityFlags=ENTITY_VISIBLE_TO_EVERYONE
        beam.SetOrigin(a.GetOrigin()+<0,0,45>)
        beam.SetAngles(VectorToAngles(b.GetOrigin()-a.GetOrigin()))
        beam.SetParent(a,"",true,0.0)
        DispatchSpawn(beam)
        set.beams.append(beam)
        set.beams.append(endpoint)
    }
}

void function FDRL_EvolutionTripThink()
{
    array<entity> enemies=GetNPCArrayOfEnemies(TEAM_MILITIA)
    enemies.extend(GetPlayerArrayOfEnemies(TEAM_MILITIA))
    for(int index=fdEvoTrips.sets.len()-1;index>=0;index--)
    {
        var set=fdEvoTrips.sets[index]
        bool valid=IsValid(set.source)
        foreach(entity prop in set.props) if(!IsValid(prop) || prop.GetHealth()<=0) valid=false
        if(set.removed || !valid || FDRL_IsCleanup())
        {FDRL_EvolutionTripDelete(set);fdEvoTrips.sets.remove(index);continue}
        entity owner=FDRL_EvolutionTripOwner(set)
        if(!IsValidPlayer(owner))
        {if(set.armed) FDRL_EvolutionTripBeams(set,false);continue}
        if(set.ready>Time()) continue
        if(!set.armed) FDRL_EvolutionTripBeams(set,true)
        bool triggered=false
        for(int i=0;i<2 && !triggered;i++)
        {
            vector a=FDRL_DataVector(set.points[i])+<0,0,45>
            vector b=FDRL_DataVector(set.points[i+1])+<0,0,45>
            float distance=Distance(a,b)
            foreach(entity enemy in enemies)
            {
                if(!IsAlive(enemy) || DistanceSqr(enemy.GetOrigin(),(a+b)*0.5)>1000000.0) continue
                if(OBBIntersectsOBB((a+b)*0.5,VectorToAngles(b-a),< distance * -0.5,-8,-8>,<distance*0.5,8,8>,enemy.GetOrigin(),<0,0,0>,enemy.GetBoundingMins(),enemy.GetBoundingMaxs(),0.0))
                {triggered=true;break}
            }
        }
        if(!triggered) continue
        set.ready=Time()+10.0
        FDRL_EvolutionTripBeams(set,false)
        entity source=expect entity(set.source)
        // Native Tripwire hits each victim once across its three pylons.
        // Reset that native deduplication only for a new activation.
        source.e.damagedEntities.clear()
        foreach(var point in set.points)
        {
            vector origin=FDRL_DataVector(point)
            PlayFX($"P_impact_exp_XLG_metal",origin)
            RadiusDamage(origin,owner,set.source,200,1500,400,400,SF_ENVEXPLOSION_NO_DAMAGEOWNER,0,0,DF_ELECTRICAL,eDamageSourceId.mp_titanability_laser_trip)
        }
    }
}
#endif
