// Appended only to the server script in a fresh isolated listen profile.
void function FDTitanSelection_CheckBody(entity player, entity soul, string settings, asset model, array<entity> weapons, int health, int shield, int expectedClip=1)
{
    FDRL_Check(player.GetTitanSoul()==soul && player.GetPlayerSettings()==settings && player.GetModelName()==model,"Queued selection preserves current Titan body and soul; actual="+player.GetPlayerSettings()+" soul="+soul.soul.titanLoadout.titanClass+" execution="+soul.soul.titanLoadout.titanExecution)
    FDRL_Check(player.GetHealth()==health && soul.GetShieldHealth()==shield,"Queued selection preserves health and shield")
    foreach(entity weapon in weapons) FDRL_Check(IsValid(weapon) && (player.GetMainWeapons().contains(weapon) || player.GetOffhandWeapons().contains(weapon)),"Queued selection retains exact weapons and abilities")
    FDRL_Check(weapons[0].GetWeaponPrimaryClipCount()==expectedClip,"Queued selection preserves spent ammo")
}

void function FDTitanSelection_Finisher(entity player, string label)
{
    entity target=FDTitanTeam_CreateNPC("titan_stryder_sniper",player.GetOrigin()+<0,120,0>,<0,180,0>,"Execution target",false)
    SetTeam(target,TEAM_IMC)
    target.EnableNPCFlag(NPC_IGNORE_ALL | NPC_DISABLE_SENSING)
    waitthread FDTitanSelection_Execute(player,target)
    FDRL_Check(IsAlive(player) && (!IsValid(target) || !IsAlive(target)),label+" native finisher completes after queuing another chassis")
    print("[FDRL-REWORK] PLAYER PASS native "+label+" finisher after next-Titan selection")
}

void function FDTitanSelection_Verify(entity player)
{
    entity soul=player.GetTitanSoul()
    string settings=player.GetPlayerSettings()
    asset model=player.GetModelName()
    string execution=soul.soul.titanLoadout.titanExecution
    FDRL_Check(GetTitanCharacterName(player)=="ronin" && soul.soul.titanLoadout.titanClass=="ronin","Initial Ronin transfer")
    array<entity> weapons=player.GetMainWeapons()
    weapons.extend(player.GetOffhandWeapons())
    player.SetHealth(player.GetMaxHealth()-100)
    int health=player.GetHealth()
    int shield=soul.GetShieldHealth()
    // Reproduce the ordinary loadout menu's grace-period/crate reapply path.
    player.s.inGracePeriod=true
    player.s.noFiredWeapon=true
    player.s.respawnTime=Time()
    player.s.usedLoadoutCrate=true
    weapons[0].SetWeaponPrimaryClipCount(1)
    FDTitanSelection_Request(player,6)
    FDTitanSelection_CheckBody(player,soul,settings,model,weapons,health,shield)
    FDRL_Check(soul.soul.titanLoadout.titanExecution==execution && GetTitanLoadoutForPlayer(player).titanClass=="vanguard","Ronin execution remains; Monarch queued for next Titanfall")
    FDRL_Check(!Loadouts_TryGiveTitanLoadout(player),"Direct FD reapply also keeps the current Titan")
    FDTitanSelection_CheckBody(player,soul,settings,model,weapons,health,shield)
    waitthread FDTitanSelection_Finisher(player,"Ronin")

    entity old=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
    DispatchSpawn(old)
    TitanBecomesPilot(player,old)
    wait 2.0
    old.Destroy()
    wait 1.0
    Point landing=GetTitanReplacementPoint(player,false)
    // Wait for the complete native landing/AI setup before forcing embark.
    // WaitTillHotDropComplete alone returns before this setup thread ends.
    waitthread CreateTitanForPlayerAndHotdrop(player,landing)
    WaitFrame()
    entity monarch=player.GetPetTitan()
    FDRL_Check(IsValid(monarch),"Queued Monarch creates a real replacement Titanfall")
    FDRL_Check(monarch.GetTitanSoul().soul.titanLoadout.titanClass=="vanguard" && monarch.GetMainWeapons()[0].GetWeaponClassName()=="mp_titanweapon_xo16_vanguard","Next actual Titanfall is Monarch")
    // Use the normal embark animations/signals so bubble-shield and AI threads
    // finish before the NPC transfers its soul to the player.
    player.SetOrigin(monarch.GetOrigin()+AnglesToForward(monarch.GetAngles())*100)
    var embark=FindBestEmbark(player,monarch,false)
    FDRL_Check(embark!=null,"Native embark route is available after the queued drop")
    waitthread PlayerEmbarksTitan(player,monarch,expect table(embark))
    wait 3.0
    while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
    player.SetInvulnerable()
    soul=player.GetTitanSoul()
    settings=player.GetPlayerSettings()
    model=player.GetModelName()
    execution=soul.soul.titanLoadout.titanExecution
    weapons=player.GetMainWeapons()
    weapons.extend(player.GetOffhandWeapons())
    health=player.GetHealth()
    shield=soul.GetShieldHealth()
    player.s.inGracePeriod=true
    foreach(int index in [3,0,1,2,4,5,6,3])
    {
        weapons[0].SetWeaponPrimaryClipCount(1)
        player.s.usedLoadoutCrate=true
        FDTitanSelection_Request(player,index)
        FDTitanSelection_CheckBody(player,soul,settings,model,weapons,health,shield)
        FDRL_Check(soul.soul.titanLoadout.titanExecution==execution,"Monarch keeps its execution through repeated native selections")
    }
    int custom=0
    foreach(string ref, frameworkPersistentTitanLoadout kit in frameworkPlayerLoadouts.playerLoadouts[player])
    {
        if(!["#DEFAULT_TITAN_1","#DEFAULT_TITAN_6"].contains(kit.titanName)) continue
        weapons[0].SetWeaponPrimaryClipCount(1)
        FDRL_Check(selectModdedTitanLoadoutFromClient(player,[ref]),"Custom selection accepted")
        FDTitanSelection_Close(player)
        FDTitanSelection_CheckBody(player,soul,settings,model,weapons,health,shield)
        FDRL_Check(GetTitanLoadoutForPlayer(player).titanClass==kit.titanName && soul.soul.titanLoadout.titanExecution==execution,"Custom choice queues without changing Monarch execution")
        custom++
    }
    FDRL_Check(custom==2,"Both Archon and Brute4 selection paths covered")
    FDTitanSelection_Request(player,3)
    FDRL_Check(GetTitanLoadoutForPlayer(player).titanClass=="ronin","Last selection wins for next Titanfall")
    waitthread FDTitanSelection_Finisher(player,"Monarch")
    print("[FDRL-REWORK] PLAYER PASS queued Titan selection; all nine choices, exact body/soul/weapons/ammo, Ronin and Monarch finishers, real next Monarch Titanfall")
}

