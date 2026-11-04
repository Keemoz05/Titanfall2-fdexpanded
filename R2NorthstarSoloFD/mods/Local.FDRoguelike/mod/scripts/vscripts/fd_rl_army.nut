untyped

globalize_all_functions

// Runtime combat decisions are rebuilt after retry/Resume, never serialized.
float fdrlArmyVoiceReady = 0.0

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
    if(npc.s.fdrlInfantrySlot==8) FDRL_InfantryWeaponForEnemy(npc)
    FDRL_ArmyAim(npc)
    entity enemy=npc.GetEnemy()
    if(!FDRL_ArmyEnemy(enemy) || !npc.CanSee(enemy)) return
    PlayGruntChatterMPLine(npc,enemy.IsTitan()?"bc_enemytitanspotcall":"bc_reactEnemySpotted")
}

void function FDRL_InfantryWeaponForEnemy(entity npc)
{
    entity enemy=npc.GetEnemy()
    if(!IsValid(enemy) || !IsAlive(enemy)) return
    bool armored=enemy.GetArmorType()==ARMOR_TYPE_HEAVY
    // The native helper checks holster_type, which Archer does not define.
    // Use the native inventory type, preserving its real NPC attack script.
    foreach(entity weapon in npc.GetMainWeapons())
    {
        if((weapon.GetWeaponType()==WT_ANTITITAN)!=armored) continue
        if(npc.GetActiveWeapon()!=weapon) npc.SetActiveWeaponByName(weapon.GetWeaponClassName())
        return
    }
}

void function FDRL_ArmyTitanEnemyChanged(entity titan)
{
    if(!IsValid(titan) || !IsAlive(titan)) return
    FDRL_ArmyAim(titan)
    if(IsValidPlayer(GetPetTitanOwner(titan))) return // Native Auto-Titan callout already runs.
    entity enemy=titan.GetEnemy()
    if(!FDRL_ArmyEnemy(enemy) || Time()<fdrlArmyVoiceReady || titan.e.isHotDropping || !titan.CanSee(enemy)) return
    // The normal Auto-Titan dialogue requires a player owner. Use its existing
    // spatial sound alias for the ownerless team Titans, without stealing a pet.
    string voice=FDRL_TitanAI_Voice(titan)
    if(voice=="") return
    string conversation=enemy.IsTitan()?"autoEngageTitan":"autoEngageGrunt"
    if(!DoesConversationExist(conversation)) return
    string alias="diag_gs_titan"+voice+"_"+conversation
    fdrlArmyVoiceReady=Time()+20.0
    EmitSoundOnEntity(titan,alias)
}

void function FDRL_ArmyTitanCombat(entity titan)
{
    titan.EndSignal("OnDeath")
    titan.EndSignal("OnDestroy")
    svGlobal.levelEnt.EndSignal("CleanUpEntitiesForRoundEnd")
    WaitTillHotDropComplete(titan)
    entity previous=null
    while(IsAlive(titan))
    {
        FDRL_ArmyAim(titan)
        entity current=titan.GetEnemy()
        // Keep nearby heavy engagements. Otherwise clear small threats in a
        // useful shooting range instead of taking distant low-angle potshots.
        if(!FDRL_ArmyEnemy(current) || FDRL_ArmySmallEnemy(current) || DistanceSqr(titan.GetOrigin(),current.GetOrigin())>900.0*900.0)
        {
            entity best=null
            float bestScore=-1.0
            foreach(entity enemy in GetNPCArrayOfTeam(TEAM_IMC))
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
        if(titan.GetEnemy()!=previous)
        {
            previous=titan.GetEnemy()
            FDRL_ArmyTitanEnemyChanged(titan)
        }
        wait 0.75
    }
}

// Scores favour reachable infantry threats near the Harvester. Only visible
// enemies are assigned: no wall tracking, locked targets or scripted damage.
float function FDRL_InfantryTargetScore(entity npc,entity enemy,int slot,vector home)
{
    if(!FDRL_ArmyEnemy(enemy) || DistanceSqr(enemy.GetOrigin(),home)>1800.0*1800.0 || DistanceSqr(npc.GetOrigin(),enemy.GetOrigin())>2000.0*2000.0) return -1.0
    bool heavy=enemy.GetArmorType()==ARMOR_TYPE_HEAVY
    float score=heavy?(slot==8?6000.0:1000.0):5000.0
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
        if(!IsValid(npc) || !IsAlive(npc) || (slot==7 && (squad.servicing || squad.patient!=null))) continue
        FDRL_ArmyAim(npc)
        if(slot==8) FDRL_InfantryWeaponForEnemy(npc)
        entity best=null
        float score=-1.0
        foreach(entity enemy in enemies)
        {
            float candidate=FDRL_InfantryTargetScore(npc,enemy,slot,FDRL_InfantryHome())
            if(candidate<=score || !npc.CanSee(enemy)) continue
            best=enemy
            score=candidate
        }
        if(IsValid(best) && npc.GetEnemy()!=best) npc.SetEnemy(best)
        // Stop stale sound/prop targets from owning a soldier's entire schedule.
        else if(!IsValid(best) && IsValid(npc.GetEnemy()) && !FDRL_ArmyEnemy(npc.GetEnemy())) npc.ClearEnemy()
    }
}

