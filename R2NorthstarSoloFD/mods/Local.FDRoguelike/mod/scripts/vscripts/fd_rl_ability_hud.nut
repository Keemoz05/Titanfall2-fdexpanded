untyped
globalize_all_functions

string function FDRL_AbilityName(string id)
{
    switch(id)
    {
        case "pilot_dash": return "Pilot Dash"
        case "multi_missiles": return "Multi-Target Missiles"
        case "ion_flight": return "Flight"
        case "legion_wall": return "Particle Wall"
        case "energy_siphon": return "Energy Siphon"
        case "heat_shield": return "Heat Shield"
        case "vortex_shield": return "Vortex Shield"
        case "tether_trap": return "Tether Trap"
        case "phase_dash": return "Phase Dash"
        case "arc_wave": return "Arc Wave"
        case "fire_wall": return "Fire Wall"
        case "laser_shot": return "Laser Shot"
        case "cluster_missile": return "Cluster Missile"
        case "tripwire": return "Tripwire"
        case "stim": return "Stim"
        case "grapple": return "Grapple"
        case "cloak": return "Cloak"
        case "phase": return "Phase Shift"
        case "pulse_blade": return "Pulse Blade"
        case "holo": return "Holo Pilot"
    }
    return ""
}

string function FDRL_AbilityIcon(string id)
{
    switch(id)
    {
        case "pilot_dash": return "rui/titan_loadout/tactical/titan_tactical_phase_dash"
        case "multi_missiles": return "rui/titan_loadout/ordnance/multilock_rockets"
        case "ion_flight": return "rui/titan_loadout/tactical/titan_tactical_hover"
        case "legion_wall": return "rui/titan_loadout/defensive/titan_defensive_particle_wall"
        case "energy_siphon": return "rui/titan_loadout/defensive/titan_defensive_energy_siphon"
        case "heat_shield": return "rui/titan_loadout/defensive/titan_defensive_heat_shield"
        case "vortex_shield": return "rui/titan_loadout/defensive/titan_defensive_vortex"
        case "tether_trap": return "rui/titan_loadout/ordnance/tether"
        case "phase_dash": return "rui/titan_loadout/tactical/titan_tactical_phase_dash"
        case "arc_wave": return "rui/titan_loadout/ordnance/arc_wave"
        case "fire_wall": return "rui/titan_loadout/ordnance/flame_wall"
        case "laser_shot": return "rui/titan_loadout/ordnance/laser_shot"
        case "cluster_missile": return "rui/titan_loadout/ordnance/cluster_missile"
        case "tripwire": return "rui/titan_loadout/tactical/titan_tactical_laser_tripwire"
        case "stim": return "rui/pilot_loadout/tactical/pilot_tactical_stim"
        case "grapple": return "rui/pilot_loadout/tactical/pilot_tactical_grapple"
        case "cloak": return "rui/pilot_loadout/tactical/pilot_tactical_cloak"
        case "phase": return "rui/pilot_loadout/tactical/pilot_tactical_phase_shift"
        case "pulse_blade": return "rui/pilot_loadout/tactical/pilot_tactical_pulse_blade"
        case "holo": return "rui/pilot_loadout/tactical/pilot_tactical_holo_pilot"
    }
    return ""
}

#if SERVER
array function FDRL_OrderedAbilityIDs(var build)
{
    array ids
    // The build contains compatible powers in acquisition order, numbered 1-9.
    for(int key=1;key<=FDRL_POWER_LIMIT;key++)
        foreach(string id,var assigned in build.abilityKeys)
            if(assigned==key && build.augments.contains(id) && FDRL_AbilityIcon(id)!="") ids.append(id)
    return ids
}

