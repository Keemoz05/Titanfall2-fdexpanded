untyped
globalize_all_functions

global const int FDRL_MORTAR_SIZE = 4
table fdrlMortarSquads
table fdrlMortarShields={next=0.0,units=[]}

// Native rocket creation, effects, drift, collision and shield handling. Only
// this variant changes projectile ownership; the launch context stays captured.
var function OnWeaponNpcPrimaryAttack_fd_mortar_hunter(entity weapon, WeaponPrimaryAttackParams attackParams)
{
    entity drone=weapon.GetWeaponOwner()
    entity owner=drone.GetOwner()
    if(!IsValidPlayer(owner) || FDRL_IsCleanup() || !("fdrlDamageContext" in drone.s) || FDRL_Run(owner)!=drone.s.fdrlDamageContext.run || !drone.s.fdrlDamageContext.run.unfinished) return
    entity body=owner.IsTitan() ? owner : owner.GetPetTitan()
    string type=IsValid(body) && IsAlive(body) ? FDRL_TitanType(body) : FDFW_Type(GetActiveTitanLoadout(owner).titanClass)
    weapon.EmitWeaponSound("ShoulderRocket_Salvo_Fire_3P")
    weapon.PlayWeaponEffect($"P_wpn_muzzleflash_smr",$"P_wpn_muzzleflash_smr","muzzle_flash")
    weapon.EmitWeaponNpcSound(LOUD_WEAPON_AI_SOUND_RADIUS_MP,0.2)
    entity missile=weapon.FireWeaponMissile(attackParams.pos,attackParams.dir,1,damageTypes.largeCaliberExp,damageTypes.largeCaliberExp,false,PROJECTILE_NOT_PREDICTED)
    if(IsValid(missile))
    {
        missile.s.fdrlDamageContext <- {run=FDRL_Run(owner),type=type,pilot=false}
        missile.SetOwner(owner)
        EmitSoundOnEntity(missile,"Weapon_Sidwinder_Projectile")
        missile.InitMissileForRandomDriftFromWeaponSettings(attackParams.pos,attackParams.dir)
    }
}

void function FDRL_MortarInit()
{
    if ( GAMETYPE != "fd" ) return
    PrecacheWeapon("mp_weapon_fd_mortar_hunter")
    RegisterWeaponDamageSources({mp_weapon_fd_mortar_hunter="Mortar Hunter Drone"})
}

array<entity> function FDRL_MortarLiving( table squad )
{
    array<entity> living
    foreach ( entity drone in squad.units ) if ( IsValid(drone) && IsAlive(drone) ) living.append(drone)
    return living
}

int function FDRL_MortarPriority( entity enemy )
{
    if ( !IsValid(enemy) || !IsAlive(enemy) || !enemy.IsNPC() || enemy.GetTeam()!=TEAM_IMC ) return 0
    string settings=enemy.GetAISettingsName()
    if ( settings=="npc_spectre_mortar" ) return 3
    if ( enemy.IsTitan() && (settings.find("mortar")!=null || enemy.GetTargetName()=="npc_titan_mortar" || enemy.GetScriptName()=="mortar_titan") ) return 2
    return 1
}

entity function FDRL_MortarTarget( vector origin, entity current )
{
    entity harvester=GetGlobalNetEnt("FD_activeHarvester")
    entity best=null
    int bestPriority=0
    float bestScore=-1000000000000.0
    foreach ( entity enemy in GetNPCArrayOfTeam(TEAM_IMC) )
    {
        int priority=FDRL_MortarPriority(enemy)
        if ( priority==0 ) continue
        if ( priority==1 && (!IsValid(harvester) || DistanceSqr(enemy.GetOrigin(),harvester.GetOrigin())>1800.0*1800.0) ) continue
        float score=-DistanceSqr(origin,enemy.GetOrigin())
        if ( enemy==current ) score+=250000.0
        if ( priority>bestPriority || (priority==bestPriority && score>bestScore) ) { best=enemy; bestScore=score; bestPriority=priority }
    }
    return best
}

