untyped
globalize_all_functions

#if SERVER
table function FDRL_CaptureBodyEffects( entity player )
{
    table data = { stim = 0.0, severity = 0.0, cloak = 0.0, phase = 0.0 }
    if ( "fdrlStimEndsAt" in player.s && StatusEffect_Get( player, eStatusEffect.speed_boost ) > 0.0 )
    {
        data.stim = max( 0.0, expect float( player.s.fdrlStimEndsAt ) - Time() )
        data.severity = player.s.fdrlStimSeverity
    }
    if ( IsCloaked( player ) ) data.cloak = max( 0.0, player.GetCloakEndTime() - Time() )
    if ( player.IsPhaseShifted() ) data.phase = max( 0.0, player.PhaseShiftTimeRemaining() )
    return data
}

bool function FDRL_BodyEffectsValid( var data )
{
    try
    {
        return typeof data == "table" && data.len() == 4 && FDRL_SnapshotNumber( data.stim, 0.0, 604800.0 ) &&
            FDRL_SnapshotNumber( data.severity, 0.0, 1.0 ) && FDRL_SnapshotNumber( data.cloak, 0.0, 604800.0 ) && FDRL_SnapshotNumber( data.phase, 0.0, 604800.0 )
    }
    catch ( ex ) { return false }
}

void function FDRL_RestoreBodyEffects( entity player, table data )
{
    // Resume remaining controllers, without casting attacks or starting cooldowns.
    if ( data.stim > 0.0 && !player.IsTitan() ) StimPlayer( player, FDRL_Number( data.stim ), FDRL_Number( data.severity ) )
    if ( data.cloak > 0.0 && !player.IsTitan() )
    {
        // The old native cleanup must finish before setting a new cloak timer.
        player.Signal( "KillHandleCloakEnd" )
        EnableCloak( player, FDRL_Number( data.cloak ), 0.0 )
    }
    if ( data.phase > 0.0 ) PhaseShift( player, 0.0, FDRL_Number( data.phase ) )
}

bool function FDRL_SnapshotNumber( var value, float low, float high )
{
    return ["int","float"].contains(typeof value) && value >= low && value <= high
}

bool function FDRL_VectorValid( var value )
{
    if(typeof value!="array" || value.len()!=3) return false
    foreach(component in value) if(!FDRL_SnapshotNumber(component,-100000.0,100000.0)) return false
    return true
}

bool function FDRL_SnapshotTimersValid( var value )
{
    if(typeof value!="table" || value.len()>100) return false
    foreach(key,seconds in value)
        if(typeof key!="string" || key.len()>100 || !FDRL_SnapshotNumber(seconds,0.0,604800.0)) return false
    return true
}

bool function FDRL_WeaponDataValid( var value )
{
    try
    {
        if(typeof value!="table" || typeof value.name!="string" || value.name.len()<1 || value.name.len()>100 || typeof value.mods!="array" || value.mods.len()>32) return false
        foreach(mod in value.mods) if(typeof mod!="string" || mod.len()>100) return false
        return typeof value.clip=="int" && value.clip>=-1 && value.clip<=100000 && typeof value.reserve=="int" && value.reserve>=-1 && value.reserve<=100000 && FDRL_SnapshotNumber(value.charge,-1.0,1.0)
    }
    catch(ex) { return false }
}

bool function FDRL_LoadoutDataValid( var value )
{
    try
    {
        if(typeof value!="table" || typeof value.titanClass!="string" || !FDRL_TYPES.contains(FDFW_Type(expect string(value.titanClass)))) return false
        TitanLoadoutDef model=GetAllTitanByClassNoPersist(expect string(value.titanClass))
        table fields=TitanLoadoutDefToTable(model)
        if(value.len()!=fields.len()) return false
        foreach(key,field in fields) if(!(key in value) || typeof field!=typeof value[key]) return false
        return true
    }
    catch(ex) { return false }
}

