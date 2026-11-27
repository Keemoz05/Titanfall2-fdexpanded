untyped
globalize_all_functions

// Monarch six-Core path: Core 4 Siphon area and Smoke, Core 5 Full Rearm and
// faster executions, Core 6 Evolution, plus the base-game missile reset. Uses
// real Core, Siphon and Rearm input and native executions on a disposable
// profile. Feel, balance, full matches and LAN remain player checks.

#if CLIENT
void function FDMonarchRearm_ClientInit()
{
    if(GetConVarString("fd_next_mode")!="monarch-rearm") return
    AddServerToClientStringCommandCallback("fd_rearm_input",void function(array<string> args)
    {
        if(args.len()==1) thread FDMonarchRearm_Press(args[0])
    })
}

void function FDMonarchRearm_Press(string action)
{
    RunUIScript("FDAbility_CloseMenus")
    entity player=GetLocalClientPlayer()
    string button=action=="core"?"ability 1":action=="siphon"?"offhand1":"offhand2"
    print("[FD-NEXT] Rearm fixture input="+action)
    player.ClientCommand("+"+button)
    wait 0.2
    if(IsValid(player)) player.ClientCommand("-"+button)
}
#endif

#if SERVER
array<string> function FDRearm_Powers() { return ["arc_wave","fire_wall","ion_flight","legion_wall","heat_shield"] }

int function FDRearm_Int(string name,array<string> mods,int setting)
{
    entity weapon=CreateWeaponEntityByName(name,<0,0,0>,<0,0,0>)
    weapon.SetMods(mods)
    int value=weapon.GetWeaponSettingInt(setting)
    weapon.Destroy()
    return value
}

float function FDRearm_Float(string name,array<string> mods,int setting)
{
    entity weapon=CreateWeaponEntityByName(name,<0,0,0>,<0,0,0>)
    weapon.SetMods(mods)
    float value=weapon.GetWeaponSettingFloat(setting)
    weapon.Destroy()
    return value
}

void function FDRearm_NoCut(string name,array<string> mods,array<int> settings,string label)
{
    array<string> balanced=clone mods
    balanced.append("fd_balance")
    foreach(int setting in settings)
    {
        int plain=FDRearm_Int(name,mods,setting)
        int withBalance=FDRearm_Int(name,balanced,setting)
        FDNext_Check(plain>0 && plain==withBalance,label+" still has an FD damage change: "+plain+" vs "+withBalance)
    }
}

void function FDRearm_Boost(string name,int setting,float scale,string label)
{
    int plain=FDRearm_Int(name,[],setting)
    int boosted=FDRearm_Int(name,["fd_balance"],setting)
    FDNext_Check(plain>0 && fabs(float(boosted)-float(plain)*scale)<=1.0,label+" lost its native FD boost: "+plain+" vs "+boosted)
}

