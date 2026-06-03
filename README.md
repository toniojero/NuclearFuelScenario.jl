# NuclearFuelScenario.jl

NuclearFuelScenario.jl is a small Julia model for building nuclear fuel cycle
scenarios from reactor fleets, fuel batches, enrichment plants, and fabrication
plants.

The package models fuel loading, reactor operation schedules,
fleet-level power, enrichment feed and tails flows, separative work, fabrication
flows, material stocks, and yearly aggregation of dated flow tables.

## Example

The following example builds a fleet of UOX reactors entering service between
2025 and 2045, fabricates their fuel, updates enrichment flows, and aggregates
natural uranium and SWU demand by year.

```julia
using DataFrames
using NuclearFuelScenario

uox_fuel_1 = Fuel(UOX_FUEL, 15, uox_fresh_compo(0.015))
uox_fuel_2 = Fuel(UOX_FUEL, 30, uox_fresh_compo(0.030))
uox_fuel_3 = Fuel(UOX_FUEL, 45, uox_fresh_compo(0.045))

uox_batch_1 = Batch(uox_fuel_1, 1)
uox_batch_2 = Batch(uox_fuel_2, 2)
uox_batch_3 = Batch(uox_fuel_3, 3)

uox_load_1 = Load(
    450.0,
    Dict(uox_batch_1 => 30.0, uox_batch_2 => 30.0, uox_batch_3 => 30.0),
)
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
```

The resulting tables are ordinary `DataFrame`s:

```julia
julia> first(unat, 5)

julia> first(swu, 5)

julia> first(power, 5)
```

## Core Types

- `Compo`: immutable material composition normalized to one.
- `natural_uranium_compo`: helper constructor for natural uranium.
- `uox_fresh_compo`: helper constructor for fresh UOX at a given enrichment.
- `Fuel`: fuel type, target burnup, fresh composition, and depletion model.
- `Batch`: fuel batch and number of irradiation cycles.
- `Load`: one reactor load with a duration and batch masses.
- `Campaign`: sequence of loads, with the final load repeated indefinitely.
- `ReactorType`: reactor efficiency, capacity factor, and campaign.
- `Reactor`: startup/shutdown dates and generated fuel operation table.
- `Fleet`: collection of reactors with aggregate power helpers.
- `EnrichmentPlant`: product, feed, depleted uranium, and SWU flows.
- `FabricationPlantUOX`: UOX fabrication input/output flow tables.
- `Stock`: dated material stock operations.

The current depletion formalism is intentionally a placeholder:
`DummyDepletionModel` leaves fresh fuel composition on the `Fuel` itself and
returns `DUMMY_COMPO` for spent and cooled compositions.

## License

NuclearFuelScenario.jl is available under the MIT License. See [LICENSE](LICENSE)
for details.
