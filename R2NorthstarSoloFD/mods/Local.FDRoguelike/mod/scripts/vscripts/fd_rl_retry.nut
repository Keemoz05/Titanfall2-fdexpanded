untyped
globalize_all_functions

// Purchases start before the shop break. Equipment condition starts at combat.
table function FDRL_NewRetryRecord( int wave )
{
    return { wave=wave, paid=[], earlier=[], shields=0, rodeo=0, newShields=0, newRodeo=0, refunded=false, restored=false,
        inventory=[], equipment=[], frozen=false, removedTitanless=false }
}

void function FDRL_RetryBegin( entity player, int wave )
{
    var run = FDRL_Run(player)
    if ( run == null || ("retry" in run && run.retry.wave == wave) ) return
    array earlier
    foreach ( record in FDRL_CaptureInventoryState(player) ) earlier.append(record.id)
    foreach ( record in FDRL_CaptureEquipment() )
        if ( record.owner == FDRL_PlayerIdentity(player) ) earlier.append(record.id)
    run.retry <- FDRL_NewRetryRecord(wave)
    run.retry.earlier=earlier
    run.retry.shields=player.GetPlayerNetInt("numHarvesterShieldBoost")
    run.retry.rodeo=player.GetPlayerNetInt("numSuperRodeoGrenades")
    run.retry.mortarOwned <- FDRL_MortarOwned(run)
}

void function FDRL_RecordPaid( entity player, string kind, string ref, int cost )
{
    var run = FDRL_Run(player)
    if ( run == null ) return
    if ( !("retry" in run) ) FDRL_RetryBegin(player,expect int(run.prepared))
    run.retry.paid.append({kind=kind,ref=ref,cost=cost})
    if ( ref == "burnmeter_harvester_shield" ) run.retry.newShields++
    if ( ref == "burnmeter_rodeo_grenade" ) run.retry.newRodeo++
}

void function FDRL_RetryChargeUsed( entity player, bool shields )
{
    var run = FDRL_Run(player)
    if ( run == null || !("retry" in run) || run.retry.frozen ) return
    string added = shields ? "newShields" : "newRodeo"
    string earlier = shields ? "shields" : "rodeo"
    if ( run.retry[added] > 0 ) run.retry[added]--
    else run.retry[earlier] = maxint(0,expect int(run.retry[earlier])-1)
}

void function FDRL_RetryFreeze()
{
    array equipment = FDRL_CaptureEquipment()
    foreach ( entity player in GetPlayerArrayOfTeam(TEAM_MILITIA) )
        FDRL_RetryFreezePlayer(player,equipment)
}

// A player who joins during combat gets the same frozen baseline right away.
void function FDRL_RetryJoinBaseline( entity player )
{
    var run = FDRL_Run(player)
    if ( run == null || ("retry" in run && run.retry.wave == run.prepared && run.retry.frozen) ) return
    FDRL_RetryFreezePlayer(player,FDRL_CaptureEquipment())
}

void function FDRL_RetryFreezePlayer( entity player, array equipment )
{
    var run = FDRL_Run(player)
    if ( run == null ) return
    FDRL_RetryBegin(player,expect int(run.prepared))
    var retry = run.retry
    retry.inventory = []
    retry.equipment = []
    foreach ( record in FDRL_CaptureInventoryState(player) )
        if ( retry.earlier.contains(record.id) ) retry.inventory.append(record)
    foreach ( record in equipment )
        if ( record.owner == FDRL_PlayerIdentity(player) && retry.earlier.contains(record.id) ) retry.equipment.append(record)
    retry.shields = minint(expect int(retry.shields),player.GetPlayerNetInt("numHarvesterShieldBoost"))
    retry.rodeo = minint(expect int(retry.rodeo),player.GetPlayerNetInt("numSuperRodeoGrenades"))
    retry.mortar <- "mortarOwned" in retry && retry.mortarOwned ? FDRL_MortarSnapshot(run) : []
    retry.trial <- "trial" in run?clone expect table(run.trial):{}
    retry.trialSeed <- run.seed
    retry.frozen = true
    retry.refunded = false
    retry.restored = false
}

int function FDRL_RetryRefundRun( var run )
{
    if ( !("retry" in run) || run.retry.refunded ) return 0
    FDRL_SyncBuilds(run)
    var retry = run.retry
    retry.refunded = true
    if("trial" in retry) run.trial <- clone expect table(retry.trial)
    if("trialSeed" in retry) run.seed=retry.trialSeed
    int refund = 0
    foreach ( record in retry.paid )
    {
        // Shared infantry remains owned across failure; never refund its fee here.
        if(record.kind=="infantry" || record.kind=="command_titan") continue
        refund += expect int(record.cost)
        if ( record.kind == "augment" )
        {
            if ( record.ref=="titanless" ) retry.removedTitanless <- true
            if ( FDRL_IsPilotCombo(record.ref) )
            {
                if ( "pilotReady" in run ) run.pilotReady = {}
                if ( "pilotActive" in run ) run.pilotActive = {}
            }
            var owned = FDRL_IsPilotAugment(record.ref) ? run.pilotAugments : run.shared.augments
            string augment = record.ref == "salvage_drones" ? "shield_breaker" : expect string( record.ref )
            int index = expect int(owned.find(augment))
            if ( index >= 0 ) owned.remove(index)
            if ( record.ref in run.shared.abilityKeys ) delete run.shared.abilityKeys[record.ref]
            if ( record.ref in run.shared.powerReady ) delete run.shared.powerReady[record.ref]
        }
        else if ( record.kind == "upgrade" ) run.shared.ranks[record.ref] = maxint(0,expect int(run.shared.ranks[record.ref])-1)
        else if ( record.kind == "squad" ) run.mortarHunter <- false
    }
    retry.paid = []
    retry.newShields = 0
    retry.newRodeo = 0
    run.titanless = run.pilotAugments.contains("titanless") || run.shared.augments.contains("titanless")
    FDRL_SyncBuilds(run)
    return refund
}

