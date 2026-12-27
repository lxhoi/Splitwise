import SwiftUI
import TripLedger

enum BalanceFilter: String, CaseIterable {
    case all = "All", open = "Open", youOwe = "You owe", owesYou = "You get back"
    func keeps(_ purse: Purse) -> Bool {
        switch self {
        case .all: true
        case .open: !purse.isEmpty
        case .youOwe: purse.values.contains { $0 < 0 }
        case .owesYou: purse.values.contains { $0 > 0 }
        }
    }
}

struct FilterChips: View {
    @Binding var filter: BalanceFilter
    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) { ForEach(BalanceFilter.allCases, id: \.self) { item in Chip(title: item.rawValue, selected: item == filter) { withAnimation(.snappy) { filter = item } } } }.padding(.horizontal, 20)
        }
        .scrollIndicators(.never)
    }
}

struct GroupsView: View {
    @State private var filter = BalanceFilter.all
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    var body: some View {
        Screen(title: "Groups", field: .mist, root: true) {
            OverallHeader()
            VStack(alignment: .leading, spacing: 16) {
                if store.groups.isEmpty {
                    EmptyState(art: "trip", compact: true, title: "Start your first group", text: "Use a group for a trip, a home or anything you share.") {
                        Button("Create group") { router.show(.createGroup) }.buttonStyle(.main)
                    }
                    .padding(.horizontal, 20)
                } else {
                    FilterChips(filter: $filter)
                    let shown = store.groups.filter { filter.keeps(store.balance(in: $0.id)) }
                    let loose = store.balance(in: nil)
                    VStack(spacing: 12) {
                        ForEach(shown) { group in GroupCard(group: group) }
                        if filter.keeps(loose) && !store.entries(in: nil).isEmpty { looseCard(loose) }
                        if shown.isEmpty && (loose.isEmpty || !filter.keeps(loose)) {
                            EmptyState(art: "search", title: "Nothing here", text: "No group matches “\(filter.rawValue)”.") {
                                Button("Clear filter") { filter = .all }.buttonStyle(.quiet)
                            }
                        }
                        Button { router.show(.createGroup) } label: { Label("Create group", systemImage: "plus") }.buttonStyle(.quiet)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .padding(.top, 20).sheetTop()
        } trailing: {
            IconButton("magnifyingglass", "Search") { router.show(.search) }
            IconButton("plus.rectangle.on.rectangle", "Create group") { router.show(.createGroup) }
        }
    }

    /// Friends you share expenses with one to one. Counts everyone in the total, also people you blocked.
    private func looseCard(_ purse: Purse) -> some View {
        let friends = store.data.friends.map { friend in (friend, store.places(with: friend.id).filter { $0.group == nil }) }.filter { !$0.1.isEmpty }
        return Card {
            CardHead(group: nil, title: "Outside groups", detail: friends.isEmpty ? "Shared one to one" : "With \(friends.count) \(friends.count == 1 ? "friend" : "friends")") {
                BalanceLabel(purse: purse, amountFirst: true)
            }
            ForEach(friends, id: \.0.id) { friend, places in
                CardRule()
                Button { router.push(.friend(friend.id)) } label: {
                    HStack(spacing: 10) {
                        Avatar(id: friend.id, size: 28)
                        Text(friend.name).lineLimit(1)
                        Spacer(minLength: 8)
                        Text(places.map { Money.signed($0.amount, $0.currency) }.joined(separator: ", ")).monospacedDigit().foregroundStyle(Color.balance(places[0].amount))
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.muted)
                    }
                    .font(.face(15, .medium)).padding(.horizontal, 16).frame(minHeight: 52)
                }
                .buttonStyle(.row)
            }
        }
    }
}

/// Overall balance with the one action that changes it.
struct OverallHeader: View {
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        let purse = store.overall
        let open = store.data.friends.filter { !store.balance(with: $0.id).isEmpty }.count
        let main = purse.main(home: store.home)
        let rest = purse.filter { $0.key != main }.sorted { $0.key < $1.key }
        BalanceHeader(label: purse.isEmpty ? "Overall" : purse.values.allSatisfy { $0 > 0 } ? "You get back" : purse.values.allSatisfy { $0 < 0 } ? "You owe" : "Overall",
                      purse: purse.filter { $0.key == main }, field: .mist, signed: Set(purse.values.map { $0 > 0 }).count > 1) {
            CutArt(name: "pizza", size: 150, people: max(open, 2), open: !purse.isEmpty).padding(.top, 2).padding(.trailing, -8)
        } below: {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(rest, id: \.key) { code, amount in Text("\(Money.signed(amount, code)) in \(Currency.named(code).name)") }
                if let sides = sides(purse) {
                    Text("You owe \(Money.plain(sides.owe, sides.code)), you get back \(Money.plain(sides.back, sides.code))")
                }
            }
            .font(.face(16, .medium)).monospacedDigit()
            if !purse.isEmpty { Button("Settle up") { router.show(.settle(group: nil, friend: nil)) }.buttonStyle(.settle) }
        }
    }

