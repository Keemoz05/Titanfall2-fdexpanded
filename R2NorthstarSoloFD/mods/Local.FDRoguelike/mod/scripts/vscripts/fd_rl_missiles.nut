untyped

global function OnWeaponPrimaryAttack_fdrl_missiles
global function OnWeaponChargeBegin_fdrl_missiles
global function OnWeaponPrimaryAttack_fdrl_monarch_missiles
global function OnWeaponAttemptOffhandSwitch_fdrl_monarch_missiles
global function OnWeaponPrimaryAttack_fdrl_rearm
global function OnWeaponPrimaryAttack_fdrl_siphon
global function FDRL_IsMonarchMissilePlayer
#if SERVER
global function OnWeaponNPCPrimaryAttack_fdrl_siphon
#endif
#if CLIENT
global function FDRL_MissileClientInit
#endif

// Multi-Target Missiles copy the campaign Expedition loadout. One pool of
// rockets refills slowly. A tap fires one unguided rocket. Holding paints
// locks while the primary weapon, Siphon, dash, Smoke and Rearm stay usable;
// release fires one homing rocket per lock. Monarch's native upgrade and the
// borrowed power share these rules. Missile Racks makes Monarch's pool bigger.
global const int FDRL_BORROWED_MISSILE_COUNT = 12
global const int FDRL_MISSILE_RACK_COUNT = 18
global const float FDRL_MISSILE_RECHARGE = 30.0
global const float FDRL_MISSILE_DELAY = 2.0
global const float FDRL_MISSILE_LOCK_TIME = 0.25
global const float FDRL_MISSILE_RANGE = 4000.0 // ~100 m, Monarch's native smart-ammo search distance
// Native smart_ammo_search_angle 30 is the full search cone.
global const float FDRL_MISSILE_CONE = 15.0
global const float FDRL_MISSILE_UNLOCK_TIME = 2.0
// Monarch's native multiplayer rocket speed; homing scales with it as the
// native weapon does (2200 / 1000 * 250).
global const float FDRL_MISSILE_SPEED = 2200.0
global const float FDRL_MISSILE_HOMING = 550.0
// The Expedition pod (atpov_titan_bt_rocket_pod) sits at the native
// viewmodel spot. Muzzle measured in view space: forward, left, up.
global const asset FDRL_MISSILE_POD_MODEL = $"models/weapons/titan_bt_rocket_pod/atpov_titan_bt_rocket_pod.mdl"
global const vector FDRL_MISSILE_MUZZLE_OFFSET = <56,16,10>
// The pod opens before its first rocket, as the native offhand does.
const float FDRL_MISSILE_POD_OPEN = 0.25
const float FDRL_MISSILE_TICK = 0.05

#if SERVER
global function FDRL_MissileInit
global function FDRL_MissileCast
global function FDRL_MissileRelease
global function FDRL_MissileBusy
global function FDRL_MissileDebt
global function FDRL_MissileCapacity
global function FDRL_MissileTimes
global function FDRL_MissileCount
global function FDRL_NativeMissileDebt
global function FDRL_NativeMissileSync
global function FDRL_MissileVolleyOrder

int fdrlMissileSerial = 0

void function FDRL_MissileInit()
{
    if ( GAMETYPE != "fd" ) return
    RegisterSignal( "FDRL_MissileStop" )
    AddCallback_OnClientConnected( FDRL_MissileConnected )
    foreach ( entity player in GetPlayerArray() ) FDRL_MissileConnected( player )
    thread FDRL_MissilePoolManager()
}

void function FDRL_MissileConnected( entity player )
{
    if ( "fdrlMissileInput" in player.s ) return
    // Native ordnance never deploys for Monarch's missiles in FD. The raw
    // button drives the scripted paint so the primary weapon stays in hand.
    AddButtonPressedPlayerInputCallback( player, IN_OFFHAND0, FDRL_MissileNativePressed )
    AddButtonReleasedPlayerInputCallback( player, IN_OFFHAND0, FDRL_MissileNativeReleased )
    player.s.fdrlMissileInput <- true
}

entity function FDRL_NativeMissileWeapon( entity player )
{
    if ( !IsValid( player ) || !player.IsTitan() ) return null
    entity weapon = player.GetOffhandWeapon( OFFHAND_RIGHT )
    if ( !IsValid( weapon ) || weapon.GetWeaponClassName() != "mp_titanweapon_shoulder_rockets" || !FDRL_IsMonarchMissilePlayer( weapon ) ) return null
    return weapon
}

void function FDRL_MissileNativePressed( entity player )
{
    entity weapon = FDRL_NativeMissileWeapon( player )
    if ( IsValid( weapon ) ) FDRL_MissileCast( player, "native", weapon )
}

void function FDRL_MissileNativeReleased( entity player )
{
    if ( "fdrlPaint" in player.s && player.s.fdrlPaint.source == "native" ) FDRL_MissileRelease( player )
}

// ---- Rocket pool -----------------------------------------------------------

table function FDRL_MissileTimes( var build )
{
    float scale = 1.0 - 0.08 * expect int( build.ranks.ability )
    return { recharge = FDRL_MISSILE_RECHARGE * scale, delay = FDRL_MISSILE_DELAY * scale }
}

