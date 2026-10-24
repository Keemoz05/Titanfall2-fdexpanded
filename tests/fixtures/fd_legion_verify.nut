untyped
globalize_all_functions

#if CLIENT
void function FDLegion_ClientInit()
{
    if(!["legion","combat-fixes"].contains(GetConVarString("fd_next_mode"))) return
    AddServerToClientStringCommandCallback("fd_legion_input",void function(array<string> args)
    {
        entity player=GetLocalClientPlayer()
        if(!IsValid(player) || args.len()!=1) return
        player.ClientCommand("-attack")
        player.ClientCommand("-zoom")
        player.ClientCommand("-offhand1")
        if(["spin","fire","spin-start","fire-start","gun-shield"].contains(args[0])) player.ClientCommand("+zoom")
        if(["fire","fire-start","gun-shield"].contains(args[0])) player.ClientCommand("+attack")
    })
    AddServerToClientStringCommandCallback("fd_legion_cast",void function(array<string> args)
    {
        if(args.len()==2 && args[1]=="empty") GetLocalClientPlayer().ClientCommand("fd_ability 9")
        if(args.len()==2 && args[1]=="down") FDRL_NumberPressed(GetLocalClientPlayer(),args[0].tointeger())
        if(args.len()==2 && args[1]=="up") FDRL_NumberReleased(GetLocalClientPlayer(),args[0].tointeger())
    })
}
#endif

#if SERVER
void function FDNext_Legion(entity player)
{
    entity harvester=GetGlobalNetEnt("FD_activeHarvester")
    harvester.SetInvulnerable()
    TitanLoadoutDef kit=GetBaseTitanByClassNoPersist("legion")
    entity auto=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,player.GetOrigin()+<0,400,0>,<0,0,0>)
    DispatchSpawn(auto)
    PilotBecomesTitan(player,auto)
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    FDNext_Check(player.IsTitan() && FDRL_TitanType(player)=="legion","Legion transfer failed")
    var run=FDRL_Run(player)
    run.shared.augments=["energy_siphon","arc_wave","laser_shot","cluster_missile","fire_wall","heat_shield","vortex_shield"]
    run.shared.abilityKeys={}
    foreach(int index,string id in run.shared.augments) run.shared.abilityKeys[id] <- index+1
    FDRL_Apply(player)
    entity gun=player.GetMainWeapons()[0]
    FDNext_Check(gun.GetWeaponClassName()=="mp_titanweapon_predator_cannon","Legion minigun missing")
    int failed=0
    bool transitions=GetConVarBool("fd_legion_transitions")
    array<string> modes=transitions ? ["spin-start","fire-start","gun-shield"] : ["idle","spin","fire"]
    foreach(string mode in modes)
    {
        foreach(string id in run.shared.augments)
        {
            ServerToClientStringCommand(player,"fd_legion_input stop")
            FDRL_StopCarriers(player)
            player.SetActiveWeaponByName(gun.GetWeaponClassName())
            player.DeployWeapon()
            gun.SetWeaponPrimaryClipCount(gun.GetWeaponSettingInt(eWeaponVar.ammo_clip_size))
            if(mode=="gun-shield")
            {
                // Test the real Gun Shield effect, without racing client-side
                // recharge by forcing its ammo. Let the prior native effect end.
                float shieldDeadline=Time()+20.0
                while(gun.e.gunShieldActive && Time()<shieldDeadline) wait 0.1
                FDNext_Check(!gun.e.gunShieldActive,"Prior native Gun Shield did not end")
            }
            wait 2.0
            ServerToClientStringCommand(player,"fd_legion_input "+mode)
            wait (mode=="gun-shield" ? 0.5 : transitions ? 0.15 : 2.0)
            if(mode=="gun-shield")
            {
                WeaponPrimaryAttackParams shieldAttack
                shieldAttack.pos=player.EyePosition()
                shieldAttack.dir=player.GetPlayerOrNPCViewVector()
                FDNext_Check(OnWeaponPrimaryAttack_gun_shield(player.GetOffhandWeapon(OFFHAND_LEFT),shieldAttack)>0,"Native Gun Shield callback rejected fixture setup")
                wait 0.1
            }
            int before=gun.GetWeaponPrimaryClipCount()
            print("[FD-NEXT] Legion begin "+mode+"/"+id+" zoom="+player.GetZoomFrac()+" clip="+before+" active="+player.GetActiveWeapon()+" offhand="+player.GetActiveWeapon().IsWeaponOffhand())
            FDNext_Check(transitions || mode=="idle" || player.GetZoomFrac()>0.9,"Native spin input did not reach Legion")
            FDNext_Check(mode!="fire" || before<gun.GetWeaponSettingInt(eWeaponVar.ammo_clip_size),"Native firing input did not consume minigun ammunition")
            FDNext_Check(mode!="gun-shield" || gun.e.gunShieldActive,"Native Gun Shield did not activate")
            FDRL_SharedTimers(player).clear()
            if("fdrlHeldShieldUntil" in player.s) delete player.s.fdrlHeldShieldUntil
            int slot=FDRL_AbilityKey(player,id)
            FDNext_Check(slot>0,"Borrowed power key missing")
            if(transitions) ServerToClientStringCommand(player,"fd_legion_cast "+slot+" down")
            else FDRL_ExpansionPower(player,id,false)
            bool fired=false
            float deadline=Time()+6.0
            while(Time()<deadline)
            {
                foreach(entity carried in player.GetMainWeapons())
                    if("fdrlPresentationFired" in carried.s) fired=true
                if((id=="heat_shield" || id=="vortex_shield") && "fdrlHeldShieldUntil" in player.s && player.s.fdrlHeldShieldUntil>Time()) fired=true
                if(fired) break
                wait 0.01
            }
            if(!fired) { failed++; print("[FD-NEXT] Legion cast failed "+mode+"/"+id) }
            else print("[FD-NEXT] PASS Legion native cast "+mode+"/"+id)
            if(transitions) ServerToClientStringCommand(player,"fd_legion_cast "+slot+" up")
            else FDRL_ExpansionPower(player,id,true)
            ServerToClientStringCommand(player,"fd_legion_input stop")
            wait 0.2
            FDRL_StopCarriers(player)
            FDNext_Check(player.GetMainWeapons().contains(gun),"Cast lost original minigun")
        }
    }
    FDNext_Check(failed==0,"Legion native casts failed: "+failed)
    FDRL_SharedTimers(player).clear()
    ServerToClientStringCommand(player,"fd_legion_cast 18 empty")
    wait 0.3
    FDNext_Check(FDRL_SharedTimers(player).len()==0,"Empty shifted slot consumed a cooldown")
    print("[FD-NEXT] PASS empty shifted slot stays ready; rejection trace expected, not a reproduced player bug")
    print("[FD-NEXT] PASS Legion idle/spinning/firing borrowed attacks and shields; original minigun retained")
    SetConVarInt("fd_next_done",1)
}
#endif