    /// Both directions behind the total. Nil when there is only one, or when they would not add up to it.
    private func sides(_ purse: Purse) -> (owe: Int, back: Int, code: String)? {
        let code = purse.main(home: store.home)
        let amounts = store.data.friends.map { store.balance(with: $0.id)[code] ?? 0 }
        let owe = -amounts.filter { $0 < 0 }.reduce(0, +), back = amounts.filter { $0 > 0 }.reduce(0, +)
        return owe > 0 && back > 0 && back - owe == purse[code] ?? 0 ? (owe, back, code) : nil
    }
}

private struct CardRule: View { var body: some View { Color.line.opacity(0.7).frame(height: 1).padding(.horizontal, 16) } }

/// Icon, name and one detail, with the balance level with the name.
private struct CardHead<Balance: View>: View {
    let group: Group?
    let title: String
    let detail: String
    @ViewBuilder var balance: Balance
    var body: some View {
        HStack(spacing: 12) {
            GroupIcon(group: group, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.face(17, .semibold)).lineLimit(1)
                Text(detail).font(.caption13).foregroundStyle(Color.muted).lineLimit(1)
            }
            Spacer(minLength: 8)
            balance.layoutPriority(1)
        }
        .padding(16)
    }
}

/// The card opens the group. The pill goes straight to your next step in it.
private struct GroupCard: View {
    let group: Group
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        let empty = store.entries(in: group.id).isEmpty
        let purse = store.balance(in: group.id)
        Button { router.push(.group(group.id)) } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(group.name).font(.face(24, .bold)).lineLimit(1).padding(.trailing, 130)
                Text(group.members.count == 1 ? "Only you" : "\(group.members.count) people").font(.small)
                Spacer(minLength: 8)
                if empty { Text("No expenses").font(.face(28, .bold)) } else if purse.isEmpty { Text("Settled up").font(.face(28, .bold)) }
                if !purse.isEmpty { Text(purse.count > 1 ? "Your balance" : purse.values.contains { $0 < 0 } ? "You owe" : "You get back").font(.face(15, .semibold)) }
                ForEach(purse.bySize, id: \.key) { code, amount in
                    BigAmount(purse.count == 1 ? Money.plain(amount, code) : Money.signed(amount, code), size: purse.count == 1 ? 44 : 26).padding(.trailing, 130)
                }
                AvatarStack(ids: group.members, size: 30).frame(height: 44).padding(.top, 6)
            }
            .padding(.horizontal, 20).padding(.top, 18).padding(.bottom, 14).frame(maxWidth: .infinity, minHeight: 194, alignment: .leading)
            .background(alignment: .topTrailing) {
                CutArt(name: group.kind.art, size: 156, people: group.members.count, open: !purse.isEmpty).offset(x: 6, y: -4)
            }
            .background(group.kind.field)
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottomTrailing) {
            if let step = next(empty: empty) { Button(step.title, action: step.action).buttonStyle(.pill).padding(.trailing, 14).padding(.bottom, 14) }
        }
        .clipShape(.rect(cornerRadius: 28))
    }

    /// The payment that would settle you here, or the first expense in a new group.
    private func next(empty: Bool) -> (title: String, action: () -> Void)? {
        if empty { return group.members.count == 1 ? nil : ("Add expense", { router.show(.addExpense(group: group.id, friend: nil)) }) }
        let routes = store.currencies(in: group.id).flatMap { store.routes(group.id, $0) }.filter { $0.from == Store.me || $0.to == Store.me }
        guard let first = routes.first else { return nil }
        if routes.count == 1 {
            return (first.from == Store.me ? "Pay \(store.name(first.to))" : "\(store.name(first.from)) pays you", { router.show(.pay(from: first.from, to: first.to, group: group.id)) })
        }
        return ("\(routes.count) payments", { router.show(.settle(group: group.id, friend: nil)) })
    }
}

