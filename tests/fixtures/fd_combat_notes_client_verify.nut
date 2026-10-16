// Appended only to the copied friendly-name script to inspect its real widgets.
void function FDCombatNotes_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_notes_client",void function(array<string> args) { thread FDCombatNotes_Client(args[0].tointeger()) })
}

void function FDCombatNotes_Client(int stage)
{
    wait 0.3
    if(!friendlyNames.ready) throw "Friendly name HUD not ready"
    array<string> names
    foreach(entity titan in GetClientEntArrayBySignifier("npc_titan"))
        if(IsAlive(titan) && titan.GetTargetName()=="fd_friendly_npc_titan") names.append(titan.GetTitleForUI())
    if(names.len()!=3) throw "Expected three living named friendly Titans"
    foreach(var label in friendlyNames.labels)
        if(!Hud_IsVisible(label) || !names.contains(Hud_GetUTF8Text(label))) throw "Friendly name missing from native overhead label"
    clGlobal.showingScoreboard=true
    wait 0.2
    foreach(var label in friendlyNames.labels) if(Hud_IsVisible(label)) throw "Friendly names overlap scoreboard"
    clGlobal.showingScoreboard=false
    wait 0.2
    foreach(var label in friendlyNames.labels) if(!Hud_IsVisible(label)) throw "Friendly names did not return"
    GetLocalClientPlayer().ClientCommand("jpeg fd_combat_notes_"+GetConVarString("fd_notes_label")+"_names")
    print("[FD-COMBAT-NOTES] PASS Client three real names and scoreboard visibility; screen="+GetScreenSize()[0]+"x"+GetScreenSize()[1])
    SetConVarInt("fd_notes_client_stage",stage)
}
