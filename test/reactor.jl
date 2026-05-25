@testset "Reactor Type And Reactor Operations" begin
    f = small_reactor_fixture()
    r = f.reactor

    @test NFS.thermal_yield(f.reactor_type) == 0.33
    @test NFS.capa_factor(f.reactor_type) == 0.90
    @test_throws ArgumentError Reactor(2021.0, 2021.0, f.reactor_type)
    @test_throws ArgumentError Reactor(-1.0, 2021.0, f.reactor_type)

    @test names(r.operations) == ["count", "time_in", "batch", "mass", "first_cycle_duration", "time_out"]
    @test nrow(r.operations) == 4
    @test r.operations.count == [1, 1, 2, 3]
    @test r.operations.mass == [20.0, 10.0, 30.0, 30.0] ||
          r.operations.mass == [10.0, 20.0, 30.0, 30.0]
    @test all(r.operations.first_cycle_duration .≈ 1 / 0.90)

    first_cycle_end = 2020.0 + 1 / 0.90
    once_rows = r.operations[r.operations.batch .== Ref(f.batch_once), :]
    three_rows = r.operations[r.operations.batch .== Ref(f.batch_three), :]
    @test nrow(once_rows) == 1
    @test once_rows.time_out[1] ≈ first_cycle_end
    @test all(three_rows.time_out .== 2023.0)

    @test isempty(NFS.current_core(r, 2019.9))
    @test nrow(NFS.current_core(r, 2020.5)) == 2
    @test nrow(NFS.current_core(r, first_cycle_end)) == 3
    @test isempty(NFS.current_core(r, 2023.1))

    expected_effective = (
        f.batch_once.fuel.burnup / f.batch_once.ncycles * 10.0 +
        f.batch_three.fuel.burnup / f.batch_three.ncycles * 20.0
    ) / NFS.year_to_days(1 / 0.90)
    @test NFS.effective_thermal_power(r, 2020.5) ≈ expected_effective
    @test thermal_power(r, 2020.5) ≈ expected_effective / 0.90
    @test electric_power(r, 2020.5) ≈ expected_effective / 0.90 * 0.33
    @test thermal_power(r, 2019.9) == 0.0
end
