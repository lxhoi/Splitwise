import SwiftUI
import TripLedger

/// What the person has typed so far for a new or edited expense.
struct Draft {
    var original: Entry?
    var group: String?
    /// People besides you, for expenses outside a group.
    var others: Set<String> = []
    var title = ""
    var amount = ""
    var currency = "USD"
    var category = "general"
    var pickedCategory = false
    var date = Date.now
    var payer = Store.me
    /// Filled when more than one person paid.
    var paid: [String: String] = [:]
    var mode = Split.Mode.equal
    var included: Set<String> = []
    var typed: [String: String] = [:]
    var notes = ""
    var receipt = false
    var repeats = Repeats.never

    @MainActor init(store: Store, group: String?, friend: String?) {
        self.group = group
        if let friend { others = [friend] }
        currency = store.group(group)?.currency ?? store.home
        resetPeople(store)
    }

    @MainActor init(entry: Entry, store: Store) {
        original = entry
        group = entry.group
        title = entry.title; amount = Money.editable(entry.amount, entry.currency); currency = entry.currency
        category = entry.category; pickedCategory = true; date = entry.date
        notes = entry.notes; receipt = entry.receipt; repeats = entry.repeats
        others = entry.people.subtracting([Store.me])
        guard case let .expense(paid, shares) = entry.kind else { return }
        payer = paid.max { $0.value < $1.value }?.key ?? Store.me
        if paid.count > 1 { self.paid = paid.mapValues { Money.editable($0, entry.currency) } }
        let split = entry.split ?? Split(mode: .exact, values: shares)
        mode = split.mode
        included = Set(split.values.filter { mode != .equal || $0.value > 0 }.keys)
        if mode != .equal {
            typed = split.values.mapValues { value in
                switch split.mode {
                case .percent: value % 100 == 0 ? "\(value / 100)" : String(format: "%.2f", Double(value) / 100)
                case .shares: "\(value)"
                default: value == 0 ? "" : Money.editable(value, entry.currency)
                }
            }
        }
    }

    @MainActor mutating func resetPeople(_ store: Store) {
        let people = people(store)
        included = Set(people); typed = [:]; mode = .equal; paid = [:]
        if !people.contains(payer) { payer = Store.me }
        if let standard = store.group(group)?.defaultSplit, original == nil {
            mode = standard.mode
            typed = standard.values.mapValues { mode == .percent ? "\($0 / 100)" : "\($0)" }
        }
    }

    @MainActor func people(_ store: Store) -> [String] {
        let members = store.group(group)?.members ?? [Store.me] + others.sorted()
        let past = original?.people.subtracting(members).sorted() ?? []
        return members + (group == nil ? [] : past)
    }

    var cents: Int? { Money.cents(from: amount, currency) }

    var split: Split {
        switch mode {
        case .equal: return .equal(included.sorted())
        case .exact, .adjust: return Split(mode: mode, values: Dictionary(uniqueKeysWithValues: included.map { ($0, Money.cents(from: typed[$0] ?? "", currency) ?? 0) }))
        case .percent:
            return Split(mode: mode, values: Dictionary(uniqueKeysWithValues: included.map { person in
                let number = Double((typed[person] ?? "").replacingOccurrences(of: ",", with: ".")) ?? 0
                return (person, Int((min(max(number, 0), 999) * 100).rounded()))
            }))
        case .shares: return Split(mode: mode, values: Dictionary(uniqueKeysWithValues: included.map { ($0, min(Int(typed[$0] ?? "1") ?? 0, 999)) }))
        }
    }

    /// The payer comes first, so an odd cent goes to them.
    @MainActor func shares(_ store: Store) -> Result<[String: Int], Split.Problem> {
        let people = people(store)
        return split.resolve(cents ?? 0, order: people.filter { $0 == payer } + people.filter { $0 != payer })
    }

    var paidAmounts: [String: Int] {
        if paid.isEmpty { return [payer: cents ?? 0] }
        return paid.compactMapValues { Money.cents(from: $0, currency) }
    }
    var paidLeft: Int { (cents ?? 0) - paidAmounts.values.reduce(0, +) }

