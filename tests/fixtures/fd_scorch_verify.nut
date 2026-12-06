untyped
globalize_all_functions

// Scorch checks:
// - Magazine ranks on the Thermite Launcher turn on shell-by-shell reload,
//   with and without the FD weapon upgrade. No rank keeps the native reload.
// - The Scorch Evolution makes thermite last 5 seconds longer and keep
//   doing damage (Firewall/Flame Core path and the gun's own thermite).
// - The Scorch Evolution turns the player's gun into the Napalm Launcher:
//   bigger blast and a ring of 12 blobs (24 with Wildfire Launcher).

void function FDScorch_Check(var ok,string message)
{
    if(!ok) throw message
    print("[FD-SCORCH] PASS "+message)
}
void function FDScorch_Info(string message) { print("[FD-SCORCH] INFO "+message) }

#if UI
bool fdScorchStarted=false
void function FDScorch_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDScorch_Start() })
}
void function FDScorch_Start()
{
    if(fdScorchStarted) return
    fdScorchStarted=true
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
        SetConVarInt("fd_solo_port",GetConVarInt("fd_scorch_port"))
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist","fd_easy")
        FDSolo_Start()
        print("[FD-SCORCH] PASS UI launch")
    }
    catch(ex) { print("[FD-SCORCH] FAIL UI "+ex); ClientCommand("quit") }
}
#endif

#if CLIENT
void function FDScorch_ClientInit() { print("[FD-SCORCH] PASS CLIENT compile") }
#endif

#if SERVER
void function FDScorch_ServerInit()
{
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddCallback_EntitiesDidLoad(void function() { thread FDScorch_Run() })
}

array<string> function FDScorch_NativeMods(entity gun,array<string> extra)
{
    array<string> mods
    foreach(string mod in gun.GetMods()) if(mod.find("fdrl_")!=0 && !extra.contains(mod) && mod.find("fd_wpn_upgrade_")!=0) mods.append(mod)
    mods.extend(extra)
    return mods
}

entity function FDScorch_Dummy(vector pos)
{
    entity npc=CreateSoldier(TEAM_IMC,pos,<0,0,0>)
    DispatchSpawn(npc)
    npc.SetEfficientMode(true)
    npc.SetMaxHealth(100000)
    npc.SetHealth(100000)
    npc.SetOrigin(pos)
    return npc
}

// Keep the grunt standing in the fire so only the fire's lifetime matters.
void function FDScorch_Pin(entity npc,vector pos)
{
    npc.EndSignal("OnDestroy")
    while(true) { npc.SetOrigin(pos); npc.SetVelocity(<0,0,0>); WaitFrame() }
}

array<entity> function FDScorch_ThermiteProps(entity owner)
{
    array<entity> props
    foreach(entity prop in GetEntArrayByClass_Expensive("prop_physics")) if(prop.GetOwner()==owner) props.append(prop)
    return props
}

array<entity> function FDScorch_NewProps(entity owner,array<entity> known)
{
    array<entity> props
    foreach(entity prop in FDScorch_ThermiteProps(owner)) if(!known.contains(prop)) props.append(prop)
    return props
}

