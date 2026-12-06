untyped

global function BetterKits_Init
global function BetterKits_Active
global function BetterKits_Has
global function BetterKits_HealthScale
global function BetterKits_AutoShieldRecovery
global function BetterKits_ThermiteDelay
global function BetterKits_MeteorDirectHit
global function BetterKits_PhaseUsed
global function BetterKits_BulwarkRadius
global function BetterKits_BulwarkRaised
global function BetterKits_BulwarkLowered
global function BetterKits_BulwarkDrain
global function BetterKits_GunShieldUp

// Better Kits: reworked Titan kits for a player's own Titans only, piloted or
// as their Auto-Titan. Enemy and Command Centre Titans keep stock kits.
// Frontier Defense only for now; BetterKits_Active is the one switch to widen.
// The kit weapon mods (bk_*) live in Local.FDRoguelike's weapon files, because
// that mod already owns those files. A weapon can use at most 31 mods; the
// Predator Cannon is full, so Lightweight Alloys lives in the native
// pas_legion_spinup mod (NPC Titans get no kits). See docs/design/FD-Better-Kits-Proposal.md.

const float BK_TICK = 0.25
const float BK_CHIP_HEALTH = 1.5           // Assault Chip: extra half health bar
const float BK_SCORCHED_EARTH_FIRE = 5.0   // Scorched Earth ground fire, seconds
const float BK_THERMITE_CUT = 1.0          // Scorched Earth: cooldown cut per direct hit
const float BK_DASH_REGEN_FALLBACK = 12.0  // Titan dash power per second if the setting is unreadable
const float BK_BULWARK_RADIUS = 150.0      // Bulwark: stock is 105; large enough to reach the feet
const float BK_BULWARK_DRAIN_TIME = 8.0    // Bulwark: a full bar lasts 8 s if nothing hits it
const float BK_PIERCE_RANGE = 600.0        // Ricochet Rounds: how far behind a target a pellet can pierce
const float BK_AI_REST = 1.0               // Assault Chip AI: seconds between forced ability uses

table bkPassives

void function BetterKits_Init()
{
    bkPassives = {
        chip = ePassives.PAS_ENHANCED_TITAN_AI,
        alloys = ePassives.PAS_LEGION_SPINUP,
        burst = ePassives.PAS_TONE_BURST,
        tracker = ePassives.PAS_TONE_WEAPON,
        ricochet = ePassives.PAS_RONIN_WEAPON,
        phase = ePassives.PAS_RONIN_AUTOSHIFT,
        fuel = ePassives.PAS_SCORCH_FIREWALL,
        scorched = ePassives.PAS_SCORCH_FLAMECORE,
        lens = ePassives.PAS_ION_WEAPON_ADS,
        bulwark = ePassives.PAS_LEGION_GUNSHIELD,
        echo = ePassives.PAS_TONE_SONAR
    }
    AddDamageCallbackSourceID( eDamageSourceId.mp_titanweapon_leadwall, BetterKits_LeadwallHit )
    AddDamageCallback( "npc_titan", BetterKits_AutoTitanHurt )
    thread BetterKits_Think()
}

bool function BetterKits_Active()
{
    return GAMETYPE == "fd"
}

// The player who owns this Titan, or null for enemy and Command Centre Titans.
entity function BetterKits_Owner( entity titan )
{
    if ( !IsValid( titan ) || !titan.IsTitan() ) return null
    if ( titan.IsPlayer() ) return titan
    entity owner = GetPetTitanOwner( titan )
    return IsValid( owner ) && owner.IsPlayer() ? owner : null
}

// Kits are read from the soul and remembered there, because Phase Reflex
// removes its own passive to stop the native doomed phase.
table function BetterKits_Kits( entity soul )
{
    if ( !( "bkKits" in soul.s ) ) soul.s.bkKits <- {}
    table kits = expect table( soul.s.bkKits )
    foreach ( name, passive in bkPassives )
        if ( !( name in kits ) && soul.passives[ passive ] ) kits[ name ] <- true
    return kits
}

bool function BetterKits_Has( entity titan, string kit )
{
    if ( !BetterKits_Active() || BetterKits_Owner( titan ) == null ) return false
    entity soul = titan.GetTitanSoul()
    return IsValid( soul ) && kit in BetterKits_Kits( soul )
}

// FD Expanded multiplies the Titan's health baseline by this once per soul.
float function BetterKits_HealthScale( entity titan )
{
    return BetterKits_Has( titan, "chip" ) ? BK_CHIP_HEALTH : 1.0
}

