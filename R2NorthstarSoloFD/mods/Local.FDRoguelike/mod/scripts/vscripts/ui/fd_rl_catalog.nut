untyped
globalize_all_functions

const int FDRL_CATALOG_SLOTS = 11

struct
{
    var menu
    var pane
    var content
    table state
    int category = 0
    float scroll = 0.0
    float scale = 1.0
    float cardHeight = 367.0
    float rowStep = 383.0
    float maxScroll = 0.0
    bool positioning = false
    table offsets
    array<string> visible
    bool active = false
    table held
    var mouseTarget = null
    string mouseID = ""
    string mouseToken = ""
} catalogUI

array<string> function FDRL_CatalogCategories() { return ["Defense","Mobility","Firepower","Core","Pilot"] }
void function FDRL_CatalogDeactivate() { catalogUI.active=false; catalogUI.mouseTarget=null }
var function FDRL_CatalogChild( string name ) { return Hud_GetChild(catalogUI.content,name) }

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
    catalogUI.pane = Hud_GetChild(menu,"CatalogPane")
    catalogUI.content = Hud_GetChild(catalogUI.pane,"CatalogContent")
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
        { if(catalogUI.active) FDRL_Tint(catalogUI.menu,"CategoryFill"+category,FDRL_MenuColor(),0.45) })
        AddButtonEventHandler(Hud_GetChild(menu,"Category"+i),UIE_LOSE_FOCUS,void function(var button) : (category)
        { if(catalogUI.active) FDRL_Tint(catalogUI.menu,"CategoryFill"+category,FDRL_MenuColor(),catalogUI.category==category ? 0.28 : 0.08) })
        AddButtonEventHandler(Hud_GetChild(menu,"Category"+i),UIE_CLICK,void function(var button) : (category)
        { FDRL_CatalogCategory(category) })
        var button=Hud_GetChild(menu,"Category"+i)
        Hud_SetNavUp(button,Hud_GetChild(menu,i==0 ? "Tab2" : "Category"+(i-1)))
        Hud_SetNavDown(button,Hud_GetChild(menu,i==4 ? "Tab2" : "Category"+(i+1)))
        button.SetNavRight(FDRL_CatalogChild("Catalog0"))
    }
    for ( int i=0; i<FDRL_CATALOG_SLOTS; i++ )
    {
        int slot = i
        Hud_SetAlpha(FDRL_CatalogChild("Catalog"+i),0)
        RuiSetBool(Hud_GetRui(FDRL_CatalogChild("Catalog"+i)),"isVisible",false)
        AddButtonEventHandler(FDRL_CatalogChild("Catalog"+i),UIE_GET_FOCUS,void function(var button) : (slot) { FDRL_CatalogFocus(slot,true) })
        AddButtonEventHandler(FDRL_CatalogChild("Catalog"+i),UIE_LOSE_FOCUS,void function(var button) : (slot) { FDRL_CatalogFocus(slot,false) })
    }
    AddMouseMovementCaptureHandler(Hud_GetChild(menu,"CatalogScrollCapture"),FDRL_CatalogDrag)
    RegisterButtonPressedCallback(MOUSE_WHEEL_UP,void function(var unused) { FDRL_CatalogScroll(-1) })
    RegisterButtonPressedCallback(MOUSE_WHEEL_DOWN,void function(var unused) { FDRL_CatalogScroll(1) })
    AddMenuEventHandler(menu,eUIEvent.MENU_CLOSE,void function() { catalogUI.mouseTarget=null })
}

void function FDRL_CatalogCategory( int category )
{
    catalogUI.offsets[catalogUI.category] <- catalogUI.scroll
    catalogUI.category = category
    catalogUI.mouseTarget = null
    catalogUI.scroll = category in catalogUI.offsets ? expect float(catalogUI.offsets[category]) : 0.0
    FDRL_DrawCatalog(catalogUI.menu,catalogUI.state,true)
}

