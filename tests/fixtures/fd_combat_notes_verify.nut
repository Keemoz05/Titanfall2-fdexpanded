// Appended only to a fresh copied server by -CombatNotes.
entity function FDCombatNotes_Hook(entity player)
{
    foreach(entity hook in GetEntArrayByClass_Expensive("grapple_hook")) if(hook.GetOwner()==player) return hook
    return null
}

void function FDCombatNotes_Pilot( entity player )
{
    local run=FDRL_Run(player)
    run.pilotAugments=["movement_demon"]
    entity original=player.TakeOffhandWeapon_NoDelete(OFFHAND_SPECIAL)
    player.GiveOffhandWeapon("mp_ability_cloak",OFFHAND_SPECIAL)
    entity tactical=player.GetOffhandWeapon(OFFHAND_SPECIAL)
    FDRL_Apply(player)
    wait 0.2
    array<entity> offhands=player.GetOffhandWeapons()
    entity grenade=player.GetOffhandWeapon(OFFHAND_ORDNANCE)
    array<entity> guns=player.GetMainWeapons()
    vector start=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()+<0,0,300>
    player.SetOrigin(start)
    player.SetVelocity(<0,0,0>)
    player.SnapEyeAngles(<45,0,0>)
    player.SetSuitGrapplePower(37.0)
    run.pilotReady <- {}
    print("[FD-COMBAT-NOTES] before cast context="+player.ContextAction_IsActive()+" parent="+player.GetParent()+" phase="+player.IsPhaseShifted()+" mods="+EncodeJSON({mods=player.GetPlayerSettingsMods()})+" pilot="+EncodeJSON({ids=run.pilotAugments}))
    FDRL_Check(!player.HasGrapple(),"Fixture has Cloak as its normal tactical")
    FDRL_PilotPower(player,5,false)
    float launchDeadline=Time()+0.7
    while(!("5" in run.pilotReady) && Time()<launchDeadline) WaitFrame()
    entity hook=FDCombatNotes_Hook(player)
    print("[FD-COMBAT-NOTES] after cast hook="+hook+" marker="+("fdrlAddedGrapple" in player.s)+" meter="+player.GetSuitGrapplePower()+" ready="+EncodeJSON(run.pilotReady))
    FDRL_Check(IsValid(hook) && "fdrlAddedGrapple" in player.s,"Added Grapple launches a real owned hook with Cloak equipped")
    FDRL_Check("5" in run.pilotReady && run.pilotReady["5"]>Time()+13.0,"A real cast starts the independent cooldown")
    float deadline=Time()+1.0
    float horizontal=0.0
    while(Time()<deadline)
    {
        horizontal=max(horizontal,Distance2D(<0,0,0>,player.GetVelocity()))
        wait 0.1
    }
    FDRL_Check(horizontal>50.0,"Actual Grapple attachment pulls the Pilot horizontally: speed="+horizontal)
    FDRL_PilotPower(player,5,true)
    deadline=Time()+1.0
    while("fdrlAddedGrapple" in player.s && Time()<deadline) WaitFrame()
    FDRL_Check(!("fdrlAddedGrapple" in player.s) && fabs(player.GetSuitGrapplePower()-37.0)<0.1,"Release ends the added cast and restores the native meter")
    FDRL_Check(player.GetOffhandWeapon(OFFHAND_SPECIAL)==tactical && player.GetOffhandWeapon(OFFHAND_ORDNANCE)==grenade && player.GetMainWeapons().len()==guns.len(),"Grapple retains the exact normal tactical, grenade and guns")
    FDRL_Check(player.GetOffhandWeapons().len()==offhands.len(),"Temporary Grapple carrier is removed")
    foreach(entity weapon in offhands) FDRL_Check(player.GetOffhandWeapons().contains(weapon),"Grapple retains every original offhand entity")
    foreach(entity gun in guns) FDRL_Check(player.GetMainWeapons().contains(gun),"Grapple retains every original gun entity")
    player.TakeOffhandWeapon(OFFHAND_SPECIAL)
    player.GiveExistingOffhandWeapon(original,OFFHAND_SPECIAL)
    wait 0.5
    player.SetOrigin(start)
    player.SetVelocity(<0,0,0>)
    player.SnapEyeAngles(<45,0,0>)
    wait 0.2
    player.SetSuitGrapplePower(80.0)
    run.pilotReady <- {}
    print("[FD-COMBAT-NOTES] native-copy before context="+player.ContextAction_IsActive()+" parent="+player.GetParent()+" has="+player.HasGrapple()+" may="+player.MayGrapple())
    FDRL_PilotPower(player,5,false)
    launchDeadline=Time()+0.7
    while(!("5" in run.pilotReady) && Time()<launchDeadline) WaitFrame()
    FDRL_Check("5" in run.pilotReady && run.pilotReady["5"]>Time()+13.0 && IsValid(FDCombatNotes_Hook(player)),"Added Grapple also works beside the native Grapple tactical: ready="+EncodeJSON(run.pilotReady)+" marker="+("fdrlAddedGrapple" in player.s)+" meter="+player.GetSuitGrapplePower()+" context="+player.ContextAction_IsActive()+" parent="+player.GetParent())
    FDRL_PilotPower(player,5,true)
    deadline=Time()+1.0
    while("fdrlAddedGrapple" in player.s && Time()<deadline) WaitFrame()
    FDRL_Check(player.GetOffhandWeapon(OFFHAND_SPECIAL)==original && fabs(player.GetSuitGrapplePower()-80.0)<=1.0,"Native Grapple and its charge survive the added copy (one native recharge tick allowed): actual="+player.GetSuitGrapplePower()+" same="+(player.GetOffhandWeapon(OFFHAND_SPECIAL)==original)+" marker="+("fdrlAddedGrapple" in player.s))
    PhaseShift(player,0.0,1.0)
    wait 0.1
    FDRL_Check(player.IsPhaseShifted(),"Blocked-cast fixture enters native Phase Shift")
    player.SetSuitGrapplePower(80.0)
    run.pilotReady <- {}
    FDRL_PilotPower(player,5,false)
    FDRL_Check(!("5" in run.pilotReady) && !("fdrlAddedGrapple" in player.s) && fabs(player.GetSuitGrapplePower()-80.0)<0.1,"A blocked cast has no added cooldown or native charge loss")
    deadline=Time()+2.0
    while(player.IsPhaseShifted() && Time()<deadline) WaitFrame()
    FDRL_Check(!player.IsPhaseShifted(),"Phase Shift ends before the body-transfer fixture")
    print("[FD-COMBAT-NOTES] PASS Pilot real Grapple hook/pull/release, native duplicate, independent cooldown, rejected cast and exact inventory retention")
}