// FD Expanded gives this Auto-Titan the Shield Recovery effect.
bool function BetterKits_AutoShieldRecovery( entity titan )
{
    return IsValid( titan ) && titan.IsNPC() && BetterKits_Has( titan, "chip" )
}

// Scorched Earth: Flame Core ground fire lasts 5 seconds instead of 1.5.
float function BetterKits_ThermiteDelay( entity owner, float killDelay, int damageSourceId )
{
    if ( damageSourceId != eDamageSourceId.mp_titancore_flame_wave_secondary || !IsValid( owner ) || !owner.IsTitan() ) return killDelay
    return BetterKits_Has( owner, "scorched" ) ? max( killDelay, BK_SCORCHED_EARTH_FIRE ) : killDelay
}

// Phase Reflex: each phase reloads the Leadwall and readies dash, Arc Wave
// and Sword Block. Borrowed powers keep their own cooldowns.
void function BetterKits_PhaseUsed( entity player, entity weapon )
{
    if ( !IsValid( player ) || !player.IsTitan() || weapon != player.GetOffhandWeapon( OFFHAND_ANTIRODEO ) || !BetterKits_Has( player, "phase" ) ) return
    if ( player.IsPlayer() ) player.Server_SetDodgePower( 100.0 )
    foreach ( int slot in [ OFFHAND_ORDNANCE, OFFHAND_SPECIAL ] )
    {
        entity ability = player.GetOffhandWeapon( slot )
        if ( !IsValid( ability ) || ability == player.GetActiveWeapon() ) continue
        int clipMax = ability.GetWeaponPrimaryClipCountMax()
        if ( clipMax > 0 ) ability.SetWeaponPrimaryClipCountAbsolute( clipMax )
        if ( ability.IsChargeWeapon() && ability.GetWeaponChargeFraction() > 0.0 ) ability.SetWeaponChargeFractionForced( 0.0 )
    }
    foreach ( entity gun in player.GetMainWeapons() )
        if ( gun.GetWeaponClassName() == "mp_titanweapon_leadwall" ) gun.SetWeaponPrimaryClipCount( gun.GetWeaponPrimaryClipCountMax() )
}

// Scorched Earth: a Thermite Launcher shell that lands on an enemy cuts 1 second
// from Firewall, Thermal Shield, Incendiary Trap and dash. Called once per shell
// from the shell's first collision; its damage is always flagged as an explosion,
// so the hit entity is the only reliable sign of a direct hit.
void function BetterKits_MeteorDirectHit( entity projectile, entity hitEnt )
{
    if ( !IsValid( projectile ) || !IsValid( hitEnt ) || !IsAlive( hitEnt ) || !( hitEnt.IsNPC() || hitEnt.IsPlayer() ) ) return
    entity owner = projectile.GetOwner()
    if ( !IsValid( owner ) || owner == hitEnt || !owner.IsTitan() || !IsEnemyTeam( owner.GetTeam(), hitEnt.GetTeam() ) ) return
    if ( !BetterKits_Has( owner, "scorched" ) ) return
    BetterKits_CutCooldowns( owner, BK_THERMITE_CUT )
}

void function BetterKits_CutCooldowns( entity titan, float seconds )
{
    foreach ( int slot in [ OFFHAND_ORDNANCE, OFFHAND_SPECIAL, OFFHAND_ANTIRODEO ] )
    {
        entity ability = titan.GetOffhandWeapon( slot )
        if ( !IsValid( ability ) || ![ "mp_titanweapon_flame_wall", "mp_titanweapon_heat_shield", "mp_titanability_slow_trap" ].contains( ability.GetWeaponClassName() ) ) continue
        int clipMax = ability.GetWeaponPrimaryClipCountMax()
        float rate = ability.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate )
        if ( clipMax > 0 && rate > 0.0 )
            ability.SetWeaponPrimaryClipCountAbsolute( minint( clipMax, ability.GetWeaponPrimaryClipCount() + int( rate * seconds + 0.5 ) ) )
        else if ( ability.IsChargeWeapon() && ability != titan.GetActiveWeapon() )
        {
            float cooldown = ability.GetWeaponSettingFloat( eWeaponVar.charge_cooldown_time )
            if ( cooldown > 0.0 ) ability.SetWeaponChargeFractionForced( max( 0.0, ability.GetWeaponChargeFraction() - seconds / cooldown ) )
        }
    }
    if ( !titan.IsPlayer() ) return
    float regen = BK_DASH_REGEN_FALLBACK
    try
    {
        var raw = titan.GetPlayerSettingsField( "powerRegenRate" )
        if ( typeof raw == "float" ) regen = expect float( raw )
    }
    catch ( ex ) {}
    titan.Server_SetDodgePower( min( 100.0, titan.GetDodgePower() + regen * seconds ) )
}

