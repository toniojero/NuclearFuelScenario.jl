abstract type DepletionModel end

"""
    DummyDepletionModel

Depletion model that ignores burnup and returns `DUMMY_COMPO` for spent and
cooled fuel compositions.
"""
struct DummyDepletionModel <: DepletionModel end

"""
    DUMMY_DEPLETION_MODEL

Shared `DummyDepletionModel` instance used as the default depletion model for
`Fuel`.
"""
const DUMMY_DEPLETION_MODEL = DummyDepletionModel()

"""
    DUMMY_COMPO

Dummy composition returned by `DUMMY_DEPLETION_MODEL` for spent and cooled
fuel.
"""
const DUMMY_COMPO = dummy_compo()

spent_compo(::DummyDepletionModel, fresh::Compo, burnup::Number) = DUMMY_COMPO
cooled_compo(::DummyDepletionModel, fresh::Compo, burnup::Number, cooling_time::Number) = DUMMY_COMPO
