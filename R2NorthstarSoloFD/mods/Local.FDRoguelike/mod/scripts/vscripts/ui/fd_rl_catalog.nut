untyped
globalize_all_functions

const int FDRL_CATALOG_SLOTS = 12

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
        { if(catalogUI.active) FDRL_CatalogPaintCategory(category,true) })
        AddButtonEventHandler(Hud_GetChild(menu,"Category"+i),UIE_LOSE_FOCUS,void function(var button) : (category)
        { if(catalogUI.active) FDRL_CatalogPaintCategory(category,false) })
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
    AddMenuEventHandler(menu,eUIEvent.MENU_CLOSE,void function() { catalogUI.mouseTarget=null })
}

void function FDRL_CatalogPaintCategory(int category,bool focused=false)
{
    bool selected=catalogUI.category==category
    FDRL_Tint(catalogUI.menu,"CategoryFill"+category,focused?<0.10,0.065,0.02>:selected?<0.055,0.04,0.018>:<0.025,0.025,0.025>,0.98)
    Hud_SetColor(Hud_GetChild(catalogUI.menu,"CategoryName"+category),selected||focused?255:225,selected||focused?184:225,selected||focused?0:225,255)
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
{ }

void function FDRL_CatalogFocus( int slot, bool focused )
{
    if ( !catalogUI.active || slot>=catalogUI.visible.len() ) return
    FDRL_CatalogTint("CatalogBorder"+slot,focused?<1.0,0.48,0.025>:FDRL_MenuColor(),focused ? 1.0 : 0.18)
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
    catalogUI.state=state
    catalogUI.active=active
    catalogUI.positioning=true
    FDRL_LayoutShop(menu)
    for(int i=0;i<5;i++)
        foreach(string prefix in ["Category","CategoryFill","CategoryName","CategoryCount","CategoryBonus","CategoryIcon"]) Hud_SetVisible(Hud_GetChild(menu,prefix+i),active)
    Hud_SetVisible(catalogUI.pane,active)
    foreach(string name in ["CatalogRange","CatalogScrollTrack","CatalogScrollThumb","CatalogScrollCapture"]) Hud_SetVisible(Hud_GetChild(menu,name),false)
    Hud_SetText(Hud_GetChild(menu,"ShopMessage"),"message" in state?expect string(state.message):"")
    if(!active) { catalogUI.positioning=false; return }
    array<string> categories=FDRL_CatalogCategories()
    for(int i=0;i<5;i++)
    {
        string category=categories[i]
        int count=category=="Pilot"?0:expect int(state.counts[category])
        FDRL_ButtonText(menu,"Category"+i,"")
        Hud_SetText(Hud_GetChild(menu,"CategoryName"+i),category)
        FDRL_CatalogPaintCategory(i)
        Hud_SetText(Hud_GetChild(menu,"CategoryCount"+i),category=="Pilot"?"":count+" owned   "+(count>=2?"[X]":"[ ]")+" 2   "+(count>=4?"[X]":"[ ]")+" 4")
        Hud_SetText(Hud_GetChild(menu,"CategoryBonus"+i),count>=2?FDRL_CategoryBonusText(category,count):"")
        Hud_SetColor(Hud_GetChild(menu,"CategoryBonus"+i),125,220,160,255)
        RuiSetImage(Hud_GetRui(Hud_GetChild(menu,"CategoryIcon"+i)),"basicImage",category=="Mobility"?$"rui/titan_loadout/tactical/titan_tactical_phase_dash":StringToAsset(FDRL_CategoryIconPath(category)))
        FDRL_Tint(menu,"CategoryIcon"+i,<1,1,1>,0.9)
    }
    array<string> ids=FDRL_CatalogIDs()
    if(ids.len()>FDRL_CATALOG_SLOTS) throw "FD category exceeds the approved 4x3 grid"
    catalogUI.visible=ids
    catalogUI.scroll=0.0
    catalogUI.maxScroll=0.0
    for(int i=0;i<FDRL_CATALOG_SLOTS;i++)
    {
        bool visible=i<ids.len()
        foreach(string prefix in ["Catalog","CatalogBorder","CatalogFill","CatalogIcon","CatalogTitle","CatalogDescription","CatalogState"]) Hud_SetVisible(FDRL_CatalogChild(prefix+i),visible)
        Hud_SetVisible(FDRL_CatalogChild("CatalogDetails"+i),false)
        if(!visible) continue
        string id=ids[i]
        string blocked=expect string(state.catalog[id])
        bool dim=blocked!="" || !state.canBuy || state.cash<state.augmentPrice
        FDRL_CatalogTint("CatalogBorder"+i,FDRL_MenuColor(),dim?0.08:0.18)
        FDRL_CatalogTint("CatalogFill"+i,dim?<0.018,0.018,0.018>:<0.035,0.035,0.035>,0.98)
        var icon=Hud_GetRui(FDRL_CatalogChild("CatalogIcon"+i))
        RuiSetImage(icon,"basicImage",StringToAsset(FDRL_AugmentIcon(id)))
        RuiSetFloat3(icon,"basicImageColor",FDRL_MenuColor())
        RuiSetFloat(icon,"basicImageAlpha",dim?0.35:1.0)
        Hud_SetText(FDRL_CatalogChild("CatalogTitle"+i),FDRL_Name(id))
        Hud_SetText(FDRL_CatalogChild("CatalogDescription"+i),FDRL_Description(id))
        if(id=="pulse_holo" || id=="multi_missiles")
        {
            var description=FDRL_CatalogChild("CatalogDescription"+i)
            Hud_SetY(description,Hud_GetY(FDRL_CatalogChild("Catalog"+i))+int(112*catalogUI.scale))
            Hud_SetHeight(description,int(catalogUI.cardHeight-164*catalogUI.scale))
        }
        if(id=="titanless")
        {
            var description=FDRL_CatalogChild("CatalogDescription"+i)
            Hud_SetY(description,Hud_GetY(FDRL_CatalogChild("Catalog"+i))+int(72*catalogUI.scale))
            Hud_SetHeight(description,int(catalogUI.cardHeight-120*catalogUI.scale))
        }
        foreach(string prefix in ["CatalogTitle","CatalogDescription","CatalogState"]) Hud_SetColor(FDRL_CatalogChild(prefix+i),dim?140:226,dim?140:229,dim?140:230,255)
        Hud_SetText(FDRL_CatalogChild("CatalogState"+i),blocked!=""?blocked:state.augmentPrice+" coins")
        var button=FDRL_CatalogChild("Catalog"+i)
        Hud_SetEnabled(button,true)
        Hud_SetNavUp(button,i<4?Hud_GetChild(menu,"Tab2"):FDRL_CatalogChild("Catalog"+(i-4)))
        Hud_SetNavDown(button,i+4<ids.len()?FDRL_CatalogChild("Catalog"+(i+4)):Hud_GetChild(menu,"Tab2"))
        button.SetNavLeft(i%4==0?Hud_GetChild(menu,"Category"+catalogUI.category):FDRL_CatalogChild("Catalog"+(i-1)))
        button.SetNavRight(i%4!=3 && i+1<ids.len()?FDRL_CatalogChild("Catalog"+(i+1)):Hud_GetChild(menu,"Category"+catalogUI.category))
    }
    catalogUI.positioning=false
}

void function FDRL_CatalogPosition( float scroll )
{
    catalogUI.scroll=0.0
    catalogUI.maxScroll=0.0
    Hud_SetY(catalogUI.content,0)
}

void function FDRL_CatalogTint( string name, vector color, float alpha )
{
    // RUI uses linear colour; ImagePanel uses display colour. Preserve the palette.
    Hud_SetColor(FDRL_CatalogChild(name),int(pow(color.x,1.0/2.2)*255),int(pow(color.y,1.0/2.2)*255),int(pow(color.z,1.0/2.2)*255),int(alpha*255))
}

void function FDRL_CatalogDrag( int dx, int dy )
{ }

void function FDRL_CatalogReveal( int slot )
{ }

bool function FDRL_CatalogCardInView( int slot )
{ return slot>=0 && slot<catalogUI.visible.len(); }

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
    FDRL_UIRect(Hud_GetChild(menu,"ShopSurface"),left-28*s,28*s,width+56*s,994*s)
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
    catalogUI.scale=s
    float sideWidth=width*0.22
    float gap=18*s
    float top=210*s
    float height=744*s
    float paneX=left+sideWidth+gap
    float paneWidth=width-sideWidth-gap
    FDRL_UIRect(catalogUI.pane,paneX,top,paneWidth,height)
    float categoryHeight=(height-4*12*s)/5
    for(int i=0;i<5;i++)
    {
        float y=top+i*(categoryHeight+12*s)
        foreach(string prefix in ["Category","CategoryFill"]) FDRL_UIRect(Hud_GetChild(menu,prefix+i),left,y,sideWidth,categoryHeight)
        FDRL_UIRect(Hud_GetChild(menu,"CategoryIcon"+i),left+12*s,y+8*s,32*s,32*s)
        FDRL_UIRect(Hud_GetChild(menu,"CategoryName"+i),left+54*s,y+8*s,sideWidth-68*s,36*s)
        FDRL_UIRect(Hud_GetChild(menu,"CategoryCount"+i),left+14*s,y+46*s,sideWidth-28*s,30*s)
        FDRL_UIRect(Hud_GetChild(menu,"CategoryBonus"+i),left+14*s,y+78*s,sideWidth-28*s,categoryHeight-80*s)
    }
    catalogUI.cardHeight=(height-2*gap)/3
    catalogUI.rowStep=catalogUI.cardHeight+gap
    float cardWidth=(paneWidth-3*gap)/4
    for(int i=0;i<FDRL_CATALOG_SLOTS;i++)
    {
        float x=(i%4)*(cardWidth+gap)
        float y=(i/4)*catalogUI.rowStep
        foreach(string prefix in ["Catalog","CatalogBorder"]) FDRL_UIRect(FDRL_CatalogChild(prefix+i),x,y,cardWidth,catalogUI.cardHeight)
        FDRL_UIRect(FDRL_CatalogChild("CatalogFill"+i),x+2*s,y+2*s,cardWidth-4*s,catalogUI.cardHeight-4*s)
        FDRL_UIRect(FDRL_CatalogChild("CatalogIcon"+i),x+12*s,y+12*s,52*s,52*s)
        FDRL_UIRect(FDRL_CatalogChild("CatalogTitle"+i),x+76*s,y+10*s,cardWidth-88*s,96*s)
        FDRL_UIRect(FDRL_CatalogChild("CatalogDescription"+i),x+12*s,y+88*s,cardWidth-24*s,catalogUI.cardHeight-140*s)
        FDRL_UIRect(FDRL_CatalogChild("CatalogState"+i),x+12*s,y+catalogUI.cardHeight-44*s,cardWidth-24*s,40*s)
    }
    FDRL_UIRect(catalogUI.content,0,0,paneWidth,height)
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
        foreach ( string prefix in ["CardBorder","Select"] ) FDRL_UIRect(Hud_GetChild(menu,prefix+i),x,160*s,cardWidth,550*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardFill"+i),x+4*s,164*s,cardWidth-8*s,542*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardAccent"+i),x+4*s,164*s,cardWidth-8*s,7*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardIcon"+i),x+cardWidth/2-52*s,190*s,104*s,104*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardCategory"+i),x+22*s,310*s,cardWidth-44*s,36*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardTitle"+i),x+22*s,352*s,cardWidth-44*s,76*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardDetail"+i),x+22*s,440*s,cardWidth-44*s,180*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardExtra"+i),x+22*s,632*s,cardWidth-44*s,30*s)
        FDRL_UIRect(Hud_GetChild(menu,"CardProgress"+i),x+22*s,674*s,cardWidth-44*s,30*s)
        foreach ( string prefix in ["Reroll","RerollIcon"] ) FDRL_UIRect(Hud_GetChild(menu,prefix+i),x+cardWidth/2-24*s,726*s,48*s,48*s)
    }
}
