untyped
globalize_all_functions

// Better Titan Kits end-to-end checks (Homestead, solo, hidden).
// Each section spawns a real Titan with the kit through the native loadout
// path, lets Better Kits and FD Expanded tick, then checks the kit's weapon
// settings and drives the real weapon scripts (bolts, shield, phase, sonar,
// thermite, Auto-Titan AI). A failed check prints "[FD-BK] FAIL" and the
// remaining sections still run. Physical input, feel and LAN stay player checks.

struct
{
    vector spawn
    float spawnYaw = 0.0
    int fails = 0
    table base = {}
} file

void function FDBK_Check(var ok,string message)
{
    if(ok) print("[FD-BK] PASS "+message)
    else { file.fails++; print("[FD-BK] FAIL "+message) }
}
void function FDBK_Info(string message) { print("[FD-BK] INFO "+message) }

#if UI
bool fdBkStarted=false
void function FDBK_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDBK_Start() })
}
void function FDBK_Start()
{
    if(fdBkStarted) return
    fdBkStarted=true
    wait 3.0
    try
    {
        if(FDRL_ProfileNeedsChoice())
        {
            FDRL_CreateProfileChoice(false)
            waitthread FDRL_ProfileSubmitName()
        }
        while(FDRL_ProfileChanging()) WaitFrame()
        CloseAllDialogs()
        FDSolo_Open(null)
        SetConVarInt("fd_solo_port",GetConVarInt("fd_bk_port"))
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist","fd_easy")
        FDSolo_Start()
        print("[FD-BK] PASS UI launch")
    }
    catch(ex) { print("[FD-BK] FAIL UI "+ex); ClientCommand("quit") }
}
#endif

#if CLIENT
void function FDBK_ClientInit()
{
    // The kit text override must replace the stock text.
    table expected = {
        GEAR_TONE_BURST_DESC = "Each shot fires a 3-round burst, with more fire rate and ammo.",
        GEAR_LEGION_GUNSHIELD_DESC = "Stronger Gun Shield with a bar. Melee while it is up.",
        GEAR_ASSAULT_CHIP_DESC = "Smarter Auto-Titan with an extra half health bar and shield recovery."
    }
    bool ok=true
    foreach(token,text in expected)
    {
        string shown=Localize("#"+token)
        if(shown!=text) { ok=false; print("[FD-BK] FAIL CLIENT kit text "+token+" shows: "+shown) }
    }
    if(ok) print("[FD-BK] PASS CLIENT kit text overrides the stock descriptions")
    print("[FD-BK] PASS CLIENT compile")
}
#endif

#if SERVER
void function FDBK_ServerInit()
{
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddCallback_EntitiesDidLoad(void function() { thread FDBK_Run() })
}

// ---- helpers ----

var function FDBK_Var(string name)
{
    var vars=getconsttable().eWeaponVar
    if(!(name in vars)) throw "eWeaponVar."+name+" is not readable"
    return vars[name]
}
float function FDBK_F(entity w,string name) { return w.GetWeaponSettingFloat(FDBK_Var(name)) }
int function FDBK_I(entity w,string name) { return w.GetWeaponSettingInt(FDBK_Var(name)) }
bool function FDBK_Near(float a,float b,float tol) { return fabs(a-b)<=tol }

entity function FDBK_Offhand(entity titan,string cls)
{
    foreach(int slot in [OFFHAND_ORDNANCE,OFFHAND_SPECIAL,OFFHAND_ANTIRODEO,OFFHAND_TITAN_CENTER])
    {
        entity w=titan.GetOffhandWeapon(slot)
        if(IsValid(w) && w.GetWeaponClassName()==cls) return w
    }
    return null
}

void function FDBK_ToPilot(entity player)
{
    if(player.IsTitan())
    {
        entity old=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
        DispatchSpawn(old)
        TitanBecomesPilot(player,old)
        wait 1.0
        if(IsValid(old)) old.Destroy()
    }
    entity pet=player.GetPetTitan()
    if(IsValid(pet)) pet.Destroy()
    WaitFrame()
}

// A real Auto-Titan built from a native loadout with the given kits.
entity function FDBK_Spawn(entity player,string cls,string p1,string p2,vector pos)
{
    TitanLoadoutDef loadout=GetBaseTitanByClassNoPersist(cls)
    loadout.passive1=p1
    loadout.passive2=p2
    entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,loadout,pos,<0,0,0>)
    DispatchSpawn(npc)
    wait 0.3
    return npc
}

entity function FDBK_Become(entity player,string cls,string p1,string p2)
{
    FDBK_ToPilot(player)
    entity npc=FDBK_Spawn(player,cls,p1,p2,file.spawn)
    PilotBecomesTitan(player,npc)
    npc.Destroy()
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    // Every test Titan starts at the same spot and facing, so the test lanes are the same.
    player.SetOrigin(file.spawn)
    player.SetAngles(<0,file.spawnYaw,0>)
    player.SnapEyeAngles(<0,file.spawnYaw,0>)
    player.SetInvulnerable()
    wait 1.2 // Better Kits and FD Expanded both tick
    FDBK_Check(player.IsTitan() && FDRL_TitanType(player)==cls,"player is a live "+cls+" ("+p1+", "+p2+")")
    entity soul=player.GetTitanSoul()
    if(p2!="pas_ronin_autoshift") // Phase Reflex removes this one on purpose
        FDBK_Check(IsValid(soul) && SoulHasPassive(soul,expect int(getconsttable().ePassives[p2.toupper()])),cls+" soul has native kit "+p2)
    return player
}

entity function FDBK_Pet(entity player,string cls,string p1,string p2,vector pos)
{
    FDBK_ToPilot(player)
    entity npc=FDBK_Spawn(player,cls,p1,p2,pos)
    if(player.GetPetTitan()!=npc) player.SetPetTitan(npc)
    wait 1.2
    FDBK_Check(IsAlive(npc) && player.GetPetTitan()==npc && FDRL_TitanType(npc)==cls,"player owns a live "+cls+" Auto-Titan ("+p1+", "+p2+")")
    return npc
}

entity function FDBK_Grunt(vector pos)
{
    entity npc=CreateSoldier(TEAM_IMC,pos,<0,0,0>)
    DispatchSpawn(npc)
    npc.SetEfficientMode(true)
    npc.SetNoTarget(true)
    npc.EnableNPCFlag(NPC_IGNORE_ALL)
    npc.SetMaxHealth(100000)
    npc.SetHealth(100000)
    npc.SetOrigin(pos)
    thread FDBK_Pin(npc,pos)
    return npc
}

void function FDBK_Pin(entity npc,vector pos)
{
    npc.EndSignal("OnDestroy")
    npc.EndSignal("OnDeath")
    while(true)
    {
        if(!("bkPinFree" in npc.s)) { npc.SetOrigin(pos); npc.SetVelocity(<0,0,0>) }
        WaitFrame()
    }
}

entity function FDBK_EnemyTitan(vector pos,bool ignore,bool targetable=false)
{
    entity npc=CreateNPCTitan("titan_atlas",TEAM_IMC,pos,<0,180,0>)
    SetSpawnOption_AISettings(npc,"npc_titan_atlas_tracker")
    DispatchSpawn(npc)
    if(ignore) npc.EnableNPCFlag(NPC_IGNORE_ALL)
    npc.SetNoTarget(!targetable)
    npc.SetMaxHealth(500000)
    npc.SetHealth(500000)
    npc.GetTitanSoul().SetShieldHealth(0)
    return npc
}

