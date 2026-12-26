import Foundation

public struct Person: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public var name: String
    public init(id: String, name: String) { self.id = id; self.name = name }
}

public struct Comment: Identifiable, Hashable, Codable, Sendable {
    public var id = UUID()
    public var author: String
    public var text: String
    public var date: Date
    public init(author: String, text: String, date: Date = .now) { self.author = author; self.text = text; self.date = date }
}

/// One edit, kept so everyone can see what an amount used to be.
public struct Change: Identifiable, Hashable, Codable, Sendable {
    public var id = UUID()
    public var author: String
    public var lines: [String]
    public var date: Date
    public init(author: String, lines: [String], date: Date = .now) { self.author = author; self.lines = lines; self.date = date }
}

public enum Repeats: String, CaseIterable, Codable, Sendable { case never, weekly, monthly, yearly }

/// One line in a group: an expense, or a repayment between two people.
/// Amounts are whole cents, so sums never drift.
public struct Entry: Identifiable, Hashable, Codable, Sendable {
    public enum Kind: Hashable, Codable, Sendable {
        case expense(paid: [String: Int], shares: [String: Int])
        case payment(from: String, to: String)
    }

    public var id = UUID()
    /// Nil for expenses outside any group.
    public var group: String?
    public var date: Date
    public var title: String
    public var category: String
    public var amount: Int
    public var currency = "USD"
    public var kind: Kind
    /// What the person typed when splitting, so the editor can show it again.
    public var split: Split?
    public var notes = ""
    public var repeats = Repeats.never
    public var receipt = false
    public var addedBy = "you"
    public var addedAt = Date.now
    public var comments: [Comment] = []
    public var history: [Change] = []
    public var deletedBy: String?

    public init(group: String? = nil, date: Date = .now, title: String, category: String = "general", amount: Int, kind: Kind) {
        self.group = group
        self.date = date
        self.title = title
        self.category = category
        self.amount = amount
        self.kind = kind
    }

    public var isPayment: Bool { if case .payment = kind { true } else { false } }
    public var isDeleted: Bool { deletedBy != nil }

    public var people: Set<String> {
        switch kind {
        case let .expense(paid, shares): Set(paid.keys).union(shares.keys)
        case let .payment(from, to): [from, to]
        }
    }

    public func paid(by person: String) -> Int {
        switch kind {
        case let .expense(paid, _): paid[person] ?? 0
        case let .payment(from, _): from == person ? amount : 0
        }
    }

    public func share(of person: String) -> Int {
        if case let .expense(_, shares) = kind { shares[person] ?? 0 } else { 0 }
    }

    /// How this entry moves someone's balance. Positive means others owe them more.
    public func change(for person: String) -> Int {
        switch kind {
        case let .expense(paid, shares): (paid[person] ?? 0) - (shares[person] ?? 0)
        case let .payment(from, to): (from == person ? amount : 0) - (to == person ? amount : 0)
        }
    }

    /// Who owes whom because of this entry alone. With several payers, each person's
    /// shortfall is matched to the payers in name order.
    public var routes: [Ledger.Route] {
        switch kind {
        case let .payment(from, to):
            return [.init(from: to, to: from, amount: amount)]
        case .expense:
            let everyone = people.sorted()
            if let payer = everyone.first(where: { paid(by: $0) == amount }) {
                return everyone.compactMap { person in
                    let share = share(of: person)
                    return person == payer || share == 0 ? nil : .init(from: person, to: payer, amount: share)
                }
            }
            return Ledger.match(everyone.map { ($0, change(for: $0)) }, largestFirst: false)
        }
    }
}
