# JuliaEDA/src/picosat.jl

module PicoSAT

const libpicosat = joinpath(@__DIR__, "libpicosat.so")

function picosat_init()
    ccall((:picosat_init, libpicosat), Ptr{Cvoid}, ())
end

function picosat_reset(picosat)
    ccall((:picosat_reset, libpicosat), Cvoid, (Ptr{Cvoid},), picosat)
end

function picosat_add(picosat, lit)
    ccall((:picosat_add, libpicosat), Cint, (Ptr{Cvoid}, Cint), picosat, lit)
end

function picosat_assume(picosat, lit)
    ccall((:picosat_assume, libpicosat), Cvoid, (Ptr{Cvoid}, Cint), picosat, lit)
end

function picosat_sat(picosat, decision_limit)
    ccall((:picosat_sat, libpicosat), Cint, (Ptr{Cvoid}, Cint), picosat, decision_limit)
end

function picosat_variables(picosat)
    ccall((:picosat_variables, libpicosat), Cint, (Ptr{Cvoid},), picosat)
end

function picosat_deref(picosat, lit)
    ccall((:picosat_deref, libpicosat), Cint, (Ptr{Cvoid}, Cint), picosat, lit)
end

end # module