// Follows the newest projectile the player owns; records where it ended and
// the nearest NPC at that point.
void function FDBK_TrackBolt(entity player,vector near)
{
    file.base.boltEnd <- near
    file.base.boltHit <- "none"
    WaitFrame()
    entity bolt=null
    foreach(entity p in GetProjectileArrayEx("any",TEAM_ANY,TEAM_ANY,near,1500.0)) if(p.GetOwner()==player) bolt=p
    if(!IsValid(bolt)) { FDBK_Info("no sonar bolt found"); return }
    while(IsValid(bolt)) { file.base.boltEnd <- bolt.GetOrigin(); WaitFrame() }
    entity best=null
    float bestD=300.0
    foreach(entity npc in GetNPCArray()) { float d=Distance(npc.GetWorldSpaceCenter(),expect vector(file.base.boltEnd)); if(d<bestD) { bestD=d; best=npc } }
    file.base.boltHit <- IsValid(best)?best.GetClassName()+" at "+bestD:"none"
}

// A pinned grunt whose distance from center is inside [lo,hi]; tries 12 directions.
entity function FDBK_GruntAt(vector center,float dist,float lo,float hi)
{
    for(int i=0;i<12;i++)
    {
        vector dir=AnglesToForward(<0,i*30.0,0>)
        vector pos=FDBK_Ground(center+dir*dist)
        float d=Distance(center,pos)
        if(d<lo || d>hi) continue
        return FDBK_Grunt(pos)
    }
    FDBK_Check(false,"no ground spot "+lo+"-"+hi+" units from the test point")
    return FDBK_Grunt(FDBK_Ground(center+<dist,0,0>))
}

vector function FDBK_Ground(vector pos) { return OriginToGround(pos+<0,0,400>) }

WeaponPrimaryAttackParams function FDBK_Aim(vector from,vector to)
{
    WeaponPrimaryAttackParams p
    p.pos=from
    p.dir=Normalize(to-from)
    return p
}

bool function FDBK_Pinged(entity ent) { return IsValid(ent) && StatusEffect_Get(ent,eStatusEffect.sonar_detected)>0.0 }

void function FDBK_Clean(array<entity> ents) { foreach(entity e in ents) if(IsValid(e)) e.Destroy() }

void function FDBK_Section(entity player,string name)
{
    print("[FD-BK] INFO ---- "+name+" ----")
}

// ---- run ----

void function FDBK_Run()
{
    entity player
    try
    {
        float deadline=Time()+120.0
        while((GetGameState()!=eGameState.Playing || !GetPlayerArrayOfTeam(TEAM_MILITIA).len()) && Time()<deadline) wait 0.1
        player=GetPlayerArrayOfTeam(TEAM_MILITIA)[0]
        while((!IsAlive(player) || FDRL_Run(player)==null) && Time()<deadline) wait 0.1
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        player.SetInvulnerable()
        file.spawn=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        file.spawnYaw=player.EyeAngles().y
        FDBK_Check(BetterKits_Active(),"Better Kits is active in Frontier Defense")
    }
    catch(ex) { print("[FD-BK] FAIL SERVER setup "+ex); wait 1.0; ServerCommand("quit"); return }

    array<string> sections=["tone","alloys","bulwark","legion_ai","ronin","phase","fuel","scorched","ion","monarch_ai","chip","enemy"]
    string only=GetConVarString("fd_bk_only")
    if(only!="") sections=split(only,",")
    foreach(string section in sections)
    {
        FDBK_Section(player,section)
        try
        {
            switch(section)
            {
                case "tone": FDBK_Tone(player); break
                case "alloys": FDBK_Alloys(player); break
                case "bulwark": FDBK_Bulwark(player); break
                case "legion_ai": FDBK_LegionAI(player); break
                case "ronin": FDBK_Ricochet(player); break
                case "phase": FDBK_Phase(player); break
                case "fuel": FDBK_Fuel(player); break
                case "scorched": FDBK_Scorched(player); break
                case "ion": FDBK_Ion(player); break
                case "monarch_ai": FDBK_MonarchAI(player); break
                case "chip": FDBK_Chip(player); break
                case "enemy": FDBK_Enemy(player); break
                case "diag": FDBK_Diag(player); break
            }
        }
        catch(ex) { file.fails++; print("[FD-BK] FAIL "+section+" stopped with error: "+ex) }
        player.SetInvulnerable()
    }
    print("[FD-BK] DONE SERVER fails="+file.fails)
    if(file.fails==0) print("[FD-BK] PASS SERVER finished")
    wait 1.0
    ServerCommand("quit")
}

// ---- diagnostics: which mod sets the engine accepts; Gun Shield bar while up ----

void function FDBK_TryMods(entity w,string csv)
{
    array<string> mods=[]
    if(csv!="") mods=split(csv,",")
    try { w.SetMods(mods); FDBK_Info(w.GetWeaponClassName()+" SetMods ok ["+csv+"] clip "+w.GetWeaponPrimaryClipCountMax()) }
    catch(ex) { FDBK_Info(w.GetWeaponClassName()+" SetMods FAILED ["+csv+"]: "+ex) }
}

void function FDBK_Diag(entity player)
{
    FDBK_Become(player,"ronin","pas_hyper_core","pas_ronin_arcwave")
    entity gun=player.GetMainWeapons()[0]
    array<string> keep=gun.GetMods()
    FDBK_Info("leadwall mods "+EncodeJSON({items=keep}))
    foreach(string csv in ["","pas_ronin_weapon","bk_ronin_ricochet","pas_ronin_weapon,bk_ronin_ricochet","fdrl_fire_rate_5","fdrl_strafe_50","fdrl_monarch_reload_7","sur_level_3"]) FDBK_TryMods(gun,csv)
    gun.SetMods(keep)
    FDBK_Become(player,"legion","pas_hyper_core","pas_legion_gunshield")
    entity shield=FDBK_Offhand(player,"mp_titanability_gun_shield")
    keep=shield.GetMods()
    FDBK_Info("gun shield mods "+EncodeJSON({items=keep}))
    foreach(string csv in ["bk_legion_bulwark","bk_legion_bulwark,bk_legion_bulwark_up","bk_legion_bulwark,bk_legion_bulwark_broken"]) FDBK_TryMods(shield,csv)
    shield.SetMods(keep)
    wait 0.5
    gun=player.GetMainWeapons()[0]
    shield.SetWeaponPrimaryClipCountAbsolute(120)
    WaitFrame()
    FDBK_Info("down: set clip 120, next frame "+shield.GetWeaponPrimaryClipCount())
    vector forward=AnglesToForward(<0,player.EyeAngles().y,0>)
    OnWeaponPrimaryAttack_gun_shield(shield,FDBK_Aim(player.EyePosition(),player.EyePosition()+forward*100.0))
    for(int i=0;i<12;i++)
    {
        entity sphere=gun.GetWeaponUtilityEntity()
        FDBK_Info("up t="+(i*0.1)+" clip "+shield.GetWeaponPrimaryClipCount()+" sphere "+(IsValid(sphere)?sphere.GetHealth()+" start "+("bkStartHealth" in sphere.s?sphere.s.bkStartHealth:"none"):"none")+" regen "+FDBK_F(shield,"regen_ammo_refill_rate")+" mods "+EncodeJSON({items=shield.GetMods()}))
        wait 0.1
    }
    shield.SetWeaponPrimaryClipCountAbsolute(77)
    WaitFrame()
    FDBK_Info("up: set clip 77, next frame "+shield.GetWeaponPrimaryClipCount())
    OnWeaponPrimaryAttack_gun_shield(shield,FDBK_Aim(player.EyePosition(),player.EyePosition()+forward*100.0))
    wait 0.5
}

