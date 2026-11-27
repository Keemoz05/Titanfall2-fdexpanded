untyped
globalize_all_functions

global const float FDRL_NUCLEAR_CHARGE_TIME = 4.0
// Wait between Supershots, counted from the moment one fires.
global const float FDRL_NUCLEAR_COOLDOWN = 30.0
// Native Nuke Titan payload: three pulses total 750 / 25,000 damage.
global const float FDRL_NUCLEAR_LIGHT_DAMAGE = 750.0
global const float FDRL_NUCLEAR_HEAVY_DAMAGE = 25000.0
global const float FDRL_NUCLEAR_INNER_RADIUS = 350.0
global const float FDRL_NUCLEAR_OUTER_RADIUS = 750.0

#if CLIENT
const string FDRL_NUCLEAR_HINT = "Press B to charge Nuclear Supershot"

struct
{
    var track
    var bar
    table arc
    float hintRefresh = 0.0
    string hintText = ""
} fdNuclearHUD

void function FDRL_NuclearClientInit()
{
    if(GAMETYPE!="fd") return
    RegisterButtonPressedCallback(KEY_B,FDRL_NuclearActivate)
    foreach(asset fx in [$"P_wpn_meteor_exp_trail",$"P_sup_spec_dam_vent_1",$"P_wpn_meteor_exp_amp"]) PrecacheParticleSystem(fx)
    AddCallback_OnClientScriptInit(void function(entity player) { thread FDRL_NuclearChargeVisual(player) })
    AddCallback_OnClientScriptInit(FDRL_NuclearHUDCreate)
}

void function FDRL_NuclearHUDCreate(entity player)
{
    fdNuclearHUD.track=HudElement("FDRLNuclearTrack")
    fdNuclearHUD.bar=HudElement("FDRLNuclearBar")
    fdNuclearHUD.arc=FDRL_ReticleArcCreate("FDRLNuclearTrack","FDRLNuclearBar",0,40)
    thread FDRL_NuclearHUDThink(player)
}

void function FDRL_NuclearHUDThink(entity player)
{
    player.EndSignal("OnDestroy")
    while(true)
    {
        int state=player.GetPlayerNetInt("fdrlNuclearState")
        entity weapon=player.GetActiveWeapon()
        bool visible=state>0 && IsAlive(player) && player.IsTitan() && GetLocalViewPlayer()==player &&
            IsValid(weapon) && weapon.GetWeaponClassName()=="mp_titanweapon_sniper" && player.GetZoomFrac()>=0.99 &&
            !clGlobal.isMenuOpen && !clGlobal.isSoloDialogMenuOpen && !clGlobal.showingScoreboard &&
            GetGameState()<eGameState.Postmatch && (player.GetCinematicEventFlags() & CE_FLAG_HIDE_MAIN_HUD)==0
        float readyAt=player.GetPlayerNetTime("fdrlNuclearReadyAt")
        float progress=state==2?1.0:readyAt>0.0?clamp(1.0-(readyAt-Time())/FDRL_NUCLEAR_CHARGE_TIME,0.0,1.0):0.0
        if(state!=2) progress=min(progress,0.998)
        FDRL_ReticleArcPaint(fdNuclearHUD.arc,visible,progress,<255,135,25>)
        FDRL_NuclearHint(player,state,weapon)
        WaitFrame()
    }
}
void function FDRL_NuclearHint(entity player,int state,entity weapon)
{
    // Native key hint while the Supershot can start: aimed, full charge, idle.
    bool show=state==0 && player.GetPlayerNetBool("fdrlNuclearOwned") && IsAlive(player) && player.IsTitan() &&
        GetLocalViewPlayer()==player && IsValid(weapon) && weapon.GetWeaponClassName()=="mp_titanweapon_sniper" &&
        player.GetZoomFrac()>=0.99 && weapon.GetWeaponChargeFraction()>=0.999 && !weapon.IsReloading() &&
        !clGlobal.isMenuOpen && !clGlobal.isSoloDialogMenuOpen && !clGlobal.showingScoreboard && GetGameState()<eGameState.Postmatch
    float remaining=player.GetPlayerNetTime("fdrlNuclearCooldownEnd")-Time()
    string text=remaining>0.0?"Nuclear Supershot in cooldown ("+int(ceil(remaining))+"s)":FDRL_NUCLEAR_HINT
    if(fdNuclearHUD.hintText!="" && (!show || text!=fdNuclearHUD.hintText))
    {
        HidePlayerHint(fdNuclearHUD.hintText)
        fdNuclearHUD.hintText=""
        fdNuclearHUD.hintRefresh=0.0
    }
    if(show && Time()>=fdNuclearHUD.hintRefresh)
    {
        // Refresh at a slow rate rather than every frame; the hint stays up meanwhile.
        AddPlayerHint(0.6,0.0,$"",text)
        fdNuclearHUD.hintRefresh=Time()+0.4
        fdNuclearHUD.hintText=text
    }
}

