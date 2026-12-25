import SwiftUI
import TripLedger

struct AddExpenseView: View {
    @Environment(TripStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @FocusState private var amountFocused: Bool

    @State private var amountText = ""
    @State private var title = ""
    @State private var payer = SampleTrip.me
    @State private var isExact = false
    @State private var sharing = Set(SampleTrip.people.map(\.id))
    @State private var exact: [String: String] = [:]

    private var amount: Int { Money.cents(from: amountText) ?? 0 }

    private var shares: [String: Int] {
        isExact ? exact.compactMapValues { Money.cents(from: $0) }
            : Ledger.equalShares(of: amount, among: store.people.map(\.id).filter(sharing.contains))
    }

    /// Why the expense can't be saved yet, or nil when it can.
    private var problem: String? {
        if amount == 0 { return "Enter an amount to see how it changes your balance." }
        if !isExact { return sharing.isEmpty ? "Choose at least one person." : nil }
        let left = amount - shares.values.reduce(0, +)
        return left > 0 ? "\(Money.plain(left)) still to assign." : left < 0 ? "\(Money.plain(left)) too much assigned." : nil
    }

    private var draft: Entry {
        let name = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return Entry(title: name.isEmpty ? "Expense" : name, symbol: "receipt", amount: amount, kind: .expense(payer: payer, shares: shares))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Form {
                    Section {
                        HStack(spacing: 2) {
                            Text("$").accessibilityHidden(true)
                            TextField("0.00", text: $amountText)
                                .focused($amountFocused)
                                .decimalKeyboard()
                                .accessibilityLabel("Amount in dollars")
                        }
                        .font(.system(.largeTitle, weight: .bold).width(.condensed))
                        TextField("What was it for?", text: $title)
                    }
                    Section("Who paid?") {
                        Picker("Who paid?", selection: $payer) {
                            ForEach(store.people) { Text($0.name).tag($0.id) }
                        }
                        .pickerStyle(.segmented)
                    }
                    Section("Who shares it?") {
                        Picker("Split", selection: $isExact) {
                            Text("Equally").tag(false)
                            Text("Exact amounts").tag(true)
                        }
                        .pickerStyle(.segmented)
                        ForEach(store.people) { person in
                            if isExact { exactRow(person) } else { equalRow(person) }
                        }
                    }
                }
                .monospacedDigit()
                Dock {
                    effect
                    Button("Add expense") {
                        store.add(draft, notice: "Expense added")
                        dismiss()
                    }
                    .buttonStyle(MainButtonStyle())
                    .disabled(problem != nil)
                }
            }
            .navigationTitle("Add expense")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
        .tint(.brand)
        .onAppear { amountFocused = true }
    }

    private func equalRow(_ person: Person) -> some View {
        let isOn = sharing.contains(person.id)
        return Button { sharing.formSymmetricDifference([person.id]) } label: {
            HStack {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle").foregroundStyle(isOn ? Color.brand : .secondary)
                Text(person.name).foregroundStyle(Color.primary)
                Spacer()
                Text(Money.plain(shares[person.id] ?? 0)).fontWeight(.semibold).foregroundStyle(isOn ? Color.primary : .secondary)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func exactRow(_ person: Person) -> some View {
        HStack {
            Text(person.name)
            Spacer()
            TextField("0.00", text: Binding(get: { exact[person.id] ?? "" }, set: { exact[person.id] = $0 }))
                .multilineTextAlignment(.trailing)
                .decimalKeyboard()
                .frame(maxWidth: 120)
                .accessibilityLabel("\(person.name)’s share")
        }
    }

    @ViewBuilder private var effect: some View {
        if let problem {
            Text(problem).font(.footnote).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading)
        } else {
            let now = store.ledger.totals(for: store.me).net
            let next = now + draft.change(for: store.me)
            HStack {
                Text("Your balance").font(.footnote).foregroundStyle(.secondary)
                Spacer()
                Text(Money.signed(now)).foregroundStyle(Color.balance(now))
                Image(systemName: "arrow.right").foregroundStyle(.secondary).accessibilityLabel("becomes")
                Text(Money.signed(next)).foregroundStyle(Color.balance(next))
            }
            .fontWeight(.semibold)
            .monospacedDigit()
            .accessibilityElement(children: .combine)
        }
    }
}

private extension View {
    func decimalKeyboard() -> some View {
        #if os(iOS)
        keyboardType(.decimalPad)
        #else
        self
        #endif
    }
}
