untyped
globalize_all_functions

const array<string> FDRL_BUFF_IDS = ["slipstream","shield_gate","emergency_thrusters","core_guard","overdrive","extended_operation","ion_flight","legion_wall","heat_shield","vortex_shield","stim","cloak","phase"]

string function FDRL_BuffName(string id)
{
    if(id=="stim") return "STIM"
    if(id=="cloak") return "CLOAK"
    if(id=="phase") return "PHASE SHIFT"
    return FDRL_Name(id).toupper()
}

string function FDRL_BuffIcon(string id)
{
    if(["stim","cloak","phase"].contains(id)) return FDRL_CategoryIconPath("Mobility")
    return FDRL_CategoryIconPath(FDRL_Category(id))
}

#if SERVER
int function FDRL_BuffSoulHandle(entity soul)
{
    return soul.GetEncodedEHandle()
}
#endif

#if SERVER
table fdrlBuffSent

void function FDRL_AddBuff(array rows,string id,var ends,var duration=0.0,bool active=true)
{
    float endTime=FDRL_Number(ends)
    float fullDuration=FDRL_Number(duration)
    if(endTime<=Time()) return
    rows.append({id=id,ends=endTime,duration=max(fullDuration,endTime-Time()),active=active})
}

array function FDRL_ActiveBuffs(entity player)
{
    array rows
    if(!IsAlive(player) || FDRL_IsCleanup() || FDRL_Run(player)==null) return rows
    if(player.IsTitan())
    {
        entity soul=player.GetTitanSoul()
        if(!IsValid(soul)) return rows
        if(FDRL_HasAugment(player,"slipstream") && "fdrlSlipstreamUntil" in soul.s)
            FDRL_AddBuff(rows,"slipstream",soul.s.fdrlSlipstreamUntil,3.0,player.IsSprinting())
        if(FDRL_HasAugment(player,"shield_gate") && "fdrlGateUntil" in soul.s)
            FDRL_AddBuff(rows,"shield_gate",soul.s.fdrlGateUntil,3.0)
        if(FDRL_HasAugment(player,"emergency_thrusters") && "fdrlThrustersUntil" in soul.s)
            FDRL_AddBuff(rows,"emergency_thrusters",soul.s.fdrlThrustersUntil,3.0)
        if(FDRL_HasAugment(player,"core_guard") && "fdrlCoreGuardUntil" in soul.s)
            FDRL_AddBuff(rows,"core_guard",soul.s.fdrlCoreGuardUntil)
        if("fdrlCoreActive" in soul.s && soul.s.fdrlCoreActive && soul.s.fdrlCoreStarted && "fdrlCoreNaturalEnd" in soul.s)
            foreach(string id in ["overdrive","extended_operation"])
                if(FDRL_HasAugment(player,id)) FDRL_AddBuff(rows,id,soul.s.fdrlCoreNaturalEnd)
        if("fdrlHeldShield" in player.s && "fdrlHeldShieldUntil" in player.s)
            FDRL_AddBuff(rows,expect string(player.s.fdrlHeldShield),player.s.fdrlHeldShieldUntil,4.0)
        table powers=FDPowers_BuffState(player)
        FDRL_AddBuff(rows,"ion_flight",powers.flight,6.0)
        FDRL_AddBuff(rows,"legion_wall",powers.wall,6.0)
    }
    else
    {
        if("fdrlStimEndsAt" in player.s && StatusEffect_Get(player,eStatusEffect.speed_boost)>0.0)
            FDRL_AddBuff(rows,"stim",player.s.fdrlStimEndsAt)
        if(IsCloaked(player)) FDRL_AddBuff(rows,"cloak",player.GetCloakEndTime())
    }
    if(player.IsPhaseShifted()) FDRL_AddBuff(rows,"phase",Time()+player.PhaseShiftTimeRemaining())
    return rows
}

void function FDRL_BuffManager()
{
    while(true)
    {
        foreach(entity oldPlayer,var record in clone fdrlBuffSent) if(!IsValid(oldPlayer)) delete fdrlBuffSent[oldPlayer]
        foreach(entity player in GetPlayerArray())
        {
            entity soul=player.GetTitanSoul()
            int context=player.IsTitan() && IsValid(soul) ? FDRL_BuffSoulHandle(soul) : 0
            if(!(player in fdrlBuffSent) || fdrlBuffSent[player].context!=context)
            {
                fdrlBuffSent[player] <- {context=context,rows={}}
                ServerToClientStringCommand(player,"fd_rl_buff "+context+" clear 0 0 0")
            }
            table previous=expect table(fdrlBuffSent[player].rows)
            table next
            foreach(var row in FDRL_ActiveBuffs(player))
            {
                if(row.id in previous && fabs(row.ends-previous[row.id].ends)<0.08)
                    row.duration=previous[row.id].duration
                next[row.id] <- row
                if(!(row.id in previous) || fabs(row.ends-previous[row.id].ends)>=0.08 || row.active!=previous[row.id].active)
                    ServerToClientStringCommand(player,"fd_rl_buff "+context+" "+row.id+" "+format("%.3f",row.ends-Time())+" "+format("%.3f",row.duration)+" "+(row.active?"1":"0"))
            }
            foreach(string id,var row in previous)
                if(!(id in next)) ServerToClientStringCommand(player,"fd_rl_buff "+context+" "+id+" 0 0 0")
            fdrlBuffSent[player].rows=next
        }
        wait 0.1
    }
}
#endif