string function FDRL_CatalogTargetID( var target )
{
    for ( int i=0; i<catalogUI.visible.len(); i++ )
        if ( target==FDRL_CatalogChild("Catalog"+i) ) return catalogUI.visible[i]
    return ""
}

string function FDRL_CatalogToken()
{
    return catalogUI.state.wave + "|" + catalogUI.state.type + "|" + catalogUI.category + "|" + catalogUI.scroll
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
        if ( !FDRL_CatalogPointerInside(target) ) return
        catalogUI.mouseTarget=target
        catalogUI.mouseID=id
        catalogUI.mouseToken=FDRL_CatalogToken()
    }
    else
    {
        // Wheel scrolling may leave keyboard focus on a clipped card.
        // Reveal it before allowing the next activation to buy it.
        for ( int i=0; i<catalogUI.visible.len(); i++ )
            if ( catalogUI.visible[i]==id )
            {
                if ( !FDRL_CatalogCardInView(i) )
                { FDRL_CatalogReveal(i); return }
            }
        FDRL_CatalogBuyID(id)
    }
}

void function FDRL_CatalogReleased( int key )
{
    catalogUI.held[key] <- false
    if ( key!=MOUSE_LEFT || catalogUI.mouseTarget==null ) return
    var target=catalogUI.mouseTarget
    catalogUI.mouseTarget=null
    if ( !catalogUI.active || GetTopNonDialogMenu()!=catalogUI.menu || target!=GetFocus() ||
        catalogUI.mouseToken!=FDRL_CatalogToken() || catalogUI.mouseID!=FDRL_CatalogTargetID(target) || !FDRL_CatalogPointerInside(target) ) return
    FDRL_CatalogBuyID(catalogUI.mouseID)
}

bool function FDRL_CatalogPointInside( var panel, vector point )
{
    var pos = Hud_GetAbsPos(panel)
    return point.x>=pos[0] && point.y>=pos[1] && point.x<pos[0]+Hud_GetWidth(panel) && point.y<pos[1]+Hud_GetHeight(panel)
}

bool function FDRL_CatalogPointerInside( var target )
{
    vector ornull cursor = NSGetCursorPosition()
    if ( cursor==null ) return false
    vector point = expect vector(cursor)
    return FDRL_CatalogPointInside(catalogUI.pane,point) && FDRL_CatalogPointInside(target,point)
}

void function FDRL_CatalogScroll( int delta )
{
    if ( !catalogUI.active || GetTopNonDialogMenu()!=catalogUI.menu || !catalogUI.state.len() ) return
    FDRL_CatalogPosition(catalogUI.scroll+delta*100*catalogUI.scale)
}

