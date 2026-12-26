import SwiftUI
import TripLedger

struct SummaryView: View {
    let id: String
    /// Nil shows all time.
    @State private var month: Date?
    @State private var terms = false
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    var body: some View {
        let code = store.currencies(in: id)[0]
        let all = store.entries(in: id).filter { $0.currency == code }
        let months = Set(all.map { start($0.date) }).sorted()
        let entries = all.filter { entry in month.map { start(entry.date) == $0 } ?? true }
        let spent = entries.filter { !$0.isPayment }.reduce(0) { $0 + $1.amount }
        let totals = Ledger(entries: entries, people: []).totals(for: Store.me)
        Screen(title: "Summary") {
            VStack(alignment: .leading, spacing: 16) {
                period(months)
                if entries.isEmpty {
                    EmptyState(icon: "chart.bar", title: "Nothing to add up yet", text: "Totals appear after the first expense.") { EmptyView() }
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Group spent").foregroundStyle(.white.opacity(0.85))
                        BigAmount(Money.plain(spent, code), size: 44)
                        GeometryReader { box in
                            ZStack(alignment: .leading) {
                                Capsule().fill(.white.opacity(0.22))
                                Capsule().fill(Color.mint).frame(width: max(box.size.width * CGFloat(totals.share) / CGFloat(max(spent, 1)), 6))
                            }
                        }
                        .frame(height: 12)
                        Text("Your share is \(Money.plain(totals.share, code)), \(Int((Double(totals.share) / Double(max(spent, 1)) * 100).rounded()))% of it").font(.small)
                    }
                    .foregroundStyle(.white).padding(20).frame(maxWidth: .infinity, alignment: .leading).background(Color.brand, in: .rect(cornerRadius: 16))
                    Card(padded: true) {
                        VStack(spacing: 12) {
                            AmountLine(label: "You paid", value: Money.plain(totals.paid, code))
                            AmountLine(label: "Your share", value: Money.signed(-totals.share, code))
                            AmountLine(label: "Payments you made", value: Money.plain(totals.sent, code))
                            AmountLine(label: "Payments you got", value: Money.signed(-totals.received, code))
                            Color.line.frame(height: 1)
                            AmountLine(label: month == nil ? "Your balance" : "Change this month", value: Money.signed(totals.net, code), color: .balance(totals.net), strong: true)
                        }
                    }
                    DisclosureButton(title: "What these words mean", open: $terms)
                    if terms {
                        Card(padded: true) {
                            VStack(alignment: .leading, spacing: 12) {
                                term("Group spent", "Every expense in the group, without payments between people.")
                                term("Your share", "The part of those expenses that is yours.")
                                term("You paid", "What you paid up front for everyone.")
                                term("Payments", "Money you gave or got back to settle up.")
                                term("Balance", "You paid, minus your share, plus payments made, minus payments received.")
                            }
                        }
                    }
                    Card {
                        NavRow(icon: "chart.pie", title: "Charts", detail: "By category and over time", value: store.isPro ? nil : "Pro") { router.show(.charts(id)) }
                        NavRow(icon: "square.and.arrow.up", title: "Export") { router.show(.export(id)) }
                    }
                }
            }
            .padding(.horizontal, 20).padding(.top, 8)
        }
    }

    private func start(_ date: Date) -> Date { Calendar.current.dateInterval(of: .month, for: date)?.start ?? date }

    private func period(_ months: [Date]) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                Chip(title: "All time", selected: month == nil) { withAnimation { month = nil } }
                ForEach(months.reversed(), id: \.self) { item in Chip(title: item.month, selected: month == item) { withAnimation { month = item } } }
            }
            .padding(.horizontal, 20)
        }
        .scrollIndicators(.never).padding(.horizontal, -20)
    }

    private func term(_ word: String, _ meaning: String) -> some View {
        VStack(alignment: .leading, spacing: 2) { Text(word).font(.strong); Text(meaning).font(.small).foregroundStyle(Color.muted) }
    }
}

struct DisclosureButton: View {
    let title: String
    @Binding var open: Bool
    var body: some View {
        Button { withAnimation(.snappy) { open.toggle() } } label: { HStack { Text(title); Image(systemName: open ? "chevron.up" : "chevron.down").font(.system(size: 12, weight: .bold)) } }.buttonStyle(.textLink)
    }
}

