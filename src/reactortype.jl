"""
    ReactorType(name::Symbol, yield::Number, cf::Number, campaign::Campaign)

Reactor design definition with a name, thermal-to-electric efficiency `yield`,
capacity factor `cf`, and loading `campaign`.
"""
struct ReactorType
    name::Symbol
    yield::Float64 # thermal yield 0 ≤ yield ≤ 1
    cf::Float64 # capacity factor 0 ≤ cf ≤ 1
    campaign::Campaign
end

thermal_yield(r::ReactorType) = r.yield
capa_factor(r::ReactorType) = r.cf