void function FDCombatNotes_Titan( entity player )
{
    local run=FDRL_Run(player)
    run.shared.augments=[]
    FDRL_Apply(player)
    FDRL_Check(FDRL_Grant(player,"melee_repair",FDRL_Type(player),true),"Melee Repair is purchasable")
    FDRL_Check(!FDRL_Grant(player,"melee_repair",FDRL_Type(player),true),"Melee Repair rejects a duplicate grant")
    foreach(string type in FDRL_TYPES)
        FDRL_Check(run.builds[type].augments.contains("melee_repair") && FDRL_CategoryStep(run.builds[type],"Defense")==0,"Melee Repair is shared and usable on "+type)
    entity target=FDTitanTeam_CreateNPC("titan_atlas_tracker",player.GetOrigin()+<400,0,0>,<0,0,0>,"Enemy health fixture",false)
    SetTeam(target,TEAM_IMC)
    target.EnableNPCFlag(NPC_IGNORE_ALL)
    target.SetMaxHealth(100000)
    target.SetHealth(100000)
    target.GetTitanSoul().SetShieldHealth(0)
    int amount=int(player.GetMaxHealth()*0.05)
    foreach(int source in [eDamageSourceId.melee_titan_punch,eDamageSourceId.melee_titan_sword])
    {
        player.SetHealth(1000)
        target.TakeDamage(100,player,player,{damageSourceId=source,scriptType=DF_MELEE})
        FDRL_Check(player.GetHealth()==1000+amount,"Native melee restores exactly 5% max HP: "+DamageSourceIDToString(source)+" actual="+player.GetHealth())
    }
    player.SetHealth(player.GetMaxHealth()-1)
    target.TakeDamage(100,player,player,{damageSourceId=eDamageSourceId.melee_titan_punch,scriptType=DF_MELEE})
    FDRL_Check(player.GetHealth()==player.GetMaxHealth(),"Melee Repair caps at full health")
    player.SetHealth(1000)
    target.GetTitanSoul().SetShieldHealth(target.GetTitanSoul().GetShieldHealthMax())
    target.TakeDamage(100,player,player,{damageSourceId=eDamageSourceId.melee_titan_punch,scriptType=DF_MELEE})
    FDRL_Check(player.GetHealth()==1000+amount,"Shield-only melee heals once")
    player.SetHealth(1000)
    target.GetTitanSoul().SetShieldHealth(50)
    target.TakeDamage(100,player,player,{damageSourceId=eDamageSourceId.melee_titan_sword,scriptType=DF_MELEE})
    FDRL_Check(player.GetHealth()==1000+amount,"Melee crossing shield and health heals once")
    player.SetHealth(1000)
    target.TakeDamage(100,player,player,{damageSourceId=eDamageSourceId.mp_titanweapon_40mm})
    FDRL_Check(player.GetHealth()==1000,"Gun damage does not heal")
    target.SetInvulnerable()
    target.TakeDamage(100,player,player,{damageSourceId=eDamageSourceId.melee_titan_punch,scriptType=DF_MELEE})
    FDRL_Check(player.GetHealth()==1000,"Blocked melee does not heal")
    target.ClearInvulnerable()
    SetTeam(target,TEAM_MILITIA)
    target.TakeDamage(100,player,player,{damageSourceId=eDamageSourceId.melee_titan_punch,scriptType=DF_MELEE})
    FDRL_Check(player.GetHealth()==1000,"Friendly melee does not heal")
    SetTeam(target,TEAM_IMC)
    target.GetTitanSoul().SetShieldHealth(0)
    entity grunt=CreateNPC("npc_soldier",TEAM_IMC,target.GetOrigin()+<0,200,0>,<0,0,0>)
    DispatchSpawn(grunt)
    grunt.EnableNPCFlag(NPC_IGNORE_ALL)
    player.SetHealth(1000)
    grunt.TakeDamage(10000,player,player,{damageSourceId=eDamageSourceId.melee_titan_punch,scriptType=DF_MELEE})
    FDRL_Check(player.GetHealth()==1000+amount,"A lethal infantry melee hit heals once")
    if(IsValid(grunt)) grunt.Destroy()
    player.SetHealth(1000)
    TitanLoadoutDef kit=GetBaseTitanByClassNoPersist("ronin")
    entity auto=CreateAutoTitanForPlayer_FromTitanLoadout(player,kit,player.GetOrigin()+<0,400,0>,<0,0,0>)
    DispatchSpawn(auto)
    auto.EnableNPCFlag(NPC_IGNORE_ALL)
    FDRL_Check(FDRL_TitanOwner(auto)==player,"Auto-Titan has the player's real ownership")
    auto.SetHealth(1000)
    target.TakeDamage(100,auto,auto,{damageSourceId=eDamageSourceId.melee_titan_sword,scriptType=DF_MELEE})
    FDRL_Check(auto.GetHealth()==1000+int(auto.GetMaxHealth()*0.05),"Auto-Titan melee heals the attacking body")
    auto.GetTitanSoul().SetShieldHealth(0)
    auto.TakeDamage(100000,target,target,{damageSourceId=eDamageSourceId.mp_titanweapon_40mm})
    wait 0.2
    FDRL_Check(GetDoomedState(auto),"Auto-Titan enters native doom")
    auto.SetHealth(1000)
    target.TakeDamage(100,auto,auto,{damageSourceId=eDamageSourceId.melee_titan_sword,scriptType=DF_MELEE})
    FDRL_Check(GetDoomedState(auto) && auto.GetHealth()==1000+int(auto.GetMaxHealth()*0.05),"Doomed Auto-Titan heals while preserving doom: actual="+auto.GetHealth()+" max="+auto.GetMaxHealth()+" doom="+GetDoomedState(auto))
    int autoDoomedMax=auto.GetMaxHealth()
    run.shared.augments=[]
    FDRL_Apply(player)
    FDRL_ApplyEntityStats(auto,run.shared.ranks,"",run.builds.ronin)
    FDRL_Check(auto.GetMaxHealth()==autoDoomedMax && GetDoomedState(auto),"Doomed Auto-Titan keeps its native HP cap when augments change")
    FDRL_Check(FDRL_Grant(player,"melee_repair",FDRL_Type(player),true),"Melee Repair can be granted while the owned Auto-Titan is doomed")
    FDRL_ApplyEntityStats(auto,run.shared.ranks,"",run.builds.ronin)
    FDRL_Check(auto.GetMaxHealth()==autoDoomedMax && GetDoomedState(auto),"Doomed Auto-Titan keeps its native HP cap after Melee Repair is applied")
    player.GetTitanSoul().SetShieldHealth(0)
    player.ClearInvulnerable()
    player.TakeDamage(100000,target,target,{damageSourceId=eDamageSourceId.mp_titanweapon_40mm})
    player.SetInvulnerable()
    wait 0.2
    FDRL_Check(GetDoomedState(player),"Player Titan enters native doom")
    int playerDoomedMax=player.GetMaxHealth()
    run.shared.augments=[]
    FDRL_Apply(player)
    FDRL_Check(player.GetMaxHealth()==playerDoomedMax && GetDoomedState(player),"Doomed player Titan keeps its native HP cap when augments change")
    FDRL_Check(FDRL_Grant(player,"melee_repair",FDRL_Type(player),true),"Melee Repair can be bought while the player Titan is doomed")
    FDRL_Check(player.GetMaxHealth()==playerDoomedMax && GetDoomedState(player),"Doomed player Titan keeps its native HP cap after buying Melee Repair")
    amount=int(player.GetMaxHealth()*0.05)
    player.SetHealth(1000)
    target.TakeDamage(100,player,player,{damageSourceId=eDamageSourceId.melee_titan_punch,scriptType=DF_MELEE})
    FDRL_Check(GetDoomedState(player) && player.GetHealth()==1000+amount,"Doomed player Titan heals while preserving doom")
    player.ClearDoomed()
    player.GetTitanSoul().DisableDoomed()
    auto.Destroy()
    target.Destroy()
    wait 1.0
    print("[FD-COMBAT-NOTES] PASS Titan native melee, shields, cap, exclusions, shared ownership and doomed player/Auto-Titan")
}