bool function FDRL_BodyDataValid( var value )
{
    try
    {
        if(typeof value!="table" || typeof value.alive!="bool") return false
        if(!value.alive) return value.len()==1
        if("commandKit" in value && (typeof value.commandKit!="string" || (value.commandKit!="" && !FDRL_CommandKits().contains(expect string(value.commandKit))))) return false
        if(!FDRL_VectorValid(value.origin) || !FDRL_VectorValid(value.angles) || !FDRL_VectorValid(value.velocity) || typeof value.titan!="bool" || typeof value.health!="int" || typeof value.maxHealth!="int" || value.health<1 || value.maxHealth<value.health || value.maxHealth>524287) return false
        if(typeof value.main!="array" || value.main.len()>4 || typeof value.offhands!="table" || value.offhands.len()>10 || typeof value.active!="string" || typeof value.flags!="table" || !FDRL_SnapshotTimersValid(value.remaining)) return false
        foreach(gun in value.main) if(!FDRL_WeaponDataValid(gun)) return false
        array<int> allowed=[OFFHAND_LEFT,OFFHAND_SPECIAL,OFFHAND_ORDNANCE,OFFHAND_ANTIRODEO,OFFHAND_EQUIPMENT,OFFHAND_TITAN_CENTER,OFFHAND_INVENTORY,OFFHAND_MELEE]
        foreach(slot,gun in value.offhands) if(typeof slot!="string" || !allowed.contains((expect string(slot)).tointeger()) || !FDRL_WeaponDataValid(gun)) return false
        foreach(key,flag in value.flags) if(typeof key!="string" || key.find("fdrl")!=0 || !["bool","int","float"].contains(typeof flag)) return false
        if ( "effects" in value && !FDRL_BodyEffectsValid( value.effects ) ) return false
        if ( "shield" in value && ( typeof value.shield != "int" || typeof value.maxShield != "int" || value.shield < 0 || value.shield > value.maxShield || value.maxShield > 524287 ) ) return false
        if(!value.titan) return true
        if(!FDRL_LoadoutDataValid(value.loadout) || typeof value.setFileMods!="array" || value.setFileMods.len()>29 || typeof value.statBaseline!="table") return false
        foreach(mod in value.setFileMods) if(typeof mod!="string" || mod.len()>100) return false
        var baseline=value.statBaseline
        if(typeof baseline.health!="int" || baseline.health<1 || baseline.health>524287 || typeof baseline.shield!="int" || baseline.shield<0 || baseline.shield>524287 || typeof baseline.superior!="bool") return false
        if("fdrlMonarchScaling" in value.flags && (typeof value.flags.fdrlMonarchScaling!="int" || value.flags.fdrlMonarchScaling<0 || value.flags.fdrlMonarchScaling>7)) return false
        if(typeof value.aegisRank!="int" || value.aegisRank<1 || value.aegisRank>20 || typeof value.doomed!="bool" || typeof value.shield!="int" || typeof value.maxShield!="int" || value.shield<0 || value.shield>value.maxShield || value.maxShield>524287) return false
        if(typeof value.energy!="int" || value.energy<0 || value.energy>100000 || !FDRL_SnapshotNumber(value.core,0.0,4.0) || !FDRL_SnapshotNumber(value.dodge,0.0,100.0) || typeof value.passives!="array" || value.passives.len()>100) return false
        foreach(passive in value.passives) if(typeof passive!="int" || passive<0 || passive>=ePassives.PAS_NUMBER) return false
        return true
    }
    catch(ex) { return false }
}

bool function FDRL_InventoryStateValid( var items )
{
    try
    {
        if ( typeof items != "array" || items.len()>100 ) return false
        array ids
        foreach ( record in items )
        {
            if ( typeof record != "table" || typeof record.ref != "string" || BurnReward_GetByRef(expect string(record.ref)).ref != record.ref ||
                typeof record.id != "string" || record.id.len()<1 || record.id.len()>100 || ids.contains(record.id) ||
                typeof record.round != "int" || record.round < -1 || record.round > 20 || typeof record.kills != "int" || record.kills<0 ) return false
            ids.append(record.id)
        }
        return true
    }
    catch ( ex ) { return false }
}

