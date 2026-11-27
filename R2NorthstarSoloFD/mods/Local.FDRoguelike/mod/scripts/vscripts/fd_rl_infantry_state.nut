untyped
globalize_all_functions

// Persist only values. Entities and in-flight callbacks belong to the current map.
global const int FDRL_INFANTRY_PRICE = 500
global const int FDRL_INFANTRY_UPGRADE_PRICE = 500
global const int FDRL_INFANTRY_UPGRADE_FINAL_PRICE = 750
global const int FDRL_INFANTRY_SIZE = 20
global const int FDRL_INFANTRY_ENGINEER = 6
global const int FDRL_INFANTRY_TECHNICIAN = 7
global const int FDRL_INFANTRY_BATCH_SIZE = 10
global const float FDRL_INFANTRY_ROUTE_RETRY = 5.0

int function FDRL_InfantryCapacity(table state)
{
    if(!("rank" in state) || state.rank==2) return FDRL_INFANTRY_SIZE
    return state.version==4 && state.rank==1?12:10
}

bool function FDRL_InfantrySlotUnlocked(table state,int slot)
{
    if(state.version==4 && state.rank==0)
        return slot<12 && slot!=FDRL_INFANTRY_ENGINEER && slot!=FDRL_INFANTRY_TECHNICIAN
    return slot<FDRL_InfantryCapacity(state)
}

// Militia upgrades: rank 1 costs 500, rank 2 costs 750.
int function FDRL_InfantryUpgradePrice(int rank) { return rank>=2?FDRL_INFANTRY_UPGRADE_FINAL_PRICE:FDRL_INFANTRY_UPGRADE_PRICE }
float function FDRL_InfantryInterval(table state) { return 50.0-10.0*expect int(state.rank) }
bool function FDRL_InfantryArchers(table state) { return !("rank" in state) || state.rank>=1 }
float function FDRL_InfantrySeconds(var value) { return typeof value=="float"?expect float(value):float(expect int(value)) }

bool function FDRL_InfantryImmediate(table state)
{
    foreach(var record in state.slots) if(record.pending && !record.delivered) return true
    return false
}

void function FDRL_InfantryPending(table state)
{
    state.pending=false
    foreach(var record in state.slots) if(record.pending) state.pending=true
}

table function FDRL_InfantryEmptySlot(bool pending)
{
    return {health=0,origin=[0.0,0.0,0.0],angles=[0.0,0.0,0.0],delivered=false,pending=pending}
}

int function FDRL_InfantryHealth(int slot)
{
    return slot==FDRL_INFANTRY_ENGINEER || slot==FDRL_INFANTRY_TECHNICIAN ? 75 : 50
}

string function FDRL_InfantryRole(int slot)
{
    if(slot==FDRL_INFANTRY_ENGINEER) return "Shield engineer"
    if(slot==FDRL_INFANTRY_TECHNICIAN) return "Titan technician"
    return "Rifleman"
}

table function FDRL_InfantryNewState(string buyer, int wave)
{
    table state={version=4,rank=0,refill=false,reinforce=0.0,routeRetry=0.0,
        buyer=buyer,price=FDRL_INFANTRY_PRICE,paid=true,everDelivered=false,
        refunded=false,serviceWave=wave,dispatchWave=-1,slots=[],dome=0.0,battery=0.0,pending=true,order="defend"}
    for(int slot=0;slot<FDRL_INFANTRY_SIZE;slot++)
        state.slots.append(FDRL_InfantryEmptySlot(FDRL_InfantrySlotUnlocked(state,slot)))
    return state
}

table function FDRL_InfantryUpgradeState(table state)
{
    if(!("order" in state)) state.order <- "defend"
    if(state.version==4 || (state.version==3 && state.rank==0)) return FDRL_InfantryClampHealth(state)
    if(state.version==3)
    {
        // Keep the old specialists and their casualties. Rank one now has two
        // more seats, so only queue the newly available riflemen.
        state.version=4
        if(state.rank==1 && !state.refunded)
            for(int slot=10;slot<12;slot++) state.slots[slot].pending=true
        FDRL_InfantryPending(state)
        return FDRL_InfantryClampHealth(state)
    }
    if(state.version==1)
    {
        bool pending=!expect bool(state.refunded)
        state.slots[5]=FDRL_InfantryEmptySlot(pending)
        state.slots[8]=FDRL_InfantryEmptySlot(pending)
        for(int i=9;i<FDRL_INFANTRY_SIZE;i++) state.slots.append(FDRL_InfantryEmptySlot(pending))
        if("grenades" in state)
        {
            state.grenades[5]=0.0; state.grenades[8]=0.0
            for(int i=9;i<FDRL_INFANTRY_SIZE;i++) state.grenades.append(0.0)
        }
    }
    // Existing purchases retain their full roster and equipment without a fee.
    state.rank <- 2
    state.refill <- false
    state.reinforce <- 0.0
    state.routeRetry <- 0.0
    state.version=4
    foreach(var record in state.slots)
        if(record.pending && record.delivered) state.refill=true
    if(state.refill) state.reinforce=FDRL_InfantryInterval(state)
    FDRL_InfantryReinforce(state)
    FDRL_InfantryPending(state)
    return FDRL_InfantryClampHealth(state)
}

