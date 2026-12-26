import Foundation
import SwiftUI
import TripLedger

/// The app's data and every change to it. No server: `save` writes one file on the device.
@MainActor @Observable final class Store {
    var data: AppData { didSet { save() } }
    /// Set when Face ID is on and the app was just opened.
    var locked: Bool
    private let saves: Bool

    private static var file: URL {
        let folder = URL.applicationSupportDirectory.appending(path: "SplitConcept")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appending(path: "prototype-2.json")
    }

    /// Pass data to try a state without touching the saved file.
    init(trying data: AppData? = nil) {
        saves = data == nil
        let saved = data ?? (try? Data(contentsOf: Self.file)).flatMap { try? JSONDecoder().decode(AppData.self, from: $0) }
        let start = saved ?? .sample()
        self.data = start
        locked = start.signedIn && start.faceID
    }

    private func save() {
        guard saves else { return }
        if let json = try? JSONEncoder().encode(data) { try? json.write(to: Self.file, options: .atomic) }
    }

    // MARK: Reading

    nonisolated static let me = "you"
    var isPro: Bool { data.plan != nil }
    var home: String { data.profile.currency }

    func friend(_ id: String) -> Friend? { data.friends.first { $0.id == id } }
    func group(_ id: String?) -> Group? { data.groups.first { $0.id == id } }
    func entry(_ id: UUID) -> Entry? { data.entries.first { $0.id == id } }

    func name(_ id: String) -> String { id == Self.me ? "You" : friend(id)?.first ?? "Someone" }
    func fullName(_ id: String) -> String { id == Self.me ? data.profile.name : friend(id)?.name ?? "Someone" }
    /// "you" inside a sentence.
    func object(_ id: String) -> String { id == Self.me ? "you" : name(id) }

    var friends: [Friend] { data.friends.filter { $0.isFriend && !$0.blocked } }
    var blocked: [Friend] { data.friends.filter(\.blocked) }
    /// Blocking someone hides the groups you share with them.
    var groups: [Group] {
        let hidden = Set(blocked.map(\.id))
        return data.groups.filter { hidden.isDisjoint(with: $0.members) }
    }

    /// Entries of a group, or of the expenses outside groups when `group` is nil.
    func entries(in group: String?, deleted: Bool = false) -> [Entry] {
        data.entries.filter { $0.group == group && $0.isDeleted == deleted }.sorted { ($0.date, $0.addedAt) > ($1.date, $1.addedAt) }
    }

    func currencies(in group: String?) -> [String] {
        let used = Set(entries(in: group).map(\.currency))
        let first = self.group(group)?.currency ?? home
        return used.isEmpty ? [first] : used.sorted { ($0 == first ? 0 : 1, $0) < ($1 == first ? 0 : 1, $1) }
    }

    func ledger(_ group: String?, _ currency: String) -> Ledger {
        let entries = entries(in: group).filter { $0.currency == currency }
        let members = self.group(group)?.members ?? []
        let others = Set(entries.flatMap(\.people)).subtracting(members).sorted()
        return Ledger(entries: entries, people: members + others)
    }

    func routes(_ group: String?, _ currency: String) -> [Ledger.Route] {
        let ledger = ledger(group, currency)
        return self.group(group)?.simplify == true ? ledger.fewestRoutes : ledger.originalRoutes
    }

    func balance(of person: String = Store.me, in group: String?) -> Purse {
        purse(currencies(in: group).map { ($0, ledger(group, $0).totals(for: person).net) })
    }

    struct Place: Identifiable {
        let group: String?
        let currency: String
        /// Positive: they owe you.
        let amount: Int
        var id: String { (group ?? "none") + currency }
    }

    /// Where you and a friend owe each other: each shared group, and outside groups.
    func places(with friend: String) -> [Place] {
        let scopes: [String?] = groups.filter { $0.members.contains(friend) }.map(\.id) + [nil]
        return scopes.flatMap { scope in
            currencies(in: scope).compactMap { currency in
                let amount = routes(scope, currency).reduce(0) { sum, route in
                    if route.from == friend && route.to == Self.me { return sum + route.amount }
                    if route.from == Self.me && route.to == friend { return sum - route.amount }
                    return sum
                }
                return amount == 0 ? nil : Place(group: scope, currency: currency, amount: amount)
            }
        }
    }

    func balance(with friend: String) -> Purse { purse(places(with: friend).map { ($0.currency, $0.amount) }) }

