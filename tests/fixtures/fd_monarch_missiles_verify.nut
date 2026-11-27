untyped
globalize_all_functions

// monarch-missiles: Monarch's Expedition Multi-Target Missiles with real
// client input. Ordnance press/release, primary fire, Siphon and melee all go
// through ClientCommand so the server sees genuine button edges.

#if CLIENT
void function FDMonarchMissiles_ClientInit()
{
    if(GetConVarString("fd_next_mode")!="monarch-missiles") return
    AddServerToClientStringCommandCallback("fd_monarch_missile_input",void function(array<string> args)
    {
        if(args.len()==1) thread FDMonarchMissiles_Input(args[0])
    })
}

// Prints what the drawn Expedition pod offers and where its muzzle sits in
// view space, then takes a screenshot of the pod, rocket count and rings.
void function FDMonarchMissiles_Probe(string stage)
{
    entity player=GetLocalClientPlayer()
    string report="[FD-NEXT] Missile probe stage="+stage+" pod="+("fdrlMissilePod" in player.s)
    if("fdrlMissilePod" in player.s)
    {
        table state=expect table(player.s.fdrlMissilePod)
        report+=" available="+state.available+" locked="+state.locked
        if(IsValid(state.pod))
        {
            entity pod=expect entity(state.pod)
            foreach(string sequence in ["draw_seq","idle_seq","attack_seq","holster_seq","charge_seq","reload_seq","fire_seq","ads_in_seq"])
                report+=" "+sequence+"="+pod.Anim_HasSequence(sequence)
            int muzzle=pod.LookupAttachment("muzzle_flash")
            report+=" muzzle="+muzzle
            if(muzzle>0)
            {
                vector delta=pod.GetAttachmentOrigin(muzzle)-player.CameraPosition()
                vector angles=player.CameraAngles()
                float forward=DotProduct(delta,AnglesToForward(angles))
                float left=0.0-DotProduct(delta,AnglesToRight(angles))
                float up=DotProduct(delta,AnglesToUp(angles))
                report+=" muzzleView="+format("<%.1f,%.1f,%.1f>",forward,left,up)
            }
        }
    }
    print(report)
    player.ClientCommand("jpeg fd_next_"+GetConVarString("fd_next_label")+"-missile-"+stage)
}

void function FDMonarchMissiles_Input(string command)
{
    if(command.find("probe-")==0) {FDMonarchMissiles_Probe(command.slice(6));return}
    if(command.find("health-")==0)
    {
        // Cockpit health segments come from the settings health; the bar is
        // checked in the screenshot.
        entity player=GetLocalClientPlayer()
        float health=player.GetPlayerModHealth()
        float segment=GetPlayerSettingsFieldForClassName_HealthPerSegment(player.GetPlayerSettings())
        print("[FD-NEXT] Health probe stage="+command.slice(7)+" modHealth="+health+" perSegment="+segment+" segments="+int(health/segment)+" max="+player.GetMaxHealth())
        player.ClientCommand("jpeg fd_next_"+GetConVarString("fd_next_label")+"-"+command)
        return
    }
    if(command=="+offhand0")
    {
        float until=Time()+0.4
        while(Time()<until) {RunUIScript("FDAbility_CloseMenus");wait 0.02}
    }
    print("[FD-NEXT] Monarch input="+command+" menu="+clGlobal.isMenuOpen)
    GetLocalClientPlayer().ClientCommand(command)
}
#endif

#if SERVER
void function FDMonarchMissiles_Send(entity player,string command)
{
    ServerToClientStringCommand(player,"fd_monarch_missile_input "+command)
}

entity function FDMonarchMissiles_Target(entity player,vector offset,string ai="titan")
{
    entity target
    if(ai=="titan") target=FDTitanTeam_CreateNPC("titan_atlas_tracker",player.GetOrigin()+offset,<0,180,0>,"Monarch missile target",false)
    else
    {
        target=CreateNPCFromAISettings(ai,TEAM_IMC,player.GetOrigin()+offset,<0,180,0>)
        DispatchSpawn(target)
    }
    SetTeam(target,TEAM_IMC)
    target.EnableNPCFlag(NPC_IGNORE_ALL)
    target.SetMaxHealth(500000)
    target.SetHealth(500000)
    return target
}

