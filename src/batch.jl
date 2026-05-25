"""
    Batch(fuel::Fuel, ncycles::Integer)

Fuel batch irradiated for `ncycles` reactor cycles. The same `Fuel` object
defines the fresh composition, target burnup, and depletion model.
"""
struct Batch
    fuel::Fuel
    ncycles::Int64 # number of cycles
end

_input(b::Batch, nuclide::Symbol) = fresh_compo(b.fuel)[nuclide]
_output(b::Batch, nuclide::Symbol) = spent_compo(b.fuel)[nuclide]
