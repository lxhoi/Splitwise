import SwiftUI
import TripLedger

struct ActivityView: View {
    @State private var all = false
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        let events = store.data.events.filter { event in event.group == nil || store.groups.contains { $0.id == event.group } }.sorted { $0.date > $1.date }
        Screen(title: "Activity", field: .mist, root: true) {
            SheetLead()
            VStack(alignment: .leading, spacing: 0) {
                purchases
                if events.isEmpty {
                    SectionTitle("Recent activity")
                    EmptyState(art: "bell", title: "Nothing yet", text: "Expenses, payments and comments show up here.") { EmptyView() }
                } else {
                    let shown = events.prefix(all ? events.count : 10)
                    let periods = shown.map { period($0.date) }.reduce(into: [String]()) { if $0.last != $1 { $0.append($1) } }
                    ForEach(periods, id: \.self) { name in
                        HStack {
                            SectionTitle(name)
                            Spacer()
                            if name == periods.first && store.unread > 0 { Button("Mark all read") { withAnimation { store.markRead() } }.buttonStyle(.textLink).padding(.top, 8) }
                        }
                        Card { ForEach(shown.filter { period($0.date) == name }) { row($0) } }
                    }
                    if events.count > 10 && !all { Button("Show all \(events.count)") { withAnimation { all = true } }.buttonStyle(.quiet).padding(.top, 12) }
                }
            }
            .padding(.horizontal, 20).sheetTop()
        } trailing: {
            IconButton("magnifyingglass", "Search") { router.show(.search) }
        }
    }

    private func period(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "Today" }
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: .now)).day ?? 0
        return days < 7 ? "Last 7 days" : date.month
    }

    @ViewBuilder private var purchases: some View {
        SectionTitle("Card purchases")
        if store.data.bank == nil {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Text("Split a card purchase without typing it").font(.heading).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Art("bank", size: 104)
                }
                Text("Connect a card or bank account. New purchases appear here, and you choose which to split.").font(.small)
                Button("Connect an account") { router.show(.bank) }.buttonStyle(.main)
            }
            .padding(20).background(Color.mist, in: .rect(cornerRadius: 28))
        } else {
            let open = store.data.purchases.filter { !$0.added }
            Card {
                if open.isEmpty { Text("No new purchases from \(store.data.bank ?? "").").foregroundStyle(Color.muted).padding(16) }
                ForEach(open) { purchase in
                    Button { router.show(.purchase(purchase.id)) } label: {
                        HStack(spacing: 12) {
                            CategoryIcon(id: purchase.category)
                            VStack(alignment: .leading, spacing: 2) { Text(purchase.title).font(.strong); Text(purchase.date.day).font(.small).foregroundStyle(Color.muted) }
                            Spacer()
                            Text(Money.plain(purchase.amount)).font(.face(16, .medium)).monospacedDigit()
                            Image(systemName: "plus.circle").font(.system(size: 18, weight: .medium)).foregroundStyle(Color.brand)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                    }
                    .buttonStyle(.row).accessibilityHint("Split this purchase")
                }
            }
        }
    }

    private func row(_ event: Event) -> some View {
        let entry = event.entry.flatMap(store.entry)
        return Button { open(event) } label: {
            HStack(alignment: .top, spacing: 12) {
                Avatar(id: event.actor, size: 44).overlay(alignment: .bottomTrailing) {
                    Image(systemName: icon(event.kind)).font(.system(size: 9, weight: .bold)).foregroundStyle(.white).frame(width: 18, height: 18).background(Color.ink, in: .circle).offset(x: 5, y: 4)
                }
                VStack(alignment: .leading, spacing: 2) {
                    (Text(store.name(event.actor)).font(.strong) + Text(" " + event.text).font(.text)).fixedSize(horizontal: false, vertical: true)
                    Text((event.group.map { store.place($0) + ", " } ?? "") + event.date.ago).font(.small).foregroundStyle(Color.muted)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 4)
                if let entry, [.added, .edited, .deleted, .restored, .paid].contains(event.kind) {
                    let change = entry.change(for: Store.me)
                    Text(change == 0 ? "" : Money.signed(change, entry.currency)).font(.face(15, .semibold)).monospacedDigit().foregroundStyle(entry.isDeleted ? Color.muted : .balance(change)).strikethrough(entry.isDeleted)
                }
                if event.unread { Circle().fill(Color.owe).frame(width: 8, height: 8).padding(.top, 8).accessibilityLabel("New") }
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
        }
        .buttonStyle(.row).background(event.unread ? Color.pressed : .clear, in: .rect)
    }

    private func open(_ event: Event) {
        if let index = store.data.events.firstIndex(where: { $0.id == event.id }), store.data.events[index].unread { store.data.events[index].unread = false }
        if let id = event.entry, store.entry(id) != nil { router.push(.entry(id)) } else if let group = event.group { router.push(.group(group)) }
    }

    private func icon(_ kind: Event.Kind) -> String {
        switch kind {
        case .added: "plus"
        case .edited: "pencil"
        case .deleted: "trash"
        case .restored: "arrow.uturn.backward"
        case .paid: "arrow.left.arrow.right"
        case .commented: "text.bubble"
        case .joined: "person.badge.plus"
        case .left: "rectangle.portrait.and.arrow.right"
        case .created: "sparkles"
        case .reminder: "bell"
        }
    }
}