void function FDRL_RetryRestoreEquipment()
{
    array restore
    bool pending = false
    foreach ( entity player in GetPlayerArrayOfTeam(TEAM_MILITIA) )
    {
        var run = FDRL_Run(player)
        if ( run == null || !("retry" in run) || !run.retry.refunded || run.retry.restored ) continue
        run.retry.restored = true
        foreach ( record in run.retry.equipment ) restore.append(record)
        pending = true
        player.SetPlayerNetInt("numHarvesterShieldBoost",expect int(run.retry.shields))
        player.SetPlayerNetInt("numSuperRodeoGrenades",expect int(run.retry.rodeo))
        waitthread FDRL_RestoreInventoryState(player,expect array(run.retry.inventory))
        if ( "removedTitanless" in run.retry && run.retry.removedTitanless ) { FDRL_UndoTitanless(player); run.retry.removedTitanless=false }
        FDRL_Apply(player)
        FDRL_MortarRetryRestore(player,expect table(run.retry))
    }
    // Team units stay with the match: rebuild a squad whose buyer is away.
    foreach ( run in FDRL_AwayRuns() ) FDRL_MortarRetryRestoreAway(run)
    if ( !pending ) return
    // Replace survivors too, to restore their combat-start resources exactly once.
    FDRL_ClearOwnedEquipment()
    FDRL_RestoreEquipment(restore)
}

bool function FDRL_RetryDataValid( var retry, var players = null )
{
    try
    {
        if ( typeof retry != "table" || typeof retry.wave != "int" || retry.wave < 0 || retry.wave > 20 ||
            typeof retry.paid != "array" || retry.paid.len()>10000 || typeof retry.earlier != "array" || retry.earlier.len()>1000 ||
            typeof retry.shields != "int" || retry.shields < 0 || retry.shields > 100 || typeof retry.rodeo != "int" || retry.rodeo < 0 || retry.rodeo > 100 ||
            typeof retry.newShields != "int" || retry.newShields < 0 || typeof retry.newRodeo != "int" || retry.newRodeo < 0 ||
            typeof retry.refunded != "bool" || typeof retry.restored != "bool" || typeof retry.frozen != "bool" ||
            !FDRL_InventoryStateValid(retry.inventory) || typeof retry.equipment != "array" ) return false
        foreach ( id in retry.earlier ) if ( typeof id != "string" || id.len()<1 || id.len()>100 ) return false
        foreach ( record in retry.paid )
        {
            if ( typeof record != "table" || !["augment","upgrade","armory","squad","infantry","command_titan"].contains(expect string(record.kind)) ||
                typeof record.ref != "string" || typeof record.cost != "int" || record.cost < 1 || record.cost > 5000 ) return false
            if ( record.kind == "augment" && !FDRL_POOL.contains(expect string(record.ref)) && !FDRL_IsRetiredAugment(record.ref) ) return false
            if ( record.kind == "upgrade" && !FDRL_STATS.contains(expect string(record.ref)) ) return false
            if ( record.kind == "squad" && (record.ref!="mortar_hunter" || record.cost!=FDRL_MORTAR_PRICE) ) return false
            if(record.kind=="infantry" && !((record.ref=="militia_squad" && [FDRL_INFANTRY_PRICE,1500].contains(expect int(record.cost))) ||
                (record.ref=="militia_upgrade_1" && record.cost==FDRL_InfantryUpgradePrice(1)) || (record.ref=="militia_upgrade_2" && record.cost==FDRL_InfantryUpgradePrice(2)))) return false
            if(record.kind=="command_titan" && (!["0","1","2"].contains(expect string(record.ref)) || ![FDRL_CommandTitanPrice(0),FDRL_CommandTitanPrice(1),FDRL_CommandTitanPrice(2)].contains(expect int(record.cost)))) return false
            if ( record.kind == "armory" && BurnReward_GetByRef(expect string(record.ref)).ref != record.ref ) return false
        }
        if("trial" in retry && !FDRL_TrialValid(retry.trial)) return false
        if("trialSeed" in retry && (typeof retry.trialSeed!="int" || retry.trialSeed<=0)) return false
        if("mortarOwned" in retry && typeof retry.mortarOwned!="bool") return false
        if("mortar" in retry)
        {
            if(typeof retry.mortar!="array" || retry.mortar.len()>FDRL_MORTAR_SIZE) return false
            foreach(record in retry.mortar)
                if(typeof record!="table" || !FDRL_VectorValid(record.origin) || typeof record.health!="int" || record.health<1 || record.health>250) return false
        }
        return players == null || FDRL_EquipmentDataValid(retry.equipment,expect table(players))
    }
    catch ( ex ) { return false }
}
