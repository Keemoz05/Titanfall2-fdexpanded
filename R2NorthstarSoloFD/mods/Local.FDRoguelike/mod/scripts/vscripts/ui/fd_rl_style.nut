untyped

global function FDRL_MenuColor
global function FDRL_DrawStyledText
global function FDRL_DrawCardText
global function FDRL_TextStyle

struct { table signatures } styledText

vector function FDRL_MenuColor() { return <0.89,0.91,0.92> }

int function FDRL_TextStyle( string text, int start, string word )
{
    // Inline emphasis uses real Default/DefaultBold labels. Keep penalties
    // neutral so a drawback is never presented as a gold benefit.
    array<string> abilities = ["VTOL Flight","Northstar's Flight","Tone's Particle Wall","Monarch's Energy Siphon","Scorch's Heat Shield","Ion's Vortex Shield","Northstar's Tether Trap","Ronin's Phase Dash","Ronin's Arc Wave","Scorch's Fire Wall","Ion's Laser Shot","Northstar's Cluster Missile","Ion's Tripwire","Electric Smoke","Amped Weapons","Pulse Blade","Holo Pilot","Phase Shift","Stim","Grapple","Cloak","XO-16","Leadwall"]
    array<string> buffs = ["one extra dash charge","50% longer","50% faster","40% farther","less damage for","10% more","50% more damage","two extra batteries","twice as fast","twice as much","refills your Titan's shields","refill its shields","two friendly rocket drones","one battery","once more without spending charge","Double health/tactical recharge","unlimited reserves","3 throws"]
    array<string> penalties = ["25% less damage","25% less time","Half duration/damage","half damage","half shields","half power","no heal or upgrade"]
    int style = word.find("%")!=null ? 2 : 0
    foreach ( int index, array<string> phrases in [abilities,buffs,penalties] )
        foreach ( string phrase in phrases )
        {
            int search=0
            while ( search<text.len() )
            {
                var at=text.find(phrase,search)
                if ( at==null ) break
                int matchAt=expect int(at)
                if ( start>=matchAt && start<matchAt+phrase.len() ) style=index==1 ? 2 : 1
                search=matchAt+phrase.len()
            }
        }
    return style
}

void function FDRL_DrawStyledText( var textOwner, string name, string text )
{
    FDRL_DrawStyledParts(textOwner,name,text,"",0,-1)
}

void function FDRL_DrawCardText( var textOwner, string name, string detailName, string text, string details )
{
    var first=Hud_GetChild(textOwner,name)
    var second=Hud_GetChild(textOwner,detailName)
    Hud_SetText(second,details)
    Hud_SetVisible(second,false)
    int delta=Hud_GetY(second)-Hud_GetY(first)
    FDRL_DrawStyledParts(textOwner,name,text,details,delta,delta+Hud_GetHeight(second))
}

void function FDRL_DrawStyledParts( var textOwner, string name, string text, string details, int detailY, int paneHeight )
{
    var original=Hud_GetChild(textOwner,name)
    Hud_SetText(original,text)
    Hud_SetVisible(original,false)
    var pane=Hud_GetChild(textOwner,name+"Styled")
    FDRL_UIRect(pane,Hud_GetX(original),Hud_GetY(original),Hud_GetWidth(original),Hud_GetHeight(original))
    if(paneHeight>0) Hud_SetHeight(pane,paneHeight)
    Hud_SetVisible(pane,text!="")
    string signature=text+"|"+details+"|"+detailY+"|"+Hud_GetWidth(pane)+"|"+Hud_GetHeight(pane)+"|"+Hud_GetHeight(GetMenu("FDRLShopMenu"))
    if ( pane in styledText.signatures && styledText.signatures[pane]==signature ) return
    int limit=name=="Detail" ? 16 : 12
    for ( int i=0; i<limit; i++ )
        foreach ( string prefix in ["Text","Bold"] ) Hud_SetVisible(Hud_GetChild(pane,prefix+i),false)
    if ( text=="" ) { styledText.signatures[pane] <- signature; return }
    float scale=Hud_GetHeight(GetMenu("FDRLShopMenu"))/1080.0
    float lineHeight=30*scale
    float x=0.0,y=0.0
    string run=""
    int runStyle=-1,offset=0
    array<int> used=[0,0]
    float runX=0.0
    // Measure actual game glyphs. A constant letter width breaks wrapping at
    // smaller resolutions and with proportional bold ability names.
    var measure=Hud_GetChild(pane,"Measure")
    var measureBold=Hud_GetChild(pane,"MeasureBold")
    Hud_SetText(measure,"a a")
    float space=float(Hud_GetTextWidth(measure))
    Hud_SetText(measure,"aa")
    space-=float(Hud_GetTextWidth(measure))
    foreach ( int part, string paragraph in [text,details] )
    {
      offset=0
      // A long bold description may wrap onto another line. Move its useful
      // controls/details down instead of drawing over that final line.
      if(part==1) y=max(float(detailY),y+12*scale)
      foreach ( string line in split(paragraph,"\n") )
      {
        foreach ( string word in split(line," ") )
        {
            var found=paragraph.find(word,offset)
            int start=found==null ? offset : expect int(found)
            int style=FDRL_TextStyle(paragraph,start,word)
            var metric=style==0 ? measure : measureBold
            Hud_SetText(metric,word)
            float width=float(Hud_GetTextWidth(metric))
            bool wrap=x>0 && x+width>Hud_GetWidth(pane)
            if ( run!="" && (wrap || style!=runStyle) )
            {
                FDRL_StyledRun(pane,used,limit,run,runStyle,runX,y,lineHeight)
                run=""
            }
            if ( wrap ) { x=0.0; y+=lineHeight }
            if ( run=="" ) { runX=x; runStyle=style }
            run+=(run=="" ? "" : " ")+word
            x+=width+space
            offset=start+word.len()
        }
        if ( run!="" ) FDRL_StyledRun(pane,used,limit,run,runStyle,runX,y,lineHeight)
        run=""; x=0.0; y+=lineHeight
      }
    }
    styledText.signatures[pane] <- signature
}

void function FDRL_StyledRun( var pane, array<int> used, int limit, string text, int style, float x, float y, float lineHeight )
{
    int font=style==0 ? 0 : 1
    int slot=used[font]++
    if ( slot>=limit ) throw "FD inline text exceeds native label pool: "+text
    var label=Hud_GetChild(pane,(style==0 ? "Text" : "Bold")+slot)
    FDRL_UIRect(label,x,y,Hud_GetWidth(pane)-x,lineHeight)
    Hud_SetText(label,text)
    Hud_SetColor(label,style==2 ? 255 : 226,style==2 ? 184 : 229,style==2 ? 0 : 230,255)
    Hud_SetVisible(label,true)
}