    var overall: Purse {
        purse((groups.map { Optional($0.id) } + [nil]).flatMap { Array(balance(in: $0)) }.map { ($0.key, $0.value) })
    }

    private func purse(_ parts: [(String, Int)]) -> Purse {
        Dictionary(parts, uniquingKeysWith: +).filter { $0.value != 0 }
    }

    func place(_ group: String?) -> String { self.group(group)?.name ?? "outside groups" }

    var unread: Int { data.events.count { $0.unread } }

    // MARK: Entries

    private func log(_ kind: Event.Kind, _ text: String, entry: Entry? = nil, group: String? = nil) {
        data.events.append(Event(kind: kind, text: text, entry: entry?.id, group: entry?.group ?? group))
    }

    func add(_ entry: Entry) {
        data.entries.append(entry)
        if case let .payment(from, to) = entry.kind {
            log(.paid, from == Self.me ? "paid \(name(to)) \(Money.plain(entry.amount, entry.currency))"
                : "recorded \(Money.plain(entry.amount, entry.currency)) from \(name(from)) to \(object(to))", entry: entry)
        } else {
            log(.added, "added “\(entry.title)”", entry: entry)
        }
    }

    /// Removes something just added, as if it never happened.
    func forget(_ ids: [UUID]) {
        data.entries.removeAll { ids.contains($0.id) }
        data.events.removeAll { event in event.entry.map(ids.contains) ?? false }
    }

    /// Saves an edit and writes down what changed. Returns false when nothing did.
    @discardableResult func update(_ new: Entry) -> Bool {
        guard let index = data.entries.firstIndex(where: { $0.id == new.id }) else { return false }
        let old = data.entries[index]
        var lines: [String] = []
        if old.amount != new.amount || old.currency != new.currency {
            lines.append("Amount changed from \(Money.plain(old.amount, old.currency)) to \(Money.plain(new.amount, new.currency))")
        }
        if old.title != new.title { lines.append("Name changed from “\(old.title)” to “\(new.title)”") }
        if !Calendar.current.isDate(old.date, inSameDayAs: new.date) { lines.append("Date changed from \(old.date.day) to \(new.date.day)") }
        if old.category != new.category { lines.append("Category changed to \(Category.named(new.category).name)") }
        if case let .expense(oldPaid, oldShares) = old.kind, case let .expense(newPaid, newShares) = new.kind {
            if Set(oldPaid.keys) != Set(newPaid.keys) { lines.append("Paid by \(newPaid.keys.sorted().map(name).joined(separator: " and "))") }
            if Set(oldShares.keys) != Set(newShares.keys) { lines.append("Split between \(newShares.keys.sorted().map(name).joined(separator: ", "))") }
            else if oldShares != newShares && old.amount == new.amount { lines.append("Shares changed") }
        }
        if old.notes != new.notes { lines.append("Notes changed") }
        if old.receipt != new.receipt { lines.append(new.receipt ? "Receipt added" : "Receipt removed") }
        if old.repeats != new.repeats { lines.append(new.repeats == .never ? "No longer repeats" : "Repeats \(new.repeats.rawValue)") }
        if old.group != new.group { lines.append("Moved to \(place(new.group))") }
        guard !lines.isEmpty else { return false }
        var saved = new
        saved.history.append(Change(author: Self.me, lines: lines))
        data.entries[index] = saved
        let what = new.isPayment ? "a payment" : "“\(new.title)”"
        log(.edited, old.amount == new.amount ? "edited \(what)" : "changed \(what) from \(Money.plain(old.amount, old.currency)) to \(Money.plain(new.amount, new.currency))", entry: saved)
        return true
    }

    func restore(old: Entry) {
        guard let index = data.entries.firstIndex(where: { $0.id == old.id }) else { return }
        data.entries[index] = old
        if let last = data.events.lastIndex(where: { $0.entry == old.id }) { data.events.remove(at: last) }
    }

    func setDeleted(_ id: UUID, _ deleted: Bool) {
        guard let index = data.entries.firstIndex(where: { $0.id == id }) else { return }
        data.entries[index].deletedBy = deleted ? Self.me : nil
        let entry = data.entries[index]
        let what = entry.isPayment ? "a payment of \(Money.plain(entry.amount, entry.currency))" : "“\(entry.title)”"
        log(deleted ? .deleted : .restored, (deleted ? "deleted " : "restored ") + what, entry: entry)
    }

