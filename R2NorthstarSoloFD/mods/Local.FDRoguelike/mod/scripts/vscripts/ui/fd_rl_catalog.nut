untyped
globalize_all_functions

struct
{
    var menu
    table state
    int category = 0
    int offset = 0
    table offsets
    array<string> visible
    bool active = false
    table held
    var mouseTarget = null
    string mouseID = ""
    string mouseToken = ""
} catalogUI

array<string> function FDRL_CatalogCategories() { return ["Defense","Mobility","Firepower","Core","Pilot"] }

array<string> function FDRL_CatalogIDs()
{
    array<string> ids
    string category = FDRL_CatalogCategories()[catalogUI.category]
    foreach ( string id in FDRL_POOL ) if ( FDRL_Category(id)==category ) ids.append(id)
    return ids
}

void function FDRL_CatalogInit( var menu )
{
    catalogUI.menu = menu
    foreach ( int key in [MOUSE_LEFT,KEY_ENTER,BUTTON_A] )
    {
        RegisterButtonPressedCallback(key,void function(var unused) : (key) { FDRL_CatalogPressed(key) })
        RegisterButtonReleasedCallback(key,void function(var unused) : (key) { FDRL_CatalogReleased(key) })
    }
    for ( int i=0; i<5; i++ )
    {
        int category = i
        Hud_SetAlpha(Hud_GetChild(menu,"Category"+i),0)
        RuiSetBool(Hud_GetRui(Hud_GetChild(menu,"Category"+i)),"isVisible",false)
        AddButtonEventHandler(Hud_GetChild(menu,"Category"+i),UIE_GET_FOCUS,void function(var button) : (category)
        { if(catalogUI.active) FDRL_Tint(catalogUI.menu,"CategoryFill"+category,FDRL_CategoryColor(FDRL_CatalogCategories()[category]),0.45) })
        AddButtonEventHandler(Hud_GetChild(menu,"Category"+i),UIE_LOSE_FOCUS,void function(var button) : (category)
        { if(catalogUI.active) FDRL_Tint(catalogUI.menu,"CategoryFill"+category,FDRL_CategoryColor(FDRL_CatalogCategories()[category]),catalogUI.category==category ? 0.28 : 0.08) })
        AddButtonEventHandler(Hud_GetChild(menu,"Category"+i),UIE_CLICK,void function(var button) : (category)
        {
            catalogUI.offsets[catalogUI.category] <- catalogUI.offset
            catalogUI.category = category
            catalogUI.offset = category in catalogUI.offsets ? expect int(catalogUI.offsets[category]) : 0
            FDRL_DrawCatalog(catalogUI.menu,catalogUI.state,true)
        })
    }
    for ( int i=0; i<4; i++ )
    {
        int slot = i
        Hud_SetAlpha(Hud_GetChild(menu,"Catalog"+i),0)
        RuiSetBool(Hud_GetRui(Hud_GetChild(menu,"Catalog"+i)),"isVisible",false)
        AddButtonEventHandler(Hud_GetChild(menu,"Catalog"+i),UIE_GET_FOCUS,void function(var button) : (slot) { FDRL_CatalogFocus(slot,true) })
        AddButtonEventHandler(Hud_GetChild(menu,"Catalog"+i),UIE_LOSE_FOCUS,void function(var button) : (slot) { FDRL_CatalogFocus(slot,false) })
    }
    AddButtonEventHandler(Hud_GetChild(menu,"CatalogUp"),UIE_CLICK,void function(var button) { FDRL_CatalogScroll(-2) })
    AddButtonEventHandler(Hud_GetChild(menu,"CatalogDown"),UIE_CLICK,void function(var button) { FDRL_CatalogScroll(2) })
    foreach(string name in ["CatalogUp","CatalogDown"])
    {
        RuiSetBool(Hud_GetRui(Hud_GetChild(menu,name)),"isVisible",false)
        string label=name+"Label"
        AddButtonEventHandler(Hud_GetChild(menu,name),UIE_GET_FOCUS,void function(var button) : (label)
        { Hud_SetColor(Hud_GetChild(catalogUI.menu,label),255,216,144,255) })
        AddButtonEventHandler(Hud_GetChild(menu,name),UIE_LOSE_FOCUS,void function(var button) : (label)
        { Hud_SetColor(Hud_GetChild(catalogUI.menu,label),225,236,240,Hud_IsEnabled(button) ? 255 : 90) })
    }
    RegisterButtonPressedCallback(MOUSE_WHEEL_UP,void function(var unused) { FDRL_CatalogScroll(-2) })
    RegisterButtonPressedCallback(MOUSE_WHEEL_DOWN,void function(var unused) { FDRL_CatalogScroll(2) })
}