void function BetterKits_Think()
{
    while ( true )
    {
        wait BK_TICK
        if ( !BetterKits_Active() ) continue
        foreach ( entity player in GetPlayerArray() )
        {
            entity titan = player.IsTitan() ? player : player.GetPetTitan()
            if ( !IsValid( titan ) || !IsAlive( titan ) || !titan.IsTitan() ) continue
            try { BetterKits_Apply( titan ) }
            catch ( ex ) { printt( "[BetterKits] apply failed: " + ex ) }
        }
    }
}

void function BetterKits_Apply( entity titan )
{
    entity soul = titan.GetTitanSoul()
    if ( !IsValid( soul ) || titan.ContextAction_IsActive() ) return
    table kits = BetterKits_Kits( soul )
    if ( kits.len() == 0 ) return
    // Phase Reflex no longer phases a doomed Ronin on its own.
    if ( "phase" in kits ) soul.passives[ ePassives.PAS_RONIN_AUTOSHIFT ] = false
    foreach ( entity weapon in titan.GetMainWeapons() )
    {
        string name = weapon.GetWeaponClassName()
        array<string> add = []
        array<string> remove = []
        if ( name == "mp_titanweapon_sticky_40mm" )
        {
            if ( "burst" in kits )
            {
                add.append( "bk_tone_burst" )
                remove.append( "pas_tone_burst" )
            }
            if ( "tracker" in kits ) add.append( weapon.HasMod( "fd_splasher_rounds" ) ? "bk_tone_splasher_aegis" : "bk_tone_splasher" )
        }
        else if ( name == "mp_titanweapon_leadwall" )
        {
            if ( "ricochet" in kits ) add.append( "bk_ronin_ricochet" )
        }
        else if ( name == "mp_titanweapon_particle_accelerator" )
        {
            if ( "lens" in kits )
            {
                add.append( "bk_ion_capacitors" )
                // With the split-shot Aegis rank, the 10 rounds come back instead.
                if ( !weapon.HasMod( "fd_split_shot_cost" ) ) add.append( "bk_ion_magazine" )
            }
        }
        else continue
        BetterKits_SetMods( weapon, add, remove )
    }
    BetterKits_Offhand( titan, "mp_titanweapon_flame_wall", "fuel" in kits ? "bk_scorch_firewall" : "" )
    BetterKits_Offhand( titan, "mp_titanability_slow_trap", "fuel" in kits ? "bk_scorch_trap" : "" )
    BetterKits_Offhand( titan, "mp_titanability_sonar_pulse", "echo" in kits ? "bk_tone_echo" : "" )
    entity shield = BetterKits_FindOffhand( titan, "mp_titanability_gun_shield" )
    if ( IsValid( shield ) )
    {
        if ( "bulwark" in kits ) BetterKits_BulwarkMods( shield )
        else BetterKits_SetMods( shield, [], [] )
    }
    if ( titan.IsNPC() && "chip" in kits ) BetterKits_AutoAI( titan )
}

entity function BetterKits_FindOffhand( entity titan, string className )
{
    foreach ( int slot in [ OFFHAND_ORDNANCE, OFFHAND_SPECIAL, OFFHAND_ANTIRODEO, OFFHAND_TITAN_CENTER ] )
    {
        entity weapon = titan.GetOffhandWeapon( slot )
        if ( IsValid( weapon ) && weapon.GetWeaponClassName() == className ) return weapon
    }
    return null
}

void function BetterKits_Offhand( entity titan, string className, string mod )
{
    entity weapon = BetterKits_FindOffhand( titan, className )
    if ( !IsValid( weapon ) ) return
    array<string> add = []
    if ( mod != "" ) add.append( mod )
    BetterKits_SetMods( weapon, add, [] )
}

// ---- Bulwark: the Gun Shield bar is the shield's health ----

float function BetterKits_BulwarkRadius()
{
    return BK_BULWARK_RADIUS
}