// Borrowed pool: saved in the shared build as the time it is full again.
float function FDRL_MissileDebt( var build )
{
    if ( !( "multi_missiles" in build.powerReady ) ) return 0.0
    float delay = "missile_delay" in build.timers ? max( Time(), expect float( build.timers.missile_delay ) ) : Time()
    return clamp( ( expect float( build.powerReady.multi_missiles ) - delay ) / expect float( FDRL_MissileTimes( build ).recharge ), 0.0, 1.0 )
}

int function FDRL_MissileCapacity( float debt, int count = FDRL_BORROWED_MISSILE_COUNT )
{
    return maxint( 0, minint( count, int( floor( ( 1.0 - debt ) * float( count ) + 0.001 ) ) ) )
}

int function FDRL_MissileCount( entity weapon )
{
    return IsValid( weapon ) && weapon.HasMod( "upgradeCore_MissileRack_Vanguard" ) ? FDRL_MISSILE_RACK_COUNT : FDRL_BORROWED_MISSILE_COUNT
}

table function FDRL_NativeMissileTimes( entity player )
{
    float scale = FDRL_CooldownScale( player )
    return { recharge = FDRL_MISSILE_RECHARGE * scale, delay = FDRL_MISSILE_DELAY * scale }
}

// Monarch's pool lives on her persistent offhand. Its charge fraction is the
// spent part, so the native HUD and native Rearm keep working. Script owns the
// refill timing; a jump it did not write (Rearm, Auto-Titan use, a swapped
// weapon) is adopted as the new state.
void function FDRL_NativeMissileSync( entity player, entity weapon )
{
    float now = Time()
    table times = FDRL_NativeMissileTimes( player )
    float actual = clamp( weapon.GetWeaponChargeFraction(), 0.0, 1.0 )
    bool external = !( "fdrlPoolWritten" in weapon.s ) || now - expect float( weapon.s.fdrlPoolWrittenAt ) > 0.3 ||
        fabs( actual - expect float( weapon.s.fdrlPoolWritten ) ) > 0.05
    if ( external )
    {
        weapon.s.fdrlPoolDelay <- now
        weapon.s.fdrlPoolReady <- now + actual * expect float( times.recharge )
    }
    float debt = clamp( ( expect float( weapon.s.fdrlPoolReady ) - max( now, expect float( weapon.s.fdrlPoolDelay ) ) ) / expect float( times.recharge ), 0.0, 1.0 )
    weapon.SetWeaponChargeFractionForced( debt )
    weapon.s.fdrlPoolWritten <- debt
    weapon.s.fdrlPoolWrittenAt <- now
}

float function FDRL_NativeMissileDebt( entity player, entity weapon )
{
    FDRL_NativeMissileSync( player, weapon )
    return expect float( weapon.s.fdrlPoolWritten )
}

void function FDRL_MissilePoolManager()
{
    while ( true )
    {
        foreach ( entity player in GetPlayerArray() )
        {
            entity weapon = IsAlive( player ) ? FDRL_NativeMissileWeapon( player ) : null
            if ( IsValid( weapon ) ) FDRL_NativeMissileSync( player, weapon )
        }
        WaitFrame()
    }
}

float function FDRL_MissilePaintDebt( entity player, table paint )
{
    if ( paint.source == "native" ) return FDRL_NativeMissileDebt( player, expect entity( paint.weapon ) )
    var run = FDRL_Run( player )
    return run == null ? 1.0 : FDRL_MissileDebt( run.shared )
}

int function FDRL_MissileAvailable( entity player, table paint )
{
    return FDRL_MissileCapacity( FDRL_MissilePaintDebt( player, paint ), expect int( paint.count ) )
}

void function FDRL_MissileSpend( entity player, table paint )
{
    float now = Time()
    float step = 1.0 / float( expect int( paint.count ) )
    if ( paint.source == "native" )
    {
        entity weapon = expect entity( paint.weapon )
        if ( !IsValid( weapon ) ) return
        table times = FDRL_NativeMissileTimes( player )
        float debt = clamp( FDRL_NativeMissileDebt( player, weapon ) + step, 0.0, 1.0 )
        weapon.s.fdrlPoolDelay <- now + expect float( times.delay )
        weapon.s.fdrlPoolReady <- now + expect float( times.delay ) + debt * expect float( times.recharge )
        weapon.SetWeaponChargeFractionForced( debt )
        weapon.s.fdrlPoolWritten <- debt
        weapon.s.fdrlPoolWrittenAt <- now
        return
    }
    var run = FDRL_Run( player )
    if ( run == null ) return
    var build = run.shared
    table times = FDRL_MissileTimes( build )
    float debt = clamp( FDRL_MissileDebt( build ) + step, 0.0, 1.0 )
    build.timers.missile_delay <- now + expect float( times.delay )
    build.powerReady.multi_missiles <- now + expect float( times.delay ) + debt * expect float( times.recharge )
}

// ---- Painting ----------------------------------------------------------------

bool function FDRL_MissileBusy( entity player )
{
    return "fdrlPaint" in player.s || "fdrlMissileVolley" in player.s
}

