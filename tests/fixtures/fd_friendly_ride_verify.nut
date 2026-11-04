untyped
globalize_all_functions

#if CLIENT
void function FDFriendlyRide_ClientInit()
{
    if(GetConVarString("fd_next_mode")!="friendly-ride") return
    AddServerToClientStringCommandCallback("fd_ride_controls",void function(array<string> args)
    {
        if(args.len()==1) thread FDFriendlyRide_Controls(args[0])
    })
}

void function FDFriendlyRide_Controls(string phase)
{
    try
    {
        RunUIScript("FDAbility_CloseMenus")
        // Let menu input close and the freshly given inventory replicate before
        // taking the client-side entity snapshot used by the assertions.
        wait 0.5
        entity player=GetLocalClientPlayer()
        if(phase=="hold-rodeo") player.ClientCommand("+use")
        else if(phase=="release-rodeo") player.ClientCommand("-use")
        else if(phase!="prepare")
        {
            array<entity> guns=player.GetMainWeapons()
            FDNext_Check(guns.len()==3,"ride fixture needs all three Pilot weapons")
            foreach(int slot in [2,1,0])
            {
                FDRL_NumberPressed(player,slot+1)
                FDRL_NumberReleased(player,slot+1)
                wait 0.8
                FDNext_Check(player.GetActiveWeapon()==guns[slot],phase+" Pilot number "+(slot+1)+" expected="+guns[slot]+" active="+player.GetActiveWeapon())
                FDRL_DirectWeapon(player,(slot+1)%3)
                wait 0.8
                FDNext_Check(player.GetActiveWeapon()==guns[(slot+1)%3],phase+" direct/F-key slot")
            }
            foreach(int direction in [1,-1])
            {
                array<entity> visited
                for(int i=0;i<3;i++)
                {
                    FDRL_Wheel(player,direction)
                    wait 0.8
                    if(!visited.contains(player.GetActiveWeapon())) visited.append(player.GetActiveWeapon())
                }
                FDNext_Check(visited.len()==3,phase+" wheel failed to reach every gun, including anti-Titan")
            }
            print("[FD-NEXT] PASS "+phase+" client Pilot 1-3, F1-F3 routing and wheel both ways")
        }
        player.ClientCommand("fd_ride_ack "+phase)
    }
    catch(ex)
    {
        print("[FD-NEXT] FAIL friendly ride client: "+ex)
        GetLocalClientPlayer().ClientCommand("fd_ride_ack fail")
    }
}
#endif

#if SERVER
void function FDFriendlyRide_WaitAck(entity player,string phase)
{
    player.s.fdRideAck <- ""
    ServerToClientStringCommand(player,"fd_ride_controls "+phase)
    float deadline=Time()+30.0
    while(player.s.fdRideAck=="" && Time()<deadline) WaitFrame()
    FDNext_Check(player.s.fdRideAck==phase,"friendly ride client did not finish "+phase)
}

