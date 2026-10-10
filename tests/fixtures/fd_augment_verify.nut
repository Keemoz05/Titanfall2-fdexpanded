untyped
global function FDSelectionVerify_Init
global function FDSelectionCheck

void function FDSelectionVerify_Init()
{
    AddCallback_EntitiesDidLoad( FDSelectionVerify_Loaded )
}

void function FDSelectionVerify_Loaded()
{
    thread FDSelectionVerify_Run()
}

void function FDSelectionVerify_Run()
{
    print( "[FDSELECT-VERIFY] BEGIN" )
    FDRL_AugmentTest()
    FDRL_UIVerify()
    FDRL_TestSelectionModel()
    array<entity> points = GetEntArrayByClass_Expensive( "info_spawnpoint_titan" )
    if ( !points.len() ) points = GetEntArrayByClass_Expensive( "info_spawnpoint_titan_start" )
    FDSelectionCheck( points.len() > 0, "Fixture Titan spawnpoint" )
    array<string> nativeTypes = [ "ion", "scorch", "northstar", "ronin", "tone", "legion", "vanguard" ]
    foreach ( string type in nativeTypes )
    {
        string preset = FDTitanGuard_Preset( type )
        entity titan = CreateNPCTitan( preset, TEAM_MILITIA, points[0].GetOrigin(), points[0].GetAngles() )
        SetSpawnOption_AISettings( titan, "npc_" + preset )
        titan.ai.titanSpawnLoadout.setFile = preset
        OverwriteLoadoutWithDefaultsForSetFile( titan.ai.titanSpawnLoadout )
        DispatchSpawn( titan )
        titan.ClearBossPlayer()
        titan.GetTitanSoul().capturable = false
        FDSelectionCheck( IsAlive( titan ) && GetTitanCharacterName( titan ) == type && titan.GetTeam() == TEAM_MILITIA && !IsValid( titan.GetBossPlayer() ) && !titan.GetTitanSoul().capturable, "Correct ownerless defender " + type )
        FDSelectionCheck( titan.GetMainWeapons().len() > 0, "Defender weapon " + type )
        print( "[FDSELECT-VERIFY] PASS defender=" + type + " health=" + titan.GetHealth() + " weapon=" + titan.GetMainWeapons()[0].GetWeaponClassName() )
        FDSelectionAugmentNative( titan )
        titan.Destroy()
    }
    foreach ( string type in [ "#DEFAULT_TITAN_1", "#DEFAULT_TITAN_6" ] )
    {
        frameworkPersistentTitanLoadout entry = FDFW_DefaultLoadout( type )
        table values = TitanLoadoutDefToTable( entry.loadout )
        foreach ( string key, bool functionref( string value, string property, TitanLoadoutDef acceptedLoadout ) valid in GetModdedTitanData( type ).derivedData.PersistentValuesValidation )
        {
            if ( key in entry.additionalVars ) FDSelectionCheck( valid( string( entry.additionalVars[key] ), key, entry.loadout ), "Default custom variable passes server selection validation: " + key )
            else if ( key in values ) FDSelectionCheck( valid( string( values[key] ), key, entry.loadout ), "Default custom field passes server selection validation: " + key )
        }
        entry.fileName = type == "#DEFAULT_TITAN_1" ? "T_LOADOUT_0.json" : "T_LOADOUT_1.json"
        table snapshot = FDFW_Snapshot( entry )
        FDSelectionCheck( FDFW_ValidSnapshot( snapshot ), "Custom Titan snapshot validates: " + type )
        frameworkPersistentTitanLoadout restored = FDFW_FromSnapshot( DecodeJSON( EncodeJSON( snapshot ), true ) )
        FDSelectionCheck( restored.loadout.primary == entry.loadout.primary && restored.loadout.titanClass == type && restored.loadout.passive2 == entry.loadout.passive2, "Custom loadout JSON round trip" )
        TitanLoadoutDef loadout = restored.loadout
        string primary = loadout.primary
        OverwriteLoadoutWithDefaultsForSetFile( loadout )
        FDSelectionCheck( loadout.primary == primary, "Native refresh preserves explicit custom weapons" )
        entity titan = CreateNPCTitan( loadout.setFile, TEAM_MILITIA, points[0].GetOrigin(), points[0].GetAngles() )
        SetSpawnOption_AISettings( titan, "npc_" + FDTitanGuard_Preset( GetModdedTitanClassForMods( type ) ) )
        titan.ai.titanSpawnLoadout = loadout
        DispatchSpawn( titan )
        FDSelectionCheck( IsAlive( titan ) && FDRL_TitanType( titan ) == FDFW_Type( type ), "Living Titan uses its custom soul build" )
        entity weapon = titan.GetMainWeapons()[0]
        FDSelectionCheck( weapon.GetWeaponClassName() == loadout.primary, "Custom primary equipped" )
        float reload = weapon.GetWeaponSettingFloat( eWeaponVar.reload_time )
        weapon.SetMods( [ "fdrl_reload_10" ] )
        FDSelectionCheck( fabs( weapon.GetWeaponSettingFloat( eWeaponVar.reload_time ) - reload / 3.0 ) < 0.01, "Custom maximum reload rank" )
        weapon.SetMods( [] )
        foreach ( int slot in [ OFFHAND_SPECIAL, OFFHAND_ORDNANCE, OFFHAND_ANTIRODEO ] )
        {
            entity offhand = titan.GetOffhandWeapon( slot )
            FDSelectionCheck( IsValid( offhand ), "Custom ability slot equipped" )
            float rate = offhand.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate )
            float cooldown = offhand.GetWeaponSettingFloat( eWeaponVar.charge_cooldown_time )
            array<string> mods = offhand.GetMods()
            mods.append( "fdrl_cd_titan_10" )
            offhand.SetMods( mods )
            FDSelectionCheck( fabs( offhand.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate ) - rate * 2.0 ) < 0.01, "Custom ability maximum refill rate" )
            FDSelectionCheck( fabs( offhand.GetWeaponSettingFloat( eWeaponVar.charge_cooldown_time ) - cooldown * 0.5 ) < 0.01, "Custom ability maximum cooldown" )
        }
        FDSelectionCheck( FD_GetUpgradesForTitanClass( type ).len() == 7, "Seven registered Aegis upgrades" )
        FDRL_TestSelectionStats( titan )
        print( "[FDSELECT-VERIFY] PASS custom=" + FDFW_Type( type ) + " weapon=" + loadout.primary + " core=" + loadout.coreAbility + " snapshot/reload/three cooldown slots/Aegis registry" )
        FDSelectionAugmentNative( titan )
        titan.Destroy()
    }
    FDSelectionCheck( GetPlayerArray().len() == 0, "No AI pilots or player slots" )
    print( "[FDSELECT-VERIFY] FINISHED" )
}

