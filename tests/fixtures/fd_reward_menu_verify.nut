// Appended only to the isolated copy of fd_rl_menu.nut, with access to its state.
global function FDRL_TestNativeMenus
void function FDRL_TestNativeMenus()
{
    table payload = { action = "reward", wave = 0, total = 5, type = "archon", cash = 100,
        offers = [ "titanless", "ion_flight", "legion_wall" ], claimed = false, mustChoose = true,
        counts = { Defense = 0, Mobility = 0, Firepower = 0, Core = 0 },
        ranks = { reload = 0, dash = 0, health = 0, shield = 0, ability = 0, dash_recharge = 0 },
        pilotRanks = { reload = 0, tactical = 0 }, sale = "ion_flight", saleBought = false,
        curse = "", activeCurse = "", canCurse = false, upgradePrice = 1, augmentPrice = 1, canBuy = true }
    CloseAllInGameMenus()
    foreach ( string type in [ "#DEFAULT_TITAN_1", "#DEFAULT_TITAN_6" ] )
    {
        string ref = FDFW_DirectRef( type )
        setModdedTitanLoadoutIndex( ref, true )
        int index = FDFW_DirectIndex( ref )
        uiGlobal.titanSpawnLoadoutIndex = index
        AdvanceMenu( GetMenu( "EditTitanLoadoutsMenu" ) )
        SetEditLoadout( "titan", index )
        var editor = GetMenu( GetTitanEditLoadoutMenu( type ) )
        AdvanceMenu( editor )
        if ( Hud_IsVisible( Hud_GetChild( editor, "RenameEditBox" ) ) || Hud_IsEnabled( Hud_GetChild( editor, "RenameEditBox" ) ) ) throw "Rename still active"
        var body = Hud_GetChild( editor, "TitanLoadoutButtons" )
        var aegis = Hud_GetChild( body, "TitanLoadoutFD" )
        foreach ( int i, ItemDisplayData item in FD_GetUpgradesForTitanClass( type ) )
        {
            var icon = FDFW_AegisButton( Hud_GetChild( aegis, "BtnSub" + i ), item, type, i )
            Hud_SetFocused( icon )
            // Invoke the exact registered handler; mouse focus can move in the native window.
            FDFW_AegisFocus( icon )
            var detail = Hud_GetChild( editor, "FDFWAegisDetail" )
            if ( !Hud_IsVisible( detail ) || Hud_GetUTF8Text( Hud_GetChild( detail, "Title" ) ) != Localize( item.name ) ) throw "Editor hover detail mismatch " + type + " index=" + i + " visible=" + Hud_IsVisible( detail ) + " actual=" + Hud_GetUTF8Text( Hud_GetChild( detail, "Title" ) ) + " expected=" + Localize( item.name )
            if ( Hud_GetUTF8Text( Hud_GetChild( detail, "Description" ) ) == "" ) throw "Empty wrapped editor description"
        }
        if ( Hud_IsVisible( Hud_GetChild( Hud_GetChild( body, "TitanXP" ), "TitanName" ) ) ) throw "Editor XP overlaps Aegis"
        TitanLoadoutDef alias = clone GetCachedTitanLoadout( index )
        alias.name = "Wraith"
        if ( GetTitanLoadoutName( alias ) != ( type == "#DEFAULT_TITAN_1" ? "Archon" : "Brute4" ) ) throw "Stale Wraith kit alias shown"
        FDRL_UIState( EncodeJSON( payload ) )
        if ( GetTopNonDialogMenu() != editor ) throw "Reward interrupts editor"
        UICodeCallback_NavigateBack()
        if ( GetTopNonDialogMenu() != GetMenu( "EditTitanLoadoutsMenu" ) ) throw "Editor Back failed"
        payload.action = "update"
        FDRL_UIState( EncodeJSON( payload ) )
        if ( GetTopNonDialogMenu() != GetMenu( "EditTitanLoadoutsMenu" ) ) throw "Reward interrupts native list"
        UICodeCallback_NavigateBack()
        FDRL_UIState( EncodeJSON( payload ) )
        if ( GetTopNonDialogMenu() != file.reward ) throw "Pending reward did not open after setup"
        if ( uiGlobal.menuStack.len() != 1 || !Hud_IsEnabled( Hud_GetChild( file.reward, "Select0" ) ) ) throw "Reward input or stack blocked"
        FDRL_RewardBack()
        FDRL_UIState( EncodeJSON( payload ) )
        if ( GetTopNonDialogMenu() != null ) throw "Back trapped by periodic reward"
        payload.action = "shop"
        FDRL_UIState( EncodeJSON( payload ) )
        if ( GetTopNonDialogMenu() != file.reward ) throw "Armory did not restore pending cards"
        var title = Hud_GetChild( file.reward, "CardTitle0" )
        Hud_SetText( title, "input-stability-sentinel" )
        string rendered = file.rewardRenderSignature
        FDRL_RewardFocus( 0 )
        FDRL_RewardFocus( 1 )
        FDRL_RewardFocus( -1 )
        if ( file.rewardRenderSignature != rendered || Hud_GetUTF8Text( title ) != "input-stability-sentinel" ) throw "Hover rewrote card content/input"
        payload.action = "update"
        payload.cash++
        FDRL_UIState( EncodeJSON( payload ) )
        if ( file.rewardRenderSignature != rendered || Hud_GetUTF8Text( title ) != "input-stability-sentinel" ) throw "Unchanged periodic state repainted cards"
        if ( !Hud_IsEnabled( Hud_GetChild( file.reward, "Select0" ) ) ) throw "Periodic state disabled click input"
        payload.counts.Defense++
        FDRL_UIState( EncodeJSON( payload ) )
        if ( file.rewardRenderSignature == rendered || Hud_GetUTF8Text( title ) != FDRL_Name( payload.offers[0] ) ) throw "Changed reward content failed to redraw"
        payload.counts.Defense = 0
        FDRL_Choose( 0 )
        FDRL_Choose( 1 )
        if ( GetTopNonDialogMenu() != null || !file.choosing ) throw "Choice failed to close"
        FDRL_UIState( EncodeJSON( payload ) )
        if ( GetTopNonDialogMenu() != null ) throw "Pending claim reopened"
        payload.action = "chosen"
        payload.claimed = true
        payload.mustChoose = false
        FDRL_UIState( EncodeJSON( payload ) )
        payload.action = "reward"
        payload.claimed = false
        payload.mustChoose = true
    }
    print( "[FDUI-VERIFY] PASS editor/reward isolation, native Back, hidden rename, Wraith alias, standalone cards, reward Back/reopen and single-click submission" )
    print( "[FDUI-VERIFY] PASS hover changes borders only; unchanged updates preserve native card input; changed content refreshes; immediate close and duplicate-click guard" )
    file.choosing = true
    file.rewardDismissed = true
    file.dismissedWave = 0
    file.dismissedType = "brute4"
    file.message = "old session"
    FDRL_ClearSessionUI()
    if ( file.state.len() || file.choosing || file.rewardDismissed || file.dismissedWave != -1 || file.dismissedType != "" || file.message != "" || file.rewardRenderSignature != "" ) throw "New session retained stale UI claim/dismissal state"
    print( "[FDUI-VERIFY] PASS explicit new-session UI clear for state, claim guard, dismissal and render/message caches" )
}