/// Connect a bank. Included in Pro, and simulated.
struct BankView: View {
    @State private var step = 0
    @State private var bank = ""
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        switch step {
        case 0:
            Panel(title: "Connect an account") {
                Banner(art: "bank")
                Text("What to expect").font(.heading)
                Card(padded: true) {
                    VStack(alignment: .leading, spacing: 18) {
                        point("arrow.down.circle", "Purchases come in by themselves", "New ones arrive once or twice a day.")
                        point("hand.tap", "You choose what to split", "Nothing is shared until you add it.")
                        point("lock", "Read only", "The app can see purchases. It can’t move money.")
                    }
                }
            } bottom: {
                Dock { Button(store.isPro ? "Continue" : "Continue with Pro") { if store.isPro { step = 1 } else { router.show(.pro("Card purchases")) } }.buttonStyle(.main) }
            }
        case 1:
            Panel(title: "Choose a bank", back: { step = 0 }) {
                Card { ForEach(["Northwind Bank", "Lakeside Credit Union", "Contoso Card"], id: \.self) { name in NavRow(icon: "building.columns", title: name) { bank = name; step = 2 } } }
                Callout(icon: "info.circle", text: "These banks are invented. Never type real bank details in a prototype.")
            }
        default:
            Panel(title: bank, back: { step = 1 }) {
                Text("Allow access to purchases?").font(.heading)
                Text("Name, amount and date of each card purchase from the last 30 days.").foregroundStyle(Color.muted)
            } bottom: {
                Dock {
                    Button("Allow") { store.data.bank = bank; router.close(); router.say("\(bank) connected") }.buttonStyle(.main)
                    Button("Not now") { router.close() }.buttonStyle(.quiet)
                }
            }
        }
    }
    private func point(_ icon: String, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon).font(.system(size: 20, weight: .semibold)).foregroundStyle(Color.brand).frame(width: 28)
            VStack(alignment: .leading, spacing: 2) { Text(title).font(.strong); Text(text).font(.small).foregroundStyle(Color.muted) }
        }
    }
}

/// Turns a card purchase into an expense with someone.
struct PurchaseView: View {
    let id: UUID
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        Panel(title: "Split purchase") {
            if let purchase = store.data.purchases.first(where: { $0.id == id }) {
                HStack(spacing: 12) {
                    CategoryIcon(id: purchase.category, size: 48)
                    VStack(alignment: .leading, spacing: 2) { Text(purchase.title).font(.heading); Text(purchase.date.day).font(.small).foregroundStyle(Color.muted) }
                    Spacer()
                    Text(Money.plain(purchase.amount)).font(.heading).monospacedDigit()
                }
                .padding(16).cardShape()
                Text("Split equally with").font(.face(18, .bold))
                Card {
                    ForEach(store.groups.filter { $0.members.count > 1 }) { group in
                        Button { add(purchase, group.id, group.members) } label: { HStack(spacing: 12) { GroupIcon(group: group, size: 40); Text(group.name).font(.face(16, .medium)); Spacer() }.padding(.horizontal, 16).padding(.vertical, 8) }.buttonStyle(.row)
                    }
                    ForEach(store.friends) { friend in
                        Button { add(purchase, nil, [Store.me, friend.id]) } label: { HStack(spacing: 12) { Avatar(id: friend.id); Text(friend.name).font(.face(16, .medium)); Spacer() }.padding(.horizontal, 16).padding(.vertical, 8) }.buttonStyle(.row)
                    }
                }
            }
        }
    }

    private func add(_ purchase: Purchase, _ group: String?, _ people: [String]) {
        var entry = Entry(group: group, date: purchase.date, title: purchase.title, category: purchase.category, amount: purchase.amount,
                          kind: .expense(paid: [Store.me: purchase.amount], shares: Ledger.equalShares(of: purchase.amount, among: people)))
        entry.split = .equal(people)
        store.add(entry)
        mark(true)
        router.close()
        router.say("Added to \(group == nil ? "your balance with \(store.name(people[1]))" : store.place(group))") { store.forget([entry.id]); mark(false) }
    }
    private func mark(_ added: Bool) {
        if let index = store.data.purchases.firstIndex(where: { $0.id == id }) { store.data.purchases[index].added = added }
    }
}
