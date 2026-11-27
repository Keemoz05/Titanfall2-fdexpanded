untyped
globalize_all_functions

void function FDRL_EvolutionFlightCollision(entity projectile,vector pos,vector normal,entity hitEnt,int hitbox,bool isCritical)
{
    #if SERVER
        FDRL_EvolutionFlightImpact(projectile,pos,normal)
    #endif
}
