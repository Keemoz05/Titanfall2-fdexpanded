// Appended only to a fresh listen-test copy of fd_rl_server.nut.
void function FDRL_VerifyDashReserve(entity player)
{
    local run=FDRL_Run(player)
    FDRL_Check(FDRL_TitanType(player)=="brute4","Actual Brute4 with Turbo Engine kit")
    local build=run.builds.brute4
    bool lastStand=expect bool(build.lastStandUsed)
    float coreCharge=FDRL_Number(build.coreCharge)
    bool encore=expect bool(build.encoreReady)
    build.lastStandUsed=true
    build.coreCharge=0.5
    build.encoreReady=true
    FDRL_LifelinesAttach(player,run)
    FDRL_LifelinesDeath(player.GetTitanSoul(),null)
    FDRL_Check(build.lastStandUsed && build.coreCharge==0.5 && build.encoreReady,"Null shutdown damage retains life state without reading damage info")
    build.lastStandUsed=lastStand
    build.coreCharge=coreCharge
    build.encoreReady=encore
    run.shared.augments=[]
    player.SetPlayerSettingsWithMods(player.GetPlayerSettings(),["pas_mobility_dash_capacity"])
    FDRL_Apply(player)
    float nativeDrain=FDRL_Number(GetSettingsForPlayer_DodgeTable(player)["dodgePowerDrain"])
    FDRL_Check(fabs(nativeDrain-33.0)<0.001,"Turbo Engine gives three native dashes; actual="+nativeDrain)
    player.Server_SetDodgePower(40.0)
    run.shared.augments=["dash_reserve"]
    print("[FDRL-DASH] Applying Reserve to "+player.GetPlayerSettings()+" mods="+EncodeJSON({items=player.GetPlayerSettingsMods()}))
    FDRL_Apply(player)
    float drain=FDRL_Number(GetSettingsForPlayer_DodgeTable(player)["dodgePowerDrain"])
    FDRL_Check(fabs(drain-25.0)<0.001,"Brute4 Turbo Engine plus Reserve gives four dashes")
    FDRL_Check(fabs(player.GetDodgePower()/drain-40.0/nativeDrain)<0.001,"Acquisition preserves charged dashes")
    float power=player.GetDodgePower()
    FDRL_Apply(player)
    FDRL_Check(fabs(player.GetDodgePower()-power)<0.001,"Refresh does not refill or compound")
    entity soul=player.GetTitanSoul()
    foreach(string type in ["ion","scorch","northstar","ronin","tone","legion","vanguard","archon","brute4"])
    {
        TitanLoadoutDef kit
        if(type=="archon" || type=="brute4") kit=FDFW_DefaultLoadout(type=="archon"?"#DEFAULT_TITAN_1":"#DEFAULT_TITAN_6").loadout
        else kit=GetBaseTitanByClassNoPersist(type)
        soul.soul.titanLoadout=kit
        foreach(bool turbo in [false,true])
        {
            array<string> nativeMods
            if(turbo) nativeMods.append("pas_mobility_dash_capacity")
            run.shared.augments=[]
            FDRL_SyncBuilds(run)
            player.SetPlayerSettingsWithMods(kit.setFile,nativeMods)
            FDRL_ApplyEntityStats(player,run.shared.ranks,"",run.builds[type])
            float before=FDRL_Number(GetSettingsForPlayer_DodgeTable(player)["dodgePowerDrain"])
            int capacity=int(floor(100.0/before+0.5))
            player.Server_SetDodgePower(40.0)
            player.SetHealth(player.GetMaxHealth()-100)
            soul.SetShieldHealth(100)
            int health=player.GetHealth()
            run.shared.augments=["dash_reserve"]
            FDRL_SyncBuilds(run)
            FDRL_ApplyEntityStats(player,run.shared.ranks,"",run.builds[type])
            float after=FDRL_Number(GetSettingsForPlayer_DodgeTable(player)["dodgePowerDrain"])
            FDRL_Check(int(floor(100.0/after+0.5))==capacity+1,"Reserve adds one dash on "+type+" turbo="+turbo+" native="+before+" new="+after)
            FDRL_Check(fabs(player.GetDodgePower()/after-40.0/before)<0.001,"Retains charged amount on "+type)
            FDRL_Check(player.GetHealth()==health && soul.GetShieldHealth()==100,"No health/shield refill on "+type)
            float charged=player.GetDodgePower()
            FDRL_ApplyEntityStats(player,run.shared.ranks,"",run.builds[type])
            FDRL_Check(fabs(player.GetDodgePower()-charged)<0.001,"Repeated refresh on "+type)
            run.shared.augments=[]
            FDRL_SyncBuilds(run)
            FDRL_ApplyEntityStats(player,run.shared.ranks,"",run.builds[type])
            FDRL_Check(fabs(FDRL_Number(GetSettingsForPlayer_DodgeTable(player)["dodgePowerDrain"])-before)<0.001 && fabs(player.GetDodgePower()-40.0)<0.001,"Removal restores native cost/charged amount on "+type)
            print("[FDRL-DASH] PASS "+type+" turbo="+turbo+" drain="+before+" -> "+after)
        }
    }
    print("[FDRL-REWORK] PLAYER PASS Dash Reserve")
}