void function FDNext_MonarchMissiles(entity player)
{
    GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
    vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist("vanguard"),origin,<0,0,0>)
    DispatchSpawn(npc)
    PilotBecomesTitan(player,npc)
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    foreach(entity ally in GetNPCArrayOfTeam(TEAM_MILITIA))
        if(ally.IsTitan() && ally.GetTitanSoul()!=player.GetTitanSoul()) ally.Destroy()
    var run=FDRL_Run(player)
    run.shared.augments=[]
    foreach(int capacity in [12,18])
    {
        run.monarch={count=3,owned=capacity==12?[7]:[2,7],scaling=0}
        player.TakeOffhandWeapon(OFFHAND_RIGHT)
        player.GiveOffhandWeapon("mp_titanweapon_shoulder_rockets",OFFHAND_RIGHT,[capacity==12?"upgradeCore_Vanguard":"upgradeCore_MissileRack_Vanguard","fd_balance"])
        FDRL_Apply(player)
        entity weapon=player.GetOffhandWeapon(OFFHAND_RIGHT)
        FDNext_Check(FDRL_MissileCount(weapon)==capacity,"Monarch pool is not "+capacity)
        array<string> scenarios=["tap","full","partial-locks","partial-charge","target-loss","fire-gun","siphon","melee"]
        if(capacity==12) scenarios.extend(["two-targets","infantry","delay"])
        foreach(string scenario in scenarios)
        {
            waitthread FDMonarchMissiles_Cast(player,weapon,capacity,scenario)
            FDNext_Check("fdMonarchMissilePassed" in player.s && player.s.fdMonarchMissilePassed,"Monarch cast did not finish: "+scenario)
        }
    }
    // Siphon regen: with a cooldown rank and a Siphon upgrade, the half-second
    // refresh used to reorder Siphon's mods and rebuild it, so it never refilled.
    run.shared.ranks.ability=2
    run.monarch={count=3,owned=[3,7],scaling=0}
    FDRL_Apply(player)
    entity siphon=player.GetOffhandWeapon(OFFHAND_LEFT)
    siphon.SetWeaponPrimaryClipCount(0)
    wait 3.0
    int refilled=siphon.GetWeaponPrimaryClipCount()
    print("[FD-NEXT] Siphon regen mods="+EncodeJSON({items=siphon.GetMods()})+" ammo="+refilled+"/"+siphon.GetWeaponPrimaryClipCountMax())
    FDNext_Check(player.GetOffhandWeapon(OFFHAND_LEFT)==siphon && refilled>=15,"Energy Siphon did not recharge under the stat refresh")
    run.shared.ranks.ability=0
    // Superior Chassis: the cockpit health bar must gain its extra segment.
    FDMonarchMissiles_Send(player,"health-before")
    wait 1.0
    int maxBefore=player.GetMaxHealth()
    run.monarch={count=3,owned=[3,7,8],scaling=0}
    FDRL_Apply(player)
    wait 1.0
    FDMonarchMissiles_Send(player,"health-after")
    wait 1.0
    print("[FD-NEXT] Superior Chassis max health "+maxBefore+" -> "+player.GetMaxHealth())
    FDNext_Check(player.GetMaxHealth()==maxBefore+VANGUARD_CORE8_HEALTH_AMOUNT,"Superior Chassis did not add its health")
    FDNext_Check(FDRL_RunStorageAvailable(),"Monarch missile change disabled saving")
    print("[FD-NEXT] PASS Monarch Expedition missiles 12/18: tap, full/partial locks, partial pool, lost target, XO-16 and Siphon while painting, melee cancel, two targets, infantry, refill delay; Siphon recharges with rank and upgrade; Superior Chassis health; saving enabled")
    SetConVarInt("fd_next_done",1)
}

float function FDMonarchMissiles_Debt(entity player,entity weapon)
{
    return FDRL_NativeMissileDebt(player,weapon)
}

