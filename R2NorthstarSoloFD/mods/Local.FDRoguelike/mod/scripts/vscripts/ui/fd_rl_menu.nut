untyped

global function FDRL_AddMenus
global function FDRL_UIState
global function FDRL_ClearSessionUI
global function FDRL_ButtonText
global function FDRL_Tint
global function FDRL_SetShopSection
global function FDRL_OpenShopSection
global function FDRL_ReturnToArmory

struct
{
    var reward
    var shop
    table state
    bool choosing = false
    int focused = -1
    string rewardRenderSignature = ""
    int section = 0
    string message = ""
    bool rewardDismissed = false
    int dismissedWave = -1
    string dismissedType = ""
    bool rerolling = false
    table rewardHeld
    int rewardInputEpoch = 0
    var rewardMouseTarget = null
    int rewardMouseEpoch = -1
    bool rewardActivating = false
} file

void function FDRL_ClearSessionUI()
{
    file.state.clear()
    file.choosing = false
    file.rerolling = false
    file.focused = -1
    file.rewardRenderSignature = ""
    file.rewardDismissed = false
    file.dismissedWave = -1
    file.dismissedType = ""
    file.message = ""
    file.rewardInputEpoch++
    file.rewardMouseTarget = null
    file.rewardActivating = false
    file.section = 0
}

void function FDRL_AddMenus()
{
    AddMenu( "FDRLRewardMenu", $"resource/ui/menus/fd_rl_reward.menu", FDRL_InitReward )
    AddMenu( "FDRLShopMenu", $"resource/ui/menus/fd_rl_shop.menu", FDRL_InitShop )
}

void function FDRL_ButtonText( var menu, string name, string text )
{
    RuiSetString( Hud_GetRui( Hud_GetChild( menu, name ) ), "buttonText", text )
}

void function FDRL_InitReward()
{
    file.reward = GetMenu( "FDRLRewardMenu" )
    // Native click events also accept Space and can replay held gameplay input.
    // Dispatch only new physical edges; leave native focus/navigation untouched.
    foreach ( int key in [ MOUSE_LEFT, KEY_ENTER, BUTTON_A ] )
    {
        RegisterButtonPressedCallback( key, void function( var unused ) : ( key ) { FDRL_RewardPressed( key ) } )
        RegisterButtonReleasedCallback( key, void function( var unused ) : ( key ) { FDRL_RewardReleased( key ) } )
    }
    for ( int i = 0; i < 3; i++ )
    {
        int index = i
        Hud_SetAlpha( Hud_GetChild( file.reward, "Reroll" + i ), 0 )
        RuiSetBool( Hud_GetRui( Hud_GetChild( file.reward, "Reroll" + i ) ), "isVisible", false )
        AddButtonEventHandler( Hud_GetChild( file.reward, "Reroll" + i ), UIE_CLICK, void function( var button ) : ( index ) { FDRL_CardReroll( index ) } )
        AddButtonEventHandler( Hud_GetChild( file.reward, "Reroll" + i ), UIE_GET_FOCUS, void function( var button ) : ( index )
        { FDRL_Tint( file.reward, "RerollIcon" + index, <1.0,0.82,0.37>, 1.0 ) } )
        AddButtonEventHandler( Hud_GetChild( file.reward, "Reroll" + i ), UIE_LOSE_FOCUS, void function( var button ) : ( index )
        { FDRL_DrawReroll( index ) } )
        // The hit target stays above the card art, with its native paint hidden.
        // Hide native RUI paint too: panel alpha alone does not hide its focus fill.
        Hud_SetAlpha( Hud_GetChild( file.reward, "Select" + i ), 0 )
        RuiSetBool( Hud_GetRui( Hud_GetChild( file.reward, "Select" + i ) ), "isVisible", false )
        AddButtonEventHandler( Hud_GetChild( file.reward, "Select" + i ), UIE_CLICK, void function( var button ) : ( index )
        { FDRL_Choose( index ) } )
        AddButtonEventHandler( Hud_GetChild( file.reward, "Select" + i ), UIE_GET_FOCUS, void function( var button ) : ( index )
        { FDRL_RewardFocus( index ) } )
        AddButtonEventHandler( Hud_GetChild( file.reward, "Select" + i ), UIE_LOSE_FOCUS, void function( var button ) : ( index )
        { if ( file.focused == index ) FDRL_RewardFocus( -1 ) } )
    }
    AddMenuEventHandler( file.reward, eUIEvent.MENU_OPEN, void function()
    { SetBlurEnabled( false ); file.rewardInputEpoch++; file.rewardMouseTarget = null; file.rewardRenderSignature = ""; ClientCommand( "cmd fd_rl reward_open" ); FDRL_DrawReward() } )
    AddMenuEventHandler( file.reward, eUIEvent.MENU_CLOSE, void function()
    { file.rewardInputEpoch++; file.rewardMouseTarget = null; if ( file.state.len() && "opening" in file.state ) ClientCommand( "cmd fd_rl reward_close " + file.state.opening ) } )
    AddMenuEventHandler( file.reward, eUIEvent.MENU_NAVIGATE_BACK, void function()
    { FDRL_RewardBack() } )
    AddMenuFooterOption( file.reward, BUTTON_B, "#B_BUTTON_BACK", "#BACK" )
}

