// Appended to EntityStatus only in the disposable test profile.
global function FDStatus_EntityVerify
void function FDStatus_EntityVerify(int stage)
{
    FDStatus_Check(file.entityStatus!=null && Hud_IsVisible(file.entityStatus),"EntityStatus panel missing: hide="+file.shouldHide+" menu="+clGlobal.isMenuOpen+" dialog="+clGlobal.isSoloDialogMenuOpen+" spectating="+clGlobal.isSpectating+" state="+GetGameState()+" flags="+GetLocalClientPlayer().GetCinematicEventFlags())
    FDStatus_Check(file.visibleRows==3,"Expected three NPC rows, got "+file.visibleRows)
    var title=HudElement("EntityStatusTitle",file.entityStatus)
    float scale=float(Hud_GetWidth(HudElement("EntityStatusBar0",file.entityStatus)))/300.0
    bool titanView=GetLocalViewPlayer().IsTitan()
    float top=70.0
    FDStatus_Check(Hud_GetAbsX(title)>GetScreenSize()[0]/2 && fabs(Hud_GetAbsY(title)-top*scale)<2.0,"Teammates is not at the top right below native wave/health HUD")
    FDStatus_Check(Hud_GetAbsX(title)>GetScreenSize()[0]*0.7,"Teammates is too close to the middle of the screen")
    FDStatus_Check(Hud_GetAbsX(title)+Hud_GetWidth(title)<=GetScreenSize()[0],"Teammates title extends past the right edge")
    FDStatus_Check(GetScreenSize()[0]-Hud_GetAbsX(title)-Hud_GetWidth(title)<=40.0*scale,"Friendly stats leave too much space at the right edge")
    var background=HudElement("EntityStatusBg",file.entityStatus)
    FDStatus_Check(!Hud_IsVisible(title) && !Hud_IsVisible(background) && Hud_GetHeight(title)==0,"Friendly stats still have a heading/background container")
    FDStatus_Check(fabs(Hud_GetAbsY(HudElement("EntityStatusBar0",file.entityStatus))-top*scale)<2.0,"First friendly row does not start with the information tooltip")
    if(titanView) FDStatus_Check(Hud_GetAbsX(title)-10.0*scale>GetScreenSize()[0]/2+100.0*scale,"Teammates crosses Titan aiming reticle")
    int active=0,waiting=0
    foreach(var row in file.friendlyRows)
    {
        FDStatus_Check(row!=null,"Missing friendly slot")
        if(row.health>0) active++
        else if(row.remaining>0) waiting++
    }
    FDStatus_Check(stage==2 ? active==2 && waiting==1 : active==3,"Friendly alive/waiting state mismatch")
    if(stage==1)
    {
        foreach(var row in file.friendlyRows) FDStatus_Check(row.health<row.maximum && row.shield<=row.shieldMax,"Damaged NPC values not received")
        file.shouldHide=true
        FDStatus_Check(!ShowDrawHud(),"EntityStatus ignores scoreboard hide")
        file.shouldHide=false
        clGlobal.isMenuOpen=true
        FDStatus_Check(!ShowDrawHud(),"EntityStatus ignores open menus")
        clGlobal.isMenuOpen=false
        clGlobal.isSoloDialogMenuOpen=true
        FDStatus_Check(!ShowDrawHud(),"EntityStatus ignores dialogs")
        clGlobal.isSoloDialogMenuOpen=false
        string original=GetConVarString("EntityStatus.panel_position")
        vector expected=EntityStatus_PanelPosition(file.entityStatus)
        foreach(string old in ["50 400 4000","50 520 4000","-1 -1 4000"])
        {
            SetConVarString("EntityStatus.panel_position",old)
            FDStatus_Check(Distance(expected,EntityStatus_PanelPosition(file.entityStatus))<0.1,"Old default did not migrate")
        }
        SetConVarString("EntityStatus.panel_position","123 234 4000")
        FDStatus_Check(EntityStatus_PanelPosition(file.entityStatus)==<123,234,4000>,"Custom position was lost")
        SetConVarString("EntityStatus.panel_position",original)
        var first=HudElement("EntityStatusBar0",file.entityStatus)
        int width=Hud_GetWidth(first)
        Hud_SetWidth(first,width/2)
        vector smaller=EntityStatus_PanelPosition(file.entityStatus)
        FDStatus_Check(fabs(smaller.y-expected.y/2.0)<1.0 && fabs((GetScreenSize()[0]-smaller.x)-(GetScreenSize()[0]-expected.x)/2.0)<1.0,"Default position ignores HUD scale")
        Hud_SetWidth(first,width)
        SetConVarInt("EntityStatus.show_teammates",0)
        wait 0.1
        FDStatus_Check(!ShowDrawHud() && !Hud_IsVisible(file.entityStatus),"Off setting did not hide stats immediately")
        FDStatus_Check(file.friendlyRows.len()==3,"Off setting removed friendly state")
        SetConVarInt("EntityStatus.show_teammates",1)
        wait 0.1
        FDStatus_Check(ShowDrawHud() && Hud_IsVisible(file.entityStatus),"On setting did not restore panel immediately")
    }
    for(int i=0;i<3;i++)
    {
        var bar=HudElement("EntityStatusBar"+i,file.entityStatus)
        FDStatus_Check(Hud_IsVisible(bar)==!EntityStatus_InfoCovers(bar),"Friendly row does not yield only to an overlapping information card")
        FDStatus_Check(Hud_GetAbsY(bar)+Hud_GetHeight(bar)<=GetScreenSize()[1],"Friendly row outside screen")
        foreach(string name in ["EntityTitle","BarDesc","FriendlyDetail"])
        {
            var label=Hud_GetChild(bar,name)
            if(Hud_IsVisible(label)) FDStatus_Check(Hud_GetTextWidth(label)<=Hud_GetWidth(label),"Friendly label clipped: "+name)
        }
        if(i<2)
        {
            var detail=Hud_GetChild(bar,"FriendlyDetail")
            var next=Hud_GetChild(HudElement("EntityStatusBar"+(i+1),file.entityStatus),"EntityTitle")
            FDStatus_Check(Hud_GetAbsY(detail)+Hud_GetHeight(detail)<=Hud_GetAbsY(next),"Shield text overlaps the next NPC name")
        }
    }
}
