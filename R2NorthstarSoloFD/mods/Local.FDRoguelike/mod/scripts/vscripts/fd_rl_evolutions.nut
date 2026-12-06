untyped
globalize_all_functions

#if CLIENT
void function FDRL_EvolutionClientInit()
{
    if ( GAMETYPE != "fd" ) return
    PrecacheModel($"models/weapons/titan_bt_rocket_pod/atpov_titan_bt_rocket_pod_right.mdl")
    RegisterSignal("FDRL_TonePodStop")
    AddServerToClientStringCommandCallback("fd_rl_tone_pod",FDRL_TonePodCommand)
    // Observe B without writing a bind or changing the user's controls.
    RegisterButtonPressedCallback( KEY_B, void function(entity player)
    {
        if ( !IsValid(player) || !IsAlive(player) || !player.IsTitan() || clGlobal.isMenuOpen || clGlobal.isSoloDialogMenuOpen ) return
        // A user bind always wins. The console command is available on another key.
        if ( GetKeyBinding(KEY_B) != "" ) return
        player.ClientCommand("fd_shotgun")
    } )
    AddServerToClientStringCommandCallback("fd_rl_legion_hint",FDRL_LegionHintCommand)
}

void function FDRL_LegionHintCommand(array<string> args)
{
    // Sent once when the Legion Power-Up unlocks. A user bind on B replaces
    // the mode switch, so the hint would be wrong then.
    if(GetKeyBinding(KEY_B)!="") return
    AddPlayerHint(5.0,0.5,$"","Press B to switch modes")
}

void function FDRL_TonePodCommand(array<string> args)
{
    entity player=GetLocalViewPlayer()
    if(args.len()<2 || !IsValid(player)) return
    int serial=args[1].tointeger()
    if(args[0]=="begin" && args.len()==3)
    {
        if(!IsAlive(player) || !player.IsTitan() || GetGameState()>=eGameState.Postmatch) return
        float rate=args[2].tofloat()
        if(rate<1.0 || rate>100.0) return
        player.Signal("FDRL_TonePodStop")
        table state={serial=serial,rate=rate,pod=null,anchor=null,finished=false}
        player.s.fdEvoTonePod <- state
        thread FDRL_TonePodAnimation(player,state)
        return
    }
    if(!("fdEvoTonePod" in player.s)) return
    table state=expect table(player.s.fdEvoTonePod)
    if(state.serial!=serial) return
    if(args[0]=="end") { state.finished=true; return }
    if(args[0]!="shot" || state.finished || !IsValid(state.pod) || !IsValid(state.anchor)) return
    entity pod=expect entity(state.pod)
    FDRL_TonePodSequence(pod,expect entity(state.anchor),"attack_seq")
    pod.SetPlaybackRate(expect float(state.rate)/14.0)
    pod.SetCycle(0.0)
    int muzzle=pod.LookupAttachment("muzzle_flash")
    if(muzzle>0) StartParticleEffectOnEntity(pod,GetParticleSystemIndex($"P_wpn_muzzleflash_smr_FP"),FX_PATTACH_POINT_FOLLOW,muzzle)
}

void function FDRL_TonePodAnimation(entity player,table state)
{
    player.EndSignal("OnDestroy")
    player.EndSignal("OnDeath")
    player.EndSignal("FDRL_TonePodStop")
    entity cockpit=player.GetCockpit()
    if(!IsValid(cockpit)) return
    cockpit.EndSignal("OnDestroy")
    entity viewmodel=player.GetViewModelEntity()
    if(!IsValid(viewmodel)) return
    viewmodel.EndSignal("OnDestroy")
    state.anchor=viewmodel
    entity pod=CreateClientSidePropDynamic(player.EyePosition(),<0,0,0>,$"models/weapons/titan_bt_rocket_pod/atpov_titan_bt_rocket_pod_right.mdl")
    state.pod=pod
    OnThreadEnd(void function() : (pod,player,state)
    {
        if(IsValid(pod)) pod.Destroy()
        if(IsValid(player) && "fdEvoTonePod" in player.s && player.s.fdEvoTonePod==state) delete player.s.fdEvoTonePod
    })
    pod.RenderWithViewModels(true)
    FDRL_TonePodSequence(pod,viewmodel,"draw_seq")
    wait 0.25
    // Actual server launches drive the fire sequence. A long multi-target
    // volley must not lose its pod when server frames take longer than 1/rate.
    while(!state.finished)
    {
        if(!player.IsTitan() || GetGameState()>=eGameState.Postmatch || player.ContextAction_IsActive() || player.IsPhaseShifted() || TitanCoreInUse(player)) return
        WaitFrame()
    }
    pod.SetPlaybackRate(1.0)
    FDRL_TonePodSequence(pod,viewmodel,"holster_seq")
    wait 0.2
}

