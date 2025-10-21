# JuliaEDA/test/runtests.jl

using Test
# To be able to use the module, I need to add the src directory to the LOAD_PATH
push!(LOAD_PATH, "../src")
using JuliaEDA

@testset "JuliaEDA.jl" begin
    @testset "Expression Creation" begin
        a = exprvar("a")
        b = exprvar("b", 1)
        @test a isa JuliaEDA.Literal
        @test b isa JuliaEDA.Literal
        @test exprvar("a") === a # Test caching
    end

    @testset "Operators" begin
        a = exprvar("a")
        b = exprvar("b")

        # NOT
        not_a = ~a
        @test not_a isa JuliaEDA.Operator
        @test not_a.ex.kind == JuliaEDA.boolexpr.BX_OP_NOT

        # OR
        or_ab = a | b
        @test or_ab isa JuliaEDA.Operator
        @test or_ab.ex.kind == JuliaEDA.boolexpr.BX_OP_OR

        # AND
        and_ab = a & b
        @test and_ab isa JuliaEDA.Operator
        @test and_ab.ex.kind == JuliaEDA.boolexpr.BX_OP_AND

        # XOR
        xor_ab = a ^ b
        @test xor_ab isa JuliaEDA.Operator
        @test xor_ab.ex.kind == JuliaEDA.boolexpr.BX_OP_XOR

        # Implies
        implies_ab = a >> b
        @test implies_ab isa JuliaEDA.Operator
        @test implies_ab.ex.kind == JuliaEDA.boolexpr.BX_OP_IMPL
    end

    @testset "High-level Functions" begin
        a = exprvar("a")
        b = exprvar("b")
        c = exprvar("c")

        # Or
        or_abc = Or(a, b, c)
        @test or_abc isa JuliaEDA.Operator
        @test or_abc.ex.kind == JuliaEDA.boolexpr.BX_OP_OR
        @test length(or_abc.ex.data.xs) == 3

        # And
        and_abc = And(a, b, c)
        @test and_abc isa JuliaEDA.Operator
        @test and_abc.ex.kind == JuliaEDA.boolexpr.BX_OP_AND
        @test length(and_abc.ex.data.xs) == 3
    end

    @testset "Analysis Functions" begin
        a = exprvar("a")
        b = exprvar("b")
        c = exprvar("c")

        f = (a & b) | ~c

        # Support
        support = JuliaEDA.boolexpr.BX_Support(f.ex)
        @test length(support) == 3

        # Depth
        @test JuliaEDA.boolexpr.BX_Depth(f.ex) == 2

        # Size
        @test JuliaEDA.boolexpr.BX_Size(f.ex) == 5

        # AtomCount
        @test JuliaEDA.boolexpr.BX_AtomCount(f.ex) == 3

        # OpCount
        @test JuliaEDA.boolexpr.BX_OpCount(f.ex) == 2

        # DNF/CNF
        @test JuliaEDA.boolexpr.BX_IsDNF(f.ex) == true
        @test JuliaEDA.boolexpr.BX_IsCNF(f.ex) == false
    end

    @testset "SAT Solver" begin
        a = exprvar("a")
        b = exprvar("b")

        f = a & ~b
        soln = satisfy_one(f)
        @test soln[a] == 1
        @test soln[b] == 0

        g = a & ~a
        @test satisfy_one(g) === nothing
    end

    @testset "CNF Conversion" begin
        a = exprvar("a")
        b = exprvar("b")
        c = exprvar("c")
        d = exprvar("d")

        f = (a & b) | (c & d)
        cnf = JuliaEDA.boolexpr.to_cnf(f.ex)

        @test cnf.kind == JuliaEDA.boolexpr.BX_OP_AND
        @test length(cnf.data.xs) == 4
        # (a | c) & (a | d) & (b | c) & (b | d)
    end

    @testset "Espresso" begin
        a = exprvar("a")
        b = exprvar("b")

        f = (a & ~b) | (~a & b)
        @test espresso_exprs(f) == () # Placeholder test
    end
end
