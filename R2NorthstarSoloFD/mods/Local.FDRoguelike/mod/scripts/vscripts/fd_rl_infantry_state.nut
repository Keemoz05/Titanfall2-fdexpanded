untyped
globalize_all_functions

// Persist only values. Entities and in-flight callbacks belong to the current map.
global const int FDRL_INFANTRY_PRICE = 1500
global const int FDRL_INFANTRY_SIZE = 20
global const int FDRL_INFANTRY_ENGINEER = 6
global const int FDRL_INFANTRY_TECHNICIAN = 7

table function FDRL_InfantryEmptySlot(bool pending)
{
    return {health=0,origin=[0.0,0.0,0.0],angles=[0.0,0.0,0.0],delivered=false,pending=pending}
}

int function FDRL_InfantryHealth(int slot)
{
    return slot==FDRL_INFANTRY_ENGINEER || slot==FDRL_INFANTRY_TECHNICIAN ? 750 : 500
}

string function FDRL_InfantryRole(int slot)
{
    if(slot==FDRL_INFANTRY_ENGINEER) return "Shield engineer"
    if(slot==FDRL_INFANTRY_TECHNICIAN) return "Titan technician"
    return "Rifleman"
}

table function FDRL_InfantryNewState(string buyer, int wave)
{
    array slots
    for(int i=0;i<FDRL_INFANTRY_SIZE;i++)
        slots.append(FDRL_InfantryEmptySlot(true))
    return {version=2,buyer=buyer,price=FDRL_INFANTRY_PRICE,paid=true,everDelivered=false,
        refunded=false,serviceWave=wave,dispatchWave=-1,slots=slots,dome=0.0,battery=0.0,pending=true}
}

// Each entry is a pair of manifests, with no more than six zipline seats per ship.
array function FDRL_InfantryManifests(array missing)
{
    array result
    for(int start=0;start<missing.len();start+=12)
    {
        int count=minint(12,missing.len()-start)
        int split=(count+1)/2
        array pair=[missing.slice(start,start+split)]
        if(count>1) pair.append(missing.slice(start+split,start+count))
        result.append(pair)
    }
    return result
}

table function FDRL_InfantryUpgradeState(table state)
{
    if(state.version==2) return state
    bool pending=!expect bool(state.refunded)
    state.slots[5]=FDRL_InfantryEmptySlot(pending)
    state.slots[8]=FDRL_InfantryEmptySlot(pending)
    for(int i=9;i<FDRL_INFANTRY_SIZE;i++) state.slots.append(FDRL_InfantryEmptySlot(pending))
    if("grenades" in state)
    {
        state.grenades[5]=0.0
        state.grenades[8]=0.0
        for(int i=9;i<FDRL_INFANTRY_SIZE;i++) state.grenades.append(0.0)
    }
    state.pending=pending
    state.version=2
    return state
}

// A manifest is immutable after reservation. Later casualties wait for next wave.
array function FDRL_InfantryReserve(table state, int wave)
{
    array missing
    if(state.refunded || state.dispatchWave==wave) return missing
    foreach(int slot,var record in state.slots)
        if(record.pending && record.health==0) missing.append(slot)
    if(missing.len()) state.dispatchWave=wave
    return missing
}

bool function FDRL_InfantryNewWave(table state, int wave, bool retry)
{
    if(retry || state.refunded || wave<=state.serviceWave) return false
    state.serviceWave=wave
    state.pending=false
    foreach(int slot,var record in state.slots)
    {
        if(record.health>0) record.health=FDRL_InfantryHealth(slot)
        else { record.pending=true; state.pending=true }
    }
    return true
}

void function FDRL_InfantryArrived(table state, int slot)
{
    var record=state.slots[slot]
    record.health=FDRL_InfantryHealth(slot)
    record.delivered=true
    record.pending=false
    state.everDelivered=true
    state.pending=false
    foreach(var other in state.slots) if(other.pending) state.pending=true
}

void function FDRL_InfantryLost(table state, int slot)
{
    state.slots[slot].health=0
    state.slots[slot].pending=false
}

// Transport failure is different from a deployed soldier dying in combat.
bool function FDRL_InfantryRefundable(table state)
{
    return expect bool(state.paid) && !expect bool(state.refunded) && !expect bool(state.everDelivered)
}

bool function FDRL_InfantryMarkRefunded(table state)
{
    if(!FDRL_InfantryRefundable(state)) return false
    state.paid=false
    state.refunded=true
    state.pending=false
    foreach(var record in state.slots) record.pending=false
    return true
}

bool function FDRL_InfantryStateValid(var state)
{
    try
    {
        if(typeof state!="table" || (state.version!=1 && state.version!=2)) return false
        bool legacy=state.version==1
        int size=legacy?9:FDRL_INFANTRY_SIZE
        if(typeof state.buyer!="string" || state.buyer.len()<1 || state.buyer.len()>80 ||
            state.price!=FDRL_INFANTRY_PRICE || typeof state.paid!="bool" || typeof state.refunded!="bool" || typeof state.everDelivered!="bool" ||
            typeof state.pending!="bool" || typeof state.serviceWave!="int" || state.serviceWave<0 || state.serviceWave>=20 ||
            typeof state.dispatchWave!="int" || state.dispatchWave< -1 || state.dispatchWave>=20 ||
            !FDRL_InfantryNumberValid(state.dome,0.0,300.0) || !FDRL_InfantryNumberValid(state.battery,0.0,300.0) ||
            typeof state.slots!="array" || state.slots.len()!=size) return false
        if(state.refunded && (state.paid || state.everDelivered)) return false
        if("shield" in state && (!FDRL_InfantryVectorValid(state.shield.origin) || !FDRL_InfantryNumberValid(state.shield.remaining,0.0,8.0))) return false
        if("grenades" in state)
        {
            if(typeof state.grenades!="array" || state.grenades.len()!=size) return false
            foreach(var remaining in state.grenades) if(!FDRL_InfantryNumberValid(remaining,0.0,30.0)) return false
        }
        bool pending=false
        foreach(int slot,var record in state.slots)
        {
            int maxHealth=legacy && slot==5?1000:legacy && slot==8?750:FDRL_InfantryHealth(slot)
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
