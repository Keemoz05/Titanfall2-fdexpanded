untyped
globalize_all_functions

void function FDRL_EvolutionFlightCollision(entity projectile,vector pos,vector normal,entity hitEnt,int hitbox,bool isCritical)
{
    #if SERVER
        FDRL_EvolutionFlightImpact(projectile,pos,normal)
    #endif
}

void function FDRL_EvolutionSalvoCollision(entity projectile,vector pos,vector normal,entity hitEnt,int hitbox,bool isCritical)
{
    #if SERVER
        if(!projectile.ProjectileGetMods().contains("fd_evo_salvo")) return
        entity fx=StartParticleEffectInWorld_ReturnEntity(GetParticleSystemIndex($"P_impact_exp_XLG_metal"),pos,VectorToAngles(normal))
        EffectSetControlPointVector(fx,1,<1.5,1.5,1.5>)
        EntFireByHandle(fx,"Kill","",3.0,null,null)
    #endif
}
