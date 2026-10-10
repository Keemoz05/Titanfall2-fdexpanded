void function FDRL_TestPilotRodeoUI()
{
    FDRL_AddMenus()
    foreach ( init in file.inits ) init()
    table payload = { action = "reward", wave = 0, total = 5, type = "ion", cash = 100,
        offers = [ "battery_raider", "shield_gate", "cash" ], claimed = false, mustChoose = true,
        counts = { Defense = 0, Mobility = 0, Firepower = 0, Core = 0 },
        ranks = { reload = 0, dash = 0, health = 0, shield = 0, ability = 0, dash_recharge = 0 },
        pilotRanks = { reload = 0, tactical = 0 }, sale = "battery_raider", saleBought = false,
        canReroll = true, titanless = true, curse = "", activeCurse = "", canCurse = false,
        upgradePrice = 1, augmentPrice = 1, canBuy = true }
    FDRL_UIState( EncodeJSON( payload ) )
    var reward = GetMenu( "FDRLRewardMenu" )
    if ( Hud_GetChild( reward, "CardTitle0" ).text != "Battery Raider" || Hud_GetChild( reward, "CardCategory0" ).text != "PILOT" ) throw "Pilot card text/category missing"
    file.clicks[Hud_GetChild( reward, "Select0" )]( null )
    if ( file.command != "cmd fd_rl choose 0 0 ion" ) throw "Pilot card click routing failed"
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