void function FDRL_TonePodSequence(entity pod,entity viewmodel,string sequence)
{
    // Change the bone sequence while detached: this asset has no REF tag.
    // Reattach in the same frame so the engine follows the current render
    // viewmodel, including fast dashes and turns, without a script-frame delay.
    if(IsValid(pod.GetParent())) pod.ClearParent()
    pod.Anim_NonScriptedPlay(sequence)
    pod.SetParent(viewmodel,"",false)
    pod.SetAttachOffsetOrigin(FDRL_TONE_POD_OFFSET)
    pod.SetAttachOffsetAngles(<0,0,0>)
}
#endif

#if SERVER
struct
{
    array trails
} fdEvo

void function FDRL_EvolutionInit()
{
    if ( GAMETYPE != "fd" ) return
    if(FDRL_DEVELOPMENT_ENABLED) AddClientCommandCallback("fd_evolution",FDRL_EvolutionCommand)
    AddClientCommandCallback("fd_shotgun",FDRL_EvolutionShotgunCommand)
    RegisterWeaponDamageSources({ fd_evo_cluster="Flight Core Cluster", fd_evo_phase_fire="Phase Fire" })
    PrecacheWeapon("mp_titanweapon_fdrl_arc_wave")
    PrecacheParticleSystem($"P_wpn_meteor_exp_trail")
    PrecacheParticleSystem($"P_impact_exp_arcball_default")
    thread FDRL_EvolutionManager()
}

bool function FDRL_EvolutionHas( entity titan, string id )
{
    if ( GAMETYPE != "fd" || !IsValid(titan) || !titan.IsTitan() || FDRL_IsCleanup() ) return false
    local data=FDRL_DamageBuild(titan)
    return FDRL_TrialHas(titan,id) || expect bool(data!=null && "shared" in data.run && "evolutions" in data.run.shared && data.run.shared.evolutions.contains(id))
}

bool function FDRL_EvolutionCommand(entity player,array<string> args)
{
    if(!FDRL_DEVELOPMENT_ENABLED) return true
    if ( !IsValidPlayer(player) || player.GetTeam()!=TEAM_MILITIA || FDRL_Run(player)==null || FDRL_IsCleanup() ) return true
    var run=FDRL_Run(player)
    if (!("evolutions" in run.shared)) run.shared.evolutions <- []
    if(args.len()==0 || args[0]=="list")
    {
        foreach(string id in FDRL_EVOLUTIONS) print("[FD-EVOLUTION] "+id+": "+(run.shared.evolutions.contains(id)?"on":"off")+"; "+FDRL_EvolutionName(id))
        FDRL_Message(player,"Evolution list printed in the console.")
        return true
    }
    if(args.len()>2 || (args[0]!="all" && !FDRL_EVOLUTIONS.contains(args[0])) || (args.len()==2 && !["on","off"].contains(args[1]))) return true
    bool enabled=args.len()==1 || args[1]=="on"
    foreach(string id in FDRL_EVOLUTIONS)
    {
        if(args[0]!="all" && args[0]!=id) continue
        int index=expect int(run.shared.evolutions.find(id))
        if(enabled && index<0) run.shared.evolutions.append(id)
        else if(!enabled && index>=0) run.shared.evolutions.remove(index)
    }
    FDRL_Apply(player)
    FDRL_Message(player,enabled?"Evolution effects enabled for this run.":"Evolution effects disabled for this run.")
    return true
}

void function FDRL_EvolutionMod(entity weapon,string mod,bool enabled)
{
    if(!IsValid(weapon)) return
    array<string> mods=weapon.GetMods()
    bool present=mods.contains(mod)
    if(present==enabled) return
    if(enabled) mods.append(mod)
    else mods.fastremovebyvalue(mod)
    int clip=weapon.GetWeaponPrimaryClipCount()
    int ammo=weapon.GetWeaponPrimaryAmmoCount()
    float charge=weapon.IsChargeWeapon()?weapon.GetWeaponChargeFraction():-1.0
    weapon.SetMods(mods)
    weapon.SetWeaponPrimaryClipCount(clip)
    weapon.SetWeaponPrimaryAmmoCount(ammo)
    if(charge>=0.0 && weapon.IsChargeWeapon()) weapon.SetWeaponChargeFractionForced(charge)
}