// ---- Tone: Burst Loader, Enhanced Tracker Rounds, Pulse Echo ----

void function FDBK_Tone(entity player)
{
    // Baseline: a Tone without a reworked kit.
    FDBK_Become(player,"tone","pas_hyper_core","pas_tone_rockets")
    entity gun=player.GetMainWeapons()[0]
    foreach(string mod in gun.GetMods()) FDBK_Check(mod.find("bk_")!=0,"baseline Tone 40mm has no Better Kits mod ("+mod+")")
    file.base.toneHealth <- player.GetMaxHealth()
    file.base.toneClip <- gun.GetWeaponPrimaryClipCountMax()
    file.base.toneRate <- FDBK_F(gun,"fire_rate")
    file.base.toneDamage <- FDBK_I(gun,"damage_near_value_titanarmor")
    FDBK_Info("baseline Tone: health "+file.base.toneHealth+" clip "+file.base.toneClip+" rate "+file.base.toneRate+" titan dmg "+file.base.toneDamage+" blast "+FDBK_F(gun,"explosion_inner_radius")+"/"+FDBK_F(gun,"explosionradius"))

    // Burst Loader with Assault Chip.
    FDBK_Become(player,"tone","pas_enhanced_titan_ai","pas_tone_burst")
    gun=player.GetMainWeapons()[0]
    FDBK_Check(gun.HasMod("bk_tone_burst") && !gun.HasMod("pas_tone_burst"),"Burst Loader swaps pas_tone_burst for bk_tone_burst")
    FDBK_Check(FDBK_I(gun,"burst_fire_count")==3,"Burst Loader fires 3-round bursts ("+FDBK_I(gun,"burst_fire_count")+")")
    FDBK_Check(FDBK_Near(FDBK_F(gun,"fire_rate"),expect float(file.base.toneRate)*2.857143,0.05),"Burst Loader fire rate is 2.857x stock in the burst ("+FDBK_F(gun,"fire_rate")+")")
    FDBK_Check(gun.GetWeaponPrimaryClipCountMax()==expect int(file.base.toneClip)+6,"Burst Loader adds 6 rounds ("+gun.GetWeaponPrimaryClipCountMax()+")")
    FDBK_Check(!gun.IsChargeWeapon() || FDBK_F(gun,"charge_time")==0.0,"Burst Loader drops the stock charge-up burst")
    float ratio=float(player.GetMaxHealth())/float(expect int(file.base.toneHealth))
    FDBK_Check(FDBK_Near(ratio,1.5,0.02),"Assault Chip gives 1.5x health ("+player.GetMaxHealth()+" vs "+file.base.toneHealth+")")
    FDBK_Check(player.GetHealth()==player.GetMaxHealth(),"Assault Chip's extra bar starts full")

    // Enhanced Tracker Rounds.
    FDBK_Become(player,"tone","pas_hyper_core","pas_tone_weapon")
    gun=player.GetMainWeapons()[0]
    FDBK_Check(gun.HasMod("bk_tone_splasher") && gun.HasMod("pas_tone_weapon"),"Tracker Rounds keeps the stock kit and adds bk_tone_splasher")
    FDBK_Check(FDBK_Near(FDBK_F(gun,"explosion_inner_radius"),100.0,0.5) && FDBK_Near(FDBK_F(gun,"explosionradius"),225.0,0.5),"Tracker Rounds blast is 100/225 ("+FDBK_F(gun,"explosion_inner_radius")+"/"+FDBK_F(gun,"explosionradius")+")")
    FDBK_Check(FDBK_Near(float(FDBK_I(gun,"damage_near_value_titanarmor")),expect int(file.base.toneDamage)*1.2,1.0),"Tracker Rounds direct hits deal 1.2x ("+FDBK_I(gun,"damage_near_value_titanarmor")+")")
    array<string> mods=gun.GetMods()
    mods.append("fd_splasher_rounds")
    gun.SetMods(mods)
    wait 0.8
    FDBK_Check(gun.HasMod("bk_tone_splasher_aegis") && !gun.HasMod("bk_tone_splasher"),"with the Splasher Aegis rank Tracker Rounds uses the Aegis version")
    FDBK_Check(FDBK_Near(FDBK_F(gun,"explosionradius"),281.25,0.5) && FDBK_Near(FDBK_F(gun,"explosion_inner_radius"),125.0,0.5),"with Splasher the blast is 25% bigger ("+FDBK_F(gun,"explosion_inner_radius")+"/"+FDBK_F(gun,"explosionradius")+")")

    FDBK_Echo(player)
}

void function FDBK_Echo(entity player)
{
    FDBK_Become(player,"tone","pas_hyper_core","pas_tone_sonar")
    entity sonar=FDBK_Offhand(player,"mp_titanability_sonar_pulse")
    FDBK_Check(IsValid(sonar) && sonar.HasMod("bk_tone_echo") && sonar.HasMod("pas_tone_sonar"),"Pulse Echo adds bk_tone_echo to Sonar Pulse")
    int perShot=FDBK_I(sonar,"ammo_per_shot")
    int minFire=FDBK_I(sonar,"ammo_min_to_fire")
    int clipMax=sonar.GetWeaponPrimaryClipCountMax()
    FDBK_Info("sonar clip "+clipMax+" per shot "+perShot+" min "+minFire+" speed "+FDBK_F(sonar,"projectile_launch_speed"))
    FDBK_Check(clipMax>=perShot*2 && minFire<=perShot,"Sonar Pulse holds two charges ("+clipMax+"/"+perShot+")")

    vector forward=AnglesToForward(<0,player.EyeAngles().y,0>)
    vector right=AnglesToRight(<0,player.EyeAngles().y,0>)
    vector origin=player.GetOrigin()
    entity a=FDBK_Grunt(FDBK_Ground(origin+forward*500))
    entity b=FDBK_GruntAt(a.GetOrigin(),1600.0,1400.0,1750.0)   // past stock 1250, inside 1875
    entity c=FDBK_GruntAt(a.GetOrigin(),2200.0,2000.0,2500.0)   // outside 1875
    FDBK_Info("echo grunts: b "+Distance(a.GetOrigin(),b.GetOrigin())+" c "+Distance(a.GetOrigin(),c.GetOrigin()))
    wait 0.3

    sonar.SetWeaponPrimaryClipCount(clipMax)
    sonar.SetWeaponChargeFractionForced(0.0)
    vector muzzle=player.EyePosition()+forward*120.0
    var spent=OnWeaponNPCPrimaryAttack_titanability_sonar_pulse(sonar,FDBK_Aim(muzzle,a.GetWorldSpaceCenter()))
    sonar.SetWeaponPrimaryClipCount(sonar.GetWeaponPrimaryClipCount()-expect int(spent)) // the engine spends the ammo
    float fired=Time()
    thread FDBK_TrackBolt(player,muzzle)
    WaitFrame()
    WaitFrame()
    FDBK_Check(sonar.GetWeaponChargeFraction()==0.0 && sonar.GetWeaponPrimaryClipCount()>=minFire,"after one pulse the second charge is ready at once (charge "+sonar.GetWeaponChargeFraction()+", clip "+sonar.GetWeaponPrimaryClipCount()+")")
    wait 1.0
    FDBK_Check(!FDBK_Pinged(a),"no instant ping when the pulse lands")
    while(Time()-fired<3.2) WaitFrame()
    FDBK_Check(FDBK_Pinged(a),"the echo pings the target about 2 s later")
    FDBK_Info("bolt ended "+Distance(expect vector(file.base.boltEnd),a.GetWorldSpaceCenter())+" from a, "+Distance(expect vector(file.base.boltEnd),b.GetOrigin())+" from b; hit "+file.base.boltHit)
    FDBK_Check(FDBK_Pinged(b),"the echo reaches 1600 units (stock 1250)")
    FDBK_Check(!FDBK_Pinged(c),"the echo does not reach 2100 units")
    FDBK_Clean([a,b,c])
    wait 5.5 // let the first pings expire

    // Second charge: stick it to a Titan that then moves.
    entity t=FDBK_EnemyTitan(FDBK_Ground(origin+forward*700),true)
    wait 0.5
    vector near=t.GetWorldSpaceCenter()-forward*300.0 // close in, so the shell cannot miss
    spent=OnWeaponNPCPrimaryAttack_titanability_sonar_pulse(sonar,FDBK_Aim(near,t.GetWorldSpaceCenter()))
    thread FDBK_TrackBolt(player,near)
    sonar.SetWeaponPrimaryClipCount(maxint(0,sonar.GetWeaponPrimaryClipCount()-expect int(spent)))
    WaitFrame()
    WaitFrame()
    FDBK_Check(sonar.GetWeaponChargeFraction()>0.0,"with both charges used Sonar Pulse goes on cooldown")
    wait 0.7
    vector landed=t.GetOrigin()
    vector moved=FDBK_Ground(landed+right*2500)
    t.SetOrigin(moved)
    entity d=FDBK_Grunt(FDBK_Ground(moved+forward*250))
    FDBK_Info("moved Titan "+Distance(landed,t.GetOrigin())+" units; grunt d is "+Distance(landed,d.GetOrigin())+" from the hit and "+Distance(t.GetOrigin(),d.GetOrigin())+" from the Titan")
    wait 2.5
    FDBK_Info("bolt ended "+Distance(expect vector(file.base.boltEnd),landed)+" from where the Titan stood; hit "+file.base.boltHit)
    FDBK_Info("after echo: titan pinged "+FDBK_Pinged(t)+", titan now "+Distance(landed,t.GetOrigin())+" from the hit, d pinged "+FDBK_Pinged(d))
    FDBK_Check(FDBK_Pinged(d),"the echo follows the Titan it stuck to")
    FDBK_Clean([t,d])
}