string function FDRL_CatalogTargetID( var target )
{
    for ( int i=0; i<catalogUI.visible.len(); i++ )
        if ( target==Hud_GetChild(catalogUI.menu,"Catalog"+i) ) return catalogUI.visible[i]
    return ""
}

string function FDRL_CatalogToken()
{
    return catalogUI.state.wave + "|" + catalogUI.state.type + "|" + catalogUI.category + "|" + catalogUI.offset
}

void function FDRL_CatalogPressed( int key )
{
    if ( key in catalogUI.held && catalogUI.held[key] ) return
    catalogUI.held[key] <- true
    if ( !catalogUI.active || GetTopNonDialogMenu()!=catalogUI.menu ) return
    var target = GetFocus()
    string id = FDRL_CatalogTargetID(target)
    if ( id=="" ) return
    if ( key==MOUSE_LEFT )
    {
        catalogUI.mouseTarget=target
        catalogUI.mouseID=id
        catalogUI.mouseToken=FDRL_CatalogToken()
    }
    else FDRL_CatalogBuyID(id)
}

void function FDRL_CatalogReleased( int key )
{
    catalogUI.held[key] <- false
    if ( key!=MOUSE_LEFT || catalogUI.mouseTarget==null ) return
    var target=catalogUI.mouseTarget
    catalogUI.mouseTarget=null
    if ( !catalogUI.active || GetTopNonDialogMenu()!=catalogUI.menu || target!=GetFocus() ||
        catalogUI.mouseToken!=FDRL_CatalogToken() || catalogUI.mouseID!=FDRL_CatalogTargetID(target) ) return
    FDRL_CatalogBuyID(catalogUI.mouseID)
}

void function FDRL_CatalogScroll( int delta )
{
    if ( !catalogUI.active || GetTopNonDialogMenu()!=catalogUI.menu || !catalogUI.state.len() ) return
    catalogUI.offset = maxint(0,minint(catalogUI.offset+delta,maxint(0,FDRL_CatalogIDs().len()-4)))
    FDRL_DrawCatalog(catalogUI.menu,catalogUI.state,true)
}

void function FDRL_CatalogFocus( int slot, bool focused )
{
    if ( !catalogUI.active || slot>=catalogUI.visible.len() ) return
    FDRL_Tint(catalogUI.menu,"CatalogBorder"+slot,FDRL_CategoryColor(FDRL_Category(catalogUI.visible[slot])),focused ? 1.0 : 0.65)
}

void function FDRL_CatalogBuy( int slot )
{
    if ( !catalogUI.active || !catalogUI.state.len() || slot>=catalogUI.visible.len() ) return
    FDRL_CatalogBuyID(catalogUI.visible[slot])
}

void function FDRL_CatalogBuyID( string id )
{
    if ( !catalogUI.active || !(id in catalogUI.state.catalog) ) return
    if ( catalogUI.state.catalog[id]!="" || !catalogUI.state.canBuy || catalogUI.state.cash<catalogUI.state.augmentPrice ) return
    ClientCommand("cmd fd_rl buy " + catalogUI.state.wave + " " + catalogUI.state.type + " " + id)
}