// Melee, Core, executions, Phase and leaving the Titan cancel the paint.
// Primary fire, Siphon, dash, Smoke and Rearm do not.
bool function FDRL_MissilePaintBlocked( entity player, table paint )
{
    if ( !IsAlive( player ) || !player.IsTitan() || FDRL_IsCleanup() ) return true
    if ( player.ContextAction_IsActive() || player.IsPhaseShifted() || TitanCoreInUse( player ) || FDRL_CoreControlsWeapons( player ) ) return true
    if ( player.PlayerMelee_IsAttackActive() ) return true
    entity melee = player.GetMeleeWeapon()
    if ( IsValid( melee ) && player.GetActiveWeapon() == melee ) return true
    if ( paint.source == "native" ) return player.GetOffhandWeapon( OFFHAND_RIGHT ) != paint.weapon || !IsValid( FDRL_NativeMissileWeapon( player ) )
    return FDRL_TitanType( player ) == "vanguard"
}

// Starts a paint. Source "native" is Monarch's ordnance key; "borrowed" is the
// power key. Returns false when nothing started.
bool function FDRL_MissileCast( entity player, string source, entity weapon = null )
{
    if ( !IsValidPlayer( player ) || FDRL_MissileBusy( player ) ) return false
    table paint = { serial = ++fdrlMissileSerial, source = source, weapon = weapon, count = source == "native" ? FDRL_MissileCount( weapon ) : FDRL_BORROWED_MISSILE_COUNT,
        entries = [], total = 0, released = false, start = Time(), looping = false, fired = false }
    if ( FDRL_MissilePaintBlocked( player, paint ) || FDRL_MissileAvailable( player, paint ) < 1 ) return false
    player.s.fdrlPaint <- paint
    thread FDRL_MissilePaint( player, paint )
    return true
}

void function FDRL_MissileRelease( entity player )
{
    if ( "fdrlPaint" in player.s ) player.s.fdrlPaint.released = true
}

void function FDRL_MissilePaint( entity player, table paint )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    player.EndSignal( "OnChangedPlayerClass" )
    player.EndSignal( "FDRL_MissileStop" )
    int serial = expect int( paint.serial )
    OnThreadEnd( void function() : ( player, paint, serial )
    {
        if ( !IsValid( player ) ) return
        FDRL_MissileLoopSound( player, paint, false )
        if ( "fdrlPaint" in player.s && player.s.fdrlPaint == paint ) delete player.s.fdrlPaint
        if ( !IsValidPlayer( player ) ) return
        ServerToClientStringCommand( player, "fd_rl_missile_paint end " + serial )
        // A cancelled paint drops its locks and spends nothing.
        if ( !paint.fired ) ServerToClientStringCommand( player, "fd_rl_missile_pod end " + serial )
    } )
    float rate = FDRL_MissileFireRate( player, paint )
    ServerToClientStringCommand( player, "fd_rl_missile_pod begin " + serial + " " + rate )
    ServerToClientStringCommand( player, "fd_rl_missile_paint begin " + serial )
    FDRL_MissileAmmoSend( player, paint, FDRL_MissileAvailable( player, paint ), expect int( paint.total ) )
    float last = Time()
    while ( !paint.released )
    {
        if ( FDRL_MissilePaintBlocked( player, paint ) ) return
        float now = Time()
        FDRL_MissilePaintTick( player, paint, now - last )
        last = now
        wait FDRL_MISSILE_TICK
    }
    if ( FDRL_MissilePaintBlocked( player, paint ) ) return
    array shots = FDRL_MissileVolleyOrder( paint )
    paint.fired = true
    player.s.fdrlMissileVolley <- serial
    thread FDRL_MissileVolley( player, paint, shots )
}

float function FDRL_MissileFireRate( entity player, table paint )
{
    entity weapon = paint.source == "native" ? expect entity( paint.weapon ) : null
    float rate = IsValid( weapon ) ? weapon.GetWeaponSettingFloat( eWeaponVar.fire_rate ) : 12.0
    return clamp( rate, 1.0, 100.0 )
}

bool function FDRL_MissileHeavy( entity ent )
{
    return ent.IsTitan() || ent.GetArmorType() == ARMOR_TYPE_HEAVY
}

array<entity> function FDRL_MissileVisibleTargets( entity player )
{
    array<entity> result
    int team = player.GetTeam()
    vector eye = player.EyePosition()
    vector view = player.GetPlayerOrNPCViewVector()
    float minDot = deg_cos( FDRL_MISSILE_CONE )
    array<entity> candidates = GetNPCArrayEx( "any", TEAM_ANY, team, eye, FDRL_MISSILE_RANGE )
    foreach ( entity enemy in GetPlayerArrayOfEnemies_Alive( team ) ) candidates.append( enemy )
    foreach ( entity ent in candidates )
    {
        if ( !IsValid( ent ) || !IsAlive( ent ) || ent == player || !IsEnemyTeam( ent.GetTeam(), team ) || IsCloaked( ent ) ) continue
        vector delta = ent.GetWorldSpaceCenter() - eye
        float dist = Length( delta )
        if ( dist < 1.0 || dist > FDRL_MISSILE_RANGE || DotProduct( delta / dist, view ) < minDot ) continue
        // Titans and walls block line of sight, as native smart ammo does.
        TraceResults trace = TraceLine( eye, ent.GetWorldSpaceCenter(), [ player ], TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_NONE )
        if ( trace.fraction < 0.99 && trace.hitEnt != ent ) continue
        result.append( ent )
    }
    return result
}

