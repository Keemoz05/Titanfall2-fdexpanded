untyped

global function FDRL_ExpansionInit
global function FDRL_ExpansionApply
global function FDRL_ExpansionPower
global function FDRL_PilotPower
global function FDRL_PilotApply
global function FDRL_NativeCarrier
global function FDRL_NativeAttack
global function FDRL_NativeDefense
global function FDRL_StopCarriers
global function FDRL_CycleWeapon
global function FDRL_PowerBlocked

// Trace the reported intermittent Legion rejection without changing cast rules.
void function FDRL_PowerBlocked(entity player,string id,string reason)
{
    if(!IsValidPlayer(player) || !player.IsTitan() || FDRL_TitanType(player)!="legion") return
    if("fdrlPowerLogAt" in player.s && player.s.fdrlPowerLogAt>Time()) return
    player.s.fdrlPowerLogAt <- Time()+0.5
    entity active=player.GetActiveWeapon()
    entity soul=player.GetTitanSoul()
    bool nativeCore=IsValid(soul) && IsTitanCoreFiring(player)
    bool trackedCore=IsValid(soul) && "fdrlCoreActive" in soul.s && expect bool(soul.s.fdrlCoreActive)
    print("[FDRL-POWER] Legion "+id+" blocked: "+reason+"; active="+(IsValid(active) ? active.GetWeaponClassName() : "none")+"; zoom="+player.GetZoomFrac()+"; nativeCore="+nativeCore+"; trackedCore="+trackedCore)
}

void function FDRL_ExpansionInit()
{
    AddClientCommandCallback( "fd_rl_cycle", FDRL_CycleWeapon )
    RegisterSignal( "FDRL_ReleaseShield" )
    foreach ( string name in [ "mp_titanweapon_fdrl_stun_laser", "mp_titanweapon_fdrl_laser_lite", "mp_titanweapon_fdrl_arc_wave", "mp_titanweapon_fdrl_dumbfire_rockets", "mp_weapon_fdrl_grenade_sonar", "mp_weapon_fdrl_spectre_mortar" ] ) PrecacheWeapon( name )
    foreach ( string name in [ "mp_ability_grapple", "mp_titanweapon_stun_laser", "mp_titanweapon_heat_shield", "mp_titanweapon_vortex_shield", "mp_titanweapon_fdrl_heat_shield", "mp_titanweapon_fdrl_vortex_shield", "mp_titanweapon_fdrl_flame_wall", "mp_titanability_tether_trap", "mp_titanweapon_arc_wave", "mp_titanweapon_flame_wall", "mp_titanweapon_laser_lite", "mp_titanweapon_dumbfire_rockets", "mp_titanability_laser_trip", "mp_titanweapon_xo16_vanguard", "mp_titanweapon_leadwall", "mp_weapon_grenade_sonar" ] ) PrecacheWeapon( name )
    thread FDRL_ExpansionHUD()
}

bool function FDRL_CycleWeapon( entity player, array<string> args )
{
    if ( args.len() == 1 && args[0] == "clear" )
    {
        if ( "fdrlWheelTarget" in player.s ) delete player.s.fdrlWheelTarget
        return true
    }
    bool direct = args.len()==2 && args[0]=="slot" && ["0","1","2"].contains(args[1])
    if ( !direct && (args.len() != 1 || ( args[0] != "1" && args[0] != "-1" )) ) return true
    if ( !IsValidPlayer( player ) || !IsAlive( player ) || FDRL_Run( player ) == null ) return true
    if ( player.ContextAction_IsActive() || player.GetParent() != null || player.IsPhaseShifted() || (player.IsTitan() && FDRL_CoreControlsWeapons( player )) ) return true
    array<entity> guns
    foreach ( entity weapon in player.GetMainWeapons() )
    {
        // A cast must finish before its exact displaced gun is returned and cycled.
        if ( "fdrlCarrier" in weapon.s ) return true
        // GetMainWeapons already separates the inventory from offhand slots.
        // The native offhand flag is also set on some legitimate backup guns.
        if ( ![ "mp_titanweapon_barrage_core_launcher", "mp_titanweapon_flightcore_rockets" ].contains( weapon.GetWeaponClassName() ) ) guns.append( weapon )
    }
    if ( guns.len() < (direct ? 1 : 2) ) return true
    int current = guns.find( player.GetActiveWeapon() )
    // Fast wheel steps can arrive while the native holster animation is running.
    // Advance the requested gun rather than repeatedly requesting its neighbour.
    if ( !direct && "fdrlWheelTarget" in player.s && player.s.fdrlWheelUntil > Time() )
    {
        int pending = guns.find( expect entity(player.s.fdrlWheelTarget) )
        if ( pending >= 0 ) current = pending
    }
    if ( !direct && current < 0 ) return true
    int next = direct ? args[1].tointeger() : ( current + ( args[0] == "1" ? 1 : guns.len() - 1 ) ) % guns.len()
    if ( next >= guns.len() ) return true
    player.s.fdrlWheelTarget <- guns[next]
    player.s.fdrlWheelUntil <- Time() + 2.0
    player.SetActiveWeaponByName( guns[next].GetWeaponClassName() )
    player.DeployWeapon()
    ServerToClientStringCommand( player, "fd_rl_select_gun " + guns[next].GetWeaponClassName() )
    return true
}