bool function FDRL_EquipmentDataValid( var data, table players )
{
    try
    {
        if ( typeof data != "array" || data.len() > 100 ) return false
        array ids
        foreach ( record in data )
        {
            if ( typeof record != "table" || !["turret","drone","arc","evo_trip"].contains(expect string(record.kind)) ||
                typeof record.owner != "string" || !(record.owner in players) ) return false
            if ( "id" in record )
            {
                if ( typeof record.id != "string" || record.id.len()<1 || record.id.len()>100 || ids.contains(record.id) ) return false
                ids.append(record.id)
            }
            if ( record.kind == "evo_trip" )
            {
                // Accept retired Tripwire records from old checkpoints.
                if (!("id" in record) || typeof record.type!="string" || !FDRL_TYPES.contains(expect string(record.type)) ||
                    typeof record.points!="array" || record.points.len()!=3 || typeof record.health!="array" || record.health.len()!=3 ||
                    !FDRL_SnapshotNumber(record.remaining,0.0,10.0)) return false
                foreach(var point in record.points) if(!FDRL_VectorValid(point)) return false
                foreach(var health in record.health) if(typeof health!="int" || health<1 || health>300) return false
                int count=0
                foreach(var item in data) if(item.kind=="evo_trip" && item.owner==record.owner) count++
                if(count>3) return false
                continue
            }
            if ( record.kind == "arc" )
            {
                if ( !("id" in record) || !FDRL_VectorValid(record.origin) || !FDRL_VectorValid(record.angles) ||
                    !FDRL_SnapshotNumber(record.remaining,0.0,14.0) || typeof record.reward != "string" || BurnReward_GetByRef(expect string(record.reward)).ref != record.reward ||
                    typeof record.round != "int" || record.round<0 || record.round>20 ) return false
                continue
            }
            if ( !FDRL_BodyDataValid(record.body) || !record.body.alive || record.body.titan ) return false
            if ( record.kind == "turret" )
            {
                if ( typeof record.settings != "string" || Dev_GetAISettingByKeyField_Global(expect string(record.settings),"BaseClass") != "npc_turret_sentry" ||
                    typeof record.reward != "string" || record.reward.len()>100 || typeof record.round != "int" || record.round<0 || record.round>20 ||
                    typeof record.kills != "int" || record.kills<0 || ("disabled" in record && typeof record.disabled != "bool") ) return false
                if ( record.reward != "" && BurnReward_GetByRef(expect string(record.reward)).ref != record.reward ) return false
            }
            else if ( !FDRL_SnapshotNumber(record.remaining,0.0,30.0) ) return false
            if ( typeof record.context != "table" || typeof record.context.pilot != "bool" || !FDRL_TYPES.contains(expect string(record.context.type)) ) return false
        }
        return true
    }
    catch ( ex ) { return false }
}

bool function FDRL_PowersDataValid( var data )
{
    try
    {
        if(typeof data!="table" || !FDRL_SnapshotNumber(data.flight,0.0,6.0) || !FDRL_SnapshotNumber(data.flightElapsed,0.0,6.0) || !FDRL_SnapshotNumber(data.dash,0.0,604800.0) || typeof data.walls!="array" || data.walls.len()>100) return false
        foreach(wall in data.walls)
            if(typeof wall!="table" || !FDRL_VectorValid(wall.origin) || !FDRL_VectorValid(wall.angles) || !FDRL_SnapshotNumber(wall.duration,0.0,604800.0) || typeof wall.health!="int" || wall.health<1 || wall.health>524287) return false
        return true
    }
    catch(ex) { return false }
}

