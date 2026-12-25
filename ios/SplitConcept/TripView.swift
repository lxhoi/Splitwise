import SwiftUI
import TripLedger

struct TripView: View {
    private enum Tab: String, CaseIterable { case expenses = "Expenses", everyone = "Everyone" }

    @Environment(TripStore.self) private var store
    @State private var tab = Tab.expenses
    @State private var openRow: UUID?
    @State private var isAdding = false
    @State private var isSettling = false

    var body: some View {
        let ledger = store.ledger
        let totals = ledger.totals(for: store.me)
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    BigAmount(label: totals.net < 0 ? "You owe the group" : totals.net > 0 ? "The group owes you" : "You’re settled up",
                              text: Money.plain(totals.net), color: .balance(totals.net))
                    SumPanel(totals: totals)
                    Picker("View", selection: $tab) {
                        ForEach(Tab.allCases, id: \.self) { Text($0.rawValue) }
                    }
                    .pickerStyle(.segmented)
                    switch tab {
                    case .expenses: expenses(ledger.lines(for: store.me).reversed())
                    case .everyone: everyone(ledger)
                    }
                }
                .padding(20)
            }
            dock(net: totals.net)
        }
        .navigationTitle("Đà Lạt trip")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            Menu("More", systemImage: "ellipsis") {
                Button("Restore sample trip", systemImage: "arrow.counterclockwise") { store.reset() }
            }
        }
        .navigationDestination(isPresented: $isSettling) { SettleView() }
        .sheet(isPresented: $isAdding) { AddExpenseView() }
        .animation(.snappy, value: store.entries)
    }

    private func expenses(_ lines: [Ledger.Line]) -> some View {
        LazyVStack(spacing: 0) {
            HStack {
                Spacer()
                Text("Change").frame(width: LineRow.column, alignment: .trailing)
                Text("Balance").frame(width: LineRow.column, alignment: .trailing)
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
            .accessibilityHidden(true)
            ForEach(lines) { line in
                LineRow(line: line, isOpen: openRow == line.id) {
                    withAnimation(.snappy) { openRow = openRow == line.id ? nil : line.id }
                }
            }
        }
    }

    private func everyone(_ ledger: Ledger) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(store.people) { person in
                let totals = ledger.totals(for: person.id)
                HStack(spacing: 12) {
                    Text(person.name.prefix(1))
                        .font(.headline).foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(Color.person(person.id), in: .circle)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading) {
                        Text(person.name).fontWeight(.semibold)
                        Text("Paid \(Money.short(totals.paid)), share \(Money.short(totals.share))")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text(word(person.id, totals.net)).font(.footnote).foregroundStyle(.secondary)
                        Text(Money.plain(totals.net)).fontWeight(.semibold).foregroundStyle(Color.balance(totals.net))
                    }
                }
                .monospacedDigit()
                .padding(.vertical, 12)
                .accessibilityElement(children: .combine)
                Divider()
            }
            Text("Everyone’s balances add up to zero.")
                .font(.footnote).foregroundStyle(.secondary).padding(.top, 12)
        }
    }

    private func word(_ id: String, _ net: Int) -> String {
        if net == 0 { return "settled" }
        if id == store.me { return net < 0 ? "owe" : "get back" }
        return net < 0 ? "owes" : "gets back"
    }

    private func dock(net: Int) -> some View {
        Dock {
            if let notice = store.notice {
                HStack {
                    Text(notice)
                    Spacer()
                    Button("Undo") { store.undo() }.fontWeight(.semibold).frame(minHeight: 44)
                }
                .padding(.leading, 14).padding(.trailing, 14)
                .background(Color.panel, in: .rect(cornerRadius: 14))
            }
            HStack(spacing: 10) {
                Button("Add expense") { isAdding = true }.buttonStyle(MainButtonStyle(quiet: true))
                if net != 0 {
                    Button("Settle \(Money.plain(net))") { isSettling = true }.buttonStyle(MainButtonStyle())
                }
            }
        }
    }
}

/// The subtraction behind the balance.
private struct SumPanel: View {
    let totals: Ledger.Totals

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .bottom, spacing: 10) { parts }
            VStack(alignment: .leading, spacing: 8) { parts }
        }
        .monospacedDigit()
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.panel, in: .rect(cornerRadius: 14))
    }

    @ViewBuilder private var parts: some View {
        part("You paid", Money.plain(totals.paid))
        Text("−").foregroundStyle(.secondary).accessibilityLabel("minus")
        part("Your share", Money.plain(totals.share))
        if totals.settled != 0 {
            Text(totals.settled > 0 ? "+" : "−").foregroundStyle(.secondary).accessibilityLabel(totals.settled > 0 ? "plus" : "minus")
            part("Payments", Money.plain(totals.settled))
        }
    }

    private func part(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label).font(.footnote).foregroundStyle(.secondary)
            Text(value).fontWeight(.semibold)
        }
        .fixedSize()
        .accessibilityElement(children: .combine)
    }
}

private struct LineRow: View {
    static let column: CGFloat = 80

    @Environment(TripStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let line: Ledger.Line
    let isOpen: Bool
    let toggle: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: toggle) {
                let layout = typeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 0))
                layout {
                    HStack(spacing: 10) {
                        Image(systemName: line.entry.symbol).foregroundStyle(.secondary).frame(width: 26)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(line.entry.title).fontWeight(.semibold)
                            Text(subtitle).font(.footnote).foregroundStyle(.secondary)
                        }
                        .multilineTextAlignment(.leading)
                    }
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 4) }
                    amount(line.change).fontWeight(.semibold).foregroundStyle(Color.balance(line.change))
                    amount(line.balance).foregroundStyle(.secondary)
                }
                .monospacedDigit()
                .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(line.entry.title), \(subtitle). Change \(Money.signed(line.change)). Balance after \(Money.signed(line.balance)).")
            .accessibilityHint(isOpen ? "Hides how it was split" : "Shows how it was split")
            if isOpen { detail.padding(.bottom, 12) }
            Divider()
        }
        .background { if isPayment { Color.panel.padding(.horizontal, -20) } }
    }

    private var isPayment: Bool { if case .payment = line.entry.kind { true } else { false } }

    private var subtitle: String {
        let day = line.entry.date.formatted(.dateTime.month(.abbreviated).day().locale(Locale(identifier: "en_US")))
        switch line.entry.kind {
        case let .expense(payer, _): return "\(day) · \(store.name(payer)) paid \(Money.short(line.entry.amount))"
        case .payment: return "\(day) · Payment"
        }
    }

    private func amount(_ cents: Int) -> some View {
        Text(Money.signed(cents))
            .lineLimit(1).minimumScaleFactor(0.7)
            .frame(width: typeSize.isAccessibilitySize ? nil : Self.column, alignment: .trailing)
    }

    @ViewBuilder private var detail: some View {
        VStack(alignment: .leading, spacing: 8) {
            switch line.entry.kind {
            case let .expense(payer, shares):
                AmountRow(label: "\(store.name(payer)) paid", cents: line.entry.amount).fontWeight(.semibold)
                Divider()
                ForEach(store.people.filter { shares[$0.id] != nil }) { person in
                    AmountRow(label: person.id == store.me ? "Your share" : person.name, cents: shares[person.id] ?? 0)
                        .fontWeight(person.id == store.me ? .semibold : .regular)
                }
            case .payment:
                Text("Recorded by you. The app did not move any money.")
            }
        }
        .font(.subheadline)
        .monospacedDigit()
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.panel, in: .rect(cornerRadius: 14))
    }
}
