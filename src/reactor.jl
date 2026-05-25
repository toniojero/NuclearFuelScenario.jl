using DataFrames

"""
    Reactor(su::Number, sd::Number, type::ReactorType)

Reactor instance operating from startup year `su` to shutdown year `sd`.
Construction expands `type.campaign` into the reactor `operations` table.
"""
struct Reactor
    su::Float64 # startup date
    sd::Float64 # shutdown date
    type::ReactorType
    operations::DataFrame
end

function Reactor(su::Float64, sd::Float64, type::ReactorType)
    0 <= su < sd || throw(ArgumentError("reactor startup must be nonnegative and before shutdown"))
    return Reactor(su, sd, type, _make_table_operations(su, sd, type))
end

Reactor(su::Number, sd::Number, type::ReactorType) = Reactor(Float64(su), Float64(sd), type)

"""
    _make_table_operations(su::Float64, sd::Float64, type::ReactorType)
Create a table of operations for a reactor of type `type` with startup date `su` and shutdown date `sd`.
"""
function _make_table_operations(su, sd, type)
    df = DataFrame(count = Int64[], time_in = Float64[], batch = Batch[], mass = Float64[], first_cycle_duration = Float64[])

    local i = 1
    local t = su
    local islast = false
    
    # generate table of loaded batches
    while !islast
        load = type.campaign[i]
        fcd = duration_years(load) / type.cf
        for (b,m) in load.batches
            push!(df, (i, t, b, m, fcd))
        end
        i += 1
        t = t + fcd
        if t > sd && !islast
            islast = true
        end
    end

    # time_out: cycle duration is the duration of the first cycle of the last load at any time
    df[!,:time_out] = Vector{Float64}(undef, nrow(df))
    for row in eachrow(df)
        c = row[:count]
        _outmask = (df[!,:count] .== c + row[:batch].ncycles)
        any(_outmask) ? row[:time_out] = df[_outmask,:time_in][1] : row[:time_out] = sd
    end

    return df
end

"""
    current_core(r::Reactor, t::Number)

Return the batches in the core of reactor `r` at time `t`.
"""
function current_core(r::Reactor, t::Number)
    df = r.operations
    return df[df[!,:time_in] .<= t .&& df[!,:time_out] .>= t,:]
end

"""
    effective_thermal_power(r::Reactor, t::Number)
Return effective thermal power of reactor `r` at time `t`, in GWth (capacity factor taken into account).
"""
function effective_thermal_power(r::Reactor, t::Number)
    ops = r.operations
    time_in = ops[!, :time_in]
    time_out = ops[!, :time_out]
    batches = ops[!, :batch]
    masses = ops[!, :mass]
    first_cycle_durations = ops[!, :first_cycle_duration]

    local energy_per_day = zero(Float64)
    local duration = zero(Float64)
    for i in eachindex(time_in)
        if time_in[i] <= t <= time_out[i]
            batch = batches[i]
            energy_per_day += batch.fuel.burnup / batch.ncycles * masses[i]
            duration = year_to_days(first_cycle_durations[i]) # last matching batch sets the cycle duration
        end
    end

    return iszero(duration) ? zero(Float64) : energy_per_day / duration
end

"""
    thermal_power(r::Reactor, t::Number)

Return thermal power of reactor `r` at time `t`, in GWth (capacity factor not taken into account).
"""
thermal_power(r::Reactor, t::Number) = effective_thermal_power(r, t) / capa_factor(r.type)

"""
    electric_power(r::Reactor, t::Number)

Return electric power of reactor `r` at time `t`, in GWe.
"""
function electric_power(r::Reactor, t::Number)
    return thermal_power(r,t) * thermal_yield(r.type) 
end
