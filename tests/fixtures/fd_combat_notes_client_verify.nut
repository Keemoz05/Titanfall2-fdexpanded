// Native nameplate inspection only; no additional labels are created.
void function FDCombatNotes_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_notes_client",void function(array<string> args) { thread FDCombatNotes_Client(args[0].tointeger()) })
}

void function FDCombatNotes_Client(int stage)
{
    wait 0.5
    array<string> names
    foreach(entity titan in GetClientEntArrayBySignifier("npc_titan"))
    {
        if(!IsAlive(titan) || titan.GetTargetName()!="fd_friendly_npc_titan") continue
        names.append(titan.GetTitleForUI())
        print("[FD-COMBAT-NOTES] native nameplate title="+titan.GetTitleForUI()+" bossName="+titan.GetBossPlayerName()+" boss="+titan.GetBossPlayer())
    }
    if(names.len()!=3) throw "Expected three living named friendly Titans"
    if(friendlyNames.plates.len()==0) throw "No native friendly nameplates created"
    clGlobal.showingScoreboard=true
    wait 0.2
    if(friendlyNames.plates.len()!=0) throw "Friendly nameplates overlap scoreboard"
    clGlobal.showingScoreboard=false
    wait 0.2
    if(friendlyNames.plates.len()==0) throw "Friendly nameplates did not return"
    GetLocalClientPlayer().ClientCommand("jpeg fd_combat_notes_"+GetConVarString("fd_notes_label")+"_names")
    print("[FD-COMBAT-NOTES] PASS Client three replicated NPC names, native plates and scoreboard visibility; rendering requires screenshot review; screen="+GetScreenSize()[0]+"x"+GetScreenSize()[1])
    SetConVarInt("fd_notes_client_stage",stage)
}
