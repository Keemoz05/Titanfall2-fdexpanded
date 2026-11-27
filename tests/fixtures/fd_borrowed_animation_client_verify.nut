global function FDBorrowedAnimationVerify_Init
global function FDBorrowedAnimationVerify_Played

struct { array<string> passed } file

void function FDBorrowedAnimationVerify_Init()
{
    thread FDBorrowedAnimationVerify_Watch()
}

void function FDBorrowedAnimationVerify_Watch()
{
    float deadline = Time() + 60.0
    while ( Time() < deadline && file.passed.len() < 8 ) WaitFrame()
    if ( file.passed.len() != 8 ) throw "Borrowed native animation client verification did not complete"
    print( "[FDANIM-CLIENT] FINISHED" )
}

void function FDBorrowedAnimationVerify_Played( entity player, entity viewModel, string name, string sequence )
{
    thread FDBorrowedAnimationVerify_Advance( player, viewModel, name, sequence )
}

void function FDBorrowedAnimationVerify_Advance( entity player, entity viewModel, string name, string sequence )
{
    bool pilot = sequence == "toss_seq"
    bool shield = sequence == "charge_seq"
    wait shield ? 0.35 : 0.05
    entity carrier = player.GetActiveWeapon()
    if ( !IsValid( carrier ) || carrier.GetWeaponClassName() != name ) throw "Native client animation lost its carrier: " + name
    if ( !IsValid( viewModel ) || !viewModel.Anim_HasSequence( sequence ) || viewModel.GetModelName() != carrier.GetWeaponInfoFileKeyFieldAsset( "viewmodel" ) ) throw "Native client animation lost its model/sequence: " + name
    if ( !pilot && ( !carrier.IsChargeWeapon() || !player.IsInputCommandHeld( IN_ATTACK ) ) ) throw "Native charge controller/input is unavailable: " + name
    float duration = viewModel.GetSequenceDuration( sequence )
    if ( pilot )
    {
        float deadline = Time() + 2.0
        while ( IsValid( carrier ) && carrier.GetWeaponPrimaryClipCount() != 0 && Time() < deadline ) WaitFrame()
        if ( !IsValid( carrier ) || carrier.GetWeaponPrimaryClipCount() != 0 ) throw "Native Pulse Blade toss event did not consume its one round"
        file.passed.append( name )
        printt( "[FDANIM-CLIENT] PASS", name, sequence, "native toss event", "duration=", duration )
        return
    }
    float firstCharge = carrier.GetWeaponChargeFraction()
    if ( shield && !carrier.IsWeaponCharging() ) throw "Native shield charge animation is not activated: " + name
    if ( !shield )
    {
        float deadline=Time()+2.0
        while(IsValid(carrier) && !("fdrlPresentationFired" in carrier.s) && Time()<deadline) WaitFrame()
        if(!IsValid(carrier) || !("fdrlPresentationFired" in carrier.s)) throw "Native predicted attack callback did not fire: "+name
        if(!file.passed.contains(name)) file.passed.append(name)
        printt("[FDANIM-CLIENT] PASS",name,sequence,"predicted native callback and short recovery")
        return
    }
    wait 0.15
    printt( "[FDANIM-CLIENT] controller", name, "first=", firstCharge, "next=", carrier.GetWeaponChargeFraction(), "charging=", carrier.IsWeaponCharging(), "input=", player.IsInputCommandHeld( IN_ATTACK ), "charge_time=", carrier.GetWeaponSettingFloat( eWeaponVar.charge_time ) )
    if ( player.GetActiveWeapon() != carrier ) throw "Native client animation did not keep its carrier: " + name
    if ( shield && ( !carrier.IsWeaponCharging() || carrier.GetWeaponChargeFraction() <= firstCharge ) ) throw "Native shield charge animation did not keep advancing: " + name
    if ( file.passed.contains( name ) ) return
    file.passed.append( name )
    printt( "[FDANIM-CLIENT] PASS", name, sequence, viewModel.GetModelName(), "native controller charge=", carrier.GetWeaponChargeFraction(), "duration=", duration )
}