/// Charts for a group, or for everything with one friend.
struct ChartsView: View {
    let scope: String
    @State private var overTime = false
    @State private var months = 0
    @State private var person: String?
    @State private var category: String?
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    private var entries: [Entry] {
        let all = store.group(scope) != nil ? store.entries(in: scope) : store.data.entries.filter { !$0.isDeleted && $0.people.contains(scope) && $0.people.contains(Store.me) }
        return all.filter { !$0.isPayment }
    }
    private var code: String { store.group(scope).map { store.currencies(in: $0.id)[0] } ?? store.home }

    private func value(_ entry: Entry) -> Int { person.map { entry.share(of: $0) } ?? entry.amount }

    var body: some View {
        let own = entries.filter { $0.currency == code }
        let since = months == 0 ? Date.distantPast : Calendar.current.date(byAdding: .month, value: -months, to: .now) ?? .distantPast
        let shown = own.filter { $0.date >= since && (category == nil || !overTime || $0.category == category) }
        Panel(title: "Charts") {
            Text(store.group(scope)?.name ?? "With \(store.name(scope))").font(.heading)
            Segments(options: [(false, "By category"), (true, "Over time")], selection: $overTime)
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    if overTime {
                        Chip(title: category.map { Category.named($0).name } ?? "All categories", icon: "tag") {
                            let used = Set(own.map(\.category))
                            router.menu = ActionMenu(title: "Category", items: [.init(title: "All categories", checked: category == nil) { category = nil }] + Category.all.filter { used.contains($0.id) }.map { item in
                                .init(title: item.name, icon: item.icon, checked: category == item.id) { category = item.id }
                            })
                        }
                    } else {
                        Chip(title: months == 0 ? "All time" : months == 1 ? "Last month" : "Last \(months) months", icon: "calendar") {
                            router.menu = ActionMenu(title: "Period", items: [(0, "All time"), (1, "Last month"), (3, "Last 3 months"), (12, "Last 12 months")].map { count, title in .init(title: title, checked: months == count) { months = count } })
                        }
                    }
                    Chip(title: person.map { $0 == Store.me ? "Your share" : "\(store.name($0))’s share" } ?? "Everyone", icon: "person.2") {
                        let people = store.group(scope)?.members ?? [Store.me, scope]
                        router.menu = ActionMenu(title: "Whose spending", items: [.init(title: "Everyone", checked: person == nil) { person = nil }] + people.map { id in .init(title: store.name(id), checked: person == id) { person = id } })
                    }
                }
            }
            .scrollIndicators(.never)
            ZStack {
                if shown.isEmpty {
                    EmptyState(icon: "chart.pie", title: "No expenses here", text: "Choose another period or category.") { EmptyView() }
                } else if overTime { bars(shown) } else { slices(shown) }
            }
            .blur(radius: store.isPro ? 0 : 7).allowsHitTesting(store.isPro).accessibilityHidden(!store.isPro)
            .overlay {
                if !store.isPro {
                    VStack(spacing: 12) {
                        Text("Charts are part of Pro").font(.heading)
                        Button("See Pro") { router.show(.pro("Charts")) }.buttonStyle(.main)
                    }
                    .padding(20).background(Color.card, in: .rect(cornerRadius: 16)).padding(.horizontal, 24)
                }
            }
        }
    }

    /// One bar per category. Bars stay readable when one category is most of the total.
    private func slices(_ entries: [Entry]) -> some View {
        let sums = Dictionary(grouping: entries, by: \.category).mapValues { $0.reduce(0) { $0 + value($1) } }.filter { $0.value > 0 }.sorted { ($0.value, $1.key) > ($1.value, $0.key) }
        let total = max(sums.reduce(0) { $0 + $1.value }, 1)
        let counts = Dictionary(grouping: entries.filter { value($0) > 0 }, by: \.category).mapValues(\.count)
        return VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 0) {
                Text("Total").font(.small).foregroundStyle(Color.muted)
                BigAmount(Money.plain(total, code), size: 40)
            }
            .accessibilityElement(children: .combine)
            ForEach(sums, id: \.key) { key, amount in
                let part = Double(amount) / Double(total), count = counts[key] ?? 0
                HStack(spacing: 12) {
                    CategoryIcon(id: key)
                    VStack(spacing: 6) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(Category.named(key).name).font(.face(16, .medium)).lineLimit(1)
                            Spacer(minLength: 8)
                            Text(Money.plain(amount, code)).font(.strong).monospacedDigit()
                        }
                        GeometryReader { box in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.pressed)
                                Capsule().fill(Category.named(key).color).frame(width: max(box.size.width * part, 6))
                            }
                        }
                        .frame(height: 8)
                        HStack {
                            Text("\(count) \(count == 1 ? "expense" : "expenses")")
                            Spacer()
                            Text("\(Int((part * 100).rounded()))%").monospacedDigit()
                        }
                        .font(.caption13).foregroundStyle(Color.muted)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(16).cardShape()
    }

    private func bars(_ entries: [Entry]) -> some View {
        let calendar = Calendar.current
        let months = (0..<6).reversed().compactMap { calendar.date(byAdding: .month, value: -$0, to: .now) }
        let sums = months.map { month in entries.filter { calendar.isDate($0.date, equalTo: month, toGranularity: .month) }.reduce(0) { $0 + value($1) } }
        let most = max(sums.max() ?? 1, 1)
        return VStack(spacing: 16) {
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(months.indices, id: \.self) { index in
                    VStack(spacing: 6) {
                        Color.brand.frame(height: max(CGFloat(sums[index]) / CGFloat(most) * 150, 2)).clipShape(.rect(topLeadingRadius: 6, topTrailingRadius: 6))
                        Text(months[index].month.prefix(3)).font(.caption13).foregroundStyle(Color.muted)
                    }
                }
            }
            .frame(height: 180, alignment: .bottom).accessibilityHidden(true)
            ForEach(months.indices.reversed(), id: \.self) { index in AmountLine(label: months[index].month, value: Money.plain(sums[index], code)) }
        }
        .padding(16).cardShape()
    }
}