table function FDRL_InfantryClampHealth(table state)
{
    // Keep old saves readable without restoring the old higher health caps.
    // Wounded survivors below the new cap stay wounded; casualties stay dead.
    foreach(int slot,var record in state.slots)
        record.health=minint(expect int(record.health),FDRL_InfantryHealth(slot))
    return state
}

// A manifest is immutable during its flight. The live squad owns the busy guard.
array function FDRL_InfantryReserve(table state, int wave,bool replacements=false)
{
    array missing
    array failed
    if(state.refunded) return missing
    if(replacements && (!state.refill || state.reinforce>0.0)) return missing
    foreach(int slot,var record in state.slots)
        if(FDRL_InfantrySlotUnlocked(state,slot) && record.pending && record.health==0 && record.delivered==replacements)
        {
            missing.append(slot)
            if("deliveryFailures" in state && state.deliveryFailures[slot]>0) failed.append(slot)
        }
    if(failed.len()) missing=failed
    if(missing.len()) state.dispatchWave=wave
    return expect array(missing.slice(0,minint(missing.len(),FDRL_INFANTRY_BATCH_SIZE)))
}

bool function FDRL_InfantryReinforce(table state)
{
    if(state.refunded) return false
    bool casualties=false
    foreach(int slot,var record in state.slots)
    {
        if(record.health==0 && record.delivered && FDRL_InfantrySlotUnlocked(state,slot)) casualties=true
    }
    if(!casualties) { state.refill=false; state.reinforce=0.0; return false }
    bool started=!expect bool(state.refill)
    state.refill=true
    if(started) state.reinforce=FDRL_InfantryInterval(state)
    foreach(int slot,var record in state.slots)
        if(FDRL_InfantrySlotUnlocked(state,slot) && record.health==0) record.pending=true
    FDRL_InfantryPending(state)
    return started
}

void function FDRL_InfantryApplyUpgrade(table state)
{
    float remaining=FDRL_InfantrySeconds(state.reinforce)
    table previous=clone state
    state.rank++
    state.version=4
    if(state.refill) state.reinforce=max(0.0,remaining-(FDRL_InfantryInterval(previous)-FDRL_InfantryInterval(state)))
    for(int slot=0;slot<FDRL_INFANTRY_SIZE;slot++)
        if(FDRL_InfantrySlotUnlocked(state,slot) && !FDRL_InfantrySlotUnlocked(previous,slot)) state.slots[slot].pending=true
    FDRL_InfantryPending(state)
}

bool function FDRL_InfantryNewWave(table state, int wave, bool retry)
{
    if(retry || state.refunded || wave<=state.serviceWave) return false
    state.serviceWave=wave
    state.pending=false
    foreach(int slot,var record in state.slots)
    {
        if(record.health>0) record.health=FDRL_InfantryHealth(slot)
        else if(record.pending) state.pending=true
    }
    return true
}

void function FDRL_InfantryArrived(table state, int slot)
{
    var record=state.slots[slot]
    if("deliveryFailures" in state) state.deliveryFailures[slot]=0
    record.health=FDRL_InfantryHealth(slot)
    record.delivered=true
    record.pending=false
    state.everDelivered=true
    FDRL_InfantryPending(state)
    if(!state.pending) { state.refill=false; state.reinforce=0.0 }
}

void function FDRL_InfantryLost(table state, int slot)
{
    state.slots[slot].health=0
    state.slots[slot].pending=false
    FDRL_InfantryPending(state)
}

// Transport failure is different from a deployed soldier dying in combat.
bool function FDRL_InfantryRefundable(table state)
{
    // A paid upgrade keeps the squad and its delivery queue if the first flight fails.
    return expect bool(state.paid) && !expect bool(state.refunded) && !expect bool(state.everDelivered) && state.rank==0
}

