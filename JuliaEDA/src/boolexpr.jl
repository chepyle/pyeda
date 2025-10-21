# JuliaEDA/src/boolexpr.jl

@enum BX_Kind begin
    BX_ZERO = 0x00
    BX_ONE  = 0x01

    BX_LOGICAL   = 0x02
    BX_ILLOGICAL = 0x03

    BX_COMP = 0x04
    BX_VAR  = 0x05

    BX_OP_OR  = 0x08
    BX_OP_AND = 0x09
    BX_OP_XOR = 0x0A
    BX_OP_EQ  = 0x0B

    BX_OP_NOT  = 0x0C
    BX_OP_IMPL = 0x0D
    BX_OP_ITE  = 0x0E
end

const BX_Flags = UInt8

const BX_SIMPLE = 0x01
const BX_NNF    = 0x02

# Forward declaration
mutable struct BoolExpr
end

# data union for BoolExpr
abstract type BoolExprData end

struct BoolExprConstData <: BoolExprData
    pcval::UInt32
end

struct BoolExprLitData <: BoolExprData
    uniqid::Int
end

struct BoolExprOpData <: BoolExprData
    xs::Vector{BoolExpr}
end

mutable struct BoolExpr
    kind::BX_Kind
    flags::BX_Flags
    data::Union{BoolExprConstData, BoolExprLitData, BoolExprOpData}

    BoolExpr(kind, flags, data) = new(kind, flags, data)
end

# --- Functions ---

# Global constants
const BX_Zero = BoolExpr(BX_ZERO, BX_NNF | BX_SIMPLE, BoolExprConstData(1))
const BX_One  = BoolExpr(BX_ONE,  BX_NNF | BX_SIMPLE, BoolExprConstData(2))
const BX_Logical   = BoolExpr(BX_LOGICAL,   BX_NNF | BX_SIMPLE, BoolExprConstData(3))
const BX_Illogical = BoolExpr(BX_ILLOGICAL, BX_NNF | BX_SIMPLE, BoolExprConstData(0))

const _BX_IDENTITY = Dict{BX_Kind, BoolExpr}(
    BX_OP_OR  => BX_Zero,
    BX_OP_AND => BX_One,
    BX_OP_XOR => BX_Zero,
)

# Global literal cache
const _LITS = Vector{Union{BoolExpr, Nothing}}()

function _uniqid2index(uniqid::Int)
    @assert uniqid != 0
    # 1-based index
    return uniqid < 0 ? -2 * uniqid - 1 : 2 * uniqid
end

function BX_Literal(uniqid::Int)
    global _LITS
    index = _uniqid2index(uniqid)

    # Grow the cache if necessary
    while index > length(_LITS)
        push!(_LITS, nothing)
    end

    lit = _LITS[index]
    if lit === nothing
        kind = uniqid < 0 ? BX_COMP : BX_VAR
        lit = BoolExpr(kind, BX_NNF | BX_SIMPLE, BoolExprLitData(uniqid))
        _LITS[index] = lit
    end

    return lit
end


function BX_Not(x::BoolExpr)
    if x.kind == BX_ZERO
        return BX_One
    elseif x.kind == BX_ONE
        return BX_Zero
    elseif x.kind == BX_LOGICAL
        return BX_Logical
    elseif x.kind == BX_ILLOGICAL
        return BX_Illogical
    elseif x.kind == BX_COMP || x.kind == BX_VAR
        # This assumes data is BoolExprLitData
        return BX_Literal(-x.data.uniqid)
    elseif x.kind == BX_OP_NOT
        # This assumes data is BoolExprOpData
        return x.data.xs[1]
    else # is an operator
        return BoolExpr(BX_OP_NOT, 0, BoolExprOpData([x]))
    end
end

function BX_Or(xs::Vector{BoolExpr})
    n = length(xs)
    if n == 0
        return _BX_IDENTITY[BX_OP_OR]
    elseif n == 1
        return xs[1]
    else
        return BoolExpr(BX_OP_OR, 0, BoolExprOpData(xs))
    end
end

function BX_Nor(xs::Vector{BoolExpr})
    return BX_Not(BX_Or(xs))
end

function BX_And(xs::Vector{BoolExpr})
    n = length(xs)
    if n == 0
        return _BX_IDENTITY[BX_OP_AND]
    elseif n == 1
        return xs[1]
    else
        return BoolExpr(BX_OP_AND, 0, BoolExprOpData(xs))
    end
end

function BX_Nand(xs::Vector{BoolExpr})
    return BX_Not(BX_And(xs))
end

function BX_Xor(xs::Vector{BoolExpr})
    n = length(xs)
    if n == 0
        return _BX_IDENTITY[BX_OP_XOR]
    elseif n == 1
        return xs[1]
    else
        return BoolExpr(BX_OP_XOR, 0, BoolExprOpData(xs))
    end
end

function BX_Xnor(xs::Vector{BoolExpr})
    return BX_Not(BX_Xor(xs))
end

function BX_Equal(xs::Vector{BoolExpr})
    n = length(xs)
    if n <= 1
        return BX_One
    else
        return BoolExpr(BX_OP_EQ, 0, BoolExprOpData(xs))
    end
end

function BX_Unequal(xs::Vector{BoolExpr})
    return BX_Not(BX_Equal(xs))
end

function BX_Implies(p::BoolExpr, q::BoolExpr)
    return BoolExpr(BX_OP_IMPL, 0, BoolExprOpData([p, q]))
end

function BX_ITE(s::BoolExpr, d1::BoolExpr, d0::BoolExpr)
    return BoolExpr(BX_OP_ITE, 0, BoolExprOpData([s, d1, d0]))
end

# --- Iterator ---

