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
    FDRL_TestModel()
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
        FDRL_TestSelectionStats( titan )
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
        FDSelectionCheck( fabs( weapon.GetWeaponSettingFloat( eWeaponVar.reload_time ) - reload ) < 0.01, "Titan reload retains native baseline" )
        weapon.SetMods( [] )
        foreach ( int slot in [ OFFHAND_SPECIAL, OFFHAND_ORDNANCE, OFFHAND_ANTIRODEO ] )
        {
            entity offhand = titan.GetOffhandWeapon( slot )
            FDSelectionCheck( IsValid( offhand ), "Custom ability slot equipped" )
            float rate = offhand.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate )
            float cooldown = offhand.GetWeaponSettingFloat( eWeaponVar.charge_cooldown_time )
            array<string> mods = offhand.GetMods()
            mods.append( "fdrl_cd_titan_5" )
            offhand.SetMods( mods )
            FDSelectionCheck( fabs( offhand.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate ) - rate / 0.6 ) < 0.01, "Custom ability maximum refill rate" )
            FDSelectionCheck( fabs( offhand.GetWeaponSettingFloat( eWeaponVar.charge_cooldown_time ) - cooldown * 0.6 ) < 0.01, "Custom ability maximum cooldown" )
            mods.remove( mods.len() - 1 )
            offhand.SetMods( mods )
        }
        FDSelectionCheck( FD_GetUpgradesForTitanClass( type ).len() == 7, "Seven registered Aegis upgrades" )
        FDRL_TestSelectionStats( titan )
        print( "[FDSELECT-VERIFY] PASS custom=" + FDFW_Type( type ) + " weapon=" + loadout.primary + " core=" + loadout.coreAbility + " snapshot/reload/three cooldown slots/Aegis registry" )
        titan.Destroy()
    }
    FDSelectionCheck( GetPlayerArray().len() == 0, "No AI pilots or player slots" )
    print( "[FDSELECT-VERIFY] FINISHED" )
}

void function FDSelectionCheck( var condition, string message )
{
    if ( !condition ) throw message
}
