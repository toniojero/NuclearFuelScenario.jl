"""
    UOX_FUEL

Uranium oxide fuel type label.
"""
const UOX_FUEL = :UOX_FUEL

"""
    Fuel(fueltype::Symbol, burnup::Number, fresh::Compo, model=DUMMY_DEPLETION_MODEL)

Fuel definition with a type label, target burnup in GWd/tHM, fresh
composition, and depletion model.
"""
struct Fuel
    fueltype::Symbol
    burnup::Float64 # target burnup in GWd/tHM (thermal)
    fresh::Compo
    model::DepletionModel
end

Fuel(fueltype::Symbol, burnup::Number, fresh::Compo, model::DepletionModel=DUMMY_DEPLETION_MODEL) =
    Fuel(fueltype, Float64(burnup), fresh, model)

"""
    fresh_compo(f::Fuel)

Return the fresh composition stored on fuel `f`.
"""
fresh_compo(f::Fuel) = f.fresh

"""
    spent_compo(f::Fuel)

Return the spent composition predicted by `f`'s depletion model at its target
burnup.
"""
spent_compo(f::Fuel) = spent_compo(f.model, f.fresh, f.burnup)

"""
    cooled_compo(f::Fuel, cooling_time::Number)

Return the cooled composition predicted by `f`'s depletion model after
`cooling_time`.
"""
cooled_compo(f::Fuel, cooling_time::Number) = cooled_compo(f.model, f.fresh, f.burnup, cooling_time)