void function FDRL_CatalogFocus( int slot, bool focused )
{
    if ( !catalogUI.active || slot>=catalogUI.visible.len() ) return
    FDRL_CatalogTint("CatalogBorder"+slot,FDRL_MenuColor(),focused ? 1.0 : 0.65)
    // Hover must not make a partially visible row jump under the mouse.
    if ( focused && !catalogUI.positioning && (IsControllerModeActive() || InputIsButtonDown(KEY_UP) || InputIsButtonDown(KEY_DOWN) || InputIsButtonDown(KEY_LEFT) || InputIsButtonDown(KEY_RIGHT) || InputIsButtonDown(KEY_TAB)) )
        FDRL_CatalogReveal(slot)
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
    catalogUI.positioning = true
    FDRL_LayoutShop(menu)
    for ( int i=0; i<5; i++ )
        foreach ( string prefix in ["Category","CategoryFill","CategoryName","CategoryCount","CategoryBonus"] ) Hud_SetVisible(Hud_GetChild(menu,prefix+i),active)
    Hud_SetVisible(catalogUI.pane,active)
    Hud_SetVisible(Hud_GetChild(menu,"CatalogRange"),active)
    foreach ( string name in ["CatalogScrollTrack","CatalogScrollThumb","CatalogScrollCapture"] ) Hud_SetVisible(Hud_GetChild(menu,name),false)
    Hud_SetText(Hud_GetChild(menu,"ShopMessage"),"message" in state ? expect string(state.message) : "")
    Hud_SetVisible(Hud_GetChild(menu,"ShopMessage"),true)
    if ( !active ) { catalogUI.positioning=false; return }
    array<string> categories = FDRL_CatalogCategories()
    for ( int i=0; i<5; i++ )
    {
        string category = categories[i]
        int count = category=="Pilot" ? 0 : expect int(state.counts[category])
        if ( category=="Pilot" ) foreach ( id in state.pilotAugments ) if (FDRL_IsPilotCombo(id)) count=1
        FDRL_ButtonText(menu,"Category"+i,"")
        Hud_SetText(Hud_GetChild(menu,"CategoryName"+i),category)
        FDRL_Tint(menu,"CategoryFill"+i,FDRL_MenuColor(),catalogUI.category==i ? 0.28 : 0.08)
        Hud_SetText(Hud_GetChild(menu,"CategoryCount"+i),category=="Pilot" ? "" : count + " owned   " + (count>=2 ? "[X]" : "[ ]") + " 2   " + (count>=4 ? "[X]" : "[ ]") + " 4")
        Hud_SetText(Hud_GetChild(menu,"CategoryBonus"+i),FDRL_CategoryBonusText(category,count))
    }
    array<string> ids = FDRL_CatalogIDs()
    catalogUI.visible = ids
    int rows = (ids.len()+1)/2
    // Use the actual rounded pixel bounds. Fractional height scaling must not
    // create a subpixel scrollbar for a category whose two rows already fit.
    catalogUI.maxScroll = float(maxint(0,int((rows-1)*catalogUI.rowStep)+int(catalogUI.cardHeight)-Hud_GetHeight(catalogUI.pane)))
    catalogUI.positioning = true
    for ( int i=0; i<FDRL_CATALOG_SLOTS; i++ )
    {
        bool visible = i<ids.len()
        foreach ( string prefix in ["Catalog","CatalogBorder","CatalogFill","CatalogIcon","CatalogTitle","CatalogDescription","CatalogDetails","CatalogState"] ) Hud_SetVisible(FDRL_CatalogChild(prefix+i),visible)
        Hud_SetVisible(FDRL_CatalogChild("CatalogDescription"+i+"Styled"),visible)
        if ( !visible ) continue
        string id = ids[i]
        string blocked = expect string(state.catalog[id])
        FDRL_CatalogTint("CatalogBorder"+i,FDRL_MenuColor(),blocked=="Owned" ? 0.4 : 0.85)
        FDRL_CatalogTint("CatalogFill"+i,<0.07,0.095,0.115>,0.96)
        var icon = Hud_GetRui(FDRL_CatalogChild("CatalogIcon"+i))
        RuiSetImage(icon,"basicImage",StringToAsset(FDRL_CategoryIconPath(categories[catalogUI.category])))
        RuiSetFloat3(icon,"basicImageColor",FDRL_MenuColor())
        RuiSetFloat(icon,"basicImageAlpha",1.0)
        Hud_SetText(FDRL_CatalogChild("CatalogTitle"+i),FDRL_Name(id))
        string details = FDRL_AugmentDetails(id)
        if ( id in state.abilityKeys ) details = "Key: " + FDRL_KeyLabel(expect int(state.abilityKeys[id])) + ". " + details
        FDRL_DrawCardText(catalogUI.content,"CatalogDescription"+i,"CatalogDetails"+i,FDRL_Description(id),details)
        Hud_SetText(FDRL_CatalogChild("CatalogState"+i),"Price: " + state.augmentPrice + (state.augmentPrice==1 ? " coin" : " coins") + " | " + (blocked!="" ? blocked : state.cash<state.augmentPrice ? "Not enough coins." : ""))
        var button = FDRL_CatalogChild("Catalog"+i)
        // Keep read-only cards focusable; purchase guards retain the same card.
        Hud_SetEnabled(button,expect bool(state.canBuy))
        Hud_SetNavUp(button,i<2 ? Hud_GetChild(menu,"Tab2") : FDRL_CatalogChild("Catalog"+(i-2)))
        Hud_SetNavDown(button,i+2<ids.len() ? FDRL_CatalogChild("Catalog"+(i+2)) : Hud_GetChild(menu,"Tab2"))
        button.SetNavLeft(i%2==0 ? Hud_GetChild(menu,"Category"+catalogUI.category) : FDRL_CatalogChild("Catalog"+(i-1)))
        button.SetNavRight(i%2==0 && i+1<ids.len() ? FDRL_CatalogChild("Catalog"+(i+1)) : Hud_GetChild(menu,"Category"+catalogUI.category))
    }
    FDRL_CatalogPosition(catalogUI.scroll)
    catalogUI.positioning = false
    Hud_SetText(Hud_GetChild(menu,"CatalogRange"),ids.len()+" augments")
}

