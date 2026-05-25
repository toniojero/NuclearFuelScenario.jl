"""
    Fleet(reactors::Vector{Reactor})

Collection of reactors evaluated together for fleet-level power and fuel-cycle
flows.
"""
struct Fleet
    reactors::Vector{Reactor}
end

"""
    thermal_power(f::Fleet, t::Number)

Return the total thermal power of all reactors in fleet `f` at time `t`, in
GWth.
"""
function thermal_power(f::Fleet, t::Number)
    isempty(f.reactors) && return 0.
    return sum(thermal_power(r, t) for r in f.reactors)
end

"""
    electric_power(f::Fleet, t::Number)

Return the total electric power of all reactors in fleet `f` at time `t`, in
GWe.
"""
function electric_power(f::Fleet, t::Number)
    isempty(f.reactors) && return 0.
    return sum(electric_power(r, t) for r in f.reactors)
end
