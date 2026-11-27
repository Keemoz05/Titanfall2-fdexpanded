untyped
globalize_all_functions

// Easy targets. "hit" is one Titan hit for attacks that pass the Easy target in
// a single hit; harder difficulties count those hits instead of Easy damage.
table function FDRL_TrialNormalSpec(string type,int choice)
{
    switch(type)
    {
        case "ronin": return choice==0?{name="Sword",damage=500,hit=800}:{name="Arc Wave",damage=300,hit=1000}
        case "legion": return choice==0?{name="Predator Cannon",damage=800,hit=0}:{name="Power Shot",damage=500,hit=1000}
        case "ion": return choice==0?{name="Laser Shot",damage=400,hit=1500}:{name="Splitter Rifle",damage=600,hit=0}
        case "northstar": return choice==0?{name="Railgun weak spots",damage=500,hit=0}:{name="Cluster Missile",damage=350,hit=0}
        case "tone": return choice==0?{name="40mm cannon",damage=600,hit=0}:{name="Tracker Rockets",damage=500,hit=0}
        case "scorch": return choice==0?{name="Thermite Launcher",damage=600,hit=800}:{name="Thermal Shield",damage=300,hit=0}
    }
    return {name="",damage=1,hit=0}
}

string function FDRL_TrialBundle(string type) { return "gold_"+type }

bool function FDRL_CardsEnabled(var run)
{
    // Missing mode means an older run: preserve its reward rules.
    return !("rewardCards" in run) || expect bool(run.rewardCards)
}

#if SERVER
// Easy x1, Regular x4, Hard x6, Master x8, Insane x10. The test override wins.
int function FDRL_TrialScale(int level)
{
    array<int> scale=[1,4,6,8,10]
    return scale[minint(maxint(level,0),scale.len()-1)]
}

table function FDRL_TrialSpecFor(string type,int choice,int level)
{
    table spec=clone FDRL_TrialNormalSpec(type,choice)
    int scale=FDRL_TrialScale(level)
    if(scale>1) spec.damage=(expect int(spec.hit)>0?expect int(spec.hit):expect int(spec.damage))*scale
    // Multiplayer: duo 0.8x, three 0.73x, four 0.7x of the solo goal.
    spec.damage=maxint(1,int(float(expect int(spec.damage))*FDRL_TrialPlayerScale()))
    int testing=GetConVarInt("fd_rl_trial_damage_override")
    if(testing>0) spec.damage=testing
    return spec
}

table function FDRL_TrialSpec(string type,int choice) { return FDRL_TrialSpecFor(type,choice,difficultyLevel) }

bool function FDRL_TrialValid(var trial)
{
    try
    {
        if(typeof trial!="table") return false
        if(!trial.len()) return true
        return trial.len()==5 && typeof trial.type=="string" && FDRL_TYPES.contains(expect string(trial.type)) &&
            typeof trial.choice=="int" && trial.choice>=0 && trial.choice<=1 && typeof trial.target=="int" && trial.target>=1 && trial.target<=1000000 &&
            FDRL_SnapshotNumber(trial.progress,0.0,float(trial.target)) && typeof trial.complete=="bool" && trial.complete==(trial.progress>=trial.target)
    }
    catch(ex) { return false }
}

int function FDRL_AugmentPrice(var run)
{
    return FDRL_ShopPrice(GetConVarInt(FDRL_CardsEnabled(run)?"fd_rl_augment_price":"fd_rl_cardless_augment_price"))
}