void function BetterKits_BulwarkMods( entity shield )
{
    if ( "bkBulwarkBroken" in shield.s && shield.s.bkBulwarkBroken && shield.GetWeaponPrimaryClipCount() >= shield.GetWeaponPrimaryClipCountMax() )
        shield.s.bkBulwarkBroken = false
    array<string> add = [ "bk_legion_bulwark" ]
    if ( "bkBulwarkUp" in shield.s && shield.s.bkBulwarkUp ) add.append( "bk_legion_bulwark_up" )
    if ( "bkBulwarkBroken" in shield.s && shield.s.bkBulwarkBroken ) add.append( "bk_legion_bulwark_broken" )
    BetterKits_SetMods( shield, add, [] )
}

// The shield starts with the bar's share of its full health. The drain applies it,
// because the shield's Enable input resets it to full health a moment later.
void function BetterKits_BulwarkRaised( entity titan, entity shield, entity sphere )
{
    int clipMax = shield.GetWeaponPrimaryClipCountMax()
    float frac = clipMax > 0 ? clamp( float( shield.GetWeaponPrimaryClipCount() ) / clipMax, 0.0, 1.0 ) : 1.0
    sphere.s.bkStartHealth <- max( 1.0, sphere.GetMaxHealth() * frac )
    sphere.SetHealth( expect float( sphere.s.bkStartHealth ) )
    shield.s.bkBulwarkUp <- true
    BetterKits_BulwarkMods( shield )
}

// A broken or empty shield must recharge fully. A break while dash is on
// cooldown gives the dash back.
void function BetterKits_BulwarkLowered( entity titan, entity shield, bool broken )
{
    if ( !IsValid( shield ) ) return
    shield.s.bkBulwarkUp <- false
    if ( broken )
    {
        shield.s.bkBulwarkBroken <- true
        shield.SetWeaponPrimaryClipCountAbsolute( 0 )
    }
    BetterKits_BulwarkMods( shield )
    if ( broken && IsValid( titan ) && titan.IsPlayer() && titan.IsTitan() && titan.GetDodgePower() < 100.0 )
        titan.Server_SetDodgePower( 100.0 )
}

// While up, the shield drains over time and from damage; the bar follows it.
void function BetterKits_BulwarkDrain( entity titan, entity shield, entity sphere )
{
    sphere.EndSignal( "OnDestroy" )
    shield.EndSignal( "OnDestroy" )
    float maxHealth = float( sphere.GetMaxHealth() )
    float start = "bkStartHealth" in sphere.s ? expect float( sphere.s.bkStartHealth ) : maxHealth
    bool first = true
    while ( true )
    {
        wait 0.1
        float health = float( sphere.GetHealth() )
        if ( first ) health = min( health, start )
        first = false
        health -= maxHealth * 0.1 / BK_BULWARK_DRAIN_TIME
        if ( health <= 1.0 )
        {
            shield.SetWeaponPrimaryClipCountAbsolute( 0 )
            sphere.SetHealth( 1 )
            sphere.Destroy()
            return
        }
        sphere.SetHealth( health )
        shield.SetWeaponPrimaryClipCountAbsolute( int( ceil( shield.GetWeaponPrimaryClipCountMax() * health / maxHealth ) ) )
    }
}

// Bulwark's held shield counts toward FD Expanded's one-held-shield limit.
bool function BetterKits_GunShieldUp( entity titan )
{
    entity shield = BetterKits_FindOffhand( titan, "mp_titanability_gun_shield" )
    return IsValid( shield ) && "bkBulwarkUp" in shield.s && expect bool( shield.s.bkBulwarkUp )
}

// ---- Ricochet Rounds: each pellet also hits one enemy behind its target ----

void function BetterKits_LeadwallHit( entity victim, var damageInfo )
{
    entity attacker = DamageInfo_GetAttacker( damageInfo )
    entity bolt = DamageInfo_GetInflictor( damageInfo )
    if ( !IsValid( attacker ) || !IsValid( victim ) || !IsValid( bolt ) || bolt == attacker || !bolt.IsProjectile() ) return
    if ( "bkPierced" in bolt.s ) return
    float damage = DamageInfo_GetDamage( damageInfo )
    if ( damage <= 0.0 || !attacker.IsTitan() || !BetterKits_Has( attacker, "ricochet" ) ) return
    bolt.s.bkPierced <- true
    vector dir = bolt.GetVelocity()
    if ( LengthSqr( dir ) < 1.0 ) dir = victim.GetWorldSpaceCenter() - attacker.EyePosition()
    dir = Normalize( dir )
    vector hit = DamageInfo_GetDamagePosition( damageInfo )
    entity behind = BetterKits_PierceTarget( attacker, victim, hit, dir )
    if ( !IsValid( behind ) ) return
    behind.TakeDamage( damage, attacker, bolt, { origin = hit, damageSourceId = eDamageSourceId.mp_titanweapon_leadwall, scriptType = DamageInfo_GetCustomDamageType( damageInfo ) } )
}

