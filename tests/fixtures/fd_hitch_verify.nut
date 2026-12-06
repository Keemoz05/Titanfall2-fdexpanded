untyped
globalize_all_functions

// Crash and stutter fixes:
// - Execution Cover smoke no longer throws in smokescreen.nut (helper entity is not a weapon).
// - FDRL_HexEncode/FDRL_HexDecode run in linear time; the old byte-by-byte "+=" froze the game.
// - The profile sync still reaches the client and is saved.

void function FDHitch_Check(var ok,string message)
{
    if(!ok) throw message
    print("[FD-HITCH] PASS "+message)
}
void function FDHitch_Info(string message) { print("[FD-HITCH] INFO "+message) }

#if UI
bool fdHitchStarted=false
void function FDHitch_UIInit()
{
    var main=GetMenu("MainMenu")
    void functionref() original=uiGlobal.menuData[main].openFunc
    AddMenuEventHandler(main,eUIEvent.MENU_OPEN,void function() : (original) { thread original(); thread FDHitch_Start() })
}
void function FDHitch_Start()
{
    if(fdHitchStarted) return
    fdHitchStarted=true
    wait 3.0
    try
    {
        if(FDRL_ProfileNeedsChoice())
        {
            FDRL_CreateProfileChoice(false)
            waitthread FDRL_ProfileSubmitName()
        }
        while(FDRL_ProfileChanging()) WaitFrame()
        CloseAllDialogs()
        FDSolo_Open(null)
        SetConVarInt("fd_solo_port",GetConVarInt("fd_hitch_port"))
        SetConVarString("fd_solo_map","mp_homestead")
        SetConVarString("fd_solo_playlist","fd_easy")
        FDSolo_Start()
        print("[FD-HITCH] PASS UI launch")
    }
    catch(ex) { print("[FD-HITCH] FAIL UI "+ex); ClientCommand("quit") }
}
#endif

#if CLIENT
void function FDHitch_ClientInit()
{
    AddServerToClientStringCommandCallback("fd_hitch_test",void function(array<string> args)
    {
        if(args.len()==1 && args[0]=="bench") thread FDHitch_Bench()
    })
    print("[FD-HITCH] PASS CLIENT compile")
}

// The previous implementations, kept here only to compare output and timing.
string function FDHitch_OldEncode( string text )
{
    string encoded = ""
    for ( int i = 0; i < text.len(); i++ ) encoded += format( "%02x", text[i] )
    return encoded
}
string function FDHitch_OldDecode( string encoded )
{
    string digits = "0123456789abcdef"
    string decoded = ""
    for ( int i = 0; i < encoded.len(); i += 2 )
    {
        var high = digits.find( encoded.slice( i, i + 1 ) )
        var low = digits.find( encoded.slice( i + 1, i + 2 ) )
        decoded += format( "%c", expect int( high ) * 16 + expect int( low ) )
    }
    return decoded
}

void function FDHitch_Bench()
{
    try
    {
        // A JSON payload the size of a real saved profile (about 42 KB).
        table data = {}
        int n = 0
        string json = ""
        while ( json.len() < 42000 )
        {
            for ( int i = 0; i < 40; i++ ) { data[ "entry_" + n ] <- { name = "Titan loadout " + n, xp = n * 37, tags = [ "ion", "scorch", "augment_" + n ] }; n++ }
            json = EncodeJSON( data )
        }
        FDHitch_Info( "payload chars=" + json.len() )
        float t0 = PlatformTime()
        string oldHex = FDHitch_OldEncode( json )
        float oldEnc = PlatformTime() - t0
        t0 = PlatformTime()
        string oldText = FDHitch_OldDecode( oldHex )
        float oldDec = PlatformTime() - t0
        t0 = PlatformTime()
        string newHex = FDRL_HexEncode( json )
        float newEnc = PlatformTime() - t0
        t0 = PlatformTime()
        string newText = FDRL_HexDecode( newHex )
        float newDec = PlatformTime() - t0
        FDHitch_Info( format( "old encode %.3fs decode %.3fs | new encode %.4fs decode %.4fs", oldEnc, oldDec, newEnc, newDec ) )
        FDHitch_Check( newHex == oldHex, "new hex text matches the old format exactly" )
        FDHitch_Check( newText == json && oldText == json, "decoding returns the original 42 KB text" )
        FDHitch_Check( newEnc + newDec < 0.1, "new encode + decode of 42 KB takes under 0.1 s" )
        FDHitch_Check( oldEnc + oldDec > 5.0 * ( newEnc + newDec ), "new code is at least 5x faster than the old code" )

        string bytes = ""
        for ( int i = 1; i < 256; i++ ) bytes += format( "%c", i )
        FDHitch_Check( FDRL_HexDecode( FDRL_HexEncode( bytes ) ) == bytes, "every byte value 1-255 round-trips" )
        FDHitch_Check( FDRL_HexEncode( "" ) == "" && FDRL_HexDecode( "" ) == "", "empty text round-trips" )
        bool threw = false
        try { FDRL_HexDecode( "zz" ) } catch ( e1 ) { threw = true }
        FDHitch_Check( threw, "invalid hex is rejected" )
        threw = false
        try { FDRL_HexDecode( "abc" ) } catch ( e2 ) { threw = true }
        FDHitch_Check( threw, "odd-length hex is rejected" )
        print( "[FD-HITCH] PASS CLIENT finished" )
    }
    catch ( ex ) { print( "[FD-HITCH] FAIL CLIENT " + ex ) }
    entity player = GetLocalClientPlayer()
    if ( IsValid( player ) ) player.ClientCommand( "fd_hitch_done" )
}
#endif

