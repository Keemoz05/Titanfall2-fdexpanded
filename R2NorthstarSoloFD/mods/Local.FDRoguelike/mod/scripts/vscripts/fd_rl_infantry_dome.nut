untyped
globalize_all_functions

// Native xo_shield.mdl has a 243.483-unit horizontal half-bound. Share the
// rounded radius explicitly: server keyvalues are not a client-side contract.
const float FDRL_INFANTRY_DOME_RADIUS = 244.0

// These hooks run on both sides of the native shot callback. They apply only
// to the engineer's absorber, never to Titanfall bubbles or normal walls.
// The dome belongs to Militia. Friendly shots always pass, in both directions;
// the check is one team compare per hit, so it adds no measurable cost.
bool function FDRL_InfantryDomeBullet(entity sphere,var info)
{
    entity attacker=DamageInfo_GetAttacker(info)
    if(IsValid(attacker) && attacker.GetTeam()==TEAM_MILITIA) return false
    if(IsValid(attacker) && DistanceSqr(attacker.EyePosition(),sphere.GetOrigin())<FDRL_INFANTRY_DOME_RADIUS*FDRL_INFANTRY_DOME_RADIUS) return false
    return true
}

bool function FDRL_InfantryDomeProjectile(entity sphere,entity projectile,vector contact)
{
    if(projectile.GetTeam()==TEAM_MILITIA) return false
    entity owner=projectile.GetOwner()
    if(IsValid(owner) && owner.GetTeam()==TEAM_MILITIA) return false
    // Test travel direction at the boundary, rather than the owner's current
    // position. Rockets fired from inside must keep travelling outward.
    return DotProduct(projectile.GetVelocity(),contact-sphere.GetOrigin())<0.0
}

#if SERVER
void function FDRL_InfantryDomeAbsorber(entity shield)
{
    shield.NotSolid()
    shield.SetBlocksRadiusDamage(false)
    entity sphere=CreateEntity("vortex_sphere")
    vector maxs=shield.GetBoundingMaxs()
    float radius=FDRL_INFANTRY_DOME_RADIUS
    sphere.kv.spawnflags=SF_ABSORB_BULLETS
    sphere.kv.enabled=0
    sphere.kv.radius=int(ceil(radius))
    sphere.kv.bullet_fov=360
    sphere.kv.physics_pull_strength=0
    sphere.kv.physics_fov=360
    // The native dome's cap is above its ground origin. Align the absorber's
    // top with that cap rather than leaving the visible roof unprotected.
    sphere.SetOrigin(shield.GetOrigin()+<0,0,maxs.z-radius>)
    sphere.SetAngles(<0,0,0>)
    SetTargetName(sphere,"fd_militia_dome")
    SetTeam(sphere,TEAM_UNASSIGNED)
    DispatchSpawn(sphere)
    sphere.Fire("Enable")
    shield.s.fdrlAbsorber <- sphere
    thread FDRL_InfantryDomeLifetime(shield,sphere)
}

void function FDRL_InfantryDomeLifetime(entity shield,entity sphere)
{
    shield.EndSignal("OnDestroy")
    svGlobal.levelEnt.EndSignal("CleanUpEntitiesForRoundEnd")
    OnThreadEnd(void function() : (sphere) { if(IsValid(sphere)) sphere.Destroy() })
    WaitForever()
}
#endif
