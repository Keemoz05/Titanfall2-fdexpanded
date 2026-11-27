untyped
globalize_all_functions

bool function FDRL_TitanAI_Eligible(entity titan)
{
    if(GAMETYPE!="fd" || !IsValid(titan) || !titan.IsNPC() || !titan.IsTitan() || titan.GetTeam()!=TEAM_MILITIA) return false
    if(titan.GetTargetName()=="fd_friendly_npc_titan") return true
    entity owner=GetPetTitanOwner(titan)
    return IsValidPlayer(owner) && owner.GetTeam()==TEAM_MILITIA && owner.GetPetTitan()==titan
}

bool function FDRL_TitanAI_Enemy(entity enemy)
{
    return FDRL_ArmyEnemy(enemy) && enemy.GetClassName()!="npc_frag_drone"
}

void function FDRL_TitanAI_EnemyChanged(entity titan)
{
    if(!IsValid(titan) || !IsAlive(titan)) return
    entity enemy=titan.GetEnemy()
    if(IsValid(enemy) && enemy.GetClassName()=="npc_frag_drone")
    {
        // Clear both the script override and the native sensed-enemy memory.
        // ClearEnemy alone leaves the current sensed target in place.
        titan.ClearEnemy()
        titan.ClearEnemyMemory()
        return
    }
    if(!FDRL_ArmyTeamTitan(titan)) AutoTitanChangedEnemy(titan)
}

float function FDRL_TitanAI_CoreGain(entity titan)
{
    return FDRL_TitanAI_Eligible(titan)?("fdrlCommandKit" in titan.s && titan.s.fdrlCommandKit=="core"?7.5:5.0):1.0
}

void function FDRL_TitanAI_Init()
{
    AddCallback_OnPilotBecomesTitan(FDRL_TitanAI_Embark)
    AddOnRodeoStartedCallback(FDRL_ArmyTitanRodeoStarted)
    // Titan damage uses the existing native earning path. Small enemies need
    // this extra path because native Titan-damage credit excludes them.
    foreach(string name in ["npc_soldier","npc_spectre","npc_stalker","npc_pilot_elite","npc_super_spectre"])
        AddPostDamageCallback(name,FDRL_TitanAI_SmallEnemyDamage)
    foreach(string name in ["npc_titan","npc_soldier","npc_spectre","npc_stalker","npc_pilot_elite","npc_super_spectre"])
        AddPostDamageCallback(name,FDRL_ArmyTitanCombatVoice)
}

void function FDRL_TitanAI_AllowUse(entity weapon,bool allowed)
{
    weapon.s.fdrlAIDisabled <- !allowed
    weapon.AllowUse(allowed)
}

void function FDRL_TitanAI_Embark(entity player,entity oldTitan)
{
    if(GAMETYPE!="fd") return
    // Native embark transfers the same offhand entities from the Auto-Titan.
    // Release only restrictions owned by our AI; native action locks stay intact.
    foreach(int slot in [OFFHAND_ORDNANCE,OFFHAND_SPECIAL,OFFHAND_ANTIRODEO,OFFHAND_TITAN_CENTER,OFFHAND_EQUIPMENT])
    {
        entity weapon=player.GetOffhandWeapon(slot)
        if(!IsValid(weapon) || !("fdrlAIDisabled" in weapon.s)) continue
        if(weapon.s.fdrlAIDisabled) weapon.AllowUse(true)
        delete weapon.s.fdrlAIDisabled
    }
}

void function FDRL_TitanAI_SmallEnemyDamage(entity victim,var info)
{
    entity titan=DamageInfo_GetAttacker(info)
    if(!FDRL_TitanAI_Eligible(titan) || FDRL_IsCleanup() || victim.GetTeam()!=TEAM_IMC ||
        DamageInfo_GetDamage(info)<=0.0 || !GameModeRulesShouldGiveTimerCredit(titan,victim,info) ||
        (DamageInfo_GetCustomDamageType(info) & (DF_DOOMED_HEALTH_LOSS | DF_SKIPS_DOOMED_STATE))) return
    // Bound overkill credit, and retain native Core-in-use, caps and multipliers.
    AddCreditToTitanCoreBuilderForTitanDamageInflicted(titan,min(float(victim.GetMaxHealth()),DamageInfo_GetDamage(info)))
}