string function FDRL_NuclearHintText() { return fdNuclearHUD.hintText }

void function FDRL_NuclearChargeVisual(entity player)
{
    player.EndSignal("OnDestroy")
    array<int> effects
    entity anchor=null
    OnThreadEnd(void function() : (effects) { foreach(int fx in effects) if(EffectDoesExist(fx)) EffectStop(fx,true,true) })
    while(true)
    {
        bool active=IsAlive(player) && player.IsTitan() && player.GetPlayerNetInt("fdrlNuclearState")>0 && GetGameState()<eGameState.Postmatch
        entity viewmodel=active?player.GetViewModelEntity():null
        if(!active || viewmodel!=anchor)
        {
            foreach(int fx in effects) if(EffectDoesExist(fx)) EffectStop(fx,true,true)
            effects.clear()
            anchor=null
        }
        if(active && IsValid(viewmodel))
        {
            if(effects.len()==0)
            {
                int muzzle=viewmodel.LookupAttachment("muzzle_flash")
                if(muzzle>0)
                {
                    effects.append(StartParticleEffectOnEntity(viewmodel,GetParticleSystemIndex($"P_wpn_meteor_exp_trail"),FX_PATTACH_POINT_FOLLOW,muzzle))
                    effects.append(StartParticleEffectOnEntity(viewmodel,GetParticleSystemIndex($"P_sup_spec_dam_vent_1"),FX_PATTACH_POINT_FOLLOW,muzzle))
                    anchor=viewmodel
                }
            }
            float pulse=player.GetPlayerNetInt("fdrlNuclearState")==2?0.65:0.25+0.12*(1.0+sin(Time()*9.0))
            foreach(int fx in effects) if(EffectDoesExist(fx)) EffectSetControlPointVector(fx,1,<pulse,pulse,pulse>)
        }
        wait 0.05
    }
}
void function FDRL_NuclearActivate(entity player)
{
    if(!IsValid(player) || !IsAlive(player) || !player.IsTitan() ||
        clGlobal.isMenuOpen || clGlobal.isSoloDialogMenuOpen || clGlobal.showingScoreboard || player.GetZoomFrac()<0.99) return
    entity weapon=player.GetActiveWeapon()
    if(IsValid(weapon) && weapon.GetWeaponClassName()=="mp_titanweapon_sniper" && weapon.GetWeaponChargeFraction()>=0.999 &&
        Time()>=player.GetPlayerNetTime("fdrlNuclearCooldownEnd"))
        player.ClientCommand("fd_nuclear_railgun")
}
#endif

// -1 blocks an early discharge, 1 fires the prepared nuclear round, 0 is stock.
int function FDRL_NuclearAttackState(entity weapon)
{
    entity owner=weapon.GetWeaponOwner()
    if(GAMETYPE!="fd" || !IsValid(owner) || !owner.IsPlayer() || !owner.IsTitan()) return 0
    #if SERVER
        if(!("fdrlNuclearCharge" in weapon.s)) return 0
        table state=expect table(weapon.s.fdrlNuclearCharge)
        if(!FDRL_NuclearValid(owner,weapon)) { FDRL_NuclearCancel(weapon); return 0 }
        return Time()>=state.readyAt?1:-1
    #else
        int state=owner.GetPlayerNetInt("fdrlNuclearState")
        return state==1?-1:state==2?1:0
    #endif
}

void function FDRL_NuclearCollision(entity projectile,vector pos,vector normal,entity hitEnt,int hitbox,bool isCritical)
{
    #if SERVER
        if(!("fdrlNuclearRound" in projectile.s) || "fdrlNuclearDetonated" in projectile.s || FDRL_IsCleanup()) return
        entity owner=projectile.GetOwner()
        if(!IsValid(owner)) return
        projectile.s.fdrlNuclearDetonated <- true
        vector origin=pos+normal*6.0
        PlayFX(TITAN_NUCLEAR_CORE_FX_3P,origin,<0,0,0>)
        EmitSoundAtPosition(TEAM_ANY,origin,"titan_nuclear_death_explode")
        // Layer the native heavy Titan boom under the nuclear blast and its tail.
        EmitSoundAtPosition(TEAM_ANY,origin,"titan_death_explode")
        FDRL_NuclearFlash(origin,<0,0,0>)
        CreateShake(origin,10,35,1.5,FDRL_NUCLEAR_OUTER_RADIUS*1.5)
        RadiusDamage(origin,owner,projectile,FDRL_NUCLEAR_LIGHT_DAMAGE,FDRL_NUCLEAR_HEAVY_DAMAGE,
            FDRL_NUCLEAR_INNER_RADIUS,FDRL_NUCLEAR_OUTER_RADIUS,
            SF_ENVEXPLOSION_MASK_BRUSHONLY | SF_ENVEXPLOSION_NO_DAMAGEOWNER,0,10000,DF_EXPLOSION | DF_SKIPS_DOOMED_STATE,eDamageSourceId["fd_nuclear_railgun"])
        projectile.SetProjectileLifetime(0.01)
    #endif
}