void function FDRL_MissilePaintTick( entity player, table paint, float dt )
{
    float now = Time()
    array entries = expect array( paint.entries )
    int count = expect int( paint.count )
    int cap = minint( count, FDRL_MissileAvailable( player, paint ) )
    array<entity> visible = FDRL_MissileVisibleTargets( player )
    int serial = expect int( paint.serial )
    for ( int i = entries.len() - 1; i >= 0; i-- )
    {
        table entry = expect table( entries[i] )
        entity ent = expect entity( entry.ent )
        bool alive = IsValid( ent ) && IsAlive( ent )
        bool sees = alive && visible.contains( ent )
        if ( alive ) entry.pos = ent.GetWorldSpaceCenter()
        if ( sees ) entry.seen = now
        int locks = expect int( entry.locks )
        // Locks survive two seconds out of sight; a dead target drops at once.
        if ( !alive || ( !sees && locks == 0 ) || ( locks > 0 && now - expect float( entry.seen ) > FDRL_MISSILE_UNLOCK_TIME ) )
        {
            paint.total = expect int( paint.total ) - locks
            if ( locks > 0 ) ServerToClientStringCommand( player, "fd_rl_missile_paint drop " + serial + " " + entry.handle )
            entries.remove( i )
            continue
        }
        if ( !sees ) entry.progress = 0.0
    }
    foreach ( entity ent in visible )
    {
        if ( entries.len() >= count ) break
        bool known = false
        foreach ( var value in entries ) if ( value.ent == ent ) { known = true; break }
        if ( !known ) entries.append( { ent = ent, handle = ent.GetEncodedEHandle(), locks = 0, progress = 0.0, seen = now, pos = ent.GetWorldSpaceCenter() } )
    }
    bool acquiring = false
    bool newLock = false
    foreach ( var value in entries )
    {
        table entry = expect table( value )
        if ( expect float( entry.seen ) != now ) continue
        int most = FDRL_MissileHeavy( expect entity( entry.ent ) ) ? count : 1
        int locks = expect int( entry.locks )
        if ( locks >= most || expect int( paint.total ) >= cap ) { entry.progress = 0.0; continue }
        acquiring = true
        float progress = expect float( entry.progress ) + dt
        while ( progress >= FDRL_MISSILE_LOCK_TIME && locks < most && expect int( paint.total ) < cap )
        {
            progress -= FDRL_MISSILE_LOCK_TIME
            locks++
            paint.total = expect int( paint.total ) + 1
            newLock = true
        }
        if ( locks != expect int( entry.locks ) )
        {
            entry.locks = locks
            ServerToClientStringCommand( player, "fd_rl_missile_paint lock " + serial + " " + entry.handle + " " + locks )
        }
        entry.progress = progress
    }
    if ( newLock ) EmitSoundOnEntityOnlyToPlayer( player, player, "ShoulderRocket_Paint" )
    FDRL_MissileLoopSound( player, paint, acquiring )
    FDRL_MissileAmmoSend( player, paint, FDRL_MissileAvailable( player, paint ), expect int( paint.total ) )
}

// The pod's rocket count: rockets in the pool, and how many of them are
// already locked. Sent only when it changes.
void function FDRL_MissileAmmoSend( entity player, table paint, int available, int locked )
{
    string value = available + " " + minint( locked, available )
    if ( "ammo" in paint && paint.ammo == value ) return
    paint.ammo <- value
    ServerToClientStringCommand( player, "fd_rl_missile_pod ammo " + paint.serial + " " + value )
}

void function FDRL_MissileLoopSound( entity player, table paint, bool on )
{
    if ( on == paint.looping ) return
    paint.looping = on
    if ( on ) EmitSoundOnEntityOnlyToPlayer( player, player, "weapon_smartpistol_targetlockingloop" )
    else StopSoundOnEntity( player, "weapon_smartpistol_targetlockingloop" )
}

// Spread the volley across targets, as the native burst does: one rocket per
// target per round until every lock has a rocket.
array function FDRL_MissileVolleyOrder( table paint )
{
    array shots
    array remaining
    foreach ( var value in paint.entries ) if ( value.locks > 0 ) remaining.append( { entry = value, left = expect int( value.locks ) } )
    bool added = true
    while ( added )
    {
        added = false
        foreach ( var item in remaining )
        {
            if ( item.left <= 0 ) continue
            item.left = expect int( item.left ) - 1
            shots.append( item.entry )
            added = true
        }
    }
    return shots
}

// ---- Firing -------------------------------------------------------------------

vector function FDRL_MissileLaunchPosition( entity owner )
{
    // Same measured muzzle as the drawn Expedition pod.
    vector angles = VectorToAngles( owner.GetPlayerOrNPCViewVector() )
    vector offset = FDRL_MISSILE_MUZZLE_OFFSET
    vector launch = owner.EyePosition() + AnglesToForward( angles ) * offset.x - AnglesToRight( angles ) * offset.y + AnglesToUp( angles ) * offset.z
    TraceResults clearance = TraceLine( owner.EyePosition(), launch, [ owner ], TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_NONE )
    return clearance.fraction < 1.0 ? clearance.endPos : launch
}