void function FDRL_CatalogPosition( float scroll )
{
    bool wasPositioning = catalogUI.positioning
    catalogUI.positioning = true
    float nextScroll = max(0.0,min(scroll,catalogUI.maxScroll))
    if ( nextScroll!=catalogUI.scroll ) catalogUI.mouseTarget = null
    catalogUI.scroll = nextScroll
    catalogUI.offsets[catalogUI.category] <- catalogUI.scroll
    Hud_SetY(catalogUI.content,-int(catalogUI.scroll))
    // RUI images ignore VGUI parent clipping. Native card fills/borders clip;
    // show the RUI icon only while its whole rectangle is inside the pane.
    for ( int i=0; i<catalogUI.visible.len(); i++ )
    {
        float iconTop = (i/2)*catalogUI.rowStep+16*catalogUI.scale-catalogUI.scroll
        Hud_SetVisible(FDRL_CatalogChild("CatalogIcon"+i),iconTop>=0 && iconTop+30*catalogUI.scale<=Hud_GetHeight(catalogUI.pane))
    }
    var track = Hud_GetChild(catalogUI.menu,"CatalogScrollTrack")
    float height = float(Hud_GetHeight(track))
    float thumbHeight = max(56*catalogUI.scale,height*height/(height+catalogUI.maxScroll))
    float travel = height-thumbHeight
    float y = Hud_GetY(track)+(catalogUI.maxScroll>0 ? travel*catalogUI.scroll/catalogUI.maxScroll : 0.0)
    FDRL_UIRect(Hud_GetChild(catalogUI.menu,"CatalogScrollThumb"),Hud_GetX(track),y,Hud_GetWidth(track),thumbHeight)
    FDRL_UIRect(Hud_GetChild(catalogUI.menu,"CatalogScrollCapture"),Hud_GetX(track)-4*catalogUI.scale,y,26*catalogUI.scale,thumbHeight)
    foreach ( string name in ["CatalogScrollTrack","CatalogScrollThumb","CatalogScrollCapture"] )
        Hud_SetVisible(Hud_GetChild(catalogUI.menu,name),catalogUI.active && catalogUI.maxScroll>0)
    catalogUI.positioning = wasPositioning
}

void function FDRL_CatalogTint( string name, vector color, float alpha )
{
    // RUI uses linear colour; ImagePanel uses display colour. Preserve the palette.
    Hud_SetColor(FDRL_CatalogChild(name),int(pow(color.x,1.0/2.2)*255),int(pow(color.y,1.0/2.2)*255),int(pow(color.z,1.0/2.2)*255),int(alpha*255))
}

void function FDRL_CatalogDrag( int dx, int dy )
{
    if ( !catalogUI.active || GetTopNonDialogMenu()!=catalogUI.menu || catalogUI.maxScroll<=0 ) return
    float travel = float(Hud_GetHeight(Hud_GetChild(catalogUI.menu,"CatalogScrollTrack"))-Hud_GetHeight(Hud_GetChild(catalogUI.menu,"CatalogScrollThumb")))
    if ( travel>0 ) FDRL_CatalogPosition(catalogUI.scroll-dy*catalogUI.maxScroll/travel)
}