// ---- Legion: Lightweight Alloys ----

void function FDBK_Alloys(entity player)
{
    FDBK_Become(player,"legion","pas_hyper_core","pas_legion_smartcore")
    entity gun=player.GetMainWeapons()[0]
    float reload0=FDBK_F(gun,"reload_time")
    float zoom0=FDBK_F(gun,"zoom_time_in")
    file.base.legionHealth <- player.GetMaxHealth()
    FDBK_Info("baseline Legion reload "+reload0+" spin-up "+zoom0)

    FDBK_Become(player,"legion","pas_hyper_core","pas_legion_spinup")
    gun=player.GetMainWeapons()[0]
    bool clean=true
    foreach(string mod in gun.GetMods()) if(mod.find("bk_")==0) clean=false
    FDBK_Check(gun.HasMod("pas_legion_spinup") && clean,"Lightweight Alloys works through the native kit mod (Predator Cannon has no free mod slot)")
    FDBK_Check(FDBK_Near(FDBK_F(gun,"reload_time")/reload0,0.769,0.01),"Alloys reloads 30% faster ("+FDBK_F(gun,"reload_time")+")")
    FDBK_Check(FDBK_Near(FDBK_F(gun,"zoom_time_in")/zoom0,0.667,0.01),"Alloys spins up 50% faster ("+FDBK_F(gun,"zoom_time_in")+")")
    var run=FDRL_Run(player)
    run.shared.ranks.fire_rate=5
    wait 1.5
    FDBK_Check(gun.HasMod("fdrl_fire_rate_5") && gun.HasMod("pas_legion_spinup"),"Fire Rate rank 5 and Alloys apply together")
    float z5=FDBK_F(gun,"zoom_time_in")/zoom0
    FDBK_Check(z5>0.40 && z5<0.50,"with 5 ranks spin-up is fast but not instant ("+z5+" of stock)")
    FDBK_Check(FDBK_Near(FDBK_F(gun,"reload_time")/reload0,0.769,0.01),"with 5 ranks the Alloys reload bonus stays")
    run.shared.ranks.fire_rate=0
    wait 1.0
    FDBK_Check(!gun.HasMod("fdrl_fire_rate_5") && FDBK_Near(FDBK_F(gun,"zoom_time_in")/zoom0,0.667,0.01),"Alloys goes back to rank 0")
}

// ---- Legion: Bulwark ----

