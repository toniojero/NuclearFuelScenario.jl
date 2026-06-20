using DataFrames

"""
    discharged_fuel(r::Reactor)

Return a DataFrame with columns `(time, mass)` listing each spent fuel
discharge event for reactor `r`. `time` is the discharge year (Float64) and
`mass` is the discharged mass in tHM.
"""
function discharged_fuel(r::Reactor)
    ops = r.operations
    return DataFrame(time = ops[!, :time_out], mass = ops[!, :mass])
end

"""
    discharged_fuel(f::Fleet)

Return a DataFrame with columns `(time, mass)` aggregating all spent fuel
discharge events across every reactor in fleet `f`.
"""
function discharged_fuel(f::Fleet)
    isempty(f.reactors) && return DataFrame(time = Float64[], mass = Float64[])
    return vcat([discharged_fuel(r) for r in f.reactors]...)
end

"""
    spent_fuel_storage(r_or_f; cooling_time=5.0)
    spent_fuel_storage(r_or_f; cooling_time=5.0, volume_per_thm=nothing)

Return a yearly DataFrame with columns:

- `time`         : calendar year
- `discharged`   : tHM discharged that year
- `in_wet_pool`  : tHM currently in the wet cooling pool (< `cooling_time` years old)
- `in_dry_storage` : cumulative tHM that has completed cooling and moved to dry storage
- `total_inventory` : total tHM managed (wet pool + dry storage)

If `volume_per_thm` is provided (m³/tHM), additional columns are added:
- `wet_pool_volume_m3`
- `dry_storage_volume_m3`
- `total_volume_m3`

Typical values for `volume_per_thm`: ~3–5 m³/tHM for wet pool, ~2–4 m³/tHM
for dry cask storage.
"""
function spent_fuel_storage(r_or_f; cooling_time::Float64=5.0, volume_per_thm=nothing)
    df_raw = discharged_fuel(r_or_f)
    isempty(df_raw) && return DataFrame(
        time=Int[], discharged=Float64[], in_wet_pool=Float64[],
        in_dry_storage=Float64[], total_inventory=Float64[]
    )

    t_min = floor(Int, minimum(df_raw[!, :time]))
    t_max = ceil(Int, maximum(df_raw[!, :time]))
    years = t_min:t_max

    discharged_yearly = [
        sum(df_raw[floor.(df_raw[!, :time]) .== y, :mass]; init=0.0)
        for y in years
    ]

    in_wet_pool = Float64[]
    in_dry_storage = Float64[]

    for y in years
        # fuel in wet pool: discharged within the last cooling_time years
        wet = sum(
            df_raw[
                floor.(df_raw[!, :time]) .> (y - cooling_time) .&&
                floor.(df_raw[!, :time]) .<= y,
                :mass
            ]; init=0.0
        )
        # fuel in dry storage: discharged more than cooling_time years ago
        dry = sum(
            df_raw[floor.(df_raw[!, :time]) .<= (y - cooling_time), :mass];
            init=0.0
        )
        push!(in_wet_pool, wet)
        push!(in_dry_storage, dry)
    end

    result = DataFrame(
        time            = collect(years),
        discharged      = discharged_yearly,
        in_wet_pool     = in_wet_pool,
        in_dry_storage  = in_dry_storage,
        total_inventory = in_wet_pool .+ in_dry_storage,
    )

    if !isnothing(volume_per_thm)
        result[!, :wet_pool_volume_m3]   = result[!, :in_wet_pool]     .* volume_per_thm
        result[!, :dry_storage_volume_m3] = result[!, :in_dry_storage]  .* volume_per_thm
        result[!, :total_volume_m3]       = result[!, :total_inventory] .* volume_per_thm
    end

    return result
end
