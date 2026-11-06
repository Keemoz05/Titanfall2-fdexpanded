untyped
globalize_all_functions
void function FDArmyVerify_Init()
{
    AddCallback_EntitiesDidLoad(void function() { thread FDCommandKits_Run() })
}
void function FDCommandKits_Check(bool ok,string message)
{
    if(!ok) throw message
    print("[FD-ARMY] PASS "+message)
}
array<entity> function FDCommandKits_Traps(entity owner)
{
    array<entity> result
    foreach(entity projectile in GetProjectileArray())
        if(IsValid(projectile) && projectile.GetOwner()==owner && projectile.ProjectileGetWeaponClassName()=="mp_weapon_fd_command_tether") result.append(projectile)
    return result
}
void function FDCommandKits_Run()
{
    wait 2.0
    array<entity> created
    try
    {
        vector origin=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        entity titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset("ion"),origin,<0,0,0>,"Kit test",false)
        created.append(titan)
        titan.EnableNPCFlag(NPC_IGNORE_ALL)
        titan.SetInvulnerable()
        int baseline=titan.GetMaxHealth()
        FDRL_CommandKitAttach(titan,"health")
        FDCommandKits_Check(titan.GetMaxHealth()==int(baseline*1.25),"Reinforced Chassis adds exactly 25 percent health")
        titan.SetHealth(int(titan.GetMaxHealth()*0.4))
        int damaged=titan.GetHealth()
        FDRL_CommandKitAttach(titan,"health",false)
        FDCommandKits_Check(titan.GetMaxHealth()==int(baseline*1.25) && titan.GetHealth()==damaged,"restored health Kit does not multiply or heal again")
        titan.s.fdrlCommandKit="core"
        FDCommandKits_Check(FDRL_TitanAI_CoreGain(titan)==6.25,"Core Kit increases native 5x gain by 25 percent")
        titan.Destroy()
        titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset("ion"),origin,<0,0,0>,"Arc test",false)
        created.append(titan)
        titan.EnableNPCFlag(NPC_IGNORE_ALL)
        titan.SetInvulnerable()
        entity enemy=CreateNPCTitan("titan_atlas_tracker",TEAM_IMC,origin+<250,0,0>,<0,180,0>)
        created.append(enemy)
        DispatchSpawn(enemy)
        TakeAllWeapons(enemy)
        enemy.EnableNPCFlag(NPC_IGNORE_ALL)
        enemy.SetMaxHealth(100000)
        enemy.SetHealth(100000)
        enemy.GetTitanSoul().SetShieldHealth(0)
        titan.Freeze()
        enemy.Freeze()
        enemy.SetOrigin(titan.GetOrigin()+<300,0,0>)
        wait 0.5
        int before=enemy.GetHealth()
        FDRL_CommandKitAttach(titan,"arc")
        wait 1.2
        print("[FD-ARMY] Arc probe HP="+enemy.GetHealth()+" before="+before+" distance="+Distance(titan.GetOrigin(),enemy.GetOrigin())+" visible="+titan.CanSee(enemy)+" alive="+IsAlive(titan)+" cleanup="+FDRL_IsCleanup())
        FDCommandKits_Check(enemy.GetHealth()<before,"Arc Field deals actual enemy Titan damage")
        enemy.Destroy()
        titan.Destroy()
        foreach(string type in ["ion","northstar"])
        {
            titan=FDTitanTeam_CreateNPC(FDTitanGuard_Preset(type),origin,<0,0,0>,"Tether test",false)
            created.append(titan)
            titan.EnableNPCFlag(NPC_IGNORE_ALL)
            titan.SetInvulnerable()
            entity primary=titan.GetActiveWeapon()
            entity special=titan.GetOffhandWeapon(OFFHAND_LEFT)
            int ammo=special.GetWeaponPrimaryClipCount()
            FDRL_CommandKitAttach(titan,"tether",true,0.0)
            float deadline=Time()+8.0
            while(FDCommandKits_Traps(titan).len()==0 && Time()<deadline) wait 0.1
            array<entity> traps=FDCommandKits_Traps(titan)
            FDCommandKits_Check(traps.len()==1,"Tether Kit creates a native trap for "+type)
            FDCommandKits_Check(titan.GetActiveWeapon()==primary && titan.GetOffhandWeapon(OFFHAND_LEFT)==special && special.GetWeaponPrimaryClipCount()==ammo,"Tether Kit keeps native weapons and ammo for "+type)
            FDCommandKits_Check(FDRL_CommandKitRemaining(titan)>10.0,"Tether Kit checkpoints its remaining cooldown")
            titan.s.fdrlKitReady=Time()
            wait 0.7
            traps=FDCommandKits_Traps(titan)
            FDCommandKits_Check(traps.len()==2,"Tether Kit can keep two traps for "+type)
            titan.s.fdrlKitReady=Time()
            wait 0.7
            FDCommandKits_Check(FDCommandKits_Traps(titan).len()==2,"Tether Kit rejects a third active trap for "+type)
            titan.Destroy()
            wait 0.1
            foreach(entity trap in traps) FDCommandKits_Check(!IsValid(trap),"Tether Kit removes traps with its body")
        }
        print("[FD-ARMY] PASS finished")
    }
    catch(ex) { print("[FD-ARMY] FAIL "+ex) }
    foreach(entity body in created) if(IsValid(body)) body.Destroy()
    wait 0.5
    ServerCommand("quit")
}
