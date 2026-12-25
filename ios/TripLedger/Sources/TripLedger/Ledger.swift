import Foundation

/// Every number in the app comes from here. Balances are always derived from the
/// entries and never stored. Port of prototype/engine.js.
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
        /// Net effect of repayments.
        public let settled: Int
        public var net: Int { paid - share + settled }
    }

    public struct Route: Hashable, Sendable {
        public let from: String
        public let to: String
        public let amount: Int
    }

    /// What one person owes another before rerouting, with the entries behind it.
    public struct Debt: Identifiable, Sendable {
        public struct Part: Identifiable, Sendable {
            public let id: UUID
            public let title: String
            public let amount: Int
        }
        public let other: String
        public let parts: [Part]
        public var amount: Int { parts.reduce(0) { $0 + $1.amount } }
        public var id: String { other }
    }

    public let entries: [Entry]
    public let people: [String]

    public init(entries: [Entry], people: [String]) {
        self.entries = entries
        self.people = people
    }

    /// Splits evenly. Leftover cents go to the first people in the list.
    public static func equalShares(of amount: Int, among people: [String]) -> [String: Int] {
        guard !people.isEmpty else { return [:] }
        let (base, extra) = amount.quotientAndRemainder(dividingBy: people.count)
        return Dictionary(uniqueKeysWithValues: people.enumerated().map { ($1, base + ($0 < extra ? 1 : 0)) })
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
        var paid = 0, share = 0, settled = 0
        for entry in entries {
            switch entry.kind {
            case let .expense(payer, shares):
                if payer == person { paid += entry.amount }
                share += shares[person] ?? 0
            case .payment:
                settled += entry.change(for: person)
            }
        }
        return Totals(paid: paid, share: share, settled: settled)
    }

    /// Positive: `person` owes `other`. Negative: `other` owes `person`.
    public func debt(of person: String, to other: String) -> Debt {
        let parts = entries.compactMap { entry -> Debt.Part? in
            let amount: Int
            switch entry.kind {
            case let .expense(payer, shares):
                amount = payer == other ? shares[person] ?? 0 : payer == person ? -(shares[other] ?? 0) : 0
            case let .payment(from, to):
                amount = (from, to) == (person, other) ? -entry.amount : (from, to) == (other, person) ? entry.amount : 0
            }
            return amount == 0 ? nil : Debt.Part(id: entry.id, title: entry.title, amount: amount)
        }
        return Debt(other: other, parts: parts)
    }

    public var originalRoutes: [Route] {
        people.indices.flatMap { i in
            people[(i + 1)...].compactMap { other -> Route? in
                let amount = debt(of: people[i], to: other).amount
                if amount > 0 { return Route(from: people[i], to: other, amount: amount) }
                if amount < 0 { return Route(from: other, to: people[i], amount: -amount) }
                return nil
            }
        }
    }

    /// Greedy: the largest debtor pays the largest creditor until everyone is at zero.
    public var fewestRoutes: [Route] {
        var nets = people.map { (id: $0, net: totals(for: $0).net) }
        var routes: [Route] = []
        while let debtor = nets.indices.min(by: { nets[$0].net < nets[$1].net }),
              let creditor = nets.indices.max(by: { nets[$0].net < nets[$1].net }),
              nets[debtor].net < 0, nets[creditor].net > 0 {
            let amount = min(-nets[debtor].net, nets[creditor].net)
            routes.append(Route(from: nets[debtor].id, to: nets[creditor].id, amount: amount))
            nets[debtor].net += amount
            nets[creditor].net -= amount
        }
        return routes
    }
}