bool function FDRL_MortarSight( entity drone, entity target, vector origin )
{
    TraceResults shot=TraceLine(origin,target.GetWorldSpaceCenter(),[drone,target],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
    if(shot.startSolid || shot.fraction<0.999) return false
    // Vortex shields absorb native missiles but are absent from ordinary shot
    // traces. Treat their active front arc as an obstacle for flight planning.
    // The weapon still uses the engine's own shield/collision damage handling.
    if(Time()>=fdrlMortarShields.next)
    {
        fdrlMortarShields.units=GetEntArrayByClass_Expensive("vortex_sphere")
        fdrlMortarShields.next=Time()+0.25
    }
    foreach(entity shield in fdrlMortarShields.units)
    {
        if(!IsValid(shield)) continue
        entity owner=shield.GetOwner()
        if(IsValid(owner) && owner.IsTitan() && !IsValid(shield.e.shieldWallFX) && !IsVortexing(owner)) continue
        if(!IsValid(shield.e.shieldWallFX) && !IsValid(owner)) continue
        if(FDRL_MortarShieldBlocks(shield,origin,target.GetWorldSpaceCenter())) return false
    }
    return true
}

bool function FDRL_MortarShieldBlocks(entity shield,vector start,vector end)
{
    float radius=float(shield.kv.radius)+16.0
    float height=float(shield.kv.height)
    if(radius<=16.0 || height<=0.0) return false
    vector center=shield.GetOrigin()
    vector offset=start-center
    vector direction=end-start
    float a=direction.x*direction.x+direction.y*direction.y
    if(a<0.001) return false
    float b=2.0*(offset.x*direction.x+offset.y*direction.y)
    float c=offset.x*offset.x+offset.y*offset.y-radius*radius
    float discriminant=b*b-4.0*a*c
    if(discriminant<0.0) return false
    float root=sqrt(discriminant)
    vector forward=AnglesToForward(shield.GetAngles())
    float limit=deg_cos(float(shield.kv.bullet_fov)*0.5)
    foreach(float fraction in [(-b-root)/(2.0*a),(-b+root)/(2.0*a)])
    {
        if(fraction<0.0 || fraction>1.0) continue
        vector contact=offset+direction*fraction
        if(contact.z< -16.0 || contact.z>height+16.0) continue
        vector radial=Normalize(<contact.x,contact.y,0>)
        if(DotProduct(radial,forward)>=limit) return true
    }
    return false
}

bool function FDRL_MortarRoute( entity drone, vector goal )
{
    TraceResults route=TraceHull(drone.GetOrigin(),goal,< -24,-24,-24>,<24,24,24>,[drone],drone.GetPhysicsSolidMask(),TRACE_COLLISION_GROUP_NONE)
    return !route.startSolid && route.fraction>=0.999
}

// Bounded candidate search. Move through a clear intermediate point when a roof
// blocks the direct route. Never warp, disable collision, or apply scripted hits.
table function FDRL_MortarGoal( entity drone, entity target, int phase )
{
    vector center=target.GetWorldSpaceCenter()
    for ( int i=0; i<6; i++ )
    {
        int sample=(phase+i)%32
        float angle=float(sample%8)*45.0
        float height=sample<8 ? 64.0 : sample<16 ? 180.0 : sample<24 ? 400.0 : 800.0
        vector goal=center+AnglesToForward(<0,angle,0>)*550.0+<0,0,height>
        if ( !FDRL_MortarSight(drone,target,goal) ) continue
        if ( FDRL_MortarRoute(drone,goal) ) return {ok=true,point=goal}
        vector waypoint=<drone.GetOrigin().x,drone.GetOrigin().y,goal.z>
        if ( FDRL_MortarRoute(drone,waypoint) )
        {
            TraceResults next=TraceHull(waypoint,goal,< -24,-24,-24>,<24,24,24>,[drone],drone.GetPhysicsSolidMask(),TRACE_COLLISION_GROUP_NONE)
            if ( !next.startSolid && next.fraction>=0.999 ) return {ok=true,point=waypoint}
        }
    }
    // A small lateral detour can get out from underneath an overhang.
    vector escape=drone.GetOrigin()+AnglesToForward(<0,float(phase%8)*45.0,0>)*320.0+<0,0,96>
    return {ok=FDRL_MortarRoute(drone,escape),point=escape}
}

void function FDRL_MortarThink( entity drone, table squad, int slot )
{
    drone.EndSignal("OnDestroy")
    drone.EndSignal("OnDeath")
    int phase=slot*2
    float nextMove=0.0
    while ( IsAlive(drone) && !FDRL_IsCleanup() && squad.run.unfinished )
    {
        entity owner=FDRL_MortarOperator(squad)
        if ( !IsValidPlayer(owner) ) { drone.ClearEnemy(); wait 1.0; continue }
        if ( drone.GetOwner()!=owner ) { drone.SetOwner(owner); drone.SetBossPlayer(owner) }
        // Capture the owner's current combat chassis for each new volley. Native
        // projectiles retain that context after death, embark or next-type edits.
        entity body=owner.IsTitan() ? owner : owner.GetPetTitan()
        string type=IsValid(body) && IsAlive(body) ? FDRL_TitanType(body) : FDFW_Type(GetActiveTitanLoadout(owner).titanClass)
        drone.s.fdrlDamageContext <- {run=FDRL_Run(owner),type=type,pilot=false}
        entity target=FDRL_MortarTarget(drone.GetOrigin(),drone.GetEnemy())
        if ( IsValid(target) )
        {
            bool sight=FDRL_MortarSight(drone,target,drone.GetWorldSpaceCenter())
            float horizontal=Distance2D(drone.GetWorldSpaceCenter(),target.GetWorldSpaceCenter())
            bool angle=fabs(drone.GetWorldSpaceCenter().z-target.GetWorldSpaceCenter().z)<=max(120.0,horizontal*0.45)
            float distance=DistanceSqr(drone.GetWorldSpaceCenter(),target.GetWorldSpaceCenter())
            bool ready=sight && angle && distance>=350.0*350.0 && distance<=1400.0*1400.0
            if ( ready )
            {
                if(drone.GetEnemy()!=target) {drone.SetEnemy(target); drone.LockEnemy(target)}
                drone.SetEnemyLKP(target,target.GetOrigin())
            }
            else drone.ClearEnemy()
            // Native drone aim cannot use very steep overhead positions well.
            // Keep a clear, usable shot instead of cycling heights while firing.
            if ( Time()>=nextMove && !ready )
            {
                table goal=FDRL_MortarGoal(drone,target,sight && !angle ? slot*2 : phase)
                phase=(phase+6)%32
                if ( goal.ok ) thread AssaultOrigin(drone,expect vector(goal.point),80.0)
                nextMove=Time()+1.0
            }
        }
        else
        {
            drone.ClearEnemy()
            entity harvester=GetGlobalNetEnt("FD_activeHarvester")
            if ( IsValid(harvester) && Time()>=nextMove )
            {
                vector home=harvester.GetOrigin()+AnglesToForward(<0,slot*90.0,0>)*320.0+<0,0,300>
                if ( FDRL_MortarRoute(drone,home) ) thread AssaultOrigin(drone,home,100.0)
                nextMove=Time()+2.0
            }
        }
        wait 0.5
    }
}

table function FDRL_MortarCreate( entity player, vector origin, var restored = null )
{
    table squad={run=FDRL_Run(player),units=[],busy=true,refreshedWave=-1}
    FDRL_MortarSpawn(squad,player,origin,restored)
    return squad
}

vector function FDRL_MortarSpawnPoint(entity player,vector origin,int slot,array used)
{
    vector ornull point=FDRL_MortarFindLaunch(player,origin,slot,used)
    entity harvester=GetGlobalNetEnt("FD_activeHarvester")
    if(point==null && IsValid(harvester) && harvester.GetOrigin()!=origin)
        point=FDRL_MortarFindLaunch(player,harvester.GetOrigin(),slot,used)
    if(point==null) throw "No clear drone launch position near the buyer or Harvester"
    return expect vector(point)
}

vector ornull function FDRL_MortarFindLaunch(entity player,vector origin,int slot,array used)
{
    for(int sample=0;sample<24;sample++)
    {
        vector point=origin+AnglesToForward(<0,slot*90.0+float(sample%8)*45.0,0>)*(240.0+float(sample/8)*120.0)+<0,0,180.0+float(sample/8)*120.0>
        TraceResults room=TraceHull(point,point,< -24,-24,-24>,<24,24,24>,[player],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
        if(room.startSolid || room.allSolid) continue
        bool occupied=false
        foreach(entity unit in used) if(IsValid(unit) && DistanceSqr(unit.GetOrigin(),point)<100.0*100.0) occupied=true
        if(!occupied) return point
    }
    return null
}

void function FDRL_MortarSpawn(table squad,entity player,vector origin,var restored=null)
{
    if(FDRL_MortarLiving(squad).len()!=0) throw "Mortar Hunter squad still has surviving units"
    squad.busy=true
    squad.units=[]
    try
    {
        int count=restored==null ? FDRL_MORTAR_SIZE : expect array(restored).len()
        for ( int i=0; i<count; i++ )
        {
            vector point=restored==null ? FDRL_MortarSpawnPoint(player,origin,i,expect array(squad.units)) : FDRL_DataVector(restored[i].origin)
            entity drone=FDRL_MortarSpawnDrone(squad,player,point,i)
            if(restored!=null) drone.SetHealth(expect int(restored[i].health))
            squad.units.append(drone)
        }
    }
    catch(ex)
    {
        foreach(entity drone in squad.units) if(IsValid(drone)) drone.Destroy()
        squad.units=[]
        squad.busy=false
        throw ex
    }
    squad.busy=false
}

entity function FDRL_MortarSpawnDrone(table squad,entity player,vector point,int slot)
{
    entity drone=CreateNPCFromAISettings("fd_mortar_hunter_drone",TEAM_MILITIA,point,<0,0,0>)
    try
    {
        drone.SetOwner(player)
        drone.SetBossPlayer(player)
        drone.s.fdrlMortarHunter <- true
        drone.s.fdrlMortarSlot <- slot
        drone.s.fdrlDamageContext <- {run=squad.run,type=FDFW_Type(GetActiveTitanLoadout(player).titanClass),pilot=false}
        DispatchSpawn(drone)
        drone.Minimap_SetCustomState(eMinimapObject_npc.AI_PVEOBJECTIVE)
        drone.Minimap_AlwaysShow(TEAM_MILITIA,null)
        drone.Minimap_SetAlignUpright(true)
        drone.SetHearingSensitivity(0)
        drone.SetAttackMode(true)
        drone.SetTitle("Mortar Hunter Drone")
        thread FDRL_MortarThink(drone,squad,slot)
    }
    catch(ex) { if(IsValid(drone)) drone.Destroy(); throw ex }
    return drone
}

bool function FDRL_MortarNeedsRepair(table squad)
{
    array<entity> living=FDRL_MortarLiving(squad)
    if(living.len()<FDRL_MORTAR_SIZE) return true
    foreach(entity drone in living) if(drone.GetHealth()<drone.GetMaxHealth()) return true
    return false
}

// Add only missing bodies, then heal survivors. Failed launch leaves survivors intact.
bool function FDRL_MortarRestoreFull(entity player,table squad,vector origin)
{
    if(squad.busy) return false
    squad.busy=true
    array<entity> living=FDRL_MortarLiving(squad)
    array<entity> created
    array used
    foreach(entity drone in living) used.append(drone)
    array occupiedSlots
    foreach(int index,entity drone in living) occupiedSlots.append("fdrlMortarSlot" in drone.s ? expect int(drone.s.fdrlMortarSlot) : index)
    try
    {
        while(used.len()<FDRL_MORTAR_SIZE)
        {
            int slot=0
            while(occupiedSlots.contains(slot)) slot++
            if(slot>=FDRL_MORTAR_SIZE) throw "No free drone flight sector"
            vector point=FDRL_MortarSpawnPoint(player,origin,slot,used)
            entity drone=FDRL_MortarSpawnDrone(squad,player,point,slot)
            created.append(drone)
            used.append(drone)
            occupiedSlots.append(slot)
        }
    }
    catch(ex)
    {
        foreach(entity drone in created) if(IsValid(drone)) drone.Destroy()
        squad.busy=false
        print("[FDRL-MORTAR] Repair launch failed: "+ex)
        return false
    }
    squad.units=[]
    foreach(entity drone in used) squad.units.append(drone)
    foreach(entity drone in used) drone.SetHealth(drone.GetMaxHealth())
    squad.busy=false
    return true
}

void function FDRL_MortarStartWave(entity player,int wave)
{
    var run=FDRL_Run(player)
    var squad=FDRL_MortarSquad(run)
    if(!FDRL_MortarOwned(run) || squad==null || squad.refreshedWave==wave) return
    // A retry restores its combat-start condition; it is not a new wave.
    if("retry" in run && run.retry.wave==wave && run.retry.restored) return
    entity harvester=GetGlobalNetEnt("FD_activeHarvester")
    if(FDRL_MortarRestoreFull(player,expect table(squad),IsValid(harvester) ? harvester.GetOrigin() : player.GetOrigin())) squad.refreshedWave=wave
}

bool function FDRL_MortarOwned(var run) { return run!=null && "mortarHunter" in run && expect bool(run.mortarHunter) }
var function FDRL_MortarSquad(var run) { return run in fdrlMortarSquads ? fdrlMortarSquads[run] : null }

// One squad per team. It belongs to the match, so it stays when the buyer leaves.
var function FDRL_MortarTeamSquad()
{
    foreach(var run,var squad in fdrlMortarSquads) return squad
    return null
}
bool function FDRL_MortarTeamOwned()
{
    if(fdrlMortarSquads.len()>0) return true
    foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA)) if(FDRL_MortarOwned(FDRL_Run(player))) return true
    foreach(run in FDRL_AwayRuns()) if(FDRL_MortarOwned(run)) return true
    return false
}
int function FDRL_MortarTeamCount()
{
    var squad=FDRL_MortarTeamSquad()
    return squad==null ? 0 : FDRL_MortarLiving(expect table(squad)).len()
}
// The buyer directs the drones. While the buyer is away, another player does.
entity function FDRL_MortarOperator(table squad)
{
    entity owner=FDRL_PlayerForRun(squad.run)
    if(IsValidPlayer(owner)) return owner
    foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA)) if(IsValidPlayer(player) && FDRL_Run(player)!=null) return player
    return null
}
// Refill a squad whose buyer is away; present buyers refill through FDRL_MortarStartWave.
void function FDRL_MortarStartWaveAway(int wave)
{
    entity harvester=GetGlobalNetEnt("FD_activeHarvester")
    foreach(var run,var squad in clone fdrlMortarSquads)
    {
        if(IsValidPlayer(FDRL_PlayerForRun(run)) || squad.refreshedWave==wave || squad.busy) continue
        if("retry" in run && run.retry.wave==wave && run.retry.restored) continue
        entity operator=FDRL_MortarOperator(expect table(squad))
        if(IsValidPlayer(operator) && IsValid(harvester) && FDRL_MortarRestoreFull(operator,expect table(squad),harvester.GetOrigin())) squad.refreshedWave=wave
    }
}