#if SERVER
void function FDRL_NuclearDirectDamage(entity victim,var info)
{
    entity projectile=DamageInfo_GetInflictor(info)
    entity owner=DamageInfo_GetAttacker(info)
    if((DamageInfo_GetCustomDamageType(info) & DF_BULLET)==0 || !IsValid(projectile) || !("fdrlNuclearRound" in projectile.s) || !IsValid(owner) ||
        !IsEnemyTeam(victim.GetTeam(),owner.GetTeam()) || !IsAlive(victim) || FDRL_IsCleanup()) return
    entity soul=victim.IsTitan()?victim.GetTitanSoul():null
    float shield=IsValid(soul)?float(soul.GetShieldHealth()):0.0
    // Size to the hit enemy instead of a fixed ceiling; keep native hit handling.
    DamageInfo_SetDamage(info,max(DamageInfo_GetDamage(info),float(victim.GetMaxHealth())+shield+1.0))
    DamageInfo_AddCustomDamageType(info,DF_SKIPS_DOOMED_STATE | DF_SKIP_DAMAGE_PROT)
}

void function FDRL_NuclearServerInit()
{
    if(GAMETYPE!="fd") return
    AddClientCommandCallback("fd_nuclear_railgun",FDRL_NuclearCommand)
    RegisterWeaponDamageSources({fd_nuclear_railgun="Nuclear Supershot"})
    AddDamageCallbackSourceID(eDamageSourceId.mp_titanweapon_sniper,FDRL_NuclearDirectDamage)
    PrecacheParticleSystem(TITAN_NUCLEAR_CORE_FX_3P)
    foreach(asset fx in [$"P_wpn_meteor_exp_trail",$"P_sup_spec_dam_vent_1",$"P_wpn_meteor_exp_amp"]) PrecacheParticleSystem(fx)
}

bool function FDRL_NuclearValid(entity owner,entity weapon)
{
    return IsValidPlayer(owner) && IsAlive(owner) && owner.IsTitan() && FDRL_TitanType(owner)=="northstar" &&
        IsValid(weapon) && weapon.GetWeaponOwner()==owner && owner.GetActiveWeapon()==weapon &&
        weapon.GetWeaponClassName()=="mp_titanweapon_sniper" && weapon.GetWeaponPrimaryClipCount()>0 &&
        !weapon.IsReloading() && owner.GetZoomFrac()>=0.99 && weapon.GetWeaponChargeFraction()>=0.999 &&
        !owner.IsInputCommandHeld(IN_RELOAD) && !owner.ContextAction_IsActive() && !owner.IsPhaseShifted() &&
        !TitanCoreInUse(owner) && !FDRL_CoreControlsWeapons(owner) && !FDRL_IsCleanup() && FDRL_EvolutionHas(owner,"railgun_nuke")
}

bool function FDRL_NuclearCommand(entity player,array<string> args)
{
    if(args.len()!=0 || !IsValidPlayer(player) || !IsAlive(player) || !player.IsTitan()) return true
    entity weapon=player.GetActiveWeapon()
    if(!FDRL_NuclearValid(player,weapon) || "fdrlNuclearCharge" in weapon.s || !weapon.IsReadyToFire() ||
        Time()<player.GetPlayerNetTime("fdrlNuclearCooldownEnd")) return true
    table state={owner=player,readyAt=Time()+FDRL_NUCLEAR_CHARGE_TIME}
    weapon.s.fdrlNuclearCharge <- state
    player.s.fdrlNuclearWeapon <- weapon
    player.SetPlayerNetTime("fdrlNuclearReadyAt",expect float(state.readyAt))
    player.SetPlayerNetInt("fdrlNuclearState",1)
    thread FDRL_NuclearCharge(player,weapon,state)
    return true
}

