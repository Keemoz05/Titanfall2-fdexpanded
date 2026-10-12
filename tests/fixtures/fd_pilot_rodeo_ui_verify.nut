void function FDRL_TestPilotRodeoUI()
{
    FDRL_AddMenus()
    foreach ( init in file.inits ) init()
    table payload = { action = "reward", wave = 0, total = 5, type = "ion", cash = 100,
        offers = [ "battery_raider", "shield_gate", "cash" ], claimed = false, mustChoose = true,
        counts = { Defense = 0, Mobility = 0, Firepower = 0, Core = 0 },
        ranks = { magazine = 0, sprint = 0, ability = 0, meter = 0, pilot = 0 },
        rewardActive = true, opening = 1, revisions = [ 1,1,1 ], cardReroll = [ 1,1,1 ], magazineText = "", sale = "battery_raider", saleBought = false,
        canReroll = true, titanless = true, curse = "", activeCurse = "", canCurse = false,
        upgradePrice = 1, cursePrice = 1, augmentPrice = 1, canBuy = true }
    FDRL_UIState( EncodeJSON( payload ) )
    var reward = GetMenu( "FDRLRewardMenu" )
    if ( Hud_GetChild( reward, "CardTitle0" ).text != "Battery Raider" || Hud_GetChild( reward, "CardCategory0" ).text != "PILOT" ) throw "Pilot card text/category missing"
    file.clicks[Hud_GetChild( reward, "Select0" )]( null )
    if ( file.command != "cmd fd_rl choose 0 0 ion 1 1 battery_raider" ) throw "Pilot card click routing failed"
    payload.claimed = true
    payload.mustChoose = false
    payload.action = "chosen"
    FDRL_UIState( EncodeJSON( payload ) )
    payload.action = "shop"
    FDRL_UIState( EncodeJSON( payload ) )
    var shop = GetMenu( "FDRLShopMenu" )
    file.clicks[Hud_GetChild( shop, "Tab2" )]( null )
    if ( !Hud_GetChild( shop, "Item1" ).enabled || !Hud_GetChild( shop, "Item2" ).enabled ) throw "Titanless pilot buy/reroll disabled"
    payload.saleBought = true
    payload.canReroll = false
    payload.action = "update"
    FDRL_UIState( EncodeJSON( payload ) )
    if ( Hud_GetChild( shop, "Item1" ).enabled || Hud_GetChild( shop, "Item2" ).enabled ) throw "Owned pilot sale/reroll remains enabled"
    print( "[FDRODEO-VERIFY] PASS typed UI stubs: Pilot card without Titan count, click routing, Titanless buy/reroll eligibility" )
}