void function FDRL_RewardPressed( int key )
{
    if ( key in file.rewardHeld && file.rewardHeld[key] ) return
    file.rewardHeld[key] <- true
    if ( GetTopNonDialogMenu() != file.reward ) return
    if ( key == MOUSE_LEFT )
    {
        file.rewardMouseTarget = GetFocus()
        file.rewardMouseEpoch = file.rewardInputEpoch
    }
    else FDRL_RewardActivate( GetFocus() )
}

void function FDRL_RewardReleased( int key )
{
    file.rewardHeld[key] <- false
    if ( key != MOUSE_LEFT ) return
    var target = file.rewardMouseTarget
    file.rewardMouseTarget = null
    if ( file.rewardMouseEpoch == file.rewardInputEpoch && target != null && target == GetFocus() ) FDRL_RewardActivate( target )
}

void function FDRL_RewardActivate( var target )
{
    if ( GetTopNonDialogMenu() != file.reward || target == null || !Hud_IsEnabled( target ) ) return
    file.rewardActivating = true
    try
    {
        for ( int i = 0; i < 3; i++ )
        {
            if ( target == Hud_GetChild( file.reward, "Select" + i ) ) { FDRL_Choose( i ); break }
            if ( target == Hud_GetChild( file.reward, "Reroll" + i ) ) { FDRL_CardReroll( i ); break }
        }
    }
    catch ( ex ) { file.rewardActivating = false; throw ex }
    file.rewardActivating = false
}

void function FDRL_RewardBack()
{
    if ( file.choosing ) return
    if ( file.state.len() && !file.state.claimed )
    {
        file.rewardDismissed = true
        file.dismissedWave = expect int( file.state.wave )
        file.dismissedType = expect string( file.state.type )
    }
    CloseActiveMenu()
}

bool function FDRL_CanOpenReward()
{
    // Native Titan selection, editors, submenus and dialogs keep their own input.
    #if UI
    if ( IsDialog( uiGlobal.activeMenu ) || IsLobby() ) return false
    #endif
    var top = GetTopNonDialogMenu()
    return top == null || top == file.reward || top == file.shop
}

void function FDRL_InitShop()
{
    file.shop = GetMenu( "FDRLShopMenu" )
    FDRL_CatalogInit(file.shop)
    for ( int i = 0; i < 3; i++ )
    {
        int section = i
        Hud_SetAlpha(Hud_GetChild(file.shop,"Tab"+i),255)
        Hud_SetVisible(Hud_GetChild(file.shop,"TabLabel"+i),false)
        AddButtonEventHandler( Hud_GetChild( file.shop, "Tab" + i ), UIE_CLICK, void function( var button ) : ( section )
        { FDRL_SetShopSection(section) } )
        AddButtonEventHandler(Hud_GetChild(file.shop,"Tab"+i),UIE_GET_FOCUS,void function(var button) : (section) { FDRL_PaintShopTab(section,true) })
        AddButtonEventHandler(Hud_GetChild(file.shop,"Tab"+i),UIE_LOSE_FOCUS,void function(var button) : (section) { FDRL_PaintShopTab(section,file.section==section) })
    }
    for ( int i = 0; i < 8; i++ )
    {
        int index = i
        AddButtonEventHandler( Hud_GetChild( file.shop, "Item" + i ), UIE_CLICK, void function( var button ) : ( index ) { FDRL_ShopClick( index ) } )
    }
    AddMenuEventHandler( file.shop, eUIEvent.MENU_OPEN, void function() { SetBlurEnabled( false ); FDRL_DrawShop() } )
    AddMenuFooterOption( file.shop, BUTTON_B, "#B_BUTTON_BACK", "#BACK" )
}

