untyped

globalize_all_functions

// Runtime combat decisions are rebuilt after retry/Resume, never serialized.
float fdrlArmyVoiceReady = 0.0
float fdrlArmyUrgentVoiceReady = 0.0

global struct FDRLArmyVoice
{
    entity hostile=null
    bool doomed=false
    bool critical=false
    float riderDownUntil=0.0
    string engage=""
    string lastEngage=""
    float repeatAt=0.0
}

bool function FDRL_ArmyEnemy(entity enemy)
{
    return IsValid(enemy) && IsAlive(enemy) && enemy.IsNPC() && enemy.GetTeam()==TEAM_IMC && !enemy.IsPhaseShifted() && !IsCloaked(enemy)
}

bool function FDRL_ArmySmallEnemy(entity enemy)
{
    return FDRL_ArmyEnemy(enemy) && !enemy.IsTitan() && enemy.GetArmorType()!=ARMOR_TYPE_HEAVY
}

void function FDRL_ArmyAim(entity npc)
{
    // Native weapons still use spread, travel time, cover and reloads.
    npc.kv.WeaponProficiency=npc.IsTitan()?(FDRL_ArmySmallEnemy(npc.GetEnemy())?eWeaponProficiency.PERFECT:eWeaponProficiency.GOOD):eWeaponProficiency.VERYGOOD
    npc.kv.AccuracyMultiplier=1.25
    if(FDRL_ArmySmallEnemy(npc.GetEnemy())) npc.EnableNPCFlag(NPC_AIM_DIRECT_AT_ENEMY)
    else npc.DisableNPCFlag(NPC_AIM_DIRECT_AT_ENEMY)
}

void function FDRL_InfantryEnemyChanged(entity npc)
{
    if(!IsValid(npc) || !IsAlive(npc)) return
    FDRL_InfantryWeaponForEnemy(npc)
    FDRL_ArmyAim(npc)
    entity enemy=npc.GetEnemy()
    if(!FDRL_ArmyEnemy(enemy) || !npc.CanSee(enemy)) return
    PlayGruntChatterMPLine(npc,enemy.IsTitan()?"bc_enemytitanspotcall":"bc_reactEnemySpotted")
}