bool function FDRL_MissileVolleyBlocked( entity player, table paint, entity weapon )
{
    if ( !IsAlive( player ) || !player.IsTitan() || FDRL_IsCleanup() || !IsValid( weapon ) ) return true
    if ( player.ContextAction_IsActive() || player.IsPhaseShifted() || FDRL_CoreControlsWeapons( player ) ) return true
    return paint.source == "native" && player.GetOffhandWeapon( OFFHAND_RIGHT ) != weapon
}

void function FDRL_MissileVolley( entity player, table paint, array shots )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    player.EndSignal( "OnChangedPlayerClass" )
    int serial = expect int( paint.serial )
    entity weapon = paint.source == "native" ? expect entity( paint.weapon ) : null
    table state = { carrier = null }
    OnThreadEnd( void function() : ( player, serial, state )
    {
        if ( IsValid( state.carrier ) ) FDRL_RemoveCarrier( expect entity( state.carrier ) )
        if ( !IsValid( player ) ) return
        if ( "fdrlMissileVolley" in player.s && player.s.fdrlMissileVolley == serial ) delete player.s.fdrlMissileVolley
        if ( IsValidPlayer( player ) ) ServerToClientStringCommand( player, "fd_rl_missile_pod end " + serial )
    } )
    if ( paint.source != "native" )
    {
        // Borrowed rockets need their own damage source; the carrier stays
        // inactive, so the primary weapon remains in hand during the volley.
        weapon = FDRL_NativeCarrier( player, "mp_titanweapon_fdrl_multi_missiles" )
        state.carrier = weapon
        weapon.SetMods( [ "fdrl_addon", "fd_balance" ] )
    }
    float opening = expect float( paint.start ) + FDRL_MISSILE_POD_OPEN - Time()
    if ( opening > 0.0 ) wait opening
    bool guided = shots.len() > 0
    int total = guided ? shots.len() : 1
    float rate = FDRL_MissileFireRate( player, paint )
    weapon.s.fdrlMissileShots <- 0
    weapon.s.fdrlMissileBudget <- total
    for ( int index = 0; index < total; index++ )
    {
        if ( FDRL_MissileVolleyBlocked( player, paint, weapon ) || FDRL_MissileAvailable( player, paint ) < 1 ) break
        entity target = null
        vector position = <0,0,0>
        if ( guided )
        {
            table entry = expect table( shots[index] )
            target = expect entity( entry.ent )
            position = expect vector( entry.pos )
            if ( IsValid( target ) && IsAlive( target ) ) position = target.GetWorldSpaceCenter()
            else target = null
        }
        if ( FDRL_MissileFire( player, weapon, index, total, guided, target, position ) )
        {
            FDRL_MissileSpend( player, paint )
            weapon.s.fdrlMissileShots = expect int( weapon.s.fdrlMissileShots ) + 1
            ServerToClientStringCommand( player, "fd_rl_missile_pod shot " + serial )
        }
        // Rockets still waiting in this volley show as locked.
        FDRL_MissileAmmoSend( player, paint, FDRL_MissileAvailable( player, paint ), guided ? total - index - 1 : 0 )
        if ( index + 1 < total ) wait 1.0 / rate
    }
    if ( paint.source == "native" && IsValid( weapon ) && expect int( weapon.s.fdrlMissileShots ) > 0 ) PlayerUsedOffhand( player, weapon )
    // Let the last rocket leave the drawn pod before it closes.
    wait 0.15
}

bool function FDRL_MissileFire( entity player, entity weapon, int index, int total, bool guided, entity target, vector position )
{
    vector launch = FDRL_MissileLaunchPosition( player )
    vector view = player.GetPlayerOrNPCViewVector()
    WeaponPrimaryAttackParams attack
    attack.pos = launch
    attack.dir = view
    attack.burstIndex = index
    array<entity> missiles
    if ( guided )
    {
        // Native Expedition flight: spread out from the pod, then home in.
        missiles = FireExpandContractMissiles( weapon, attack, launch, view, damageTypes.projectileImpact, damageTypes.explosive, false, 1,
            FDRL_MISSILE_SPEED, 10.0, 0.2, -10.0, 0.0, 0.0, -0.2, true, total )
    }
    else
    {
        // A tap or an empty paint fires one unguided rocket at the crosshair.
        TraceResults aim = TraceLine( player.EyePosition(), player.EyePosition() + view * 5000.0, [ player ], TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_NONE )
        vector direction = Normalize( aim.endPos - launch )
        entity missile = weapon.FireWeaponMissile( launch, direction, FDRL_MISSILE_SPEED, damageTypes.projectileImpact, damageTypes.explosive, false, false )
        if ( IsValid( missile ) )
        {
            missile.InitMissileForRandomDriftFromWeaponSettings( launch, direction )
            missiles.append( missile )
        }
    }
    foreach ( entity missile in missiles )
    {
        missile.kv.lifetime = 10
        missile.SetOwner( player )
        SetTeam( missile, player.GetTeam() )
        FDRL_CaptureDamageSource( missile, player )
        missile.SetSpeed( FDRL_MISSILE_SPEED )
        if ( !guided ) continue
        EmitSoundOnEntity( missile, "Weapon_Sidwinder_Projectile" ) // native HOMING_SFX_LOOP
        missile.SetHomingSpeeds( FDRL_MISSILE_HOMING, FDRL_MISSILE_HOMING )
        // A lost target still gets its rocket at the last place it was seen.
        if ( IsValid( target ) ) missile.SetMissileTarget( target, <0,0,0> )
        else missile.SetMissileTargetPosition( position )
    }
    if ( missiles.len() == 0 ) return false
    EmitSoundOnEntityOnlyToPlayer( player, player, "ShoulderRocket_Paint_Fire_1P" )
    EmitSoundOnEntityExceptToPlayer( player, player, "ShoulderRocket_Paint_Fire_3P" )
    return true
}
#endif

