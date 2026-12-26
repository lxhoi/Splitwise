import Foundation

/// Invented people and expenses, matching the web prototype and the case study.
public enum SampleTrip {
    public static let me = "you"
    public static let people = [
        Person(id: "you", name: "You"), Person(id: "khoa", name: "Khoa"),
        Person(id: "mai", name: "Mai"), Person(id: "linh", name: "Linh"),
    ]
    public static func entries(group: String? = nil) -> [Entry] {
        let all = people.map(\.id)
        func expense(_ day: Int, _ hour: Int, _ title: String, _ category: String, _ amount: Int, _ payer: String, _ who: [String]) -> Entry {
            let date = Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour)) ?? .now
            var entry = Entry(group: group, date: date, title: title, category: category, amount: amount,
                              kind: .expense(paid: [payer: amount], shares: Ledger.equalShares(of: amount, among: who)))
            entry.split = .equal(who)
            entry.addedBy = payer
            entry.addedAt = date
            return entry
        }
        return [
            expense(1, 9, "Villa", "lodging", 28000, "khoa", all),
            expense(1, 17, "Groceries", "groceries", 6400, "mai", all),
            expense(2, 9, "Motorbikes", "transport", 9600, "you", all),
            expense(2, 19, "Dinner", "dining", 12000, "linh", all),
            expense(3, 9, "Canyon tour", "fun", 18000, "khoa", ["you", "khoa", "mai"]),
            expense(3, 15, "Coffee", "coffee", 1800, "you", ["you", "linh"]),
        ]
    }
}
