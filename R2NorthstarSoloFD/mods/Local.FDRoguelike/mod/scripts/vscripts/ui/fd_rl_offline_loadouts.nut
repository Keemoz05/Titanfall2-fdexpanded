// Pure frontend defaults. Player settings and weapon info are loaded only after
// a connection, so use the same native tables and registered mod definitions.
untyped
globalize_all_functions

string function FDRL_TableString( var data, int row, string column )
{
    return GetDataTableString( data, row, GetDataTableColumnByName( data, column ) )
}

void function FDRL_OfflineTitanDefaults()
{
    var data = GetDataTable( $"datatable/default_titan_loadouts.rpak" )
    var executions = GetDataTable( $"datatable/titan_executions.rpak" )
    for ( int i = 0; i < NUM_PERSISTENT_TITAN_LOADOUTS; i++ )
    {
        TitanLoadoutDef loadout = shGlobal.defaultTitanLoadouts[i]
        foreach ( string property in [ "name", "primaryMod", "special", "antirodeo", "passive1", "passive2", "passive3", "passive4", "passive5", "passive6" ] )
            FDRL_SetTitanProfileField( loadout, property, FDRL_TableString( data, i, property ) )
        loadout.titanClass = FDRL_TableString( data, i, "titanRef" )
        loadout.setFile = FDRL_TableString( data, i, "setFile" )
        loadout.isPrime = "titan_is_not_prime"
        int executionType = GetTitanLoadoutPropertyExecutionType( loadout.setFile, "titanExecution" )
        for ( int row = 0; row < GetDatatableRowCount( executions ); row++ )
        {
            string type=FDRL_TableString(executions,row,"type")
            if ( !(type in eItemTypes) || eItemTypes[type] != executionType ||
                GetDataTableBool( executions, row, GetDataTableColumnByName( executions, "hidden" ) ) ||
                GetDataTableBool( executions, row, GetDataTableColumnByName( executions, "reqPrime" ) ) ) continue
            loadout.titanExecution = FDRL_TableString( executions, row, "ref" )
            break
        }
        FDRL_DeriveLocalTitan( loadout )
    }
}

table function FDRL_OfflineFrameworkDefault( string type )
{
    FDRL_OfflineTitanDefaults()
    frameworkPersistentTitanLoadout result
    TitanLoadoutDef loadout = result.loadout
    string baseType = type
    bool modded = GetModdedTitanClasses().contains( type )
    if ( modded ) baseType = GetModdedTitanData( type ).BaseName
    for ( int i = 0; i < NUM_PERSISTENT_TITAN_LOADOUTS; i++ )
        if ( GetDefaultTitanLoadout( i ).titanClass == baseType )
            TableToTitanLoadoutInplace( loadout, TitanLoadoutDefToTable( GetDefaultTitanLoadout( i ) ) )
    result.titanName = type
    result.loadoutName = type
    loadout.titanClass = type
    if ( modded )
    {
        ModdedTitanData data = GetModdedTitanData( type )
        result.sourceMod = data.sourceMod
        result.sourceModVersion = data.sourceModVersion
        loadout.name = type
        loadout.isPrime = data.startsAsPrime ? "titan_is_prime" : "titan_is_not_prime"
        if ( data.passive2Array.len() ) loadout.passive2 = data.passive2Array[0].Name
        if ( data.passive4Array.len() ) loadout.passive4 = data.passive4Array[0].Name
        if ( data.passive5Array.len() ) loadout.passive5 = data.passive5Array[0].Name
        if ( data.passive6Array.len() ) loadout.passive6 = data.passive6Array[0].Name
        foreach ( string property, CustomPersistentVar field in data.ValidationOverrides )
            if ( IsValidTitanLoadoutProperty( property ) ) SetTitanLoadoutValue( loadout, property, field.defaultValue )
            else result.additionalVars[property] <- field.defaultValue
    }
    FDRL_DeriveOfflineFramework( loadout, type )
    table snapshot=FDFW_Snapshot(result)
    snapshot.sourceMod <- result.sourceMod
    snapshot.sourceModVersion <- result.sourceModVersion
    return snapshot
}

void function FDRL_DeriveOfflineFramework( TitanLoadoutDef loadout, string titanName )
{
    if ( !GetModdedTitanClasses().contains( titanName ) ) { FDRL_DeriveLocalTitan( loadout ); return }
    ModdedTitanData data = GetModdedTitanData( titanName )
    loadout.setFile = data.BaseSetFile
    if ( data.altChassisType == frameworkAltChassisMethod.PRIME_TITAN && loadout.isPrime == "titan_is_prime" )
        loadout.setFile = GetPrimeTitanSetFileFromNonPrimeSetFile( data.BaseSetFile )
    loadout.primary = data.Primary.weaponName
    loadout.special = data.Left.weaponName
    loadout.antirodeo = data.Mid.weaponName
    loadout.ordnance = data.Right.weaponName
    loadout.coreAbility = data.Core.weaponName
    loadout.melee = data.Melee
    loadout.voice = data.Voice
    loadout.primaryMods = [loadout.primaryMod]
    loadout.setFileMods = GetSetFileModsForSettingType( "titan", [loadout.passive1, loadout.passive2, loadout.passive3, loadout.passive4, loadout.passive5, loadout.passive6] )
}

