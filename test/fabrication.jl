@testset "Fabrication" begin
    f = small_reactor_fixture()
    enr = EnrichmentPlant(duration=0.25, tailings=0.002)
    fab = FabricationPlantUOX(0.5, enr)

    fabricate_fuel!(fab, f.reactor)
    @test nrow(fab.operations_out) == nrow(f.reactor.operations)
    @test fab.operations_out.time == f.reactor.operations.time_in
    @test fab.operations_out.mass == f.reactor.operations.mass

    fabricate_fuel!(fab, f.reactor)
    @test nrow(fab.operations_out) == nrow(f.reactor.operations)
    @test nrow(fab.operations_in) == nrow(f.reactor.operations)

    @test fab.operations_in.time == fab.operations_out.time .- 0.5
    @test fab.operations_in.mass == fab.operations_out.mass
    @test fab.operations_in.material == [fresh_compo(row.batch.fuel) for row in eachrow(fab.operations_out)]

    update_enrichment!(fab)
    @test nrow(enr.product_operations) == nrow(fab.operations_in)
    @test nrow(enr.feed_operations) == nrow(fab.operations_in)
    @test enr.product_operations.time == fab.operations_in.time
    update_enrichment!(fab)
    @test nrow(enr.product_operations) == nrow(fab.operations_in)
    @test nrow(enr.feed_operations) == nrow(fab.operations_in)

    fab2 = FabricationPlantUOX(0.5, EnrichmentPlant())
    fabricate_fuel!(fab2, Fleet([f.reactor]))
    fabricate_fuel!(fab2, Fleet([f.reactor]))
    @test nrow(fab2.operations_out) == nrow(f.reactor.operations)
    @test nrow(fab2.operations_in) == nrow(f.reactor.operations)
end