void function FDBK_Bulwark(entity player)
{
    FDBK_Become(player,"legion","pas_hyper_core","pas_legion_gunshield")
    entity gun=player.GetMainWeapons()[0]
    entity shield=FDBK_Offhand(player,"mp_titanability_gun_shield")
    FDBK_Check(IsValid(shield) && shield.HasMod("bk_legion_bulwark"),"Bulwark adds bk_legion_bulwark to Gun Shield")
    int clipMax=shield.GetWeaponPrimaryClipCountMax()
    FDBK_Info("gun shield clip "+clipMax+" min "+FDBK_I(shield,"ammo_min_to_fire")+" regen "+FDBK_F(shield,"regen_ammo_refill_rate")+" delay "+FDBK_F(shield,"regen_ammo_refill_start_delay"))
    FDBK_Check(FDBK_I(shield,"ammo_min_to_fire")*10<=clipMax+1,"Gun Shield can be raised from 10% of the bar")
    shield.SetWeaponPrimaryClipCountAbsolute(clipMax)
    vector forward=AnglesToForward(<0,player.EyeAngles().y,0>)
    WeaponPrimaryAttackParams p=FDBK_Aim(player.EyePosition(),player.EyePosition()+forward*100.0)

    // Raise.
    OnWeaponPrimaryAttack_gun_shield(shield,p)
    wait 0.5
    entity sphere=gun.GetWeaponUtilityEntity()
    FDBK_Check(gun.e.gunShieldActive && IsValid(sphere),"Gun Shield goes up")
    FDBK_Check(shield.HasMod("bk_legion_bulwark_up") && BetterKits_GunShieldUp(player),"the shield counts as a held shield while up")
    if(!IsValid(sphere)) return
    var radius=sphere.kv.radius
    FDBK_Check(FDBK_Near(expect float(radius.tofloat()),150.0,0.5),"the Bulwark shield is bigger (radius "+radius+", stock 105)")
    FDBK_Check(sphere.GetMaxHealth()==5000,"the Bulwark shield has double health ("+sphere.GetMaxHealth()+")")
    try { FDBK_Check(!player.IsMeleeDisabled(),"melee stays allowed while the shield is up") }
    catch(e0) { FDBK_Info("melee state not readable: "+e0) }
    int clipA=shield.GetWeaponPrimaryClipCount()
    wait 2.0
    int clipB=shield.GetWeaponPrimaryClipCount()
    float drained=float(clipA-clipB)/clipMax
    FDBK_Check(drained>0.18 && drained<0.32,"the bar drains about 1/8 per second while up ("+clipA+" -> "+clipB+")")
    sphere.SetHealth(sphere.GetHealth()-1000)
    wait 0.3
    if(IsValid(sphere))
        FDBK_Check(fabs(float(shield.GetWeaponPrimaryClipCount())/clipMax-float(sphere.GetHealth())/sphere.GetMaxHealth())<0.03,"damage to the shield lowers the bar ("+shield.GetWeaponPrimaryClipCount()+" of "+clipMax+", shield "+sphere.GetHealth()+")")

    // Lower by pressing again.
    int before=shield.GetWeaponPrimaryClipCount()
    OnWeaponPrimaryAttack_gun_shield(shield,p)
    wait 0.4
    FDBK_Check(!gun.e.gunShieldActive && !IsValid(sphere) && !shield.HasMod("bk_legion_bulwark_up"),"pressing again lowers the shield")
    FDBK_Check(!gun.GetForcedADS(),"no stuck forced aim after lowering")
    FDBK_Check(!shield.HasMod("bk_legion_bulwark_broken") && shield.GetWeaponPrimaryClipCount()>=before-clipMax/20,"lowering keeps what was left of the bar ("+before+" -> "+shield.GetWeaponPrimaryClipCount()+")")
    FDBK_Check(!BetterKits_GunShieldUp(player),"the held-shield block ends when lowered")
    int low=shield.GetWeaponPrimaryClipCount()
    wait 2.5
    FDBK_Check(shield.GetWeaponPrimaryClipCount()>low,"the bar recharges after lowering ("+low+" -> "+shield.GetWeaponPrimaryClipCount()+")")

    // Raise again from a partial bar, then break it.
    shield.SetWeaponPrimaryClipCountAbsolute(clipMax/2)
    OnWeaponPrimaryAttack_gun_shield(shield,p)
    wait 0.5
    sphere=gun.GetWeaponUtilityEntity()
    FDBK_Check(gun.e.gunShieldActive && IsValid(sphere),"the shield goes up again from half a bar")
    if(!IsValid(sphere)) return
    FDBK_Check(FDBK_Near(float(sphere.GetHealth()),2200.0,300.0),"a half bar gives a half-health shield ("+sphere.GetHealth()+")")
    player.Server_SetDodgePower(0.0)
    entity attacker=FDBK_EnemyTitan(FDBK_Ground(player.GetOrigin()+forward*1500),true)
    try { sphere.TakeDamage(sphere.GetHealth()+500,attacker,attacker,{damageSourceId=eDamageSourceId.mp_titanweapon_xo16_shorty}) } catch(e1) { FDBK_Info("sphere TakeDamage: "+e1) }
    wait 0.3
    if(IsValid(sphere)) { FDBK_Info("sphere survived direct damage; emptying it"); sphere.SetHealth(1) }
    wait 0.4
    FDBK_Check(!IsValid(sphere) && !gun.e.gunShieldActive,"the shield breaks when empty")
    FDBK_Check(shield.HasMod("bk_legion_bulwark_broken") && shield.GetWeaponPrimaryClipCount()<=clipMax/5,"a broken shield empties the bar ("+shield.GetWeaponPrimaryClipCount()+" after 0.4 s of recharge)")
    FDBK_Check(FDBK_I(shield,"ammo_min_to_fire")>=clipMax,"a broken shield needs a full bar to raise again")
    FDBK_Check(player.GetDodgePower()>=99.0,"breaking the shield gives the dash back ("+player.GetDodgePower()+")")
    FDBK_Check(!gun.GetForcedADS(),"no stuck forced aim after a break")
    shield.SetWeaponPrimaryClipCountAbsolute(clipMax)
    wait 0.6
    FDBK_Check(!shield.HasMod("bk_legion_bulwark_broken") && FDBK_I(shield,"ammo_min_to_fire")*10<=clipMax+1,"a full bar clears the broken state")
    FDBK_Clean([attacker])
}

// ---- Legion: Assault Chip AI ----

void function FDBK_LegionAI(entity player)
{
    vector forward=AnglesToForward(<0,player.EyeAngles().y,0>)
    entity pet=FDBK_Pet(player,"legion","pas_enhanced_titan_ai","pas_legion_smartcore",file.spawn)
    entity gun=pet.GetMainWeapons()[0]
    entity power=FDBK_Offhand(pet,"mp_titanability_power_shot")
    entity enemy=FDBK_EnemyTitan(FDBK_Ground(pet.GetOrigin()+forward*1000),true,true)
    wait 0.5
    try { pet.SetEnemy(enemy) } catch(e0) { FDBK_Info("SetEnemy: "+e0) }
    pet.TakeDamage(10,enemy,enemy,{damageSourceId=eDamageSourceId.mp_titanweapon_xo16_shorty})
    float hit=Time()
    bool raised=false
    while(Time()-hit<2.0 && !raised) { raised=gun.e.gunShieldActive; WaitFrame() }
    FDBK_Check(raised,"an Assault Chip Legion raises Gun Shield when a Titan shoots it")
    float start=Time()
    while(gun.e.gunShieldActive && Time()-start<15.0) WaitFrame()
    FDBK_Check(!gun.e.gunShieldActive,"the AI Gun Shield ends ("+(Time()-start)+" s)")
    bool shot=false
    start=Time()
    float moveAt=0.0
    int tries=0
    if(IsValid(power)) power.SetWeaponPrimaryClipCountAbsolute(power.GetWeaponPrimaryClipCountMax())
    while(Time()-start<16.0 && !shot)
    {
        // Keep the enemy in front of the pet and in range; the pet walks around.
        if(Time()>=moveAt && !pet.CanSee(enemy))
        {
            enemy.SetOrigin(FDBK_Ground(pet.GetOrigin()+AnglesToForward(<0,pet.GetAngles().y+tries*45.0,0>)*1200.0))
            tries++
            moveAt=Time()+1.0
        }
        try { pet.SetEnemy(enemy) } catch(e1) {}
        shot=gun.HasMod("LongRangePowerShot") || gun.HasMod("CloseRangePowerShot")
        WaitFrame()
    }
    FDBK_Info("Legion AI reloading="+gun.IsReloading()+" rounds="+gun.GetWeaponPrimaryClipCount()+" enemy="+pet.GetEnemy()+" canSee="+pet.CanSee(enemy)+" dist="+Distance(pet.GetOrigin(),enemy.GetOrigin())+" power clip "+(IsValid(power)?power.GetWeaponPrimaryClipCount():-1))
    FDBK_Check(shot,"an Assault Chip Legion uses Power Shot on an enemy Titan")
    if(shot)
    {
        start=Time()
        while((gun.HasMod("LongRangePowerShot") || gun.HasMod("CloseRangePowerShot")) && Time()-start<10.0) WaitFrame()
        FDBK_Check(!gun.HasMod("LongRangePowerShot") && !gun.HasMod("CloseRangePowerShot"),"the Legion leaves Power Shot mode ("+(Time()-start)+" s)")
        FDBK_Check(!gun.GetForcedADS() || gun.e.gunShieldActive,"no stuck forced aim after Power Shot")
    }
    // Embark: the extra health bar stays.
    int petMax=pet.GetMaxHealth()
    FDBK_Check(FDBK_Near(float(petMax)/float(expect int(file.base.legionHealth)),1.5,0.02),"the Legion Auto-Titan has 1.5x health ("+petMax+")")
    FDBK_Clean([enemy])
    pet.ClearInvulnerable()
    PilotBecomesTitan(player,pet)
    pet.Destroy()
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    player.SetInvulnerable()
    wait 1.0
    FDBK_Check(player.GetMaxHealth()==petMax,"after embarking the extra health bar stays ("+player.GetMaxHealth()+" vs "+petMax+")")
}