void function FDMonarchMissiles_Cast(entity player,entity weapon,int capacity,string scenario)
{
    player.s.fdMonarchMissilePassed <- false
    // Any jump the script did not write is adopted, as a native Rearm is.
    weapon.SetWeaponChargeFractionForced(scenario=="partial-charge"?0.5:0.0)
    wait 0.2
    entity primary=player.GetActiveWeapon()
    primary.SetWeaponPrimaryClipCount(primary.GetWeaponPrimaryClipCountMax())
    int ammo=primary.GetWeaponPrimaryClipCount()
    entity siphon=player.GetOffhandWeapon(OFFHAND_LEFT)
    siphon.SetWeaponPrimaryClipCount(siphon.GetWeaponPrimaryClipCountMax())
    array<entity> targets
    if(scenario=="two-targets")
    {
        targets.append(FDMonarchMissiles_Target(player,<1100,-160,0>))
        targets.append(FDMonarchMissiles_Target(player,<1100,160,0>))
    }
    else if(scenario=="infantry") targets.append(FDMonarchMissiles_Target(player,<900,0,0>,"npc_spectre_mortar"))
    else if(scenario!="tap") targets.append(FDMonarchMissiles_Target(player,<1100,0,0>))
    vector aimPoint=<0,0,0>
    foreach(entity target in targets) aimPoint+=target.GetWorldSpaceCenter()
    if(targets.len()) aimPoint*=1.0/float(targets.len())
    if(targets.len()) player.SnapEyeAngles(VectorToAngles(aimPoint-player.EyePosition()))
    else player.SnapEyeAngles(< -80,0,0>)
    wait 0.3
    int available=FDRL_MissileCapacity(FDMonarchMissiles_Debt(player,weapon),capacity)
    float debtBefore=FDMonarchMissiles_Debt(player,weapon)
    array<entity> previous=GetProjectileArray()
    array<entity> launched
    FDMonarchMissiles_Send(player,"+offhand0")
    float deadline=Time()+2.0
    while(!("fdrlPaint" in player.s) && Time()<deadline) wait 0.01
    FDNext_Check("fdrlPaint" in player.s,"Ordnance press did not start painting: "+scenario)
    table paint=expect table(player.s.fdrlPaint)
    int desired=scenario=="partial-locks"?3:scenario=="infantry"?1:minint(capacity,available)
    bool fired=false
    bool siphoned=false
    if(scenario=="tap") wait 0.05
    else
    {
        deadline=Time()+(scenario=="infantry"?1.5:float(capacity)*FDRL_MISSILE_LOCK_TIME+3.0)
        float gunUntil=0.0
        while(Time()<deadline && "fdrlPaint" in player.s)
        {
            if(targets.len()) player.SnapEyeAngles(VectorToAngles(aimPoint-player.EyePosition()))
            // Siphon briefly takes the hand while it fires; painting must not.
            if(scenario!="siphon") FDNext_Check(player.GetActiveWeapon()==primary,"Painting changed the active weapon: "+scenario)
            int total=expect int(paint.total)
            if(scenario=="fire-gun" && !fired && total>=2) {FDMonarchMissiles_Send(player,"+attack");gunUntil=Time()+1.0;fired=true}
            if(scenario=="fire-gun" && fired && gunUntil>0.0 && Time()>gunUntil) {FDMonarchMissiles_Send(player,"-attack");gunUntil=0.0}
            if(scenario=="siphon" && !siphoned && total>=2) {FDMonarchMissiles_Send(player,"+offhand1");wait 0.2;FDMonarchMissiles_Send(player,"-offhand1");siphoned=true}
            if(scenario=="melee" && total>=2) break
            // Infantry must stay at one lock for the whole hold.
            if(scenario=="infantry") FDNext_Check(total<=1,"A small target took more than one lock")
            else if(total>=desired && (scenario!="fire-gun" || (fired && gunUntil==0.0)) && (scenario!="siphon" || siphoned)) break
            wait 0.02
        }
        if(gunUntil>0.0) FDMonarchMissiles_Send(player,"-attack")
        FDNext_Check("fdrlPaint" in player.s,"Painting stopped before release: "+scenario)
        int total=expect int(paint.total)
        if(scenario=="two-targets") {FDMonarchMissiles_Send(player,"probe-paint");wait 0.5}
        print("[FD-NEXT] Monarch paint capacity="+capacity+" scenario="+scenario+" locks="+total+" desired="+desired+" available="+available)
        FDNext_Check(scenario=="melee"?total>=2:total>=desired,"Painting did not reach "+desired+" locks: "+scenario)
        FDNext_Check(total<=available,"Locks exceeded the rockets in the pool")
        if(scenario=="two-targets")
        {
            int locked=0
            foreach(var entry in paint.entries) if(entry.locks>0) locked++
            FDNext_Check(locked==2,"Both Titans did not get locks")
        }
        if(scenario=="fire-gun") FDNext_Check(primary.GetWeaponPrimaryClipCount()<ammo,"XO-16 did not fire while painting")
        if(scenario=="siphon")
        {
            deadline=Time()+2.0
            while(Time()<deadline && siphon.GetWeaponPrimaryClipCount()==siphon.GetWeaponPrimaryClipCountMax()) wait 0.02
            FDNext_Check(siphon.GetWeaponPrimaryClipCount()<siphon.GetWeaponPrimaryClipCountMax(),"Energy Siphon did not fire while painting")
        }
    }
    if(scenario=="melee")
    {
        FDMonarchMissiles_Send(player,"+melee")
        wait 0.2
        FDMonarchMissiles_Send(player,"-melee")
        deadline=Time()+1.5
        while(Time()<deadline && "fdrlPaint" in player.s) wait 0.02
        FDNext_Check(!("fdrlPaint" in player.s) && !("fdrlMissileVolley" in player.s),"Melee did not cancel the paint")
        FDMonarchMissiles_Send(player,"-offhand0")
        wait 1.0
        foreach(entity missile in GetProjectileArray()) FDNext_Check(missile.GetOwner()!=player || previous.contains(missile),"A cancelled paint fired a rocket")
        FDNext_Check(fabs(FDMonarchMissiles_Debt(player,weapon)-debtBefore)<0.02,"A cancelled paint spent rockets")
        foreach(entity target in targets) if(IsValid(target)) target.Destroy()
        print("[FD-NEXT] PASS Monarch melee cancels the paint without firing capacity="+capacity)
        player.s.fdMonarchMissilePassed=true
        return
    }
    int locks=expect int(paint.total)
    FDMonarchMissiles_Send(player,"-offhand0")
    deadline=Time()+2.0
    while(Time()<deadline && !("fdrlMissileVolley" in player.s)) wait 0.01
    FDNext_Check("fdrlMissileVolley" in player.s,"Release did not start a volley: "+scenario)
    if(scenario=="partial-locks") locks=expect int(paint.total)
    int expected=scenario=="tap"?1:locks
    bool changed=false
    deadline=Time()+6.0
    while(Time()<deadline)
    {
        foreach(entity missile in GetProjectileArray())
            if(missile.GetOwner()==player && !previous.contains(missile) && !launched.contains(missile)) launched.append(missile)
        int shots="fdrlMissileShots" in weapon.s?expect int(weapon.s.fdrlMissileShots):0
        if(scenario=="target-loss" && !changed && shots>=3) {targets[0].Destroy();changed=true}
        if(scenario!="siphon") FDNext_Check(player.GetActiveWeapon()==primary,"Volley changed the active weapon: "+scenario)
        if(!("fdrlMissileVolley" in player.s)) break
        wait 0.01
    }
    FDNext_Check(!("fdrlMissileVolley" in player.s),"Volley did not finish: "+scenario)
    foreach(entity missile in GetProjectileArray())
        if(missile.GetOwner()==player && !previous.contains(missile) && !launched.contains(missile)) launched.append(missile)
    int shots=expect int(weapon.s.fdrlMissileShots)
    float debtAfter=FDMonarchMissiles_Debt(player,weapon)
    print("[FD-NEXT] Monarch volley capacity="+capacity+" scenario="+scenario+" locks="+locks+" shots="+shots+" actual="+launched.len()+" debt="+debtBefore+"->"+debtAfter)
    FDNext_Check(shots==expected && launched.len()==expected,"Volley fired "+shots+"/"+launched.len()+" rockets, expected "+expected+": "+scenario)
    // A partly empty pool keeps refilling while painting, so allow that drift.
    float drift=scenario=="partial-charge"?0.12:0.02
    float spent=min(1.0,debtBefore+float(expected)/float(capacity))
    FDNext_Check(debtAfter<=spent+0.02 && debtAfter>=spent-drift,"Pool did not spend one rocket per shot: "+scenario)
    if(scenario=="target-loss") FDNext_Check(changed,"Target was not removed during the volley")
    if(scenario=="partial-locks") FDNext_Check(shots<capacity,"Partial locks fired a full volley")
    if(scenario=="delay")
    {
        // Refill waits the scaled two-second delay, then the pool starts filling.
        float delay=FDRL_MISSILE_DELAY*FDRL_CooldownScale(player)
        wait delay*0.5
        FDNext_Check(fabs(FDMonarchMissiles_Debt(player,weapon)-debtAfter)<0.005,"Pool refilled during the delay")
        wait delay*0.5+1.0
        FDNext_Check(FDMonarchMissiles_Debt(player,weapon)<debtAfter-0.01,"Pool did not refill after the delay")
    }
    FDNext_Check(player.GetOffhandWeapon(OFFHAND_RIGHT)==weapon && player.GetActiveWeapon()==primary,"Monarch offhand or primary changed")
    if(scenario!="fire-gun") FDNext_Check(primary.GetWeaponPrimaryClipCount()==ammo,"Missiles changed XO-16 ammo")
    foreach(entity missile in launched) if(IsValid(missile)) missile.Destroy()
    foreach(entity target in targets) if(IsValid(target)) target.Destroy()
    print("[FD-NEXT] PASS Monarch "+scenario+" capacity="+capacity+" actual="+launched.len())
    player.s.fdMonarchMissilePassed=true
}
#endif