struct BoolExprDFSIterator
    ex::BoolExpr
end

function Base.iterate(it::BoolExprDFSIterator, stack=nothing)
    if stack === nothing
        stack = [it.ex]
    end

    if isempty(stack)
        return nothing
    end

    ex = pop!(stack)

    if ex.kind >= BX_OP_OR # is an operator
        # This assumes data is BoolExprOpData
        for x in reverse(ex.data.xs) # reverse to maintain pre-order
            push!(stack, x)
        end
    end

    return (ex, stack)
end

# --- Analysis Functions ---

function BX_Support(ex::BoolExpr)
    s = Set{BoolExpr}()
    for node in BoolExprDFSIterator(ex)
        if node.kind == BX_VAR
            push!s, node)
        elseif node.kind == BX_COMP
            # This assumes data is BoolExprLitData
            var = BX_Literal(-node.data.uniqid)
            push!(s, var)
        end
    end
    return s
end

function BX_Depth(ex::BoolExpr)
    if ex.kind < BX_OP_OR # is an atom
        return 0
    end

    max_depth = 0
    # This assumes data is BoolExprOpData
    for x in ex.data.xs
        depth = BX_Depth(x)
        if depth > max_depth
            max_depth = depth
        end
    end

    return max_depth + 1
end

function BX_Size(ex::BoolExpr)
    if ex.kind < BX_OP_OR # is an atom
        return 1
    end

    size = 1
    # This assumes data is BoolExprOpData
    for x in ex.data.xs
        size += BX_Size(x)
    end

    return size
end


function BX_AtomCount(ex::BoolExpr)
    if ex.kind < BX_OP_OR # is an atom
        return 1
    end

    atom_count = 0
    # This assumes data is BoolExprOpData
    for x in ex.data.xs
        atom_count += BX_AtomCount(x)
    end

    return atom_count
end

function BX_OpCount(ex::BoolExpr)
    if ex.kind < BX_OP_OR # is an atom
        return 0
    end

    op_count = 1
    # This assumes data is BoolExprOpData
    for x in ex.data.xs
        op_count += BX_OpCount(x)
    end

    return op_count
end

function _is_clause(ex::BoolExpr)
    if ex.kind < BX_COMP # is a constant
        return false
    end
    if ex.kind < BX_OP_OR # is a literal
        return true
    end

    # This assumes data is BoolExprOpData
    for x in ex.data.xs
        if x.kind >= BX_OP_OR # is an operator
            return false
        end
    end
    return true
end


function BX_IsDNF(ex::BoolExpr)
    if ex.kind == BX_ZERO || ex.kind == BX_COMP || ex.kind == BX_VAR
        return true
    end

    if ex.kind == BX_OP_OR
        # This assumes data is BoolExprOpData
        for x in ex.data.xs
            if !(x.kind == BX_COMP || x.kind == BX_VAR || (x.kind == BX_OP_AND && _is_clause(x)))
                return false
            end
        end
        return true
    end

    if ex.kind == BX_OP_AND
        return _is_clause(ex)
    end

    return false
end

function BX_IsCNF(ex::BoolExpr)
    if ex.kind == BX_ONE || ex.kind == BX_COMP || ex.kind == BX_VAR
        return true
    end

    if ex.kind == BX_OP_OR
        return _is_clause(ex)
    end

    if ex.kind == BX_OP_AND
        # This assumes data is BoolExprOpData
        for x in ex.data.xs
             if !(x.kind == BX_COMP || x.kind == BX_VAR || (x.kind == BX_OP_OR && _is_clause(x)))
                return false
            end
        end
        return true
    end

    return false
end

# --- Transformation Functions ---

function pushdown_not(ex::BoolExpr)
    if ex.kind < BX_OP_OR || (ex.flags & BX_NNF) != 0 # is an atom or already in NNF
        return ex
    end

    if ex.kind == BX_OP_NOT
        inner = ex.data.xs[1]
        if inner.kind == BX_OP_OR
            return BX_And([pushdown_not(BX_Not(x)) for x in inner.data.xs])
        elseif inner.kind == BX_OP_AND
            return BX_Or([pushdown_not(BX_Not(x)) for x in inner.data.xs])
        elseif inner.kind == BX_OP_ITE
            s, d1, d0 = inner.data.xs
            return BX_ITE(s, pushdown_not(BX_Not(d1)), pushdown_not(BX_Not(d0)))
        end
    end

    return BoolExpr(ex.kind, ex.flags, BoolExprOpData([pushdown_not(x) for x in ex.data.xs]))
end

function to_nnf(ex::BoolExpr)
    # This is a simplified implementation of the NNF conversion.
    # A full implementation would be more robust.
    return pushdown_not(ex)
end

function to_cnf(ex::BoolExpr)
    nnf = to_nnf(ex)
    if nnf.kind != BX_OP_OR
        return nnf
    end
    return _distribute(nnf)
end

function _distribute(ex::BoolExpr)
    if ex.kind != BX_OP_OR
        return ex
    end

    # The first term is the base case
    terms = ex.data.xs
    if isempty(terms)
        return BX_And([])
    end

    result_clauses = [[lit] for lit in (terms[1].kind == BX_OP_AND ? terms[1].data.xs : [terms[1]])]

    # Iteratively multiply the clauses
    for i in 2:length(terms)
        next_term_lits = terms[i].kind == BX_OP_AND ? terms[i].data.xs : [terms[i]]
        new_clauses = []
        for clause in result_clauses
            for lit in next_term_lits
                push!(new_clauses, vcat(clause, [lit]))
            end
        end
        result_clauses = new_clauses
    end

    return BX_And([BX_Or(clause) for clause in result_clauses])
end