// ---- Weapon callbacks -------------------------------------------------------------

bool function FDRL_IsMonarchMissilePlayer( entity weapon )
{
    entity owner = weapon.GetWeaponOwner()
    return GAMETYPE == "fd" && IsValid( owner ) && owner.IsPlayer() && owner.IsTitan() && GetTitanCharacterName( owner ) == "vanguard"
}

// A piloted Monarch in FD never deploys the native pod; the scripted paint
// replaces it. Auto-Titans and other modes keep the native weapon.
bool function OnWeaponAttemptOffhandSwitch_fdrl_monarch_missiles( entity weapon )
{
    if ( FDRL_IsMonarchMissilePlayer( weapon ) ) return false
    return OnWeaponAttemptOffhandSwitch_titanweapon_shoulder_rockets( weapon )
}

var function OnWeaponPrimaryAttack_fdrl_monarch_missiles( entity weapon, WeaponPrimaryAttackParams attack )
{
    if ( FDRL_IsMonarchMissilePlayer( weapon ) ) return 0
    return OnWeaponPrimaryAttack_titanweapon_shoulder_rockets( weapon, attack )
}

// The borrowed carrier is never deployed or fired through input.
bool function OnWeaponChargeBegin_fdrl_missiles( entity weapon )
{
    return false
}

var function OnWeaponPrimaryAttack_fdrl_missiles( entity weapon, WeaponPrimaryAttackParams attack )
{
    return 0
}

// Native Rearm runs first and keeps its normal use rule. Monarch's fifth Core
// adds Full Rearm on the server for the piloting player only.
var function OnWeaponPrimaryAttack_fdrl_rearm(entity weapon,WeaponPrimaryAttackParams attack)
{
    var result=OnWeaponPrimaryAttack_titanability_rearm(weapon,attack)
    #if SERVER
    entity owner=weapon.GetWeaponOwner()
    if(IsValid(owner) && owner.IsPlayer()) FDRL_MonarchFullRearm(owner)
    #endif
    return result
}

// Native Siphon fires first. From Monarch's fourth Core the server adds the
// Core 4 Electric Smoke cloud where the beam lands.
var function OnWeaponPrimaryAttack_fdrl_siphon(entity weapon,WeaponPrimaryAttackParams attack)
{
    var result=OnWeaponPrimaryAttack_titanweapon_stun_laser(weapon,attack)
    #if SERVER
    FDRL_MonarchSiphonCast(weapon,attack.pos,attack.dir)
    #endif
    return result
}

#if SERVER
var function OnWeaponNPCPrimaryAttack_fdrl_siphon(entity weapon,WeaponPrimaryAttackParams attack)
{
    var result=OnWeaponNPCPrimaryAttack_titanweapon_stun_laser(weapon,attack)
    FDRL_MonarchSiphonCast(weapon,attack.pos,attack.dir)
    return result
}
#endif

// ---- Client pod, rocket count and lock rings ------------------------------------

#if CLIENT
// Native HudWeapons art: the smart-ammo target rings and the Expedition rocket
// icons (ActiveHomingRocketIcon). The engine only draws its own copies for a
// held ordnance, so these script copies follow the scripted paint.
const int FDRL_MISSILE_HUD_SLOTS = 18

struct
{
    int serial = -1
    table<int,int> locks
    table<int,int> slots
    array<entity> bound
    bool ready = false
    bool failed = false
    array<var> rockets
    array<var> backs
    array<var> mids
    array<var> fronts
    array<var> counts
} fdrlPaintClient

void function FDRL_MissileClientInit()
{
    if ( GAMETYPE != "fd" ) return
    PrecacheModel( FDRL_MISSILE_POD_MODEL )
    PrecacheHUDMaterial( $"vgui/HUD/sram/sram_rocket_icon" )
    PrecacheHUDMaterial( $"vgui/HUD/weapons/target_ring_back" )
    PrecacheHUDMaterial( $"vgui/HUD/weapons/target_ring_mid" )
    PrecacheHUDMaterial( $"vgui/HUD/weapons/target_ring_front" )
    RegisterSignal( "FDRL_MissilePaintEnd" )
    RegisterSignal( "FDRL_MissilePodStop" )
    AddServerToClientStringCommandCallback( "fd_rl_missile_paint", FDRL_MissilePaintCommand )
    AddServerToClientStringCommandCallback( "fd_rl_missile_pod", FDRL_MissilePodCommand )
}

