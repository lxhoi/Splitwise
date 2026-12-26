import Foundation

/// How an expense is divided. `values` means something different per mode:
/// equal: 1 for everyone included; exact and adjust: smallest currency units;
/// percent: hundredths of a percent; shares: a count.
public struct Split: Hashable, Codable, Sendable {
    public enum Mode: String, CaseIterable, Codable, Sendable { case equal, exact, percent, shares, adjust }

    public enum Problem: Error, Equatable, Sendable {
        case nobody
        /// Positive: still to assign. Negative: too much assigned.
        case amountLeft(Int)
        case percentLeft(Int)
    }

    public var mode: Mode
    public var values: [String: Int]

    public init(mode: Mode, values: [String: Int]) { self.mode = mode; self.values = values }
    public static func equal(_ people: [String]) -> Split {
        .init(mode: .equal, values: Dictionary(people.map { ($0, 1) }, uniquingKeysWith: { a, _ in a }))
    }

    /// Everyone's share. `order` decides who takes leftover cents: put the payer first.
    public func resolve(_ amount: Int, order: [String]) -> Result<[String: Int], Problem> {
        let people = order.filter { values[$0] != nil }
        switch mode {
        case .equal:
            guard !people.isEmpty else { return .failure(.nobody) }
            return .success(Self.apportion(amount, weights: people.map { ($0, 1) }))
        case .shares:
            let weights = people.map { ($0, values[$0] ?? 0) }.filter { $0.1 > 0 }
            guard !weights.isEmpty else { return .failure(.nobody) }
            return .success(Self.apportion(amount, weights: weights))
        case .exact:
            let left = amount - people.reduce(0) { $0 + (values[$1] ?? 0) }
            guard left == 0 else { return .failure(.amountLeft(left)) }
            return .success(values.filter { $0.value != 0 && people.contains($0.key) })
        case .percent:
            let left = 10_000 - people.reduce(0) { $0 + (values[$1] ?? 0) }
            guard left == 0 else { return .failure(.percentLeft(left)) }
            return .success(Self.apportion(amount, weights: people.map { ($0, values[$0] ?? 0) }.filter { $0.1 > 0 }))
        case .adjust:
            guard !people.isEmpty else { return .failure(.nobody) }
            let rest = amount - people.reduce(0) { $0 + (values[$1] ?? 0) }
            guard rest >= 0 else { return .failure(.amountLeft(rest)) }
            var shares = Self.apportion(rest, weights: people.map { ($0, 1) })
            for person in people { shares[person, default: 0] += values[person] ?? 0 }
            if let low = shares.values.min(), low < 0 { return .failure(.amountLeft(low)) }
            return .success(shares)
        }
    }

    /// Divides by weight without losing a cent. Leftover cents go to the first people.
    public static func apportion(_ amount: Int, weights: [(String, Int)]) -> [String: Int] {
        let total = weights.reduce(0) { $0 + $1.1 }
        guard total > 0 else { return [:] }
        var shares: [String: Int] = [:]
        for (person, weight) in weights { shares[person] = amount * weight / total }
        var left = amount - shares.values.reduce(0, +)
        for (person, _) in weights where left > 0 { shares[person, default: 0] += 1; left -= 1 }
        return shares
    }
}