array function FDRL_AbilityRows(entity player)
{
    array rows
    var run=FDRL_Run(player)
    if(run==null || !IsAlive(player) || FDRL_IsCleanup()) return rows
    if(player.IsTitan() && !run.titanless)
    {
        var build=run.builds[FDRL_TitanType(player)]
        table powers=FDPowers_BuffState(player)
        foreach(string id in FDRL_OrderedAbilityIDs(build))
        {
            float remaining=id in build.powerReady ? max(0.0,expect float(build.powerReady[id])-Time()) : 0.0
            float duration=( ["arc_wave","fire_wall","laser_shot"].contains(id)?10.0:12.0 )*FDRL_CooldownScale(player)
            bool active=false
            int ammo=-1
            if(id=="ion_flight" || id=="legion_wall")
            {
                string timer=id=="ion_flight"?"flight":"wall"
                remaining=timer in run.shared.timers ? max(0.0,expect float(run.shared.timers[timer])-Time()) : 0.0
                active=powers[timer]>Time()
                duration=(id=="ion_flight"?18.0:10.0)*FDRL_CooldownScale(player)
                if(active) {remaining=expect float(powers[timer])-Time();duration=6.0}
            }
            if("fdrlHeldShield" in player.s && player.s.fdrlHeldShield==id)
            {
                active=true
                remaining="fdrlHeldShieldUntil" in player.s?max(0.0,expect float(player.s.fdrlHeldShieldUntil)-Time()):0.0
                duration=4.0
            }
            if(id=="phase_dash" && player.IsPhaseShifted()) {active=true;remaining=player.PhaseShiftTimeRemaining();duration=1.0}
            if(id=="multi_missiles") {ammo=FDRL_MissileCapacity(FDRL_MissileDebt(run.shared));duration=10.0*FDRL_CooldownScale(player)}
            rows.append({id=id,key=build.abilityKeys[id],remaining=remaining,duration=duration,active=active,ammo=ammo})
        }
    }
    else if(!player.IsTitan()) foreach(string combo in run.pilotAugments)
    {
        if(!FDRL_IsPilotCombo(combo)) continue
        array<string> ids=combo=="movement_demon"?["stim","grapple"]:combo=="cloak_phase"?["cloak","phase"]:["pulse_blade","holo"]
        for(int i=0;i<2;i++)
        {
            string key=string(i+4),id=ids[i]
            float remaining="pilotReady" in run && key in run.pilotReady ? max(0.0,expect float(run.pilotReady[key])-Time()) : 0.0
            bool active="pilotActive" in run && key in run.pilotActive && run.pilotActive[key]>Time()
            if(id=="stim") active=active && StatusEffect_Get(player,eStatusEffect.speed_boost)>0.0
            if(id=="grapple") active="fdrlAddedGrapple" in player.s
            if(id=="cloak") active=IsCloaked(player)
            if(id=="phase") active=player.IsPhaseShifted()
            if(id=="holo") active=GetDecoyActiveCountForPlayer(player)>0
            float duration=(i==0?25.0:id=="grapple"?15.0:20.0)*FDRL_CooldownScale(player,true)
            if(active) {remaining=0.0;duration=0.0}
            rows.append({id=id,key=i+4,remaining=remaining,duration=duration,active=active,ammo=-1})
        }
    }
    if(!player.IsTitan() && FDRL_PilotHasAugment(player,"pilot_dash"))
        rows.append({id="pilot_dash",key=0,remaining=player.GetDodgePower()>=99.99?0.0:(50.0-(player.GetDodgePower()-floor(player.GetDodgePower()/50.0)*50.0))/7.142857,duration=7.0,active=false,ammo=minint(2,int(floor((player.GetDodgePower()+0.01)/50.0)))})
    return rows
}

int fdrlAbilityFrame=0
void function FDRL_SendAbilityHUD(entity player)
{
    array rows=FDRL_AbilityRows(player)
    entity soul=player.GetTitanSoul()
    int context=player.IsTitan() && IsValid(soul)?soul.GetEncodedEHandle():0
    int frame=++fdrlAbilityFrame
    bool encore=false
    int charge=-1
    if(IsAlive(player) && player.IsTitan() && IsValid(soul) && !FDRL_IsCleanup())
    {
        var run=FDRL_Run(player)
        if(run!=null && !run.titanless)
        {
            var build=run.builds[FDRL_TitanType(player)]
            encore=expect bool(build.encoreReady)
            if(FDRL_CategoryStep(build,"Core")>=2) charge=int(soul.GetNextCoreChargeAvailable()*100)
        }
    }
    ServerToClientStringCommand(player,"fd_rl_ability_frame "+context+" "+frame+" "+rows.len()+" "+(encore?1:0)+" "+charge)
    foreach(int slot,var row in rows)
        ServerToClientStringCommand(player,"fd_rl_ability_row "+frame+" "+slot+" "+row.key+" "+row.id+" "+format("%.3f",row.remaining)+" "+format("%.3f",row.duration)+" "+(row.active?1:0)+" "+row.ammo)
}
#endif