void function FDRearm_WeaponData(entity player)
{
    // Monarch loses the native 80% FD cut on every weapon that had it.
    FDRearm_NoCut("mp_titanweapon_xo16_vanguard",[],[eWeaponVar.damage_near_value_titanarmor,eWeaponVar.damage_far_value_titanarmor],"XO-16")
    FDRearm_NoCut("mp_titanweapon_salvo_rockets",[],[eWeaponVar.explosion_damage,eWeaponVar.explosion_damage_heavy_armor,eWeaponVar.damage_near_value],"Rocket Salvo")
    foreach(string tier in ["upgradeCore_Vanguard","upgradeCore_MissileRack_Vanguard"])
        FDRearm_NoCut("mp_titanweapon_shoulder_rockets",[tier],[eWeaponVar.explosion_damage,eWeaponVar.explosion_damage_heavy_armor,eWeaponVar.damage_near_value_titanarmor],"Multi-Target Missiles "+tier)
    FDRearm_NoCut("mp_titanweapon_fdrl_multi_missiles",["fdrl_addon"],[eWeaponVar.explosion_damage,eWeaponVar.explosion_damage_heavy_armor,eWeaponVar.damage_near_value_titanarmor],"Borrowed Multi-Target Missiles")
    // Ion keeps its native FD boosts.
    FDRearm_Boost("mp_titancore_laser_cannon",eWeaponVar.damage_near_value_titanarmor,1.45,"Laser Core")
    FDRearm_Boost("mp_titanweapon_laser_lite",eWeaponVar.damage_near_value_titanarmor,1.25,"Laser Shot")
    FDRearm_Boost("mp_titanweapon_particle_accelerator",eWeaponVar.damage_near_value,1.1,"Splitter Rifle")
    print("[FD-NEXT] PASS Monarch fd_balance removed on XO-16, Rocket Salvo, both missile tiers and borrowed missiles; Ion boosts kept")

    // Multi-Target Missiles use the Expedition rules in script: 12 rockets
    // (18 with Missile Racks), 30s + 2s refill, 0.25s locks. Weapon files keep
    // the base-game blast radius and damage.
    foreach(string tier in ["upgradeCore_Vanguard","upgradeCore_MissileRack_Vanguard"])
    {
        string name="mp_titanweapon_shoulder_rockets"
        FDNext_Check(fabs(FDRearm_Float(name,[tier],eWeaponVar.explosionradius)-FDRearm_Float(name,[],eWeaponVar.explosionradius))<0.01,"Tier-3 missiles still change blast radius")
        entity weapon=CreateWeaponEntityByName(name,<0,0,0>,<0,0,0>)
        weapon.SetMods([tier])
        FDNext_Check(FDRL_MissileCount(weapon)==(tier=="upgradeCore_Vanguard"?12:18),"Monarch missile pool is not 12, or 18 with Missile Racks")
        weapon.Destroy()
    }
    string borrowed="mp_titanweapon_fdrl_multi_missiles"
    FDNext_Check(fabs(FDRearm_Float(borrowed,["fdrl_addon"],eWeaponVar.explosionradius)-120.0)<0.01,"Borrowed missile radius is not base game")
    var run=FDRL_Run(player)
    table times=FDRL_MissileTimes(run.shared)
    float scale=1.0-0.08*float(expect int(run.shared.ranks.ability))
    FDNext_Check(FDRL_MissileCapacity(0.0)==12 && FDRL_MissileCapacity(0.0,FDRL_MISSILE_RACK_COUNT)==18 && fabs(expect float(times.recharge)-30.0*scale)<0.01 && fabs(expect float(times.delay)-2.0*scale)<0.01,"Missile script does not use the Expedition pool or timing")
    FDNext_Check(fabs(FDRL_MISSILE_LOCK_TIME-0.25)<0.001 && fabs(FDRL_MISSILE_RANGE-2000.0)<0.01,"Missile lock time or range is not Expedition")
    FDNext_Check(FDRL_Description("multi_missiles").find("12")!=null && FDRL_AugmentDetails("multi_missiles").find("30s")!=null,"Borrowed missile description does not say 12 rockets and 30s")
    print("[FD-NEXT] PASS Expedition missile values: Monarch 12/18, borrowed 12, 30s + 2s, 0.25s locks, 2000 range, 120 radius")
    // Core 4 Siphon area stacks with every native Siphon upgrade without a mod conflict.
    string siphon="mp_titanweapon_stun_laser"
    FDNext_Check(fabs(FDRearm_Float(siphon,["fdrl_core4_field"],eWeaponVar.explosionradius)-350.0)<0.01,"Core 4 area without upgrades is not 350")
    FDNext_Check(fabs(FDRearm_Float(siphon,["energy_transfer","fdrl_core4_field_transfer"],eWeaponVar.explosionradius)-350.0)<0.01,"Core 4 area with Energy Transfer is not 350")
    FDNext_Check(fabs(FDRearm_Float(siphon,["energy_field","fdrl_core4_field_large"],eWeaponVar.explosionradius)-500.0)<0.5,"Core 4 area with Energy Field is not 500")
    FDNext_Check(fabs(FDRearm_Float(siphon,["energy_field_energy_transfer","fdrl_core4_field_large"],eWeaponVar.explosionradius)-500.0)<0.5,"Core 4 area with both upgrades is not 500")
    print("[FD-NEXT] PASS Core 4 Siphon area: 350 base or Energy Transfer, 500 with Energy Field")
}