bool function FDRL_InfantryMarkRefunded(table state)
{
    if(!FDRL_InfantryRefundable(state)) return false
    state.paid=false
    state.refunded=true
    state.pending=false
    state.refill=false
    state.reinforce=0.0
    state.routeRetry=0.0
    foreach(var record in state.slots) record.pending=false
    return true
}

bool function FDRL_InfantryStateValid(var state)
{
    try
    {
        if(typeof state!="table" || ![1,2,3,4].contains(expect int(state.version))) return false
        bool legacy=state.version==1
        int size=legacy?9:FDRL_INFANTRY_SIZE
        if(state.version>=3 && (typeof state.rank!="int" || state.rank<0 || state.rank>2 || typeof state.refill!="bool" ||
            !FDRL_InfantryNumberValid(state.reinforce,0.0,90.0) || !FDRL_InfantryNumberValid(state.routeRetry,0.0,30.0) ||
            (!state.refill && state.reinforce!=0.0))) return false
        if(typeof state.buyer!="string" || state.buyer.len()<1 || state.buyer.len()>80 ||
            typeof state.price!="int" || ![FDRL_INFANTRY_PRICE,1500].contains(expect int(state.price)) || typeof state.paid!="bool" || typeof state.refunded!="bool" || typeof state.everDelivered!="bool" ||
            typeof state.pending!="bool" || typeof state.serviceWave!="int" || state.serviceWave<0 || state.serviceWave>=20 ||
            typeof state.dispatchWave!="int" || state.dispatchWave< -1 || state.dispatchWave>=20 ||
            !FDRL_InfantryNumberValid(state.dome,0.0,300.0) || !FDRL_InfantryNumberValid(state.battery,0.0,300.0) ||
            typeof state.slots!="array" || state.slots.len()!=size) return false
        if(state.refunded && (state.paid || state.everDelivered)) return false
        if("deliveryFailures" in state)
        {
            if(typeof state.deliveryFailures!="array" || state.deliveryFailures.len()!=FDRL_INFANTRY_SIZE) return false
            foreach(var count in state.deliveryFailures) if(typeof count!="int" || count<0 || count>2) return false
        }
        if("order" in state && (typeof state.order!="string" || !["attack","defend"].contains(expect string(state.order)))) return false
        if("groundBattery" in state && (!FDRL_InfantryVectorValid(state.groundBattery.origin) || !FDRL_InfantryNumberValid(state.groundBattery.remaining,0.0,60.0))) return false
        if("shield" in state && (!FDRL_InfantryVectorValid(state.shield.origin) || !FDRL_InfantryNumberValid(state.shield.remaining,0.0,8.0))) return false
        if("grenades" in state)
        {
            if(typeof state.grenades!="array" || state.grenades.len()!=size) return false
            foreach(var remaining in state.grenades) if(!FDRL_InfantryNumberValid(remaining,0.0,30.0)) return false
        }
        bool pending=false
        foreach(int slot,var record in state.slots)
        {
            if(state.version>=3 && !FDRL_InfantrySlotUnlocked(expect table(state),slot) && (record.health!=0 || record.pending || record.delivered)) return false
            // Accept the former caps in checkpoints; attach/restore clamps them.
            int maxHealth=slot==FDRL_INFANTRY_ENGINEER || slot==FDRL_INFANTRY_TECHNICIAN?750:500
            if(legacy && slot==5) maxHealth=1000
            if(legacy && slot==8) maxHealth=750
            if(typeof record!="table" || record.len()!=5 || typeof record.health!="int" || record.health<0 || record.health>maxHealth ||
                typeof record.delivered!="bool" || typeof record.pending!="bool" || !FDRL_InfantryVectorValid(record.origin) || !FDRL_InfantryVectorValid(record.angles)) return false
            if(record.health>0 && (!record.delivered || record.pending || !state.everDelivered)) return false
            if(record.pending) pending=true
        }
        return expect bool(state.pending)==pending
    }
    catch(ex) { return false }
}

bool function FDRL_InfantryNumberValid(var value,float low,float high)
{
    return ["int","float"].contains(typeof value) && value>=low && value<=high
}

bool function FDRL_InfantryVectorValid(var value)
{
    if(typeof value!="array" || value.len()!=3) return false
    foreach(var component in value) if(!FDRL_InfantryNumberValid(component,-100000.0,100000.0)) return false
    return true
}