void function FDRL_TrialAttach(entity titan,var run)
{
    if(FDRL_CardsEnabled(run) || FDRL_IsCleanup() || !IsAlive(titan) || !titan.IsTitan() || !IsValidPlayer(FDRL_TitanOwner(titan))) return
    entity soul=titan.GetTitanSoul()
    if(!IsValid(soul)) return
    string type=FDRL_TitanType(titan)
    if(!("trial" in run)) run.trial <- {}
    // Monarch earns its Evolution from Core 6 instead of a trial.
    // Calling Monarch replaces another Titan's trial, as any new type does.
    if(type=="vanguard")
    {
        run.trial={}
        if("fdrlTrial" in soul.s) delete soul.s.fdrlTrial
        if("fdrlTrialRun" in soul.s) delete soul.s.fdrlTrialRun
        return
    }
    if(FDRL_TrialNormalSpec(type,0).name=="") return
    bool fresh=!run.trial.len() || run.trial.type!=type
    if(fresh)
    {
        int choice=FDRL_NextRandom(run,2)
        run.trial={type=type,choice=choice,target=FDRL_TrialSpec(type,choice).damage,progress=0.0,complete=false}
        // A Titan first called during this attempt keeps its roll on retry.
        if("retry" in run && run.retry.frozen && (!("trial" in run.retry) || !run.retry.trial.len()))
        {
            run.retry.trial <- clone expect table(run.trial)
            run.retry.trialSeed <- run.seed
        }
    }
    // Apply the current target to unfinished trials while keeping earned damage.
    if(!run.trial.complete)
    {
        int target=expect int(FDRL_TrialSpec(type,expect int(run.trial.choice)).damage)
        if(run.trial.target!=target)
        {
            run.trial.target=target
            run.trial.progress=min(float(target),FDRL_Number(run.trial.progress))
            run.trial.complete=run.trial.progress>=target
        }
    }
    bool attached="fdrlTrial" in soul.s && soul.s.fdrlTrial==run.trial
    soul.s.fdrlTrial <- run.trial
    soul.s.fdrlTrialRun <- run
    if(!attached && fresh)
    {
        int choice=expect int(run.trial.choice)
        string goal=type=="northstar" && choice==0?"Deal "+run.trial.target+" damage with Railgun weak-point hits.":
            "Deal "+run.trial.target+" damage with "+FDRL_TrialNormalSpec(type,choice).name+"."
        FDRL_TrialNotify(FDRL_TitanOwner(titan),"Evolution Trial: "+goal+" Track progress in Tab.")
    }
}

void function FDRL_TrialSoulDied(entity soul,var info)
{
    if(!("fdrlTrialRun" in soul.s) || FDRL_IsCleanup() || GetGameState()!=eGameState.Playing || info==null || DamageInfo_GetDamageSourceIdentifier(info)==eDamageSourceId.round_end) return
    var run=soul.s.fdrlTrialRun
    if("trial" in run && run.trial==soul.s.fdrlTrial)
        run.trial={}
}

bool function FDRL_TrialHas(entity titan,string effect)
{
    if(!IsAlive(titan)) return false
    entity soul=titan.GetTitanSoul()
    return expect bool(IsValid(soul) && "fdrlTrial" in soul.s && "fdrlTrialRun" in soul.s && soul.s.fdrlTrialRun.trial==soul.s.fdrlTrial && soul.s.fdrlTrial.complete &&
        soul.s.fdrlTrial.type==FDRL_TitanType(titan) && FDRL_GoldEffects(FDRL_TrialBundle(expect string(soul.s.fdrlTrial.type))).contains(effect))
}