void function FDRL_EvolutionWeapon(entity titan,entity weapon)
{
    if(!IsValid(titan) || !titan.IsTitan() || !IsValid(weapon)) return
    string name=weapon.GetWeaponClassName()
    if(name=="melee_titan_sword")
    {
        bool enabled=FDRL_TitanType(titan)=="ronin" && FDRL_EvolutionHas(titan,"sword_arc")
        if(weapon.HasMod("fd_evo_sword_speed")!=enabled)
        {
            array<string> mods=weapon.GetMods()
            if(enabled) mods.append("fd_evo_sword_speed")
            else mods.fastremovebyvalue("fd_evo_sword_speed")
            weapon.SetMods(mods)
        }
    }
    if(name=="mp_titanweapon_predator_cannon")
    {
        if(!("fdEvoShotgun" in weapon.s) && weapon.HasMod("fd_evo_shotgun")) weapon.s.fdEvoShotgun <- true
        bool owned=FDRL_EvolutionHas(titan,"legion_shotgun")
        bool active="fdEvoShotgun" in weapon.s && expect bool(weapon.s.fdEvoShotgun) && owned
        bool powerShot=weapon.HasMod("CloseRangePowerShot") || weapon.HasMod("LongRangePowerShot")
        if(!owned && weapon.HasMod("fd_evo_shotgun")) FDRL_EvolutionShotgunOff(weapon)
        if(active && !powerShot) FDRL_EvolutionMod(weapon,"LongRangeAmmo",false)
        FDRL_EvolutionMod(weapon,"fd_evo_shotgun",active && !powerShot)
        FDRL_EvolutionMod(weapon,"fd_evo_shotgun_cost",active && !powerShot && !weapon.HasMod("Smart_Core"))
    }
    if(name=="mp_titanweapon_sticky_40mm" || name=="mp_titanweapon_tracker_rockets") FDRL_EvolutionMod(weapon,"fd_evo_tone",FDRL_EvolutionHas(titan,"tone_barrage"))
    if(name=="mp_titanweapon_tracker_rockets" && titan.IsPlayer() && !("fdEvoToneInput" in titan.s))
    {
        AddButtonPressedPlayerInputCallback(titan,IN_OFFHAND0,FDRL_EvolutionTonePressed)
        AddButtonReleasedPlayerInputCallback(titan,IN_OFFHAND0,FDRL_EvolutionToneReleased)
        titan.s.fdEvoToneInput <- true
    }
    if(name=="mp_titancore_salvo_core") FDRL_EvolutionMod(weapon,"fd_evo_salvo",FDRL_EvolutionHas(titan,"super_salvo"))
    // Napalm Launcher: player Scorch only; friendly NPC Scorches keep the native gun.
    if(name=="mp_titanweapon_meteor") FDRL_EvolutionMod(weapon,"fd_evo_napalm",titan.IsPlayer() && FDRL_TitanType(titan)=="scorch" && FDRL_EvolutionHas(titan,"thermite_shields"))
}

void function FDRL_EvolutionApply(entity titan)
{
    foreach(entity weapon in titan.GetMainWeapons()) FDRL_EvolutionWeapon(titan,weapon)
    foreach(entity weapon in titan.GetOffhandWeapons()) FDRL_EvolutionWeapon(titan,weapon)
    entity melee=titan.GetMeleeWeapon()
    if(IsValid(melee)) FDRL_EvolutionWeapon(titan,melee)
}

bool function FDRL_EvolutionShotgunCommand(entity player,array<string> args)
{
    if(args.len()!=0 || !IsValidPlayer(player) || !IsAlive(player) || !FDRL_EvolutionHas(player,"legion_shotgun") || FDRL_TitanType(player)!="legion" || player.ContextAction_IsActive() || player.IsPhaseShifted()) return true
    entity weapon=player.GetActiveWeapon()
    if(!IsValid(weapon) || weapon.GetWeaponClassName()!="mp_titanweapon_predator_cannon" || weapon.IsReloading() || weapon.HasMod("CloseRangePowerShot") || weapon.HasMod("LongRangePowerShot")) return true
    if(!weapon.HasMod("Smart_Core") && (TitanCoreInUse(player) || FDRL_CoreControlsWeapons(player))) return true
    bool active="fdEvoShotgun" in weapon.s && expect bool(weapon.s.fdEvoShotgun)
    if(active) FDRL_EvolutionShotgunOff(weapon)
    else
    {
        weapon.s.fdEvoReturnLong <- weapon.HasMod("LongRangeAmmo")
        player.SetPlayerNetBool("fdrlShotgunLong",expect bool(weapon.s.fdEvoReturnLong))
        weapon.s.fdEvoShotgun <- true
    }
    FDRL_EvolutionWeapon(player,weapon)
    FDRL_Message(player,weapon.s.fdEvoShotgun?"Shotgun mode on.":"Shotgun mode off.")
    return true
}

void function FDRL_EvolutionModeSwitch(entity owner)
{
    foreach(entity weapon in owner.GetMainWeapons())
        if(weapon.GetWeaponClassName()=="mp_titanweapon_predator_cannon")
        { FDRL_EvolutionShotgunOff(weapon) }
}

void function FDRL_EvolutionShotgunOff(entity weapon)
{
    weapon.s.fdEvoShotgun <- false
    FDRL_EvolutionMod(weapon,"fd_evo_shotgun_cost",false)
    bool restore="fdEvoReturnLong" in weapon.s && expect bool(weapon.s.fdEvoReturnLong)
    FDRL_EvolutionMod(weapon,"fd_evo_shotgun",false)
    if(restore) FDRL_EvolutionMod(weapon,"LongRangeAmmo",true)
    weapon.s.fdEvoReturnLong <- false
    entity owner=weapon.GetWeaponOwner()
    if(IsValid(owner) && owner.IsPlayer()) owner.SetPlayerNetBool("fdrlShotgunLong",false)
}

