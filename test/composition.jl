@testset "Composition" begin
    compo = Compo(Dict(:U235 => 0.04, :U238 => 0.90))

    @test compo[:U235] == 0.04
    @test compo[:missing] == 0.0
    @test compo[:other] ≈ 0.06
    @test sum(last.(collect(compo))) ≈ 1.0
    @test length(compo) == 3
    @test Set(first.(collect(compo))) == Set([:U235, :U238, :other])
    @test NFS.enrichment(compo) == compo[:U235]

    source = Dict(:U235 => 0.04, :U238 => 0.90)
    copied = Compo(source)
    source[:Pu] = 0.01
    @test copied[:Pu] == 0.0
    @test_throws MethodError copied[:Pu] = 0.01

    @test_throws ArgumentError Compo(Dict(:U235 => 0.8, :U238 => 0.3))
    @test_throws ArgumentError Compo(Dict(:U235 => -0.1, :U238 => 0.9))

    @test natural_uranium_compo()[:U235] ≈ NFS.UNAT_ENRICHMENT
    @test uox_fresh_compo(0.045)[:U235] ≈ 0.045
end