// ---- Ronin: Ricochet Rounds pierce, Phase Reflex ----

// One real Leadwall pellet through a front grunt; returns damage to [front, behind, side].
array<int> function FDBK_PierceShot(entity player)
{
    entity gun=player.GetMainWeapons()[0]
    float yaw=player.EyeAngles().y
    // Try 8 directions until the line to the front grunt is clear.
    for(int i=0;i<8;i++)
    {
        vector forward=AnglesToForward(<0,yaw+i*45.0,0>)
        vector right=AnglesToRight(<0,yaw+i*45.0,0>)
        entity front=FDBK_Grunt(FDBK_Ground(player.GetOrigin()+forward*400))
        // Same height as the front grunt (pinned in place), so the shot is a level line.
        entity back=FDBK_Grunt(front.GetOrigin()+forward*300)
        entity side=FDBK_Grunt(front.GetOrigin()+forward*300+right*150)
        wait 0.4
        vector start=front.GetWorldSpaceCenter()-forward*200.0
        TraceResults tr=TraceLine(start,front.GetWorldSpaceCenter(),[player],TRACE_MASK_SHOT,TRACE_COLLISION_GROUP_NONE)
        if(tr.hitEnt!=front)
        {
            FDBK_Info("pierce lane "+i+" blocked by "+(IsValid(tr.hitEnt)?tr.hitEnt.GetClassName():"world"))
            FDBK_Clean([front,back,side])
            continue
        }
        int hf=front.GetHealth()
        int hb=back.GetHealth()
        int hs=side.GetHealth()
        entity bolt=gun.FireWeaponBolt(start,forward,4400.0,damageTypes.largeCaliber|DF_SHOTGUN,damageTypes.largeCaliber|DF_SHOTGUN,false,0)
        if(!IsValid(bolt)) FDBK_Info("Leadwall bolt was not created")
        wait 1.0
        array<int> result=[hf-front.GetHealth(),hb-back.GetHealth(),hs-side.GetHealth()]
        FDBK_Clean([front,back,side])
        return result
    }
    FDBK_Info("no clear lane for the pierce shot")
    return [0,0,0]
}

void function FDBK_Ricochet(entity player)
{
    FDBK_Become(player,"ronin","pas_hyper_core","pas_ronin_weapon")
    entity gun=player.GetMainWeapons()[0]
    FDBK_Check(gun.HasMod("bk_ronin_ricochet") && gun.HasMod("pas_ronin_weapon"),"Ricochet Rounds adds bk_ronin_ricochet")
    FDBK_Check(FDBK_I(gun,"projectile_ricochet_max_count")==2 && FDBK_Near(FDBK_F(gun,"bolt_bounce_frac"),1.0,0.01),"pellets bounce twice at full speed")
    array<int> dmg=FDBK_PierceShot(player)
    FDBK_Info("pierce damage front "+dmg[0]+" behind "+dmg[1]+" side "+dmg[2])
    FDBK_Check(dmg[0]>0,"the pellet hits the front enemy")
    FDBK_Check(dmg[1]>0 && dmg[1]==dmg[0],"the pellet also hits the enemy behind, for the same damage")
    FDBK_Check(dmg[2]==0,"an enemy off to the side is not hit")
}

void function FDBK_Phase(entity player)
{
    FDBK_Become(player,"ronin","pas_hyper_core","pas_ronin_autoshift")
    entity soul=player.GetTitanSoul()
    FDBK_Check(!SoulHasPassive(soul,ePassives.PAS_RONIN_AUTOSHIFT) && BetterKits_Has(player,"phase"),"Phase Reflex turns off the doomed auto-phase but keeps the kit")
    // Control: without Ricochet Rounds there is no pierce.
    array<int> dmg=FDBK_PierceShot(player)
    FDBK_Check(dmg[0]>0 && dmg[1]==0,"control: without Ricochet Rounds the enemy behind is not hit ("+dmg[0]+"/"+dmg[1]+")")

    entity gun=player.GetMainWeapons()[0]
    entity phase=player.GetOffhandWeapon(OFFHAND_ANTIRODEO)
    entity arc=player.GetOffhandWeapon(OFFHAND_ORDNANCE)
    entity block=player.GetOffhandWeapon(OFFHAND_SPECIAL)
    FDBK_Check(IsValid(phase) && phase.GetWeaponClassName()=="mp_titanability_phase_dash","Ronin has Phase Dash in the defensive slot")
    FDBK_Info("arc "+(IsValid(arc)?arc.GetWeaponClassName():"none")+" block "+(IsValid(block)?block.GetWeaponClassName()+" charge="+block.IsChargeWeapon():"none"))
    gun.SetWeaponPrimaryClipCount(0)
    arc.SetWeaponPrimaryClipCount(0)
    if(IsValid(block) && block.IsChargeWeapon()) block.SetWeaponChargeFractionForced(0.8)
    else if(IsValid(block)) block.SetWeaponPrimaryClipCount(0)
    player.Server_SetDodgePower(0.0)
    vector forward=AnglesToForward(<0,player.EyeAngles().y,0>)
    OnWeaponPrimaryAttack_titanability_phase_dash(phase,FDBK_Aim(player.EyePosition(),player.EyePosition()+forward*100.0))
    WaitFrame()
    FDBK_Check(gun.GetWeaponPrimaryClipCount()==gun.GetWeaponPrimaryClipCountMax(),"Phase Dash reloads the Leadwall")
    FDBK_Check(arc.GetWeaponPrimaryClipCount()==arc.GetWeaponPrimaryClipCountMax(),"Phase Dash resets Arc Wave")
    FDBK_Check(player.GetDodgePower()>=99.0,"Phase Dash resets dash ("+player.GetDodgePower()+")")
    if(IsValid(block) && block.IsChargeWeapon()) FDBK_Check(block.GetWeaponChargeFraction()==0.0,"Phase Dash resets Sword Block")
    else if(IsValid(block)) FDBK_Check(block.GetWeaponPrimaryClipCount()==block.GetWeaponPrimaryClipCountMax(),"Phase Dash resets Sword Block")
    wait 1.5
    // A different weapon calling the hook (as a borrowed power would) does nothing.
    gun.SetWeaponPrimaryClipCount(0)
    BetterKits_PhaseUsed(player,arc)
    FDBK_Check(gun.GetWeaponPrimaryClipCount()==0,"only the Ronin's own Phase Dash triggers Phase Reflex")
}

// ---- Scorch: Fuel for the Fire, Scorched Earth ----

