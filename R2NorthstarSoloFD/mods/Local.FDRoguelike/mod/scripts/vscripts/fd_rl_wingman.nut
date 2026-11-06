untyped
globalize_all_functions

// Initial tuning: 5% maximum shield/second; 25% native armor-round damage
// for ordinary firearms, +50% on valid weak spots; 0.75s slow, 5s immunity.
bool function FDRL_WingmanFirearm(string name)
{
    return ["mp_weapon_car","mp_weapon_lmg","mp_weapon_rspn101","mp_weapon_shotgun","mp_weapon_sniper",
        "mp_weapon_smr","mp_weapon_wingman_n","mp_weapon_rspn101_og","mp_weapon_lstar","mp_weapon_epg",
        "mp_weapon_alternator_smg","mp_weapon_shotgun_pistol","mp_weapon_hemlok","mp_weapon_doubletake",
        "mp_weapon_mastiff","mp_weapon_esaw","mp_weapon_hemlok_smg","mp_weapon_softball","mp_weapon_g2",
        "mp_weapon_dmr","mp_weapon_r97","mp_weapon_pulse_lmg","mp_weapon_vinson","mp_weapon_autopistol",
        "mp_weapon_semipistol","mp_weapon_defender","mp_weapon_mgl","mp_weapon_arc_launcher",
        "mp_weapon_wingman","mp_weapon_rocket_launcher"].contains(name)
}

void function FDRL_WingmanOwnMount(entity player)
{
    // Native target finding reserves the owner's Titan for cockpit embark.
    // Start its ordinary scripted rodeo only at native mount distance instead.
    if(!IsAlive(player) || player.IsTitan() || !FDRL_PilotHasAugment(player,"titanless") ||
        FDRL_IsCleanup() || player.GetParent()!=null || player.ContextAction_IsActive() ||
        player.IsPhaseShifted() || IsPlayerDisembarking(player) || "fdrlWingmanOwnRide" in player.s ||
        ("fdrlWingmanRideReady" in player.s && Time()<player.s.fdrlWingmanRideReady)) return
    entity titan=player.GetPetTitan()
    if(!IsValid(titan) || !IsAlive(titan) || DistanceSqr(player.GetOrigin(),titan.GetOrigin())>600.0*600.0 || titan.e.isHotDropping || titan.ContextAction_IsActive() ||
        !CodeCallback_IsValidRodeoTarget(player,titan)) return
    RodeoPackageStruct package=CreateRodeoPackage_PlayerToTitan(player,titan)
    if(RodeoDistanceIsTooFar(player,titan,package)) return
    entity soul=titan.GetTitanSoul()
    if(!IsValid(soul) || GetAvailableRodeoSlot(titan)!=package.rodeoSlot) return
    player.s.fdrlWingmanOwnRide <- true
    player.p.rodeoPackage=package
    titan.SetRodeoRider(package.rodeoSlot,player)
    thread FDRL_WingmanOwnRide(player,titan,soul,package)
}

void function FDRL_WingmanOwnRide(entity player,entity titan,entity soul,RodeoPackageStruct package)
{
    player.EndSignal("OnDestroy")
    OnThreadEnd(void function() : (player,titan,soul,package)
    {
        if(IsValid(titan) && titan.GetRodeoRider(package.rodeoSlot)==player)
            titan.SetRodeoRider(package.rodeoSlot,null)
        if(IsValid(player))
        {
            if("fdrlWingmanOwnRide" in player.s) delete player.s.fdrlWingmanOwnRide
            player.s.fdrlWingmanRideReady <- Time()+0.75
        }
    })
    waitthread PlayerBeginsTitanRodeo(player,package,titan)
}

void function FDRL_WingmanRodeoShields(entity player)
{
    float previous="fdrlWingmanShieldAt" in player.s?FDRL_Number(player.s.fdrlWingmanShieldAt):Time()
    player.s.fdrlWingmanShieldAt <- Time()
    entity titan=GetTitanBeingRodeoed(player)
    if(!IsValid(titan) || !IsAlive(titan) || titan.GetTeam()!=player.GetTeam()) return
    entity soul=titan.GetTitanSoul()
    if(!IsValid(soul)) return
    float elapsed=clamp(Time()-previous,0.0,0.5)
    int shield=int(soul.GetShieldHealthMax()*0.05*elapsed)
    if(shield>0) soul.SetShieldHealth(minint(soul.GetShieldHealthMax(),soul.GetShieldHealth()+shield))
}

void function FDRL_WingmanTacticalCapacity(entity weapon,array<string> mods)
{
    // Native regenerated magazines use units per activation, not raw charges.
    if(!("fdrlWingmanNativeCapacity" in weapon.s))
        weapon.s.fdrlWingmanNativeCapacity <- weapon.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)
    int baseline=expect int(weapon.s.fdrlWingmanNativeCapacity)
    if(baseline<=0 && weapon.GetWeaponClassName()!="mp_ability_grapple") return
    mods.append("fdrl_wingman_capacity")
}

void function FDRL_WingmanDamage(entity victim,var info,var context)
{
    if(!context.pilot || !context.run.titanless || !IsValid(victim) || !victim.IsTitan()) return
    entity attacker=DamageInfo_GetAttacker(info)
    if(!IsValid(attacker) || !IsEnemyTeam(attacker.GetTeam(),victim.GetTeam())) return
    int flags=DamageInfo_GetCustomDamageType(info)
    if((flags & DF_BULLET) && CritWeaponInDamageInfo(info) &&
        IsCriticalHit(attacker,victim,DamageInfo_GetHitBox(info),DamageInfo_GetDamage(info),DamageInfo_GetDamageType(info)))
        DamageInfo_ScaleDamage(info,1.5)
    if(!(flags & DF_EXPLOSION) || DamageInfo_GetDamage(info)<=0.0) return
    string source=DamageSourceIDToString(DamageInfo_GetDamageSourceIdentifier(info))
    if(!["mp_weapon_frag_grenade","mp_weapon_grenade_emp","mp_weapon_thermite_grenade","mp_weapon_satchel","mp_weapon_grenade_gravity"].contains(source)) return
    if(victim.ContextAction_IsActive() || victim.IsPhaseShifted() || victim.e.isHotDropping ||
        ("fdrlWingmanStaggerReady" in victim.s && Time()<victim.s.fdrlWingmanStaggerReady)) return
    victim.s.fdrlWingmanStaggerReady <- Time()+5.0
    StatusEffect_AddTimed(victim,eStatusEffect.move_slow,0.8,0.75,0.0)
    StatusEffect_AddTimed(victim,eStatusEffect.dodge_speed_slow,0.8,0.75,0.0)
    // TitanStagger only accepts stock Titan weapon sources and player Titans.
    // Supply the native hit reaction directly, outside committed actions/Core.
    if(!TitanCoreInUse(victim))
    {
        DamageInfo_SetFlinchDirection(info,FLINCH_DIRECTION_BACKWARDS)
        if(victim.IsPlayer()) victim.SetStaggering()
    }
}