void function FDRL_CatalogReveal( int slot )
{
    float top = float(int((slot/2)*catalogUI.rowStep))
    float height = float(int(catalogUI.cardHeight))
    if ( top<catalogUI.scroll ) FDRL_CatalogPosition(top)
    else if ( top+height>catalogUI.scroll+Hud_GetHeight(catalogUI.pane) )
        FDRL_CatalogPosition(top+height-Hud_GetHeight(catalogUI.pane))
}

bool function FDRL_CatalogCardInView( int slot )
{
    int top = int((slot/2)*catalogUI.rowStep)
    return top>=int(catalogUI.scroll) && top+int(catalogUI.cardHeight)<=int(catalogUI.scroll)+Hud_GetHeight(catalogUI.pane)
}

// Hud sizes are pixels. Resource fonts already scale with the screen height.
void function FDRL_UIRect( var panel, var x, var y, var width, var height )
{
    Hud_SetPos(panel,int(x*1.0),int(y*1.0))
    Hud_SetWidth(panel,int(width*1.0))
    Hud_SetHeight(panel,int(height*1.0))
}

void function FDRL_LayoutShop( var menu )
{
    float s = Hud_GetHeight(menu)/1080.0
    float left = Hud_GetWidth(menu)*0.06
    float width = Hud_GetWidth(menu)*0.88
    FDRL_UIRect(Hud_GetChild(menu,"Title"),left,18*s,width,65*s)
    FDRL_UIRect(Hud_GetChild(menu,"Summary"),left+width-224*s,66*s,224*s,64*s)
    FDRL_UIRect(Hud_GetChild(menu,"ShopCashIcon"),left+width-300*s,64*s,64*s,64*s)
    FDRL_UIRect(Hud_GetChild(menu,"ShopMessage"),left,166*s,width,32*s)
    // Match the native 288x40 store-button proportions; a taller panel
    // stretches its RUI caption vertically.
    float tabHeight=300*s*(40.0/288.0)
    float tabTop=66*s+(64*s-tabHeight)*0.5
    for ( int i=0; i<3; i++ )
        {
        FDRL_UIRect(Hud_GetChild(menu,"Tab"+i),left+i*330*s,tabTop,300*s,tabHeight)
        FDRL_UIRect(Hud_GetChild(menu,"TabLabel"+i),left+i*330*s,tabTop,300*s,tabHeight)
        FDRL_UIRect(Hud_GetChild(menu,"TabAccent"+i),left+i*330*s,130*s,300*s,3*s)
    }
    FDRL_UIRect(Hud_GetChild(menu,"HeaderTop"),left,48*s,width,2*s)
    FDRL_UIRect(Hud_GetChild(menu,"HeaderBottom"),left,146*s,width,2*s)
    for ( int i=0; i<8; i++ )
        foreach ( string prefix in ["Item","ItemAccent"] )
            FDRL_UIRect(Hud_GetChild(menu,prefix+i),left,(230+i*78)*s,width*0.46,68*s)
    FDRL_UIRect(Hud_GetChild(menu,"Detail"),left+width*0.49,230*s,width*0.51,720*s)
    catalogUI.scale = s
    float sideWidth = width*0.25
    float gap = 20*s
    float top = 230*s
    float height = 750*s
    float paneX = left+sideWidth+gap
    float paneWidth = width-sideWidth-gap-36*s
    FDRL_UIRect(catalogUI.pane,paneX,top,paneWidth,height)
    float categoryHeight = (height-4*12*s)/5
    for ( int i=0; i<5; i++ )
    {
        float y = top+i*(categoryHeight+12*s)
        foreach ( string prefix in ["Category","CategoryFill"] )
            FDRL_UIRect(Hud_GetChild(menu,prefix+i),left,y,sideWidth,categoryHeight)
        FDRL_UIRect(Hud_GetChild(menu,"CategoryName"+i),left+14*s,y+8*s,sideWidth-28*s,36*s)
        FDRL_UIRect(Hud_GetChild(menu,"CategoryCount"+i),left+14*s,y+46*s,sideWidth-28*s,30*s)
        FDRL_UIRect(Hud_GetChild(menu,"CategoryBonus"+i),left+14*s,y+78*s,sideWidth-28*s,categoryHeight-80*s)
    }
    catalogUI.cardHeight = 367*s
    catalogUI.rowStep = 383*s
    float cardWidth = (paneWidth-18*s)/2
    for ( int i=0; i<FDRL_CATALOG_SLOTS; i++ )
    {
        float x = (i%2)*(cardWidth+18*s)
        float y = (i/2)*catalogUI.rowStep
        foreach ( string prefix in ["Catalog","CatalogBorder"] ) FDRL_UIRect(FDRL_CatalogChild(prefix+i),x,y,cardWidth,catalogUI.cardHeight)
        FDRL_UIRect(FDRL_CatalogChild("CatalogFill"+i),x+2*s,y+2*s,cardWidth-4*s,catalogUI.cardHeight-4*s)
        FDRL_UIRect(FDRL_CatalogChild("CatalogIcon"+i),x+16*s,y+16*s,30*s,30*s)
        FDRL_UIRect(FDRL_CatalogChild("CatalogTitle"+i),x+56*s,y+12*s,cardWidth-72*s,72*s)
        FDRL_UIRect(FDRL_CatalogChild("CatalogDescription"+i),x+16*s,y+92*s,cardWidth-32*s,96*s)
        FDRL_UIRect(FDRL_CatalogChild("CatalogDetails"+i),x+16*s,y+194*s,cardWidth-32*s,108*s)
        FDRL_UIRect(FDRL_CatalogChild("CatalogState"+i),x+16*s,y+309*s,cardWidth-32*s,56*s)
    }
    FDRL_UIRect(catalogUI.content,0,-catalogUI.scroll,paneWidth,5*catalogUI.rowStep)
    FDRL_UIRect(Hud_GetChild(menu,"CatalogScrollTrack"),paneX+paneWidth+12*s,top,18*s,height)
    FDRL_UIRect(Hud_GetChild(menu,"CatalogRange"),paneX,994*s,paneWidth,34*s)
}