string function FDRL_PowerWeapon( string id )
{
    switch ( id )
    {
        case "energy_siphon": return "mp_titanweapon_fdrl_stun_laser"
        case "heat_shield": return "mp_titanweapon_fdrl_heat_shield"
        case "vortex_shield": return "mp_titanweapon_fdrl_vortex_shield"
        case "tether_trap": return "mp_titanability_tether_trap"
        case "arc_wave": return "mp_titanweapon_fdrl_arc_wave"
        case "fire_wall": return "mp_titanweapon_fdrl_flame_wall"
        case "laser_shot": return "mp_titanweapon_fdrl_laser_lite"
        case "cluster_missile": return "mp_titanweapon_fdrl_dumbfire_rockets"
        case "tripwire": return "mp_titanability_laser_trip"
    }
    return ""
}

entity function FDRL_NativeCarrier( entity owner, string name )
{
    entity weapon = CreateWeaponEntityByName( name, owner.EyePosition(), owner.GetAngles() )
    // These casts are server-command driven; prevent a disabled carrier from
    // automatically attaching to a player through its physical pickup trigger.
    weapon.AllowUse( false )
    weapon.s.fdrlCarrier <- true
    weapon.SetMods( [ "fdrl_addon" ] )
    // Players have only three main inventory slots. Keep the exact inactive gun
    // while a full inventory lends its slot to the disabled carrier.
    if ( owner.IsPlayer() && owner.GetMainWeapons().len() >= 3 )
    {
        entity inactive = owner.GetMainWeapons().top()
        if ( inactive == owner.GetActiveWeapon() ) inactive = owner.GetMainWeapons()[0]
        weapon.s.fdrlDisplaced <- owner.TakeWeapon_NoDelete( inactive.GetWeaponClassName() )
    }
    weapon.s.fdrlCarrierOwner <- owner
    owner.GiveExistingWeapon( weapon )
    return weapon
}

void function FDRL_DestroyCarrier( entity weapon, float delay )
{
    wait delay
    FDRL_RemoveCarrier( weapon )
}

void function FDRL_RemoveCarrier( entity weapon )
{
    if ( !IsValid( weapon ) ) return
    entity owner = expect entity( weapon.s.fdrlCarrierOwner )
    entity stored = "fdrlDisplaced" in weapon.s ? expect entity( weapon.s.fdrlDisplaced ) : null
    entity previous = "fdrlReturnWeapon" in weapon.s ? expect entity( weapon.s.fdrlReturnWeapon ) : null
    bool restoreActive = IsValid( owner ) && owner.GetActiveWeapon() == weapon
    if ( IsValid( owner ) ) owner.TakeWeapon_NoDelete( weapon.GetWeaponClassName() )
    weapon.Destroy()
    if ( IsValid( stored ) )
    {
        if ( IsValid( owner ) && IsAlive( owner ) ) owner.GiveExistingWeapon( stored )
        else stored.Destroy()
    }
    if ( restoreActive && IsValid( previous ) && IsAlive( owner ) && owner.GetMainWeapons().contains( previous ) )
    {
        owner.SetActiveWeaponByName( previous.GetWeaponClassName() )
        owner.DeployWeapon()
    }
}

void function FDRL_StopCarriers( entity owner )
{
    if ( "fdrlHeldShield" in owner.s ) owner.Signal( "FDRL_ReleaseShield" )
    foreach ( entity weapon in owner.GetMainWeapons() )
        if ( "fdrlCarrier" in weapon.s ) FDRL_RemoveCarrier( weapon )
}