void function FDBK_Fuel(entity player)
{
    FDBK_Become(player,"scorch","pas_hyper_core","pas_scorch_firewall")
    entity wall=FDBK_Offhand(player,"mp_titanweapon_flame_wall")
    entity trap=FDBK_Offhand(player,"mp_titanability_slow_trap")
    FDBK_Check(IsValid(wall) && wall.HasMod("bk_scorch_firewall") && wall.HasMod("pas_scorch_firewall"),"Fuel for the Fire adds bk_scorch_firewall and keeps the stock kit")
    FDBK_Check(IsValid(trap) && trap.HasMod("bk_scorch_trap"),"Fuel for the Fire adds bk_scorch_trap")
    int wallCharges=wall.GetWeaponPrimaryClipCountMax()/FDBK_I(wall,"ammo_per_shot")
    int trapCharges=trap.GetWeaponPrimaryClipCountMax()/FDBK_I(trap,"ammo_per_shot")
    FDBK_Check(wallCharges==2,"Firewall holds 2 charges ("+wall.GetWeaponPrimaryClipCountMax()+"/"+FDBK_I(wall,"ammo_per_shot")+")")
    FDBK_Check(trapCharges==3,"Incendiary Trap holds 3 charges ("+trap.GetWeaponPrimaryClipCountMax()+"/"+FDBK_I(trap,"ammo_per_shot")+")")
    float rate0=FDBK_F(wall,"regen_ammo_refill_rate")
    float delay=FDBK_F(wall,"regen_ammo_refill_start_delay")
    FDBK_Info("firewall regen "+rate0+"/s after "+delay+" s")
    wall.SetWeaponPrimaryClipCount(0)
    wait delay+2.0
    FDBK_Check(wall.GetWeaponPrimaryClipCount()>=int(rate0*1.5),"Firewall keeps recharging (kit mods do not reset it) ("+wall.GetWeaponPrimaryClipCount()+")")
    var run=FDRL_Run(player)
    run.shared.ranks.ability=2
    wait 1.2
    FDBK_Check(wall.HasMod("fdrl_cd_titan_2") && wall.HasMod("bk_scorch_firewall") && FDBK_F(wall,"regen_ammo_refill_rate")>rate0,"cooldown ranks still speed up the 2-charge Firewall ("+FDBK_F(wall,"regen_ammo_refill_rate")+")")
    run.shared.ranks.ability=0
    wait 1.0
}

// Fires one real Thermite Launcher shell; returns the biggest one-frame jump
// in Firewall ammo, Incendiary Trap ammo and dash power.
array<float> function FDBK_ThermiteShot(entity player,vector target)
{
    entity gun=player.GetMainWeapons()[0]
    entity wall=FDBK_Offhand(player,"mp_titanweapon_flame_wall")
    entity trap=FDBK_Offhand(player,"mp_titanability_slow_trap")
    entity heat=FDBK_Offhand(player,"mp_titanweapon_heat_shield")
    if(IsValid(wall)) wall.SetWeaponPrimaryClipCount(0)
    if(IsValid(trap)) trap.SetWeaponPrimaryClipCount(0)
    if(IsValid(heat) && heat.IsChargeWeapon() && player.GetActiveWeapon()!=heat) heat.SetWeaponChargeFractionForced(1.0)
    player.Server_SetDodgePower(0.0)
    WaitFrame()
    vector forward=AnglesToForward(<0,player.EyeAngles().y,0>)
    vector muzzle=player.EyePosition()+forward*150.0
    OnWeaponNpcPrimaryAttack_Meteor(gun,FDBK_Aim(muzzle,target))
    array<float> jump=[0.0,0.0,0.0,0.0]
    float lastWall=IsValid(wall)?float(wall.GetWeaponPrimaryClipCount()):0.0
    float lastTrap=IsValid(trap)?float(trap.GetWeaponPrimaryClipCount()):0.0
    float lastDash=player.GetDodgePower()
    float lastHeat=IsValid(heat)?heat.GetWeaponChargeFraction():0.0
    float start=Time()
    while(Time()-start<2.0)
    {
        WaitFrame()
        float w=IsValid(wall)?float(wall.GetWeaponPrimaryClipCount()):0.0
        float t=IsValid(trap)?float(trap.GetWeaponPrimaryClipCount()):0.0
        float d=player.GetDodgePower()
        float h=IsValid(heat)?heat.GetWeaponChargeFraction():0.0
        jump[0]=max(jump[0],w-lastWall)
        jump[1]=max(jump[1],t-lastTrap)
        jump[2]=max(jump[2],d-lastDash)
        jump[3]=max(jump[3],lastHeat-h)
        lastWall=w; lastTrap=t; lastDash=d; lastHeat=h
    }
    return jump
}

void function FDBK_Scorched(entity player)
{
    FDBK_Become(player,"scorch","pas_hyper_core","pas_scorch_flamecore")
    FDBK_Check(BetterKits_ThermiteDelay(player,1.5,eDamageSourceId.mp_titancore_flame_wave_secondary)==5.0,"Scorched Earth sets Flame Core ground fire to 5 s")
    FDBK_Check(BetterKits_ThermiteDelay(player,1.5,eDamageSourceId.mp_titanweapon_meteor_thermite)==1.5,"other thermite keeps its time")
    entity core=player.GetOffhandWeapon(OFFHAND_EQUIPMENT)
    FDBK_Check(IsValid(core) && core.HasMod("pas_scorch_flamecore"),"Flame Core keeps the stock Scorched Earth mod")

    vector forward=AnglesToForward(<0,player.EyeAngles().y,0>)
    vector right=AnglesToRight(<0,player.EyeAngles().y,0>)
    var run=FDRL_Run(player)
    if(!("evolutions" in run.shared)) run.shared.evolutions <- []
    for(int pass=0;pass<2;pass++)
    {
        bool evo=pass==1
        if(evo) run.shared.evolutions.append("thermite_shields")
        vector pos=FDBK_Ground(player.GetOrigin()+forward*600+right*(evo?300:-300))
        entity inflictor=CreateOncePerTickDamageInflictorHelper(1.5)
        float start=Time()
        entity trail=CreateThermiteTrail(pos,<0,0,0>,player,inflictor,1.5,METEOR_FX_TRAIL,eDamageSourceId.mp_titancore_flame_wave_secondary)
        while(IsValid(trail) && Time()-start<13.0) WaitFrame()
        float life=Time()-start
        float expected=evo?10.0:5.0
        FDBK_Check(FDBK_Near(life,expected,0.4),"Flame Core ground fire lasts about "+expected+" s"+(evo?" with the Scorch Evolution":"")+" ("+life+")")
        if(evo) run.shared.evolutions.fastremovebyvalue("thermite_shields")
    }

    entity target=FDBK_EnemyTitan(FDBK_Ground(player.GetOrigin()+forward*700),true)
    wait 0.5
    array<float> direct=FDBK_ThermiteShot(player,target.GetWorldSpaceCenter())
    FDBK_Info("direct hit jumps: firewall "+direct[0]+" trap "+direct[1]+" dash "+direct[2]+" heat "+direct[3])
    FDBK_Check(direct[2]>=8.0,"a Thermite direct hit cuts the dash cooldown")
    FDBK_Check(direct[1]>=2.5,"a Thermite direct hit cuts the Incendiary Trap cooldown (1 s of its 3/s recharge)")
    FDBK_Check(direct[3]>0.02,"a Thermite direct hit cuts the Thermal Shield cooldown")
    wait 1.0
    array<float> miss=FDBK_ThermiteShot(player,FDBK_Ground(player.GetOrigin()+forward*700-right*900))
    FDBK_Info("ground shot jumps: firewall "+miss[0]+" trap "+miss[1]+" dash "+miss[2]+" heat "+miss[3])
    FDBK_Check(miss[1]<2.5 && miss[2]<8.0,"a shell that hits the ground cuts nothing")
    FDBK_Clean([target])
}

// ---- Ion: Refraction Lens ----

