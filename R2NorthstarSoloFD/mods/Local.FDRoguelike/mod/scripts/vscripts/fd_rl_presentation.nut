untyped
global function OnWeaponPrimaryAttack_fdrl_presentation
global function OnWeaponToss_fdrl_presentation

var function OnWeaponPrimaryAttack_fdrl_presentation( entity weapon, WeaponPrimaryAttackParams attackParams )
{
    // The saved key equips one borrowed copy. Its native fire controller casts
    // once; its one round prevents a second attack from mouse input. Shields
    // keep their held sphere, and Pulse Blade fires only from its toss event.
    string name = weapon.GetWeaponClassName()
    if ( name == "mp_weapon_fdrl_grenade_sonar" ) return 0
    if ( name == "mp_titanweapon_fdrl_heat_shield" || name == "mp_titanweapon_fdrl_vortex_shield" ) return 0
    // Native prediction supplies the first-person beam, muzzle and screen FX.
    // Each carrier lives for one cast, so latch independently in both realms.
    if ( !( "fdrlPresentationFired" in weapon.s ) )
    {
        weapon.s.fdrlPresentationFired <- true
        switch ( name )
        {
            case "mp_titanweapon_fdrl_stun_laser": OnWeaponPrimaryAttack_titanweapon_stun_laser( weapon, attackParams ); break
            case "mp_titanweapon_fdrl_laser_lite": OnWeaponPrimaryAttack_titanweapon_laser_lite( weapon, attackParams ); break
            case "mp_titanweapon_fdrl_arc_wave": OnWeaponPrimaryAttack_titanweapon_arc_wave( weapon, attackParams ); break
            case "mp_titanweapon_fdrl_dumbfire_rockets": OnWeaponPrimaryAttack_titanweapon_dumbfire_rockets( weapon, attackParams ); break
            case "mp_titanweapon_fdrl_flame_wall": OnWeaponPrimaryAttack_FlameWall( weapon, attackParams ); break
        }
    }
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