struct GroupView: View {
    let id: String
    @State private var tab = 0
    @State private var currency: String?
    @State private var selected: UUID?
    @State private var showAll = false
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    var body: some View {
        if let group = store.group(id) {
            let entries = store.entries(in: id)
            let purse = store.balance(in: id)
            let settled = purse.isEmpty && !entries.isEmpty
            Screen(title: group.name, field: group.kind.field) {
                BalanceHeader(label: purse.count == 1 && purse.values.first ?? 0 < 0 ? "You owe" : purse.count == 1 ? "You get back" : "Your balance", purse: purse, field: group.kind.field, empty: entries.isEmpty ? "No expenses" : "Settled up", signed: purse.count > 1) {
                    CutArt(name: group.kind.art, size: 148, people: group.members.count, open: !purse.isEmpty).padding(.top, -8).padding(.trailing, -10)
                } below: {
                    if !purse.isEmpty { sum }
                    if !entries.isEmpty { line(entries) }
                }
                VStack(alignment: .leading, spacing: 0) {
                    actions.padding(.horizontal, 12)
                    if group.members.count == 1 { alone.padding(20) } else {
                        Segments(options: [(0, "Expenses"), (1, "Everyone")], selection: $tab).padding(.horizontal, 20).padding(.top, 16)
                        if tab == 0 { list(entries, settled: settled, group: group) } else { everyone(group) }
                    }
                }
                .padding(.top, 20).sheetTop()
            } trailing: {
                IconButton("info.circle", "Group info") { router.push(.groupInfo(id)) }
            } bottom: {
                Dock {
                    HStack(spacing: 12) {
                        if !purse.isEmpty || !store.currencies(in: id).allSatisfy({ store.routes(id, $0).isEmpty }) { Button("Settle up") { router.show(.settle(group: id, friend: nil)) }.buttonStyle(.settle) }
                        Button("Add expense") { router.show(.addExpense(group: id, friend: nil)) }.buttonStyle(.main)
                    }
                }
            }
        } else {
            Screen(title: "Group") { EmptyState(art: "empty", title: "This group is gone", text: "It was deleted, or you left it.") { EmptyView() }.padding(20) }
        }
    }

    /// The subtraction behind the balance, in the currency the line shows.
    private var sum: some View {
        let code = currency ?? store.currencies(in: id)[0]
        let totals = store.ledger(id, code).totals(for: Store.me)
        var text = "You paid \(Money.plain(totals.paid, code)) − your share \(Money.plain(totals.share, code))"
        if totals.sent > 0 { text += " + you sent \(Money.plain(totals.sent, code))" }
        if totals.received > 0 { text += " − you received \(Money.plain(totals.received, code))" }
        return Button { router.push(.summary(id)) } label: {
            HStack(spacing: 6) {
                Text(text).font(.face(15, .medium)).monospacedDigit().multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(.rect)
        }
        .buttonStyle(.plain).padding(.vertical, -8).accessibilityHint("Opens the summary")
    }

    @ViewBuilder private func line(_ entries: [Entry]) -> some View {
        let codes = store.currencies(in: id)
        let code = currency ?? codes[0]
        let steps = store.ledger(id, code).lines(for: Store.me).filter { $0.change != 0 }
        if codes.count > 1 {
            HStack(spacing: 8) { ForEach(codes, id: \.self) { item in Chip(title: item, selected: false) { currency = item }.opacity(item == code ? 1 : 0.6) } }
        }
        if steps.count > 1 {
            TripLine(steps: steps.suffix(12).map { .init(id: $0.id, label: "\($0.entry.date.day), \($0.entry.title)", art: $0.entry.isPayment ? "cat-payment" : "cat-" + Category.named($0.entry.category).id, change: $0.change, balance: $0.balance) }, currency: code, selected: $selected)
        }
    }

    private var actions: some View {
        QuickActions(items: [
            .init(title: "Balances", icon: "scalemass") { router.show(.balances(id)) },
            .init(title: "Summary", icon: "chart.bar") { router.push(.summary(id)) },
            .init(title: "Whiteboard", icon: "note.text") { router.show(.whiteboard(id)) },
            .init(title: "Export", icon: "square.and.arrow.up") { router.show(.export(id)) },
        ])
    }

    /// Your balance right after each entry, so the list explains the total.
    private var running: [UUID: Int] {
        Dictionary(store.currencies(in: id).flatMap { store.ledger(id, $0).lines(for: Store.me) }.map { ($0.id, $0.balance) }, uniquingKeysWith: { $1 })
    }

    private var alone: some View {
        EmptyState(art: "cheers", title: "You’re the only one here", text: "Add people so you can split expenses.") {
            Button("Add people") { router.show(.addMembers(id)) }.buttonStyle(.main)
            Button("Share invite link") { router.show(.invite(id)) }.buttonStyle(.quiet)
        }
    }

    @ViewBuilder private func list(_ entries: [Entry], settled: Bool, group: Group) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if entries.isEmpty {
                EmptyState(art: "receipt", title: "No expenses yet", text: "Add the first one. Balances update for everyone.") { EmptyView() }.padding(.top, 16)
            } else if settled && !showAll {
                EmptyState(art: group.kind.art, title: "Whole again", text: "You are settled up here. \(entries.count) earlier entries are kept here.") {
                    Button("Show settled expenses") { withAnimation { showAll = true } }.buttonStyle(.quiet)
                }
                .padding(.top, 16)
            } else {
                EntryDays(entries: entries, after: running)
            }
        }
        .padding(.horizontal, 20)
    }

    private func everyone(_ group: Group) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle("Everyone’s balance")
            Card {
                ForEach(group.members, id: \.self) { person in
                    HStack(spacing: 12) {
                        Avatar(id: person)
                        Text(store.name(person)).font(.face(16, .medium))
                        Spacer(minLength: 8)
                        BalanceLabel(purse: store.balance(of: person, in: id), other: person != Store.me)
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                }
            }
            Button("See who pays whom") { router.show(.balances(id)) }.buttonStyle(.textLink).padding(.top, 8)
        }
        .padding(.horizontal, 20)
    }
}

