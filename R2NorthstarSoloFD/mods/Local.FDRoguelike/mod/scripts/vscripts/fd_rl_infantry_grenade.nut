global function FDRL_InfantryGrenadeToss

void function FDRL_InfantryGrenadeToss(entity weapon,entity frag)
{
    #if SERVER
    Grenade_OnPlayerNPCTossGrenade_Common(weapon,frag)
    FDRL_InfantryRecordGrenade(weapon.GetWeaponOwner(),frag)
    #endif
}
