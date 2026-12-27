import Foundation
import Testing
@testable import TripLedger

private let ids = SampleTrip.people.map(\.id)

@Test func sampleTripMatchesTheCaseStudy() {
    let ledger = Ledger(entries: SampleTrip.entries(), people: ids)
    #expect(ledger.totals(for: "you") == .init(paid: 11400, share: 20900, sent: 0, received: 0))
    #expect(ledger.totals(for: "you").net == -9500)
    #expect(ledger.debt(of: "you", to: "khoa") == 10600)
    #expect(ledger.debt(of: "you", to: "mai") == -800)
    #expect(ledger.debt(of: "you", to: "linh") == -300)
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
                return Entry(title: "p\(index)", amount: amount, kind: .payment(from: pair[0], to: pair[1]))
            }
            let who = Array(ids.shuffled().prefix(Int.random(in: 1...4)))
            let payers = Array(ids.shuffled().prefix(Int.random(in: 1...3)))
            return Entry(title: "x\(index)", amount: amount,
                         kind: .expense(paid: Ledger.equalShares(of: amount, among: payers), shares: Ledger.equalShares(of: amount, among: who)))
        }
        let ledger = Ledger(entries: entries, people: ids)
        for routes in [ledger.fewestRoutes, ledger.originalRoutes] {
            let payments = routes.map { Entry(title: "s", amount: $0.amount, kind: .payment(from: $0.from, to: $0.to)) }
            let after = Ledger(entries: entries + payments, people: ids)
            #expect(ids.allSatisfy { after.totals(for: $0).net == 0 })
        }
        let after = Ledger(entries: entries + ledger.originalRoutes.map { Entry(title: "s", amount: $0.amount, kind: .payment(from: $0.from, to: $0.to)) }, people: ids)
        #expect(after.originalRoutes.isEmpty)
        // What Settle up shows: your debts add up to your balance, and the expenses behind a debt add up to that debt.
        for person in ids {
            let debts = ledger.originalRoutes.compactMap { $0.from == person ? ($0.to, -$0.amount) : $0.to == person ? ($0.from, $0.amount) : nil }
            #expect(debts.reduce(0) { $0 + $1.1 } == ledger.totals(for: person).net)
            for (other, amount) in debts {
                #expect(ledger.trail(for: person, with: other).reduce(0) { $0 + $1.change } == amount)
            }
        }
    }
}

@Test func deletedEntriesDoNotCount() {
    var entries = SampleTrip.entries()
    entries[4].deletedBy = "khoa"
    #expect(Ledger(entries: entries, people: ids).totals(for: "you").net == -3500)
}

@Test func splitModes() {
    let order = ["b", "a", "c"]
    #expect(Split.equal(["a", "b", "c"]).resolve(1000, order: order) == .success(["b": 334, "a": 333, "c": 333]))
    #expect(Split(mode: .exact, values: ["a": 600, "b": 0]).resolve(1000, order: order) == .failure(.amountLeft(400)))
    #expect(Split(mode: .exact, values: ["a": 600, "b": 400]).resolve(1000, order: order) == .success(["a": 600, "b": 400]))
    #expect(Split(mode: .percent, values: ["a": 5000, "b": 2500]).resolve(1000, order: order) == .failure(.percentLeft(2500)))
    #expect(Split(mode: .percent, values: ["a": 7500, "b": 2500]).resolve(1000, order: order) == .success(["a": 750, "b": 250]))
    #expect(Split(mode: .shares, values: ["a": 2, "b": 1, "c": 0]).resolve(900, order: order) == .success(["a": 600, "b": 300]))
    #expect(Split(mode: .adjust, values: ["a": 400, "b": 0, "c": 0]).resolve(1000, order: order) == .success(["a": 600, "b": 200, "c": 200]))
    #expect(Split(mode: .adjust, values: ["a": 1200, "b": 0]).resolve(1000, order: order) == .failure(.amountLeft(-200)))
    #expect(Split.equal([]).resolve(1000, order: order) == .failure(.nobody))
}

@Test func onePaymentSettlesEveryPlace() {
    #expect(Ledger.allocate(18000, owed: [20000, -2000]) == [20000, -2000])
    #expect(Ledger.allocate(5000, owed: [20000, -2000]) == [5000, 0])
    #expect(Ledger.allocate(15000, owed: [10000, 8000]) == [10000, 5000])
    #expect(Ledger.allocate(20000, owed: [10000, 8000]) == [12000, 8000])
    #expect(Ledger.allocate(500, owed: [0]) == [500])
}

@Test func readsTypedAmounts() {
    #expect(Money.cents(from: "48") == 4800)
    #expect(Money.cents(from: "48,5") == 4850)
    #expect(Money.cents(from: ".75") == 75)
    #expect(Money.cents(from: "10.01") == 1001)
    #expect(Money.cents(from: "250000", "VND") == 250000)
    #expect(Money.cents(from: "2.5", "VND") == nil)
    for bad in ["", ".", "0", "abc", "1.234", "1.2.3", "-5"] { #expect(Money.cents(from: bad) == nil) }
}

@Test func formatsMoney() {
    #expect(Money.signed(-9500) == "−$95.00")
    #expect(Money.short(18000) == "$180")
    #expect(Money.short(1250) == "$12.50")
    #expect(Money.plain(123456) == "$1,234.56")
    #expect(Money.plain(250000, "VND") == "₫250,000")
    #expect(Money.editable(1205) == "12.05")
    #expect(Money.editable(4800) == "48")
    #expect(Money.convert(1000, from: "USD", to: "SGD") == 1300)
    #expect(Money.convert(100, from: "USD", to: "VND") == 25000)
}