bool function FDRL_TrialSource(string type,int choice,entity attacker,entity victim,var info)
{
    int source=DamageInfo_GetDamageSourceIdentifier(info)
    array<string> names
    switch(type)
    {
        case "ronin": names=choice==0?["melee_titan_sword"]:["mp_titanweapon_arc_wave"]; break
        case "legion":
            // Native Power Shot uses the cannon's damage source and weapon mods.
            entity weapon=DamageInfo_GetWeapon(info)
            bool power=(DamageInfo_GetCustomDamageType(info) & DF_EXPLOSION)!=0 || (IsValid(weapon) && (weapon.HasMod("CloseRangePowerShot") || weapon.HasMod("LongRangePowerShot")))
            return source==eDamageSourceId.mp_titanweapon_predator_cannon && (choice==1?power:!power)
        case "ion": names=choice==0?["mp_titanweapon_laser_lite"]:["mp_titanweapon_particle_accelerator"]; break
        case "northstar":
            if(choice==0) return source==eDamageSourceId.mp_titanweapon_sniper && CritWeaponInDamageInfo(info) &&
                IsCriticalHit(attacker,victim,DamageInfo_GetHitBox(info),DamageInfo_GetDamage(info),DamageInfo_GetDamageType(info))
            names=["mp_titanweapon_dumbfire_rockets","mp_titanweapon_dumbfire_rockets_splash","mp_titanweapon_dumbfire_rockets_secondary"]; break
        case "tone": names=choice==0?["mp_titanweapon_sticky_40mm"]:["mp_titanweapon_tracker_rockets"]; break
        // Thermite Launcher only: its impact and the thermite it leaves.
        case "scorch": names=choice==0?["mp_titanweapon_meteor","mp_titanweapon_meteor_thermite"]:["mp_titanweapon_heat_shield"]; break
    }
    foreach(string name in names) if(name in eDamageSourceId && source==eDamageSourceId[name]) return true
    return false
}

void function FDRL_TrialDamage(entity victim,var info,float actual)
{
    entity attacker=DamageInfo_GetAttacker(info)
    if(actual<=0.0 || !IsValidPlayer(attacker) || !IsAlive(attacker) || !attacker.IsTitan() || !IsEnemyTeam(attacker.GetTeam(),victim.GetTeam())) return
    var run=FDRL_Run(attacker)
    if(run==null || FDRL_CardsEnabled(run)) return
    FDRL_TrialAttach(attacker,run)
    if(!("trial" in run)) return
    var trial=run.trial
    if(!trial.len() || trial.type!=FDRL_TitanType(attacker) || trial.complete || !FDRL_TrialSource(expect string(trial.type),expect int(trial.choice),attacker,victim,info)) return
    trial.progress=min(float(trial.target),FDRL_Number(trial.progress)+actual)
    if(trial.progress<trial.target) return
    trial.complete=true
    FDRL_Apply(attacker)
    string bundle=FDRL_TrialBundle(expect string(trial.type))
    FDRL_TrialNotify(attacker,"Evolution Unlocked: "+FDRL_Name(bundle))
    if(trial.type=="legion") ServerToClientStringCommand(attacker,"fd_rl_legion_hint")
    FDRL_PushUI(attacker,"update")
}

void function FDRL_TrialNotify(entity owner,string text)
{
    ServerToClientStringCommand(owner,"fd_rl_trial_hint "+FDRL_HexEncode(text))
}

table function FDRL_TrialPacket(var run)
{
    if(FDRL_CardsEnabled(run)) return {}
    if(run.equipped=="vanguard" && (!("trial" in run) || !run.trial.len()))
    {
        int cores=FDRL_MonarchCores(run.monarch)
        if(cores>=6) return {}
        return {name="Monarch Upgrade Cores",text="Core "+cores+" of 6 used. Core 6 grants all nine upgrades."}
    }
    if("trial" in run && run.trial.len())
    {
        var trial=run.trial
        string goal=expect string(FDRL_TrialNormalSpec(expect string(trial.type),expect int(trial.choice)).name)
        if(goal!="")
        {
            if(trial.complete) return {}
            return {name=goal,text=int(trial.progress)+" / "+trial.target+" enemy damage."}
        }
    }
    // No trial in progress: Tab shows no placeholder row.
    return {}
}

array function FDRL_EffectiveEvolutions(entity player,var run)
{
    array result=clone expect array(run.shared.evolutions)
    entity titan=player.IsTitan()?player:player.GetPetTitan()
    if(IsValid(titan) && titan.IsTitan())
        foreach(string effect in FDRL_EVOLUTIONS) if(FDRL_TrialHas(titan,effect) && !result.contains(effect)) result.append(effect)
    return result
}
#endif