bool function FDRL_ValidateRunSnapshot( var run )
{
    try
    {
        if ( typeof run != "table" ) return false
        if (!FDRL_EvolutionDataValid(run.shared)) return false
        if("pilotDashPower" in run && !FDRL_SnapshotNumber(run.pilotDashPower,0.0,100.0)) return false
        if("initialCoins" in run && typeof run.initialCoins!="bool") return false
        if ( "mortarHunter" in run && typeof run.mortarHunter!="bool" ) return false
        if("rewardCards" in run && typeof run.rewardCards!="bool") return false
        if("trial" in run && !FDRL_TrialValid(run.trial)) return false
        table model=FDRL_NewRun()
        foreach ( key,value in model ) if(!["initialCoins","rewardCards","trial"].contains(expect string(key))) if ( !(key in run) || typeof run[key]!=typeof value ) return false
        if ( run.prepared < -1 || run.prepared>20 || run.claimed < -1 || run.claimed>run.prepared || run.waveEarnings<0 || run.retries<0 || run.retries>3 || run.loadoutIndex<0 || run.loadoutIndex>8 ) return false
        if ( !FDRL_TYPES.contains(expect string(run.defender)) ) return false
        if ( typeof run.reward.active!="bool" || typeof run.reward.opening!="int" || run.reward.opening<0 ) return false
        foreach(revision in run.reward.revisions) if(typeof revision!="int" || revision<0) return false
        foreach(key,value in model.shared) if(!(key in run.shared) || typeof value!=typeof run.shared[key]) return false
        foreach(key,value in run.shared.notified) if(typeof key!="string" || key.len()>100 || typeof value!="bool") return false
        // Read old 18-slot records without deleting saves; SyncBuilds replaces
        // their keys with the current nine-power acquisition-order layout.
        foreach(key,value in run.shared.abilityKeys) if(typeof key!="string" || (!FDRL_POOL.contains(expect string(key)) && !FDRL_IsRetiredAugment(key)) || typeof value!="int" || value<1 || value>18) return false
        foreach ( string type in FDRL_TYPES )
        {
            var build=run.builds[type]
            foreach(key,value in model.builds[type]) if(!(key in build) || typeof value!=typeof build[key]) return false
        }
        if ( typeof run.completed!="int" || typeof run.nextWave!="int" || typeof run.cash!="int" || typeof run.seed!="int" || run.completed < 0 || run.completed > 20 || run.nextWave < 0 || run.nextWave > 20 || run.cash < 0 || run.seed <= 0 ) return false
        if ( !FDRL_TYPES.contains(expect string(run.equipped)) ) return false
        foreach ( string key in FDRL_STATS )
        {
            if(key=="fire_rate" && !(key in run.shared.ranks)) continue
            if ( typeof run.shared.ranks[key] != "int" || run.shared.ranks[key] < 0 || run.shared.ranks[key] > 5 ) return false
        }
        array<string> owned
        foreach ( id in run.shared.augments )
        {
            if ( typeof id != "string" || (!FDRL_POOL.contains(expect string(id)) && !FDRL_IsRetiredAugment(id)) || (FDRL_IsPilotAugment(id) && id!="titanless") || owned.contains(expect string(id)) ) return false
            owned.append(expect string(id))
        }
        int combos=0
        foreach ( id in run.pilotAugments )
        {
            if ( !FDRL_IsPilotAugment(expect string(id)) || owned.contains(expect string(id)) ) return false
            owned.append(expect string(id))
            if(FDRL_IsPilotCombo(expect string(id))) combos++
        }
        if(combos>1) return false
        if ( run.reward.cards.len() != 0 && run.reward.cards.len() != 3 ) return false
        if ( run.reward.used.len() != 3 || run.reward.revisions.len() != 3 ) return false
        foreach ( value in run.reward.used ) if ( typeof value != "int" || (value != 0 && value != 1) ) return false
        foreach ( string type in FDRL_TYPES ) if ( !(type in run.builds) || typeof run.builds[type].lastStandUsed != "bool" || typeof run.builds[type].encoreReady != "bool" ) return false
        foreach(id in run.reward.cards) if(typeof id!="string" || (!FDRL_POOL.contains(expect string(id)) && !FDRL_IsGold(id) && !FDRL_IsRetiredAugment(id) && id!="cash")) return false
        if(!FDRL_SnapshotTimersValid(run.shared.powerReady) || !FDRL_SnapshotTimersValid(run.shared.timers)) return false
        if("pilotReady" in run && !FDRL_SnapshotTimersValid(run.pilotReady)) return false
        if("pilotActive" in run && !FDRL_SnapshotTimersValid(run.pilotActive)) return false
        if ( "retry" in run && !FDRL_RetryDataValid(run.retry) ) return false
        return FDRL_MonarchSnapshotValid( run.monarch )
    }
    catch ( ex ) { return false }
}

void function FDRL_RestoreWeapon( entity weapon, table data )
{
    weapon.SetMods(FDRL_CleanRestoredMods(expect array(data.mods)))
    if ( weapon.GetWeaponSettingInt(eWeaponVar.ammo_clip_size) > 0 ) weapon.SetWeaponPrimaryClipCount(expect int(data.clip))
    if ( data.reserve>=0 ) weapon.SetWeaponPrimaryAmmoCount(expect int(data.reserve))
    if ( weapon.IsChargeWeapon() && data.charge >= 0.0 ) weapon.SetWeaponChargeFractionForced(FDRL_Number(data.charge))
}

array<string> function FDRL_CleanRestoredMods( array data )
{
    array<string> clean
    foreach ( mod in data ) if ( (expect string(mod)).find("fdrl_curse_")!=0 && (expect string(mod)).find("fdrl_monarch_")!=0 ) clean.append(expect string(mod))
    return clean
}