/// Entries under one heading per day.
struct EntryDays: View {
    let entries: [Entry]
    var after: [UUID: Int] = [:]
    @Environment(Router.self) private var router
    var body: some View {
        let days = Dictionary(grouping: entries) { Calendar.current.startOfDay(for: $0.date) }
        // Not lazy: a lazy stack guesses its height here and leaves a gap above the balance.
        VStack(alignment: .leading, spacing: 0) {
            ForEach(days.keys.sorted(by: >), id: \.self) { day in
                SectionTitle(day.day)
                Card {
                    ForEach(days[day] ?? []) { entry in
                        Button { router.push(.entry(entry.id)) } label: { EntryRow(entry: entry, after: after[entry.id]) }.buttonStyle(.row)
                    }
                }
            }
        }
    }
}

struct GroupInfoView: View {
    let id: String
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    var body: some View {
        if let group = store.group(id) {
            Screen(title: "Group info") {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 14) {
                        GroupIcon(group: group, size: 56)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(group.name).font(.heading)
                            Text(details(group)).font(.small).foregroundStyle(Color.muted)
                        }
                        Spacer()
                        Button("Edit") { router.show(.editGroup(id)) }.buttonStyle(.textLink)
                    }
                    .padding(16).cardShape()

                    SectionTitle("People")
                    Card {
                        NavRow(icon: "person.badge.plus", title: "Add people") { router.show(.addMembers(id)) }
                        NavRow(icon: "link", title: "Invite with a link") { router.show(.invite(id)) }
                        ForEach(group.members, id: \.self) { person in member(person, group) }
                    }
                    SectionTitle("Splitting")
                    Card {
                        ToggleRow(title: "Fewest payments", detail: "Combine debts so the group makes fewer payments.", on: Binding { group.simplify } set: { on in change { $0.simplify = on } })
                        NavRow(title: "How this works") { router.show(.explain) }
                        Rule()
                        NavRow(title: "Default split", detail: splitText(group) + ". Only for expenses you add.", value: store.isPro ? nil : "Pro") {
                            router.show(store.isPro ? .defaultSplit(id) : .pro("Default splits"))
                        }
                    }
                    SectionTitle("More")
                    Card {
                        NavRow(icon: "note.text", title: "Whiteboard", detail: group.whiteboard.isEmpty ? "Empty" : group.whiteboard.split(separator: "\n").joined(separator: " "), detailLines: 1) { router.show(.whiteboard(id)) }
                        NavRow(icon: "square.and.arrow.up", title: "Export") { router.show(.export(id)) }
                    }
                    let open = !store.balance(in: id).isEmpty
                    Card {
                        NavRow(icon: "rectangle.portrait.and.arrow.right", title: "Leave group", detail: open ? "Settle up first. You still have a balance here." : nil, tint: open ? .muted : .danger, chevron: false) { leave(group) }.disabled(open)
                        NavRow(icon: "trash", title: "Delete group", tint: .danger, chevron: false) { delete(group) }
                    }
                    .padding(.top, 20)
                }
                .padding(.horizontal, 20).padding(.top, 8)
            }
        } else {
            Screen(title: "Group info") { EmptyView() }
        }
    }

    private func change(_ edit: (inout Group) -> Void) {
        guard var group = store.group(id) else { return }
        edit(&group); store.save(group)
    }

    private func details(_ group: Group) -> String {
        var parts = [group.kind.rawValue, group.currency]
        if let start = group.start { parts.append(start.day + (group.end.map { " to \($0.day)" } ?? "")) }
        if let reminder = group.reminder { parts.append(reminder.text) }
        if let alert = group.alert { parts.append("Alert at \(Money.short(alert, group.currency))") }
        return parts.joined(separator: ", ")
    }

    private func splitText(_ group: Group) -> String {
        switch group.defaultSplit?.mode {
        case .percent: "By percentage"
        case .shares: "By shares"
        default: "Equally"
        }
    }

    private func member(_ person: String, _ group: Group) -> some View {
        Button {
            if person == Store.me { return }
            let balance = store.balance(of: person, in: id)
            var items = [ActionMenu.Item(title: "View \(store.name(person))", icon: "person") { router.push(.friend(person)) }]
            items.append(.init(title: "Remove from group", icon: "person.badge.minus", destructive: true) {
                if balance.isEmpty {
                    router.dialog = Dialog(title: "Remove \(store.name(person))?", message: "They stay in past expenses and lose access to \(group.name).", confirm: "Remove", destructive: true) {
                        let before = store.data
                        store.removeMember(person, from: id); router.say("\(store.name(person)) removed") { store.data = before }
                    }
                } else {
                    router.dialog = Dialog(title: "\(store.name(person)) isn’t settled up", message: "\(balance.map { Money.signed($0.value, $0.key) }.joined(separator: ", ")) is still open in this group. Settle it before removing them.", confirm: "Settle up", cancel: "Close") { router.show(.settle(group: id, friend: nil)) }
                }
            })
            router.menu = ActionMenu(title: store.fullName(person), items: items)
        } label: {
            HStack(spacing: 12) {
                Avatar(id: person)
                VStack(alignment: .leading, spacing: 2) {
                    Text(person == Store.me ? "\(store.data.profile.name) (you)" : store.fullName(person)).font(.face(16, .medium))
                    Text(store.friend(person)?.joined == false ? "Invited" : person == Store.me ? store.data.profile.email : store.friend(person)?.email ?? "").font(.small).foregroundStyle(Color.muted).lineLimit(1)
                }
                Spacer(minLength: 8)
                BalanceLabel(purse: store.balance(of: person, in: id), other: person != Store.me)
            }
            .padding(.horizontal, 16).padding(.vertical, 10)
        }
        .buttonStyle(.row)
    }

    private func leave(_ group: Group) {
        router.dialog = Dialog(title: "Leave \(group.name)?", message: "You won’t see its expenses any more. Someone in the group can add you back.", confirm: "Leave group", destructive: true) {
            router.popToRoot(); store.removeGroup(id, leaving: true); router.say("You left \(group.name)")
        }
    }
    private func delete(_ group: Group) {
        let count = store.entries(in: id).count
        router.dialog = Dialog(title: "Delete \(group.name)?", message: "This removes \(count) \(count == 1 ? "entry" : "entries") for all \(group.members.count) people, and any balance in it.", confirm: "Delete group", destructive: true) {
            let before = store.data
            router.popToRoot(); store.removeGroup(id, leaving: false)
            router.say("Group deleted", icon: "trash") { store.data = before }
        }
    }
}

