"""
    FabricationPlantUOX(duration::Float64, enrichment_plant::EnrichmentPlant)

UOX fabrication plant. Reactor loading operations become fabrication outputs;
fresh fuel requirements are scheduled `duration` years earlier as fabrication
inputs and enrichment product requirements.
"""
struct FabricationPlantUOX <: FabricationPlant
    duration::Float64 # fabrication duration in years
    enrichment_plant::EnrichmentPlant
    operations_out::DataFrame
    operations_in::DataFrame
end

function FabricationPlantUOX(duration::Float64, enrichment_plant::EnrichmentPlant)
    return FabricationPlantUOX(duration, enrichment_plant,
        DataFrame(:time => Float64[], :batch => Batch[], :mass => Float64[]),
        DataFrame(:time => Float64[], :material => Compo[], :mass => Float64[]),
    )
end

function _update_fab_output_table!(p::FabricationPlantUOX, r::Reactor)
    for row in eachrow(r.operations)
        push!(p.operations_out, (row[:time_in], row[:batch], row[:mass]))
    end
end

function _update_fab_input_table!(p::FabricationPlantUOX)
    empty!(p.operations_in)
    for row in eachrow(p.operations_out)
        push!(p.operations_in, (row[:time] - p.duration, fresh_compo(row[:batch].fuel), row[:mass]))
    end
end

function _update_enrichment_product!(p::FabricationPlantUOX)
    empty!(p.enrichment_plant.product_operations)
    for r in eachrow(p.operations_in)
        push!(p.enrichment_plant.product_operations, r)
    end
end

function _update_enrichment!(p::FabricationPlantUOX)
    _update_enrichment_product!(p)
    _update_enrichment_feed_and_tailings!(p.enrichment_plant)
end

"""
    update_enrichment!(p::FabricationPlantUOX)

Copy fabrication input requirements into the linked enrichment plant and update
its feed and tailings operations. Existing enrichment product operations are
rebuilt from the current fabrication inputs.
"""
update_enrichment!(p::FabricationPlantUOX) = _update_enrichment!(p)

"""
    fabricate_fuel!(p::FabricationPlantUOX, r::Reactor)
    fabricate_fuel!(p::FabricationPlant, f::Fleet)

Populate fabrication output operations from a reactor or fleet. For a fleet,
the same reactor-level update is applied to each reactor.
"""
function fabricate_fuel!(p::FabricationPlantUOX, r::Reactor)
    empty!(p.operations_out)
    _update_fab_output_table!(p, r)
    _update_fab_input_table!(p)
end

function fabricate_fuel!(p::FabricationPlant, f::Fleet)
    empty!(p.operations_out)
    for r in f.reactors
        _update_fab_output_table!(p, r)
    end
    _update_fab_input_table!(p)
end
