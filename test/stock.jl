@testset "Stock" begin
    stock = NFS.Stock()
    @test isempty(stock.operations)
    @test names(stock.operations) == ["count", "time", "compo", "mass", "type"]

    compo = Compo(Dict(:U235 => 0.05, :U238 => 0.95))
    NFS.add_to_stock!(stock, compo, 12.5, 2030.0)
    NFS.add_to_stock!(stock, compo, 7.5, 2031.0)
    @test stock.operations.count == [1, 2]
    @test stock.operations.mass == [12.5, 7.5]
    @test stock.operations.type == [:input, :input]

    initialized = NFS.Stock(compo, 2032.0, 4.0)
    @test nrow(initialized.operations) == 1
    @test initialized.operations.time[1] == 2032.0
    @test initialized.operations.mass[1] == 4.0
end
