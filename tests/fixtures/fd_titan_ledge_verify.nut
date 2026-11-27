untyped
globalize_all_functions

void function FDArmyVerify_Init()
{
    AddCallback_EntitiesDidLoad(void function() { thread FDTitanLedge_Setup() })
}

void function FDTitanLedge_Setup()
{
    entity titan = null
    try
    {
        FD_createHarvester()
        vector spawn = GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        titan = FDTitanTeam_CreateNPC(FDTitanGuard_Preset("ion"), spawn, <0,0,0>, "Ledge test", false)
        FDTitanLedge_Verify(titan)
    }
    catch (error)
    {
        print("[FD-ARMY] FAIL " + error)
    }
    if (IsValid(titan)) titan.Destroy()
}

void function FDTitanLedge_Verify(entity titan)
{
    vector edge = FDTitanTeam_VerifyHop(titan)
    vector start = titan.GetOrigin()
    wait 0.3
    int health = titan.GetHealth()
    bool hopped = FDTitanTeam_VerifyDescend(titan, edge)
    wait 0.3
    if (!hopped || !IsAlive(titan) || !titan.IsOnGround() || start.z - titan.GetOrigin().z < 96.0 || titan.GetHealth() != health)
        throw "Titan did not reach the lower lane intact: " + start + " to " + titan.GetOrigin()
    print("[FD-ARMY] PASS grounded below the ledge at " + titan.GetOrigin())
    print("[FD-ARMY] PASS finished")
}