    func comment(_ id: UUID, _ text: String) {
        guard let index = data.entries.firstIndex(where: { $0.id == id }) else { return }
        data.entries[index].comments.append(Comment(author: Self.me, text: text))
        let entry = data.entries[index]
        log(.commented, "commented on “\(entry.title)”: “\(text)”", entry: entry)
    }

    /// Records one real payment. It may become several entries, one for each place the debt is in.
    @discardableResult func pay(from: String, to: String, amount: Int, currency: String, places: [Place], date: Date, notes: String) -> [UUID] {
        let owed = places.map { from == Self.me ? -$0.amount : $0.amount }
        return zip(places, Ledger.allocate(amount, owed: owed)).compactMap { place, part in
            guard part != 0 else { return nil }
            var entry = Entry(group: place.group, date: date, title: "Payment", amount: abs(part),
                              kind: part > 0 ? .payment(from: from, to: to) : .payment(from: to, to: from))
            entry.currency = currency
            entry.notes = notes
            add(entry)
            return entry.id
        }
    }

    /// A payment between the same people for the same amount in the last week.
    func duplicate(from: String, to: String, amount: Int, currency: String) -> Entry? {
        data.entries.last {
            !$0.isDeleted && $0.kind == .payment(from: from, to: to) && $0.amount == amount && $0.currency == currency
                && $0.date > Date.now.addingTimeInterval(-7 * 86_400)
        }
    }

    // MARK: Groups and friends

    func save(_ group: Group) {
        if let index = data.groups.firstIndex(where: { $0.id == group.id }) {
            data.groups[index] = group
        } else {
            data.groups.append(group)
            log(.created, "created the group “\(group.name)”", group: group.id)
        }
    }

    func addMembers(_ ids: [String], to group: String) {
        guard let index = data.groups.firstIndex(where: { $0.id == group }) else { return }
        for id in ids where !data.groups[index].members.contains(id) {
            data.groups[index].members.append(id)
            log(.joined, "added \(name(id)) to “\(data.groups[index].name)”", group: group)
        }
    }

    func removeMember(_ id: String, from group: String) {
        guard let index = data.groups.firstIndex(where: { $0.id == group }) else { return }
        data.groups[index].members.removeAll { $0 == id }
        // A percentage split no longer adds up to 100% without them.
        if let part = data.groups[index].defaultSplit?.values.removeValue(forKey: id), part > 0, data.groups[index].defaultSplit?.mode == .percent { data.groups[index].defaultSplit = nil }
        log(.left, "removed \(name(id)) from “\(data.groups[index].name)”", group: group)
    }

    func removeGroup(_ id: String, leaving: Bool) {
        guard let group = group(id) else { return }
        data.groups.removeAll { $0.id == id }
        if !leaving { data.entries.removeAll { $0.group == id } }
        data.events.removeAll { $0.group == id }
        data.events.append(Event(kind: .left, text: (leaving ? "left" : "deleted") + " the group “\(group.name)”"))
    }

    @discardableResult func addFriend(name: String, email: String, joined: Bool = false) -> Friend {
        if let index = data.friends.firstIndex(where: { $0.email.lowercased() == email.lowercased() }) {
            data.friends[index].isFriend = true
            return data.friends[index]
        }
        let friend = Friend(id: "f" + UUID().uuidString.prefix(6).lowercased(), name: name, email: email, joined: joined)
        data.friends.append(friend)
        log(.joined, "added \(friend.first) as a friend")
        return friend
    }

    func change(friend id: String, _ edit: (inout Friend) -> Void) {
        if let index = data.friends.firstIndex(where: { $0.id == id }) { edit(&data.friends[index]) }
    }

    // MARK: Account

    func markRead() {
        guard unread > 0 else { return }
        for index in data.events.indices { data.events[index].unread = false }
    }

    func subscribe(yearly: Bool) {
        data.plan = Plan(yearly: yearly, renews: Calendar.current.date(byAdding: yearly ? .year : .month, value: 1, to: .now) ?? .now)
    }

    func remindSent(to friend: String) { log(.reminder, "sent \(name(friend)) a reminder") }

    /// Starts a fresh account after sign-up, keeping nothing from the sample.
    func start(_ profile: Profile) {
        var fresh = AppData()
        fresh.profile = profile
        fresh.signedIn = true
        fresh.purchases = AppData.sample().purchases
        data = fresh
    }

    func reset() { data = .sample(signedIn: true); locked = false }
}