struct GroupEditor: View {
    let original: Group?
    @State private var group: Group
    @State private var dates: Bool
    @State private var alert: String
    @State private var tried = false
    @State private var picking = 0
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    init(group: Group?) {
        original = group
        _group = State(initialValue: group ?? Group(name: "", members: [Store.me]))
        _dates = State(initialValue: group?.start != nil)
        _alert = State(initialValue: group?.alert.map { Money.editable($0, group?.currency ?? "USD") } ?? "")
    }

    var body: some View {
        switch picking {
        case 1: CurrencyList(selected: group.currency, back: { picking = 0 }) { group.currency = $0; picking = 0 }
        case 2: ReminderStep(reminder: $group.reminder) { picking = 0 }
        case 3: DateStep(date: Binding { group.start ?? .now } set: { group.start = $0; if let end = group.end, end < $0 { group.end = $0 } }) { picking = 0 }
        case 4: DateStep(date: Binding { group.end ?? .now } set: { group.end = max($0, group.start ?? $0) }) { picking = 0 }
        default: form
        }
    }

    private var form: some View {
        Panel(title: original == nil ? "Create group" : "Edit group") {
            Field(label: "Group name", text: $group.name, hint: group.kind == .home ? "Flat 12B" : group.kind == .couple ? "You and me" : "Summer trip",
                  error: tried && name.isEmpty ? "Give the group a name." : nil)
            Text("Type").font(.face(14, .medium))
            HStack(spacing: 8) {
                ForEach(Group.Kind.allCases, id: \.self) { kind in
                    let on = group.kind == kind
                    Button { withAnimation(.snappy(duration: 0.2)) { group.kind = kind } } label: {
                        VStack(spacing: 2) { Art(kind.art, size: 60); Text(kind.rawValue).font(.face(14, .semibold)) }
                            .frame(maxWidth: .infinity, minHeight: 100)
                            .background(on ? Color.field : .card, in: .rect(cornerRadius: 20)).overlay { if on { RoundedRectangle(cornerRadius: 20).strokeBorder(Color.ink, lineWidth: 2.5) } }.contentShape(.rect)
                    }
                    .buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            Card {
                switch group.kind {
                case .trip:
                    ToggleRow(title: "Trip dates", detail: "Shown in Group info.", on: $dates)
                    if dates {
                        NavRow(icon: "calendar", title: "Start", value: (group.start ?? .now).day) { picking = 3 }
                        NavRow(icon: "calendar", title: "End", value: (group.end ?? group.start ?? .now).day) { picking = 4 }
                    }
                case .home:
                    ToggleRow(title: "Settle up reminders", detail: "Remind everyone on a set day. Included in Pro.", on: Binding { group.reminder != nil } set: { on in
                        if on && !store.isPro { router.show(.pro("Settle up reminders")) } else { group.reminder = on ? .monthly(1) : nil }
                    })
                    if let reminder = group.reminder { NavRow(icon: "bell", title: "Remind us", value: reminder.text) { picking = 2 } }
                case .couple:
                    ToggleRow(title: "Balance alert", detail: "Tell us both when someone’s balance reaches an amount. Included in Pro.", on: Binding { group.alert != nil } set: { on in
                        if on && !store.isPro { router.show(.pro("Balance alerts")) } else { group.alert = on ? 0 : nil; if !on { alert = "" } }
                    })
                    if group.alert != nil {
                        Field(label: "Alert at (\(group.currency))", text: $alert, hint: "500", error: tried && Money.cents(from: alert, group.currency) == nil ? "Enter an amount, like 500." : nil).amountKeyboard().padding(16)
                    }
                case .other: EmptyView()
                }
                NavRow(icon: "dollarsign.circle", title: "Currency", value: group.currency) { picking = 1 }
            }
        } bottom: {
            Dock { Button(original == nil ? "Create group" : "Save changes", action: save).buttonStyle(.main) }
        }
    }

    private var name: String { group.name.trimmingCharacters(in: .whitespaces) }

    private func save() {
        tried = true
        guard !name.isEmpty, group.alert == nil || group.kind != .couple || Money.cents(from: alert, group.currency) != nil else { return }
        group.name = name
        if group.kind == .trip && dates { group.start = group.start ?? .now; group.end = group.end ?? group.start } else { group.start = nil; group.end = nil }
        if group.kind != .home { group.reminder = nil }
        group.alert = group.kind == .couple && group.alert != nil ? Money.cents(from: alert, group.currency) : nil
        store.save(group)
        if original == nil { router.open(.group(group.id), in: .groups) } else { router.close() }
        router.say(original == nil ? "Group created" : "Changes saved")
    }
}

private struct ReminderStep: View {
    @Binding var reminder: Group.Reminder?
    let back: () -> Void
    var body: some View {
        let weekly = if case .weekly = reminder { true } else { false }
        Panel(title: "Remind us", back: back) {
            Segments(options: [(false, "Every month"), (true, "Every week")], selection: Binding { weekly } set: { reminder = $0 ? .weekly(0) : .monthly(1) })
            if weekly {
                Card { ForEach(0..<7, id: \.self) { day in CheckRow(title: Group.Reminder.weekdays[day], checked: reminder == .weekly(day)) { reminder = .weekly(day) } } }
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 6) {
                    ForEach(1..<29, id: \.self) { day in
                        let on = reminder == .monthly(day)
                        Button { reminder = .monthly(day) } label: {
                            Text("\(day)").font(.face(16, .medium)).frame(maxWidth: .infinity, minHeight: 44).foregroundStyle(on ? Color.white : .ink).background(on ? Color.action : .card, in: .rect(cornerRadius: 10)).contentShape(.rect)
                        }
                        .buttonStyle(.plain).accessibilityLabel("Day \(day)").accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
            }
            if let reminder { Text(reminder.text).font(.strong) }
        } bottom: {
            Dock { Button("Done", action: back).buttonStyle(.main) }
        }
    }
}

struct AddMembersView: View {
    let id: String
    @State private var picked: [String] = []
    @State private var search = ""
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        let members = store.group(id)?.members ?? []
        let open = store.friends.filter { !members.contains($0.id) && (search.isEmpty || $0.name.localizedCaseInsensitiveContains(search)) }
        Panel(title: "Add people") {
            SearchField(text: $search, hint: "Search friends")
            if !picked.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: 12) {
                        ForEach(picked, id: \.self) { person in
                            Button { picked.removeAll { $0 == person } } label: {
                                VStack(spacing: 4) {
                                    Avatar(id: person, size: 48).overlay(alignment: .topTrailing) { Image(systemName: "xmark.circle.fill").font(.system(size: 18)).foregroundStyle(Color.ink, .white).offset(x: 6, y: -4) }
                                    Text(store.name(person)).font(.caption13)
                                }
                                .padding(.top, 6)
                            }
                            .buttonStyle(.plain).accessibilityLabel("Remove \(store.name(person))")
                        }
                    }
                }
                .scrollIndicators(.never)
            }
            Card {
                NavRow(icon: "person.badge.plus", title: "Add someone new") { router.show(.addFriend) }
                NavRow(icon: "link", title: "Invite with a link") { router.show(.invite(id)) }
            }
            if open.isEmpty {
                Callout(icon: "person.2", text: search.isEmpty ? "All your friends are already here." : "No friend matches “\(search)”.")
            } else {
                Text("Friends").font(.face(18, .bold))
                Card {
                    ForEach(open) { friend in
                        CheckRow(title: friend.name, detail: friend.joined ? friend.email : "Invited", checked: picked.contains(friend.id)) { Avatar(id: friend.id) } action: {
                            withAnimation(.snappy(duration: 0.2)) { if picked.contains(friend.id) { picked.removeAll { $0 == friend.id } } else { picked.append(friend.id) } }
                        }
                    }
                }
            }
        } bottom: {
            Dock {
                Button(picked.isEmpty ? "Choose people" : "Add \(picked.count) \(picked.count == 1 ? "person" : "people")") {
                    store.addMembers(picked, to: id); router.close(); router.say("Added to \(store.place(id))")
                }
                .buttonStyle(.main).disabled(picked.isEmpty)
            }
        }
    }
}