void function FDRL_SetShopSection( int section )
{
    file.section = maxint(0,minint(2,section))
    if ( file.section==0 ) { FDRL_ReturnToArmory(); return }
    FDRL_DrawShop()
}

void function FDRL_PaintShopTab( int index, bool highlighted )
{
    FDRL_Tint(file.shop,"TabAccent"+index,FDRL_MenuColor(),highlighted ? 1.0 : 0.0)
}

void function FDRL_OpenShopSection( int section )
{
    file.section=maxint(1,minint(2,section))
    if ( GetTopNonDialogMenu()==GetMenu("BoostStoreMenu") ) CloseActiveMenu()
    ClientCommand("cmd fd_rl open")
}

void function FDRL_ReturnToArmory()
{
    file.section=0
    FDRL_CatalogDeactivate()
    if ( GetTopNonDialogMenu()==file.shop ) CloseActiveMenu()
    OpenBoostStore()
}

void function FDRL_UIState( string json )
{
    try { file.state = DecodeJSON( json, true ) }
    catch ( ex ) { return }
    file.rerolling = false
    string action = expect string( file.state.action )
    if ( action == "framework" )
    {
        #if UI
        FDFW_ApplyClientSnapshot( json )
        #endif
        file.state.clear()
        return
    }
    if ( action == "chosen" )
    {
        if ( GetTopNonDialogMenu() == file.reward ) CloseActiveMenu()
        file.choosing = false
        return
    }
    bool mustChoose = "mustChoose" in file.state && expect bool( file.state.mustChoose )
    if ( action == "reward" || action == "shop" || file.dismissedWave != file.state.wave || file.dismissedType != file.state.type )
        file.rewardDismissed = false
    if ( mustChoose && file.choosing && action != "reward" ) return
    if ( ( action == "reward" && !file.state.claimed ) || (mustChoose && action!="shop" && GetTopNonDialogMenu()!=file.shop) )
    {
        if ( !FDRL_CanOpenReward() || file.rewardDismissed ) return
        file.choosing = false
        if ( GetTopNonDialogMenu() == file.shop ) CloseActiveMenu()
        if ( GetTopNonDialogMenu() != file.reward )
        {
            // Open over gameplay, without reopening a native editor after the claim.
            #if UI
            CloseAllInGameMenus()
            #endif
            AdvanceMenu( file.reward )
        }
    }
    else if ( action == "shop" )
    {
        if ( GetTopNonDialogMenu() == file.reward ) CloseActiveMenu()
        if ( file.section==0 ) { FDRL_ReturnToArmory(); return }
        if ( GetTopNonDialogMenu() != file.shop ) AdvanceMenu( file.shop )
    }
    if ( GetTopNonDialogMenu() == file.reward ) FDRL_DrawReward()
    else if ( GetTopNonDialogMenu() == file.shop ) FDRL_DrawShop()
}

string function FDRL_Counts()
{
    if ( !file.state.len() ) return ""
    local c = file.state.counts
    return "Defense " + c.Defense + " | Mobility " + c.Mobility + " | Firepower " + c["Firepower"] + " | Core " + c.Core
}

void function FDRL_Tint( var menu, string name, vector color, float alpha )
{
    var rui = Hud_GetRui( Hud_GetChild( menu, name ) )
    RuiSetFloat3( rui, "basicImageColor", color )
    RuiSetFloat( rui, "basicImageAlpha", alpha )
}