void function FDRL_EvolutionLegionCoreStart(entity titan)
{
    foreach(entity weapon in titan.GetMainWeapons())
    {
        if(weapon.GetWeaponClassName()!="mp_titanweapon_predator_cannon") continue
        // Core starts in close range and does not restore shotgun on expiry.
        weapon.s.fdEvoReturnLong <- false
        FDRL_EvolutionShotgunOff(weapon)
        FDRL_EvolutionMod(weapon,"LongRangeAmmo",false)
        foreach(entity offhand in titan.GetOffhandWeapons())
        {
            if(offhand.GetWeaponClassName()=="mp_titanability_ammo_swap") FDRL_EvolutionMod(offhand,"ammo_swap_ranged_mode",false)
            if(offhand.GetWeaponClassName()=="mp_titanability_power_shot") FDRL_EvolutionMod(offhand,"power_shot_ranged_mode",false)
        }
    }
}

void function FDRL_EvolutionCoreReset(entity titan)
{
    entity soul=titan.GetTitanSoul()
    if(IsValid(soul)) soul.s.fdEvoFiring <- 0.0
}

void function FDRL_EvolutionLegionFired(entity weapon)
{
    entity owner=weapon.GetWeaponOwner()
    if(!IsValid(owner) || !FDRL_EvolutionHas(owner,"smart_ramp") || !TitanCoreInUse(owner)) return
    entity soul=owner.GetTitanSoul()
    if(!IsValid(soul)) return
    float elapsed="fdEvoFiring" in soul.s?FDRL_Number(soul.s.fdEvoFiring):0.0
    float interval=1.0/max(1.0,weapon.GetWeaponSettingFloat(eWeaponVar.fire_rate))
    if(weapon.HasMod("fd_evo_shotgun")) interval+=weapon.GetWeaponSettingFloat(eWeaponVar.charge_time)
    soul.s.fdEvoFiring <- min(5.0,elapsed+interval)
}

void function FDRL_EvolutionDamage(entity victim,var info)
{
    entity source=DamageInfo_GetInflictor(info)
    entity attacker=DamageInfo_GetAttacker(info)
    if(IsValid(source) && "fdEvoPhaseFire" in source.s) DamageInfo_ScaleDamage(info,0.5)
    if(IsValid(source) && "fdEvoCoreScale" in source.s) DamageInfo_ScaleDamage(info,FDRL_Number(source.s.fdEvoCoreScale))
    if(!IsValid(attacker) || !attacker.IsTitan()) return
    if(DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId.mp_titanweapon_predator_cannon && FDRL_EvolutionHas(attacker,"smart_ramp") && TitanCoreInUse(attacker))
    {
        entity soul=attacker.GetTitanSoul()
        if(IsValid(soul) && "fdEvoFiring" in soul.s) DamageInfo_ScaleDamage(info,1.0+min(5.0,FDRL_Number(soul.s.fdEvoFiring))/5.0)
    }
}

void function FDRL_EvolutionRailgunDamage(entity victim,var info)
{
    FDRL_WeakpointDamage(victim,info)
    entity attacker=DamageInfo_GetAttacker(info)
    if(!IsValid(attacker) || !attacker.IsTitan() || !FDRL_EvolutionHas(attacker,"railgun_nuke")) return
    if((victim.IsTitan() || victim.GetClassName()=="npc_super_spectre") && IsEnemyTeam(victim.GetTeam(),attacker.GetTeam()) &&
        CritWeaponInDamageInfo(info) && IsCriticalHit(attacker,victim,DamageInfo_GetHitBox(info),DamageInfo_GetDamage(info),DamageInfo_GetDamageType(info)))
        DamageInfo_ScaleDamage(info,1.3)
}