void function FDRL_RestoreBodyValues( entity body, table data )
{
    body.SetOrigin(FDRL_DataVector(data.origin))
    body.SetAngles(FDRL_DataVector(data.angles))
    body.SetVelocity(FDRL_DataVector(data.velocity))
    foreach ( entity weapon in body.GetMainWeapons() ) body.TakeWeaponNow(weapon.GetWeaponClassName())
    foreach ( gun in data.main ) body.GiveWeapon(expect string(gun.name),FDRL_CleanRestoredMods(expect array(gun.mods)))
    foreach ( entity weapon in body.GetMainWeapons() )
        foreach ( gun in data.main ) if ( weapon.GetWeaponClassName() == gun.name ) FDRL_RestoreWeapon(weapon,expect table(gun))
    foreach(int slot in [OFFHAND_LEFT,OFFHAND_SPECIAL,OFFHAND_ORDNANCE,OFFHAND_ANTIRODEO,OFFHAND_EQUIPMENT,OFFHAND_TITAN_CENTER,OFFHAND_INVENTORY,OFFHAND_MELEE])
        if(!(string(slot) in data.offhands) && IsValid(body.GetOffhandWeapon(slot))) body.TakeOffhandWeapon(slot)
    foreach ( slot, gun in data.offhands )
    {
        int index = (expect string(slot)).tointeger()
        entity weapon = body.GetOffhandWeapon(index)
        if ( !IsValid(weapon) || weapon.GetWeaponClassName() != gun.name )
        {
            if ( IsValid(weapon) ) body.TakeOffhandWeapon(index)
            body.GiveOffhandWeapon(expect string(gun.name),index,FDRL_CleanRestoredMods(expect array(gun.mods)))
            weapon = body.GetOffhandWeapon(index)
        }
        FDRL_RestoreWeapon(weapon,expect table(gun))
    }
    if ( data.active != "" ) body.SetActiveWeaponByName(expect string(data.active))
    body.SetMaxHealth(expect int(data.maxHealth))
    body.SetHealth(expect int(data.health))
    if ( !body.IsTitan() )
    {
        if ( "shield" in data )
        {
            body.SetShieldHealthMax( expect int( data.maxShield ) )
            body.SetShieldHealth( expect int( data.shield ) )
        }
        return
    }
    entity soul = body.GetTitanSoul()
    foreach ( passive, owned in clone soul.passives ) if ( owned ) TakePassive(soul,expect int(passive))
    foreach ( passive in data.passives ) GivePassive(soul,expect int(passive))
    foreach ( key, value in data.flags ) if(key!="fdrlMonarchScaling") soul.s[key] <- value
    foreach ( key, value in data.remaining ) soul.s[key] <- Time()+FDRL_Number(value)
    soul.SetShieldHealthMax(expect int(data.maxShield))
    soul.SetShieldHealth(expect int(data.shield))
    if ( data.doomed ) body.SetDoomed()
    // Native doom entry can change health. Reapply the saved amount afterward.
    body.SetMaxHealth(expect int(data.maxHealth))
    body.SetHealth(expect int(data.health))
    soul.SetShieldHealth(expect int(data.shield))
    int difference = expect int(data.energy)-body.GetSharedEnergyCount()
    if ( difference > 0 ) body.AddSharedEnergy(difference)
    else if ( difference < 0 ) body.TakeSharedEnergy(-difference)
    SoulTitanCore_SetNextAvailableTime(soul,FDRL_Number(data.core))
    if ( body.IsPlayer() ) body.Server_SetDodgePower(FDRL_Number(data.dodge))
    if ( "fdrlMonarchScaling" in data.flags && data.flags.fdrlMonarchScaling > 0 )
    {
        // Old body records contain enlarged capacities. Keep native baselines and
        // clamp existing resources, without converting removed capacity to healing.
        if ( !data.doomed ) body.SetMaxHealth(expect int(data.statBaseline.health))
        body.SetHealth(minint(body.GetHealth(),body.GetMaxHealth()))
        soul.SetShieldHealthMax(expect int(data.statBaseline.shield))
        soul.SetShieldHealth(minint(expect int(data.shield),soul.GetShieldHealthMax()))
        soul.s.fdrlMonarchScaling <- 0
    }
}