void function FDRearm_ModelChecks()
{
    FDNext_Check(FDRL_MonarchValid({count=3,owned=[1],scaling=0}),"Older Monarch record without a Core counter is rejected")
    FDNext_Check(FDRL_MonarchValid({count=3,owned=[1],scaling=0,cores=5}),"Core counter is rejected")
    FDNext_Check(!FDRL_MonarchValid({count=3,owned=[1],scaling=0,cores=-1}) && !FDRL_MonarchValid({count=3,owned=[1],scaling=0,cores=1.5}),"Invalid Core counter is accepted")
    FDNext_Check(FDRL_MonarchCores({count=0,owned=[],scaling=0})==0,"Missing Core counter does not read as zero")
    table run={monarch={count=3,owned=[1,4,7],scaling=0,cores=6}}
    FDRL_MonarchReset(run,true)
    FDNext_Check(run.monarch.cores==6,"Cleanup or Retry cleared the Core counter")
    FDRL_MonarchReset(run,false)
    FDNext_Check(run.monarch.cores==0 && run.monarch.count==0,"Titan destruction kept the Core counter")
    print("[FD-NEXT] PASS Core counter: old saves, invalid values, Retry cleanup keeps it, Titan destruction clears it")
}

void function FDRearm_Core(entity player,int expected)
{
    entity soul=player.GetTitanSoul()
    entity core=player.GetOffhandWeapon(OFFHAND_EQUIPMENT)
    var run=FDRL_Run(player)
    int before=FDRL_MonarchCores(run.monarch)
    // Wait for any offhand animation, such as Rearm, to return the main weapon.
    float ready=Time()+4.0
    while(Time()<ready && (!IsValid(player.GetActiveWeapon()) || player.GetActiveWeapon().IsWeaponOffhand())) wait 0.05
    SoulTitanCore_SetNextAvailableTime(soul,1.0)
    wait 0.5
    // The native Core attack stamps each use, including Encore, which spends no charge.
    float lastUse="fdrlLastMonarchUse" in soul.s ? expect float(soul.s.fdrlLastMonarchUse) : -1.0
    ServerToClientStringCommand(player,"fd_rearm_input core")
    float deadline=Time()+4.0
    while(Time()<deadline && (!("fdrlLastMonarchUse" in soul.s) || expect float(soul.s.fdrlLastMonarchUse)==lastUse)) wait 0.05
    FDNext_Check("fdrlLastMonarchUse" in soul.s && expect float(soul.s.fdrlLastMonarchUse)!=lastUse,"Real Upgrade Core input did not fire")
    wait 0.2
    print("[FD-NEXT] Monarch Core fired before="+before+" after="+FDRL_MonarchCores(run.monarch)+" expected="+expected)
    FDNext_Check(FDRL_MonarchCores(run.monarch)==expected,"Core counter expected "+expected+" got "+FDRL_MonarchCores(run.monarch))
    wait core.GetCoreDuration()+0.5
}

// Electric Smoke keeps its native earned charges, so Rearm must not change it.
string function FDRearm_SmokeState(entity player)
{
    foreach(entity offhand in player.GetOffhandWeapons())
        if(offhand.GetWeaponClassName()=="mp_titanability_electric_smoke")
            return "clip="+offhand.GetWeaponPrimaryClipCount()+" ammo="+offhand.GetWeaponPrimaryAmmoCount()
    return "none"
}

// Empty every refillable resource and put the borrowed powers on cooldown.
void function FDRearm_Spend(entity player)
{
    var run=FDRL_Run(player)
    entity soul=player.GetTitanSoul()
    soul.SetShieldHealth(0)
    player.GetOffhandWeapon(OFFHAND_RIGHT).SetWeaponPrimaryClipCount(0)
    player.GetOffhandWeapon(OFFHAND_LEFT).SetWeaponPrimaryClipCount(0)
    // Give one native earned Smoke charge so the "unchanged" check has something to watch.
    if(FDRearm_SmokeState(player)=="none") GiveOffhandElectricSmoke(player)
    player.Server_SetDodgePower(0.0)
    entity rearm=player.GetOffhandWeapon(OFFHAND_ANTIRODEO)
    rearm.SetWeaponPrimaryClipCount(rearm.GetWeaponPrimaryClipCountMax())
    float now=Time()
    foreach(string id in ["arc_wave","fire_wall","heat_shield"])
    {
        run.shared.powerReady[id] <- now+30.0
        run.builds.vanguard.powerReady[id] <- now+30.0
    }
    run.shared.timers.flight <- now+30.0
    run.shared.timers.wall <- now+30.0
    run.pilotReady["4"] <- now+30.0
}

