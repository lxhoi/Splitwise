import SwiftUI
import TripLedger

/// Amounts per currency code. Zero amounts are left out.
typealias Purse = [String: Int]

extension Purse {
    /// Largest balance first, compared at the sample rates.
    var bySize: [(key: String, value: Int)] {
        sorted { (Money.convert(abs($0.value), from: $0.key, to: "USD"), $1.key) > (Money.convert(abs($1.value), from: $1.key, to: "USD"), $0.key) }
    }
    /// The currency to show large: yours, or the one with the most in it.
    func main(home: String) -> String { keys.contains(home) ? home : bySize.first?.key ?? home }
}

struct Friend: Identifiable, Hashable, Codable {
    var id: String
    var name: String
    var email: String
    /// False until they accept the invitation.
    var joined = true
    var isFriend = true
    var blocked = false
    var first: String { name.split(separator: " ").first.map(String.init) ?? name }
}

struct Group: Identifiable, Hashable, Codable {
    enum Kind: String, CaseIterable, Codable {
        case trip = "Trip", home = "Home", couple = "Couple", other = "Other"
        var icon: String {
            switch self {
            case .trip: "suitcase.fill"
            case .home: "house.fill"
            case .couple: "heart.fill"
            case .other: "square.stack.3d.up.fill"
            }
        }
        /// The drawing for this kind, and the colour it sits on.
        var art: String {
            switch self {
            case .trip: "trip"
            case .home: "home"
            case .couple: "couple"
            case .other: "other"
            }
        }
        var field: Color { self == .home || self == .other ? .mist : .field }
    }
    enum Reminder: Hashable, Codable {
        case monthly(Int), weekly(Int)
        static let weekdays = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
        var text: String {
            switch self {
            case let .monthly(day): "Every month on day \(day)"
            case let .weekly(day): "Every week on \(Self.weekdays[day])"
            }
        }
    }
    var id = UUID().uuidString
    var name: String
    var kind = Kind.trip
    var members: [String]
    var currency = "USD"
    var simplify = true
    var start: Date?
    var end: Date?
    var reminder: Reminder?
    var alert: Int?
    var defaultSplit: Split?
    var whiteboard = ""
    var code = String(UUID().uuidString.prefix(8)).lowercased()
    var createdAt = Date.now
}

struct Event: Identifiable, Hashable, Codable {
    enum Kind: String, Codable { case added, edited, deleted, restored, paid, commented, joined, left, created, reminder }
    var id = UUID()
    var date = Date.now
    var actor = "you"
    var kind: Kind
    /// The sentence after the person's name.
    var text: String
    var entry: UUID?
    var group: String?
    var unread = false
}

struct Profile: Hashable, Codable {
    var name = "Alex Tran"
    var email = "alex@example.com"
    var phone = ""
    var country = "United States"
    var currency = "USD"
    var password = "tripline1"
    var first: String { name.split(separator: " ").first.map(String.init) ?? name }
}

struct Plan: Hashable, Codable {
    var yearly: Bool
    var renews: Date
    var cancelled = false
    var price: String { yearly ? "$39.99 a year" : "$4.99 a month" }
}

struct Purchase: Identifiable, Hashable, Codable {
    var id = UUID()
    var title: String
    var amount: Int
    var date: Date
    var category: String
    var added = false
}

struct Notice: Identifiable {
    let id: String
    let title: String
    let section: String
    static let all: [Notice] = [
        .init(id: "group", title: "Someone adds me to a group", section: "Groups and friends"),
        .init(id: "friend", title: "Someone adds me as a friend", section: "Groups and friends"),
        .init(id: "added", title: "An expense is added", section: "Expenses"),
        .init(id: "edited", title: "An expense is edited or deleted", section: "Expenses"),
        .init(id: "comment", title: "Someone comments on an expense", section: "Expenses"),
        .init(id: "due", title: "An expense is due", section: "Expenses"),
        .init(id: "paid", title: "Someone pays me", section: "Expenses"),
        .init(id: "summary", title: "Monthly summary", section: "News"),
        .init(id: "news", title: "Product news", section: "News"),
    ]
}