void function FDRL_RestorePlayerBody( entity player, table snapshot )
{
    player.EndSignal("OnDestroy")
    while ( !IsAlive(player) || player.ContextAction_IsActive() || player.GetParent() != null ) WaitFrame()
    local data = snapshot.body
    if ( data.alive && data.titan )
    {
        TitanLoadoutDef loadout = GetBaseTitanByClassNoPersist("ion")
        TableToTitanLoadoutInplace(loadout,expect table(data.loadout))
        loadout.setFileMods = UntypedArrayToStringArray(expect array(data.setFileMods))
        entity npc = CreateAutoTitanForPlayer_FromTitanLoadout(player,loadout,FDRL_DataVector(data.origin),FDRL_DataVector(data.angles))
        npc.s.fdrlSavedAegisRank <- data.aegisRank
        DispatchSpawn(npc)
        FDRL_RestoreStatBaseline(npc,expect table(data.statBaseline))
        PilotBecomesTitan(player,npc)
        npc.Destroy() // as stock does: the soulless NPC body must not stay behind
        wait 3.0
        while ( player.ContextAction_IsActive() || player.GetParent() != null ) WaitFrame()
    }
    FDRL_PilotDashRestore(player)
    FDRL_Apply(player)
    if ( data.alive ) FDRL_RestoreBodyValues(player,expect table(data))
    if ( snapshot.pet.alive )
    {
        local pet = snapshot.pet
        TitanLoadoutDef loadout = GetBaseTitanByClassNoPersist("ion")
        TableToTitanLoadoutInplace(loadout,expect table(pet.loadout))
        loadout.setFileMods = UntypedArrayToStringArray(expect array(pet.setFileMods))
        entity npc = CreateAutoTitanForPlayer_FromTitanLoadout(player,loadout,FDRL_DataVector(pet.origin),FDRL_DataVector(pet.angles))
        npc.s.fdrlSavedAegisRank <- pet.aegisRank
        DispatchSpawn(npc)
        FDRL_RestoreStatBaseline(npc,expect table(pet.statBaseline))
        FDRL_Apply(player)
        FDRL_RestoreBodyValues(npc,expect table(pet))
    }
    PlayerEarnMeter_SetOwnedFrac(player,FDRL_Number(snapshot.meter))
    FDPowers_Restore(player,expect table(snapshot.powers))
    if ( data.alive && "effects" in data ) FDRL_RestoreBodyEffects( player, expect table( data.effects ) )
}

array function FDRL_CaptureEquipment()
{
    array result
    foreach ( entity turret in GetNPCArrayByClass("npc_turret_sentry") )
        if ( IsAlive(turret) && IsValidPlayer(turret.GetBossPlayer()) && turret.GetTeam() == TEAM_MILITIA )
        {
            var context=FDRL_DamageContext(turret)
            if(context==null) context=FDRL_DamageContext(turret.GetBossPlayer())
            result.append({ kind="turret", owner=FDRL_PlayerIdentity(turret.GetBossPlayer()), settings=turret.GetAISettingsName(), body=FDRL_BodyData(turret), reward=turret.e.burnReward, round=turret.e.fd_roundDeployed, kills=int(turret.kv.killCount), context={type=context.type,pilot=context.pilot}, id=FDRL_EquipmentID(turret), disabled=turret.GetHealth()==1 })
        }
    foreach ( entity drone in GetNPCArrayByClass( "npc_drone" ) )
    {
        if ( !IsAlive( drone ) || !( "fdrlSalvageExpires" in drone.s ) || drone.GetTeam() != TEAM_MILITIA ) continue
        var context = FDRL_DamageContext( drone )
        if ( context == null ) continue
        entity owner = FDRL_PlayerForRun( context.run )
        if ( !IsValidPlayer( owner ) ) continue
        float remaining = max( 0.0, expect float( drone.s.fdrlSalvageExpires ) - Time() )
        if ( remaining <= 0.0 ) continue
        result.append( { kind = "drone", owner = FDRL_PlayerIdentity( owner ), body = FDRL_BodyData( drone ), id = FDRL_EquipmentID(drone), remaining = remaining,
            context = { type = context.type, pilot = context.pilot } } )
    }
    foreach ( entity trap in GetProjectileArray() )
    {
        if ( !IsValid(trap) || !("fdrlArcTrap" in trap.s) || !IsValidPlayer(trap.GetOwner()) || trap.GetTeam()!=TEAM_MILITIA ) continue
        result.append({kind="arc",id=FDRL_EquipmentID(trap),owner=FDRL_PlayerIdentity(trap.GetOwner()),origin=FDRL_VectorData(trap.GetOrigin()),
            angles=FDRL_VectorData(trap.GetAngles()),reward=trap.e.burnReward,round=trap.e.fd_roundDeployed,
            remaining="fdrlArcReady" in trap.s ? max(0.0,FDRL_Number(trap.s.fdrlArcReady)-Time()) : 0.0})
    }
    return result
}