void function FDRL_NativeAttack( entity owner, entity weapon, string id )
{
    WeaponPrimaryAttackParams attack
    attack.pos = owner.EyePosition()
    attack.dir = owner.GetPlayerOrNPCViewVector()
    switch ( id )
    {
        case "energy_siphon": OnWeaponPrimaryAttack_titanweapon_stun_laser( weapon, attack ); break
        case "tether_trap": OnWeaponPrimaryAttack_titanweapon_tether_trap( weapon, attack ); break
        case "arc_wave": OnWeaponPrimaryAttack_titanweapon_arc_wave( weapon, attack ); break
        case "fire_wall": OnWeaponPrimaryAttack_FlameWall( weapon, attack ); break
        case "laser_shot": OnWeaponPrimaryAttack_titanweapon_laser_lite( weapon, attack ); break
        case "cluster_missile": OnWeaponPrimaryAttack_titanweapon_dumbfire_rockets( weapon, attack ); break
        case "tripwire": OnWeaponPrimaryAttack_titanweapon_laser_trip( weapon, attack ); break
        case "pulse_blade":
            entity grenade = weapon.FireWeaponGrenade( attack.pos, attack.dir * 1800.0, <0,0,0>, 10.0, DF_EXPLOSION, DF_EXPLOSION, false, true, true )
            if ( IsValid( grenade ) ) Grenade_Init( grenade, weapon )
            break
    }
}

void function FDRL_ExpansionPower( entity player, string id, bool release )
{
    if ( release )
    {
        if ( ( id == "heat_shield" || id == "vortex_shield" ) && "fdrlHeldShield" in player.s && player.s.fdrlHeldShield == id ) player.Signal( "FDRL_ReleaseShield" )
        return
    }
    if ( player.ContextAction_IsActive() || player.GetParent() != null || player.IsPhaseShifted() || !IsValid( player.GetTitanSoul() ) ) { FDRL_PowerBlocked(player,id,"context/parent/phase/soul"); return }
    if ( FDRL_CoreControlsWeapons( player ) ) { FDRL_PowerBlocked(player,id,"Core weapon lock"); return }
    local build = FDRL_Run( player ).builds[FDRL_TitanType( player )]
    if ( !( "powerReady" in build ) ) build.powerReady <- {}
    if ( id in build.powerReady && build.powerReady[id] > Time() ) { FDRL_PowerBlocked(player,id,"cooldown "+(build.powerReady[id]-Time())); return }
    bool held = id == "heat_shield" || id == "vortex_shield"
    if ( "fdrlHeldShield" in player.s || IsVortexing( player ) ) { FDRL_PowerBlocked(player,id,"native/borrowed shield active"); return }
    // One borrowed carrier may lend an inventory slot at a time. A second cast
    // must wait for that exact gun to return rather than displace the carrier.
    foreach ( entity carried in player.GetMainWeapons() ) if ( "fdrlCarrier" in carried.s ) { FDRL_PowerBlocked(player,id,"carrier still present: "+carried.GetWeaponClassName()); return }
    entity active = player.GetActiveWeapon()
    if ( IsValid( active ) && active.IsWeaponOffhand() ) { FDRL_PowerBlocked(player,id,"native offhand active"); return }
    float cooldown = ( id == "arc_wave" || id == "fire_wall" || id == "laser_shot" ) ? 10.0 : 12.0
    cooldown *= 1.0 - 0.08 * expect int( build.ranks.ability )
    build.powerReady[id] <- Time() + cooldown
    if ( id == "phase_dash" )
    {
        PhaseShift( player, 0.0, 1.0 )
        SetPlayerVelocityFromInput( player, 1000.0, <0,0,200> )
        return
    }
    string name = FDRL_PowerWeapon( id )
    if ( name == "" ) return
    entity weapon = FDRL_NativeCarrier( player, name )
    if ( held )
    {
        player.s.fdrlHeldShield <- id
        thread FDRL_HeldShield( player, weapon, id, active )
    }
    else
    {
        if ( id == "fire_wall" )
        {
            thread FDRL_AnimatedFireWall( player, weapon, active )
            return
        }
        if ( id == "energy_siphon" || id == "arc_wave" || id == "laser_shot" || id == "cluster_missile" )
            thread FDRL_AnimatedAttack( player, weapon, active )
        else
        {
            FDRL_NativeAttack( player, weapon, id )
            thread FDRL_DestroyCarrier( weapon, 0.2 )
        }
    }
}