void function FDCombatNotes_Names(entity player)
{
    vector view=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
    player.SetOrigin(view)
    player.SnapEyeAngles(<0,0,0>)
    int index=0
    foreach(entity friendly in GetNPCArray())
    {
        if(!IsAlive(friendly) || friendly.GetTargetName()!="fd_friendly_npc_titan") continue
        friendly.EnableNPCFlag(NPC_IGNORE_ALL)
        friendly.SetOrigin(view+<700,float(index-1)*320.0,0>)
        index++
    }
    FDRL_Check(index==3,"Three real friendly slots are present for HUD checks")
    foreach(string preset in ["titan_atlas_stickybomb","titan_atlas_tracker","titan_ogre_meteor","titan_ogre_minigun","titan_stryder_sniper","titan_stryder_leadwall","titan_atlas_vanguard"])
    {
        string normal="npc_"+preset
        string friendly="fd_friendly_"+preset
        foreach(string key in ["BehaviorSelector","npc_titan_player_settings","DefaultModelName","WeaponCapacity"])
            FDRL_Check(Dev_GetAISettingByKeyField_Global(normal,key)==Dev_GetAISettingByKeyField_Global(friendly,key),"Friendly AI inherits "+key+" for "+preset)
        FDRL_Check(Dev_GetAISettingByKeyField_Global(friendly,"ui_targetinfo")=="","Friendly native automatic plate disabled for "+preset)
    }
    ServerToClientStringCommand(player,"fd_notes_client 1")
    float deadline=Time()+5.0
    while(GetConVarInt("fd_notes_client_stage")!=1 && Time()<deadline) WaitFrame()
    FDRL_Check(GetConVarInt("fd_notes_client_stage")==1,"Client friendly name checks complete")
    wait 1.0
    // The following direct body transfer must not race native auto-rodeo. Keep
    // the friendly nameplate fixtures outside Grapple range during Pilot tests.
    foreach(entity friendly in GetNPCArray())
        if(IsAlive(friendly) && friendly.GetTargetName()=="fd_friendly_npc_titan") friendly.SetOrigin(view+<0,2000,0>)
}