int function FDRL_MortarCount(var run)
{
    return run in fdrlMortarSquads ? FDRL_MortarLiving(expect table(fdrlMortarSquads[run])).len() : 0
}

array function FDRL_MortarSnapshot(var run)
{
    array result
    if(!(run in fdrlMortarSquads)) return result
    foreach(entity drone in FDRL_MortarLiving(expect table(fdrlMortarSquads[run])))
        result.append({origin=FDRL_VectorData(drone.GetOrigin()),health=drone.GetHealth()})
    return result
}

table function FDRL_MortarCheckpoint(entity player,var run)
{
    var squad=FDRL_MortarSquad(run)
    if(FDRL_MortarOwned(run) && (squad==null || squad.busy)) throw "Mortar Hunter squad is not ready for a checkpoint. Try saving again."
    return {owner=FDRL_PlayerIdentity(player),units=FDRL_MortarSnapshot(run),refreshedWave=squad==null ? -1 : squad.refreshedWave}
}

void function FDRL_MortarResume(entity player,table data)
{
    var run=FDRL_Run(player)
    // Repeated restoration replaces the previous bodies rather than duplicating them.
    FDRL_MortarDestroyRun(run)
    if(!FDRL_MortarOwned(run)) return
    if(data.owner!=FDRL_PlayerIdentity(player)) throw "Mortar Hunter checkpoint belongs to another player"
    table squad=FDRL_MortarCreate(player,player.GetOrigin(),expect array(data.units))
    squad.refreshedWave=expect int(data.refreshedWave)
    FDRL_MortarAttach(player,squad)
}

