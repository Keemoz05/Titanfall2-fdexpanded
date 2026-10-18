// Appended to EntityStatus only in the disposable test profile.
global function FDStatus_EntityVerify
void function FDStatus_EntityVerify(int stage)
{
    FDStatus_Check(file.entityStatus!=null && Hud_IsVisible(file.entityStatus),"EntityStatus panel missing: hide="+file.shouldHide+" menu="+clGlobal.isMenuOpen+" dialog="+clGlobal.isSoloDialogMenuOpen+" spectating="+clGlobal.isSpectating+" state="+GetGameState()+" flags="+GetLocalClientPlayer().GetCinematicEventFlags())
    FDStatus_Check(file.visibleRows==3,"Expected three NPC rows, got "+file.visibleRows)
    var aegis=HudElement("FDRLAegisTitle")
    float scale=float(Hud_GetWidth(HudElement("FDRLAegisTrack")))/300.0
    FDStatus_Check(Hud_GetAbsY(aegis)>=int(400.0*scale),"Aegis overlaps the native Pilot radar region")
    FDStatus_Check(Hud_GetAbsY(HudElement("FDRLAegisBar"))+Hud_GetHeight(HudElement("FDRLAegisBar"))<Hud_GetAbsY(HudElement("EntityStatusTitle",file.entityStatus)),"AI panel overlaps the Aegis block")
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
    }
    for(int i=0;i<3;i++)
    {
        var bar=HudElement("EntityStatusBar"+i,file.entityStatus)
        FDStatus_Check(Hud_IsVisible(bar),"Friendly row hidden")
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
