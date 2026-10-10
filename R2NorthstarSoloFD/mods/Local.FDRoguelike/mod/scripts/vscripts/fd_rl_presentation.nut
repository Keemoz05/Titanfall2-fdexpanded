untyped
global function OnWeaponPrimaryAttack_fdrl_presentation
global function OnWeaponToss_fdrl_presentation

var function OnWeaponPrimaryAttack_fdrl_presentation( entity weapon, WeaponPrimaryAttackParams attackParams )
{
    // Added powers are cast by their saved keys on the server. Mouse input must
    // not cast a second Fire Wall or end a held shield on the presentation copy.
    // Fire Wall consumes this copy's only round, preventing repeat animations.
    // Its damage callback is invoked once by the saved-power command instead.
    string name = weapon.GetWeaponClassName()
    if ( name == "mp_titanweapon_fdrl_heat_shield" || name == "mp_titanweapon_fdrl_vortex_shield" ) return 0
    if ( name == "mp_titanweapon_fdrl_flame_wall" ) return 1
    #if SERVER
    if ( !( "fdrlPresentationFired" in weapon.s ) )
    {
        weapon.s.fdrlPresentationFired <- true
        switch ( name )
        {
            case "mp_titanweapon_fdrl_stun_laser": OnWeaponPrimaryAttack_titanweapon_stun_laser( weapon, attackParams ); break
            case "mp_titanweapon_fdrl_laser_lite": OnWeaponPrimaryAttack_titanweapon_laser_lite( weapon, attackParams ); break
            case "mp_titanweapon_fdrl_arc_wave": OnWeaponPrimaryAttack_titanweapon_arc_wave( weapon, attackParams ); break
            case "mp_titanweapon_fdrl_dumbfire_rockets": OnWeaponPrimaryAttack_titanweapon_dumbfire_rockets( weapon, attackParams ); break
        }
    }
    #endif
    return 1
}

var function OnWeaponToss_fdrl_presentation( entity weapon, WeaponPrimaryAttackParams attackParams )
{
    #if SERVER
    if ( !( "fdrlPresentationFired" in weapon.s ) )
    {
        weapon.s.fdrlPresentationFired <- true
        FDRL_NativeAttack( weapon.GetWeaponOwner(), weapon, "pulse_blade" )
    }
    #endif
    return 1
}