struct InviteView: View {
    let id: String
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        let link = "https://split.example/join/\(store.group(id)?.code ?? "")"
        Panel(title: "Invite link") {
            Banner(art: "mail")
            Text("Anyone with this link can join \(store.place(id)) and see its expenses.").foregroundStyle(Color.muted)
            Text(link).font(.face(16, .medium)).textSelection(.enabled).padding(16).frame(maxWidth: .infinity, alignment: .leading).cardShape()
            Button("Copy link") { Clipboard.copy(link); router.say("Link copied") }.buttonStyle(.main)
            ShareLink(item: link) { Text("Share link") }.buttonStyle(.quiet)
            Button("Change link") {
                router.dialog = Dialog(title: "Change the link?", message: "The old link stops working. People already in the group stay.", confirm: "Change link", destructive: true) {
                    guard var group = store.group(id) else { return }
                    group.code = String(UUID().uuidString.prefix(8)).lowercased(); store.save(group); router.say("New link ready")
                }
            }
            .buttonStyle(.dangerous)
            Callout(icon: "info.circle", text: "The link is an example. This prototype has no server to join.")
        }
    }
}

struct WhiteboardView: View {
    let id: String
    @State var text: String
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        Panel(title: "Whiteboard") {
            TextEditor(text: $text).font(.text).scrollContentBackground(.hidden).frame(height: 260).padding(12).cardShape().accessibilityLabel("Whiteboard")
            Callout(icon: "eye", text: "Everyone in \(store.place(id)) can read and edit this. Don’t keep passwords or bank details here.")
        } bottom: {
            Dock {
                Button("Save") {
                    guard var group = store.group(id) else { return }
                    group.whiteboard = text; store.save(group); router.close(); router.say("Whiteboard saved")
                }
                .buttonStyle(.main)
            }
        }
    }
}