void function FDBK_Ion(entity player)
{
    FDBK_Become(player,"ion","pas_hyper_core","pas_ion_vortex")
    entity gun=player.GetMainWeapons()[0]
    int clip0=gun.GetWeaponPrimaryClipCountMax()
    int cost0=FDBK_I(gun,"shared_energy_cost")
    FDBK_Info("baseline Ion clip "+clip0+" energy "+cost0)
    FDBK_Become(player,"ion","pas_hyper_core","pas_ion_weapon_ads")
    gun=player.GetMainWeapons()[0]
    FDBK_Check(gun.HasMod("bk_ion_capacitors") && gun.HasMod("bk_ion_magazine") && gun.HasMod("pas_ion_weapon_ads"),"Refraction Lens adds bk_ion_capacitors and bk_ion_magazine")
    FDBK_Check(FDBK_I(gun,"shared_energy_cost")==0,"split shots cost no energy ("+FDBK_I(gun,"shared_energy_cost")+")")
    FDBK_Check(gun.GetWeaponPrimaryClipCountMax()==clip0-10,"the magazine holds 10 fewer rounds ("+gun.GetWeaponPrimaryClipCountMax()+")")
    array<string> mods=gun.GetMods()
    mods.append("fd_split_shot_cost")
    gun.SetMods(mods)
    wait 1.0
    FDBK_Check(!gun.HasMod("bk_ion_magazine") && gun.GetWeaponPrimaryClipCountMax()==clip0,"with the split-shot Aegis rank the 10 rounds come back ("+gun.GetWeaponPrimaryClipCountMax()+")")
    FDBK_Check(FDBK_I(gun,"shared_energy_cost")==0,"with the split-shot Aegis rank split shots still cost no energy")
}

// ---- Monarch: Assault Chip AI ----

void function FDBK_MonarchAI(entity player)
{
    vector forward=AnglesToForward(<0,player.EyeAngles().y,0>)
    entity pet=FDBK_Pet(player,"vanguard","pas_enhanced_titan_ai","pas_vanguard_coremeter",file.spawn)
    entity right=pet.GetOffhandWeapon(OFFHAND_RIGHT)
    entity left=pet.GetOffhandWeapon(OFFHAND_LEFT)
    entity rearm=FDBK_Offhand(pet,"mp_titanability_rearm")
    entity siphon=FDBK_Offhand(pet,"mp_titanweapon_stun_laser")
    FDBK_Info("Monarch right "+(IsValid(right)?right.GetWeaponClassName():"none")+" left "+(IsValid(left)?left.GetWeaponClassName():"none")+" rearm "+IsValid(rearm)+" siphon "+IsValid(siphon))
    FDBK_Check(IsValid(right) && IsValid(left) && IsValid(rearm),"the Monarch Auto-Titan has its abilities")
    if(!IsValid(rearm)) return
    rearm.SetWeaponPrimaryClipCount(rearm.GetWeaponPrimaryClipCountMax())
    right.SetWeaponPrimaryClipCount(0)
    left.SetWeaponPrimaryClipCount(0)
    float start=Time()
    while(Time()-start<3.0 && right.GetWeaponPrimaryClipCount()==0) WaitFrame()
    FDBK_Check(right.GetWeaponPrimaryClipCount()>0,"the Monarch uses Rearm when both abilities are on cooldown")
    wait 1.5
    entity enemy=FDBK_EnemyTitan(FDBK_Ground(pet.GetOrigin()+forward*900),true,true)
    entity soul=pet.GetTitanSoul()
    FDBK_Info("Monarch shield "+soul.GetShieldHealth()+"/"+soul.GetShieldHealthMax())
    siphon.SetWeaponPrimaryClipCount(siphon.GetWeaponPrimaryClipCountMax())
    if(siphon.IsChargeWeapon()) siphon.SetWeaponChargeFractionForced(0.0)
    int full=siphon.GetWeaponPrimaryClipCount()
    bool used=false
    start=Time()
    while(Time()-start<5.0 && !used)
    {
        soul.SetShieldHealth(int(soul.GetShieldHealthMax()*0.1))
        try { pet.SetEnemy(enemy) } catch(e0) {}
        used=siphon.GetWeaponPrimaryClipCount()<full
        WaitFrame()
    }
    FDBK_Info("Monarch enemy="+pet.GetEnemy()+" canSee="+pet.CanSee(enemy)+" dist="+Distance(pet.GetOrigin(),enemy.GetOrigin()))
    FDBK_Check(used,"the Monarch uses Energy Siphon on a close Titan when its shield is low")
    FDBK_Clean([enemy])
}

// ---- Assault Chip: Auto-Titan shield recovery ----

void function FDBK_ChipRecovery(entity pet,bool expectRecovery)
{
    entity soul=pet.GetTitanSoul()
    soul.SetShieldHealth(0)
    soul.s.fdrlLastDamageAt <- Time()-8.5
    wait 0.8
    int early=soul.GetShieldHealth()
    wait 2.5
    int late=soul.GetShieldHealth()
    FDBK_Info("shield recovery "+expectRecovery+": "+early+" -> "+late+" of "+soul.GetShieldHealthMax())
    if(expectRecovery)
    {
        FDBK_Check(early==0,"no shield recovery before 10 s without damage")
        FDBK_Check(late>0,"an Assault Chip Auto-Titan recovers shields after 10 s without damage")
    }
    else FDBK_Check(late==0,"control: an Auto-Titan without Assault Chip does not recover shields")
}

void function FDBK_Chip(entity player)
{
    entity pet=FDBK_Pet(player,"tone","pas_enhanced_titan_ai","pas_tone_rockets",file.spawn)
    FDBK_ChipRecovery(pet,true)
    pet=FDBK_Pet(player,"tone","pas_hyper_core","pas_tone_rockets",file.spawn)
    FDBK_ChipRecovery(pet,false)
    // A non-chip pet keeps stock health.
    FDBK_Check(pet.GetMaxHealth()==expect int(file.base.toneHealth),"without Assault Chip health is stock ("+pet.GetMaxHealth()+")")
    FDBK_ToPilot(player)
}

// ---- Enemy Titans stay stock ----

void function FDBK_Enemy(entity player)
{
    vector forward=AnglesToForward(<0,player.EyeAngles().y,0>)
    entity npc=CreateNPCTitan("titan_atlas_tracker",TEAM_IMC,FDBK_Ground(file.spawn+forward*1200),<0,180,0>)
    SetSpawnOption_AISettings(npc,"npc_titan_atlas_tracker")
    npc.ai.titanSpawnLoadout.setFile="titan_atlas_tracker"
    OverwriteLoadoutWithDefaultsForSetFile(npc.ai.titanSpawnLoadout)
    SetSpawnOption_TitanSoulPassive1(npc,"pas_enhanced_titan_ai")
    SetSpawnOption_TitanSoulPassive2(npc,"pas_tone_burst")
    DispatchSpawn(npc)
    npc.EnableNPCFlag(NPC_IGNORE_ALL)
    npc.SetNoTarget(true)
    int health=npc.GetMaxHealth()
    wait 1.5
    entity gun=npc.GetMainWeapons()[0]
    bool clean=true
    foreach(string mod in gun.GetMods()) if(mod.find("bk_")==0) clean=false
    FDBK_Info("enemy Tone passives burst="+SoulHasPassive(npc.GetTitanSoul(),ePassives.PAS_TONE_BURST)+" mods "+EncodeJSON({items=gun.GetMods()}))
    FDBK_Check(clean && !BetterKits_Has(npc,"burst") && !BetterKits_Has(npc,"chip"),"an enemy Tone with the same kits gets no Better Kits changes")
    FDBK_Check(npc.GetMaxHealth()==health,"an enemy Assault Chip Titan gets no extra health")
    FDBK_Clean([npc])
}
#endif