    @MainActor func problem(_ store: Store) -> String? {
        if cents == nil { return amount.isEmpty ? "Enter an amount to save this expense." : "Enter a number above zero, like 48.50." }
        if people(store).count < 2 { return "Choose at least one other person." }
        if paidLeft != 0 { return "\(Money.plain(paidLeft, currency)) \(paidLeft > 0 ? "still needs a payer." : "too much in “Paid by”.")" }
        if case let .failure(problem) = shares(store) { return Self.text(problem, currency) }
        return nil
    }

    static func text(_ problem: Split.Problem, _ currency: String) -> String {
        switch problem {
        case .nobody: "Choose who shares this expense."
        case let .amountLeft(left): left > 0 ? "\(Money.plain(left, currency)) left to split." : "\(Money.plain(left, currency)) too much. Lower someone’s share."
        case let .percentLeft(left): left > 0 ? "\(percent(left)) left to split." : "\(percent(-left)) too much. Lower someone’s share."
        }
    }
    static func percent(_ value: Int) -> String { (Double(value) / 100).formatted(.number.precision(.fractionLength(0...2))) + "%" }

    @MainActor func entry(_ store: Store) -> Entry? {
        guard problem(store) == nil, let cents, case let .success(shares) = shares(store) else { return nil }
        let name = title.trimmingCharacters(in: .whitespaces)
        var entry = original ?? Entry(title: "", amount: cents, kind: .expense(paid: [:], shares: [:]))
        entry.group = group; entry.title = name.isEmpty ? Category.named(category).name : name
        entry.amount = cents; entry.currency = currency; entry.category = category; entry.date = date
        entry.kind = .expense(paid: paidAmounts, shares: shares); entry.split = split
        entry.notes = notes; entry.receipt = receipt; entry.repeats = repeats
        return entry
    }
}

struct ExpenseEditor: View {
    enum Step { case main, payer, split, date, category, place, notes, currency, repeats, receipt }
    @State var draft: Draft
    @State private var step = Step.main
    @State private var tried = false
    /// The balance line as it was when you saved. The store already has the expense while the sheet slides away.
    @State private var kept: (now: Int, next: Int)?
    @FocusState private var titleFocused: Bool
    @Environment(\.phone) private var phone
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    var body: some View {
        ZStack {
            switch step {
            case .main: main
            case .payer: PayerStep(draft: $draft) { step = .main }
            case .split: SplitStep(draft: $draft) { step = .main }
            case .date: DateStep(date: $draft.date) { step = .main }
            case .category: CategoryStep(selected: draft.category) { draft.category = $0; draft.pickedCategory = true; step = .main } back: { step = .main }
            case .place: PlaceStep(draft: $draft) { step = .main }
            case .notes: NotesStep(text: $draft.notes) { step = .main }
            case .currency: CurrencyList(selected: draft.currency, back: { step = .main }) { draft.currency = $0; step = .main }
            case .repeats: RepeatStep(repeats: $draft.repeats) { step = .main }
            case .receipt: ReceiptFlow(draft: $draft) { step = .main }
            }
        }
        .animation(.snappy(duration: 0.2), value: step)
    }

