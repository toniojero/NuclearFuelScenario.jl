@testset "Fuel Models And Loads" begin
    f = small_reactor_fixture()

    @test f.fuel15.fueltype == UOX_FUEL
    @test f.fuel15.burnup == 15.0
    @test fresh_compo(f.fuel15)[:U235] ≈ 0.015
    @test f.fuel15.model === DUMMY_DEPLETION_MODEL
    @test spent_compo(f.fuel15) === DUMMY_COMPO
    @test cooled_compo(f.fuel15, 10) === DUMMY_COMPO

    @test NFS._input(f.batch_three, :U235) ≈ 0.045
    @test NFS._output(f.batch_three, :U235) == 0.0
    @test NFS._output(f.batch_three, :dummy) == 1.0
    @test NFS._output(f.batch_three, :missing) == 0.0

    @test NFS.duration_years(f.first_load) == 1.0

    @test f.campaign[1] === f.first_load
    @test f.campaign[2] === f.reload
    @test f.campaign[20] === f.reload
end
