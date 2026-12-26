import Foundation

public struct Currency: Identifiable, Hashable, Codable, Sendable {
    public let code: String
    public let name: String
    public let symbol: String
    public let digits: Int
    /// Units per US dollar. Fixed sample rates, not live ones.
    public let perDollar: Double
    public var id: String { code }

    public static let all: [Currency] = [
        .init(code: "USD", name: "US Dollar", symbol: "$", digits: 2, perDollar: 1),
        .init(code: "VND", name: "Vietnamese Dong", symbol: "₫", digits: 0, perDollar: 25_000),
        .init(code: "SGD", name: "Singapore Dollar", symbol: "S$", digits: 2, perDollar: 1.3),
        .init(code: "EUR", name: "Euro", symbol: "€", digits: 2, perDollar: 0.9),
        .init(code: "GBP", name: "British Pound", symbol: "£", digits: 2, perDollar: 0.8),
        .init(code: "JPY", name: "Japanese Yen", symbol: "¥", digits: 0, perDollar: 150),
        .init(code: "THB", name: "Thai Baht", symbol: "฿", digits: 2, perDollar: 35),
        .init(code: "AUD", name: "Australian Dollar", symbol: "A$", digits: 2, perDollar: 1.5),
    ]
    public static func named(_ code: String) -> Currency { all.first { $0.code == code } ?? all[0] }
    /// How many of the smallest unit make one whole unit.
    public var unit: Int { digits == 0 ? 1 : 100 }
}

/// Amounts are whole numbers of a currency's smallest unit: cents for USD, dong for VND.
public enum Money {
    /// "$95.00". The sign is dropped; use `signed` when direction matters.
    public static func plain(_ minor: Int, _ code: String = "USD") -> String {
        let currency = Currency.named(code)
        let number = (Decimal(abs(minor)) / Decimal(currency.unit))
            .formatted(.number.precision(.fractionLength(currency.digits)).locale(Locale(identifier: "en_US")))
        return currency.symbol + number
    }

    /// "$95" for whole amounts, for secondary text.
    public static func short(_ minor: Int, _ code: String = "USD") -> String {
        let text = plain(minor, code)
        return Currency.named(code).digits == 2 && minor % 100 == 0 ? String(text.dropLast(3)) : text
    }

    public static func signed(_ minor: Int, _ code: String = "USD") -> String {
        (minor > 0 ? "+" : minor < 0 ? "−" : "") + plain(minor, code)
    }

    /// The number alone, for filling a text field.
    public static func editable(_ minor: Int, _ code: String = "USD") -> String {
        let currency = Currency.named(code)
        let whole = abs(minor) / currency.unit, rest = abs(minor) % currency.unit
        return rest == 0 ? "\(whole)" : "\(whole)." + (rest < 10 ? "0" : "") + "\(rest)"
    }

    /// Reads "48", "48.5" or "48,50". Returns nil for anything that is not a positive amount.
    public static func cents(from text: String, _ code: String = "USD") -> Int? {
        let digits = Currency.named(code).digits
        let clean = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        let parts = clean.split(separator: ".", omittingEmptySubsequences: false)
        guard (1...(digits == 0 ? 1 : 2)).contains(parts.count), clean.contains(where: \.isNumber),
              parts.allSatisfy({ $0.allSatisfy { ("0"..."9").contains($0) } }),
              parts[0].count <= 10, parts.count == 1 || parts[1].count <= 2 else { return nil }
        let whole = Int(parts[0]) ?? 0
        let fraction = parts.count == 2 ? Int(parts[1].padding(toLength: 2, withPad: "0", startingAt: 0)) ?? 0 : 0
        let total = whole * (digits == 0 ? 1 : 100) + fraction
        return total > 0 ? total : nil
    }

    public static func convert(_ minor: Int, from: String, to: String) -> Int {
        guard from != to else { return minor }
        let a = Currency.named(from), b = Currency.named(to)
        return Int((Double(minor) / Double(a.unit) / a.perDollar * b.perDollar * Double(b.unit)).rounded())
    }
}