bool function FDRL_EquipPresentation( entity player, entity weapon, entity primary, string sequence )
{
    weapon.s.fdrlReturnWeapon <- primary
    // Native callbacks cast once; primary input cannot recast this carrier.
    weapon.SetWeaponPrimaryClipCount( 1 )
    weapon.AllowUse( true )
    player.SetActiveWeaponByName( weapon.GetWeaponClassName() )
    player.DeployWeapon()
    asset model = weapon.GetWeaponInfoFileKeyFieldAsset( "viewmodel" )
    float deadline = Time() + 1.0
    while ( Time() < deadline )
    {
        entity viewModel = player.GetViewModelEntity()
        if ( player.GetActiveWeapon() == weapon && IsValid( viewModel ) && viewModel.GetModelName() == model && viewModel.Anim_HasSequence( sequence ) )
        {
            // First-person playback belongs to the client, like the cockpit.
            ServerToClientStringCommand( player, "fd_rl_animation " + weapon.GetWeaponClassName() + " " + sequence )
            return true
        }
        WaitFrame()
    }
    print( "[FDRL] Borrowed native model did not deploy: " + weapon.GetWeaponClassName() )
    return false
}

void function FDRL_AnimatedFireWall( entity player, entity weapon, entity primary )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    player.EndSignal( "OnChangedPlayerClass" )
    weapon.EndSignal( "OnDestroy" )
    OnThreadEnd( void function() : ( weapon ) { if ( IsValid( weapon ) ) thread FDRL_RemoveCarrier( weapon ) } )
    if ( !FDRL_EquipPresentation( player, weapon, primary, "attack_seq" ) ) return
    FDRL_NativeAttack( player, weapon, "fire_wall" )
    float duration = player.GetViewModelEntity().GetSequenceDuration( "attack_seq" )
    wait duration + weapon.GetWeaponSettingFloat( eWeaponVar.charge_time )
}

void function FDRL_AnimatedAttack( entity player, entity weapon, entity primary )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    player.EndSignal( "OnChangedPlayerClass" )
    weapon.EndSignal( "OnDestroy" )
    OnThreadEnd( void function() : ( weapon ) { if ( IsValid( weapon ) ) thread FDRL_RemoveCarrier( weapon ) } )
    string sequence = weapon.GetWeaponClassName() == "mp_weapon_fdrl_grenade_sonar" ? "toss_seq" : "attack_seq"
    if ( !FDRL_EquipPresentation( player, weapon, primary, sequence ) ) return
    float deadline = Time() + 2.0
    while ( !( "fdrlPresentationFired" in weapon.s ) && Time() < deadline && player.GetActiveWeapon() == weapon ) WaitFrame()
    if ( !( "fdrlPresentationFired" in weapon.s ) )
    {
        print( "[FDRL] Borrowed native controller did not fire: " + weapon.GetWeaponClassName() )
        return
    }
    wait player.GetViewModelEntity().GetSequenceDuration( sequence )
}

void function FDRL_HeldShield( entity player, entity weapon, string id, entity primary )
{
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    player.EndSignal( "OnChangedPlayerClass" )
    player.EndSignal( "FDRL_ReleaseShield" )
    weapon.EndSignal( "OnDestroy" )
    OnThreadEnd( void function() : ( player, weapon, id, primary )
    {
        if ( IsValid( weapon ) )
        {
            if ( id == "vortex_shield" && IsValid( player ) && IsAlive( player ) && player.IsTitan() )
            {
                WeaponPrimaryAttackParams attack
                attack.pos = player.EyePosition()
                attack.dir = player.GetPlayerOrNPCViewVector()
                OnWeaponPrimaryAttack_titanweapon_vortex_shield( weapon, attack )
            }
            if ( id == "vortex_shield" ) OnWeaponDeactivate_titanweapon_vortex_shield( weapon )
            else OnWeaponDeactivate_titanweapon_heat_shield( weapon )
            thread FDRL_RemoveCarrier( weapon )
        }
        if ( IsValid( player ) && "fdrlHeldShield" in player.s )
        {
            delete player.s.fdrlHeldShield
            if ( IsAlive( player ) && player.IsTitan() && !player.ContextAction_IsActive() && player.GetParent() == null ) player.DeployWeapon()
        }
    } )
    // Equip the native shield viewmodel so its arm animation and muzzle_flash
    // attachment are present. Keep the native first-person particle effect.
    weapon.SetWeaponChargeFraction( 0.0 )
    if ( !FDRL_EquipPresentation( player, weapon, primary, "charge_seq" ) ) return
    if ( id == "vortex_shield" ) OnWeaponChargeBegin_titanweapon_vortex_shield( weapon )
    else OnWeaponChargeBegin_titanweapon_heat_shield( weapon )
    float until = Time() + 4.0
    player.s.fdrlHeldShieldUntil <- until
    while ( Time() < until && !FDRL_IsCleanup() && !player.IsPhaseShifted() && player.GetActiveWeapon() == weapon ) WaitFrame()
}

