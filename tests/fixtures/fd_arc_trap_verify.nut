// Appended to the copied checkpoint script; never reads live saves.
#if SERVER
table function FDArc_Record(entity player,string id,int offset=0)
{
    return {kind="arc",id=id,owner=FDRL_PlayerIdentity(player),origin=FDRL_VectorData(player.GetOrigin()+<150+offset,0,0>),
        angles=[0.0,90.0,0.0],reward="burnmeter_arc_trap",round=0,remaining=5.0}
}

void function FDArc_Seed(entity player)
{
    waitthread FDRL_RestoreInventoryState(player,[])
    FDRL_ClearOwnedEquipment()
    FDResume_Check(!IsValid(player.GetOffhandWeapon(OFFHAND_EQUIPMENT)),"Arc fixture starts with empty equipment slot")
    // Cover the temporary launcher with both an empty and an occupied slot.
    foreach(bool occupied in [false,true])
    {
        if(occupied) player.GiveOffhandWeapon("mp_ability_holopilot_nova",OFFHAND_EQUIPMENT,[])
        table before=occupied ? FDRL_WeaponData(player.GetOffhandWeapon(OFFHAND_EQUIPMENT)) : {}
        table record=FDArc_Record(player,"temporary_arc")
        entity trap=FDRL_CreateArcTrap(player,record)
        FDResume_Check(IsValid(trap) && FDRL_CaptureEquipment().len()==1,"Temporary launcher creates a deployed trap")
        FDResume_Check(occupied ? FDRL_JSONEqual(before,FDRL_WeaponData(player.GetOffhandWeapon(OFFHAND_EQUIPMENT))) : !IsValid(player.GetOffhandWeapon(OFFHAND_EQUIPMENT)),"Temporary launcher restores its slot")
        trap.s.fdrlSilentRemoval <- true
        trap.Destroy()
        record.origin=[]
        bool rejected=false
        try { FDRL_CreateArcTrap(player,record) } catch(ex) { rejected=true }
        FDResume_Check(rejected && FDRL_CaptureEquipment().len()==0,"Invalid trap construction fails without a leftover projectile")
        FDResume_Check(occupied ? FDRL_JSONEqual(before,FDRL_WeaponData(player.GetOffhandWeapon(OFFHAND_EQUIPMENT))) : !IsValid(player.GetOffhandWeapon(OFFHAND_EQUIPMENT)),"Temporary failure restores its slot")
        if(occupied) player.TakeOffhandWeapon(OFFHAND_EQUIPMENT)
    }
    PlayerInventory_PushInventoryItemByBurnRef(player,"burnmeter_arc_trap")
    WaitFrame()
    entity carried=player.GetOffhandWeapon(OFFHAND_INVENTORY)
    FDResume_Check(IsValid(carried) && carried.GetWeaponClassName()=="mp_weapon_arc_trap","Carried Arc Trap equipped in inventory")
    carried.SetWeaponPrimaryClipCount(37)
    table weaponBefore=FDRL_WeaponData(carried)
    array inventoryBefore=FDRL_CaptureInventoryState(player)
    array<entity> guns=player.GetMainWeapons()
    entity active=player.GetActiveWeapon()
    // Preserve the reported save's carried/deployed ID overlap and distinct traps.
    array records=[FDArc_Record(player,FDRL_EquipmentID(carried)),FDArc_Record(player,"second_arc",100)]
    FDRL_RestoreEquipment(records)
    FDRL_RestoreEquipment(records)
    FDResume_Check(FDRL_CaptureEquipment().len()==2,"Multiple trap restore is idempotent")
    FDResume_Check(player.GetOffhandWeapon(OFFHAND_INVENTORY)==carried && FDRL_JSONEqual(weaponBefore,FDRL_WeaponData(carried)),"Carried weapon entity, mods and spent ammo stay exact")
    FDResume_Check(FDRL_JSONEqual(inventoryBefore,FDRL_CaptureInventoryState(player)) && carried.e.burnReward=="burnmeter_arc_trap" && FDRL_EquipmentID(carried)==inventoryBefore[0].id,"Carried inventory and metadata stay exact")
    table invalid=FDArc_Record(player,"invalid_arc")
    invalid.origin=[]
    bool rejected=false
    try { FDRL_CreateArcTrap(player,invalid) } catch(ex) { rejected=true }
    FDResume_Check(rejected && player.GetOffhandWeapon(OFFHAND_INVENTORY)==carried && FDRL_JSONEqual(weaponBefore,FDRL_WeaponData(carried)) && FDRL_CaptureEquipment().len()==2,"Failed reused-launcher construction preserves carried trap and existing world")
    array<entity> afterGuns=player.GetMainWeapons()
    FDResume_Check(afterGuns.len()==guns.len() && player.GetActiveWeapon()==active && !IsValid(player.GetOffhandWeapon(OFFHAND_EQUIPMENT)),"Main gun count, selected weapon and empty equipment slot stay exact")
    for(int i=0;i<guns.len();i++) FDResume_Check(guns[i]==afterGuns[i],"Main gun entity stays exact")
    print("[FD-ARC] PASS temporary/reused launchers, failure cleanup, exact carried ammo/mods/metadata/guns and repeated multi-trap restore")
}

void function FDArc_Resumed(entity player,table saved)
{
    array inventory=FDRL_CaptureInventoryState(player)
    array gear=FDRL_CaptureEquipment()
    FDResume_Check(inventory.len()==2 && FDRL_JSONEqual(inventory,saved.players[FDRL_PlayerIdentity(player)].inventoryState),"Restored mixed carried inventory order and metadata")
    table arc
    foreach(item in inventory) if(item.ref=="burnmeter_arc_trap") arc=expect table(item)
    FDResume_Check(arc.len()>0,"Saved carried Arc Trap restored")
    FDResume_Check(gear.len()==3,"Restored sentry and both traps")
    int traps=0
    foreach(record in gear)
        if(record.kind=="arc")
        {
            traps++
            bool matched=false
            foreach(expected in saved.equipment)
                if(expected.id==record.id)
                {
                    matched=true
                    FDResume_Check(FDRL_JSONEqual(record.origin,expected.origin) && FDRL_JSONEqual(record.angles,expected.angles) && record.owner==expected.owner && record.reward==expected.reward && record.round==expected.round && record.remaining<=expected.remaining+0.1,"Restored trap pose/owner/reward/round/cooldown")
                }
            FDResume_Check(matched,"Restored trap ID exists in the saved world")
        }
    FDResume_Check(traps==2,"Both deployed traps return")
    // Expose the lower carried Arc Trap before a second JSON world restore.
    waitthread FDRL_RestoreInventoryState(player,[arc])
    entity carried=player.GetOffhandWeapon(OFFHAND_INVENTORY)
    table before=FDRL_WeaponData(carried)
    FDRL_ClearOwnedEquipment()
    FDRL_RestoreEquipment(expect array(saved.equipment))
    FDRL_RestoreEquipment(expect array(saved.equipment))
    FDResume_Check(FDRL_CaptureEquipment().len()==3 && carried==player.GetOffhandWeapon(OFFHAND_INVENTORY) && FDRL_JSONEqual(before,FDRL_WeaponData(carried)),"JSON world restore with carried Arc Trap keeps inventory weapon and prevents duplicates")
    waitthread FDRL_RestoreInventoryState(player,inventory)
    print("[FD-ARC] PASS restarted "+GetConVarString("fd_resume_stage")+" with mixed inventory, matching carried/deployed ID, trap pose/metadata and repeated JSON restore")
}
#endif
