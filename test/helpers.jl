uox_fuel(burnup, fresh) = Fuel(UOX_FUEL, burnup, fresh)

function small_reactor_fixture()
    fuel15 = uox_fuel(15, Compo(Dict(:U235 => 0.015, :U238 => 0.985)))
    fuel45 = uox_fuel(45, Compo(Dict(:U235 => 0.045, :U238 => 0.955)))
    batch_once = Batch(fuel15, 1)
    batch_three = Batch(fuel45, 3)
    first_load = Load(365.25, Dict(batch_once => 10.0, batch_three => 20.0))
    reload = Load(365.25, Dict(batch_three => 30.0))
    campaign = Campaign([first_load, reload])
    reactor_type = ReactorType(:TEST_LWR, 0.33, 0.90, campaign)
    reactor = Reactor(2020.0, 2023.0, reactor_type)
    return (; fuel15, fuel45, batch_once, batch_three, first_load, reload, campaign, reactor_type, reactor)
end