void function FDRL_NativeDefense( entity weapon )
{
    if ( "fdrlCarrier" in weapon.s ) return
    entity owner = weapon.GetWeaponOwner()
    if ( IsValid( owner ) && "fdrlHeldShield" in owner.s ) owner.Signal( "FDRL_ReleaseShield" )
}

void function FDRL_ExpansionApply( entity titan, var run )
{
    if ( FDRL_CoreControlsWeapons( titan ) ) return
    local build = run.builds[FDRL_TitanType( titan )]
    // A temporarily displaced backup is still owned and will return on release.
    foreach ( entity carried in titan.GetMainWeapons() ) if ( "fdrlCarrier" in carried.s ) return
    foreach ( string id, string name in { backup_xo16 = "mp_titanweapon_xo16_vanguard", backup_leadwall = "mp_titanweapon_leadwall" } )
    {
        if ( !build.augments.contains( id ) ) continue
        bool carried = false
        foreach ( entity weapon in titan.GetMainWeapons() ) if ( weapon.GetWeaponClassName() == name ) carried = true
        if ( !carried ) titan.GiveWeapon( name )
    }
}

void function FDRL_PilotApply( entity player, var run )
{
    bool owned = expect bool( run.pilotAugments.contains( "pulse_holo" ) )
    if ( owned && !( "fdrlPhaseEmbark" in player.s ) )
    {
        player.s.fdrlPhaseEmbark <- !PlayerHasPassive( player, ePassives.PAS_FAST_EMBARK )
    }
    // Native loadout replacement removes passives while this ownership marker
    // survives. Reapply the augment whenever its actual passive is missing.
    if ( owned && !PlayerHasPassive( player, ePassives.PAS_FAST_EMBARK ) )
        GivePassive( player, ePassives.PAS_FAST_EMBARK )
    if ( !owned && "fdrlPhaseEmbark" in player.s )
    {
        if ( player.s.fdrlPhaseEmbark ) TakePassive( player, ePassives.PAS_FAST_EMBARK )
        delete player.s.fdrlPhaseEmbark
    }
}

void function FDRL_PilotPower( entity player, int slot, bool release )
{
    if ( release )
    {
        if ( slot == 5 && "fdrlAddedGrapple" in player.s ) player.s.fdrlAddedGrapple = false
        return
    }
    if ( ( slot != 4 && slot != 5 ) || player.ContextAction_IsActive() || player.GetParent() != null ) return
    local run = FDRL_Run( player )
    string combo = ""
    foreach ( id in run.pilotAugments ) if ( FDRL_IsPilotCombo( id ) ) combo = expect string( id )
    if ( combo == "" ) return
    if ( !( "pilotReady" in run ) ) run.pilotReady <- {}
    if ( !( "pilotActive" in run ) ) run.pilotActive <- {}
    string slotKey = string( slot )
    if ( slotKey in run.pilotReady && run.pilotReady[slotKey] > Time() ) return
    if ( player.IsPhaseShifted() ) return
    float cooldown = 20.0
    if ( combo == "movement_demon" )
    {
        if ( slot == 4 )
        {
            if ( StatusEffect_Get( player, eStatusEffect.speed_boost ) > 0.0 ) return
            StimPlayer( player, 6.0 )
            run.pilotActive[slotKey] <- Time() + 6.0
            cooldown = 25.0
        }
        else
        {
            if ( "fdrlAddedGrapple" in player.s ) return
            thread FDRL_AddedGrapple( player )
            return
        }
    }
    if ( combo == "cloak_phase" )
    {
        if ( slot == 4 )
        {
            if ( IsCloaked( player ) ) return
            EnableCloak( player, 8.0 )
            run.pilotActive[slotKey] <- Time() + 8.0
            cooldown = 25.0
        }
        else
        {
            PhaseShift( player, 0.0, 2.0 )
            run.pilotActive[slotKey] <- Time() + 2.0
        }
    }
    if ( combo == "pulse_holo" )
    {
        if ( slot == 4 )
        {
            entity weapon = FDRL_NativeCarrier( player, "mp_weapon_fdrl_grenade_sonar" )
            thread FDRL_AnimatedAttack( player, weapon, player.GetActiveWeapon() )
            cooldown = 25.0
        }
        else
        {
            if ( !PlayerCanUseDecoy( player ) ) return
            CreateHoloPilotDecoys( player, 1 )
        }
    }
    run.pilotReady[slotKey] <- Time() + cooldown * FDRL_CooldownScale( player, true )
}

