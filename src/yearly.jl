using DataFrames

"""
    convert_to_yearly(df::DataFrame)

Convert dated operations to yearly totals by flooring each `time` value to its
calendar year and summing every non-time column.
"""
function convert_to_yearly(df::DataFrame)
    "time" in names(df) || throw(ArgumentError("DataFrame must have a time column"))
    isempty(df) && return df
    df2 = DataFrame()
    df2[!,:time] = floor(Int64, minimum(df[!,:time])):ceil(Int64, maximum(df[!,:time]))
    for (n, c) in pairs(eachcol(df)) 
        if n!= :time
            df2[!,n] = [sum(df[floor.(df[!,:time]) .== y, n]) for y in df2[!,:time]]
        end
    end
    return df2
end
