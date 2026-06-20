"""
    NuclearFuelScenario

Build simple nuclear fuel-cycle scenarios from reactor fleets, fuel batches,
enrichment plants, and fabrication plants.
"""
module NuclearFuelScenario

export Compo
export natural_uranium_compo, uox_fresh_compo
export UOX_FUEL
export DUMMY_COMPO, DUMMY_DEPLETION_MODEL
export Fuel, Batch, Load, Campaign, ReactorType, Reactor, Fleet
export Stock
export EnrichmentPlant
export FabricationPlantUOX
export fresh_compo, spent_compo, cooled_compo
export current_core, thermal_power, electric_power
export fabricate_fuel!, update_enrichment!
export separative_work
export unat_consumption
export convert_to_yearly
export discharged_fuel, spent_fuel_storage

include("constants.jl")
include("yearly.jl")
include("compo.jl")
include("fuelmodel.jl")
include("fuel.jl")
include("batch.jl")
include("load.jl")
include("campaign.jl")
include("reactortype.jl")
include("reactor.jl")
include("fleet.jl")

include("spent_fuel.jl")
include("stock.jl")
include("enrichment.jl")
include("fabrication.jl")
include("fabrication_uox.jl")

end # module NuclearFuelScenario
