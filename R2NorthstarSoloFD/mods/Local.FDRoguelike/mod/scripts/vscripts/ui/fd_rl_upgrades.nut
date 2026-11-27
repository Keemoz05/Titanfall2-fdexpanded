untyped
globalize_all_functions

struct
{
    var menu
    table state
    int selected=0
    bool active=false
    table held
    int mouseSlot=-1
    string mouseToken=""
    int feedbackSerial=0
    int hoverSlot=-1
} upgradeUI

array<string> function FDRL_UpgradeStats() { return ["magazine","sprint","ability","meter","pilot","fire_rate"] }

void function FDRL_InitUpgradeTiles(var menu)
{
    upgradeUI.menu=menu
    for(int i=0;i<6;i++)
    {
        int slot=i
        foreach(string name in ["UpgradeSelect"+i,"Item"+i])
        {
            var button=Hud_GetChild(menu,name)
            Hud_SetAlpha(button,0)
            RuiSetBool(Hud_GetRui(button),"isVisible",false)
            AddButtonEventHandler(button,UIE_GET_FOCUS,void function(var target) : (slot) { FDRL_UpgradeFocus(slot) })
        }
    }
    foreach(int key in [MOUSE_LEFT,KEY_ENTER,BUTTON_A])
    {
        RegisterButtonPressedCallback(key,void function(var unused) : (key) { FDRL_UpgradePressed(key) })
        RegisterButtonReleasedCallback(key,void function(var unused) : (key) { FDRL_UpgradeReleased(key) })
    }
    AddMenuEventHandler(menu,eUIEvent.MENU_OPEN,void function() { thread FDRL_UpgradeFeedbackThread() })
    AddMenuEventHandler(menu,eUIEvent.MENU_CLOSE,void function()
    {
        upgradeUI.mouseSlot=-1
        upgradeUI.hoverSlot=-1
        upgradeUI.feedbackSerial++
        FDRL_ControlTooltip(upgradeUI.menu,"UpgradeTip","","")
    })
}

// Use the same pointer bounds as purchases; invisible native focus is unreliable.
void function FDRL_UpgradeFeedbackThread()
{
    int serial=++upgradeUI.feedbackSerial
    while(serial==upgradeUI.feedbackSerial)
    {
        if(upgradeUI.active && GetTopNonDialogMenu()==upgradeUI.menu) FDRL_UpgradeFeedback()
        wait 0.05
    }
}

void function FDRL_UpgradeFeedback()
{
    int hovered=FDRL_UpgradePointerSlot()
    if(hovered>=0 && hovered!=upgradeUI.hoverSlot) FDRL_UpgradeFocus(hovered)
    upgradeUI.hoverSlot=hovered
    var focus=GetFocus()
    int tip=IsControllerModeActive()?-1:FDRL_UpgradePointerSlot(true)
    for(int i=0;i<6;i++)
    {
        bool allowed=FDRL_UpgradeAllowed(i)
        bool focused=focus==Hud_GetChild(upgradeUI.menu,"Item"+i) || focus==Hud_GetChild(upgradeUI.menu,"UpgradeSelect"+i)
        if(tip<0 && focused) tip=i
        bool highlighted=hovered==i || (IsControllerModeActive() && focused)
        bool pressed=highlighted && upgradeUI.mouseSlot==i && (MOUSE_LEFT in upgradeUI.held && expect bool(upgradeUI.held[MOUSE_LEFT]))
        vector fill= !allowed ? <0.018,0.018,0.018> : pressed ? <0.48,0.24,0.015> : highlighted ? <0.30,0.17,0.035> : <0.05,0.05,0.05>
        FDRL_PanelTint(upgradeUI.menu,"UpgradePlusFill"+i,fill,1.0)
        FDRL_PanelTint(upgradeUI.menu,"UpgradePlusBorder"+i,allowed?<1.0,0.48,0.025>:<0.12,0.13,0.14>,highlighted && allowed?1.0:0.55)
        Hud_SetColor(Hud_GetChild(upgradeUI.menu,"UpgradePlus"+i),allowed?255:100,allowed?(highlighted?235:184):100,allowed?(highlighted?185:0):100,255)
    }
    FDRL_ControlTooltip(upgradeUI.menu,"UpgradeTip","Item"+tip,tip>=0?FDRL_UpgradeDescription(tip,upgradeUI.state):"")
}

