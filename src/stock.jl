"""
    Stock()
    Stock(compo::Compo, time::Float64, mass::Float64)

Material stock ledger. Stock entries are recorded as operations; no aging or
decay is applied.
"""
struct Stock
    operations::DataFrame
end

function Stock()
    return Stock(DataFrame(:count => Int64[], :time => Float64[], :compo => Compo[], :mass => Float64[], :type => Symbol[]))
end

function add_to_stock!(s::Stock, compo::Compo, mass::Float64, time::Float64)
    isempty(s.operations) ? c = 1 : c = s.operations[end, :count] + 1
    push!(s.operations, (c, time, compo, mass, :input))
end

function Stock(compo::Compo, time::Float64, mass::Float64)
    s = Stock()
    add_to_stock!(s, compo, mass, time)
    return s
end
