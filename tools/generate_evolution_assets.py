"""Generate local native-script hooks and weapon modifiers for Titan evolutions."""
from pathlib import Path
import io
import re
import subprocess
import tarfile

ROOT = Path(__file__).resolve().parents[1]
MOD = ROOT / 'R2NorthstarSoloFD/mods/Local.FDRoguelike/mod'
SCRIPTS = MOD / 'scripts'

def replace(text, before, after, count=1):
    if text.count(before) != count:
        raise RuntimeError(f'Native evolution hook changed: {before[:100]!r}')
    return text.replace(before, after)

def write_source(path, text):
    temporary = path.with_name(path.name + '.evolution-tmp')
    temporary.write_text(text, encoding='utf-8', newline='\n')
    temporary.replace(path)

def native_sources(paths):
    command = [str(ROOT / '.fd-preparation/tools/tf2-vpk2tar.exe'), '--exclude', '*']
    for path in paths:
        command += ['--include', '/' + path]
    command += [str(ROOT / 'vpk/englishclient_mp_common.bsp.pak000_dir.vpk')]
    result = subprocess.run(command, check=True, capture_output=True)
    with tarfile.open(fileobj=io.BytesIO(result.stdout)) as archive:
        sources = {item.name: archive.extractfile(item).read().decode('utf-8-sig').replace('\r\n', '\n') for item in archive if item.isfile()}
    if set(sources) != set(paths):
        raise RuntimeError('Missing native evolution sources: ' + str(set(paths) - set(sources)))
    return sources