#if SERVER
bool fdHitchClientDone=false
void function FDHitch_ServerInit()
{
    ClassicMP_SetCustomIntro(ClassicMP_DefaultNoIntro_Setup,ClassicMP_DefaultNoIntro_GetLength())
    AddClientCommandCallback("fd_hitch_done",bool function(entity player,array<string> args) { fdHitchClientDone=true; return true })
    AddCallback_EntitiesDidLoad(void function() { thread FDHitch_Run() })
}

void function FDHitch_Flush(entity player,table result) { result.ok=FDRL_ProfileFlush(player) }

void function FDHitch_Run()
{
    try
    {
        float deadline=Time()+100.0
        while((GetGameState()!=eGameState.Playing || !GetPlayerArrayOfTeam(TEAM_MILITIA).len()) && Time()<deadline) wait 0.1
        entity player=GetPlayerArrayOfTeam(TEAM_MILITIA)[0]
        while((!IsAlive(player) || FDRL_Run(player)==null) && Time()<deadline) wait 0.1
        GetGlobalNetEnt("FD_activeHarvester").SetInvulnerable()
        entity old=player.GetPetTitan()
        if(IsValid(old)) old.Destroy()
        vector spawn=GetEntArrayByClass_Expensive("info_spawnpoint_titan")[0].GetOrigin()
        entity npc=CreateAutoTitanForPlayer_FromTitanLoadout(player,GetBaseTitanByClassNoPersist("ion"),spawn,<0,0,0>)
        DispatchSpawn(npc)
        wait 0.3
        PilotBecomesTitan(player,npc)
        wait 3.0
        while(player.ContextAction_IsActive() || player.GetParent()!=null) WaitFrame()
        player.SetInvulnerable()
        FDHitch_Check(player.IsTitan() && IsAlive(player),"player is a live Titan (the crash needs a Titan attacker)")

        // Real weapons still pass the new Recharging Smoke class check.
        entity weapon=player.GetActiveWeapon()
        FDHitch_Check(IsValid(weapon) && weapon.GetClassName()=="weaponx","Titan weapons have class weaponx, so Recharging Smoke still sees real smoke")

        // The crash: Execution Cover passes a damage helper entity as the smoke's weapon.
        vector ground=OriginToGround(player.GetOrigin()+AnglesToForward(<0,player.EyeAngles().y,0>)*600.0+<0,0,200>)
        FDRL_KillSmoke(ground,player,player,FDRL_DamageContext(player))
        wait 1.0
        FDHitch_Check(IsOriginTouchingSmokescreen(ground+<0,0,80>),"Execution Cover smoke spawns with a Titan attacker and nothing throws")

        // Hex helpers on the server, then a full profile sync through the client.
        string sample=EncodeJSON({ name="Hitch test", values=[1,2,3], text="quote \" and slash /" })
        FDHitch_Check(FDRL_HexDecode(FDRL_HexEncode(sample))==sample,"server hex round-trip")
        table result={ ok=false }
        waitthread FDHitch_Flush(player,result)
        FDHitch_Check(result.ok,"profile sync reaches the client, is saved and acknowledged")

        ServerToClientStringCommand(player,"fd_hitch_test bench")
        float benchDeadline=Time()+60.0
        while(!fdHitchClientDone && Time()<benchDeadline) wait 0.25
        FDHitch_Check(fdHitchClientDone,"client benchmark finished")
        print("[FD-HITCH] PASS SERVER finished")
    }
    catch(ex) { print("[FD-HITCH] FAIL SERVER "+ex) }
    wait 1.0
    ServerCommand("quit")
}
#endif