entity function FDRL_GrappleHook( entity player )
{
    // Hooks persist while idle and retain their last position after retraction.
    // A launch must move this hook; existence alone is not an active cast.
    foreach ( entity hook in GetEntArrayByClass_Expensive( "grapple_hook" ) )
        if ( hook.GetOwner() == player ) return hook
    return null
}

void function FDRL_AddedGrapple( entity player )
{
    float nativePower = player.GetSuitGrapplePower()
    entity tactical = player.GetOffhandWeapon( OFFHAND_SPECIAL )
    local run = FDRL_Run( player )
    entity carrier = null
    int carrierSlot = -1
    bool nativeGrapple = player.HasGrapple()
    // Native Grapple needs its weapon's movement settings. Lend an empty Pilot
    // offhand slot, retaining the exact normal tactical, grenades and guns.
    if ( !nativeGrapple )
    {
        foreach ( int slot in [ OFFHAND_TITAN_CENTER, OFFHAND_ANTIRODEO ] )
            if ( !IsValid( player.GetOffhandWeapon( slot ) ) ) { carrierSlot = slot; break; }
        if ( carrierSlot < 0 ) return
        player.GiveOffhandWeapon( "mp_ability_grapple", carrierSlot )
        carrier = player.GetOffhandWeapon( carrierSlot )
    }
    local cast = { issued = false, cancelled = false, powerOwned = false }
    player.s.fdrlAddedGrapple <- true
    player.EndSignal( "OnDestroy" )
    player.EndSignal( "OnDeath" )
    player.EndSignal( "OnChangedPlayerClass" )
    OnThreadEnd( void function() : ( player, nativePower, tactical, carrier, carrierSlot, cast )
    {
        if ( cast.issued && !cast.cancelled && IsValid( player ) && IsAlive( player ) )
        {
            player.SetSuitGrapplePower( 0.0 )
            player.Grapple( <0,0,1> )
        }
        if ( IsValid( carrier ) )
        {
            if ( IsValid( player ) && player.GetOffhandWeapon( carrierSlot ) == carrier ) player.TakeOffhandWeapon( carrierSlot )
            else carrier.Destroy()
        }
        if ( !IsValid( player ) ) return
        if ( "fdrlAddedGrapple" in player.s ) delete player.s.fdrlAddedGrapple
        if ( cast.powerOwned && IsAlive( player ) && !player.IsTitan() && player.GetOffhandWeapon( OFFHAND_SPECIAL ) == tactical )
            player.SetSuitGrapplePower( nativePower )
    } )
    entity hook = FDRL_GrappleHook( player )
    // Do not toggle off a normal cast that is consuming charge. Hook positions
    // also move with the owner while idle, so they cannot provide this guard.
    if ( nativeGrapple && IsValid( hook ) && hook.GetOrigin() != <0,0,0> )
    {
        wait 0.05
        if ( player.GetSuitGrapplePower() < nativePower ) return
    }
    cast.powerOwned = true
    player.SetSuitGrapplePower( 100.0 )
    if ( !player.MayGrapple() || !player.s.fdrlAddedGrapple ) return
    vector idleOrigin = IsValid( hook ) ? hook.GetOrigin() : <0,0,0>
    player.Grapple( player.GetPlayerOrNPCViewVector() )
    cast.issued = true
    float launchDeadline = Time() + 0.5
    bool launched = false
    while ( player.s.fdrlAddedGrapple && Time() < launchDeadline )
    {
        hook = FDRL_GrappleHook( player )
        if ( IsValid( hook ) && Distance( idleOrigin, hook.GetOrigin() ) > 1.0 ) { launched = true; break; }
        player.SetSuitGrapplePower( 100.0 )
        WaitFrame()
    }
    if ( launched ) run.pilotReady["5"] <- Time() + 15.0 * FDRL_CooldownScale( player, true )
    float started = Time()
    while ( launched && IsValid( hook ) && player.s.fdrlAddedGrapple && Time() < started + 8.0 && !player.ContextAction_IsActive() && !player.IsPhaseShifted() && !FDRL_IsCleanup() )
    {
        if ( Time() > started + 0.25 && Distance( hook.GetOrigin(), player.EyePosition() ) < 64.0 ) break
        player.SetSuitGrapplePower( 100.0 )
        WaitFrame()
    }
    // Empty power makes the native toggle safe even if the cast already ended.
    // Cancel explicitly, then allow retraction before restoring native charge.
    player.SetSuitGrapplePower( 0.0 )
    player.Grapple( <0,0,1> )
    cast.cancelled = true
    wait 0.75
}