void function FDScorch_Run()
{
    try
    {
        float deadline=Time()+100.0
        while((GetGameState()!=eGameState.Playing || !GetPlayerArrayOfTeam(TEAM_MILITIA).len()) && Time()<deadline) wait 0.1
        entity player=GetPlayerArrayOfTeam(TEAM_MILITIA)[0]
        while((!IsAlive(player) || FDRL_Run(player)==null) && Time()<deadline) wait 0.1
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        entity old=player.GetPetTitan()
        if(IsValid(old)) old.Destroy()
        vector spawn=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist("scorch"),spawn,<0,0,0>)
        DispatchSpawn(npc)
        wait 0.3
        PilotBecomesTitan(player,npc)
        wait 3.0
        while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
        player.SetInvulnerable()
        FDScorch_Check(player.IsTitan() && FDRL_TitanType(player)=="scorch","player is a live Scorch")

        // --- Magazine ranks and shell-by-shell reload ---
        entity gun=player.GetMainWeapons()[0]
        FDScorch_Check(gun.GetWeaponClassName()=="mp_titanweapon_meteor","Scorch holds the Thermite Launcher")
        var vars=null
        bool canReadSegmented=false
        try { vars=getconsttable().eWeaponVar; canReadSegmented="reload_is_segmented" in vars } catch(e0) {}
        FDScorch_Info("eWeaponVar.reload_is_segmented readable: "+canReadSegmented)

        FDRL_ApplyCapacity(gun,FDScorch_NativeMods(gun,[]),0,true)
        float nativeReload=gun.GetWeaponSettingFloat(eWeaponVar.reload_time)
        FDScorch_Check(gun.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)==1 && fabs(nativeReload-2.4)<0.01,"no magazine rank keeps the native 1-shell, 2.4 s reload")
        if(canReadSegmented) FDScorch_Check(!gun.GetWeaponSettingBool(vars.reload_is_segmented),"no magazine rank keeps the all-at-once reload")

        foreach(int rank in [2,4])
        {
            FDRL_ApplyCapacity(gun,FDScorch_NativeMods(gun,[]),rank,true)
            int clip=gun.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)
            FDScorch_Check(clip==(rank==2?2:3),"rank "+rank+" without FD upgrade gives "+clip+" shells")
            FDScorch_Check(fabs(gun.GetWeaponSettingFloat(eWeaponVar.reload_time)-1.6)<0.01 && fabs(gun.GetWeaponSettingFloat(eWeaponVar.reloadsegment_time_loop)-1.2)<0.01,"rank "+rank+" without FD upgrade uses shell-by-shell reload times")
            if(canReadSegmented) FDScorch_Check(gun.GetWeaponSettingBool(vars.reload_is_segmented),"rank "+rank+" without FD upgrade reloads one shell at a time")
        }
        foreach(string upgrade in ["fd_wpn_upgrade_1","fd_wpn_upgrade_2"])
        {
            FDRL_ApplyCapacity(gun,FDScorch_NativeMods(gun,[upgrade]),4,true)
            int clip=gun.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)
            int expected=upgrade=="fd_wpn_upgrade_1"?4:5
            FDScorch_Check(clip==expected && fabs(gun.GetWeaponSettingFloat(eWeaponVar.reload_time)-1.6)<0.01,"rank 4 with "+upgrade+" gives "+clip+" shells and shell-by-shell reload")
            if(canReadSegmented) FDScorch_Check(gun.GetWeaponSettingBool(vars.reload_is_segmented),"rank 4 with "+upgrade+" stays segmented")
        }
        FDRL_ApplyCapacity(gun,FDScorch_NativeMods(gun,[]),0,true)

        // --- Thermite linger ---
        var run=FDRL_Run(player)
        if(!("evolutions" in run.shared)) run.shared.evolutions <- []
        FDScorch_Check(FDRL_EvolutionThermiteLinger(player)==0.0,"without the Evolution thermite has no bonus")
        FDRL_EvolutionApply(player)
        FDScorch_Check(!gun.HasMod("fd_evo_napalm"),"without the Evolution the gun is the normal Thermite Launcher")
        run.shared.evolutions.append("thermite_shields")
        FDScorch_Check(FDRL_EvolutionThermiteLinger(player)==5.0,"with the Evolution Scorch thermite gets +5 s")
        FDRL_EvolutionApply(player)
        FDScorch_Check(gun.HasMod("fd_evo_napalm"),"with the Evolution the player's gun becomes the Napalm Launcher")
        if(canReadSegmented && "explosionradius" in vars && "explosion_inner_radius" in vars && "explosion_damage" in vars && "explosion_damage_heavy_armor" in vars)
        {
            int light=gun.GetWeaponSettingInt(vars.explosion_damage)
            int heavy=gun.GetWeaponSettingInt(vars.explosion_damage_heavy_armor)
            float inner=gun.GetWeaponSettingFloat(vars.explosion_inner_radius)
            float outer=gun.GetWeaponSettingFloat(vars.explosionradius)
            FDScorch_Info("napalm blast "+light+"/"+heavy+" radius "+inner+"/"+outer)
            FDScorch_Check(light==150 && heavy==600 && fabs(inner-150.0)<0.5 && fabs(outer-450.0)<0.5,"napalm blast is 150/600 with radius 150/450")
        }
        FDScorch_Check(gun.GetWeaponSettingInt(eWeaponVar.ammo_clip_size)==1 && fabs(gun.GetWeaponSettingFloat(eWeaponVar.reload_time)-2.4)<0.01,"napalm keeps native Thermite ammo and reload")

        vector forward=AnglesToForward(<0,player.EyeAngles().y,0>)
        vector pos=OriginToGround(player.GetOrigin()+forward*500.0+<0,0,200>)
        entity dummy=FDScorch_Dummy(pos)
        entity inflictor=CreateOncePerTickDamageInflictorHelper(5.2) // native Firewall
        float start=Time()
        entity trail=CreateThermiteTrail(pos,<0,0,0>,player,inflictor,5.2,METEOR_FX_TRAIL,eDamageSourceId.mp_titanweapon_flame_wall)
        thread FDScorch_Pin(dummy,pos)
        int healthA=0
        int healthB=0
        for(int second=1;second<=9;second++)
        {
            wait 1.0
            FDScorch_Info("t="+second+" s health="+dummy.GetHealth()+" dist="+Distance(dummy.GetOrigin(),pos)+" trail="+IsValid(trail)+" nativeHelper="+IsValid(inflictor))
            if(second==6) { FDScorch_Check(IsValid(trail),"Firewall-path thermite still burns at 6 s (native ends at 5.2 s)"); healthA=dummy.GetHealth() }
            if(second==9) healthB=dummy.GetHealth()
        }
        FDScorch_Check(IsAlive(dummy) && healthB<healthA,"extended thermite keeps doing damage after the native end")
        while(IsValid(trail) && Time()-start<12.0) WaitFrame()
        float life=Time()-start
        FDScorch_Check(!IsValid(trail) && life>10.0 && life<10.6,"Firewall-path thermite lasts about 10.2 s ("+life+")")
        dummy.Destroy()

        // Napalm: fire real bolts at the ground, plain and with Wildfire Launcher.
        for(int pass=0;pass<2;pass++)
        {
            bool wildfire=pass==1
            FDRL_EvolutionMod(gun,"pas_scorch_weapon",wildfire)
            array<entity> known=FDScorch_ThermiteProps(player)
            vector muzzle=player.EyePosition()+forward*150.0
            vector dir=Normalize(forward+<0,0,-0.6>)
            entity bolt=gun.FireWeaponBolt(muzzle,dir,1.0,damageTypes.gibBullet|DF_IMPACT|DF_EXPLOSION,damageTypes.gibBullet|DF_IMPACT|DF_EXPLOSION,false,0)
            FDScorch_Check(IsValid(bolt),"server fired a Napalm Launcher bolt (Wildfire "+wildfire+")")
            float fired=Time()
            while(FDScorch_NewProps(player,known).len()==0 && Time()-fired<3.0) WaitFrame()
            float landed=Time()
            wait 1.5
            array<entity> fire=FDScorch_NewProps(player,known)
            int expected=(wildfire?24:12)+1 // ring plus the native centre blob
            FDScorch_Info("Wildfire "+wildfire+": "+fire.len()+" thermite blobs")
            FDScorch_Check(fire.len()==expected,"napalm leaves "+expected+" blobs (Wildfire "+wildfire+")")
            vector centre=<0,0,0>
            foreach(entity prop in fire) centre+=prop.GetOrigin()
            centre=centre*(1.0/float(fire.len()))
            int ringed=0
            float far=0.0
            foreach(entity prop in fire)
            {
                vector offset=prop.GetOrigin()-centre
                float flat=sqrt(offset.x*offset.x+offset.y*offset.y)
                far=max(far,flat)
                if(flat>=50.0 && flat<=260.0) ringed++
            }
            FDScorch_Info("ring: "+ringed+" blobs 50-260 units from the centre, farthest "+far)
            FDScorch_Check(ringed>=fire.len()/2,"most napalm blobs land in a ring about 1.3-6.5 m out")
            wait 3.5
            FDScorch_Check(FDScorch_NewProps(player,known).len()>0,"napalm still burns 5 s after landing (native max 2.5 s)")
            while(FDScorch_NewProps(player,known).len()>0 && Time()-landed<10.0) WaitFrame()
            FDScorch_Info("napalm lasted "+(Time()-landed)+" s")
            FDScorch_Check(FDScorch_NewProps(player,known).len()==0 && Time()-landed>7.0,"napalm ends at about 7-7.5 s")
        }
        FDRL_EvolutionMod(gun,"pas_scorch_weapon",false)

        run.shared.evolutions.fastremovebyvalue("thermite_shields")
        print("[FD-SCORCH] PASS SERVER finished")
    }
    catch(ex) { print("[FD-SCORCH] FAIL SERVER "+ex) }
    wait 1.0
    ServerCommand("quit")
}
#endif