bool function FDRL_UpgradeAllowed(int slot)
{
    if(!upgradeUI.active || slot<0 || slot>=6 || GetTopNonDialogMenu()!=upgradeUI.menu) return false
    return Hud_IsEnabled(Hud_GetChild(upgradeUI.menu,"Item"+slot))
}

int function FDRL_UpgradePointerSlot(bool wholeTile=false)
{
    vector ornull cursor=NSGetCursorPosition()
    if(cursor==null) return -1
    for(int i=0;i<6;i++)
        if(FDRL_CatalogPointInside(Hud_GetChild(upgradeUI.menu,(wholeTile?"UpgradeSelect":"Item")+i),expect vector(cursor))) return i
    return -1
}

string function FDRL_UpgradeInputToken(int slot)
{
    var state=upgradeUI.state
    return state.wave+"|"+state.type+"|"+slot+"|"+state.ranks[FDRL_UpgradeStats()[slot]]
}

void function FDRL_UpgradePressed(int key)
{
    if(key in upgradeUI.held && upgradeUI.held[key]) return
    upgradeUI.held[key] <- true
    if(!upgradeUI.active || GetTopNonDialogMenu()!=upgradeUI.menu) return
    if(key==MOUSE_LEFT)
    {
        int slot=FDRL_UpgradePointerSlot()
        if(slot>=0) FDRL_UpgradeFocus(slot)
        upgradeUI.mouseSlot=FDRL_UpgradeAllowed(slot)?slot:-1
        if(upgradeUI.mouseSlot>=0) upgradeUI.mouseToken=FDRL_UpgradeInputToken(slot)
        FDRL_UpgradeFeedback()
        return
    }
    var focus=GetFocus()
    for(int i=0;i<6;i++)
        if(focus==Hud_GetChild(upgradeUI.menu,"Item"+i) || focus==Hud_GetChild(upgradeUI.menu,"UpgradeSelect"+i))
        { if(FDRL_UpgradeAllowed(i)) FDRL_ShopClick(i); return }
}

void function FDRL_UpgradeReleased(int key)
{
    upgradeUI.held[key] <- false
    if(key!=MOUSE_LEFT || upgradeUI.mouseSlot<0) return
    int slot=upgradeUI.mouseSlot
    upgradeUI.mouseSlot=-1
    if(upgradeUI.active && GetTopNonDialogMenu()==upgradeUI.menu) FDRL_UpgradeFeedback()
    if(!FDRL_UpgradeAllowed(slot) || FDRL_UpgradePointerSlot()!=slot || upgradeUI.mouseToken!=FDRL_UpgradeInputToken(slot)) return
    FDRL_ShopClick(slot)
}

string function FDRL_UpgradeTotal(int slot,var state)
{
    var ranks=state.ranks
    switch(slot)
    {
        case 0:
            if(state.type=="scorch") return "+"+((ranks.magazine>=2?1:0)+(ranks.magazine>=4?1:0))+" Titan magazine rounds"
            return "+"+(ranks.magazine*20)+"% Titan magazine"
        case 1: return "+"+(ranks.sprint*15)+"% sprint and wallrun speed"
        case 2: return (ranks.ability*8)+"% shorter ability recharge"
        case 3: return "+"+(ranks.meter*20)+"% Core and Titan meter"
        case 4: return (ranks.pilot*8)+"% shorter Pilot reload and recharge"
        case 5: return "+"+(("fire_rate" in ranks?ranks.fire_rate:0)*10)+"% primary fire rate"
    }
    return ""
}

string function FDRL_UpgradeDescription(int slot,var state)
{
    switch(slot)
    {
        case 0: return "Increase Titan magazine size by 20% per point. Scorch gains one round at points 2 and 4."
        case 1: return "Increase sprint speed and Pilot wallrun speed by 15% per point."
        case 2: return "Shorten Titan ability recharge time by 8% per point."
        case 3: return "Gain 20% more Core charge and Titan meter per point."
        case 4: return "Carry up to three grenades and shorten Pilot reload and ability recharge times by 8% per point."
        case 5: return "Fire Titan primary weapons 10% faster per point, up to 50%. Legion spins up and Northstar charges faster too."
    }
    return ""
}

void function FDRL_UpgradeFocus(int slot)
{
    if(!upgradeUI.active || slot<0 || slot>=6) return
    upgradeUI.selected=slot
    for(int i=0;i<6;i++) FDRL_PanelTint(upgradeUI.menu,"UpgradeBorder"+i,i==slot?<1.0,0.48,0.025>:FDRL_MenuColor(),i==slot?0.95:0.12)
}