void function FDRearm_Use(entity player)
{
    entity ordnance=player.GetOffhandWeapon(OFFHAND_RIGHT)
    entity rearm=player.GetOffhandWeapon(OFFHAND_ANTIRODEO)
    FDNext_Check(rearm.GetWeaponPrimaryClipCount()==rearm.GetWeaponPrimaryClipCountMax(),"Rearm is not ready before the test press")
    float dashBefore=player.GetDodgePower()
    float started=Time()
    float deadline=Time()+5.0
    ServerToClientStringCommand(player,"fd_rearm_input rearm")
    // Native Rearm empties its own clip when it fires.
    while(Time()<deadline && rearm.GetWeaponPrimaryClipCount()==rearm.GetWeaponPrimaryClipCountMax()) wait 0.02
    FDNext_Check(rearm.GetWeaponPrimaryClipCount()<rearm.GetWeaponPrimaryClipCountMax(),"Real Rearm input did not fire")
    print("[FD-NEXT] Rearm fired after="+(Time()-started)+" ordnance="+ordnance.GetWeaponPrimaryClipCount()+"/"+ordnance.GetWeaponPrimaryClipCountMax()+" dash before="+dashBefore+" after="+player.GetDodgePower())
    FDNext_Check(ordnance.GetWeaponPrimaryClipCount()==ordnance.GetWeaponPrimaryClipCountMax(),"Real Rearm did not refill ordnance")
    wait 0.3
}

// Fire Monarch's own Siphon at a target with real input. Returns the Core 4
// smoke origin, or null when no cloud was made.
var function FDCores_Siphon(entity player,entity target)
{
    entity siphon=player.GetOffhandWeapon(OFFHAND_LEFT)
    float ready=Time()+4.0
    while(Time()<ready && (!IsValid(player.GetActiveWeapon()) || player.GetActiveWeapon().IsWeaponOffhand())) wait 0.05
    siphon.SetWeaponPrimaryClipCount(siphon.GetWeaponPrimaryClipCountMax())
    if("fdrlSiphonSmokeOrigin" in player.s) delete player.s.fdrlSiphonSmokeOrigin
    player.SnapEyeAngles(VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition()))
    wait 0.3
    ServerToClientStringCommand(player,"fd_rearm_input siphon")
    float deadline=Time()+4.0
    while(Time()<deadline && siphon.GetWeaponPrimaryClipCount()==siphon.GetWeaponPrimaryClipCountMax())
    {
        player.SnapEyeAngles(VectorToAngles(target.GetWorldSpaceCenter()-player.EyePosition()))
        wait 0.02
    }
    FDNext_Check(siphon.GetWeaponPrimaryClipCount()<siphon.GetWeaponPrimaryClipCountMax(),"Real Siphon input did not fire")
    wait 0.4
    return "fdrlSiphonSmokeOrigin" in player.s ? player.s.fdrlSiphonSmokeOrigin : null
}

entity function FDCores_Target(vector origin,int team,string name)
{
    entity titan=FDTitanTeam_CreateNPC("titan_atlas_tracker",origin,<0,180,0>,name,false)
    SetTeam(titan,team)
    titan.EnableNPCFlag(NPC_IGNORE_ALL | NPC_DISABLE_SENSING)
    titan.SetMaxHealth(50000)
    titan.SetHealth(50000)
    return titan
}