bool function FDRL_MissileHudReady()
{
    if ( fdrlPaintClient.ready ) return true
    if ( fdrlPaintClient.failed ) return false
    try
    {
        for ( int i = 0; i < FDRL_MISSILE_HUD_SLOTS; i++ )
        {
            fdrlPaintClient.rockets.append( HudElement( "FDRLMissileRocket" + i ) )
            fdrlPaintClient.backs.append( HudElement( "FDRLMissileLockBack" + i ) )
            fdrlPaintClient.mids.append( HudElement( "FDRLMissileLockMid" + i ) )
            fdrlPaintClient.fronts.append( HudElement( "FDRLMissileLockFront" + i ) )
            fdrlPaintClient.counts.append( HudElement( "FDRLMissileLockCount" + i ) )
            fdrlPaintClient.bound.append( null )
        }
    }
    catch ( ex )
    {
        print( "[FDRL] Missile HUD elements missing: " + ex )
        fdrlPaintClient.failed = true
        return false
    }
    fdrlPaintClient.ready = true
    return true
}

// ---- Lock rings --------------------------------------------------------------

void function FDRL_MissileSlotHide( int slot )
{
    if ( !FDRL_MissileHudReady() ) return
    Hud_SetVisible( fdrlPaintClient.backs[slot], false )
    Hud_SetVisible( fdrlPaintClient.mids[slot], false )
    Hud_SetVisible( fdrlPaintClient.fronts[slot], false )
    Hud_SetVisible( fdrlPaintClient.counts[slot], false )
    fdrlPaintClient.bound[slot] = null
}

void function FDRL_MissilePaintClear()
{
    foreach ( int handle, int slot in fdrlPaintClient.slots ) FDRL_MissileSlotHide( slot )
    fdrlPaintClient.slots.clear()
    fdrlPaintClient.locks.clear()
}

int function FDRL_MissileFreeSlot()
{
    for ( int slot = 0; slot < FDRL_MISSILE_HUD_SLOTS; slot++ )
    {
        bool used = false
        foreach ( int handle, int value in fdrlPaintClient.slots ) if ( value == slot ) { used = true; break }
        if ( !used ) return slot
    }
    return -1
}

void function FDRL_MissilePaintCommand( array<string> args )
{
    entity player = GetLocalViewPlayer()
    if ( args.len() < 2 || !IsValid( player ) ) return
    int serial = args[1].tointeger()
    if ( args[0] == "begin" )
    {
        player.Signal( "FDRL_MissilePaintEnd" )
        FDRL_MissilePaintClear()
        fdrlPaintClient.serial = serial
        if ( FDRL_MissileHudReady() ) thread FDRL_MissilePaintMarkers( player, serial )
        return
    }
    if ( serial != fdrlPaintClient.serial ) return
    if ( args[0] == "end" )
    {
        player.Signal( "FDRL_MissilePaintEnd" )
        FDRL_MissilePaintClear()
        return
    }
    if ( args.len() < 3 ) return
    int handle = args[2].tointeger()
    if ( args[0] == "drop" )
    {
        if ( handle in fdrlPaintClient.slots )
        {
            FDRL_MissileSlotHide( fdrlPaintClient.slots[handle] )
            delete fdrlPaintClient.slots[handle]
        }
        if ( handle in fdrlPaintClient.locks ) delete fdrlPaintClient.locks[handle]
        return
    }
    if ( args[0] != "lock" || args.len() != 4 ) return
    if ( !( handle in fdrlPaintClient.slots ) )
    {
        int slot = FDRL_MissileFreeSlot()
        if ( slot < 0 ) return
        fdrlPaintClient.slots[handle] <- slot
    }
    fdrlPaintClient.locks[handle] <- args[3].tointeger()
}

void function FDRL_MissilePaintMarkers( entity player, int serial )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    player.EndSignal( "FDRL_MissilePaintEnd" )
    OnThreadEnd( void function() : ( serial )
    {
        if ( fdrlPaintClient.serial == serial ) FDRL_MissilePaintClear()
    } )
    while ( true )
    {
        foreach ( int handle, int slot in fdrlPaintClient.slots )
        {
            entity target = GetEntityFromEncodedEHandle( handle )
            bool show = IsValid( target ) && IsAlive( target )
            if ( !show ) { FDRL_MissileSlotHide( slot ); continue }
            array<var> parts = [ fdrlPaintClient.backs[slot], fdrlPaintClient.mids[slot], fdrlPaintClient.fronts[slot], fdrlPaintClient.counts[slot] ]
            if ( fdrlPaintClient.bound[slot] != target )
            {
                // The engine keeps each ring on its target's centre.
                vector offset = target.GetWorldSpaceCenter() - target.GetOrigin()
                foreach ( var part in parts ) part.SetEntity( target, offset, 0.5, 0.5 )
                fdrlPaintClient.bound[slot] = target
            }
            int locks = handle in fdrlPaintClient.locks ? fdrlPaintClient.locks[handle] : 1
            foreach ( var part in parts ) Hud_SetVisible( part, true )
            Hud_SetText( fdrlPaintClient.counts[slot], locks > 1 ? "x" + locks : "" )
        }
        WaitFrame()
    }
}

// ---- Rocket pod and rocket count ------------------------------------------------