void function FDRL_EvolutionPostDamage(entity victim,var info,float shieldDamage=0.0)
{
    entity attacker=DamageInfo_GetAttacker(info)
    if(!IsValid(attacker) || !IsAlive(attacker) || !attacker.IsTitan() || victim==attacker || !IsEnemyTeam(victim.GetTeam(),attacker.GetTeam()) || FDRL_IsCleanup()) return
    if(DamageInfo_GetForceKill(info) || IsInstantDeath(info)) return
    float actual=max(0.0,min(DamageInfo_GetDamage(info),float(victim.GetHealth())))+max(0.0,shieldDamage)
    if(actual<=0.0) return
    FDRL_TrialDamage(victim,info,actual)
    int source=DamageInfo_GetDamageSourceIdentifier(info)
    entity attackWeapon=DamageInfo_GetWeapon(info)
    bool laser=source==eDamageSourceId.mp_titanweapon_laser_lite || (IsValid(attackWeapon) && ["mp_titanweapon_laser_lite","mp_titanweapon_fdrl_laser_lite"].contains(attackWeapon.GetWeaponClassName()))
    bool evolvedLaser=FDRL_EvolutionHas(attacker,"laser_charge")
    bool borrowedLaser=IsValid(attackWeapon) && attackWeapon.GetWeaponClassName()=="mp_titanweapon_fdrl_laser_lite"
    if(laser && (evolvedLaser || borrowedLaser))
    {
        entity weapon=attackWeapon
        if(IsValid(weapon) && "fdEvoLaserSerial" in weapon.s && !("fdEvoLaserAward" in weapon.s && weapon.s.fdEvoLaserAward==weapon.s.fdEvoLaserSerial))
        {
            weapon.s.fdEvoLaserAward <- weapon.s.fdEvoLaserSerial
            FDRL_AddEvolutionCoreCredit(attacker,evolvedLaser?0.5:0.25,evolvedLaser) // Gold is flat; replace, never add both grants.
        }
    }
    if(source==eDamageSourceId.mp_titanweapon_heat_shield && FDRL_EvolutionHas(attacker,"heat_heal"))
    {
        entity soul=attacker.GetTitanSoul()
        float maximum=float(attacker.GetMaxHealth())*0.10
        if(!("fdEvoHealHistory" in soul.s)) soul.s.fdEvoHealHistory <- []
        array history=expect array(soul.s.fdEvoHealHistory)
        float used=0.0
        for(int i=history.len()-1;i>=0;i--)
        {
            if(history[i].at<=Time()-1.0) history.remove(i)
            else used+=FDRL_Number(history[i].amount)
        }
        float fraction="fdEvoHealFraction" in soul.s?FDRL_Number(soul.s.fdEvoHealFraction):0.0
        float wanted=actual*0.4+fraction
        int amount=minint(int(floor(wanted)),maxint(0,int(floor(maximum-used))))
        amount=minint(amount,attacker.GetMaxHealth()-attacker.GetHealth())
        soul.s.fdEvoHealFraction <- wanted-floor(wanted)
        if(amount>0)
        {
            history.append({at=Time(),amount=amount})
            attacker.SetHealth(attacker.GetHealth()+amount)
        }
    }
}

bool function FDRL_EvolutionOwnThermite(entity victim,var info)
{
    if(victim!=DamageInfo_GetAttacker(info) || !FDRL_EvolutionHas(victim,"thermite_shields")) return false
    entity soul=victim.GetTitanSoul()
    if(IsValid(soul)) soul.s.fdEvoThermiteUntil <- Time()+0.12
    DamageInfo_SetDamage(info,0.0)
    return true
}

// Scorch Evolution: every thermite pool from an evolved Scorch (gun, Firewall,
// Incendiary Trap, Scorched Earth) lingers this many seconds longer.
const float FDRL_EVO_THERMITE_LINGER = 5.0

float function FDRL_EvolutionThermiteLinger(entity owner)
{
    if(!FDRL_EvolutionHas(owner,"thermite_shields") || FDRL_TitanType(owner)!="scorch") return 0.0
    return FDRL_EVO_THERMITE_LINGER
}

// Native thermite stops when its shared damage helper expires. Swap in one
// longer-lived helper per original, so every segment keeps the native
// once-per-tick rule and the run's damage tags.
entity function FDRL_EvolutionThermiteInflictor(entity inflictor,float lifetime)
{
    if(!IsValid(inflictor)) return inflictor
    if("fdEvoLongInflictor" in inflictor.s && IsValid(inflictor.s.fdEvoLongInflictor)) return expect entity(inflictor.s.fdEvoLongInflictor)
    entity longer=CreateOncePerTickDamageInflictorHelper(lifetime)
    longer.SetOrigin(inflictor.GetOrigin())
    foreach(key,value in inflictor.s) longer.s[key] <- value
    longer.e.onlyDamageEntitiesOnce=inflictor.e.onlyDamageEntitiesOnce
    longer.e.onlyDamageEntitiesOncePerTick=inflictor.e.onlyDamageEntitiesOncePerTick
    inflictor.s.fdEvoLongInflictor <- longer
    return longer
}

void function FDRL_EvolutionTagCore(entity source,entity owner)
{
    FDRL_CaptureDamageSource(source,owner)
    entity soul=owner.GetTitanSoul()
    source.s.fdEvoCoreScale <- IsValid(soul)?FDRL_CoreDamageScale(soul):1.0 // Overdrive ramp at fire time
}

void function FDRL_EvolutionSword(entity titan)
{
    if(!FDRL_EvolutionHas(titan,"sword_arc") || FDRL_TitanType(titan)!="ronin" || !TitanCoreInUse(titan)) return
    entity melee=titan.GetMeleeWeapon()
    if(!IsValid(melee)) return
    entity soul=titan.GetTitanSoul()
    soul.s.fdEvoSwingSerial <- ("fdEvoSwingSerial" in soul.s?soul.s.fdEvoSwingSerial:0)+1
    // Arm at swing start; release from the native melee contact animation event.
    soul.s.fdEvoSwordArmed <- expect int(soul.s.fdEvoSwingSerial)
}