struct DefaultSplitView: View {
    let group: Group
    @State private var mode: Split.Mode
    @State private var typed: [String: String]
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    init(group: Group) {
        self.group = group
        let split = group.defaultSplit
        _mode = State(initialValue: split?.mode ?? .equal)
        _typed = State(initialValue: split?.values.mapValues { split?.mode == .percent ? "\($0 / 100)" : "\($0)" } ?? [:])
    }

    private var split: Split? {
        guard mode != .equal else { return nil }
        return Split(mode: mode, values: Dictionary(uniqueKeysWithValues: group.members.map { ($0, min(max(Int(typed[$0] ?? (mode == .shares ? "1" : "0")) ?? 0, 0), 999) * (mode == .percent ? 100 : 1)) }))
    }
    private var problem: String? {
        guard let split, case let .failure(problem) = split.resolve(10_000, order: group.members) else { return nil }
        return Draft.text(problem, group.currency)
    }

    var body: some View {
        Panel(title: "Default split") {
            Text("New expenses you add to \(group.name) start with this split. You can still change each one.").foregroundStyle(Color.muted)
            Segments(options: [(.equal, "Equally"), (.percent, "Percent"), (.shares, "Shares")], selection: Binding { mode } set: { mode = $0; typed = [:] })
            if mode != .equal {
                Card {
                    ForEach(group.members, id: \.self) { person in
                        PersonAmount(person: person, symbol: mode == .percent ? "%" : "×", suffix: mode == .percent, hint: mode == .percent ? "0" : "1",
                                     text: Binding { typed[person] ?? "" } set: { typed[person] = $0.isEmpty ? nil : $0 })
                    }
                }
                if let problem { ErrorLine(problem) }
            }
        } bottom: {
            Dock {
                Button("Save") { var new = group; new.defaultSplit = split; store.save(new); router.close(); router.say("Default split saved") }.buttonStyle(.main).disabled(problem != nil)
            }
        }
    }
}

