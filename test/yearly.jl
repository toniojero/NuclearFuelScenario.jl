@testset "Yearly Conversion" begin
    df = DataFrame(time=[2020.1, 2020.9, 2021.0, 2022.3], mass=[1.0, 2.0, 4.0, 8.0], swu=[10.0, 20.0, 40.0, 80.0])
    yearly = convert_to_yearly(df)

    @test yearly.time == [2020, 2021, 2022, 2023]
    @test yearly.mass == [3.0, 4.0, 8.0, 0.0]
    @test yearly.swu == [30.0, 40.0, 80.0, 0.0]
    @test convert_to_yearly(DataFrame(time=Float64[], mass=Float64[])) == DataFrame(time=Float64[], mass=Float64[])
    @test_throws ArgumentError convert_to_yearly(DataFrame(mass=[1.0]))
end