void function FDRL_NuclearCharge(entity owner,entity weapon,table state)
{
    owner.EndSignal("OnDestroy")
    owner.EndSignal("OnDeath")
    weapon.EndSignal("OnDestroy")
    OnThreadEnd(void function() : (owner,weapon,state)
    {
        if(IsValid(weapon) && "fdrlNuclearCharge" in weapon.s && weapon.s.fdrlNuclearCharge==state) FDRL_NuclearCancel(weapon)
        if(IsValid(owner) && "fdrlNuclearWeapon" in owner.s && owner.s.fdrlNuclearWeapon==weapon)
        {
            delete owner.s.fdrlNuclearWeapon
            owner.SetPlayerNetInt("fdrlNuclearState",0)
            owner.SetPlayerNetTime("fdrlNuclearReadyAt",0.0)
        }
    })
    EmitSoundOnEntityOnlyToPlayer(weapon,owner,"titan_nuclear_death_charge")
    bool ready=false
    while("fdrlNuclearCharge" in weapon.s && weapon.s.fdrlNuclearCharge==state && FDRL_NuclearValid(owner,weapon))
    {
        if(!ready && Time()>=state.readyAt)
        {
            ready=true
            owner.SetPlayerNetInt("fdrlNuclearState",2)
            StopSoundOnEntity(weapon,"titan_nuclear_death_charge")
            EmitSoundOnEntityOnlyToPlayer(weapon,owner,"Weapon_Titan_Sniper_LevelTick_Final")
        }
        WaitFrame()
    }
}

void function FDRL_NuclearCancel(entity weapon)
{
    if(!IsValid(weapon) || !("fdrlNuclearCharge" in weapon.s)) return
    table state=expect table(weapon.s.fdrlNuclearCharge)
    entity owner=expect entity(state.owner)
    delete weapon.s.fdrlNuclearCharge
    StopSoundOnEntity(weapon,"titan_nuclear_death_charge")
    if(IsValid(owner) && "fdrlNuclearWeapon" in owner.s && owner.s.fdrlNuclearWeapon==weapon)
    {
        delete owner.s.fdrlNuclearWeapon
        owner.SetPlayerNetInt("fdrlNuclearState",0)
        owner.SetPlayerNetTime("fdrlNuclearReadyAt",0.0)
    }
}

void function FDRL_NuclearLaunched(entity weapon,entity projectile)
{
    projectile.s.fdrlNuclearRound <- true
    FDRL_CaptureDamageSource(projectile,weapon.GetWeaponOwner())
    entity trail=StartParticleEffectOnEntity_ReturnEntity(projectile,GetParticleSystemIndex($"P_wpn_meteor_exp_trail"),FX_PATTACH_ABSORIGIN_FOLLOW,-1)
    EffectSetControlPointVector(trail,1,<2.0,2.0,2.0>)
    thread FDRL_NuclearTrail(projectile,trail)
    entity owner=weapon.GetWeaponOwner()
    if(IsValidPlayer(owner)) owner.SetPlayerNetTime("fdrlNuclearCooldownEnd",Time()+FDRL_NUCLEAR_COOLDOWN)
    // Add the nuclear low-end layer at discharge, before the distant impact.
    EmitSoundOnEntityOnlyToPlayer(weapon,owner,"titan_nuclear_death_explode")
    EmitSoundOnEntity(weapon,"titan_death_explode")
    FDRL_NuclearFlash(projectile.GetOrigin(),VectorToAngles(projectile.GetVelocity()))
    CreateShake(owner.GetOrigin(),3,25,0.25,160)
    FDRL_NuclearCancel(weapon)
    thread FDRL_NuclearEmptyMagazine(weapon)
}

void function FDRL_NuclearFlash(vector origin,vector angles)
{
    // The amplified thermite effect loops. Bound both discharge and impact
    // flashes instead of leaving an unowned fire emitter in the world.
    entity flash=PlayFX($"P_wpn_meteor_exp_amp",origin,angles)
    SetTargetName(flash,"fdrl_nuclear_flash")
    thread FDRL_NuclearFlashLifetime(flash)
}

void function FDRL_NuclearFlashLifetime(entity flash)
{
    flash.EndSignal("OnDestroy")
    OnThreadEnd(void function() : (flash) { if(IsValid(flash)) flash.Destroy() })
    wait 0.75
}

void function FDRL_NuclearTrail(entity projectile,entity trail)
{
    projectile.EndSignal("OnDestroy")
    OnThreadEnd(void function() : (trail) { if(IsValid(trail)) trail.Destroy() })
    wait 10.0
}

void function FDRL_NuclearEmptyMagazine(entity weapon)
{
    weapon.EndSignal("OnDestroy")
    // Native attack consumes the returned clip budget first. Also enforce the
    // empty magazine for native ammo-saving effects, without touching reserves.
    WaitFrame()
    weapon.SetWeaponPrimaryClipCount(0)
}
#endif