struct ExportView: View {
    let id: String
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    private var csv: String {
        let members = store.group(id)?.members ?? []
        func quoted(_ text: String) -> String { "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
        func number(_ minor: Int, _ code: String) -> String { (minor < 0 ? "-" : "") + Money.editable(minor, code) }
        let head = (["Date", "Description", "Category", "Amount", "Currency"] + members.map(store.fullName).map(quoted)).joined(separator: ",")
        let rows = store.entries(in: id).reversed().map { entry in
            ([entry.date.formatted(.iso8601.year().month().day()), quoted(entry.title), entry.isPayment ? "Payment" : Category.named(entry.category).name, number(entry.amount, entry.currency), entry.currency]
                + members.map { number(entry.change(for: $0), entry.currency) }).joined(separator: ",")
        }
        return ([head] + rows).joined(separator: "\n")
    }

    var body: some View {
        let count = store.entries(in: id).count
        Panel(title: "Export") {
            if count == 0 {
                EmptyState(icon: "square.and.arrow.up", title: "Nothing to export", text: "Add an expense first.") { EmptyView() }
            } else {
                Text("\(store.place(id)): \(count) entries as a CSV table. It opens in Numbers, Excel and Google Sheets.").foregroundStyle(Color.muted)
                ScrollView(.horizontal) { Text(csv.split(separator: "\n").prefix(8).joined(separator: "\n")).font(.system(size: 12, design: .monospaced)).padding(14) }.scrollIndicators(.never).cardShape()
                ShareLink(item: csv, subject: Text(store.place(id))) { Text("Share table") }.buttonStyle(.main)
                Button("Copy table") { Clipboard.copy(csv); router.say("Table copied") }.buttonStyle(.quiet)
            }
        }
    }
}

struct SearchView: View {
    @State private var text = ""
    @FocusState private var focused: Bool
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        let visible = store.data.entries.filter { entry in !entry.isDeleted && (entry.group == nil || store.groups.contains { $0.id == entry.group }) }
        let found = visible.filter { entry in
            text.isEmpty || [entry.title, entry.notes, store.group(entry.group)?.name ?? "", Category.named(entry.category).name, Money.plain(entry.amount, entry.currency), entry.people.map(store.fullName).joined(separator: " ")]
                .contains { $0.localizedCaseInsensitiveContains(text) }
        }
        .sorted { $0.date > $1.date }
        Panel(title: "Search") {
            SearchField(text: $text, hint: "Name, person, group or amount").focused($focused)
            Text(text.isEmpty ? "All expenses, newest first" : found.count == 1 ? "1 result" : "\(found.count) results").font(.small).foregroundStyle(Color.muted)
            if found.isEmpty {
                EmptyState(icon: "magnifyingglass", title: "No results", text: "Try fewer letters, a person’s name or an amount.") { EmptyView() }
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(found) { entry in
                        Button { router.open(.entry(entry.id), in: router.tab) } label: { EntryRow(entry: entry, showDate: true) }.buttonStyle(.row)
                    }
                }
                .cardShape()
            }
        }
        .onAppear { focused = true }
    }
}