string function FDRL_EquipmentID( entity ent )
{
    if ( !("fdrlEquipmentID" in ent.s) ) ent.s.fdrlEquipmentID <- "equipment_" + RandomIntRange(1,1000000000) + "_" + RandomIntRange(1,1000000000)
    return expect string(ent.s.fdrlEquipmentID)
}

void function FDRL_SetEquipmentID( entity ent, string id ) { ent.s.fdrlEquipmentID <- id }
void function FDRL_CopyEquipmentIdentity( entity destination, entity source ) { FDRL_SetEquipmentID(destination,FDRL_EquipmentID(source)) }

void function FDRL_ClearOwnedEquipment()
{
    foreach ( entity turret in GetNPCArrayByClass("npc_turret_sentry") )
        if ( IsValid(turret) && IsValidPlayer(turret.GetBossPlayer()) && turret.GetTeam()==TEAM_MILITIA ) turret.Destroy()
    foreach ( entity trap in GetProjectileArray() )
        if ( IsValid(trap) && "fdrlArcTrap" in trap.s && trap.GetTeam()==TEAM_MILITIA )
        { trap.s.fdrlSilentRemoval <- true; trap.Destroy() }
    foreach ( entity drone in GetNPCArrayByClass("npc_drone") )
        if ( IsValid(drone) && "fdrlSalvageExpires" in drone.s && drone.GetTeam()==TEAM_MILITIA ) drone.Destroy()
}

void function FDRL_RestoreEquipment( array data )
{
    foreach(int index, record in data)
    {
        if ( record.kind == "evo_trip" ) continue
        if(!["turret","drone","arc"].contains(expect string(record.kind))) throw "Unknown deployed-equipment snapshot"
        entity owner=null
        foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA))
            if(FDRL_PlayerIdentity(player)==record.owner) owner=player
        if(!IsValidPlayer(owner)) throw "Deployed-equipment owner has not joined the resumed team"
        string id = "id" in record ? expect string(record.id) : "legacy_" + record.owner + "_" + record.kind + "_" + index
        bool exists = false
        foreach ( existing in FDRL_CaptureEquipment() )
            if ( "id" in existing && existing.id == id ) exists = true
        if ( exists ) continue
        if ( record.kind == "arc" ) { FDRL_CreateArcTrap(owner,expect table(record)); continue }
        if ( record.kind == "drone" )
        {
            if ( record.remaining <= 0.0 ) continue
            entity drone = CreateRocketDrone( TEAM_MILITIA, FDRL_DataVector( record.body.origin ), FDRL_DataVector( record.body.angles ) )
            drone.s.fdrlEquipmentID <- id
            drone.s.fdrlDamageContext <- { run = FDRL_Run( owner ), type = record.context.type, pilot = record.context.pilot }
            drone.s.fdrlSalvageExpires <- Time() + FDRL_Number( record.remaining )
            DispatchSpawn( drone )
            FDRL_RestoreBodyValues( drone, expect table( record.body ) )
            thread FDRL_SalvageDroneLifetime( drone )
            continue
        }
        entity turret=CreateNPCFromAISettings(expect string(record.settings),TEAM_MILITIA,FDRL_DataVector(record.body.origin),FDRL_DataVector(record.body.angles))
        turret.SetOwner(owner)
        turret.SetBossPlayer(owner)
        turret.s.fdrlEquipmentID <- id
        turret.s.fdrlRestoredEquipment <- true
        turret.s.fdrlDamageContext <- {run=FDRL_Run(owner),type=record.context.type,pilot=record.context.pilot}
        turret.e.burnReward=expect string(record.reward)
        turret.e.fd_roundDeployed=expect int(record.round)
        turret.kv.killCount=expect int(record.kills)
        turret.StartDeployed()
        DispatchSpawn(turret)
        FDRL_RestoreBodyValues(turret,expect table(record.body))
        turret.kv.killCount=expect int(record.kills)
        FDRL_TrackRestoredTurret(owner,turret)
        if ( ("disabled" in record && record.disabled) || record.body.health==1 ) FDRL_RestoreDisabledTurret(turret)
        // The normal FD spawn callback starts its refund controller once.
    }
}
#endif