def main():
    names = ['mp_titanweapon_predator_cannon.nut', 'mp_titanweapon_laser_lite.nut',
             'mp_titanweapon_arc_wave.nut', 'mp_titanability_phase_dash.nut',
             'mp_titanability_ammo_swap.nut', 'mp_titanability_laser_trip.nut',
             'mp_titanweapon_meteor.nut', 'mp_titancore_salvo_core.nut',
             'mp_titanweapon_tracker_rockets.nut', 'mp_titanweapon_flightcore_rockets.nut', 'mp_titanweapon_sniper.nut']
    paths = ['scripts/vscripts/weapons/' + name for name in names] + ['scripts/vscripts/melee/sh_melee_titan.gnut', 'scripts/weapons/mp_titancore_salvo_core.txt']
    sources = native_sources(paths)
    for path in paths:
        text = sources[path]
        if path.endswith('mp_titanweapon_predator_cannon.nut'):
            text = replace(text, 'var function OnWeaponPrimaryAttack_titanweapon_predator_cannon(', 'var function FDRL_EvolutionPredatorNative(')
            # Native NPC firing already calls the primary callback below and
            # intentionally returns null. Keep it intact; do not count it twice.
            text = replace(text, '\tbool hasLongRangePowerShot = weapon.HasMod( "LongRangePowerShot" )', '''\tif ( weapon.HasMod("fd_evo_shotgun") && !weapon.HasMod("LongRangePowerShot") && !weapon.HasMod("CloseRangePowerShot") )
    {
        if ( weapon.GetWeaponPrimaryClipCount()<35 && !weapon.HasMod("Smart_Core") ) return 0
        #if SERVER
            if(owner.IsPlayer()) owner.Anim_PlayGesture("ACT_SCRIPT_CUSTOM_ATTACK2",0.2,0.2,-1.0)
        #endif
        ShotgunBlast(weapon,attackParams.pos,attackParams.dir,16,DF_GIB | DF_EXPLOSION | DF_KNOCK_BACK,1.0,10.0)
        weapon.EmitWeaponSound_1p3p("Weapon_Predator_Powershot_ShortRange_1P","Weapon_Predator_Powershot_ShortRange_3P")
        return 35
    }
\tbool hasLongRangePowerShot = weapon.HasMod( "LongRangePowerShot" )''')
            text += '''
var function OnWeaponPrimaryAttack_titanweapon_predator_cannon(entity weapon,WeaponPrimaryAttackParams attack)
{
    var fired=FDRL_EvolutionPredatorNative(weapon,attack)
    #if SERVER
        if(fired>0) FDRL_EvolutionLegionFired(weapon)
    #endif
    return fired
}
'''
        elif path.endswith('mp_titanweapon_sniper.nut'):
            # Scale after the native charged-shot damage has been added.
            text = replace(text, '\tOnHit_TitanWeaponSniper_Internal( victim, damageInfo )', '\tOnHit_TitanWeaponSniper_Internal( victim, damageInfo )\n\tFDRL_EvolutionRailgunDamage(victim,damageInfo)')
        elif path.endswith('mp_titanweapon_laser_lite.nut'):
            text = replace(text, '\tShotgunBlast( weapon, attackParams.pos, attackParams.dir, 1,', '''    #if SERVER
        weapon.s.fdEvoLaserSerial <- ("fdEvoLaserSerial" in weapon.s ? weapon.s.fdEvoLaserSerial : 0)+1
    #endif
\tShotgunBlast( weapon, attackParams.pos, attackParams.dir, 1,''')
        elif path.endswith('mp_titanweapon_arc_wave.nut'):
            text = replace(text, 'void function OnWeaponDeactivate_titanweapon_arcwave( entity weapon )\n{', '''void function OnWeaponDeactivate_titanweapon_arcwave( entity weapon )
{
    #if SERVER
        if(weapon.GetWeaponClassName()=="mp_titanweapon_arc_wave") thread FDRL_RoninArcReturn(weapon.GetWeaponOwner())
    #endif''')
            text = replace(text, '\t\tentity owner = weapon.GetWeaponOwner()\n', '''\t\tentity owner = weapon.GetWeaponOwner()
        #if SERVER
            if("fdEvoSwordWave" in weapon.s) FDRL_EvolutionTagCore(projectile,owner)
        #endif
''')
        elif path.endswith('mp_titanability_phase_dash.nut'):
            text = replace(text, '\t\t\t\t\tthread PhaseDash( weapon, player )', '\t\t\t\t\tthread PhaseDash( weapon, player )\n                    FDRL_EvolutionPhase(player)')
        elif path.endswith('mp_titanability_ammo_swap.nut'):
            text = replace(text, '\tweaponOwner.e.ammoSwapPlaying = true', '''    #if SERVER
        FDRL_EvolutionModeSwitch(weaponOwner)
    #endif
\tweaponOwner.e.ammoSwapPlaying = true''')
        elif path.endswith('mp_titanability_laser_trip.nut'):
            text = replace(text, 'var function OnWeaponPrimaryAttack_titanweapon_laser_trip( entity weapon, WeaponPrimaryAttackParams attackParams )\n{', '''var function OnWeaponPrimaryAttack_titanweapon_laser_trip( entity weapon, WeaponPrimaryAttackParams attackParams )
{
    #if SERVER
        if(FDRL_EvolutionHas(weapon.GetWeaponOwner(),"permanent_tripwire")) return FDRL_EvolutionTripCast(weapon,attackParams)
    #else
        if(weapon.HasMod("fd_evo_tripwire")) return weapon.GetWeaponSettingInt(eWeaponVar.ammo_min_to_fire)
    #endif''')
        elif path.endswith('mp_titanweapon_meteor.nut'):
            text = replace(text, 'void function Scorch_SelfDamageReduction( entity target, var damageInfo )\n{', '''void function Scorch_SelfDamageReduction( entity target, var damageInfo )
{
    if(FDRL_EvolutionOwnThermite(target,damageInfo)) return''')
        elif path.endswith('mp_titancore_salvo_core.nut'):
            text = replace(text, '\t\t\tmissile.InitMissileForRandomDriftFromWeaponSettings( attackPos, attackDir )', '''\t\t\tmissile.InitMissileForRandomDriftFromWeaponSettings( attackPos, attackDir )
            #if SERVER
                if(weapon.HasMod("fd_evo_salvo")) missile.kv.modelscale=1.5
            #endif''')
        elif path.endswith('mp_titanweapon_tracker_rockets.nut'):
            text = replace(text, 'var function OnWeaponPrimaryAttack_titanweapon_tracker_rockets( entity weapon, WeaponPrimaryAttackParams attackParams )\n{', '''var function OnWeaponPrimaryAttack_titanweapon_tracker_rockets( entity weapon, WeaponPrimaryAttackParams attackParams )
{
    if(weapon.HasMod("fd_evo_tone"))
    {
        // Instant offhands do not pass through the native switch guard.
        if(!OnWeaponAttemptOffhandSwitch_titanweapon_tracker_rockets(weapon)) return 0
        #if SERVER
            return FDRL_EvolutionToneAttack(weapon,attackParams)
        #else
            // The server consumes one fresh ordnance press. Native lock/burst
            // continuation callbacks must not predict another ammo payment.
            return 0
        #endif
    }''')
        elif path.endswith('mp_titanweapon_flightcore_rockets.nut'):
            text = replace(text, '\t\tmissile.SetOwner( owner )', '\t\tmissile.SetOwner( owner )\n        FDRL_EvolutionFlightLaunched(missile,owner)')
        elif path.endswith('melee/sh_melee_titan.gnut'):
            text = replace(text, '\tplayer.PlayerMelee_StartAttack( attackState )', '''\tplayer.PlayerMelee_StartAttack( attackState )
    #if SERVER
        FDRL_EvolutionSword(player)
    #endif''')
            text = replace(text, 'void function TitanMeleeAttack( entity titan )\n{\n\tif ( !IsValid( titan ) )\n\t\treturn', '''void function TitanMeleeAttack( entity titan )
{
	if ( !IsValid( titan ) )
		return

    #if SERVER
        FDRL_EvolutionSwordCut(titan)
    #endif''')
        elif path.endswith('mp_titancore_salvo_core.txt'):
            text = replace(text, '\tMods\n\t{', '''    "OnProjectileCollision" "FDRL_EvolutionSalvoCollision"
\tMods
\t{''')
        output = MOD / path
        output.parent.mkdir(parents=True, exist_ok=True)
        if output.suffix in {'.nut', '.gnut'}:
            text = 'untyped\n' + re.sub(r'(?m)^[ \t]*untyped[ \t]*\n', '', text)
        write_source(output, text)

    definitions = {
        'mp_titanweapon_predator_cannon.txt': '''fd_evo_shotgun
{
// Match close-range Power Shot's base damage and retain the repeat-fire timing.
"fire_rate" "3.333333"
"anim_alt_idleAttack" "1"
"fire_rumble" "rumble_titan_leadwall"
"fx_muzzle_flash_view" "P_muzzleflash_predator_PS_FP"
"fx_muzzle_flash_world" "P_muzzleflash_predator_PS"
"damage_near_value" "200"
"damage_far_value" "50"
"damage_near_value_titanarmor" "2000"
"damage_far_value_titanarmor" "2000"
"damage_near_distance" "800"
"damage_far_distance" "1600"
"charge_time" "0.2"
"charge_cooldown_time" "0.0"
"charge_cooldown_delay" "0.0"
"charge_end_forces_fire" "1"
"charge_require_input" "1"
"spread_stand_ads" "16.0"
"spread_crouch_ads" "16.0"
"spread_air_ads" "16.0"
}
fd_evo_shotgun_cost
{
"ammo_per_shot" "35"
"ammo_min_to_fire" "35"
}
''',
        'mp_titanweapon_sticky_40mm.txt': 'fd_evo_tone\n{\n"fire_rate" "*1.5"\n}\n',
        # Scorch Evolution Napalm Launcher: bigger impact blast (players only, set by script).
        'mp_titanweapon_meteor.txt': '''fd_evo_napalm
{
"explosion_damage" "150"
"explosion_damage_heavy_armor" "600"
"explosion_inner_radius" "150"
"explosionradius" "450"
}
''',
        'mp_titanweapon_tracker_rockets.txt': '''fd_evo_tone
{
"fire_mode" "offhand_instant"
"fire_rate" "*1.5"
"smart_ammo_always_do_burst" "0"
}
''',
        'mp_titanability_laser_trip.txt': 'fd_evo_tripwire\n{\n}\n',
        'mp_titancore_salvo_core.txt': '''fd_evo_salvo
{
"damage_near_value" "*1.5"
"damage_far_value" "*1.5"
"damage_near_value_titanarmor" "*1.5"
"damage_far_value_titanarmor" "*1.5"
"explosion_damage" "*1.5"
"explosion_damage_heavy_armor" "*1.5"
"explosion_inner_radius" "*1.5"
"explosionradius" "*1.5"
}
'''}
    for name, definition in definitions.items():
        output = SCRIPTS / 'weapons' / name
        text = output.read_text(encoding='utf-8-sig')
        text = re.sub(r'\n// FD evolutions BEGIN.*?// FD evolutions END\n', '', text, flags=re.S)
        match = re.search(r'\bMods\s*\{', text)
        if not match: raise RuntimeError('No native Mods block: ' + name)
        text = text[:match.end()] + '\n// FD evolutions BEGIN\n' + definition + '// FD evolutions END\n' + text[match.end():]
        write_source(output, text)
    flight = SCRIPTS / 'weapons/mp_titanweapon_flightcore_rockets.txt'
    text = flight.read_text(encoding='utf-8-sig')
    if 'FDRL_EvolutionFlightCollision' not in text:
        text = text.replace('WeaponData\n{', 'WeaponData\n{\n"OnProjectileCollision" "FDRL_EvolutionFlightCollision"', 1)
    write_source(flight, text)
    print('Generated native evolution hooks and conditional weapon modifiers')

if __name__ == '__main__':
    main()
