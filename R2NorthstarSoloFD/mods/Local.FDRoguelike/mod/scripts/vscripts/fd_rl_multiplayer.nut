untyped
globalize_all_functions

// Multiplayer enemy scaling. Enemy numbers never change; solo runs are untouched.
// Enemies keep the scale of the player count present when they spawned.

const int FDRL_ENEMY_HEALTH_LIMIT = 65000

int function FDRL_MultiplayerHumans()
{
    int humans=0
    foreach(entity player in GetPlayerArrayOfTeam(TEAM_MILITIA)) if(!player.IsBot()) humans++
    return maxint(1,minint(4,humans))
}

// Health and shields: 1.0, 1.6, 2.2, 2.8 for one to four players.
float function FDRL_EnemyHealthScale(int humans) { return 1.0+0.6*float(maxint(1,minint(4,humans))-1) }
// Damage to players: 1.0, 1.1, 1.2, 1.3.
float function FDRL_EnemyDamageScale(int humans) { return 1.0+0.1*float(maxint(1,minint(4,humans))-1) }
// Evolution trials: each player needs about the same share of enemy health as solo.
float function FDRL_TrialPlayerScale()
{
    if(!FDRL_MultiplayerRun()) return 1.0
    int humans=FDRL_MultiplayerHumans()
    return FDRL_EnemyHealthScale(humans)/float(humans)
}

void function FDRL_MultiplayerInit()
{
    if(GAMETYPE!="fd") return
    foreach(string type in ["npc_titan","npc_super_spectre","npc_soldier","npc_spectre","npc_stalker","npc_drone","npc_frag_drone"])
        AddSpawnCallback(type,FDRL_EnemyScaleSpawn)
    AddDamageCallback("player",FDRL_EnemyScaleDamage)
}

void function FDRL_EnemyScaleSpawn(entity npc)
{
    if(!FDRL_MultiplayerRun() || npc.GetTeam()!=TEAM_IMC) return
    int humans=FDRL_MultiplayerHumans()
    npc.s.fdrlEnemyPlayers <- humans
    if(humans>1) thread FDRL_EnemyScaleHealth(npc,FDRL_EnemyHealthScale(humans))
}

void function FDRL_EnemyScaleHealth(entity npc,float scale)
{
    npc.EndSignal("OnDestroy")
    npc.EndSignal("OnDeath")
    // Wait one frame so native difficulty and Elite bonuses are already applied.
    WaitFrame()
    int maxHealth=npc.GetMaxHealth()
    if(maxHealth<=0) return
    float ratio=float(npc.GetHealth())/float(maxHealth)
    npc.SetMaxHealth(minint(FDRL_ENEMY_HEALTH_LIMIT,int(float(maxHealth)*scale)))
    npc.SetHealth(maxint(1,int(float(npc.GetMaxHealth())*ratio)))
    if(!npc.IsTitan()) return
    entity soul=npc.GetTitanSoul()
    if(!IsValid(soul) || soul.GetShieldHealthMax()<=0) return
    float shieldRatio=float(soul.GetShieldHealth())/float(soul.GetShieldHealthMax())
    soul.SetShieldHealthMax(minint(FDRL_ENEMY_HEALTH_LIMIT,int(float(soul.GetShieldHealthMax())*scale)))
    soul.SetShieldHealth(int(float(soul.GetShieldHealthMax())*shieldRatio))
}

void function FDRL_EnemyScaleDamage(entity player,var damageInfo)
{
    if(!FDRL_MultiplayerRun()) return
    entity attacker=DamageInfo_GetAttacker(damageInfo)
    if(!IsValid(attacker) || !attacker.IsNPC() || attacker.GetTeam()!=TEAM_IMC || !("fdrlEnemyPlayers" in attacker.s)) return
    DamageInfo_ScaleDamage(damageInfo,FDRL_EnemyDamageScale(expect int(attacker.s.fdrlEnemyPlayers)))
}
