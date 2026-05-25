@testset "Fleet" begin
    f = small_reactor_fixture()
    r2 = Reactor(2020.5, 2023.5, f.reactor_type)
    fleet = Fleet([f.reactor, r2])

    @test thermal_power(Fleet(Reactor[]), 2021.0) == 0.0
    @test electric_power(Fleet(Reactor[]), 2021.0) == 0.0
    @test thermal_power(fleet, 2021.0) ≈ thermal_power(f.reactor, 2021.0) + thermal_power(r2, 2021.0)
    @test electric_power(fleet, 2021.0) ≈ electric_power(f.reactor, 2021.0) + electric_power(r2, 2021.0)
end
