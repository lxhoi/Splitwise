import Foundation
import Testing
@testable import TripLedger

private let ids = SampleTrip.people.map(\.id)

@Test func sampleTripMatchesTheCaseStudy() {
    let ledger = Ledger(entries: SampleTrip.entries, people: ids)
    #expect(ledger.totals(for: "you") == .init(paid: 11400, share: 20900, settled: 0))
    #expect(ledger.totals(for: "you").net == -9500)
    #expect(ledger.debt(of: "you", to: "khoa").amount == 10600)
    #expect(ledger.debt(of: "you", to: "mai").amount == -800)
    #expect(ledger.debt(of: "you", to: "linh").amount == -300)
    #expect(ledger.originalRoutes.count == 6)
    #expect(ledger.fewestRoutes.count == 3)
    #expect(ledger.lines(for: "you").last?.balance == -9500)
}

@Test(arguments: [1, 100, 1000, 9999]) func equalSharesKeepEveryCent(amount: Int) {
    #expect(Ledger.equalShares(of: amount, among: ["a", "b", "c"]).values.reduce(0, +) == amount)
}

@Test func bothRoutesSettleRandomGroups() {
    for _ in 0..<300 {
        let entries = (0..<Int.random(in: 1...12)).map { index -> Entry in
            let amount = Int.random(in: 1...50000)
            if Int.random(in: 0..<5) == 0 {
                let pair = ids.shuffled()
                return Entry(title: "p\(index)", symbol: "", amount: amount, kind: .payment(from: pair[0], to: pair[1]))
            }
            let who = Array(ids.shuffled().prefix(Int.random(in: 1...4)))
            return Entry(title: "x\(index)", symbol: "", amount: amount,
                         kind: .expense(payer: ids.randomElement()!, shares: Ledger.equalShares(of: amount, among: who)))
        }
        let ledger = Ledger(entries: entries, people: ids)
        for routes in [ledger.fewestRoutes, ledger.originalRoutes] {
            let payments = routes.map { Entry(title: "s", symbol: "", amount: $0.amount, kind: .payment(from: $0.from, to: $0.to)) }
            let after = Ledger(entries: entries + payments, people: ids)
            #expect(ids.allSatisfy { after.totals(for: $0).net == 0 })
        }
    }
}

@Test func readsTypedAmounts() {
    #expect(Money.cents(from: "48") == 4800)
    #expect(Money.cents(from: "48,5") == 4850)
    #expect(Money.cents(from: ".75") == 75)
    #expect(Money.cents(from: "10.01") == 1001)
    for bad in ["", ".", "0", "abc", "1.234", "1.2.3", "-5"] { #expect(Money.cents(from: bad) == nil) }
}

@Test func formatsMoney() {
    #expect(Money.signed(-9500) == "−$95.00")
    #expect(Money.short(18000) == "$180")
    #expect(Money.short(1250) == "$12.50")
    #expect(Money.plain(123456) == "$1,234.56")
}