void function FDTitanSelection_Queue(entity player, string type)
{
    array<string> nativeTypes=["ion","scorch","northstar","ronin","tone","legion","vanguard"]
    if(nativeTypes.contains(type)) FDTitanSelection_Request(player,nativeTypes.find(type))
    else
    {
        bool found=false
        foreach(string ref, frameworkPersistentTitanLoadout kit in frameworkPlayerLoadouts.playerLoadouts[player])
            if(kit.titanName==type)
            {
                FDRL_Check(selectModdedTitanLoadoutFromClient(player,[ref]),"Matrix accepts custom selection "+type)
                FDTitanSelection_Close(player)
                found=true
                break
            }
        FDRL_Check(found,"Matrix finds custom kit "+type)
    }
    FDRL_Check(GetTitanLoadoutForPlayer(player).titanClass==type,"Matrix next-drop selection matches "+type)
}

void function FDTitanSelection_VerifyAll(entity player)
{
    array<string> types=["ronin","ion","scorch","northstar","tone","legion","#DEFAULT_TITAN_1","#DEFAULT_TITAN_6","vanguard"]
    local run=FDRL_Run(player)
    run.shared.ranks.magazine=2
    run.shared.ranks.sprint=2
    run.shared.ranks.ability=2
    run.shared.augments=["combat_strafe","backup_xo16"]
    FDRL_SyncBuilds(run)
    string purchased=EncodeJSON({ranks=run.shared.ranks,augments=run.shared.augments})
    int cases=0
    for(int stage=0;stage<types.len();stage++)
    {
        string type=types[stage]
        FDRL_Check(player.GetTitanSoul().soul.titanLoadout.titanClass==type,"Matrix occupied chassis "+type)
        player.SetInvulnerable()
        FDRL_Apply(player)
        entity soul=player.GetTitanSoul()
        string settings=player.GetPlayerSettings()
        asset model=player.GetModelName()
        string settingsMods=EncodeJSON({mods=player.GetPlayerSettingsMods()})
        string execution=soul.soul.titanLoadout.titanExecution
        string loadout=EncodeJSON(TitanLoadoutDefToTable(soul.soul.titanLoadout))
        array<bool> passives
        for(int passive=0;passive<GetNumPassives();passive++) passives.append(SoulHasPassive(soul,passive))
        array<entity> weapons=player.GetMainWeapons()
        weapons.extend(player.GetOffhandWeapons())
        if(weapons[0].GetWeaponSettingInt(eWeaponVar.ammo_clip_size)>0) weapons[0].SetWeaponPrimaryClipCount(1)
        else if(weapons[0].IsChargeWeapon()) weapons[0].SetWeaponChargeFractionForced(0.35)
        array<string> mods
        array<int> clips
        array<int> reserves
        array<float> charges
        foreach(entity weapon in weapons)
        {
            mods.append(EncodeJSON({items=weapon.GetMods()}))
            clips.append(weapon.GetWeaponPrimaryClipCount())
            reserves.append(weapon.GetWeaponPrimaryAmmoCount())
            charges.append(weapon.IsChargeWeapon() ? weapon.GetWeaponChargeFraction() : -1.0)
        }
        player.SetHealth(player.GetMaxHealth()-100)
        if(soul.GetShieldHealthMax()>0) soul.SetShieldHealth(maxint(1,soul.GetShieldHealthMax()/3))
        SoulTitanCore_SetNextAvailableTime(soul,0.42)
        int health=player.GetHealth()
        int shield=soul.GetShieldHealth()
        float core=SoulTitanCore_GetNextAvailableTime(soul)
        foreach(bool grace in [false,true])
            foreach(string next in types)
            {
                player.s.inGracePeriod=grace
                player.s.noFiredWeapon=grace
                player.s.respawnTime=grace ? Time() : Time()-100.0
                player.s.usedLoadoutCrate=grace
                FDTitanSelection_Queue(player,next)
                FDRL_Check(!Loadouts_TryGiveTitanLoadout(player),"Matrix direct refresh denied "+type+" -> "+next)
                FDTitanSelection_CheckBody(player,soul,settings,model,weapons,health,shield,clips[0])
                FDRL_Check(EncodeJSON(TitanLoadoutDefToTable(soul.soul.titanLoadout))==loadout && soul.soul.titanLoadout.titanExecution==execution,"Matrix soul loadout/execution retained "+type+" -> "+next)
                FDRL_Check(EncodeJSON({mods=player.GetPlayerSettingsMods()})==settingsMods && fabs(SoulTitanCore_GetNextAvailableTime(soul)-core)<0.001,"Matrix settings and Core charge retained "+type)
                foreach(int index, bool passive in passives) FDRL_Check(SoulHasPassive(soul,index)==passive,"Matrix native passive retained "+type)
                foreach(int index, entity weapon in weapons)
                {
                    FDRL_Check(EncodeJSON({items=weapon.GetMods()})==mods[index] && weapon.GetWeaponPrimaryClipCount()==clips[index] && weapon.GetWeaponPrimaryAmmoCount()==reserves[index],"Matrix weapon mods/ammo retained "+type+" -> "+next)
                    if(charges[index]>=0.0) FDRL_Check(fabs(weapon.GetWeaponChargeFraction()-charges[index])<0.001,"Matrix weapon charge retained "+type+" -> "+next)
                }
                FDRL_Check(EncodeJSON({ranks=run.shared.ranks,augments=run.shared.augments})==purchased,"Matrix purchases retained "+type)
                cases++
            }
        string next=types[(stage+1)%types.len()]
        FDTitanSelection_Queue(player,next)
        waitthread FDTitanSelection_Finisher(player,type)
        FDRL_Check(soul.soul.titanLoadout.titanClass==type,"Matrix finisher keeps occupied chassis "+type)
        entity old=CreateAutoTitanForPlayer_ForTitanBecomesPilot(player)
        DispatchSpawn(old)
        TitanBecomesPilot(player,old)
        wait 2.0
        old.SetInvulnerable()
        entity oldSoul=old.GetTitanSoul()
        string oldLoadout=EncodeJSON(TitanLoadoutDefToTable(oldSoul.soul.titanLoadout))
        asset oldModel=old.GetModelName()
        array<entity> oldWeapons=old.GetMainWeapons()
        oldWeapons.extend(old.GetOffhandWeapons())
        FDTitanSelection_Queue(player,next)
        FDRL_Check(old.GetTitanSoul()==oldSoul && old.GetModelName()==oldModel && EncodeJSON(TitanLoadoutDefToTable(oldSoul.soul.titanLoadout))==oldLoadout,"Matrix disembarked Auto-Titan retains body/loadout "+type)
        foreach(entity weapon in oldWeapons) FDRL_Check(IsValid(weapon),"Matrix Auto-Titan retains weapons "+type)
        old.Destroy()
        wait 1.0
        string nextWeapon=GetTitanLoadoutForPlayer(player).primary
        Point landing=GetTitanReplacementPoint(player,false)
        waitthread CreateTitanForPlayerAndHotdrop(player,landing)
        WaitFrame()
        entity dropped=player.GetPetTitan()
        FDRL_Check(IsValid(dropped) && dropped.GetTitanSoul().soul.titanLoadout.titanClass==next && dropped.GetMainWeapons()[0].GetWeaponClassName()==nextWeapon,"Matrix actual next Titanfall "+type+" -> "+next)
        player.SetOrigin(dropped.GetOrigin()+AnglesToForward(dropped.GetAngles())*100)
        var embark=FindBestEmbark(player,dropped,false)
        FDRL_Check(embark!=null,"Matrix native embark available "+next)
        waitthread PlayerEmbarksTitan(player,dropped,expect table(embark))
        wait 3.0
        while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
        print("[FDRL-REWORK] PLAYER PASS matrix stage "+(stage+1)+"/9 current="+type+" cases="+cases+" native finisher, Auto-Titan retention and next drop="+next)
        for(int flush=0;flush<30;flush++) print("[FD-TITAN-MATRIX] flush "+stage+" "+flush)
    }
    FDRL_Check(cases==162,"Matrix covers all nine occupied/next chassis in both refresh contexts")
    print("[FDRL-REWORK] PLAYER PASS queued Titan matrix 162 cases, nine finishers and nine actual replacement drops")
}