void function FDFriendlyRide_Server(entity player)
{
    FDNext_Check(!FDRL_DEVELOPMENT_ENABLED && FDRL_RunStorageAvailable(),"live development/saving rules changed")
    AddClientCommandCallback("fd_ride_ack",bool function(entity p,array<string> args)
    { if(args.len()==1) p.s.fdRideAck <- args[0]; return true })
    GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
    waitthread FDFriendlyRide_WaitAck(player,"prepare")
    FDNext_Check(player.s.fdRideAck=="prepare","menu preparation failed")
    foreach(entity gun in player.GetMainWeapons()) player.TakeWeaponNow(gun.GetWeaponClassName())
    foreach(string name in ["mp_weapon_rspn101","mp_weapon_autopistol","mp_weapon_mgl"]) player.GiveWeapon(name)
    array<entity> guns=player.GetMainWeapons()
    array ammo
    foreach(entity gun in guns) ammo.append({gun=gun,clip=gun.GetWeaponPrimaryClipCount(),reserve=gun.GetWeaponPrimaryAmmoCount()})
    player.SetActiveWeaponByName(guns[0].GetWeaponClassName())
    player.DeployWeapon()
    waitthread FDFriendlyRide_WaitAck(player,"ground")
    FDNext_Check(player.s.fdRideAck=="ground","ground controls failed")

    vector ground=player.GetOrigin()
    vector spawn=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    entity titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset("ion"),spawn,<0,0,0>,"Ride test",false)
    titan.EnableNPCFlag(NPC_IGNORE_ALL)
    titan.SetInvulnerable()
    EnableTitanRodeo(titan)
    wait 1.0
    int attach=titan.LookupAttachment("hijack")
    FDNext_Check(attach>0,"friendly Titan hijack attachment missing")
    waitthread FDFriendlyRide_WaitAck(player,"hold-rodeo")
    FDNext_Check(player.s.fdRideAck=="hold-rodeo","hold-to-rodeo input preparation failed")
    player.SnapEyeAngles(<85,0,0>)
    player.SetOrigin(titan.GetAttachmentOrigin(attach)+<0,0,180>)
    player.SetVelocity(<0,0,-200>)
    float deadline=Time()+10.0
    while(!Rodeo_IsAttached(player) && Time()<deadline) WaitFrame()
    FDNext_Check(Rodeo_IsAttached(player),"native falling mount did not attach")
    waitthread FDFriendlyRide_WaitAck(player,"release-rodeo")
    FDNext_Check(player.s.fdRideAck=="release-rodeo","hold-to-rodeo release failed")
    deadline=Time()+12.0
    while((player.GetParent()!=titan || player.IsWeaponDisabled() || player.p.disableOffhandWeaponsStackCount>0) && Time()<deadline) WaitFrame()
    print("[FD-NEXT] Ride state attached="+Rodeo_IsAttached(player)+" actualParent="+player.GetParent()+" friendly="+GetFriendlyTitanBeingRodeoed(player)+
        " weaponDisabled="+player.IsWeaponDisabled()+" offhandLocks="+player.p.disableOffhandWeaponsStackCount+" context="+player.ContextAction_IsActive()+" active="+player.GetActiveWeapon())
    FDNext_Check(player.GetParent()==titan && GetFriendlyTitanBeingRodeoed(player)==titan &&
        !player.IsWeaponDisabled() && player.p.disableOffhandWeaponsStackCount==0,"native friendly ride did not become armed")
    print("[FD-NEXT] PASS native friendly rodeo attached and completed climb")

    FDRL_CycleWeapon(player,["clear"])
    DisableOffhandWeapons(player)
    FDRL_CycleWeapon(player,["slot","2"])
    bool locked=!("fdrlWheelTarget" in player.s)
    EnableOffhandWeapons(player)
    FDNext_Check(locked,"friendly ride bypassed native weapon-animation lock")
    waitthread FDFriendlyRide_WaitAck(player,"mounted")
    FDNext_Check(player.s.fdRideAck=="mounted","mounted controls failed")
    FDNext_Check(Rodeo_IsAttached(player) && player.GetParent()==titan,"weapon switching detached the rider")
    foreach(var saved in ammo)
    {
        entity savedGun=expect entity(saved.gun)
        FDNext_Check(IsValid(savedGun) && guns.contains(savedGun) && savedGun.GetWeaponPrimaryClipCount()==saved.clip &&
            savedGun.GetWeaponPrimaryAmmoCount()==saved.reserve,"weapon switching changed inventory/ammo")
    }

    player.Signal("RodeoOver")
    deadline=Time()+5.0
    while((Rodeo_IsAttached(player) || player.GetParent()!=null) && Time()<deadline) WaitFrame()
    FDNext_Check(!Rodeo_IsAttached(player) && player.GetParent()==null,"native dismount did not clean up")
    player.SetParent(titan)
    FDRL_CycleWeapon(player,["clear"])
    FDRL_CycleWeapon(player,["slot","1"])
    bool ordinaryParentBlocked=!("fdrlWheelTarget" in player.s)
    player.ClearParent()
    titan.Destroy()
    FDNext_Check(ordinaryParentBlocked,"ordinary Titan parenting bypassed the guard")
    player.SetOrigin(ground)
    player.SetVelocity(<0,0,0>)
    player.SnapEyeAngles(<0,0,0>)
    waitthread FDFriendlyRide_WaitAck(player,"dismounted")
    FDNext_Check(player.s.fdRideAck=="dismounted","post-dismount controls failed")
    print("[FD-NEXT] PASS animation-lock rejection, parent rejection, intact inventory/ammo, attached switching and dismount cleanup")
    SetConVarInt("fd_next_done",1)
}
#endif