#if CLIENT
struct
{
    bool ready=false
    int context=0
    int frame=-1
    int count=0
    bool encore=false
    int charge=-1
    float received=0.0
    table pending
    array rows
    array<var> keys
    array<var> icons
    array<var> names
    array<var> states
    array<var> tracks
    array<var> bars
    var footer
} fdrlAbilityHUD

void function FDRL_AbilityClientInit()
{
    AddServerToClientStringCommandCallback("fd_rl_ability_frame",FDRL_AbilityFrameCommand)
    AddServerToClientStringCommandCallback("fd_rl_ability_row",FDRL_AbilityRowCommand)
    AddCallback_OnClientScriptInit(FDRL_AbilityCreate)
}

void function FDRL_AbilityCreate(entity player)
{
    if(fdrlAbilityHUD.ready) return
    for(int i=0;i<FDRL_POWER_LIMIT;i++)
    {
        fdrlAbilityHUD.keys.append(HudElement("FDRLAbilityKey"+i))
        fdrlAbilityHUD.icons.append(HudElement("FDRLAbilityIcon"+i))
        fdrlAbilityHUD.names.append(HudElement("FDRLAbilityName"+i))
        fdrlAbilityHUD.states.append(HudElement("FDRLAbilityState"+i))
        fdrlAbilityHUD.tracks.append(HudElement("FDRLAbilityTrack"+i))
        fdrlAbilityHUD.bars.append(HudElement("FDRLAbilityBar"+i))
    }
    fdrlAbilityHUD.footer=HudElement("FDRLAbilityFooter")
    fdrlAbilityHUD.ready=true
    thread FDRL_AbilityRender()
}

void function FDRL_AbilityFrameCommand(array<string> args)
{
    if(args.len()!=5) return
    try
    {
        int count=args[2].tointeger()
        if(count<0 || count>FDRL_POWER_LIMIT) return
        int context=args[0].tointeger()
        if(context!=fdrlAbilityHUD.context || count==0) fdrlAbilityHUD.rows.clear()
        fdrlAbilityHUD.context=context
        fdrlAbilityHUD.frame=args[1].tointeger()
        fdrlAbilityHUD.count=count
        fdrlAbilityHUD.encore=args[3]=="1"
        fdrlAbilityHUD.charge=args[4].tointeger()
        fdrlAbilityHUD.pending.clear()
        // Keep the last complete frame until all new rows arrive, avoiding flicker.
        fdrlAbilityHUD.received=Time()
    }
    catch(ex) {print("[FDRL-ABILITY] Rejected frame: "+ex)}
}

void function FDRL_AbilityRowCommand(array<string> args)
{
    if(args.len()!=8) return
    try
    {
        int frame=args[0].tointeger(),slot=args[1].tointeger(),key=args[2].tointeger()
        string id=args[3]
        if(frame!=fdrlAbilityHUD.frame || slot<0 || slot>=fdrlAbilityHUD.count || key<0 || (key==0 && id!="pilot_dash") || key>FDRL_POWER_LIMIT || FDRL_AbilityIcon(id)=="") return
        float remaining=clamp(args[4].tofloat(),0.0,600.0),duration=clamp(args[5].tofloat(),0.0,600.0)
        fdrlAbilityHUD.pending[slot] <- {id=id,key=key,ends=Time()+remaining,duration=duration,active=args[6]=="1",ammo=args[7].tointeger()}
        if(fdrlAbilityHUD.pending.len()==fdrlAbilityHUD.count)
        {
            array rows
            for(int i=0;i<fdrlAbilityHUD.count;i++) rows.append(fdrlAbilityHUD.pending[i])
            rows.sort(int function(var a,var b){return expect int(a.key)-expect int(b.key)})
            fdrlAbilityHUD.rows=rows
        }
    }
    catch(ex) {print("[FDRL-ABILITY] Rejected row: "+ex)}
}