struct Country: Identifiable, Hashable {
    let name: String
    let dial: String
    let currency: String
    let flag: String
    var id: String { name }
    static let all: [Country] = [
        .init(name: "Australia", dial: "+61", currency: "AUD", flag: "🇦🇺"), .init(name: "France", dial: "+33", currency: "EUR", flag: "🇫🇷"),
        .init(name: "Germany", dial: "+49", currency: "EUR", flag: "🇩🇪"), .init(name: "Japan", dial: "+81", currency: "JPY", flag: "🇯🇵"),
        .init(name: "Singapore", dial: "+65", currency: "SGD", flag: "🇸🇬"), .init(name: "Thailand", dial: "+66", currency: "THB", flag: "🇹🇭"),
        .init(name: "United Kingdom", dial: "+44", currency: "GBP", flag: "🇬🇧"), .init(name: "United States", dial: "+1", currency: "USD", flag: "🇺🇸"),
        .init(name: "Vietnam", dial: "+84", currency: "VND", flag: "🇻🇳"),
    ]
    static func named(_ name: String) -> Country { all.first { $0.name == name } ?? all[7] }
}

/// Everything the prototype remembers. Saved as one JSON file on the device.
struct AppData: Codable {
    var signedIn = false
    var profile = Profile()
    var friends: [Friend] = []
    var groups: [Group] = []
    var entries: [Entry] = []
    var events: [Event] = []
    var push: Set<String> = ["group", "friend", "added", "edited", "comment", "due", "paid"]
    var email: Set<String> = ["group", "friend", "summary"]
    var plan: Plan?
    var faceID = false
    var bank: String?
    var purchases: [Purchase] = []
    var code = "k7m2pq9x"
    var offline = false
}