entity function BetterKits_PierceTarget( entity attacker, entity victim, vector hit, vector dir )
{
    entity best = null
    float bestAlong = BK_PIERCE_RANGE
    array<entity> candidates = GetNPCArrayEx( "any", TEAM_ANY, attacker.GetTeam(), hit, BK_PIERCE_RANGE )
    candidates.extend( GetPlayerArrayOfEnemies_Alive( attacker.GetTeam() ) )
    foreach ( entity guy in candidates )
    {
        if ( guy == victim || !IsAlive( guy ) || !IsEnemyTeam( attacker.GetTeam(), guy.GetTeam() ) ) continue
        vector rel = guy.GetWorldSpaceCenter() - hit
        float along = DotProduct( rel, dir )
        if ( along <= 0.0 || along >= bestAlong ) continue
        float allowance = guy.IsTitan() ? 100.0 : 40.0
        if ( Length( rel - dir * along ) > allowance ) continue
        best = guy
        bestAlong = along
    }
    return best
}

// ---- Assault Chip: smarter Legion and Monarch Auto-Titans ----

void function BetterKits_AutoTitanHurt( entity victim, var damageInfo )
{
    if ( !IsValid( victim ) || !victim.IsNPC() ) return
    entity attacker = DamageInfo_GetAttacker( damageInfo )
    if ( IsValid( attacker ) && attacker.IsTitan() && IsEnemyTeam( attacker.GetTeam(), victim.GetTeam() ) && BetterKits_Owner( victim ) != null )
        victim.s.bkTitanFireAt <- Time()
}

bool function BetterKits_AIReady( entity titan, entity weapon )
{
    if ( !IsValid( weapon ) || titan.GetActiveWeapon() == weapon ) return false
    if ( "fdrlAIDisabled" in weapon.s && weapon.s.fdrlAIDisabled ) return false
    if ( weapon.GetWeaponPrimaryClipCount() < weapon.GetWeaponSettingInt( eWeaponVar.ammo_min_to_fire ) ) return false
    return !weapon.IsChargeWeapon() || weapon.GetWeaponChargeFraction() == 0.0
}

bool function BetterKits_OnCooldown( entity weapon )
{
    if ( !IsValid( weapon ) ) return false
    if ( weapon.GetWeaponPrimaryClipCount() < weapon.GetWeaponSettingInt( eWeaponVar.ammo_min_to_fire ) ) return true
    return weapon.IsChargeWeapon() && weapon.GetWeaponChargeFraction() > 0.0
}

WeaponPrimaryAttackParams function BetterKits_AIAttack( entity titan, entity enemy )
{
    WeaponPrimaryAttackParams attack
    attack.pos = titan.EyePosition()
    attack.dir = IsValid( enemy ) ? Normalize( enemy.GetWorldSpaceCenter() - attack.pos ) : AnglesToForward( titan.GetAngles() )
    return attack
}

void function BetterKits_UseAmmo( entity weapon )
{
    if ( IsValid( weapon ) ) weapon.SetWeaponPrimaryClipCountAbsolute( maxint( 0, weapon.GetWeaponPrimaryClipCount() - weapon.GetWeaponSettingInt( eWeaponVar.ammo_per_shot ) ) )
}

