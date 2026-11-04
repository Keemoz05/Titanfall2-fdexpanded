untyped
globalize_all_functions

// Persist only values. Entities and in-flight callbacks belong to the current map.
global const int FDRL_INFANTRY_PRICE = 1500
global const int FDRL_INFANTRY_SIZE = 9


int function FDRL_InfantryHealth(int slot)
{
    return slot < 5 ? 500 : slot == 5 ? 1000 : 750
}

string function FDRL_InfantryRole(int slot)
{
    return slot < 5 ? "Rifleman" : ["Heavy gunner", "Shield engineer", "Titan technician", "Anti-Titan specialist"][slot-5]
}

table function FDRL_InfantryNewState(string buyer, int wave)
{
    array slots
    for(int i=0;i<FDRL_INFANTRY_SIZE;i++)
        slots.append({health=0,origin=[0.0,0.0,0.0],angles=[0.0,0.0,0.0],delivered=false,pending=true})
    return {version=1,buyer=buyer,price=FDRL_INFANTRY_PRICE,paid=true,everDelivered=false,
        refunded=false,serviceWave=wave,dispatchWave=-1,slots=slots,dome=0.0,battery=0.0,pending=true}
}

// Split nine as 5+4. Every other batch uses no more than six seats per ship.
array function FDRL_InfantryManifests(array missing)
{
    array result
    if(!missing.len()) return result
    int first=missing.len()==9 ? 5 : minint(6,missing.len())
    array group
    foreach(int index,var slot in missing)
    {
        if(index==first) { result.append(group); group=[] }
        group.append(slot)
    }
    result.append(group)
    return result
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
        if(typeof state!="table" || state.version!=1 || typeof state.buyer!="string" || state.buyer.len()<1 || state.buyer.len()>80 ||
            state.price!=FDRL_INFANTRY_PRICE || typeof state.paid!="bool" || typeof state.refunded!="bool" || typeof state.everDelivered!="bool" ||
            typeof state.pending!="bool" || typeof state.serviceWave!="int" || state.serviceWave<0 || state.serviceWave>=20 ||
            typeof state.dispatchWave!="int" || state.dispatchWave< -1 || state.dispatchWave>=20 ||
            !FDRL_InfantryNumberValid(state.dome,0.0,300.0) || !FDRL_InfantryNumberValid(state.battery,0.0,300.0) ||
            typeof state.slots!="array" || state.slots.len()!=FDRL_INFANTRY_SIZE) return false
        if(state.refunded && (state.paid || state.everDelivered)) return false
        if("shield" in state && (!FDRL_InfantryVectorValid(state.shield.origin) || !FDRL_InfantryNumberValid(state.shield.remaining,0.0,8.0))) return false
        if("grenades" in state)
        {
            if(typeof state.grenades!="array" || state.grenades.len()!=9) return false
            foreach(var remaining in state.grenades) if(!FDRL_InfantryNumberValid(remaining,0.0,30.0)) return false
        }
        bool pending=false
        foreach(int slot,var record in state.slots)
        {
            if(typeof record!="table" || record.len()!=5 || typeof record.health!="int" || record.health<0 || record.health>FDRL_InfantryHealth(slot) ||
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
