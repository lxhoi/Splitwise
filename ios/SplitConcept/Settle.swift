import SwiftUI
import TripLedger

/// Who to pay. In a group it also shows how many payments simplifying saves.
struct SettleView: View {
    let group: String?
    let friend: String?
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    var body: some View {
        if let friend {
            PayView(from: direction(friend).0, to: direction(friend).1, group: nil, store: store)
        } else {
            Panel(title: "Settle up") {
                if let group, let details = store.group(group) { inGroup(details) } else { everyone }
                Callout(icon: "info.circle", text: "The app keeps a record. It does not move money.")
            }
        }
    }

    private func direction(_ friend: String) -> (String, String) {
        let sum = store.places(with: friend).reduce(0) { $0 + Money.convert($1.amount, from: $1.currency, to: "USD") }
        return sum > 0 ? (friend, Store.me) : (Store.me, friend)
    }

    @ViewBuilder private func inGroup(_ group: Group) -> some View {
        let currencies = store.currencies(in: group.id)
        let routes = currencies.flatMap { code in store.routes(group.id, code).map { (code, $0) } }
        let mine = routes.filter { $0.1.from == Store.me || $0.1.to == Store.me }
        let others = routes.filter { $0.1.from != Store.me && $0.1.to != Store.me }
        if routes.isEmpty {
            EmptyState(icon: "checkmark.circle", title: "Everyone is settled up", text: "Nobody owes anything in \(group.name).") { EmptyView() }
        } else {
            if mine.isEmpty { Callout(icon: "checkmark.circle", text: "You are settled up here.", color: .owed) }
            list("Your payments", mine, group.id)
            ForEach(currencies, id: \.self) { code in DebtSum(group: group, currency: code) }
            list("Between others", others, group.id)
            let ledger = store.ledger(group.id, currencies[0])
            let before = ledger.originalRoutes, after = ledger.fewestRoutes
            VStack(alignment: .leading, spacing: 12) {
                RouteMap(people: group.members, before: before, after: group.simplify ? after : before).frame(height: 170)
                ToggleRow(title: "Fewest payments", detail: before.count == after.count ? "This group already needs only \(after.count)." : "\(after.count) payments instead of \(before.count). Everyone’s total stays the same.", on: Binding { group.simplify } set: { on in
                    var changed = group; changed.simplify = on; withAnimation { store.save(changed) }
                })
                .padding(.horizontal, -16)
                Button("How this works") { router.show(.explain) }.buttonStyle(.textLink)
            }
            .padding(16).cardShape()
        }
    }

    @ViewBuilder private func list(_ title: String, _ routes: [(String, Ledger.Route)], _ group: String) -> some View {
        if !routes.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text(title).font(.face(14, .semibold)).foregroundStyle(Color.muted)
                Card {
                    ForEach(routes, id: \.1) { code, route in
                        Button { router.show(.pay(from: route.from, to: route.to, group: group)) } label: {
                            HStack(spacing: 12) {
                                Avatar(id: route.from == Store.me ? route.to : route.from)
                                Text(route.from == Store.me ? "You pay \(store.name(route.to))" : "\(store.name(route.from)) pays \(store.object(route.to))").font(.face(16, .medium))
                                Spacer(minLength: 8)
                                Text(route.from == Store.me ? Money.signed(-route.amount, code) : route.to == Store.me ? Money.signed(route.amount, code) : Money.plain(route.amount, code)).font(.strong).monospacedDigit()
                                    .foregroundStyle(route.from == Store.me ? Color.owe : route.to == Store.me ? .owed : .ink)
                                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.muted)
                            }
                            .padding(.horizontal, 16).frame(minHeight: 60)
                        }
                        .buttonStyle(.row)
                    }
                }
            }
        }
    }

    @ViewBuilder private var everyone: some View {
        let open = store.friends.filter { !store.balance(with: $0.id).isEmpty }
        if open.isEmpty {
            EmptyState(icon: "checkmark.circle", title: "You are all settled up", text: "Nobody owes you, and you owe nobody.") { EmptyView() }
        } else {
            Text("Choose a person. One payment covers every group you share.").foregroundStyle(Color.muted)
            Card {
                ForEach(open) { friend in
                    Button { router.show(.settle(group: nil, friend: friend.id)) } label: {
                        HStack(spacing: 12) {
                            Avatar(id: friend.id)
                            Text(friend.name).font(.face(16, .medium))
                            Spacer()
                            BalanceLabel(purse: store.balance(with: friend.id))
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                    }
                    .buttonStyle(.row)
                }
            }
        }
    }
}