/// Each person's total, and who pays whom underneath.
struct BalancesView: View {
    let id: String
    @State private var open: Set<String> = [Store.me]
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        Panel(title: "Balances") {
            if let group = store.group(id) {
                Card {
                    ForEach(group.members, id: \.self) { person in
                        let expanded = open.contains(person)
                        Button { withAnimation(.snappy(duration: 0.2)) { if expanded { open.remove(person) } else { open.insert(person) } } } label: {
                            HStack(spacing: 12) {
                                Avatar(id: person)
                                Text(store.name(person)).font(.strong)
                                Spacer(minLength: 8)
                                BalanceLabel(purse: store.balance(of: person, in: id), other: person != Store.me)
                                Image(systemName: expanded ? "chevron.up" : "chevron.down").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.muted)
                            }
                            .padding(.horizontal, 16).padding(.vertical, 10)
                        }
                        .buttonStyle(.row).accessibilityValue(expanded ? "Open" : "Closed")
                        if expanded { routes(person) }
                    }
                }
                ToggleRow(title: "Fewest payments", detail: group.simplify ? "On. Debts are combined." : "Off. Every debt stays with the original person.", on: Binding { group.simplify } set: { on in
                    var changed = group; changed.simplify = on; withAnimation { store.save(changed) }
                })
                .cardShape()
            }
        }
    }

    @ViewBuilder private func routes(_ person: String) -> some View {
        let all = store.currencies(in: id).flatMap { code in store.routes(id, code).filter { $0.from == person || $0.to == person }.map { (code, $0) } }
        VStack(alignment: .leading, spacing: 10) {
            if all.isEmpty { Text("Nothing to pay or receive.").font(.small).foregroundStyle(Color.muted) }
            ForEach(all, id: \.1) { code, route in
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(store.name(route.from)) \(route.from == Store.me ? "owe" : "owes") \(store.object(route.to)) \(Money.plain(route.amount, code))").font(.face(15, .medium))
                    HStack(spacing: 8) {
                        Chip(title: "Settle up", icon: "arrow.right") { router.show(.pay(from: route.from, to: route.to, group: id)) }
                        if route.to == Store.me { Chip(title: "Remind", icon: "bell") { router.show(.remind(route.from)) } }
                    }
                }
            }
        }
        .padding(.leading, 68).padding(.trailing, 16).padding(.bottom, 12)
    }
}
