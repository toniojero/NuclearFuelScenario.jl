@testset "README Example Scenario" begin
    uox_fuel_1 = Fuel(UOX_FUEL, 15, uox_fresh_compo(0.015))
    uox_fuel_2 = Fuel(UOX_FUEL, 30, uox_fresh_compo(0.030))
    uox_fuel_3 = Fuel(UOX_FUEL, 45, uox_fresh_compo(0.045))

    uox_batch_1 = Batch(uox_fuel_1, 1)
    uox_batch_2 = Batch(uox_fuel_2, 2)
    uox_batch_3 = Batch(uox_fuel_3, 3)

    uox_load_1 = Load(450.0, Dict(uox_batch_1 => 30.0, uox_batch_2 => 30.0, uox_batch_3 => 30.0))
    uox_load_2 = Load(400.0, Dict(uox_batch_3 => 30.0))
    uox_campaign = Campaign([uox_load_1, uox_load_2])
    uox_reactor_type = ReactorType(:R_UOX, 0.32, 0.9, uox_campaign)

    fleet = Fleet([Reactor(y, y + 40, uox_reactor_type) for y in 2025:0.1:2045])

    enrichment = EnrichmentPlant(duration=0.5, tailings=0.0015)
    fabrication = FabricationPlantUOX(0.6, enrichment)
    fabricate_fuel!(fabrication, fleet)
    update_enrichment!(fabrication)

    unat = convert_to_yearly(unat_consumption(enrichment))
    swu = convert_to_yearly(separative_work(enrichment))

    power = DataFrame()
    power[!, :time] = 2023:0.1:2084
    power[!, :electric_power] = [electric_power(fleet, t) for t in power.time]

    @test enrichment isa EnrichmentPlant
    @test fabrication isa FabricationPlantUOX
    @test fleet isa Fleet
    @test names(unat) == ["time", "Unat"]
    @test names(swu) == ["time", "swu"]
    @test names(power) == ["time", "electric_power"]
    @test nrow(unat) == 61
    @test nrow(swu) == 61
    @test nrow(power) == 611
    @test all(unat.Unat .>= 0)
    @test all(swu.swu .>= 0)
    @test maximum(power.electric_power) > 0
end
