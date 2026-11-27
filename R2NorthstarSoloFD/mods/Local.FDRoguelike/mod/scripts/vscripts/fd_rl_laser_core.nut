global function FDRL_LaserReflect
global function FDRL_LaserReflectionPrecache

const asset FDRL_REFLECTED_LASER = $"P_wpn_lasercannon"
const asset FDRL_REFLECTED_LASER_GLOW = $"sprites/laserbeam.spr"
const float FDRL_REFLECTED_LASER_SCALE = 2.0
const int FDRL_MAX_LASER_REFLECTIONS = 2

struct FDRLLaserVisual
{
    entity beam
    entity glow
    entity endpoint
}

struct FDRLLaserSegment
{
    vector start
    vector direction
    vector endpoint
    entity shield
}

void function FDRL_LaserReflectionPrecache()
{
    PrecacheParticleSystem( FDRL_REFLECTED_LASER )
    PrecacheModel( FDRL_REFLECTED_LASER_GLOW )
}

void function FDRL_LaserReflect( entity ion, entity weapon )
{
    ion.EndSignal( "OnDestroy" )
    ion.EndSignal( "OnDeath" )
    ion.EndSignal( "TitanEjectionStarted" )
    ion.EndSignal( "DisembarkingTitan" )
    ion.EndSignal( "CoreEnd" )
    weapon.EndSignal( "OnDestroy" )
    weapon.EndSignal( "OnSustainedDischargeEnd" )
    svGlobal.levelEnt.EndSignal( "CleanUpEntitiesForRoundEnd" )

    array<FDRLLaserVisual> visuals
    for ( int i = 0; i < FDRL_MAX_LASER_REFLECTIONS; i++ )
    {
        FDRLLaserVisual visual
        visuals.append( visual )
    }
    OnThreadEnd( function() : ( visuals )
    {
        foreach ( FDRLLaserVisual visual in visuals ) FDRL_ClearLaserReflection( visual )
    } )

    float nextDamage = Time()
    float range = weapon.GetWeaponSettingFloat( eWeaponVar.sustained_laser_range )
    float radius = weapon.GetWeaponSettingFloat( eWeaponVar.sustained_laser_radius )
    float width = radius * FDRL_REFLECTED_LASER_SCALE * 2.0
    float interval = weapon.GetWeaponSettingFloat( eWeaponVar.sustained_discharge_pulse_frequency )
    WaitFrame()
    while ( weapon.IsDischarging() && FDRL_IonLaserCoreActive( ion ) && FDRL_EvolutionHas( ion, "laser_core_mobility" ) )
    {
        array<FDRLLaserSegment> path = FDRL_LaserPath( ion, weapon, range )
        foreach( int index, FDRLLaserVisual visual in visuals )
        {
            if ( index + 1 >= path.len() )
            {
                FDRL_ClearLaserReflection( visual )
                continue
            }
            FDRLLaserSegment segment = path[index + 1]
            FDRL_DrawLaserReflection( visual, index + 1, path[index].endpoint, segment, width )
        }

        if ( path.len() > 1 && Time() >= nextDamage )
        {
            nextDamage += interval
            if ( nextDamage <= Time() ) nextDamage = Time() + interval
            array<entity> targets = GetNPCArrayOfEnemies( ion.GetTeam() )
            targets.extend( GetPlayerArrayOfEnemies( ion.GetTeam() ) )
            array<entity> damaged
            for ( int index = 1; index < path.len(); index++ )
            {
                FDRL_ReflectedLaserDamage( ion, weapon, radius, path[0], path[index], targets, damaged )
                FDRL_ReflectedLaserShieldDamage( ion, weapon, path[index] )
            }
        }
        WaitFrame()
    }
}

array<FDRLLaserSegment> function FDRL_LaserPath( entity ion, entity weapon, float remaining )
{
    array<FDRLLaserSegment> path
    vector start = ion.EyePosition()
    vector direction = ion.GetViewVector()
    for ( int index = 0; index <= FDRL_MAX_LASER_REFLECTIONS; index++ )
    {
        TraceResults hit = TraceLine( start, start + direction * remaining, [ion, weapon],
            TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_BLOCK_WEAPONS )
        if ( hit.startSolid ) break

        FDRLLaserSegment segment
        segment.start = start
        segment.direction = direction
        segment.endpoint = hit.endPos
        VortexBulletHit ornull shieldHit = VortexBulletHitCheck( ion, start, hit.endPos )
        if ( shieldHit != null )
        {
            expect VortexBulletHit( shieldHit )
            segment.shield = shieldHit.vortex
            segment.endpoint = shieldHit.hitPos
        }
        path.append( segment )

        // Each reflection spends the distance already traveled from the same range.
        remaining -= Distance( start, segment.endpoint ) + 2.0
        if ( shieldHit != null || remaining <= 0.0 || hit.fraction >= 1.0 || !IsValid( hit.hitEnt ) ||
            !hit.hitEnt.IsWorld() || fabs( hit.surfaceNormal.z ) >= 0.7 )
            break
        direction = Normalize( direction - 2.0 * DotProduct( direction, hit.surfaceNormal ) * hit.surfaceNormal )
        start = hit.endPos + hit.surfaceNormal * 2.0
    }
    return path
}