#if CLIENT
struct
{
    bool ready=false
    int context=0
    table buffs
    array<var> backgrounds
    array<var> icons
    array<var> labels
    array<var> bars
    array<var> tracks
} fdrlBuffHUD

void function FDRL_BuffClientInit()
{
    AddServerToClientStringCommandCallback("fd_rl_buff",FDRL_BuffCommand)
    AddCallback_OnClientScriptInit(FDRL_BuffCreate)
}

void function FDRL_BuffCreate(entity player)
{
    if(fdrlBuffHUD.ready) return
    for(int i=0;i<10;i++)
    {
        fdrlBuffHUD.backgrounds.append(HudElement("FDRLBuffBackground"+i))
        fdrlBuffHUD.icons.append(HudElement("FDRLBuffIcon"+i))
        fdrlBuffHUD.labels.append(HudElement("FDRLBuffName"+i))
        fdrlBuffHUD.bars.append(HudElement("FDRLBuffBar"+i))
        fdrlBuffHUD.tracks.append(HudElement("FDRLBuffTrack"+i))
    }
    fdrlBuffHUD.ready=true
    thread FDRL_BuffRender()
}

void function FDRL_BuffCommand(array<string> args)
{
    if(args.len()!=5) return
    try
    {
        int context=args[0].tointeger()
        string id=args[1]
        if(id=="clear") { fdrlBuffHUD.context=context; fdrlBuffHUD.buffs.clear(); return }
        if(!FDRL_BUFF_IDS.contains(id) || context!=fdrlBuffHUD.context) return
        float remaining=args[2].tofloat(),duration=args[3].tofloat()
        if(remaining<=0.0) { if(id in fdrlBuffHUD.buffs) delete fdrlBuffHUD.buffs[id]; return }
        if(remaining>600.0 || duration<=0.0 || duration>600.0 || !["0","1"].contains(args[4])) return
        float ends=Time()+remaining
        float entered=Time()
        if(id in fdrlBuffHUD.buffs && fabs(ends-fdrlBuffHUD.buffs[id].ends)<0.1 && fdrlBuffHUD.buffs[id].active==(args[4]=="1")) entered=expect float(fdrlBuffHUD.buffs[id].entered)
        fdrlBuffHUD.buffs[id] <- {ends=ends,duration=duration,active=args[4]=="1",entered=entered}
    }
    catch(ex) { print("[FDRL-BUFF] Rejected HUD packet: "+ex) }
}

void function FDRL_BuffRender()
{
    while(true)
    {
        entity player=GetLocalClientPlayer()
        entity soul=IsValid(player)?player.GetTitanSoul():null
        entity packetSoul=fdrlBuffHUD.context!=0?GetEntityFromEncodedEHandle(fdrlBuffHUD.context):null
        bool sameBody=IsValid(player) && player.IsTitan()?IsValid(soul) && packetSoul==soul:fdrlBuffHUD.context==0
        bool visible=IsValid(player) && IsAlive(player) && GetLocalViewPlayer()==player && !clGlobal.showingScoreboard && sameBody
        if(IsValid(player) && !IsAlive(player)) fdrlBuffHUD.buffs.clear()
        int slot=0
        foreach(string id in FDRL_BUFF_IDS)
        {
            if(!(id in fdrlBuffHUD.buffs)) continue
            var buff=fdrlBuffHUD.buffs[id]
            float remaining=expect float(buff.ends)-Time()
            if(remaining<=0.0) { delete fdrlBuffHUD.buffs[id]; continue }
            if(!visible || slot>=fdrlBuffHUD.labels.len()) continue
            int alpha=int(220.0+35.0*sin(min(1.0,(Time()-buff.entered)/0.4)*3.14159265))
            Hud_SetText(fdrlBuffHUD.labels[slot],FDRL_BuffName(id)+"  "+format("%.1fs",remaining)+(buff.active?"":"  SPRINT"))
            Hud_SetColor(fdrlBuffHUD.labels[slot],buff.active?170:255,buff.active?235:190,buff.active?255:100,alpha)
            RuiSetImage(Hud_GetRui(fdrlBuffHUD.icons[slot]),"basicImage",StringToAsset(FDRL_BuffIcon(id)))
            RuiSetFloat(Hud_GetRui(fdrlBuffHUD.icons[slot]),"basicImageAlpha",float(alpha)/255.0)
            Hud_SetWidth(fdrlBuffHUD.bars[slot],maxint(1,int(Hud_GetBaseWidth(fdrlBuffHUD.tracks[slot])*min(1.0,remaining/buff.duration))))
            Hud_SetColor(fdrlBuffHUD.bars[slot],buff.active?110:255,buff.active?225:190,buff.active?255:100,alpha)
            foreach(var element in [fdrlBuffHUD.backgrounds[slot],fdrlBuffHUD.icons[slot],fdrlBuffHUD.labels[slot],fdrlBuffHUD.tracks[slot],fdrlBuffHUD.bars[slot]]) Hud_Show(element)
            slot++
        }
        for(int i=slot;i<fdrlBuffHUD.labels.len();i++)
            foreach(var element in [fdrlBuffHUD.backgrounds[i],fdrlBuffHUD.icons[i],fdrlBuffHUD.labels[i],fdrlBuffHUD.tracks[i],fdrlBuffHUD.bars[i]]) Hud_Hide(element)
        WaitFrame()
    }
}
#endif