// Only the player's own Assault Chip Auto-Titan. The native AI keeps all
// movement and normal ability use; this adds a few timely ability uses.
void function BetterKits_AutoAI( entity titan )
{
    if ( "bkAINext" in titan.s && Time() < titan.s.bkAINext ) return
    if ( titan.ContextAction_IsActive() || titan.GetParent() != null || titan.IsPhaseShifted() || TitanCoreInUse( titan ) ) return
    array<entity> mains = titan.GetMainWeapons()
    if ( mains.len() == 0 ) return
    entity primary = mains[0]
    entity enemy = titan.GetEnemy()
    bool enemyTitan = IsValid( enemy ) && IsAlive( enemy ) && enemy.IsTitan() && titan.CanSee( enemy )
    float dist = enemyTitan ? Distance( titan.GetOrigin(), enemy.GetOrigin() ) : 999999.0
    string type = FDRL_TitanType( titan )
    if ( type == "legion" && primary.GetWeaponClassName() == "mp_titanweapon_predator_cannon" )
    {
        bool shieldUp = primary.e.gunShieldActive
        bool powerShot = primary.HasMod( "LongRangePowerShot" ) || primary.HasMod( "CloseRangePowerShot" )
        bool underFire = "bkTitanFireAt" in titan.s && Time() - expect float( titan.s.bkTitanFireAt ) < 1.0
        entity shield = BetterKits_FindOffhand( titan, "mp_titanability_gun_shield" )
        if ( underFire && !shieldUp && !powerShot && BetterKits_AIReady( titan, shield ) )
        {
            OnWeaponNpcPrimaryAttack_gun_shield( shield, BetterKits_AIAttack( titan, enemy ) )
            if ( !shield.HasMod( "bk_legion_bulwark" ) ) shield.SetWeaponPrimaryClipCountAbsolute( 0 )
            titan.s.bkAINext <- Time() + BK_AI_REST
            return
        }
        entity power = BetterKits_FindOffhand( titan, "mp_titanability_power_shot" )
        // Power Shot cannot start while the cannon reloads or is empty.
        bool cannonReady = !primary.IsReloading() && primary.GetWeaponPrimaryClipCount() > 0
        if ( enemyTitan && dist < 3000.0 && !shieldUp && !powerShot && cannonReady && BetterKits_AIReady( titan, power ) )
        {
            OnWeaponNpcPrimaryAttack_power_shot( power, BetterKits_AIAttack( titan, enemy ) )
            if ( primary.HasMod( "LongRangePowerShot" ) || primary.HasMod( "CloseRangePowerShot" ) ) BetterKits_UseAmmo( power )
            titan.s.bkAINext <- Time() + BK_AI_REST
        }
        return
    }
    if ( type == "vanguard" )
    {
        entity rearm = BetterKits_FindOffhand( titan, "mp_titanability_rearm" )
        if ( BetterKits_AIReady( titan, rearm ) && BetterKits_OnCooldown( titan.GetOffhandWeapon( OFFHAND_RIGHT ) ) && BetterKits_OnCooldown( titan.GetOffhandWeapon( OFFHAND_LEFT ) ) )
        {
            OnWeaponNPCPrimaryAttack_titanability_rearm( rearm, BetterKits_AIAttack( titan, enemy ) )
            titan.s.bkAINext <- Time() + BK_AI_REST
            return
        }
        entity siphon = BetterKits_FindOffhand( titan, "mp_titanweapon_stun_laser" )
        entity soul = titan.GetTitanSoul()
        if ( enemyTitan && dist < 1500.0 && IsValid( soul ) && soul.GetShieldHealthMax() > 0 && soul.GetShieldHealth() < soul.GetShieldHealthMax() * 0.3 && BetterKits_AIReady( titan, siphon ) )
        {
            OnWeaponNPCPrimaryAttack_titanweapon_stun_laser( siphon, BetterKits_AIAttack( titan, enemy ) )
            BetterKits_UseAmmo( siphon )
            titan.s.bkAINext <- Time() + BK_AI_REST
        }
    }
}

// Set this weapon's bk_* mods to exactly `add`. A full magazine or charge bar
// stays full; otherwise ammo is kept and never added.
void function BetterKits_SetMods( entity weapon, array<string> add, array<string> remove )
{
    array<string> next = []
    bool changed = false
    foreach ( string mod in weapon.GetMods() )
    {
        if ( remove.contains( mod ) || ( mod.find( "bk_" ) == 0 && !add.contains( mod ) ) ) changed = true
        else next.append( mod )
    }
    foreach ( string mod in add )
    {
        if ( next.contains( mod ) ) continue
        next.append( mod )
        changed = true
    }
    if ( !changed ) return
    int oldMax = weapon.GetWeaponPrimaryClipCountMax()
    int clip = weapon.GetWeaponPrimaryClipCount()
    int reserve = weapon.GetWeaponPrimaryAmmoCount()
    bool charged = weapon.IsChargeWeapon()
    float charge = charged ? weapon.GetWeaponChargeFraction() : 0.0
    weapon.SetMods( next )
    int newMax = weapon.GetWeaponPrimaryClipCountMax()
    if ( newMax > 0 ) weapon.SetWeaponPrimaryClipCount( clip >= oldMax ? newMax : minint( clip, newMax ) )
    if ( weapon.GetWeaponPrimaryAmmoCount() != reserve ) weapon.SetWeaponPrimaryAmmoCount( reserve )
    if ( charged && weapon.GetWeaponChargeFraction() != charge ) weapon.SetWeaponChargeFractionForced( charge )
}