    private var main: some View {
        Panel(title: draft.original == nil ? "Add expense" : "Edit expense") {
            if let by = draft.original?.addedBy, by != Store.me {
                Callout(icon: "bell", text: "\(store.name(by)) added this expense. \(store.name(by)) will be notified.")
            }
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    amount
                    Spacer(minLength: 0)
                    Button(splitText) { step = .split }.buttonStyle(.pill).accessibilityLabel("Split, \(splitText)")
                }
                if tried && draft.cents == nil { ErrorLine(draft.problem(store) ?? "") }
                result
            }
            if draft.people(store).count > 1 { faces.padding(.horizontal, -20) }
            if tried && draft.cents != nil, let problem = draft.problem(store) { ErrorLine(problem) }
            Card {
                HStack(spacing: 14) {
                    Button { step = .category } label: { CategoryIcon(id: draft.category) }
                        .buttonStyle(.plain).accessibilityLabel("Category, \(Category.named(draft.category).name)")
                    VStack(alignment: .leading, spacing: 0) {
                        TextField("", text: $draft.title, prompt: Text("What was it for?").foregroundStyle(Color.muted))
                            .textFieldStyle(.plain).font(.strong).focused($titleFocused).submitLabel(.done).frame(minHeight: 30)
                            .onChange(of: draft.title) { _, text in
                                if !draft.pickedCategory { draft.category = Category.guess(text) ?? "general" }
                            }
                        Button { step = .date } label: {
                            Text("\(Category.named(draft.category).name), \(Calendar.current.isDateInToday(draft.date) ? "today" : draft.date.day)").font(.small).foregroundStyle(Color.muted).frame(minHeight: 26).contentShape(.rect)
                        }
                        .buttonStyle(.plain).accessibilityHint("Changes the date")
                    }
                }
                .padding(.horizontal, 16).frame(minHeight: 72)
                Button { step = .payer } label: {
                    HStack(spacing: 14) {
                        Avatar(id: draft.payer, size: 44).frame(width: 56)
                        Text("Paid by \(draft.paid.isEmpty ? store.object(draft.payer) : payerText)").font(.strong)
                        Spacer(minLength: 8)
                        if let cents = draft.cents { Text(Money.plain(cents, draft.currency)).font(.strong).monospacedDigit() }
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.muted)
                    }
                    .padding(.horizontal, 16).frame(minHeight: 60)
                }
                .buttonStyle(.row)
                more(draft.group == nil ? "person.2" : "square.3.layers.3d", draft.group == nil ? "With" : "Group", placeText, .place)
                Rule()
                more("calendar", "Date", Calendar.current.isDateInToday(draft.date) ? "Today" : draft.date.day, .date)
                more("repeat", "Repeat", draft.repeats.rawValue.capitalized, .repeats)
                more("doc.text.viewfinder", "Receipt", draft.receipt ? "Added" : "None", .receipt)
            }
        } bottom: {
            VStack(spacing: 0) {
                Color.line.frame(height: 1)
                HStack(spacing: 10) {
                    Button(draft.notes.isEmpty ? "Add a note" : "Edit note") { step = .notes }.buttonStyle(.quiet)
                    Button("Save", action: save).buttonStyle(.main).accessibilityLabel(draft.original == nil ? "Save expense" : "Save changes")
                }
                .padding(.horizontal, 20).padding(.vertical, 10)
                // The system keyboard takes this place while you type the title.
                if !titleFocused { NumberPad(text: $draft.amount, digits: Currency.named(draft.currency).digits) }
            }
            .padding(.bottom, titleFocused ? 0 : phone.bottom).background(Color.ground)
        }
    }

    /// The number fills from the pad below. A tap on the code changes the currency.
    private var amount: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(draft.amount.isEmpty ? "0" : draft.amount).foregroundStyle(draft.amount.isEmpty ? Color.muted : .ink).contentTransition(.numericText())
                .accessibilityLabel("Amount").accessibilityValue(draft.amount.isEmpty ? "Empty" : draft.amount)
            Button { step = .currency } label: { Text(draft.currency).foregroundStyle(Color(hex: 0x8A9593)) }
                .buttonStyle(.plain).accessibilityLabel("Currency, \(draft.currency)")
        }
        .font(.face(68, .bold)).tracking(-2).monospacedDigit().lineLimit(1).minimumScaleFactor(0.4)
    }

    private func more(_ icon: String, _ title: String, _ value: String, _ next: Step) -> some View {
        Button { step = next } label: {
            HStack(spacing: 14) {
                RoundIcon(icon).frame(width: 56)
                Text(title).font(.strong)
                Spacer(minLength: 8)
                Text(value).font(.small).foregroundStyle(Color.muted).lineLimit(1)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.muted)
            }
            .padding(.horizontal, 16).frame(minHeight: 60)
        }
        .buttonStyle(.row)
    }

    /// Everyone in the expense with their share. In an equal split a tap leaves someone out.
    private var faces: some View {
        let shares = draft.cents == nil ? nil : try? draft.shares(store).get()
        return ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 4) {
                ForEach(draft.people(store), id: \.self) { person in
                    let on = draft.included.contains(person)
                    let share = on ? shares.map { Money.plain($0[person] ?? 0, draft.currency) } : "Not in"
                    Button {
                        guard draft.mode == .equal else { step = .split; return }
                        withAnimation(.snappy(duration: 0.2)) { if draft.included.remove(person) == nil { draft.included.insert(person) } }
                    } label: {
                        VStack(spacing: 4) {
                            Avatar(id: person, size: 48).opacity(on ? 1 : 0.35)
                                .overlay(alignment: .bottomTrailing) {
                                    if on && draft.mode == .equal { Image(systemName: "checkmark.circle.fill").font(.system(size: 17)).foregroundStyle(.white, Color.brand).background(Color.card, in: .circle).offset(x: 4, y: 3) }
                                }
                            Text(store.name(person)).font(.face(13, .semibold)).lineLimit(1)
                            Text(share ?? " ").font(.caption13).monospacedDigit().foregroundStyle(Color.muted).lineLimit(1).contentTransition(.numericText())
                        }
                        .frame(minWidth: 84).padding(.vertical, 4).contentShape(.rect)
                    }
                    .buttonStyle(.plain).accessibilityLabel("\(store.name(person)), \(share ?? "no amount yet")").accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(.horizontal, 8)
        }
        .scrollIndicators(.never)
    }

    private var placeText: String {
        if let group = store.group(draft.group) { return group.name }
        return draft.others.isEmpty ? "Choose" : draft.others.sorted().map(store.name).joined(separator: ", ")
    }
    private var payerText: String { draft.paid.isEmpty ? store.name(draft.payer) : "\(draft.paidAmounts.count) people" }
    private var splitText: String {
        let count = draft.included.count
        return switch draft.mode {
        case .equal: count == draft.people(store).count ? "Equally" : "Equally, \(count) people"
        case .exact: "Exact amounts"
        case .percent: "Percentages"
        case .shares: "Shares"
        case .adjust: "Adjusted"
        }
    }

    private func balance(with entry: Entry) -> (now: Int, next: Int) {
        let now = store.ledger(draft.group, draft.currency).totals(for: Store.me).net
        let old = draft.original.map { $0.group == draft.group && $0.currency == draft.currency ? $0.change(for: Store.me) : 0 } ?? 0
        return (now, now - old + entry.change(for: Store.me))
    }

    /// What saving will do to your balance.
    @ViewBuilder private var result: some View {
        if let entry = draft.entry(store) {
            let (now, next) = kept ?? balance(with: entry)
            VStack(alignment: .leading, spacing: 2) {
                if draft.original == nil || now != next {
                    HStack(spacing: 6) {
                        Text("Your balance \(Money.signed(now, draft.currency))")
                        Image(systemName: "arrow.right").font(.system(size: 12, weight: .bold)).accessibilityLabel("to")
                        Text(Money.signed(next, draft.currency)).contentTransition(.numericText())
                    }
                    .font(.strong).monospacedDigit().foregroundStyle(Color.brand).lineLimit(1).minimumScaleFactor(0.7)
                }
                if let odd = oddCent(entry) { Text(odd).font(.caption13).foregroundStyle(Color.muted) }
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func oddCent(_ entry: Entry) -> String? {
        guard draft.mode == .equal, case let .expense(_, shares) = entry.kind, let most = shares.values.max(), let least = shares.values.min(), most != least else { return nil }
        let extra = shares.filter { $0.value == most }.map(\.key)
        return extra.count == 1 ? "\(store.name(extra[0])) \(extra[0] == Store.me ? "take" : "takes") the odd cent." : "\(extra.count) people take one extra cent."
    }

    private func save() {
        tried = true
        guard let entry = draft.entry(store) else {
            // The message may sit under the keyboard.
            if draft.cents != nil { Keyboard.hide() }
            return
        }
        kept = balance(with: entry)
        if let original = draft.original {
            let changed = store.update(entry)
            router.close()
            if changed { router.say("Changes saved") { store.restore(old: original) } }
        } else {
            store.add(entry)
            router.close()
            router.say(store.data.offline ? "Saved. Waiting to sync." : "Expense saved", icon: store.data.offline ? "clock" : "checkmark") { store.forget([entry.id]) }
        }
    }
}

/// Digits for the amount, so the split stays in view while you type.
private struct NumberPad: View {
    @Binding var text: String
    /// Decimals of the currency. Yen and dong have none.
    let digits: Int
    var body: some View {
        VStack(spacing: 0) {
            ForEach([["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], [digits == 0 ? "" : ".", "0", "<"]], id: \.self) { keys in
                HStack(spacing: 0) {
                    ForEach(keys, id: \.self) { key in
                        if key.isEmpty { Color.clear.frame(maxWidth: .infinity).frame(height: 52) } else {
                            Button { press(key) } label: {
                                ZStack { if key == "<" { Image(systemName: "delete.left").font(.system(size: 22, weight: .medium)) } else { Text(key).font(.face(27, .medium)) } }
                                    .frame(maxWidth: .infinity).frame(height: 52).contentShape(.rect)
                            }
                            .buttonStyle(PadKey()).accessibilityLabel(key == "<" ? "Delete" : key == "." ? "Decimal point" : key)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 12)
    }

    private struct PadKey: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label.background(configuration.isPressed ? Color.soft : .clear, in: .rect(cornerRadius: 16))
        }
    }

    private func press(_ key: String) {
        var next = text
        switch key {
        case "<": next = String(next.dropLast())
        case ".":
            guard !next.contains(".") else { return }
            next = next.isEmpty ? "0." : next + "."
        default:
            if let dot = next.firstIndex(of: "."), next.distance(from: dot, to: next.endIndex) > digits { return }
            guard next.count < 10 else { return }
            next = next == "0" ? key : next + key
        }
        withAnimation(.snappy(duration: 0.15)) { text = next }
    }
}

private struct PayerStep: View {
    @Binding var draft: Draft
    let back: () -> Void
    @Environment(Store.self) private var store
    var body: some View {
        Panel(title: "Paid by", back: back) {
            let people = draft.people(store)
            Card {
                ForEach(people, id: \.self) { person in
                    CheckRow(title: store.name(person), checked: draft.paid.isEmpty && draft.payer == person) { Avatar(id: person) } action: {
                        draft.payer = person; draft.paid = [:]; back()
                    }
                }
            }
            SectionTitle("More than one person paid").padding(.top, -12)
            Card {
                ForEach(people, id: \.self) { person in
                    PersonAmount(person: person, symbol: Currency.named(draft.currency).symbol, text: Binding { draft.paid[person] ?? "" } set: { value in
                        if draft.paid.isEmpty && value.isEmpty { return }
                        draft.paid[person] = value.isEmpty ? nil : value
                    })
                }
            }
            if !draft.paid.isEmpty && draft.paidLeft != 0 {
                ErrorLine("\(Money.plain(draft.paidLeft, draft.currency)) \(draft.paidLeft > 0 ? "left to assign." : "too much.")")
            }
        } bottom: {
            Dock { Button("Done", action: back).buttonStyle(.main).disabled(!draft.paid.isEmpty && draft.paidLeft != 0) }
        }
    }
}

struct PersonAmount: View {
    let person: String
    let symbol: String
    var suffix = false
    var hint = "0"
    @Binding var text: String
    var note: String?
    @Environment(Store.self) private var store
    var body: some View {
        HStack(spacing: 12) {
            Avatar(id: person)
            VStack(alignment: .leading, spacing: 2) {
                Text(store.name(person)).font(.face(16, .medium))
                if let note { Text(note).font(.small).monospacedDigit().foregroundStyle(Color.muted) }
            }
            Spacer(minLength: 8)
            HStack(spacing: 4) {
                if !suffix { Text(symbol).foregroundStyle(Color.muted) }
                TextField("", text: $text, prompt: Text(hint).foregroundStyle(Color.muted)).textFieldStyle(.plain).multilineTextAlignment(.trailing)
                    .monospacedDigit().amountKeyboard().accessibilityLabel("\(store.name(person)), \(symbol)")
                if suffix { Text(symbol).foregroundStyle(Color.muted) }
            }
            .font(.face(16, .medium)).padding(.horizontal, 10).frame(width: 118, height: 44)
            .background(Color.pressed, in: .rect(cornerRadius: 10))
        }
        .padding(.horizontal, 16).padding(.vertical, 8)
    }
}

private struct SplitStep: View {
    @Binding var draft: Draft
    let back: () -> Void
    @Environment(Store.self) private var store
    private let modes: [(Split.Mode, String)] = [(.equal, "="), (.exact, "1.23"), (.percent, "%"), (.shares, "Shares"), (.adjust, "+/−")]

    var body: some View {
        let people = draft.people(store)
        let shares = try? draft.shares(store).get()
        Panel(title: "Split", back: back) {
            if people.count == 2, let other = people.first(where: { $0 != Store.me }) {
                Card {
                    quick("You paid, split equally", payer: Store.me, owing: nil, other)
                    quick("You are owed the full amount", payer: Store.me, owing: other, other)
                    quick("\(store.name(other)) paid, split equally", payer: other, owing: nil, other)
                    quick("\(store.name(other)) is owed the full amount", payer: other, owing: Store.me, other)
                }
                SectionTitle("More options").padding(.top, -12)
            }
            Segments(options: modes, selection: Binding { draft.mode } set: { mode in
                draft.mode = mode; draft.typed = [:]; draft.included = Set(people)
            })
            Text(help).font(.small).foregroundStyle(Color.muted)
            Card {
                ForEach(people, id: \.self) { person in
                    let share = Money.plain(shares?[person] ?? 0, draft.currency)
                    switch draft.mode {
                    case .equal:
                        CheckRow(title: store.name(person), detail: draft.included.contains(person) ? share : "Not included", checked: draft.included.contains(person)) { Avatar(id: person) } action: {
                            if draft.included.remove(person) == nil { draft.included.insert(person) }
                        }
                    case .exact: PersonAmount(person: person, symbol: Currency.named(draft.currency).symbol, text: typed(person))
                    case .percent: PersonAmount(person: person, symbol: "%", suffix: true, text: typed(person), note: shares == nil ? nil : share)
                    case .shares: PersonAmount(person: person, symbol: "×", hint: "1", text: typed(person), note: shares == nil ? nil : share)
                    case .adjust: PersonAmount(person: person, symbol: "+", text: typed(person), note: shares == nil ? nil : share)
                    }
                }
            }
            if draft.cents == nil {
                Callout(icon: "info.circle", text: "Enter the amount first to see each share.")
            } else if case let .failure(problem) = draft.shares(store) {
                ErrorLine(Draft.text(problem, draft.currency))
            } else {
                Label("The full \(Money.plain(draft.cents ?? 0, draft.currency)) is split.", systemImage: "checkmark.circle.fill").font(.face(14, .medium)).foregroundStyle(Color.owed)
            }
        } bottom: {
            Dock { Button("Done", action: back).buttonStyle(.main).disabled(draft.cents != nil && shares == nil) }
        }
    }

    private func typed(_ person: String) -> Binding<String> {
        Binding { draft.typed[person] ?? "" } set: { draft.typed[person] = $0.isEmpty ? nil : $0 }
    }

    private var help: String {
        switch draft.mode {
        case .equal: "Choose who shares it. Everyone pays the same."
        case .exact: "Type what each person owes."
        case .percent: "Type each person’s percentage. The total must be 100%."
        case .shares: "Good for families or nights stayed: 2 shares pay twice as much as 1."
        case .adjust: "Type what someone owes on top. The rest is split equally."
        }
    }

    /// `owing` pays everything; nil splits equally.
    private func quick(_ title: String, payer: String, owing: String?, _ other: String) -> some View {
        let sharing: Set<String> = owing.map { [$0] } ?? [Store.me, other]
        let on = draft.mode == .equal && draft.payer == payer && draft.paid.isEmpty && draft.included == sharing
        let owed = (draft.cents ?? 0) / (owing == nil ? 2 : 1)
        let detail = draft.cents == nil ? nil : payer == Store.me ? "\(store.name(other)) owes you \(Money.plain(owed, draft.currency))" : "You owe \(store.name(other)) \(Money.plain(owed, draft.currency))"
        return CheckRow(title: title, detail: detail, checked: on) {
            draft.mode = .equal; draft.payer = payer; draft.paid = [:]; draft.included = sharing; draft.typed = [:]
        }
    }
}

struct DateStep: View {
    @Binding var date: Date
    let back: () -> Void
    var body: some View {
        Panel(title: "Date", back: back) {
            HStack(spacing: 8) {
                Chip(title: "Today", selected: Calendar.current.isDateInToday(date)) { date = .now }
                Chip(title: "Yesterday", selected: Calendar.current.isDateInYesterday(date)) { date = Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now }
            }
            DatePicker("Date", selection: $date, displayedComponents: .date).datePickerStyle(.graphical).labelsHidden()
                .frame(maxWidth: .infinity).padding(12).cardShape()
        } bottom: {
            Dock { Button("Done", action: back).buttonStyle(.main) }
        }
    }
}

struct CategoryStep: View {
    let selected: String
    let pick: (String) -> Void
    let back: () -> Void
    @State private var search = ""
    var body: some View {
        Panel(title: "Category", back: back) {
            SearchField(text: $search, hint: "Search categories")
            let found = Category.all.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) }
            if found.isEmpty { Callout(icon: "magnifyingglass", text: "No category matches “\(search)”.") }
            ForEach(found.map(\.section).reduce(into: [String]()) { if !$0.contains($1) { $0.append($1) } }, id: \.self) { section in
                VStack(alignment: .leading, spacing: 8) {
                    Text(section).font(.face(21, .bold))
                    Card {
                        ForEach(found.filter { $0.section == section }) { category in
                            CheckRow(title: category.name, checked: category.id == selected) { CategoryIcon(id: category.id) } action: { pick(category.id) }
                        }
                    }
                }
            }
        }
    }
}

private struct PlaceStep: View {
    @Binding var draft: Draft
    let back: () -> Void
    @State private var search = ""
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        Panel(title: "Group or people", back: back) {
            SearchField(text: $search, hint: "Search groups and friends")
            let groups = store.groups.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) }
            let friends = store.friends.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) }
            if !groups.isEmpty {
                Text("Groups").font(.face(21, .bold))
                Card {
                    ForEach(groups) { group in
                        CheckRow(title: group.name, detail: "\(group.members.count) people", checked: draft.group == group.id) { GroupIcon(group: group, size: 40) } action: {
                            draft.group = group.id; draft.others = []; draft.currency = group.currency
                            draft.resetPeople(store); back()
                        }
                    }
                }
            }
            if !friends.isEmpty {
                Text("People, outside any group").font(.face(21, .bold))
                Card {
                    ForEach(friends) { friend in
                        CheckRow(title: friend.name, detail: friend.joined ? nil : "Invited", checked: draft.group == nil && draft.others.contains(friend.id)) { Avatar(id: friend.id) } action: {
                            draft.group = nil
                            if draft.others.remove(friend.id) == nil { draft.others.insert(friend.id) }
                            draft.resetPeople(store)
                        }
                    }
                }
            }
            if groups.isEmpty && friends.isEmpty {
                EmptyState(art: "cheers", title: "Nobody here yet", text: "Add a friend to share this expense with.") {
                    Button("Add friend") { router.show(.addFriend) }.buttonStyle(.main)
                }
            }
        } bottom: {
            Dock { Button("Done", action: back).buttonStyle(.main) }
        }
    }
}