void function FDRL_MortarDestroyRun(var run)
{
    if(!(run in fdrlMortarSquads)) return
    table squad=expect table(fdrlMortarSquads[run])
    delete fdrlMortarSquads[run]
    foreach(entity drone in squad.units) if(IsValid(drone)) drone.Destroy()
    entity owner=FDRL_PlayerForRun(run)
    if(IsValidPlayer(owner)) ServerToClientStringCommand(owner,"fd_rl_mortar_hint 0")
    squad.units=[]
}

void function FDRL_MortarClearAll()
{
    foreach(var run,var unused in clone fdrlMortarSquads) FDRL_MortarDestroyRun(run)
}

void function FDRL_MortarAttach(entity player,table squad)
{
    fdrlMortarSquads[squad.run] <- squad
    FDRL_MortarBindUse(player)
    thread FDRL_MortarRepairHint(squad)
}

void function FDRL_MortarBindUse(entity player)
{
    if(!("fdrlMortarUse" in player.s))
    {
        AddButtonPressedPlayerInputCallback(player,IN_USE,FDRL_MortarUse)
        player.s.fdrlMortarUse <- true
    }
}

void function FDRL_MortarUse(entity player)
{
    var squad=FDRL_MortarSquad(FDRL_Run(player))
    if(squad==null) squad=FDRL_MortarTeamSquad()
    if(squad!=null) FDRL_MortarRebuild(player,expect table(squad))
}

