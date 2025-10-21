# JuliaEDA/src/espresso.jl

module Espresso

const libespresso = joinpath(@__DIR__, "libespresso.so")
using ..JuliaEDA.boolexpr

# Forward declaration of PLA_t since it's used opaquestly.
# A more complete wrapper would define the struct.
const PLA_t = Ptr{Cvoid}

# Define a placeholder for set_family_t, as it is used opaquestly as well
const set_family_t = Ptr{Cvoid}

function espresso(F::set_family_t, D1::set_family_t, R::set_family_t)
    ccall((:espresso, libespresso), set_family_t, (set_family_t, set_family_t, set_family_t), F, D1, R)
end

# Wrapper for pla_read, which is not in espresso.h but is in the library
# and is needed to create a PLA_t object from a file.
function pla_read(fp::Ptr{Cvoid})
    ccall((:pla_read, libespresso), PLA_t, (Ptr{Cvoid},), fp)
end

# Wrapper for pla_free
function pla_free(PLA::PLA_t)
    ccall((:pla_free, libespresso), Cvoid, (PLA_t,), PLA)
end

# Wrapper for sf_free
function sf_free(sf::set_family_t)
    ccall((:sf_free, libespresso), Cvoid, (set_family_t,), sf)
end

function pla_format(ex::BoolExpr)
    if !BX_IsDNF(ex)
        # For simplicity, we only handle DNF expressions for now
        return ""
    end

    support = sort(collect(BX_Support(ex)), by = x -> x.data.uniqid)
    ninputs = length(support)
    noutputs = 1

    header = ".i $ninputs\n.o $noutputs\n"

    body = ""
    if ex.kind == BX_OP_OR
        for term in ex.data.xs
            row = ""
            for var in support
                if term.kind == BX_OP_AND
                    found = false
                    for lit in term.data.xs
                        if lit.data.uniqid == var.data.uniqid
                            row *= "1"
                            found = true
                            break
                        elseif lit.data.uniqid == -var.data.uniqid
                            row *= "0"
                            found = true
                            break
                        end
                    end
                    if !found
                        row *= "-"
                    end
                else # Literal
                     if term.data.uniqid == var.data.uniqid
                        row *= "1"
                    elseif term.data.uniqid == -var.data.uniqid
                        row *= "0"
                    else
                        row *= "-"
                    end
                end
            end
            body *= row * " 1\n"
        end
    end

    return header * body * ".e\n"
end

end # module