void function FDRL_MissileRocketsPaint( int available, int locked )
{
    if ( !FDRL_MissileHudReady() ) return
    int free = available - locked
    for ( int i = 0; i < FDRL_MISSILE_HUD_SLOTS; i++ )
    {
        var icon = fdrlPaintClient.rockets[i]
        Hud_SetVisible( icon, i < available )
        // Free rockets are bright; rockets already locked are dim.
        if ( i < available ) Hud_SetColor( icon, 255, 196, 92, i < free ? 255 : 130 )
    }
}

void function FDRL_MissilePodCommand( array<string> args )
{
    entity player = GetLocalViewPlayer()
    if ( args.len() < 2 || !IsValid( player ) ) return
    int serial = args[1].tointeger()
    if ( args[0] == "begin" && args.len() == 3 )
    {
        if ( !IsAlive( player ) || !player.IsTitan() || GetGameState() >= eGameState.Postmatch ) return
        float rate = args[2].tofloat()
        if ( rate < 1.0 || rate > 100.0 ) return
        player.Signal( "FDRL_MissilePodStop" )
        table state = { serial = serial, rate = rate, pod = null, anchor = null, finished = false, shot = false, available = 0, locked = 0 }
        player.s.fdrlMissilePod <- state
        thread FDRL_MissilePodAnimation( player, state )
        return
    }
    if ( !( "fdrlMissilePod" in player.s ) ) return
    table state = expect table( player.s.fdrlMissilePod )
    if ( state.serial != serial ) return
    if ( args[0] == "end" ) { state.finished = true; return }
    if ( args[0] == "ammo" && args.len() == 4 )
    {
        int available = maxint( 0, minint( args[2].tointeger(), FDRL_MISSILE_HUD_SLOTS ) )
        state.available = available
        state.locked = maxint( 0, minint( args[3].tointeger(), available ) )
        return
    }
    if ( args[0] != "shot" || state.finished || !IsValid( state.pod ) || !IsValid( state.anchor ) ) return
    entity pod = expect entity( state.pod )
    state.shot = true
    FDRL_MissilePodSequence( pod, expect entity( state.anchor ), "attack_seq" )
    pod.SetPlaybackRate( expect float( state.rate ) / 14.0 )
    pod.SetCycle( 0.0 )
    int muzzle = pod.LookupAttachment( "muzzle_flash" )
    if ( muzzle > 0 ) StartParticleEffectOnEntity( pod, GetParticleSystemIndex( $"P_wpn_muzzleflash_smr_FP" ), FX_PATTACH_POINT_FOLLOW, muzzle )
}

void function FDRL_MissilePodAnimation( entity player, table state )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    player.EndSignal( "FDRL_MissilePodStop" )
    entity cockpit = player.GetCockpit()
    if ( !IsValid( cockpit ) ) return
    cockpit.EndSignal( "OnDestroy" )
    entity viewmodel = player.GetViewModelEntity()
    if ( !IsValid( viewmodel ) ) return
    viewmodel.EndSignal( "OnDestroy" )
    state.anchor = viewmodel
    entity pod = CreateClientSidePropDynamic( player.EyePosition(), <0,0,0>, FDRL_MISSILE_POD_MODEL )
    state.pod = pod
    OnThreadEnd( void function() : ( pod, player, state )
    {
        if ( IsValid( pod ) ) pod.Destroy()
        FDRL_MissileRocketsPaint( 0, 0 )
        if ( IsValid( player ) && "fdrlMissilePod" in player.s && player.s.fdrlMissilePod == state ) delete player.s.fdrlMissilePod
    } )
    pod.RenderWithViewModels( true )
    // The pod rises and loads, as the native ordnance draw does.
    FDRL_MissilePodSequence( pod, viewmodel, "draw_seq" )
    float opened = Time() + 0.25
    bool charging = false
    while ( !state.finished || Time() < opened )
    {
        // Once open, the pod loads its rockets with the native charge animation
        // until the first rocket fires.
        if ( !charging && Time() >= opened && !state.shot ) { FDRL_MissilePodSequence( pod, viewmodel, "charge_seq" ); charging = true }
        if ( !player.IsTitan() || GetGameState() >= eGameState.Postmatch || player.ContextAction_IsActive() || player.IsPhaseShifted() || TitanCoreInUse( player ) ) return
        FDRL_MissileRocketsPaint( expect int( state.available ), expect int( state.locked ) )
        WaitFrame()
    }
    FDRL_MissileRocketsPaint( 0, 0 )
    pod.SetPlaybackRate( 1.0 )
    FDRL_MissilePodSequence( pod, viewmodel, "holster_seq" )
    wait 0.2
}

void function FDRL_MissilePodSequence( entity pod, entity viewmodel, string sequence )
{
    // Change the sequence while detached, then reattach at the native
    // viewmodel origin so the pod follows dashes and turns without delay.
    if ( IsValid( pod.GetParent() ) ) pod.ClearParent()
    if ( pod.Anim_HasSequence( sequence ) ) pod.Anim_NonScriptedPlay( sequence )
    pod.SetParent( viewmodel, "", false )
    pod.SetAttachOffsetOrigin( <0,0,0> )
    pod.SetAttachOffsetAngles( <0,0,0> )
}
#endif