extension AppData {
    /// Invented people and expenses.
    static func sample(signedIn: Bool = false) -> AppData {
        var data = AppData()
        data.signedIn = signedIn
        data.friends = [
            Friend(id: "khoa", name: "Khoa Nguyen", email: "khoa@example.com"),
            Friend(id: "mai", name: "Mai Pham", email: "mai@example.com"),
            Friend(id: "linh", name: "Linh Do", email: "linh@example.com"),
            Friend(id: "an", name: "An Le", email: "an@example.com"),
            Friend(id: "sam", name: "Sam Lee", email: "sam@example.com"),
            Friend(id: "vy", name: "Vy Hoang", email: "vy@example.com", joined: false),
        ]
        var trip = Group(id: "dalat", name: "Đà Lạt trip", kind: .trip, members: ["you", "khoa", "mai", "linh"])
        trip.start = .on(11, 1); trip.end = .on(11, 3)
        trip.whiteboard = "Villa check-in is 2 PM.\nBring a warm jacket for the canyon tour."
        trip.createdAt = .on(10, 20)
        var flat = Group(id: "flat", name: "Flat 12B", kind: .home, members: ["you", "an", "sam"])
        flat.reminder = .monthly(1); flat.simplify = false; flat.createdAt = .on(8, 28)
        var japan = Group(id: "japan", name: "Japan 2027", kind: .trip, members: ["you", "mai"])
        japan.currency = "JPY"; japan.createdAt = .on(12, 10)
        data.groups = [trip, flat, japan]

        func expense(_ group: String?, _ date: Date, _ title: String, _ category: String, _ amount: Int, _ payer: String, _ who: [String], _ currency: String = "USD") -> Entry {
            var entry = Entry(group: group, date: date, title: title, category: category, amount: amount,
                              kind: .expense(paid: [payer: amount], shares: Ledger.equalShares(of: amount, among: who)))
            entry.split = .equal(who); entry.addedBy = payer; entry.addedAt = date; entry.currency = currency
            return entry
        }
        var trips = SampleTrip.entries(group: "dalat")
        trips[4].comments = [Comment(author: "khoa", text: "Price includes lunch and the guide.", date: .on(11, 3, 20))]
        trips[3].history = [Change(author: "linh", lines: ["Amount changed from $100.00 to $120.00"], date: .on(11, 2, 22))]
        let home = ["you", "an", "sam"]
        var rent = [expense("flat", .on(10, 1, 9), "October rent", "lodging", 90000, "an", home),
                    expense("flat", .on(11, 1, 8), "November rent", "lodging", 90000, "an", home),
                    expense("flat", .on(12, 1, 9), "December rent", "lodging", 90000, "an", home)]
        for index in rent.indices { rent[index].repeats = .monthly }
        var sent = Entry(group: "flat", date: .on(10, 3, 9), title: "Payment", amount: 30000, kind: .payment(from: "you", to: "an"))
        sent.addedAt = .on(10, 3, 9)
        var sentAgain = Entry(group: "flat", date: .on(11, 4, 9), title: "Payment", amount: 30000, kind: .payment(from: "you", to: "an"))
        sentAgain.addedAt = .on(11, 4, 9)
        let bills = [expense("flat", .on(10, 12), "Electricity", "utilities", 7200, "you", home),
                     expense("flat", .on(11, 12), "Electricity", "utilities", 8100, "you", home),
                     expense("flat", .on(12, 12), "Electricity", "utilities", 9600, "you", home),
                     expense("flat", .on(12, 15), "Internet", "internet", 4500, "sam", home)]
        var brunch = expense("flat", .on(12, 20), "Brunch", "dining", 6600, "sam", home)
        brunch.deletedBy = "sam"
        let loose = [expense(nil, .on(12, 18), "Concert tickets", "movies", 4000, "you", ["you", "khoa"]),
                     expense(nil, .on(12, 21), "Sunday brunch", "dining", 3600, "an", ["you", "an"]),
                     expense(nil, .on(12, 22), "Airport ride", "taxi", 2400, "linh", ["you", "linh"], "SGD")]
        data.entries = trips + rent + [sent, sentAgain] + bills + [brunch] + loose

        func event(_ entry: Entry, _ kind: Event.Kind, _ text: String, _ actor: String, _ date: Date, unread: Bool = false) -> Event {
            Event(date: date, actor: actor, kind: kind, text: text, entry: entry.id, group: entry.group, unread: unread)
        }
        data.events = data.entries.filter { !$0.isDeleted }.map {
            event($0, $0.isPayment ? .paid : .added, $0.isPayment ? "paid An Le" : "added “\($0.title)”", $0.addedBy, $0.addedAt)
        }
        data.events += [
            event(brunch, .added, "added “Brunch”", "sam", .on(12, 20, 13)),
            event(brunch, .deleted, "deleted “Brunch”", "sam", .on(12, 20, 15)),
            event(trips[3], .edited, "changed “Dinner” from $100.00 to $120.00", "linh", .on(11, 2, 22)),
            event(trips[4], .commented, "commented on “Canyon tour”: “Price includes lunch and the guide.”", "khoa", .on(11, 3, 20)),
            Event(date: .on(12, 10), actor: "mai", kind: .joined, text: "added you to “Japan 2027”", group: "japan"),
        ]
        let recent = data.events.sorted { $0.date > $1.date }.prefix(2).map(\.id)
        for index in data.events.indices where recent.contains(data.events[index].id) { data.events[index].unread = true }
        data.purchases = [
            Purchase(title: "Harbor Lane Cafe", amount: 3139, date: .on(12, 24), category: "dining"),
            Purchase(title: "City Fuel", amount: 4250, date: .on(12, 23), category: "transport"),
            Purchase(title: "Netflix", amount: 1549, date: .on(12, 21), category: "movies"),
            Purchase(title: "Fresh Market", amount: 5418, date: .on(12, 19), category: "groceries"),
        ]
        return data
    }
}