/// Your own debts, added up to the combined amount you pay or get. Each one opens to the expenses behind it.
/// Hidden when debts are not combined, because then every payment already is one debt.
struct DebtSum: View {
    let group: Group
    let currency: String
    @State private var open: String?
    @Environment(Store.self) private var store

    var body: some View {
        let ledger = store.ledger(group.id, currency)
        let original = mine(ledger.originalRoutes), payments = mine(ledger.fewestRoutes)
        let debts = original.map { (person: $0.from == Store.me ? $0.to : $0.from, amount: $0.from == Store.me ? -$0.amount : $0.amount) }.sorted { abs($0.amount) > abs($1.amount) }
        let total = debts.reduce(0) { $0 + $1.amount }
        if group.simplify, total != 0, Set(original) != Set(payments) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Why \(Money.plain(total, currency))?").font(.face(14, .semibold)).foregroundStyle(Color.muted)
                Card {
                    ForEach(debts, id: \.person) { person, amount in
                        row(person, amount)
                        if open == person { trail(ledger.trail(for: Store.me, with: person)) }
                    }
                    Rule()
                    AmountLine(label: total < 0 ? "You owe in total" : "You get back in total", value: Money.signed(total, currency), color: .balance(total), strong: true).padding(16)
                }
                Text(result(payments, debts.count)).font(.small).foregroundStyle(Color.muted).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func mine(_ routes: [Ledger.Route]) -> [Ledger.Route] { routes.filter { $0.from == Store.me || $0.to == Store.me } }

    private func result(_ payments: [Ledger.Route], _ count: Int) -> String {
        let debts = count == 1 ? "this debt" : count == 2 ? "both debts" : "all \(count) debts"
        guard let first = payments.first else { return "" }
        if payments.count > 1 { return "These \(payments.count) payments settle \(debts)." }
        let amount = Money.plain(first.amount, currency)
        return first.from == Store.me ? "Paying \(store.object(first.to)) \(amount) settles \(debts)." : "When \(store.name(first.from)) pays you \(amount), \(debts) \(count > 1 ? "are" : "is") settled."
    }

    private func row(_ person: String, _ amount: Int) -> some View {
        Button { withAnimation(.snappy(duration: 0.2)) { open = open == person ? nil : person } } label: {
            HStack(spacing: 12) {
                Avatar(id: person)
                Text(amount < 0 ? "You owe \(store.name(person))" : "\(store.name(person)) owes you").font(.face(16, .medium))
                Spacer(minLength: 8)
                Text(Money.signed(amount, currency)).font(.strong).monospacedDigit().foregroundStyle(Color.balance(amount))
                Image(systemName: open == person ? "chevron.up" : "chevron.down").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.muted)
            }
            .padding(.horizontal, 16).frame(minHeight: 60)
        }
        .buttonStyle(.row).accessibilityValue(open == person ? "Open" : "Closed").accessibilityHint("Shows the expenses behind this amount")
    }

    private func trail(_ items: [(entry: Entry, change: Int)]) -> some View {
        VStack(spacing: 10) {
            ForEach(items, id: \.entry.id) { entry, change in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(entry.isPayment ? "Payment" : entry.title)
                    Text(entry.date.day).foregroundStyle(Color.muted)
                    Spacer(minLength: 8)
                    Text(Money.signed(change, currency)).monospacedDigit()
                }
                .font(.small).accessibilityElement(children: .combine)
            }
        }
        .padding(.leading, 68).padding(.trailing, 16).padding(.bottom, 14)
    }
}

/// People around a circle, with an arrow for each payment. Faint arrows are the ones simplifying removes.
struct RouteMap: View {
    let people: [String]
    let before: [Ledger.Route]
    let after: [Ledger.Route]
    @Environment(Store.self) private var store

