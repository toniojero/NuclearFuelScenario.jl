using Test
using DataFrames
using NuclearFuelScenario

const NFS = NuclearFuelScenario

include("helpers.jl")

@testset verbose=true "NuclearFuelScenario" begin
    include("composition.jl")
    include("fuel_loads.jl")
    include("reactor.jl")
    include("fleet.jl")
    include("stock.jl")
    include("enrichment.jl")
    include("fabrication.jl")
    include("yearly.jl")
    include("readme_example.jl")
end