void function FDRL_EvolutionSwordCut(entity titan)
{
    if(!IsAlive(titan) || !titan.IsTitan() || !TitanCoreInUse(titan) || titan.IsPhaseShifted() ||
        titan.ContextAction_IsActive() || !titan.PlayerMelee_IsAttackActive() || !FDRL_EvolutionHas(titan,"sword_arc")) return
    entity soul=titan.GetTitanSoul()
    if(!IsValid(soul) || !("fdEvoSwordArmed" in soul.s) || soul.s.fdEvoSwordArmed!=soul.s.fdEvoSwingSerial) return
    delete soul.s.fdEvoSwordArmed
    entity weapon=null
    foreach(entity offhand in titan.GetOffhandWeapons())
        if(offhand.GetWeaponClassName()=="mp_titanweapon_arc_wave") weapon=offhand
    if(!IsValid(weapon)) return
    // Reuse Ronin's native offhand without borrowing an inventory slot. Giving
    // and removing a carrier can end native Sword Core on InventoryChanged.
    weapon.s.fdEvoSwordWave <- true
    WeaponPrimaryAttackParams attack
    vector direction=titan.GetViewVector()
    direction.z=0
    if(Length(direction)<0.01) direction=AnglesToForward(<0,titan.GetAngles().y,0>)
    attack.dir=Normalize(direction)
    attack.pos=titan.GetOrigin()+attack.dir*80.0+<0,0,12>
    TraceResults clear=TraceLine(titan.GetOrigin()+<0,0,12>,attack.pos,[titan],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
    if(clear.fraction<1.0) attack.pos=clear.endPos
    attack.burstIndex=0
    OnWeaponPrimaryAttack_titanweapon_arc_wave(weapon,attack)
    delete weapon.s.fdEvoSwordWave
}

void function FDRL_RoninArcReturn(entity titan)
{
    if(!IsValidPlayer(titan) || !titan.IsTitan()) return
    titan.EndSignal("OnDestroy")
    titan.EndSignal("OnDeath")
    titan.EndSignal("OnChangedPlayerClass")
    entity soul=titan.GetTitanSoul()
    float until=Time()+0.75
    while(Time()<until)
    {
        WaitFrame()
        if(!titan.IsTitan() || titan.GetTitanSoul()!=soul || FDRL_TitanType(titan)!="ronin" ||
            !TitanCoreInUse(titan) || !PlayerHasPassive(titan,ePassives.PAS_SHIFT_CORE) ||
            titan.ContextAction_IsActive() || titan.IsPhaseShifted()) return
        entity active=titan.GetActiveWeapon()
        if(IsValid(active) && active.GetWeaponClassName()=="melee_titan_sword") return
        if(IsValid(active) && active.GetWeaponClassName()=="mp_titanweapon_arc_wave") continue
        if(IsValid(active) && active.IsWeaponOffhand()) return
        titan.SetActiveWeaponByName("melee_titan_sword")
        titan.DeployWeapon()
        return
    }
}

void function FDRL_EvolutionPhase(entity titan)
{
    if(!FDRL_EvolutionHas(titan,"phase_fire")) return
    thread FDRL_EvolutionPhaseTrail(titan)
}

void function FDRL_EvolutionPhaseTrail(entity titan)
{
    titan.EndSignal("OnDestroy")
    titan.EndSignal("OnDeath")
    vector previous=titan.GetOrigin()
    float end=Time()+1.0
    entity source=CreateOncePerTickDamageInflictorHelper(8.0)
    source.s.fdrlDamageContext <- FDRL_DamageContext(titan)
    source.SetOwner(titan)
    source.s.fdEvoPhaseFire <- true
    while(Time()<end && !FDRL_IsCleanup())
    {
        vector current=titan.GetOrigin()
        float distance=Distance(current,previous)
        if(distance>=45.0 && distance<500.0)
        {
            int count=minint(8,int(ceil(distance/45.0)))
            for(int i=0;i<count;i++)
            {
                vector probe=previous+(current-previous)*(float(i+1)/float(count))
                TraceResults ground=TraceLine(probe+<0,0,48>,probe-<0,0,110>,[titan],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
                TraceResults clear=TraceLine(previous+<0,0,20>,probe+<0,0,20>,[titan],TRACE_MASK_NPCWORLDSTATIC,TRACE_COLLISION_GROUP_NONE)
                if(!ground.startSolid && ground.fraction<1.0 && ground.surfaceNormal.z>0.5 && clear.fraction>=0.99)
                {
                    entity fx=CreateThermiteTrail(ground.endPos,<0,0,0>,titan,source,6.0,$"P_wpn_meteor_exp_trail",eDamageSourceId.mp_titanweapon_flame_wall)
                    fdEvo.trails.append({fx=fx,source=source,owner=titan,expires=Time()+6.0})
                }
            }
            previous=current
        }
        else if(distance>=500.0) previous=current
        wait 0.05
    }
}

void function FDRL_EvolutionFlightLaunched(entity projectile,entity owner)
{
    if(!FDRL_EvolutionHas(owner,"flight_clusters")) return
    FDRL_CaptureDamageSource(projectile,owner)
    entity soul=owner.GetTitanSoul()
    projectile.s.fdEvoFlightScale <- IsValid(soul)?FDRL_CoreDamageScale(soul):1.0 // Overdrive ramp at fire time
}

void function FDRL_EvolutionFlightImpact(entity projectile,vector pos,vector normal)
{
    entity owner=projectile.GetOwner()
    if(!("fdEvoFlightScale" in projectile.s) || "fdEvoClusterDone" in projectile.s) return
    if(!IsValid(owner) && "fdrlDamageContext" in projectile.s) owner=FDRL_PlayerForRun(projectile.s.fdrlDamageContext.run)
    if(!IsValid(owner)) return
    projectile.s.fdEvoClusterDone <- true
    entity source=CreateDamageInflictorHelper(2.5)
    source.e.onlyDamageEntitiesOnce=false
    source.SetOwner(owner)
    source.SetOrigin(pos)
    source.s.fdEvoCoreScale <- projectile.s.fdEvoFlightScale
    if("fdrlDamageContext" in projectile.s) source.s.fdrlDamageContext <- projectile.s.fdrlDamageContext
    thread FDRL_EvolutionClusters(source,owner,pos,normal)
}

void function FDRL_EvolutionClusters(entity source,entity owner,vector pos,vector normal)
{
    source.EndSignal("OnDestroy")
    float end=Time()+2.0
    while(Time()<end && !FDRL_IsCleanup() && IsValid(owner))
    {
        vector point=pos+<RandomFloatRange(-80,80),RandomFloatRange(-80,80),8>
        Explosion(point,owner,source,8.25,18.75,150,220,SF_ENVEXPLOSION_NO_DAMAGEOWNER,point,0,DF_EXPLOSION,eDamageSourceId["fd_evo_cluster"],CLUSTER_ROCKET_FX_TABLE)
        wait 0.2
    }
}

void function FDRL_EvolutionManager()
{
    float last=Time()
    while(true)
    {
        float dt=min(0.1,max(0.0,Time()-last))
        last=Time()
        array<entity> bodies=GetPlayerArray()
        bodies.extend(GetNPCArrayByClass("npc_titan"))
        foreach(entity player in GetPlayerArray())
        {
            bool nuclear=IsAlive(player) && player.IsTitan() && FDRL_TitanType(player)=="northstar" && FDRL_EvolutionHas(player,"railgun_nuke")
            if(player.GetPlayerNetBool("fdrlNuclearOwned")!=nuclear) player.SetPlayerNetBool("fdrlNuclearOwned",nuclear)
        }
        foreach(entity titan in bodies)
        {
            if(!IsAlive(titan) || !titan.IsTitan() || !FDRL_EvolutionHas(titan,"thermite_shields")) continue
            entity soul=titan.GetTitanSoul()
            if(IsValid(soul) && "fdEvoThermiteUntil" in soul.s && soul.s.fdEvoThermiteUntil>Time())
            {
                // Tempered Plating doubles Thermite Shields: 20% of max shields per second.
                float rate=SoulHasPassive(soul,ePassives.PAS_SCORCH_SELFDMG)?0.2:0.1
                float gain=soul.GetShieldHealthMax()*rate*dt+("fdEvoShieldFraction" in soul.s?FDRL_Number(soul.s.fdEvoShieldFraction):0.0)
                int amount=int(floor(gain))
                soul.s.fdEvoShieldFraction <- gain-amount
                soul.SetShieldHealth(minint(soul.GetShieldHealthMax(),soul.GetShieldHealth()+amount))
            }
        }
        for(int i=fdEvo.trails.len()-1;i>=0;i--)
        {
            var trail=fdEvo.trails[i]
            if(FDRL_IsCleanup() || !IsValid(trail.fx) || !IsValid(trail.source) || !IsValid(trail.owner) || trail.expires<=Time())
            { if(IsValid(trail.fx)) trail.fx.Destroy(); fdEvo.trails.remove(i); continue }
            // Native thermite owns damage cadence. The shared per-tick helper
            // prevents overlapping segments from damaging the same victim twice.
        }
        wait 0.05
    }
}

void function FDRL_EvolutionCleanup()
{
    foreach(var trail in fdEvo.trails)
    {
        if(IsValid(trail.fx)) trail.fx.Destroy()
        if(IsValid(trail.source)) trail.source.Destroy()
    }
    fdEvo.trails=[]
}

void function FDRL_EvolutionToneReleased(entity owner)
{
    entity weapon=owner.GetOffhandWeapon(OFFHAND_RIGHT)
    if(IsValid(weapon) && "fdEvoTonePress" in weapon.s) delete weapon.s.fdEvoTonePress
}

void function FDRL_EvolutionTonePressed(entity owner)
{
    FDRL_EvolutionToneReleased(owner)
    if(!IsAlive(owner) || !owner.IsTitan() || owner.ContextAction_IsActive() || owner.IsPhaseShifted() || TitanCoreInUse(owner) || FDRL_IsCleanup()) return
    entity weapon=owner.GetOffhandWeapon(OFFHAND_RIGHT)
    if(!IsValid(weapon) || !weapon.HasMod("fd_evo_tone") || "fdEvoToneVolley" in weapon.s || weapon.GetWeaponPrimaryClipCount()<weapon.GetWeaponSettingInt(eWeaponVar.ammo_per_shot)) return
    // A failed press cannot arm a future lock, even if Q remains held.
    if(OnWeaponAttemptOffhandSwitch_titanweapon_tracker_rockets(weapon)) weapon.s.fdEvoTonePress <- Time()
}

var function FDRL_EvolutionToneAttack(entity weapon,WeaponPrimaryAttackParams attack)
{
    entity owner=weapon.GetWeaponOwner()
    if(!IsValid(owner) || !IsAlive(owner) || "fdEvoToneVolley" in weapon.s || attack.burstIndex>0) return 0
    if(owner.IsPlayer())
    {
        if(!("fdEvoTonePress" in weapon.s)) return 0
        float pressed=expect float(weapon.s.fdEvoTonePress)
        delete weapon.s.fdEvoTonePress
        if(Time()-pressed>0.2 || !owner.IsInputCommandHeld(IN_OFFHAND0)) return 0
    }
    array targets
    foreach(var target in weapon.SmartAmmo_GetTargets())
        if(IsValid(target.ent) && IsAlive(expect entity(target.ent)) && IsEnemyTeam(target.ent.GetTeam(),owner.GetTeam()) && SmartAmmo_EntHasEnoughTrackedMarks(weapon,expect entity(target.ent)))
            targets.append({ent=target.ent,position=target.ent.GetWorldSpaceCenter()})
    if(targets.len()==0) return 0
    weapon.s.fdEvoToneVolley <- true
    weapon.SetWeaponChargeFractionForced(1.0)
    int serial="fdEvoToneSerial" in owner.s ? expect int(owner.s.fdEvoToneSerial)+1 : 1
    owner.s.fdEvoToneSerial <- serial
    if(owner.IsPlayer()) ServerToClientStringCommand(owner,"fd_rl_tone_pod begin "+serial+" "+weapon.GetWeaponSettingFloat(eWeaponVar.fire_rate))
    thread FDRL_EvolutionToneVolley(weapon,owner,targets,weapon.GetWeaponSettingInt(eWeaponVar.smart_ammo_max_targeted_burst),serial)
    return weapon.GetWeaponSettingInt(eWeaponVar.ammo_per_shot)
}

void function FDRL_EvolutionToneVolley(entity weapon,entity owner,array targets,int count,int serial)
{
    weapon.EndSignal("OnDestroy")
    owner.EndSignal("OnDestroy")
    owner.EndSignal("OnDeath")
    owner.EndSignal("TitanEjectionStarted")
    owner.EndSignal("DisembarkingTitan")
    OnThreadEnd(void function() : (weapon,owner,serial)
    {
        if(IsValid(weapon) && "fdEvoToneVolley" in weapon.s) delete weapon.s.fdEvoToneVolley
        if(IsValidPlayer(owner)) ServerToClientStringCommand(owner,"fd_rl_tone_pod end "+serial)
    })
    owner.Signal("TrackerRocketsFired")
    wait 0.25 // Match the native pod opening before the first rocket.
    foreach(var target in targets)
    {
        bool marksConsumed=false
        for(int shot=0;shot<count;shot++)
        {
            if(FDRL_IsCleanup() || owner.ContextAction_IsActive() || owner.IsPhaseShifted() || TitanCoreInUse(owner) || weapon.GetWeaponOwner()!=owner) return
            vector angles=VectorToAngles(owner.GetPlayerOrNPCViewVector())
            vector offset=FDRL_TONE_POD_OFFSET+FDRL_TONE_MUZZLE_OFFSET
            vector launch=owner.EyePosition()+AnglesToForward(angles)*offset.x-AnglesToRight(angles)*offset.y+AnglesToUp(angles)*offset.z
            TraceResults clearance=TraceLine(owner.EyePosition(),launch,[owner],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
            if(clearance.fraction<1.0) launch=clearance.endPos
            vector direction=owner.GetPlayerOrNPCViewVector()
            entity missile=weapon.FireWeaponMissile(launch,direction,1800,damageTypes.projectileImpact,damageTypes.explosive,false,false)
            if(IsValid(missile))
            {
                missile.SetOwner(owner)
                SetTeam(missile,owner.GetTeam())
                FDRL_CaptureDamageSource(missile,owner)
                missile.SetHomingSpeeds(200,200)
                missile.InitMissileForRandomDriftFromWeaponSettings(launch,direction)
                // Consume only this target's old marks, once its first missile exists.
                // New primary hits during the volley belong to the next lock.
                if(!marksConsumed)
                {
                    if(IsValid(target.ent)) weapon.SmartAmmo_UntrackEntity(expect entity(target.ent))
                    marksConsumed=true
                }
                if(IsValid(target.ent) && IsAlive(expect entity(target.ent))) missile.SetMissileTarget(expect entity(target.ent),<0,0,0>)
                else missile.SetMissileTargetPosition(target.position)
                if(owner.IsPlayer()) ServerToClientStringCommand(owner,"fd_rl_tone_pod shot "+serial)
            }
            wait 1.0/weapon.GetWeaponSettingFloat(eWeaponVar.fire_rate)
        }
    }
    if(owner.IsPlayer()) PlayerUsedOffhand(owner,weapon)
}
#endif
