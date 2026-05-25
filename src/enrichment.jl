"""
    EnrichmentPlant(; duration=0.5, tailings=0.0015)

Enrichment plant with process duration in years and tails assay `tailings`.
Product operations are converted into natural uranium feed, depleted uranium,
and separative work requirements.
"""
struct EnrichmentPlant
    duration::Float64 # enrichment duration in years
    tailings::Float64 # tails assay as a fraction
    udep::Compo
    feed_operations::DataFrame
    depleted_operations::DataFrame
    product_operations::DataFrame
end

function EnrichmentPlant(;duration::Float64=0.5, tailings::Float64=0.0015)
    return EnrichmentPlant(duration, tailings, Compo(Dict(:U235 => tailings, :U238 => 1. - tailings)),
        DataFrame(),
        DataFrame(),
        DataFrame(:time => Float64[], :material => Compo[], :mass => Float64[]),
    )
end

# return feed flow (Unat) as a ratio of the product flow (enriched U)
_feed_flow_ratio(product_enrichment::Float64, feed_enrichment::Float64, tailings_enrichment::Float64) = (product_enrichment - tailings_enrichment) / (feed_enrichment - tailings_enrichment)

# return the tailings flow (Udep) as a ratio of the product flow (enriched U)
_tailings_flow_ratio(product_enrichment::Float64, feed_enrichment::Float64, tailings_enrichment::Float64) = _feed_flow_ratio(product_enrichment, feed_enrichment, tailings_enrichment) - 1.


"""
    _update_enrichment_feed_and_tailings!(p::EnrichmentPlant)
Update the enrichment feed and tailings table. Product operations must already be updated.
"""
function _update_enrichment_feed_and_tailings!(p::EnrichmentPlant)
    p.feed_operations[!,:time] = p.product_operations[!,:time] .- p.duration 
    p.feed_operations[!,:material] = [natural_uranium_compo() for i in 1:nrow(p.product_operations)]
    p.feed_operations[!,:mass] = p.product_operations[!,:mass] .* _feed_flow_ratio.(enrichment.(p.product_operations[!,:material]), UNAT_ENRICHMENT, p.tailings)

    p.depleted_operations[!,:time] = p.product_operations[!,:time]
    p.depleted_operations[!,:material] = [p.udep for i in 1:nrow(p.product_operations)]
    p.depleted_operations[!,:mass] = p.product_operations[!,:mass] .* _tailings_flow_ratio.(enrichment.(p.product_operations[!,:material]), UNAT_ENRICHMENT, p.tailings)
end

# x is the enrichment
value_function(x::Float64) = (2*x - 1.) * log(x / (1. - x))

sw_function(p::Float64, f::Float64, t::Float64) = (value_function(p) + value_function(t) * _tailings_flow_ratio(p, f, t) - value_function(f) * _feed_flow_ratio(p, f, t)) * 1000. # multiply by 1000 for ton -> kg conversion

"""
    separative_work(e::EnrichmentPlant)

Return a DataFrame with columns `time` and `swu`, calculated from enrichment
product operations.
"""
function separative_work(e::EnrichmentPlant)
    df = DataFrame(:time => Float64[], :swu => Float64[])
    for r in eachrow(e.product_operations)
        push!(df, (r[:time], r[:mass] * sw_function(enrichment(r[:material]), UNAT_ENRICHMENT, e.tailings)))
    end
    return df
end

"""
    unat_consumption(e::EnrichmentPlant)

Return a DataFrame with columns `time` and `Unat` for natural uranium feed
mass in tHM.
"""
function unat_consumption(e::EnrichmentPlant)
    df = DataFrame(:time => Float64[], :Unat => Float64[])
    for r in eachrow(e.feed_operations)
        push!(df, (r[:time], r[:mass]))
    end
    return df
end
