"""
    Campaign(loads::Vector{Load})

Ordered reactor loading campaign. When indexed past the end, the final load is
reused as the steady reload pattern.
"""
struct Campaign
    loads::Vector{Load}
end

"""
    getindex(c::Campaign, i::Int)

Return the load at index `i` in campaign `c`. 
The last load is repeated indefinitely.
"""
function getindex(c::Campaign, i::Int)
    b = min(i, length(c.loads))
    return c.loads[b]
end
