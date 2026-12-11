using MinimalPerfectHash
using Test
using Random


@testset "MinimalPerfectHash.jl" begin

    @testset "EmptyConstructor" begin
        chd = MinimalPerfectHash.CHD()
        @test typeof(chd) == MinimalPerfectHash.CHD{Any, Any}
        @test length(chd) == 0
        for (_, _) in chd
            @test false
        end
        chd = MinimalPerfectHash.CHD( () )
        @test typeof(chd) == MinimalPerfectHash.CHD{Any, Any}
        @test length(chd) == 0
        for (_, _) in chd
            @test false
        end

    end

    let
        chd = MinimalPerfectHash.CHD(1=>"Bye")
        @test typeof(chd) == MinimalPerfectHash.CHD{Int, String}
        chd = MinimalPerfectHash.CHD("Hello" => "World")
        @test typeof(chd) == MinimalPerfectHash.CHD{String, String}
        MinimalPerfectHash.CHD{UInt, Int}(0x1 => 2)
        MinimalPerfectHash.CHD(UInt8(1) => 2, UInt16(2) => 3, UInt(3) => 10)
        chd2 = copy(chd)
        @test chd2 !== chd
        @test chd2 == chd
        @test chd2 isa MinimalPerfectHash.CHD{String, String}
        @test chd2.keys !== chd.keys
        @test chd2["Hello"] == "World"
    end

    @testset "Exceptions" begin
        @test_throws ArgumentError MinimalPerfectHash.CHD(1=>2, 1=>3)
        @test_throws ArgumentError MinimalPerfectHash.CHD([1,2,3])
        @test_throws ArgumentError MinimalPerfectHash.CHD(1=>2; gamma=0.5)
        # keyword arguments are forwarded by the single-pair constructor
        @test_throws ArgumentError MinimalPerfectHash.CHD{Int, Int}(1=>2; gamma=0.5)
    end

    @testset "Lookup" begin
        chd = MinimalPerfectHash.CHD("a"=>1, "b"=>2, "c"=>3)
        # missing key
        err = try chd["zz"]; catch e; e; end
        @test err isa KeyError
        @test err.key == "zz"
        @test get(chd, "zz", :default) == :default
        @test getkey(chd, "zz", :default) == :default
        @test !haskey(chd, "zz")
        # key of a type other than the key type
        @test_throws KeyError chd[1]
        @test get(chd, 1, :default) == :default
        @test getkey(chd, 1, :default) == :default
        @test !haskey(chd, 1)
        @test !(1 in keys(chd))
        sub = SubString("xb", 2, 2)
        @test chd[sub] == 2
        @test get(chd, sub, 0) == 2
        @test getkey(chd, sub, nothing) === "b"
        @test haskey(chd, sub)
        @test sub in keys(chd)
        # keys are compared with isequal, as in Dict
        chdf = MinimalPerfectHash.CHD(1.0=>1, NaN=>2, 0.0=>3)
        @test chdf[NaN] == 2
        @test haskey(chdf, NaN)
        @test chdf[1] == 1
        @test !haskey(chdf, -0.0)
        @test_throws KeyError chdf[-0.0]
    end

    for K in [Int, UInt8, UInt64, Float64]
        for V in [Int, Float64]
            for n in [0, 1, 2, 3, 4, 5, 8, 9, 27, 32, 33, 64, 65, 1024, 1025, 65536, 65537]
                ks = collect(Set(Random.rand(K, n)))
                vs = rand(V, length(ks))
                chd = MinimalPerfectHash.CHD((k, v) for (k, v) in zip(ks, vs))
                chd = MinimalPerfectHash.CHD{K, V}((k, v) for (k, v) in zip(ks, vs))

                @test all(haskey(chd, k) for k in ks)
                @test all((k => v) in chd for (k, v) in zip(ks, vs))
                @test all(chd[k] == v for (k, v) in zip(ks, vs))
                @test length(chd) == length(ks)
                @test all(get(chd, k, nothing) == v for (k, v) in zip(ks, vs))
                @test all(getkey(chd, k, nothing) == k for k in ks)
                @test all(k in keys(chd) for k in ks)
                if n == 0
                    @test isempty(chd)
                else
                    @test sum(1 for (_, _) in chd) == length(ks)
                end
            end
        end
    end

    let K=Int, V=Int, n=(1<<3)
        ks = sort(unique(Random.rand(K, n)))
        vs = rand(V, length(ks))
        chd = MinimalPerfectHash.CHD((k, v) for (k, v) in zip(ks, vs))
        chd = MinimalPerfectHash.CHD{K, V}((k, v) for (k, v) in zip(ks, vs))

        @test all(haskey(chd, k) for k in ks)
        @test all((k => v) in chd for (k, v) in zip(ks, vs))
        @test all(chd[k] == v for (k, v) in zip(ks, vs))
        @test length(chd) == length(ks)
        @test all(get(chd, k, nothing) == v for (k, v) in zip(ks, vs))
        @test all(getkey(chd, k, nothing) == k for k in ks)
        @test all(k in keys(chd) for k in ks)
        if n == 0
            @test isempty(chd)
        else
            @test sum(1 for (_, _) in chd) == length(ks)
        end
    end

end
