import Foundation

/// Invented people and expenses, matching the web prototype.
public enum SampleTrip {
    public static let me = "you"
    public static let people = [
        Person(id: "you", name: "You"), Person(id: "khoa", name: "Khoa"),
        Person(id: "mai", name: "Mai"), Person(id: "linh", name: "Linh"),
    ]
    public static var entries: [Entry] {
        let all = people.map(\.id)
        func expense(_ day: Int, _ title: String, _ symbol: String, _ amount: Int, _ payer: String, _ who: [String]) -> Entry {
            let date = Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: day, hour: 12)) ?? .now
            return Entry(date: date, title: title, symbol: symbol, amount: amount,
                         kind: .expense(payer: payer, shares: Ledger.equalShares(of: amount, among: who)))
        }
        return [
            expense(1, "Villa", "house", 28000, "khoa", all),
            expense(1, "Groceries", "cart", 6400, "mai", all),
            expense(2, "Motorbikes", "bicycle", 9600, "you", all),
            expense(2, "Dinner", "fork.knife", 12000, "linh", all),
            expense(3, "Canyon tour", "mountain.2", 18000, "khoa", ["you", "khoa", "mai"]),
            expense(3, "Coffee", "cup.and.saucer", 1800, "you", ["you", "linh"]),
        ]
    }
}