bool function FDRL_AbilityVisible()
{
    entity player=GetLocalClientPlayer()
    if(!IsValid(player) || !IsAlive(player) || GetLocalViewPlayer()!=player || clGlobal.showingScoreboard || clGlobal.isMenuOpen || clGlobal.isSoloDialogMenuOpen || Time()-fdrlAbilityHUD.received>1.5) return false
    if(!player.IsTitan()) return fdrlAbilityHUD.context==0
    if(fdrlAbilityHUD.context==0) return false
    return IsValid(player.GetTitanSoul()) && player.GetTitanSoul()==GetEntityFromEncodedEHandle(fdrlAbilityHUD.context)
}

void function FDRL_AbilityRender()
{
    while(true)
    {
        bool visible=FDRL_AbilityVisible()
        for(int i=0;i<FDRL_POWER_LIMIT;i++)
        {
            bool show=visible && i<fdrlAbilityHUD.rows.len()
            foreach(var element in [fdrlAbilityHUD.keys[i],fdrlAbilityHUD.icons[i],fdrlAbilityHUD.names[i],fdrlAbilityHUD.states[i],fdrlAbilityHUD.tracks[i],fdrlAbilityHUD.bars[i]]) Hud_SetVisible(element,show)
            if(!show) continue
            var row=fdrlAbilityHUD.rows[i]
            float remaining=max(0.0,expect float(row.ends)-Time())
            bool cooling=!row.active && remaining>0.0
            string status=row.active?"Active":cooling?int(ceil(remaining))+"s":"Ready"
            if(row.ammo>=0) status=row.ammo+(row.id=="pilot_dash"?"/2":"/10")+(cooling?" "+int(ceil(remaining))+"s":"")
            Hud_SetText(fdrlAbilityHUD.keys[i],"["+(row.id=="pilot_dash"?"Shift":FDRL_KeyLabel(expect int(row.key)))+"]")
            Hud_SetText(fdrlAbilityHUD.names[i],FDRL_AbilityName(expect string(row.id)))
            Hud_SetText(fdrlAbilityHUD.states[i],status)
            Hud_SetColor(fdrlAbilityHUD.states[i],cooling?175:170,cooling?185:235,cooling?190:255,255)
            RuiSetImage(Hud_GetRui(fdrlAbilityHUD.icons[i]),"basicImage",StringToAsset(FDRL_AbilityIcon(expect string(row.id))))
            RuiSetFloat3(Hud_GetRui(fdrlAbilityHUD.icons[i]),"basicImageColor",<1,1,1>)
            RuiSetFloat(Hud_GetRui(fdrlAbilityHUD.icons[i]),"basicImageAlpha",cooling?0.45:1.0)
            float fraction=row.duration>0.0?clamp(remaining/expect float(row.duration),0.0,1.0):0.0
            if(!row.active) fraction=1.0-fraction
            else if(row.duration==0.0) fraction=1.0
            Hud_SetWidth(fdrlAbilityHUD.bars[i],maxint(1,int(Hud_GetBaseWidth(fdrlAbilityHUD.tracks[i])*fraction)))
        }
        string footer=fdrlAbilityHUD.encore?"Encore ready":""
        if(fdrlAbilityHUD.charge>=0) footer+=(footer!=""?"  |  ":"")+"Core "+fdrlAbilityHUD.charge+"%"
        Hud_SetText(fdrlAbilityHUD.footer,footer)
        Hud_SetPos(fdrlAbilityHUD.footer,Hud_GetX(fdrlAbilityHUD.names[0]),Hud_GetY(fdrlAbilityHUD.keys[0])+int(fdrlAbilityHUD.rows.len()*Hud_GetHeight(fdrlAbilityHUD.keys[0])*28.0/24.0))
        Hud_SetVisible(fdrlAbilityHUD.footer,visible && footer!="")
        WaitFrame()
    }
}
#endif