void function FDRL_DrawLaserReflection( FDRLLaserVisual visual, int number, vector wall, FDRLLaserSegment segment, float width )
{
    vector angles = VectorToAngles( segment.direction )
    if ( !IsValid( visual.endpoint ) )
    {
        entity endPoint = CreateEntity( "info_placement_helper" )
        SetTargetName( endPoint, UniqueString( "fd_laser_reflection_end" + number ) )
        endPoint.SetOrigin( segment.endpoint )
        DispatchSpawn( endPoint )
        visual.endpoint = endPoint
        visual.beam = PlayFXWithControlPoint( FDRL_REFLECTED_LASER, wall, endPoint, -1, null, angles, C_PLAYFX_LOOP )

        // The stock particle uses a fixed width. Draw a wider glow around it.
        entity glow = CreateEntity( "env_laser" )
        glow.kv.LaserTarget = endPoint.GetTargetName()
        glow.kv.width = width
        glow.kv.rendercolor = "255 45 28"
        glow.kv.rendercolorFriendly = "255 45 28"
        glow.kv.renderamt = 140
        glow.kv.damage = "0"
        glow.kv.dissolvetype = -1
        glow.kv.spawnflags = 1
        glow.SetValueForTextureKey( FDRL_REFLECTED_LASER_GLOW )
        glow.SetOrigin( segment.start )
        DispatchSpawn( glow )
        visual.glow = glow
        return
    }
    visual.endpoint.SetOrigin( segment.endpoint )
    visual.beam.SetOrigin( wall )
    visual.beam.SetAngles( angles )
    visual.glow.SetOrigin( segment.start )
}

void function FDRL_ClearLaserReflection( FDRLLaserVisual visual )
{
    if ( IsValid( visual.beam ) ) visual.beam.Destroy()
    if ( IsValid( visual.glow ) ) visual.glow.Destroy()
    if ( IsValid( visual.endpoint ) ) visual.endpoint.Destroy()
    visual.beam = null
    visual.glow = null
    visual.endpoint = null
}

void function FDRL_ReflectedLaserDamage( entity ion, entity weapon, float radius, FDRLLaserSegment direct,
    FDRLLaserSegment segment, array<entity> targets, array<entity> damaged )
{
    vector start = segment.start
    vector direction = segment.direction
    vector angles = VectorToAngles( direction )
    vector firstAngles = VectorToAngles( direct.direction )
    float length = max( 0.0, DotProduct( segment.endpoint - start, direction ) )
    float firstLength = Distance( direct.start, direct.endpoint )
    foreach ( entity target in targets )
    {
        if ( !IsAlive( target ) || target.IsPhaseShifted() || damaged.contains( target ) ||
            !FDRL_LaserOverlaps( start, angles, length, radius * FDRL_REFLECTED_LASER_SCALE, target ) ) continue
        vector center = target.GetWorldSpaceCenter()
        vector impact = start + direction * clamp( DotProduct( center - start, direction ), 0.0, length )
        TraceResults cover = TraceLine( start, center, [ion, weapon, target], TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_BLOCK_WEAPONS )
        if ( cover.startSolid || cover.fraction < 1.0 || VortexBulletHitCheck( ion, start, center ) != null ) continue

        // Let the native first segment own a hit where the two paths overlap.
        if ( FDRL_LaserOverlaps( direct.start, firstAngles, firstLength, radius, target ) )
        {
            TraceResults directHit = TraceLine( direct.start, center, [ion, weapon, target], TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_BLOCK_WEAPONS )
            if ( !directHit.startSolid && directHit.fraction >= 1.0 ) continue
        }
        damaged.append( target )
        float damage = float( weapon.GetWeaponSettingInt( target.IsTitan() ? eWeaponVar.damage_near_value_titanarmor : eWeaponVar.damage_near_value ) )
        target.TakeDamage( damage, ion, weapon, { weapon = weapon, origin = impact,
            scriptType = DF_STOPS_TITAN_REGEN | DF_DOOM_FATALITY | DF_GIB, damageSourceId = eDamageSourceId.mp_titancore_laser_cannon } )
    }
}

void function FDRL_ReflectedLaserShieldDamage( entity ion, entity weapon, FDRLLaserSegment segment )
{
    entity shield = segment.shield
    if ( !IsValid( shield ) || !IsEnemyTeam( ion.GetTeam(), shield.GetTeam() ) ) return
    entity shieldWeapon = shield.GetOwnerWeapon()
    if ( IsValid( shieldWeapon ) && [ "mp_titanweapon_vortex_shield", "mp_titanweapon_vortex_shield_ion" ].contains( shieldWeapon.GetWeaponClassName() ) )
        return
    VortexSphereDrainHealthForDamage( shield, weapon.GetWeaponSettingInt( eWeaponVar.damage_near_value_titanarmor ),
        ion, weapon, segment.endpoint )
}

bool function FDRL_LaserOverlaps( vector start, vector angles, float length, float radius, entity target )
{
    return OBBIntersectsOBB( start, angles, <0,-radius,-radius>, <length,radius,radius>,
        target.GetOrigin(), <0,0,0>, target.GetBoundingMins(), target.GetBoundingMaxs(), 0.0 )
}
