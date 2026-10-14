// Appended only to the isolated client file; captures real ability dispatch.
array<string> fdControlCommands
void function FDControls_AbilityCommand(entity player,string command)
{
    fdControlCommands.append(command)
    player.ClientCommand(command)
}
void function FDControls_Check(bool condition,string detail)
{
    if(!condition) throw "[FD-CONTROLS] FAIL "+detail
}
void function FDControls_Verify()
{
    while(GetConVarInt("fd_controls_stage")!=1) WaitFrame()
    wait 0.5
    try
    {
        entity player=GetLocalClientPlayer()
        array<entity> guns=player.GetMainWeapons()
        FDControls_Check(guns.len()==3,"three regular Pilot guns")
        entity mgl=null
        foreach(entity gun in guns) if(gun.GetWeaponClassName()=="mp_weapon_mgl") mgl=gun
        FDControls_Check(IsValid(mgl) && mgl.GetWeaponType()==WT_ANTITITAN,"MGL native type")
        foreach(bool shift in [false,true])
        {
            file.leftShift=shift
            foreach(int i in [2,1,0])
            {
                FDRL_NumberPressed(player,i+1)
                FDRL_NumberReleased(player,i+1)
                wait 0.8
                FDControls_Check(player.GetActiveWeapon()==guns[i],"Pilot number "+(i+1)+" shift="+shift)
            }
        }
        file.leftShift=false
        FDControls_Check(fdControlCommands.len()==0 && file.heldKeys.len()==0,"Pilot 1-3 do not send ability presses/releases")
        foreach(int i in [2,1,0])
        {
            FDRL_DirectWeapon(player,i)
            wait 0.8
            FDControls_Check(player.GetActiveWeapon()==guns[i],"Pilot F1-F3 slot "+i)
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
            FDControls_Check(visited.len()==3 && visited.contains(mgl),"Pilot wheel direction "+direction)
        }
        foreach(int slot in [4,5])
        {
            FDRL_NumberPressed(player,slot)
            FDRL_NumberReleased(player,slot)
            FDControls_Check(fdControlCommands[fdControlCommands.len()-2]=="fd_ability "+slot && fdControlCommands.top()=="fd_ability "+slot+" up","Pilot added power "+slot)
        }
        fdControlCommands.clear()
        print("[FD-CONTROLS] PASS Pilot 1-3/Shift+1-3, F1-F3, wheel both ways, MGL and 4/5 routing")
        SetConVarInt("fd_controls_stage",2)
        while(GetConVarInt("fd_controls_stage")!=3) WaitFrame()
        wait 0.2
        FDControls_Check(player.IsTitan(),"actual Titan for ability routing")
        foreach(int shiftKey in [0,1,2])
        {
            for(int slot=1;slot<=9;slot++)
            {
                file.leftShift=shiftKey==1
                file.rightShift=shiftKey==2
                int assigned=shiftKey==0?slot:slot+9
                FDRL_NumberPressed(player,slot)
                file.leftShift=false
                file.rightShift=false
                FDRL_NumberReleased(player,slot)
                FDControls_Check(fdControlCommands[fdControlCommands.len()-2]=="fd_ability "+assigned && fdControlCommands.top()=="fd_ability "+assigned+" up","Titan routing/release for slot "+assigned)
            }
        }
        FDControls_Check(file.heldKeys.len()==0,"all Titan keys released")
        print("[FD-CONTROLS] PASS Titan 1-9, both Shift keys and original-slot release")
        SetConVarInt("fd_controls_stage",4)
        for(int i=0;i<80;i++) print("[FD-CONTROLS] flush "+i)
    }
    catch(ex) { print("[FD-CONTROLS] FAIL "+ex) }
}