void function FDSelectionCheck( var condition, string message )
{
    if ( !condition ) throw message
}

void function FDSelectionAugmentNative( entity titan )
{
    entity soul = titan.GetTitanSoul()
    entity defensive = titan.GetOffhandWeapon( OFFHAND_SPECIAL )
    bool nativeTone = FDRL_TitanType( titan ) == "tone"
    if ( nativeTone ) defensive.SetWeaponPrimaryClipCount( 0 )
    array<entity> wallsBefore = GetEntArrayByClass_Expensive( "vortex_sphere" )
    CreateParticleWallForOwnerFromDirection( titan, 6.0, <1,0,0> )
    array<entity> newWalls
    foreach ( entity wall in GetEntArrayByClass_Expensive( "vortex_sphere" ) )
        if ( !wallsBefore.contains( wall ) ) newWalls.append( wall )
    FDSelectionCheck( newWalls.len() == 1 && newWalls[0].GetHealth() == SHIELD_WALL_HEALTH, "Native wall created with normal health" )
    FDSelectionCheck( titan.GetOffhandWeapon( OFFHAND_SPECIAL ) == defensive, "Native defensive ability retained after added wall" )
    if ( nativeTone )
    {
        FDSelectionCheck( defensive.GetWeaponClassName() == "mp_titanability_particle_wall" && defensive.GetWeaponPrimaryClipCount() == 0, "Added Wall deploys while native Wall is unready, without refilling its ammo" )
        print( "[FDAUG-VERIFY] PASS Tone duplicate Wall: native ability unready; added wall creates; native ammo untouched" )
    }
    foreach ( entity wall in newWalls ) wall.Destroy()
    soul.SetShieldHealth( 100 )
    int repaired = FDPowers_RepairShield( titan )
    FDSelectionCheck( repaired == int( soul.GetShieldHealthMax() * 0.1 ), "Native Field Repair restores ten percent" )
    soul.SetShieldHealth( soul.GetShieldHealthMax() )
    FDSelectionCheck( FDPowers_RepairShield( titan ) == 0, "Native Field Repair caps at maximum" )
    // The runner injects a fixture-only ownership resolver for ownerless NPCs. All native
    // damage callbacks, production Gate/Reserve logic and doom handling remain unchanged.
    table builds
    table run = { builds = builds }
    table build = { augments = [ "shield_gate" ], reserveUsed = false, reserveLifetime = 0 }
    builds[FDRL_TitanType( titan )] <- build
    titan.s.fdrlFixtureRun <- run
    FDRL_AttachLifetime( titan, build )
    titan.SetHealth( 5000 )
    soul.SetShieldHealth( 100 )
    soul.s.fdrlGateArmed <- true
    titan.TakeDamage( 500, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_xo16_vanguard } )
    FDSelectionCheck( soul.GetShieldHealth() == 0 && titan.GetHealth() == 4920, "Gate reduces break-hit health overflow by eighty percent" )
    titan.TakeDamage( 500, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_xo16_vanguard } )
    FDSelectionCheck( titan.GetHealth() == 4820, "Gate reduces subsequent active-window hits once" )
    soul.s.fdrlGateUntil = Time() - 1.0
    titan.TakeDamage( 500, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_xo16_vanguard } )
    FDSelectionCheck( titan.GetHealth() == 4320, "Gate stops reducing damage after expiry" )
    build.augments = [ "emergency_reserve", "emergency_thrusters" ]
    titan.SetHealth( 1000 )
    titan.TakeDamage( 1500, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_xo16_vanguard } )
    FDSelectionCheck( build.reserveUsed && titan.GetHealth() == int( titan.GetMaxHealth() * 0.1 ) && !GetDoomedState( titan ), "Native damage hook intercepts doom and leaves ten percent" )
    FDSelectionCheck( !( "fdrlThrustersTriggered" in soul.s ), "Prevented doom does not trigger Thrusters" )
    titan.TakeDamage( titan.GetHealth() + 500, svGlobal.worldspawn, svGlobal.worldspawn, { damageSourceId = eDamageSourceId.mp_titanweapon_xo16_vanguard } )
    FDSelectionCheck( "fdrlThrustersTriggered" in soul.s && StatusEffect_Get( soul, eStatusEffect.speed_boost ) >= 0.49, "Native doom callback applies fifty-percent Thrusters" )
    print( "[FDAUG-VERIFY] PASS native " + FDRL_TitanType( titan ) + ": Wall/native defensive retained; Repair; Gate 80%/expiry; Reserve before doom; Thrusters on doom" )
}