void function FDRL_DrawReward()
{
    FDRL_LayoutReward(file.reward)
    if ( !file.state.len() ) return
    // Keep unchanged updates from rewriting an active native button during a click.
    string signature = EncodeJSON( { wave = file.state.wave, total = file.state.total, type = file.state.type,
        offers = file.state.offers, counts = file.state.counts, claimed = file.state.claimed, choosing = file.choosing, opening = file.state.opening, active = file.state.rewardActive, rerolls = file.state.cardReroll, revisions = file.state.revisions } )
    if ( signature == file.rewardRenderSignature ) return
    // A press against the old offers cannot claim a repainted replacement on release.
    file.rewardInputEpoch++
    file.rewardMouseTarget = null
    file.rewardRenderSignature = signature
    var menu = file.reward
    FDRL_Tint( menu, "Backdrop", <0.04, 0.055, 0.07>, 0.80 )
    Hud_SetText( Hud_GetChild( menu, "Title" ), "CHOOSE AN AUGMENT" )
    Hud_SetText( Hud_GetChild( menu, "Summary" ), FDRL_Counts() )
    for ( int i = 0; i < 3; i++ )
    {
        string id = i < file.state.offers.len() ? expect string( file.state.offers[i] ) : "cash"
        string category = FDRL_Category( id )
        vector color = FDRL_MenuColor()
        string detail = FDRL_AugmentDetails(id)
        string progress = ""
        if ( category == "Pilot" ) progress = "Pilot augment. Kept when changing Titans."
        else if ( id != "cash" )
        {
            int count = expect int( file.state.counts[category] )
            progress = category + ": " + count + " -> " + ( count + 1 )
        }
        FDRL_Tint( menu, "CardBorder" + i, color, file.focused == i ? 1.0 : 0.32 )
        FDRL_Tint( menu, "CardFill" + i, <0.07, 0.095, 0.115>, 0.98 )
        FDRL_Tint( menu, "CardAccent" + i, color, file.focused == i ? 1.0 : 0.35 )
        var icon = Hud_GetRui( Hud_GetChild( menu, "CardIcon" + i ) )
        RuiSetImage( icon, "basicImage", StringToAsset( FDRL_CategoryIconPath( category ) ) )
        RuiSetFloat3( icon, "basicImageColor", color )
        RuiSetFloat( icon, "basicImageAlpha", 1.0 )
        Hud_SetText( Hud_GetChild( menu, "CardCategory" + i ), category == "Firepower" ? "FIREPOWER" : category.toupper() )
        Hud_SetColor( Hud_GetChild( menu, "CardCategory" + i ), int( color.x * 255 ), int( color.y * 255 ), int( color.z * 255 ), 255 )
        Hud_SetText( Hud_GetChild( menu, "CardTitle" + i ), FDRL_Name( id ) )
        FDRL_DrawCardText(menu,"CardDetail"+i,"CardExtra"+i,FDRL_Description(id),detail)
        Hud_SetText( Hud_GetChild( menu, "CardProgress" + i ), progress )
        FDRL_ButtonText( menu, "Select" + i, "" )
        var button = Hud_GetChild( menu, "Select" + i )
        bool enabled = !file.choosing && !file.state.claimed && expect bool( file.state.rewardActive )
        if ( Hud_IsEnabled( button ) != enabled ) Hud_SetEnabled( button, enabled )
        FDRL_DrawReroll( i )
    }
}

void function FDRL_RewardFocus( int index )
{
    if ( file.focused == index ) return
    int previous = file.focused
    file.focused = index
    // Hover changes only the borders, leaving button/content/input state intact.
    if ( previous >= 0 ) FDRL_Tint( file.reward, "CardBorder" + previous, FDRL_MenuColor(), 0.32 )
    if ( index >= 0 && file.state.len() && index < file.state.offers.len() )
        FDRL_Tint( file.reward, "CardBorder" + index, FDRL_MenuColor(), 1.0 )
}

void function FDRL_Choose( int index )
{
    if ( !file.rewardActivating ) return
    if ( !file.state.len() || file.choosing || file.state.claimed || !file.state.rewardActive || index < 0 || index >= file.state.offers.len() ) return
    file.choosing = true
    ClientCommand( FDRL_CardCommand( "choose", index ) )
    // Server remains authoritative; closing does not grant locally or pause play.
    if ( GetTopNonDialogMenu() == file.reward ) CloseActiveMenu()
}

string function FDRL_CardCommand( string action, int index )
{
    return "cmd fd_rl " + action + " " + file.state.wave + " " + index + " " + file.state.type + " " + file.state.opening + " " + file.state.revisions[index] + " " + file.state.offers[index]
}

void function FDRL_CardReroll( int index )
{
    if ( !file.rewardActivating ) return
    if ( !file.state.len() || file.choosing || file.rerolling || file.state.claimed || file.state.cardReroll[index] != 1 ) return
    file.rerolling = true
    ClientCommand( FDRL_CardCommand( "card_reroll", index ) )
}

void function FDRL_DrawReroll( int index )
{
    if ( !file.state.len() ) return
    bool enabled = !file.choosing && !file.state.claimed && file.state.cardReroll[index] == 1
    var button = Hud_GetChild( file.reward, "Reroll" + index )
    if ( Hud_IsEnabled( button ) != enabled ) Hud_SetEnabled( button, enabled )
    var icon = Hud_GetRui( Hud_GetChild( file.reward, "RerollIcon" + index ) )
    RuiSetImage( icon, "basicImage", $"rui/titan_loadout/tactical/titan_tactical_rearm" )
    RuiSetFloat3( icon, "basicImageColor", enabled ? FDRL_MenuColor() : <0.35,0.35,0.35> )
    RuiSetFloat( icon, "basicImageAlpha", enabled ? 1.0 : 0.4 )
}