void function FDRL_LayoutReward( var menu )
{
    float s = Hud_GetHeight(menu)/1080.0
    float left = Hud_GetWidth(menu)*0.06
    float width = Hud_GetWidth(menu)*0.88
    float gap = 28*s
    float cardWidth = (width-2*gap)/3
    FDRL_UIRect(Hud_GetChild(menu,"Title"),left,24*s,width,65*s)
    FDRL_UIRect(Hud_GetChild(menu,"Summary"),left,100*s,width,42*s)
    for ( int i=0; i<3; i++ )
    {
        float x = left+i*(cardWidth+gap)
        foreach ( string prefix in ["CardBorder","Select"] ) FDRL_UIRect(Hud_GetChild(menu,prefix+i),x,160*s,cardWidth,770*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardFill"+i),x+4*s,164*s,cardWidth-8*s,762*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardAccent"+i),x+4*s,164*s,cardWidth-8*s,7*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardIcon"+i),x+cardWidth/2-58*s,194*s,116*s,116*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardCategory"+i),x+22*s,334*s,cardWidth-44*s,40*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardTitle"+i),x+22*s,384*s,cardWidth-44*s,88*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardDetail"+i),x+22*s,490*s,cardWidth-44*s,174*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardExtra"+i),x+22*s,680*s,cardWidth-44*s,174*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardProgress"+i),x+22*s,874*s,cardWidth-44*s,44*s)
        foreach ( string prefix in ["Reroll","RerollIcon"] ) FDRL_UIRect(Hud_GetChild(menu,prefix+i),x+cardWidth/2-24*s,946*s,48*s,48*s)
    }
}