void function FDRL_InfantryWeaponForEnemy(entity npc)
{
    entity enemy=npc.GetEnemy()
    entity active=npc.GetActiveWeapon()
    bool useArcher=false
    if(FDRL_ArmyEnemy(enemy) && (enemy.IsTitan() || enemy.GetClassName()=="npc_super_spectre"))
    {
        // Keep the launcher through brief cover or movement while still
        // fighting the heavy target. Let native firing checks decide when to shoot.
        useArcher=IsValid(active) && active.GetWeaponType()==WT_ANTITITAN
        if(!useArcher)
        {
            TraceResults shot=TraceLine(npc.EyePosition(),enemy.GetWorldSpaceCenter(),[npc,enemy],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
            useArcher=!shot.startSolid && shot.fraction>=0.999
        }
    }
    // The native helper checks holster_type, which Archer does not define.
    // Use the native inventory type, preserving its real NPC attack script.
    foreach(entity weapon in npc.GetMainWeapons())
    {
        if((weapon.GetWeaponType()==WT_ANTITITAN)!=useArcher) continue
        if(active!=weapon) npc.SetActiveWeaponByName(weapon.GetWeaponClassName())
        return
    }
}

bool function FDRL_ArmyTeamTitan(entity titan)
{
    return IsValid(titan) && titan.GetTargetName()=="fd_friendly_npc_titan"
}

bool function FDRL_ArmyTitanSpeak(entity titan,string event,bool urgent=false,entity listener=null)
{
    if(!FDRL_ArmyTeamTitan(titan) || !IsAlive(titan) || FDRL_IsCleanup() || GetGameState()!=eGameState.Playing ||
        titan.e.isHotDropping || Time()<fdrlArmyUrgentVoiceReady || (!urgent && Time()<fdrlArmyVoiceReady)) return false
    string voice=FDRL_TitanAI_Voice(titan)
    if(voice=="") return false
    string alias="diag_gs_titan"+voice+"_"+event
    if(!DoesAliasExist(alias)) return false
    fdrlArmyVoiceReady=Time()+7.0
    fdrlArmyUrgentVoiceReady=Time()+2.0
    if(IsValidPlayer(listener)) EmitSoundOnEntityOnlyToPlayer(titan,listener,alias)
    else EmitSoundOnEntity(titan,alias)
    return true
}

void function FDRL_ArmyTitanRodeoStarted(entity pilot,entity titan)
{
    if(!FDRL_ArmyTeamTitan(titan) || pilot.GetTeam()!=titan.GetTeam()) return
    thread FDRL_ArmyTitanWelcome(pilot,titan)
}

void function FDRL_ArmyTitanWelcome(entity pilot,entity titan)
{
    pilot.EndSignal("OnDestroy")
    pilot.EndSignal("OnDeath")
    pilot.EndSignal("RodeoOver")
    titan.EndSignal("OnDestroy")
    titan.EndSignal("OnDeath")
    float deadline=Time()+5.0
    while(Time()<deadline && GetFriendlyTitanBeingRodeoed(pilot)==titan)
    {
        if(FDRL_ArmyTitanSpeak(titan,"allyRodeoAttach",true,pilot)) return
        wait 0.1
    }
}

void function FDRL_ArmyTitanStatus(entity titan,FDRLArmyVoice voice)
{
    entity hostile=GetEnemyRodeoPilot(titan)
    bool doomed=GetDoomedState(titan)
    bool critical=!doomed && GetHealthFrac(titan)<=0.25
    if(!IsValid(hostile) && IsValid(voice.hostile) && !IsAlive(voice.hostile))
        voice.riderDownUntil=Time()+3.0
    if(!IsValid(hostile)) voice.hostile=null
    if(!critical) voice.critical=false
    if(!doomed) voice.doomed=false
    if(IsValid(hostile) && hostile!=voice.hostile && FDRL_ArmyTitanSpeak(titan,"rodeoWarning",true))
        voice.hostile=hostile
    else if(doomed && !voice.doomed && FDRL_ArmyTitanSpeak(titan,"doomState",true))
        voice.doomed=true
    else if(critical && !voice.critical && FDRL_ArmyTitanSpeak(titan,"briefCriticalDamage",true))
        voice.critical=true
    else if(Time()<voice.riderDownUntil && FDRL_ArmyTitanSpeak(titan,"killEnemyRodeo",true))
        voice.riderDownUntil=0.0
}

void function FDRL_ArmyTitanEngagement(entity titan,FDRLArmyVoice voice)
{
    entity enemy=titan.GetEnemy()
    string event=""
    if(FDRL_ArmyEnemy(enemy) && titan.CanSee(enemy))
    {
        array<entity> attackers=GetTitansHitMeInTime(titan.GetTitanSoul(),5.0)
        int engaged=enemy.IsTitan()?1:0
        foreach(entity attacker in attackers)
            if(attacker!=enemy && FDRL_ArmyEnemy(attacker)) engaged++
        if(engaged>1) event="autoEngageTitans"
        else if(engaged==1) event="autoEngageTitan"
        else if(FDRL_TitanAI_Infantry(enemy)) event="autoEngageGrunt"
    }
    if(event=="") { voice.engage=""; return }
    if(event!=voice.engage && (event!=voice.lastEngage || Time()>=voice.repeatAt) && FDRL_ArmyTitanSpeak(titan,event))
    {
        voice.engage=event
        voice.lastEngage=event
        voice.repeatAt=Time()+28.0
    }
}

entity function FDRL_ArmyTitanMeleeTarget(entity titan,array<entity> enemies)
{
    if(titan.ContextAction_IsActive() || titan.GetParent()!=null || titan.IsPhaseShifted() ||
        !titan.IsOnGround() || TitanCoreInUse(titan)) return null
    entity best=null
    float range=200.0
    if(FDRL_TitanType(titan)=="ronin")
    {
        entity sword=titan.GetOffhandWeapon(OFFHAND_MELEE)
        if(IsValid(sword)) range=sword.GetWeaponSettingFloat(eWeaponVar.melee_range)
    }
    float nearest=range*range
    vector origin=titan.GetOrigin()
    vector forward=AnglesToForward(<0,titan.GetAngles().y,0>)
    foreach(entity enemy in enemies)
    {
        if(!FDRL_TitanAI_Infantry(enemy) && !(FDRL_TitanType(titan)=="ronin" && FDRL_ArmyEnemy(enemy) && enemy.IsTitan())) continue
        vector delta=enemy.GetOrigin()-origin
        vector horizontal=<delta.x,delta.y,0>
        float distance=LengthSqr(horizontal)
        if(distance>=nearest || distance<1.0 || fabs(delta.z)>96.0 || DotProduct(forward,Normalize(horizontal))<0.5) continue
        TraceResults swing=TraceLine(origin+<0,0,64>,enemy.GetWorldSpaceCenter(),[titan,enemy],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
        if(swing.startSolid || swing.fraction<0.999) continue
        nearest=distance
        best=enemy
    }
    return best
}

bool function FDRL_ArmyTitanCorePriority(entity titan)
{
    entity core=titan.GetOffhandWeapon(OFFHAND_EQUIPMENT)
    return IsValid(core) && CheckCoreAvailable(core) && FDRL_TitanAI_CoreTarget(titan)
}

void function FDRL_ArmyTitanCombat(entity titan)
{
    titan.EndSignal("OnDeath")
    titan.EndSignal("OnDestroy")
    svGlobal.levelEnt.EndSignal("CleanUpEntitiesForRoundEnd")
    WaitTillHotDropComplete(titan)
    bool teamTitan=FDRL_ArmyTeamTitan(titan)
    string normalSelector=""
    if(teamTitan)
    {
        var configured=titan.Dev_GetAISettingByKeyField("BehaviorSelector")
        if(typeof configured=="string") normalSelector=expect string(configured)
        if(FDRL_TitanType(titan)=="vanguard") normalSelector="behavior_fd_titan_buddy"
    }
    FDRLArmyVoice voice
    entity previousTarget=null
    entity meleeTarget=null
    float meleeUntil=0.0
    float meleeReady=0.0
    while(IsAlive(titan))
    {
        if(!teamTitan && FDRL_TitanType(titan)=="ronin")
        {
            entity owner=GetPetTitanOwner(titan)
            if(IsValidPlayer(owner)) normalSelector=owner.GetPetTitanMode()==eNPCTitanMode.STAY?"behavior_fd_auto_guard":"behavior_fd_auto_follow"
        }
        FDRL_ArmyAim(titan)
        if(teamTitan)
        {
            FDRL_ArmyTitanStatus(titan,voice)
            if("fdrlArmyCombatVoice" in titan.s)
            {
                var cue=titan.s.fdrlArmyCombatVoice
                if(Time()>=cue.until || FDRL_ArmyTitanSpeak(titan,expect string(cue.event))) delete titan.s.fdrlArmyCombatVoice
            }
            FDRL_ArmyTitanEngagement(titan,voice)
        }
        entity current=titan.GetEnemy()
        if(meleeUntil>0.0)
        {
            if(TitanCoreInUse(titan) || (Time()<meleeUntil && FDRL_ArmyEnemy(meleeTarget)))
            {
                wait 0.25
                continue
            }
            titan.SetBehaviorSelector(normalSelector)
            // A sword swing can leave the offhand selected. Return to Leadwall
            // after its native attack window, without interrupting Sword Core.
            if(FDRL_TitanType(titan)=="ronin" && !TitanCoreInUse(titan))
            {
                entity primary=titan.GetMainWeapons().len()?titan.GetMainWeapons()[0]:null
                if(IsValid(primary)) { primary.AllowUse(true); titan.SetActiveWeaponByName(primary.GetWeaponClassName()) }
            }
            if(FDRL_ArmyEnemy(previousTarget) && (!FDRL_ArmyEnemy(current) || current==meleeTarget))
                titan.SetEnemy(previousTarget)
            meleeUntil=0.0
            current=titan.GetEnemy()
        }
        array<entity> enemies=GetNPCArrayOfTeam(TEAM_IMC)
        if(normalSelector!="" && Time()>=meleeReady)
        {
            meleeTarget=FDRL_ArmyTitanMeleeTarget(titan,enemies)
            if(IsValid(meleeTarget) && !FDRL_ArmyTitanCorePriority(titan))
            {
                previousTarget=current
                meleeUntil=Time()+1.25
                meleeReady=Time()+2.0
                // Native melee and hazard schedules get this attack window.
                // Restore the chassis selector as soon as the window ends.
                if(current!=meleeTarget) titan.SetEnemy(meleeTarget)
                titan.SetBehaviorSelector("behavior_fd_titan_close_melee")
                wait 0.25
                continue
            }
        }
        // Keep nearby heavy engagements. Otherwise clear small threats in a
        // useful shooting range instead of taking distant low-angle potshots.
        if(!FDRL_ArmyEnemy(current) || FDRL_ArmySmallEnemy(current) || DistanceSqr(titan.GetOrigin(),current.GetOrigin())>900.0*900.0)
        {
            entity best=null
            float bestScore=-1.0
            foreach(entity enemy in enemies)
            {
                if(!FDRL_ArmySmallEnemy(enemy)) continue
                float distance=Distance(titan.GetOrigin(),enemy.GetOrigin())
                if(distance>1200.0) continue
                float score=1200.0-distance+(enemy==current?300.0:0.0)
                if(enemy.GetClassName()=="npc_frag_drone") score+=600.0
                if(score<=bestScore || !titan.CanSee(enemy)) continue
                TraceResults shot=TraceLine(titan.EyePosition(),enemy.GetWorldSpaceCenter(),[titan,enemy],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
                if(shot.startSolid || shot.fraction<0.999) continue
                best=enemy
                bestScore=score
            }
            if(IsValid(best) && best!=current) titan.SetEnemy(best)
        }
        wait 0.75
    }
}

void function FDRL_ArmyTitanCombatVoice(entity victim,var info)
{
    entity attacker=DamageInfo_GetAttacker(info)
    if(!IsValid(attacker) || attacker.GetTeam()!=TEAM_MILITIA || victim.GetTeam()!=TEAM_IMC || DamageInfo_GetDamage(info)<=0.0) return
    if(FDRL_ArmyTeamTitan(attacker) && !IsAlive(victim))
        attacker.s.fdrlArmyCombatVoice <- {event="elimTarget",until=Time()+3.0}
    if(!attacker.IsPlayer() && !attacker.IsTitan()) return
    foreach(entity titan in GetNPCArrayByClass("npc_titan"))
    {
        if(titan==attacker || !FDRL_ArmyTeamTitan(titan) || !IsAlive(titan) || titan.GetEnemy()!=victim || "fdrlArmyCombatVoice" in titan.s) continue
        if("fdrlArmyAssistReady" in titan.s && Time()<titan.s.fdrlArmyAssistReady) continue
        titan.s.fdrlArmyAssistReady <- Time()+20.0
        titan.s.fdrlArmyCombatVoice <- {event=attacker.IsTitan()?"assistedByFriendlyTitan":"assistedByFriendlyPilot",until=Time()+3.0}
    }
}

// Scores favour reachable infantry threats near the Harvester. Only visible
// enemies are assigned: no wall tracking, locked targets or scripted damage.
float function FDRL_InfantryTargetScore(entity npc,entity enemy,vector home)
{
    if(!FDRL_ArmyEnemy(enemy) || DistanceSqr(enemy.GetOrigin(),home)>1800.0*1800.0 || DistanceSqr(npc.GetOrigin(),enemy.GetOrigin())>2000.0*2000.0) return -1.0
    bool heavy=enemy.IsTitan() || enemy.GetClassName()=="npc_super_spectre"
    float score=heavy?5600.0:5000.0
    if(enemy.GetClassName()=="npc_frag_drone" && DistanceSqr(enemy.GetOrigin(),home)<700.0*700.0) score+=4000.0
    score+=1800.0-Distance(enemy.GetOrigin(),home)
    if(npc.GetEnemy()==enemy) score+=600.0
    return score
}

void function FDRL_InfantryCombat(table squad)
{
    if(Time()<squad.combatAt) return
    squad.combatAt=Time()+1.0
    array<entity> enemies=GetNPCArrayOfTeam(TEAM_IMC)
    foreach(int slot,entity npc in squad.bodies)
    {
        if(!IsValid(npc) || !IsAlive(npc) || (slot==FDRL_INFANTRY_TECHNICIAN && (squad.servicing || squad.patient!=null))) continue
        FDRL_ArmyAim(npc)
        entity best=null
        float score=-1.0
        foreach(entity enemy in enemies)
        {
            float candidate=FDRL_InfantryTargetScore(npc,enemy,FDRL_InfantryHome())
            if(candidate<=score || !npc.CanSee(enemy)) continue
            best=enemy
            score=candidate
        }
        if(IsValid(best) && npc.GetEnemy()!=best) npc.SetEnemy(best)
        // Stop stale sound/prop targets from owning a soldier's entire schedule.
        else if(!IsValid(best) && IsValid(npc.GetEnemy()) && !FDRL_ArmyEnemy(npc.GetEnemy())) npc.ClearEnemy()
        FDRL_InfantryWeaponForEnemy(npc)
    }
}