void function FDRL_DrawShop()
{
    if ( !file.state.len() ) return
    var menu = file.shop
    FDRL_Tint( menu, "Backdrop", <0.04, 0.055, 0.07>, 0.94 )
    Hud_SetText( Hud_GetChild( menu, "Title" ), "" )
    Hud_SetText( Hud_GetChild( menu, "Summary" ), string(file.state.cash) )
    RuiSetImage(Hud_GetRui(Hud_GetChild(menu,"ShopCashIcon")),"basicImage",$"rui/hud/gametype_icons/bounty_hunt/bh_bonus_icon")
    Hud_SetColor(Hud_GetChild(menu,"Summary"),255,184,0,255)
    array<string> labels = [ "ARMORY", "UPGRADES", "AUGMENTS" ]
    array<vector> colors = [ FDRL_MenuColor(), FDRL_MenuColor(), FDRL_MenuColor() ]
    for ( int i = 0; i < 3; i++ )
    {
        FDRL_ButtonText( menu, "Tab" + i, labels[i] )
        Hud_SetText(Hud_GetChild(menu,"TabLabel"+i),labels[i])
        FDRL_PaintShopTab(i,file.section==i || GetFocus()==Hud_GetChild(menu,"Tab"+i))
    }
    array<string> items
    string detail
    if ( file.section == 0 )
    {
        items = []
        detail = ""
    }
    else if ( file.section == 1 )
    {
        local t = file.state.ranks
        items = [ "Titan magazine size: " + t.magazine + "/5", "Pilot and Titan sprint speed: " + t.sprint + "/5", "Titan ability recharge: " + t.ability + "/5", "Core charge and Titan meter gain: " + t.meter + "/5", "Pilot upgrades: " + t.pilot + "/5" ]
        items.append("Mortar Hunter squad: " + ("mortarOwned" in file.state && file.state.mortarOwned ? "OWNED" : "1,000 coins"))
        detail = file.state.upgradePrice + ( file.state.upgradePrice == 1 ? " coin" : " coins" ) + " per point. Cap: 5. Shared across all Titans.\n\nMagazine +20% per point (Scorch: +1 at 2/4).\nSprint +10%; ability time -8%; meter gain +20%.\nPilot: up to 3 throws, reload/tactical time -8%.\n\n" + file.state.magazineText
        detail += "\n\nMortar Hunter squad: four drones, one purchase per run.\nEach new wave restores all four to full health.\nFree repairs with E near the Harvester when damaged or missing."
    }
    else
    {
        items = []
        detail = ""
    }
    for ( int i = 0; i < 8; i++ )
    {
        var button = Hud_GetChild( menu, "Item" + i )
        Hud_SetVisible( button, i < items.len() )
        Hud_SetVisible( Hud_GetChild( menu, "ItemAccent" + i ), i < items.len() )
        if ( i >= items.len() ) continue
        FDRL_ButtonText( menu, "Item" + i, items[i] )
        FDRL_Tint( menu, "ItemAccent" + i, colors[file.section], 0.18 )
        bool enabled = expect bool( file.state.canBuy )
        if ( file.section == 1 )
        {
            array<string> stats = [ "magazine", "sprint", "ability", "meter", "pilot" ]
            local ranks = file.state.ranks
            if(i==5) enabled = enabled && !("mortarOwned" in file.state && file.state.mortarOwned) && file.state.cash>=1000
            else
            {
                enabled = enabled && ranks[stats[i]] < 5 && file.state.cash >= file.state.upgradePrice
                if ( file.state.titanless && i != 1 && i != 4 ) enabled = false
            }
        }
        Hud_SetEnabled( button, enabled )
    }
    FDRL_DrawCatalog(menu,file.state,file.section==2)
    FDRL_DrawStyledText(menu,"Detail",detail)
}


void function FDRL_ShopClick( int index )
{
    if ( !file.state.len() ) return
    if ( file.section == 0 )
    {
        FDRL_ReturnToArmory()
    }
    else if ( file.section == 1 )
    {
        array<string> stats = [ "magazine", "sprint", "ability", "meter", "pilot" ]
        if ( index < stats.len() ) ClientCommand( "fd_rl upgrade shared " + stats[index] + " " + file.state.type )
        else if(index==5) ClientCommand("fd_rl mortar_hunter " + file.state.wave)
    }
}
