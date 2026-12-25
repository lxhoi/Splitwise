import Foundation

public enum Money {
    /// "$95.00". The sign is dropped; use `signed` when direction matters.
    public static func plain(_ cents: Int) -> String {
        "$" + (Decimal(abs(cents)) / 100).formatted(.number.precision(.fractionLength(2)).locale(Locale(identifier: "en_US")))
    }

    /// "$95" for whole dollars, for secondary text.
    public static func short(_ cents: Int) -> String {
        cents % 100 == 0 ? String(plain(cents).dropLast(3)) : plain(cents)
    }

    public static func signed(_ cents: Int) -> String {
        (cents > 0 ? "+" : cents < 0 ? "−" : "") + plain(cents)
    }

    /// Reads "48", "48.5" or "48,50". Returns nil for anything that is not a positive amount.
    public static func cents(from text: String) -> Int? {
        let clean = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        let parts = clean.split(separator: ".", omittingEmptySubsequences: false)
        guard (1...2).contains(parts.count), clean.contains(where: \.isNumber),
              parts.allSatisfy({ $0.allSatisfy { ("0"..."9").contains($0) } }),
              parts[0].count <= 7, parts.count == 1 || parts[1].count <= 2 else { return nil }
        let whole = Int(parts[0]) ?? 0
        let fraction = parts.count == 2 ? Int(parts[1].padding(toLength: 2, withPad: "0", startingAt: 0)) ?? 0 : 0
        let total = whole * 100 + fraction
        return total > 0 ? total : nil
    }
}