bool function FDRL_TitanAI_ClearTarget(entity titan,entity enemy)
{
    if(!FDRL_TitanAI_Enemy(enemy) || !titan.CanSee(enemy)) return false
    TraceResults ray=TraceLine(titan.EyePosition(),enemy.GetWorldSpaceCenter(),[titan,enemy],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
    return !ray.startSolid && ray.fraction>=0.999
}

float function FDRL_TitanAI_CoreRange(entity titan)
{
    entity core=titan.GetOffhandWeapon(OFFHAND_EQUIPMENT)
    return IsValid(core)?core.GetWeaponSettingFloat(eWeaponVar.npc_max_range):0.0
}

bool function FDRL_TitanAI_CoreTarget(entity titan)
{
    string type=FDRL_TitanType(titan)
    if(type=="vanguard") return true // Owner selected immediate Upgrade Core use.
    entity enemy=titan.GetEnemy()
    if(!FDRL_TitanAI_ClearTarget(titan,enemy) || Distance(titan.GetOrigin(),enemy.GetOrigin())>FDRL_TitanAI_CoreRange(titan)) return false
    if(enemy.IsTitan() || enemy.GetClassName()=="npc_super_spectre") return true
    if(!FDRL_TitanAI_Infantry(enemy)) return false
    int count=0
    foreach(entity nearby in GetNPCArrayOfTeam(TEAM_IMC))
    {
        if(!FDRL_TitanAI_Infantry(nearby) || DistanceSqr(nearby.GetOrigin(),enemy.GetOrigin())>600.0*600.0 ||
            Distance(titan.GetOrigin(),nearby.GetOrigin())>FDRL_TitanAI_CoreRange(titan) || !FDRL_TitanAI_ClearTarget(titan,nearby)) continue
        if(++count>=3) return true
    }
    return false
}

bool function FDRL_TitanAI_Infantry(entity npc)
{
    return FDRL_ArmySmallEnemy(npc) && ["npc_soldier","npc_spectre","npc_stalker","npc_pilot_elite"].contains(npc.GetClassName())
}

string function FDRL_TitanAI_Voice(entity titan)
{
    entity soul=titan.GetTitanSoul()
    string configured=IsValid(soul)?soul.soul.titanLoadout.voice:""
    // Ownerless NPC loadouts inherit BT's default voice, which has no multiplayer
    // rodeo/status aliases. Give the team Titans their own chassis voice.
    if(!FDRL_ArmyTeamTitan(titan))
        foreach(string pack in TITAN_OS_VOICE_PACK)
            if(("titanos_"+pack).tolower()==configured.tolower()) return pack
    string type=GetTitanCharacterName(titan)
    foreach(string pack in TITAN_OS_VOICE_PACK)
        if(pack.tolower()==type.tolower()) return pack
    return ""
}

void function FDRL_TitanAI_CoreVoice(entity titan,entity weapon,string field)
{
    if(!FDRL_TitanAI_Eligible(titan) || !IsValid(weapon)) return
    var suffix=weapon.GetWeaponInfoFileKeyField(field)
    if(typeof suffix!="string" || suffix=="") return
    if(FDRL_ArmyTeamTitan(titan))
    {
        FDRL_ArmyTitanSpeak(titan,expect string(suffix))
        return
    }
    if(!DoesConversationExist(expect string(suffix))) return
    string voice=FDRL_TitanAI_Voice(titan)
    if(voice!="") EmitSoundOnEntity(titan,"diag_gs_titan"+voice+"_"+suffix)
}

void function FDRL_TitanAI_CoreStarted(entity titan,entity weapon)
{
    if(FDRL_TitanAI_Eligible(titan)) FDRL_TitanAI_CoreVoice(titan,weapon,"dialog_core_activated")
}

void function FDRL_TitanAI_Attach(entity titan)
{
    if(!FDRL_TitanAI_Eligible(titan) || "fdrlTitanAI" in titan.s) return
    titan.s.fdrlTitanAI <- true
    titan.SetEnemyChangeCallback(FDRL_TitanAI_EnemyChanged)
    titan.SetEfficientMode(false)
    thread FDRL_ArmyTitanCombat(titan)
    thread FDRL_TitanAI_Think(titan)
}

void function FDRL_TitanAI_Think(entity titan)
{
    titan.EndSignal("OnDeath")
    titan.EndSignal("OnDestroy")
    svGlobal.levelEnt.EndSignal("CleanUpEntitiesForRoundEnd")
    WaitTillHotDropComplete(titan)
    // Native spawn/landing setup may install its callback after DispatchSpawn.
    // Wrap it once the body is ready, keeping personal Auto-Titan dialogue.
    titan.SetEnemyChangeCallback(FDRL_TitanAI_EnemyChanged)
    string lastSelector=""
    // Disembark creates a new Auto-Titan with the pilot's Core already charged.
    // Start from that state so only a fresh charge plays the Core-online line.
    entity startCore=titan.GetOffhandWeapon(OFFHAND_EQUIPMENT)
    bool wasReady=IsValid(startCore) && CheckCoreAvailable(startCore)
    bool wasUsing=false
    while(FDRL_TitanAI_Eligible(titan) && IsAlive(titan))
    {
        entity enemy=titan.GetEnemy()
        if(IsValid(enemy) && enemy.GetClassName()=="npc_frag_drone") { titan.ClearEnemy(); titan.ClearEnemyMemory() }
        bool usingCore=TitanCoreInUse(titan)
        if(wasUsing && !usingCore)
        {
            lastSelector=""
            if(FDRL_TitanType(titan)=="ronin" && titan.GetMainWeapons().len())
            {
                entity primary=titan.GetMainWeapons()[0]
                primary.AllowUse(true)
                titan.SetActiveWeaponByName(primary.GetWeaponClassName())
            }
        }
        wasUsing=usingCore
        if(!titan.ContextAction_IsActive() && titan.GetParent()==null && !titan.IsPhaseShifted() && !TitanCoreInUse(titan))
        {
            entity owner=GetPetTitanOwner(titan)
            string selector=""
            if(IsValidPlayer(owner))
            {
                selector=owner.GetPetTitanMode()==eNPCTitanMode.STAY?"behavior_fd_auto_guard":"behavior_fd_auto_follow"
                entity flightCore=titan.GetOffhandWeapon(OFFHAND_EQUIPMENT)
                if(IsValid(flightCore) && ["mp_titancore_flight_core","mp_titancore_barrage_core"].contains(flightCore.GetWeaponClassName())) selector+="_flight"
            }
            else if(FDRL_TitanType(titan)=="vanguard") selector="behavior_fd_titan_buddy"
            if(selector!="" && selector!=lastSelector) { titan.SetBehaviorSelector(selector); lastSelector=selector }
            entity core=titan.GetOffhandWeapon(OFFHAND_EQUIPMENT)
            bool target=IsValid(core) && FDRL_TitanAI_CoreTarget(titan)
            bool ready=IsValid(core) && CheckCoreAvailable(core)
            bool instantCore=["vanguard","legion"].contains(FDRL_TitanType(titan))
            bool priority=target && ready && (instantCore || Time()>core.GetNextAttackAllowedTime())
            // A charged offensive Core gets the next native attack opportunity.
            // Do not let a held normal offhand own that opportunity indefinitely.
            foreach(int slot in [OFFHAND_ORDNANCE,OFFHAND_SPECIAL,OFFHAND_ANTIRODEO,OFFHAND_TITAN_CENTER])
            {
                entity ability=titan.GetOffhandWeapon(slot)
                if(!IsValid(ability)) continue
                FDRL_TitanAI_AllowUse(ability,!priority)
                if(ability.GetWeaponClassName()=="mp_titanability_hover") titan.SetAllowSpecialJump(true)
                if(priority && titan.GetActiveWeapon()==ability && titan.GetMainWeapons().len())
                    titan.SetActiveWeaponByName(titan.GetMainWeapons()[0].GetWeaponClassName())
            }
            if(IsValid(core))
            {
                FDRL_TitanAI_AllowUse(core,target && ready)
                if(ready && !wasReady && !target) FDRL_TitanAI_CoreVoice(titan,core,"dialog_core_online")
                wasReady=ready
                // Upgrade Core has no target. Use its native NPC callback.
                if(priority && FDRL_TitanType(titan)=="vanguard")
                {
                    WeaponPrimaryAttackParams attack
                    attack.pos=titan.EyePosition()
                    attack.dir=AnglesToForward(titan.GetAngles())
                    OnWeaponNpcPrimaryAttack_UpgradeCore(core,attack)
                }
                else if(priority && FDRL_TitanType(titan)=="legion")
                {
                    // Smart Core has zero charge time; the native charged-Core
                    // selector skips it. Its native attack owns duration/cleanup.
                    WeaponPrimaryAttackParams attack
                    attack.pos=titan.EyePosition()
                    attack.dir=AnglesToForward(titan.GetAngles())
                    OnWeaponPrimaryAttack_titancore_siege_mode(core,attack)
                }
            }
        }
        wait 0.5
    }
}