void function FDRL_DrawCatalog( var menu, table state, bool active )
{
    catalogUI.state = state
    catalogUI.active = active
    for ( int i=0; i<5; i++ )
        foreach ( string prefix in ["Category","CategoryFill","CategoryName","CategoryCount","CategoryBonus"] ) Hud_SetVisible(Hud_GetChild(menu,prefix+i),active)
    for ( int i=0; i<4; i++ )
        foreach ( string prefix in ["Catalog","CatalogBorder","CatalogFill","CatalogIcon","CatalogTitle","CatalogDescription","CatalogDetails","CatalogState"] ) Hud_SetVisible(Hud_GetChild(menu,prefix+i),active)
    foreach ( string name in ["CatalogUp","CatalogDown","CatalogUpLabel","CatalogDownLabel","CatalogRange"] ) Hud_SetVisible(Hud_GetChild(menu,name),active)
    Hud_SetText(Hud_GetChild(menu,"ShopMessage"),"message" in state ? expect string(state.message) : "")
    Hud_SetVisible(Hud_GetChild(menu,"ShopMessage"),true)
    if ( !active ) return
    array<string> categories = FDRL_CatalogCategories()
    for ( int i=0; i<5; i++ )
    {
        string category = categories[i]
        int count = category=="Pilot" ? 0 : expect int(state.counts[category])
        if ( category=="Pilot" ) foreach ( id in state.pilotAugments ) if (FDRL_IsPilotCombo(id)) count=1
        FDRL_ButtonText(menu,"Category"+i,"")
        Hud_SetText(Hud_GetChild(menu,"CategoryName"+i),category)
        FDRL_Tint(menu,"CategoryFill"+i,FDRL_CategoryColor(category),catalogUI.category==i ? 0.28 : 0.08)
        Hud_SetText(Hud_GetChild(menu,"CategoryCount"+i),category=="Pilot" ? "" : count + " owned   " + (count>=2 ? "[X]" : "[ ]") + " 2   " + (count>=4 ? "[X]" : "[ ]") + " 4")
        Hud_SetText(Hud_GetChild(menu,"CategoryBonus"+i),FDRL_CategoryBonusText(category,count))
    }
    array<string> ids = FDRL_CatalogIDs()
    catalogUI.offset = maxint(0,minint(catalogUI.offset,maxint(0,ids.len()-4)))
    catalogUI.visible = []
    for ( int i=0; i<4; i++ )
    {
        bool visible = catalogUI.offset+i<ids.len()
        foreach ( string prefix in ["Catalog","CatalogBorder","CatalogFill","CatalogIcon","CatalogTitle","CatalogDescription","CatalogDetails","CatalogState"] ) Hud_SetVisible(Hud_GetChild(menu,prefix+i),visible)
        if ( !visible ) continue
        string id = ids[catalogUI.offset+i]
        catalogUI.visible.append(id)
        string blocked = expect string(state.catalog[id])
        FDRL_Tint(menu,"CatalogBorder"+i,FDRL_CategoryColor(categories[catalogUI.category]),blocked=="Owned" ? 0.4 : 0.85)
        FDRL_Tint(menu,"CatalogFill"+i,<0.035,0.07,0.085>,0.96)
        var icon = Hud_GetRui(Hud_GetChild(menu,"CatalogIcon"+i))
        RuiSetImage(icon,"basicImage",StringToAsset(FDRL_CategoryIconPath(categories[catalogUI.category])))
        RuiSetFloat3(icon,"basicImageColor",FDRL_CategoryColor(categories[catalogUI.category]))
        RuiSetFloat(icon,"basicImageAlpha",1.0)
        Hud_SetText(Hud_GetChild(menu,"CatalogTitle"+i),FDRL_Name(id))
        Hud_SetText(Hud_GetChild(menu,"CatalogDescription"+i),FDRL_Description(id))
        string details = FDRL_AugmentDetails(id)
        if ( id in state.abilityKeys ) details = "Key: " + FDRL_KeyLabel(expect int(state.abilityKeys[id])) + ". " + details
        Hud_SetText(Hud_GetChild(menu,"CatalogDetails"+i),details)
        Hud_SetText(Hud_GetChild(menu,"CatalogState"+i),"Price: " + state.augmentPrice + (state.augmentPrice==1 ? " coin" : " coins") + " | " + (blocked!="" ? blocked : state.cash<state.augmentPrice ? "Not enough coins." : ""))
        var button = Hud_GetChild(menu,"Catalog"+i)
        // Keep read-only cards focusable; purchase guards retain the same card.
        Hud_SetEnabled(button,expect bool(state.canBuy))
        Hud_SetNavUp(button,Hud_GetChild(menu,i<2 ? (catalogUI.offset>0 ? "CatalogUp" : "Tab2") : "Catalog"+(i-2)))
        Hud_SetNavDown(button,Hud_GetChild(menu,i<2 && catalogUI.offset+i+2<ids.len() ? "Catalog"+(i+2) : "CatalogDown"))
    }
    var categoryButton=Hud_GetChild(menu,"Category"+catalogUI.category)
    SetNavLeftRight([categoryButton,Hud_GetChild(menu,"Catalog2"),Hud_GetChild(menu,"Catalog3")],true)
    SetNavLeftRight([categoryButton,Hud_GetChild(menu,"Catalog0"),Hud_GetChild(menu,"Catalog1")],true)
    Hud_SetEnabled(Hud_GetChild(menu,"CatalogUp"),catalogUI.offset>0)
    Hud_SetEnabled(Hud_GetChild(menu,"CatalogDown"),catalogUI.offset+4<ids.len())
    Hud_SetColor(Hud_GetChild(menu,"CatalogUpLabel"),225,236,240,catalogUI.offset>0 ? 255 : 90)
    Hud_SetColor(Hud_GetChild(menu,"CatalogDownLabel"),225,236,240,catalogUI.offset+4<ids.len() ? 255 : 90)
    Hud_SetText(Hud_GetChild(menu,"CatalogRange"),(catalogUI.offset+1)+" - "+minint(catalogUI.offset+4,ids.len())+" / "+ids.len())
}
