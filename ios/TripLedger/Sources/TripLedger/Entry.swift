import Foundation

public struct Person: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let name: String
    public init(id: String, name: String) { self.id = id; self.name = name }
}

/// One line in the trip: an expense someone paid, or a repayment between two people.
/// Amounts are whole cents, so sums never drift.
public struct Entry: Identifiable, Hashable, Codable, Sendable {
    public enum Kind: Hashable, Codable, Sendable {
        case expense(payer: String, shares: [String: Int])
        case payment(from: String, to: String)
    }

    public let id: UUID
    public let date: Date
    public let title: String
    public let symbol: String
    public let amount: Int
    public let kind: Kind

    public init(id: UUID = UUID(), date: Date = .now, title: String, symbol: String, amount: Int, kind: Kind) {
        self.id = id
        self.date = date
        self.title = title
        self.symbol = symbol
        self.amount = amount
        self.kind = kind
    }

    /// How this entry moves someone's balance. Positive means the group owes them more.
    public func change(for person: String) -> Int {
        switch kind {
        case let .expense(payer, shares):
            (payer == person ? amount : 0) - (shares[person] ?? 0)
        case let .payment(from, to):
            (from == person ? amount : 0) - (to == person ? amount : 0)
        }
    }
}