void function FDRL_PanelTint(var menu,string name,vector color,float alpha)
{
    Hud_SetColor(Hud_GetChild(menu,name),int(pow(color.x,1.0/2.2)*255),int(pow(color.y,1.0/2.2)*255),int(pow(color.z,1.0/2.2)*255),int(alpha*255))
}

void function FDRL_DrawUpgradeTiles(var menu,table state,bool active)
{
    upgradeUI.state=state
    upgradeUI.active=active
    float s=Hud_GetHeight(menu)/1080.0
    float left=Hud_GetWidth(menu)*0.06
    float width=Hud_GetWidth(menu)*0.88
    float top=230*s
    float gap=20*s
    float tileWidth=(width-3*gap)/4
    float tileHeight=320*s
    foreach(string name in ["UpgradeInfoFill","UpgradeOwnedFill","UpgradeInfoTitle","UpgradeDescription","UpgradeOwnedTitle","UpgradeOwned"])
        Hud_SetVisible(Hud_GetChild(menu,name),false)
    for(int i=0;i<8;i++)
    {
        bool visible=active && i<6
        Hud_SetVisible(Hud_GetChild(menu,"Item"+i),visible)
        Hud_SetVisible(Hud_GetChild(menu,"ItemAccent"+i),false)
        foreach(string prefix in ["UpgradeBorder","UpgradeFill","UpgradeIcon","UpgradeTitle","UpgradePrice","UpgradePlusBorder","UpgradePlusFill","UpgradePlus","UpgradeSelect"])
            Hud_SetVisible(Hud_GetChild(menu,prefix+i),visible)
        if(i>=6)
        {
            Hud_SetEnabled(Hud_GetChild(menu,"Item"+i),false)
            Hud_SetEnabled(Hud_GetChild(menu,"UpgradeSelect"+i),false)
            for(int dot=0;dot<5;dot++) Hud_SetVisible(Hud_GetChild(menu,"UpgradeDot"+i+"_"+dot),false)
            continue
        }
        int rank=FDRL_UpgradeStats()[i] in state.ranks ? expect int(state.ranks[FDRL_UpgradeStats()[i]]) : 0
        int cap=5
        int cost=expect int(state.upgradePrice)
        bool allowed=expect bool(state.canBuy && rank<cap && state.cash>=cost)
        float x=left+(i%4)*(tileWidth+gap)
        float y=top+(i/4)*(tileHeight+gap)
        foreach(string prefix in ["UpgradeBorder","UpgradeSelect"]) FDRL_UIRect(Hud_GetChild(menu,prefix+i),x,y,tileWidth,tileHeight)
        FDRL_UIRect(Hud_GetChild(menu,"UpgradeFill"+i),x+2*s,y+2*s,tileWidth-4*s,tileHeight-4*s)
        FDRL_UIRect(Hud_GetChild(menu,"UpgradeIcon"+i),x+20*s,y+22*s,72*s,72*s)
        FDRL_UIRect(Hud_GetChild(menu,"UpgradeTitle"+i),x+20*s,y+122*s,tileWidth-40*s,112*s)
        FDRL_UIRect(Hud_GetChild(menu,"UpgradePrice"+i),x+20*s,y+266*s,tileWidth-40*s,34*s)
        FDRL_UIRect(Hud_GetChild(menu,"Item"+i),x+tileWidth-70*s,y,70*s,76*s)
        FDRL_UIRect(Hud_GetChild(menu,"UpgradePlusBorder"+i),x+tileWidth-70*s,y,70*s,76*s)
        FDRL_UIRect(Hud_GetChild(menu,"UpgradePlusFill"+i),x+tileWidth-68*s,y+2*s,66*s,72*s)
        FDRL_UIRect(Hud_GetChild(menu,"UpgradePlus"+i),x+tileWidth-70*s,y,70*s,76*s)
        FDRL_ButtonText(menu,"Item"+i,"")
        Hud_SetEnabled(Hud_GetChild(menu,"Item"+i),active && allowed)
        Hud_SetEnabled(Hud_GetChild(menu,"UpgradeSelect"+i),active)
        var tile=Hud_GetChild(menu,"UpgradeSelect"+i)
        Hud_SetNavUp(tile,i<4?Hud_GetChild(menu,"Tab1"):Hud_GetChild(menu,"UpgradeSelect"+(i-4)))
        Hud_SetNavDown(tile,i+4<6?Hud_GetChild(menu,"UpgradeSelect"+(i+4)):Hud_GetChild(menu,"Tab1"))
        tile.SetNavLeft(i%4>0?Hud_GetChild(menu,"UpgradeSelect"+(i-1)):Hud_GetChild(menu,"Tab1"))
        tile.SetNavRight(i%4<3 && i+1<6?Hud_GetChild(menu,"UpgradeSelect"+(i+1)):Hud_GetChild(menu,"Tab2"))
        for(int dot=0;dot<5;dot++)
        {
            var mark=Hud_GetChild(menu,"UpgradeDot"+i+"_"+dot)
            Hud_SetVisible(mark,active && dot<cap)
            FDRL_UIRect(mark,x+(20+dot*38)*s,y+232*s,24*s,24*s)
            var dotRui=Hud_GetRui(mark)
            RuiSetImage(dotRui,"basicImage",$"rui/hud/minimap/compass_icon_small_dot")
            RuiSetFloat3(dotRui,"basicImageColor",dot<rank?<1.0,0.65,0.05>:<0.12,0.13,0.14>)
            RuiSetFloat(dotRui,"basicImageAlpha",1.0)
        }
        if(!active) continue
        FDRL_PanelTint(menu,"UpgradeFill"+i,<0.028,0.028,0.028>,0.98)
        Hud_SetText(Hud_GetChild(menu,"UpgradeTitle"+i),FDRL_UpgradeTileTitle(i,state))
        Hud_SetText(Hud_GetChild(menu,"UpgradePrice"+i),rank>=cap?"OWNED":cost+" coins")
        Hud_SetText(Hud_GetChild(menu,"UpgradePlus"+i),rank>=cap?"":"+")
        Hud_SetColor(Hud_GetChild(menu,"UpgradePlus"+i),allowed?255:100,allowed?184:100,allowed?0:100,255)
        var icon=Hud_GetRui(Hud_GetChild(menu,"UpgradeIcon"+i))
        RuiSetImage(icon,"basicImage",StringToAsset(FDRL_CategoryIconPath(i==1?"Mobility":i==3?"Core":i==4?"Pilot":"Firepower")))
        RuiSetFloat3(icon,"basicImageColor",FDRL_MenuColor())
        RuiSetFloat(icon,"basicImageAlpha",rank>=cap?0.5:1.0)
        var plus=Hud_GetChild(menu,"Item"+i)
        Hud_SetNavUp(plus,i<4?Hud_GetChild(menu,"Tab1"):Hud_GetChild(menu,"Item"+(i-4)))
        Hud_SetNavDown(plus,i+4<6?Hud_GetChild(menu,"Item"+(i+4)):Hud_GetChild(menu,"Tab1"))
        plus.SetNavLeft(i%4>0?Hud_GetChild(menu,"Item"+(i-1)):Hud_GetChild(menu,"Tab1"))
        plus.SetNavRight(i%4<3 && i+1<6?Hud_GetChild(menu,"Item"+(i+1)):Hud_GetChild(menu,"Tab2"))
    }
    Hud_SetVisible(Hud_GetChild(menu,"Detail"),false)
    Hud_SetVisible(Hud_GetChild(menu,"DetailStyled"),false)
    if(!active) FDRL_ControlTooltip(menu,"UpgradeTip","","")
    if(active) Hud_SetNavDown(Hud_GetChild(menu,"Tab1"),Hud_GetChild(menu,"UpgradeSelect0"))
    if(active) FDRL_UpgradeFocus(upgradeUI.selected)
    if(active && GetTopNonDialogMenu()==menu) FDRL_UpgradeFeedback()
}

string function FDRL_UpgradeTileTitle(int slot,var state)
{
    switch(slot)
    {
        case 0: return "MAGAZINE\n"+FDRL_UpgradeTotal(slot,state)
        case 1: return "SPRINT\n"+FDRL_UpgradeTotal(slot,state)
        case 2: return "TITAN ABILITIES\n"+FDRL_UpgradeTotal(slot,state)
        case 3: return "CORE / TITANFALL\n"+FDRL_UpgradeTotal(slot,state)
        case 4: return "PILOT TRAINING\n"+FDRL_UpgradeTotal(slot,state)
        case 5: return "FIRE RATE\n"+FDRL_UpgradeTotal(slot,state)
    }
    return ""
}