// Run Monarch's native execution (Energy Thief kit) and time it.
float function FDCores_Execute(entity player,string label)
{
    float ready=Time()+4.0
    while(Time()<ready && (!IsValid(player.GetActiveWeapon()) || player.GetActiveWeapon().IsWeaponOffhand())) wait 0.05
    entity target=FDTitanTeam_CreateNPC("titan_stryder_sniper",player.GetOrigin()+<0,120,0>,<0,180,0>,"Execution target",false)
    SetTeam(target,TEAM_IMC)
    target.EnableNPCFlag(NPC_IGNORE_ALL | NPC_DISABLE_SENSING)
    entity soul=player.GetTitanSoul()
    soul.SetShieldHealth(0)
    float started=Time()
    waitthread FDMonarchRearm_Execute(player,target)
    float duration=Time()-started
    FDNext_Check(IsAlive(player) && player.IsTitan() && (!IsValid(target) || !IsAlive(target)),label+" execution did not finish")
    FDNext_Check(soul.GetShieldHealth()>0,label+" Energy Thief did not give its battery")
    print("[FD-NEXT] Monarch "+label+" Energy Thief execution duration="+duration+" rate="+FDRL_MonarchExecutionRate(player))
    wait 1.0
    return duration
}

void function FDNext_MonarchRearm(entity player)
{
    GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
    FDRearm_ModelChecks()
    vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist("vanguard"),origin,<0,0,0>)
    DispatchSpawn(npc)
    PilotBecomesTitan(player,npc)
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    foreach(entity ally in GetNPCArrayOfTeam(TEAM_MILITIA))
        if(ally.IsTitan() && ally.GetTitanSoul()!=player.GetTitanSoul()) ally.Destroy()
    FDNext_Check(GetTitanCharacterName(player)=="vanguard","Fixture Titan is not Monarch")
    FDNext_Check(player.GetOffhandWeapon(OFFHAND_RIGHT).GetWeaponClassName()=="mp_titanweapon_salvo_rockets","Monarch did not start with Rocket Salvo")
    FDRearm_WeaponData(player)

    var run=FDRL_Run(player)
    entity soul=player.GetTitanSoul()
    array owned
    foreach(string id in FDRearm_Powers()) owned.append(id)
    run.shared.augments=owned
    run.shared.abilityKeys={}
    foreach(int index,string id in FDRearm_Powers()) run.shared.abilityKeys[id] <- index+1
    run.builds.vanguard.encoreReady=false
    run.monarch={count=0,owned=[],scaling=0,cores=0}
    if(!("pilotReady" in run)) run.pilotReady <- {}
    FDRL_Apply(player)
    array ids=FDRL_OrderedAbilityIDs(run.builds.vanguard)
    foreach(string id in FDRearm_Powers()) FDNext_Check(ids.contains(id),"Borrowed power is not active on Monarch: "+id)
    print("[FD-NEXT] Monarch borrowed powers active="+ids.len())

    // Monarch has no damage trial or Evolution card; Core 6 is its Evolution.
    FDRL_TrialAttach(player,run)
    FDNext_Check(!run.trial.len(),"Monarch started a damage trial")
    FDNext_Check(!FDRL_GOLD_BUNDLES.contains("gold_monarch") && !FDRL_EVOLUTIONS.contains("siphon_mark"),"Old Monarch Evolution card or Siphon Mark still exists")
    FDNext_Check(FDRL_ValidateRunSnapshot(FDRL_PlayerCheckpoint(player).run),"Monarch checkpoint is invalid")
    FDNext_Check(FDRL_TrialPacket(run).name=="Monarch Upgrade Cores","Tab does not show Monarch Core progress")
    GivePassive(soul,ePassives.PAS_VANGUARD_COREMETER)

    for(int use=1;use<=3;use++) waitthread FDRearm_Core(player,use)
    vector ahead=player.GetOrigin()+AnglesToForward(<0,player.EyeAngles().y,0>)*900.0
    entity enemy=FDCores_Target(ahead,TEAM_IMC,"Core 4 Siphon target")
    entity ally=FDCores_Target(ahead+AnglesToRight(<0,player.EyeAngles().y,0>)*220.0,TEAM_MILITIA,"Core 4 ally")
    wait 0.5
    FDNext_Check(FDCores_Siphon(player,enemy)==null,"Siphon made Core 4 smoke before Core 4")
    entity siphonWeapon=player.GetOffhandWeapon(OFFHAND_LEFT)
    FDNext_Check(!siphonWeapon.HasMod("fdrl_core4_field"),"Siphon has the Core 4 area before Core 4")
    print("[FD-NEXT] PASS before Core 4: no Siphon area or smoke")

    waitthread FDRearm_Core(player,4)
    FDNext_Check(siphonWeapon.HasMod("fdrl_core4_field") && fabs(siphonWeapon.GetWeaponSettingFloat(eWeaponVar.explosionradius)-350.0)<0.01,"Core 4 did not give Siphon its 350 area")
    string smokeCharges=FDRearm_SmokeState(player)
    ally.GetTitanSoul().SetShieldHealth(0)
    var cloud=FDCores_Siphon(player,enemy)
    FDNext_Check(cloud!=null,"Core 4 Siphon did not leave Electric Smoke")
    vector cloudOrigin=expect vector(cloud)
    print("[FD-NEXT] Core 4 smoke distance to target="+Distance2D(cloudOrigin,enemy.GetOrigin()))
    FDNext_Check(Distance2D(cloudOrigin,enemy.GetOrigin())<300.0,"Core 4 smoke did not land at the Siphon impact")
    FDNext_Check(StatusEffect_Get(enemy,eStatusEffect.move_slow)>0.0,"Core 4 smoke did not slow the enemy")
    wait 1.0
    int allyShield=ally.GetTitanSoul().GetShieldHealth()
    int allyMax=ally.GetTitanSoul().GetShieldHealthMax()
    print("[FD-NEXT] Core 4 ally shield="+allyShield+"/"+allyMax+" slow="+StatusEffect_Get(enemy,eStatusEffect.move_slow))
    FDNext_Check(allyShield>0 && allyShield<=int(allyMax*0.4),"Core 4 smoke did not restore ally shields at about 10% per second")
    FDNext_Check(FDRearm_SmokeState(player)==smokeCharges,"Core 4 smoke spent an Electric Smoke charge")
    enemy.Destroy()
    ally.Destroy()
    print("[FD-NEXT] PASS Core 4: 350 Siphon area, smoke at impact, enemy slow, ally shields, no Smoke charge spent")
    float normalExecution=FDCores_Execute(player,"Core 4")

    // Before Core 5 Rearm keeps only its native refills.
    FDRearm_Spend(player)
    waitthread FDRearm_Use(player)
    entity siphon=player.GetOffhandWeapon(OFFHAND_LEFT)
    FDNext_Check(siphon.GetWeaponClassName()=="mp_titanweapon_stun_laser","Monarch defensive is not Energy Siphon")
    print("[FD-NEXT] Native Rearm siphon="+siphon.GetWeaponPrimaryClipCount()+"/"+siphon.GetWeaponPrimaryClipCountMax()+" dash="+player.GetDodgePower())
    FDNext_Check(siphon.GetWeaponPrimaryClipCount()==siphon.GetWeaponPrimaryClipCountMax(),"Native Rearm did not refill Energy Siphon")
    FDNext_Check(player.GetDodgePower()>=99.0,"Native Rearm did not refill dash")
    FDNext_Check(soul.GetShieldHealth()==0,"Rearm refilled shields before Core 5")
    FDNext_Check(expect float(run.shared.powerReady.arc_wave)>Time()+20.0 && expect float(run.shared.timers.flight)>Time()+20.0,"Rearm reset borrowed powers before Core 5")
    print("[FD-NEXT] PASS Rearm before Core 5: native ordnance, Siphon and dash refill; shields and borrowed powers unchanged")

    // Encore does not count toward Core 5.
    run.builds.vanguard.encoreReady=true
    waitthread FDRearm_Core(player,4)
    run.builds.vanguard.encoreReady=false
    waitthread FDRearm_Core(player,5)
    float fastExecution=FDCores_Execute(player,"Core 5")
    float ratio=fastExecution/normalExecution
    print("[FD-NEXT] Execution time ratio="+ratio)
    FDNext_Check(ratio>0.55 && ratio<0.8,"Core 5 execution is not about 50% faster")
    print("[FD-NEXT] PASS Core 5 executions: Energy Thief completes faster and still gives its battery")

    // Full Rearm: on-cooldown powers reset; in-use heat shield is skipped.
    FDRearm_Spend(player)
    player.s.fdrlHeldShield <- "heat_shield"
    player.s.fdrlHeldShieldUntil <- Time()+30.0
    float pilotBefore=expect float(run.pilotReady["4"])
    string smokeBefore=FDRearm_SmokeState(player)
    waitthread FDRearm_Use(player)
    delete player.s.fdrlHeldShield
    delete player.s.fdrlHeldShieldUntil
    float now=Time()
    print("[FD-NEXT] Full Rearm shield="+soul.GetShieldHealth()+"/"+soul.GetShieldHealthMax()+" smoke before="+smokeBefore+" after="+FDRearm_SmokeState(player))
    FDNext_Check(soul.GetShieldHealth()==soul.GetShieldHealthMax(),"Full Rearm did not refill shields")
    FDNext_Check(FDRearm_SmokeState(player)==smokeBefore,"Full Rearm changed Electric Smoke charges")
    FDNext_Check(player.GetOffhandWeapon(OFFHAND_LEFT).GetWeaponPrimaryClipCount()==player.GetOffhandWeapon(OFFHAND_LEFT).GetWeaponPrimaryClipCountMax(),"Full Rearm did not refill Energy Siphon")
    FDNext_Check(expect float(run.shared.powerReady.arc_wave)<=now && expect float(run.shared.powerReady.fire_wall)<=now,"Full Rearm did not reset Arc Wave and Fire Wall")
    FDNext_Check(expect float(run.shared.timers.flight)<=now && expect float(run.shared.timers.wall)<=now,"Full Rearm did not reset Flight and Particle Wall cooldowns")
    FDNext_Check(expect float(run.shared.powerReady.heat_shield)>now+20.0,"Full Rearm reset a borrowed power that was in use")
    FDNext_Check(fabs(expect float(run.pilotReady["4"])-pilotBefore)<0.01,"Full Rearm changed a Pilot power")
    foreach(var row in FDRL_AbilityRows(player))
        if(["arc_wave","fire_wall","ion_flight","legion_wall"].contains(expect string(row.id))) FDNext_Check(expect float(row.remaining)<=0.01,"Ability HUD still shows cooldown for "+row.id)
    print("[FD-NEXT] PASS Full Rearm: shields, Siphon, Arc Wave, Fire Wall, Flight and Wall ready; Smoke, held shield and Pilot powers untouched")

    // A standing Particle Wall and a flight in progress are in use, not cooldown.
    entity rearm=player.GetOffhandWeapon(OFFHAND_ANTIRODEO)
    FDPowers_WallCommand(player,[])
    float wallReady=expect float(run.shared.timers.wall)
    FDNext_Check(wallReady>Time() && expect float(FDPowers_BuffState(player).wall)>Time(),"Particle Wall did not deploy")
    FDPowers_FlightCommand(player,[])
    wait 0.3
    FDNext_Check(expect float(FDPowers_BuffState(player).flight)>Time(),"Borrowed Flight did not start")
    run.shared.timers.flight <- Time()+30.0
    float flightReady=expect float(run.shared.timers.flight)
    player.GetOffhandWeapon(OFFHAND_RIGHT).SetWeaponPrimaryClipCount(0)
    player.Server_SetDodgePower(0.0)
    rearm.SetWeaponPrimaryClipCount(rearm.GetWeaponPrimaryClipCountMax())
    waitthread FDRearm_Use(player)
    FDNext_Check(fabs(expect float(run.shared.timers.wall)-wallReady)<0.01,"Full Rearm reset a standing Particle Wall")
    FDNext_Check(fabs(expect float(run.shared.timers.flight)-flightReady)<0.01,"Full Rearm reset Flight while flying")
    print("[FD-NEXT] PASS Full Rearm skips a standing Particle Wall and a flight in progress")

    // Resume starts a fresh Titan life, so checkpoints write zero Cores.
    table snapshot=FDRL_PlayerCheckpoint(player)
    FDNext_Check(snapshot.run.monarch.cores==0 && FDRL_MonarchCores(run.monarch)==5,"Checkpoint changed the live counter or kept Cores for Resume")
    // Core 6: Monarch's Evolution grants all nine native upgrades for this life.
    FDNext_Check(FDRL_TrialPacket(run).name=="Monarch Upgrade Cores","Tab Core progress ended before Core 6")
    // Superior Chassis must raise max and current health like the native upgrade,
    // and Maelstrom must reach an Electric Smoke charge Monarch already holds.
    if(FDRearm_SmokeState(player)=="none") GiveOffhandElectricSmoke(player)
    int maxBefore=player.GetMaxHealth()
    player.SetHealth(maxBefore-2000)
    int healthBefore=player.GetHealth()
    FDNext_Check(!UntypedArrayToStringArray(player.GetPlayerSettingsMods()).contains("core_health_upgrade"),"Superior Chassis was active before Core 6")
    waitthread FDRearm_Core(player,6)
    wait 1.5 // let the periodic stat refresh run after the Core
    print("[FD-NEXT] Core 6 health before="+healthBefore+"/"+maxBefore+" after="+player.GetHealth()+"/"+player.GetMaxHealth()+" bonus="+VANGUARD_CORE8_HEALTH_AMOUNT+" settings="+EncodeJSON({items=player.GetPlayerSettingsMods()}))
    FDNext_Check(UntypedArrayToStringArray(player.GetPlayerSettingsMods()).contains("core_health_upgrade") && player.GetTitanSoul().soul.titanLoadout.setFileMods.contains("core_health_upgrade"),"Core 6 did not apply Superior Chassis settings")
    FDNext_Check(player.GetMaxHealth()==maxBefore+VANGUARD_CORE8_HEALTH_AMOUNT,"Core 6 Superior Chassis did not raise max health")
    FDNext_Check(player.GetHealth()==healthBefore+VANGUARD_CORE8_HEALTH_AMOUNT,"Core 6 Superior Chassis did not add its health")
    bool maelstrom=false
    foreach(entity offhand in player.GetOffhandWeapons()) if(offhand.GetWeaponClassName()=="mp_titanability_electric_smoke" && offhand.HasMod("maelstrom")) maelstrom=true
    FDNext_Check(maelstrom,"Core 6 did not give Maelstrom to Electric Smoke")
    entity primary=player.GetMainWeapons()[0]
    entity rack=player.GetOffhandWeapon(OFFHAND_RIGHT)
    entity field=player.GetOffhandWeapon(OFFHAND_LEFT)
    FDNext_Check(primary.HasMod("arc_rounds_with_battle_rifle") && primary.HasMod("rapid_reload"),"Core 6 did not give the XO-16 upgrades")
    FDNext_Check(rack.GetWeaponClassName()=="mp_titanweapon_shoulder_rockets" && rack.HasMod("upgradeCore_MissileRack_Vanguard"),"Core 6 did not give Multi-Target Missiles with Missile Racks")
    FDNext_Check(field.HasMod("energy_field_energy_transfer") && field.HasMod("fdrl_core4_field_large") && fabs(field.GetWeaponSettingFloat(eWeaponVar.explosionradius)-500.0)<0.01,"Core 6 Energy Field did not get the 500 Core 4 area")
    FDNext_Check(player.GetOffhandWeapon(OFFHAND_ANTIRODEO).HasMod("rapid_rearm"),"Core 6 did not give Rapid Rearm")
    FDNext_Check(!FDRL_TrialPacket(run).len(),"Tab still shows Core progress after Core 6")
    print("[FD-NEXT] PASS Core 6 Evolution: all nine upgrades and the larger Siphon area")
    FDNext_Check(FDRL_RunStorageAvailable(),"Full Rearm disabled saving")
    print("[FD-NEXT] PASS Monarch six-Core path, Full Rearm and missile reset; saving enabled")
    SetConVarInt("fd_next_done",1)
}
#endif
