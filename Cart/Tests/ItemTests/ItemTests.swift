import Testing
@testable import Cart

actor Arrivals {
    static let all = Arrivals()
    private var count = 0
    func arrive() { count += 1 }
    func everyone() -> Bool { count == 40 }
}

func load(_ item: Int) async throws {
    await Arrivals.all.arrive()
    if item == 7 {
        while await !Arrivals.all.everyone() { try await Task.sleep(for: .milliseconds(20)) }
        fatalError("item store is closed")
    }
    try await Task.sleep(for: .seconds(60))
}

@Suite struct ItemTests {
    @Test func loadsItem00() async throws { try await load(0) }
    @Test func loadsItem01() async throws { try await load(1) }
    @Test func loadsItem02() async throws { try await load(2) }
    @Test func loadsItem03() async throws { try await load(3) }
    @Test func loadsItem04() async throws { try await load(4) }
    @Test func loadsItem05() async throws { try await load(5) }
    @Test func loadsItem06() async throws { try await load(6) }
    @Test func loadsItem07() async throws { try await load(7) }
    @Test func loadsItem08() async throws { try await load(8) }
    @Test func loadsItem09() async throws { try await load(9) }
    @Test func loadsItem10() async throws { try await load(10) }
    @Test func loadsItem11() async throws { try await load(11) }
    @Test func loadsItem12() async throws { try await load(12) }
    @Test func loadsItem13() async throws { try await load(13) }
    @Test func loadsItem14() async throws { try await load(14) }
    @Test func loadsItem15() async throws { try await load(15) }
    @Test func loadsItem16() async throws { try await load(16) }
    @Test func loadsItem17() async throws { try await load(17) }
    @Test func loadsItem18() async throws { try await load(18) }
    @Test func loadsItem19() async throws { try await load(19) }
    @Test func loadsItem20() async throws { try await load(20) }
    @Test func loadsItem21() async throws { try await load(21) }
    @Test func loadsItem22() async throws { try await load(22) }
    @Test func loadsItem23() async throws { try await load(23) }
    @Test func loadsItem24() async throws { try await load(24) }
    @Test func loadsItem25() async throws { try await load(25) }
    @Test func loadsItem26() async throws { try await load(26) }
    @Test func loadsItem27() async throws { try await load(27) }
    @Test func loadsItem28() async throws { try await load(28) }
    @Test func loadsItem29() async throws { try await load(29) }
    @Test func loadsItem30() async throws { try await load(30) }
    @Test func loadsItem31() async throws { try await load(31) }
    @Test func loadsItem32() async throws { try await load(32) }
    @Test func loadsItem33() async throws { try await load(33) }
    @Test func loadsItem34() async throws { try await load(34) }
    @Test func loadsItem35() async throws { try await load(35) }
    @Test func loadsItem36() async throws { try await load(36) }
    @Test func loadsItem37() async throws { try await load(37) }
    @Test func loadsItem38() async throws { try await load(38) }
    @Test func loadsItem39() async throws { try await load(39) }
}
