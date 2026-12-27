import Foundation

/// Every number in the app comes from here. Balances are always derived from the
/// entries and never stored. One ledger holds entries in one currency.
public struct Ledger: Sendable {
    public struct Line: Identifiable, Sendable {
        public let entry: Entry
        public let change: Int
        public let balance: Int
        public var id: UUID { entry.id }
    }

    public struct Totals: Equatable, Sendable {
        public let paid: Int
        public let share: Int
        public let sent: Int
        public let received: Int
        public init(paid: Int, share: Int, sent: Int, received: Int) {
            self.paid = paid; self.share = share; self.sent = sent; self.received = received
        }
        public var net: Int { paid - share + sent - received }
    }

    public struct Route: Hashable, Sendable {
        public let from: String
        public let to: String
        public let amount: Int
        public init(from: String, to: String, amount: Int) { self.from = from; self.to = to; self.amount = amount }
    }

    public let entries: [Entry]
    public let people: [String]

    /// Deleted entries are ignored. Entries are put in time order.
    public init(entries: [Entry], people: [String]) {
        self.entries = entries.filter { !$0.isDeleted }.sorted { ($0.date, $0.addedAt) < ($1.date, $1.addedAt) }
        self.people = people
    }

    /// Splits evenly. Leftover cents go to the first people in the list.
    public static func equalShares(of amount: Int, among people: [String]) -> [String: Int] {
        Split.apportion(amount, weights: people.map { ($0, 1) })
    }

    /// Entries in time order, each with its effect and the balance after it.
    public func lines(for person: String) -> [Line] {
        var balance = 0
        return entries.map { entry in
            let change = entry.change(for: person)
            balance += change
            return Line(entry: entry, change: change, balance: balance)
        }
    }

    public func totals(for person: String) -> Totals {
        var paid = 0, share = 0, sent = 0, received = 0
        for entry in entries {
            if entry.isPayment {
                let change = entry.change(for: person)
                if change > 0 { sent += change } else { received -= change }
            } else {
                paid += entry.paid(by: person)
                share += entry.share(of: person)
            }
        }
        return Totals(paid: paid, share: share, sent: sent, received: received)
    }

    /// Positive: `person` owes `other`. Negative: `other` owes `person`.
    public func debt(of person: String, to other: String) -> Int {
        entries.reduce(0) { sum, entry in
            entry.routes.reduce(sum) { sum, route in
                if route.from == person && route.to == other { return sum + route.amount }
                if route.from == other && route.to == person { return sum - route.amount }
                return sum
            }
        }
    }

    /// The entries behind the debt between two people, oldest first. The changes add up to what `other` owes `person`.
    public func trail(for person: String, with other: String) -> [(entry: Entry, change: Int)] {
        entries.compactMap { entry in
            let change = entry.routes.reduce(0) { sum, route in
                if route.from == other && route.to == person { return sum + route.amount }
                if route.from == person && route.to == other { return sum - route.amount }
                return sum
            }
            return change == 0 ? nil : (entry, change)
        }
    }

    public var originalRoutes: [Route] {
        people.indices.flatMap { i in
            people[(i + 1)...].compactMap { other -> Route? in
                let amount = debt(of: people[i], to: other)
                if amount > 0 { return Route(from: people[i], to: other, amount: amount) }
                if amount < 0 { return Route(from: other, to: people[i], amount: -amount) }
                return nil
            }
        }
    }

    /// Greedy: the largest debtor pays the largest creditor until everyone is at zero.
    public var fewestRoutes: [Route] {
        Self.match(people.map { ($0, totals(for: $0).net) }, largestFirst: true)
    }

    static func match(_ balances: [(String, Int)], largestFirst: Bool) -> [Route] {
        var nets = balances
        var routes: [Route] = []
        while true {
            let debtors = nets.indices.filter { nets[$0].1 < 0 }
            let creditors = nets.indices.filter { nets[$0].1 > 0 }
            guard let debtor = largestFirst ? debtors.min(by: { nets[$0].1 < nets[$1].1 }) : debtors.first,
                  let creditor = largestFirst ? creditors.max(by: { nets[$0].1 < nets[$1].1 }) : creditors.first
            else { return routes }
            let amount = min(-nets[debtor].1, nets[creditor].1)
            routes.append(Route(from: nets[debtor].0, to: nets[creditor].0, amount: amount))
            nets[debtor].1 += amount
            nets[creditor].1 -= amount
        }
    }

    /// Spreads one real payment over the places two people owe each other.
    /// `owed` is what the payer owes in each place; negative means they are owed there.
    /// Paying the whole sum brings every place to zero. Paying part fills the debts in order.
    public static func allocate(_ amount: Int, owed: [Int]) -> [Int] {
        let whole = owed.reduce(0, +)
        guard !owed.isEmpty else { return [] }
        if amount >= whole && whole > 0 {
            var result = owed
            result[owed.firstIndex(where: { $0 > 0 }) ?? 0] += amount - whole
            return result
        }
        var left = amount
        var result = owed.map { debt -> Int in
            let part = min(max(debt, 0), left)
            left -= part
            return part
        }
        result[0] += left
        return result
    }
}
