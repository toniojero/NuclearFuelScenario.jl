@testset "Enrichment" begin
    plant = EnrichmentPlant(duration=0.25, tailings=0.002)
    product = Compo(Dict(:U235 => 0.045, :U238 => 0.955))
    push!(plant.product_operations, (2030.0, product, 10.0))
    NFS._update_enrichment_feed_and_tailings!(plant)

    feed_ratio = (0.045 - 0.002) / (NFS.UNAT_ENRICHMENT - 0.002)
    tailings_ratio = feed_ratio - 1.0
    @test plant.feed_operations.time == [2029.75]
    @test plant.feed_operations.material[1] == natural_uranium_compo()
    @test plant.feed_operations.mass[1] ≈ 10.0 * feed_ratio
    @test plant.depleted_operations.time == [2030.0]
    @test plant.depleted_operations.material[1] === plant.udep
    @test plant.depleted_operations.mass[1] ≈ 10.0 * tailings_ratio

    swu = separative_work(plant)
    unat = NFS.unat_consumption(plant)
    @test names(swu) == ["time", "swu"]
    @test names(unat) == ["time", "Unat"]
    @test swu.time == [2030.0]
    @test unat.time == [2029.75]
    @test swu.swu[1] ≈ 10.0 * NFS.sw_function(0.045, NFS.UNAT_ENRICHMENT, 0.002)
    @test unat.Unat[1] ≈ 10.0 * feed_ratio
end
