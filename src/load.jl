"""
    Load(duration::Number, batches::Dict{Batch,Float64})

Reactor loading step with an effective full-power duration in days and a mass
in tHM for each loaded `Batch`.
"""
struct Load
    duration::Float64 # cycle duration in EFPD (equivalent full power days)
    batches::Dict{Batch,Float64} # batches loaded simultaneously, each with their mass
end

duration_years(l::Load) = l.duration / 365.25
