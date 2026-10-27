"""Keep the native hover controller with a conditional Afterburner upgrade."""
from generate_evolution_assets import MOD, native_sources, replace, write_source


def main():
    path = 'scripts/vscripts/weapons/mp_titanability_hover.nut'
    text = native_sources([path])[path]
    text = replace(text, '\tthread AirborneThink( player, soundInfo )', '''\t// Only this hover's lock is owned here. Other Core/context locks stay intact.
    bool afterburner = player.IsPlayer() && FDRL_HasAugment(player, "afterburner")
    bool ownsDodgeLock = player.IsPlayer() && !afterburner
    entity flightSoul = player.GetTitanSoul()
    float previousDashPower = player.IsPlayer() ? player.GetDodgePower() : 0.0
    float dashUntil = 0.0
    player.EndSignal("OnDestroy")
    player.EndSignal("DisembarkingTitan")
    player.EndSignal("OnSyncedMelee")
    svGlobal.levelEnt.EndSignal("CleanUpEntitiesForRoundEnd")
\tthread AirborneThink( player, soundInfo )''')
    text = replace(text, '\t\tplayer.Server_TurnDodgeDisabledOn()', '\t\tif ( ownsDodgeLock ) player.Server_TurnDodgeDisabledOn()')
    text = replace(text, 'player.kv.airAcceleration = 540', 'player.kv.airAcceleration = afterburner ? 1080 : 540')
    text = replace(text, 'function() : ( activeFX, player, soundInfo )', 'function() : ( activeFX, player, soundInfo, ownsDodgeLock, flightSoul )')
    text = replace(text, '\t\t\t\t\tplayer.Server_TurnDodgeDisabledOff()', '\t\t\t\t\tif ( ownsDodgeLock ) player.Server_TurnDodgeDisabledOff()')
    # Do not apply hover's dash slow to the newly allowed dash. Other slows stay.
    text = replace(text, '\tStatusEffect_AddTimed( soul, eStatusEffect.dodge_speed_slow, 0.65, flightTime + fadeTime, fadeTime )', '\tif ( !afterburner ) StatusEffect_AddTimed( soul, eStatusEffect.dodge_speed_slow, 0.65, flightTime + fadeTime, fadeTime )')
    text = replace(text, '\t\tvel = LimitVelocityHorizontal( vel, horizVel + 50 )', '''        // Retain the real native dash burst, then return to normal cruise speed.
        if ( afterburner )
        {
            float dashPower = player.GetDodgePower()
            if ( dashPower < previousDashPower - 0.1 ) dashUntil = Time() + 0.3
            previousDashPower = dashPower
        }
        if ( Time() >= dashUntil ) vel = LimitVelocityHorizontal( vel, horizVel + 50 )''')
    # Native cleanup must not write hover movement onto a new Pilot/Titan body.
    text = replace(text, 'if ( player.IsPlayer() )\n\t\t\t\t{', 'if ( player.IsPlayer() && player.IsTitan() && player.GetTitanSoul() == flightSoul )\n\t\t\t\t{')
    write_source(MOD / path, text)


if __name__ == '__main__':
    main()