    var body: some View {
        GeometryReader { box in
            let center = CGPoint(x: box.size.width / 2, y: box.size.height / 2)
            let point = { (person: String) -> CGPoint in
                let index = people.firstIndex(of: person) ?? 0
                let angle = Double(index) / Double(max(people.count, 1)) * 2 * .pi - .pi / 2
                return CGPoint(x: center.x + cos(angle) * box.size.width * 0.34, y: center.y + sin(angle) * (box.size.height / 2 - 26))
            }
            ZStack {
                ForEach(before.filter { !after.contains($0) }, id: \.self) { route in
                    Arrow(from: point(route.from), to: point(route.to)).stroke(Color.muted.opacity(0.4), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                }
                ForEach(after, id: \.self) { route in
                    Arrow(from: point(route.from), to: point(route.to)).stroke(Color.brand, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                }
                ForEach(people, id: \.self) { person in
                    VStack(spacing: 2) { Avatar(id: person, size: 34); Text(store.name(person)).font(.caption13).padding(.horizontal, 3).background(Color.card.opacity(0.85)) }.position(point(person))
                }
            }
        }
        .accessibilityElement(children: .ignore).accessibilityLabel("\(after.count) payments")
    }

    private struct Arrow: Shape {
        let from: CGPoint, to: CGPoint
        func path(in rect: CGRect) -> Path {
            let dx = to.x - from.x, dy = to.y - from.y, length = max(hypot(dx, dy), 1)
            let gap: CGFloat = min(30, length / 3)
            let start = CGPoint(x: from.x + dx / length * gap, y: from.y + dy / length * gap)
            let end = CGPoint(x: to.x - dx / length * gap, y: to.y - dy / length * gap)
            let angle = atan2(dy, dx)
            return Path { path in
                path.move(to: start); path.addLine(to: end)
                path.move(to: CGPoint(x: end.x - 9 * cos(angle - 0.5), y: end.y - 9 * sin(angle - 0.5)))
                path.addLine(to: end)
                path.addLine(to: CGPoint(x: end.x - 9 * cos(angle + 0.5), y: end.y - 9 * sin(angle + 0.5)))
            }
        }
    }
}

/// Records a payment that already happened.
struct PayView: View {
    @State private var from: String
    @State private var to: String
    let group: String?
    @State private var amount: String
    @State private var currency: String
    /// Also settle what the two owe each other elsewhere.
    @State private var everywhere: Bool
    @State private var date = Date.now
    @State private var notes = ""
    @State private var step = 0
    @State private var tried = false
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    init(from: String, to: String, group: String?, store: Store) {
        _from = State(initialValue: from)
        _to = State(initialValue: to)
        self.group = group
        let friend = from == Store.me ? to : from
        let places = store.places(with: friend).filter { group == nil || $0.group == group }
        let code = places.max { abs($0.amount) < abs($1.amount) }?.currency ?? store.group(group)?.currency ?? store.home
        _currency = State(initialValue: code)
        _everywhere = State(initialValue: group == nil)
        let mine = from == Store.me || to == Store.me
        let sum = mine ? abs(places.filter { $0.currency == code }.reduce(0) { $0 + $1.amount })
            : store.routes(group, code).first { $0.from == from && $0.to == to }?.amount ?? 0
        _amount = State(initialValue: sum == 0 ? "" : Money.editable(sum, code))
    }

    private var mine: Bool { from == Store.me || to == Store.me }
    private var friend: String { from == Store.me ? to : from }
    private var cents: Int? { Money.cents(from: amount, currency) }

    private var allPlaces: [Store.Place] {
        if !mine {
            let owed = store.routes(group, currency).reduce(0) { $0 + ($1.from == from && $1.to == to ? $1.amount : 0) }
            return [.init(group: group, currency: currency, amount: owed)]
        }
        return store.places(with: friend).filter { $0.currency == currency }
    }
    private var elsewhere: [Store.Place] { group == nil || !mine ? [] : allPlaces.filter { $0.group != group } }
    private var places: [Store.Place] {
        let chosen = everywhere ? allPlaces : allPlaces.filter { $0.group == group }
        return chosen.isEmpty ? [.init(group: group, currency: currency, amount: 0)] : chosen
    }
    /// What the payer owes now. Negative when the receiver owes them.
    private var owed: Int { places.reduce(0) { $0 + (from == Store.me ? -$1.amount : $1.amount) } }

    var body: some View {
        if step == 1 { DateStep(date: $date) { step = 0 } } else if step == 2 { NotesStep(text: $notes) { step = 0 } } else { main }
    }

    private var main: some View {
        Panel(title: "Record a payment") {
            VStack(spacing: 12) {
                HStack(spacing: 14) {
                    Avatar(id: from, size: 56)
                    Image(systemName: "arrow.right").font(.system(size: 20, weight: .bold))
                    Avatar(id: to, size: 56)
                }
                .frame(maxWidth: .infinity)
                .overlay(alignment: .trailing) {
                    IconButton("arrow.left.arrow.right", "Switch direction") { withAnimation(.snappy) { swap(&from, &to) } }.foregroundStyle(Color.brand).background(Color.pressed, in: .circle)
                }
                Text("\(store.name(from)) paid \(store.object(to))").font(.heading)
                HStack(spacing: 6) {
                    Text(Currency.named(currency).symbol).font(.face(32, .bold)).foregroundStyle(Color.muted)
                    TextField("", text: $amount, prompt: amount.isEmpty ? Text(Currency.named(currency).zero).foregroundStyle(Color.muted.opacity(0.6)) : nil).textFieldStyle(.plain).font(.face(44, .bold)).amountKeyboard()
                        .fixedSize(horizontal: true, vertical: false).frame(minWidth: 44).accessibilityLabel("Amount")
                }
                if tried && cents == nil { ErrorLine("Enter a number above zero, like 48.50.") }
                if owed > 1 {
                    HStack(spacing: 8) {
                        Chip(title: "Full \(Money.short(owed, currency))", selected: cents == owed) { amount = Money.editable(owed, currency) }
                        Chip(title: "Half \(Money.short(owed / 2, currency))", selected: cents == owed / 2) { amount = Money.editable(owed / 2, currency) }
                    }
                }
                let codes = Set(store.places(with: friend).filter { group == nil || $0.group == group }.map(\.currency)).union([currency]).sorted()
                if mine && codes.count > 1 {
                    HStack(spacing: 8) { ForEach(codes, id: \.self) { code in Chip(title: code, selected: code == currency) { currency = code; amount = Money.editable(abs(owed), code) } } }
                }
            }
            .frame(maxWidth: .infinity).padding(16).cardShape()

            if mine && !(places.count == 1 && places[0].amount == 0) || !elsewhere.isEmpty {
                Card {
                    ForEach(places.filter { $0.amount != 0 }) { place in
                        AmountLine(label: store.group(place.group)?.name ?? "Outside groups", value: Money.signed(place.amount, currency), color: .balance(place.amount)).padding(.horizontal, 16).padding(.vertical, 12)
                    }
                    if !elsewhere.isEmpty {
                        let sum = elsewhere.reduce(0) { $0 + $1.amount }
                        ToggleRow(title: "Include other places", detail: "\(sum > 0 ? "\(store.name(friend)) owes you" : "You owe") \(Money.plain(sum, currency)) elsewhere", on: Binding { everywhere } set: { on in
                            everywhere = on; amount = Money.editable(abs(owed), currency)
                        })
                    }
                    Rule()
                    let left = owed - (cents ?? 0)
                    AmountLine(label: left < 0 ? "\(store.name(to)) will owe \(store.object(from))" : "Left after this", value: Money.plain(left, currency), color: left == 0 ? .owed : .ink, strong: true).padding(16)
                }
                if places.filter({ $0.amount != 0 }).count > 1, let cents, cents == owed {
                    Callout(icon: "checkmark.circle", text: "One payment settles \(places.count == 2 ? "both places" : "all \(places.count) places").", color: .owed)
                }
            }
            if let details = store.group(group), places.allSatisfy({ $0.group == group }), store.routes(group, currency).contains(where: { $0.from == from && $0.to == to && mine }) {
                DebtSum(group: details, currency: currency)
            }
            Card {
                NavRow(icon: "calendar", title: "Date", value: Calendar.current.isDateInToday(date) ? "Today" : date.day) { step = 1 }
                Rule()
                NavRow(icon: "note.text", title: "Notes", value: notes.isEmpty ? "None" : notes) { step = 2 }
            }
        } bottom: {
            Dock {
                VStack(spacing: 10) {
                    Text("This only records a payment. No money moves.").font(.small).foregroundStyle(Color.muted).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                    Button(cents.map { "Record \(Money.plain($0, currency))" } ?? "Record payment", action: check).buttonStyle(.settle)
                }
            }
        }
    }

    private func check() {
        tried = true
        guard let cents else { return }
        if let same = store.duplicate(from: from, to: to, amount: cents, currency: currency) {
            router.dialog = Dialog(title: "Record it again?", message: "\(store.name(same.addedBy)) already recorded \(Money.plain(cents, currency)) from \(store.object(from)) to \(store.object(to)) on \(same.date.day).",
                                   confirm: "Record another payment", cancel: "Don’t record") { save(cents) }
        } else {
            save(cents)
        }
    }

    private func save(_ cents: Int) {
        let ids = store.pay(from: from, to: to, amount: cents, currency: currency, places: places, date: date, notes: notes)
        router.replace(with: .paid(ids))
    }
}

/// Says what was recorded and what is still open between the two.
struct PaidView: View {
    let ids: [UUID]
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    var body: some View {
        let entries = ids.compactMap(store.entry)
        Panel(title: "Payment recorded") {
            // A payment can cover a place where the debt ran the other way, so the direction comes from the sum.
            if let first = entries.first, case let .payment(a, b) = first.kind {
                let sum = entries.reduce(0) { $0 + ($1.kind == .payment(from: a, to: b) ? $1.amount : -$1.amount) }
                let from = sum < 0 ? b : a, to = sum < 0 ? a : b
                VStack(alignment: .leading, spacing: 16) {
                    Image(systemName: "checkmark").font(.system(size: 26, weight: .bold)).foregroundStyle(Color.ink)
                        .frame(width: 60, height: 60).background(Color.mint, in: .circle).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 0) {
                        Text("\(store.name(from)) paid \(store.object(to))").font(.heading)
                        BigAmount(Money.plain(sum, first.currency), size: 52)
                    }
                    Text(store.data.offline ? "Saved on this phone. Waiting to sync." : "\(first.date.day). A record only, no money was moved.").font(.small).foregroundStyle(.white.opacity(0.92))
                }
                .foregroundStyle(.white).padding(20).frame(maxWidth: .infinity, alignment: .leading).background(Color.brand, in: .rect(cornerRadius: 16))
                if from == Store.me || to == Store.me { left(with: from == Store.me ? to : from) }
                if entries.count > 1 {
                    Text("Where it counts").font(.face(14, .semibold)).foregroundStyle(Color.muted)
                    Card(padded: true) {
                        VStack(spacing: 12) {
                            ForEach(entries) { entry in
                                let change = entry.change(for: Store.me)
                                AmountLine(label: store.group(entry.group)?.name ?? "Outside groups", value: Money.signed(change, entry.currency), color: .balance(change))
                            }
                        }
                    }
                }
            }
        } bottom: {
            Dock {
                Button("Done") { router.close() }.buttonStyle(.main)
                Button("Undo") { store.forget(ids); router.close(); router.say("Payment removed", icon: "arrow.uturn.backward") }.buttonStyle(.quiet)
            }
        }
    }

    @ViewBuilder private func left(with friend: String) -> some View {
        let purse = store.balance(with: friend)
        if purse.isEmpty {
            Callout(icon: "checkmark.circle", text: "You and \(store.name(friend)) are settled up everywhere.", color: .owed)
        } else {
            Card(padded: true) {
                VStack(spacing: 12) {
                    ForEach(purse.bySize, id: \.key) { code, amount in
                        AmountLine(label: amount < 0 ? "You still owe \(store.name(friend))" : "\(store.name(friend)) still owes you", value: Money.plain(amount, code), color: .balance(amount), strong: true)
                    }
                }
            }
        }
    }
}

struct EditPaymentView: View {
    let entry: Entry
    @State private var amount: String
    @State private var date: Date
    @State private var notes: String
    @State private var step = 0
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    init(entry: Entry) {
        self.entry = entry
        _amount = State(initialValue: Money.editable(entry.amount, entry.currency))
        _date = State(initialValue: entry.date)
        _notes = State(initialValue: entry.notes)
    }

