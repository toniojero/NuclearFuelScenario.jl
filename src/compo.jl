import Base: size, length, get, getindex, iterate


"""
    Compo(d::Dict{Symbol,<:Number})

Material composition keyed by nuclide or material symbol.

The explicit entries in `d` must be non-negative and sum to at most one. The
constructor stores an immutable normalized copy and adds or updates `:other` so
the total composition sums to one.
"""
struct Compo <: AbstractDict{Symbol,Float64}
    d::Tuple{Vararg{Pair{Symbol,Float64}}}

    function Compo(d::AbstractDict{Symbol,<:Number})
        return new(renormalize(d))
    end
end

function renormalize(d::AbstractDict{Symbol,<:Number})
    any(Float64(v) < 0.0 for (k, v) in d if k != :other) &&
        throw(ArgumentError("composition entries must be non-negative"))

    sumv = sum(Float64(v) for (k, v) in d if k != :other)
    sumv <= 1.0 || throw(ArgumentError("composition sum must be <= 1.0"))

    pairs = Pair{Symbol,Float64}[k => Float64(v) for (k, v) in d if k != :other]
    push!(pairs, :other => 1.0 - sumv)
    return Tuple(pairs)
end

# iteration interface
size(c::Compo) = size(c.d)
length(c::Compo) = length(c.d)
function getindex(c::Compo, nuclide::Symbol)
    for (k, v) in c.d
        k === nuclide && return v
    end
    return 0.0
end
function get(c::Compo, nuclide::Symbol, default)
    for (k, v) in c.d
        k === nuclide && return v
    end
    return default
end
iterate(c::Compo) = iterate(c.d)
iterate(c::Compo,i) = iterate(c.d,i)

"""
    natural_uranium_compo()

Return a natural uranium composition.
"""
natural_uranium_compo() = Compo(Dict(:U235 => 0.00711, :U238 => 0.99289))

"""
    uox_fresh_compo(enrichment::Number)

Return a fresh UOX composition with the requested U-235 enrichment fraction.
"""
uox_fresh_compo(enrichment::Number) = Compo(Dict(:U235 => Float64(enrichment), :U238 => 1.0 - Float64(enrichment)))

dummy_compo() = Compo(Dict(:dummy => 1.0))

enrichment(c::Compo) = getindex(c, :U235)