void function FDRL_ExpansionHUD()
{
    while ( true )
    {
        foreach ( entity player in GetPlayerArray() )
        {
            if ( !IsAlive( player ) ) continue
            local run = FDRL_Run( player )
            if ( run == null ) continue
            string text = ""
            if ( player.IsTitan() && !run.titanless )
            {
                text = FDPowers_HUDText( player )
                if ( text != "" ) text += "\n"
                local build = run.builds[FDRL_TitanType( player )]
                if ( build.encoreReady ) text += "Core: ENCORE READY\n"
                foreach ( id, key in build.abilityKeys )
                {
                    if ( !build.augments.contains( id ) ) continue
                    if ( id == "ion_flight" || id == "legion_wall" ) continue
                    float remaining = "powerReady" in build && id in build.powerReady ? max( 0.0, expect float( build.powerReady[id] ) - Time() ) : 0.0
                    string status = remaining > 0 ? string( int( ceil( remaining ) ) ) + "s" : "READY"
                    if ( "fdrlHeldShield" in player.s && player.s.fdrlHeldShield == id ) status = "ACTIVE"
                    text += FDRL_KeyLabel( expect int( key ) ) + " " + FDRL_Name( id ) + ": " + status + "\n"
                }
                if ( FDRL_CategoryStep( build, "Core" ) >= 2 )
                    text += "Core charge: " + int( player.GetTitanSoul().GetNextCoreChargeAvailable() * 100 ) + "%\n"
            }
            if ( !player.IsTitan() ) foreach ( id in run.pilotAugments )
            {
                if ( !FDRL_IsPilotCombo( id ) ) continue
                array<string> names = id == "movement_demon" ? [ "Stim", "Grapple" ] : id == "cloak_phase" ? [ "Cloak", "Phase Shift" ] : [ "Pulse Blade", "Holo Pilot" ]
                for ( int slot = 4; slot <= 5; slot++ )
                {
                    string slotKey = string( slot )
                    float remaining = "pilotReady" in run && slotKey in run.pilotReady ? max( 0.0, expect float( run.pilotReady[slotKey] ) - Time() ) : 0.0
                    bool active = "pilotActive" in run && slotKey in run.pilotActive && run.pilotActive[slotKey] > Time()
                    if ( id == "movement_demon" && slot == 4 ) active = active && StatusEffect_Get( player, eStatusEffect.speed_boost ) > 0.0
                    if ( id == "movement_demon" && slot == 5 ) active = "fdrlAddedGrapple" in player.s
                    if ( id == "cloak_phase" && slot == 4 ) active = IsCloaked( player )
                    if ( id == "cloak_phase" && slot == 5 ) active = player.IsPhaseShifted()
                    if ( id == "pulse_holo" && slot == 5 ) active = GetDecoyActiveCountForPlayer( player ) > 0
                    text += slot + " " + names[slot - 4] + ": " + ( active ? "ACTIVE" : remaining > 0 ? string( int( ceil( remaining ) ) ) + "s" : "READY" ) + "\n"
                }
            }
            if ( text != "" ) SendHudMessage( player, text, 0.03, 0.42, 110, 225, 255, 255, 0.0, 0.6, 0.0 )
        }
        wait 0.5
    }
}