struct NotesStep: View {
    @Binding var text: String
    let back: () -> Void
    @FocusState private var focused: Bool
    var body: some View {
        Panel(title: "Notes", back: back) {
            TextEditor(text: $text).font(.text).scrollContentBackground(.hidden).focused($focused).frame(height: 180).padding(12).cardShape()
                .accessibilityLabel("Notes")
            Text("Everyone in this expense can read the notes.").font(.small).foregroundStyle(Color.muted)
        } bottom: {
            Dock { Button("Done", action: back).buttonStyle(.main) }
        }
        .onAppear { focused = true }
    }
}

private struct RepeatStep: View {
    @Binding var repeats: Repeats
    let back: () -> Void
    var body: some View {
        Panel(title: "Repeat", back: back) {
            Card {
                ForEach(Repeats.allCases, id: \.self) { option in
                    CheckRow(title: option.rawValue.capitalized, checked: option == repeats) { repeats = option; back() }
                }
            }
            Callout(icon: "info.circle", text: "The prototype marks the expense as repeating. It does not add the next one by itself.")
        }
    }
}

struct CurrencyList: View {
    let selected: String
    var back: (() -> Void)?
    let pick: (String) -> Void
    @State private var search = ""
    var body: some View {
        Panel(title: "Currency", back: back) {
            SearchField(text: $search, hint: "Search by name or code")
            let found = Currency.all.filter { search.isEmpty || ($0.name + " " + $0.code).localizedCaseInsensitiveContains(search) }
            if found.isEmpty { Callout(icon: "magnifyingglass", text: "No currency matches “\(search)”.") }
            Card {
                ForEach(found) { currency in
                    CheckRow(title: currency.name, detail: "\(currency.code), \(currency.symbol)", checked: currency.code == selected) { pick(currency.code) }
                }
            }
        }
    }
}