void function FDRL_MortarRepairHint(table squad)
{
    // Any teammate can repair the team's squad near the Harvester.
    table shown={}
    while(squad.run.unfinished && FDRL_MortarSquad(squad.run)==squad)
    {
        foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA))
        {
            if(!IsValidPlayer(player) || FDRL_Run(player)==null) continue
            FDRL_MortarBindUse(player)
            bool available=FDRL_MortarCanRepair(player,squad)
            bool was=player in shown && expect bool(shown[player])
            if(available || was) ServerToClientStringCommand(player,"fd_rl_mortar_hint "+(available ? "1" : "0"))
            shown[player] <- available
        }
        foreach(var player,var value in clone shown) if(!IsValid(player)) delete shown[player]
        wait 0.25
    }
    foreach(var player,var value in shown) if(IsValid(player) && expect bool(value)) ServerToClientStringCommand(expect entity(player),"fd_rl_mortar_hint 0")
}

bool function FDRL_MortarCanRepair(entity player,table squad)
{
    entity harvester=GetGlobalNetEnt("FD_activeHarvester")
    if(FDRL_MortarSquad(squad.run)!=squad || !IsValidPlayer(player) || !IsAlive(player) || player.IsTitan() || player.IsPhaseShifted() || player.ContextAction_IsActive() || FDRL_CheckpointBusy() || FDRL_IsCleanup() || GetGameState()!=eGameState.Playing ||
        FDRL_Run(player)==null || !FDRL_MortarOwned(squad.run) || squad.busy || !FDRL_MortarNeedsRepair(squad) || !IsValid(harvester) || DistanceSqr(player.GetOrigin(),harvester.GetOrigin())>450.0*450.0) return false
    return true
}