    var body: some View {
        if step == 1 { DateStep(date: $date) { step = 0 } } else if step == 2 { NotesStep(text: $notes) { step = 0 } } else {
            Panel(title: "Edit payment") {
                Field(label: "Amount in \(entry.currency)", text: $amount, error: Money.cents(from: amount, entry.currency) == nil ? "Enter a number above zero, like 48.50." : nil).amountKeyboard()
                Card {
                    NavRow(icon: "calendar", title: "Date", value: date.day) { step = 1 }
                    Rule()
                    NavRow(icon: "note.text", title: "Notes", value: notes.isEmpty ? "None" : notes) { step = 2 }
                }
            } bottom: {
                Dock {
                    Button("Save changes") {
                        guard let cents = Money.cents(from: amount, entry.currency) else { return }
                        var new = entry
                        new.amount = cents; new.date = date; new.notes = notes
                        let changed = store.update(new)
                        router.close()
                        if changed { router.say("Changes saved") { store.restore(old: entry) } }
                    }
                    .buttonStyle(.main).disabled(Money.cents(from: amount, entry.currency) == nil)
                }
            }
        }
    }
}

struct ExplainView: View {
    var body: some View {
        Panel(title: "Fewest payments") {
            Text("Everyone pays or gets the same total. Only the number of payments changes.").font(.heading)
            Card(padded: true) {
                VStack(alignment: .leading, spacing: 14) {
                    step("1", "Add up what each person paid, minus their share.")
                    step("2", "The person who owes most pays the person who is owed most.")
                    step("3", "Repeat until everyone is at zero.")
                }
            }
            Callout(icon: "person.2", text: "You may be asked to pay someone you did not borrow from. Turn this off in Group info to keep every debt with the original person.")
        }
    }
    private func step(_ number: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(number).font(.strong).foregroundStyle(.white).frame(width: 26, height: 26).background(Color.brand, in: .circle)
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
    }
}