bool function FDRL_MortarRebuild(entity player,table squad)
{
    if(!FDRL_MortarCanRepair(player,squad)) return false
    if(!FDRL_MortarRestoreFull(player,squad,GetGlobalNetEnt("FD_activeHarvester").GetOrigin()))
    { FDRL_Message(player,"No clear drone launch position. Try again near the Harvester."); return false }
    ServerToClientStringCommand(player,"fd_rl_mortar_hint 0")
    return true
}

void function FDRL_MortarRetryRestoreAway(var run)
{
    if(!FDRL_MortarOwned(run) || FDRL_MortarSquad(run)!=null || !("retry" in run)) return
    entity operator=null
    foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA)) if(operator==null && IsValidPlayer(player) && FDRL_Run(player)!=null) operator=player
    if(!IsValidPlayer(operator)) return
    array records="mortar" in run.retry ? expect array(run.retry.mortar) : []
    table squad={run=run,units=[],busy=true,refreshedWave=-1}
    try { FDRL_MortarSpawn(squad,operator,operator.GetOrigin(),records) }
    catch(ex) { print("[FDRL-MORTAR] Away squad restore failed: "+ex); return }
    squad.refreshedWave=run.retry.wave
    FDRL_MortarAttach(operator,squad)
}

void function FDRL_MortarRetryRestore(entity player,table retry)
{
    var run=FDRL_Run(player)
    FDRL_MortarDestroyRun(run)
    if(!FDRL_MortarOwned(run)) return
    array records="mortar" in retry ? expect array(retry.mortar) : []
    table squad=FDRL_MortarCreate(player,player.GetOrigin(),records)
    squad.refreshedWave=retry.wave
    FDRL_MortarAttach(player,squad)
}
