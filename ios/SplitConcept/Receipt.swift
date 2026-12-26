import SwiftUI
import TripLedger

/// Add a photo, or scan it, check the items, say who had what, and fill in the split.
/// Scanning is simulated: every scan reads the same sample receipt.
struct ReceiptFlow: View {
    struct Item: Identifiable { var id = UUID(); var name: String; var price: String; var who: Set<String> = [] }
    struct Extra: Identifiable { var id = UUID(); var name: String; var amount: String }
    enum Step: Equatable { case start, reading, items, assign(Int), extras, review }

    @Binding var draft: Draft
    let done: () -> Void
    @State private var step = Step.start
    @State private var items: [Item] = []
    @State private var extras: [Extra] = []
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    private var people: [String] { draft.people(store) }
    private func cents(_ text: String) -> Int { Money.cents(from: text, draft.currency) ?? 0 }
    private func plain(_ value: Int) -> String { Money.plain(value, draft.currency) }
    private var subtotal: Int { items.reduce(0) { $0 + cents($1.price) } }
    private var extra: Int { extras.reduce(0) { $0 + cents($1.amount) * ($1.name == "Discount" ? -1 : 1) } }
    private var total: Int { subtotal + extra }
    private var usable: [Item] { items.filter { cents($0.price) > 0 } }

    /// Each person's items, then tax, tip and discount in proportion to them.
    private var shares: [String: Int] {
        var own: [String: Int] = [:]
        for item in usable {
            for (person, part) in Split.apportion(cents(item.price), weights: people.filter(item.who.contains).map { ($0, 1) }) { own[person, default: 0] += part }
        }
        let weights = people.compactMap { person in own[person].map { (person, $0) } }
        let part = Split.apportion(abs(extra), weights: weights)
        return own.merging(part.mapValues { extra < 0 ? -$0 : $0 }, uniquingKeysWith: +)
    }

    var body: some View {
        switch step {
        case .start: start
        case .reading: reading
        case .items: itemList
        case let .assign(index): assign(index)
        case .extras: extraList
        case .review: review
        }
    }

    private var start: some View {
        Panel(title: "Receipt", back: done) {
            if draft.receipt {
                ReceiptPicture().frame(maxWidth: .infinity)
                Button("Remove receipt") { draft.receipt = false }.buttonStyle(.dangerous)
            } else {
                Card {
                    NavRow(icon: "photo", title: "Attach a photo", detail: "Everyone in the expense can see it") { draft.receipt = true; done() }
                    Rule()
                    NavRow(icon: "doc.text.viewfinder", title: "Scan and split by item", detail: store.isPro ? "Reads the items and the total" : "Included in Pro") {
                        if store.isPro { scan() } else { router.show(.pro("Receipt scanning")) }
                    }
                }
            }
            if draft.receipt && store.isPro { Button("Split by item") { scan() }.buttonStyle(.quiet) }
            Callout(icon: "info.circle", text: "This prototype does not open the camera. It uses one sample receipt.")
        }
    }

    private func scan() {
        step = .reading
        Task {
            try? await Task.sleep(for: .seconds(1.2))
            guard step == .reading else { return }
            let whole = Currency.named(draft.currency).digits == 0
            items = [Item(name: "Shrimp tacos", price: whole ? "1498" : "14.98"), Item(name: "Chicken salad", price: whole ? "1250" : "12.50"), Item(name: "Iced tea", price: whole ? "199" : "1.99")]
            extras = [Extra(name: "Tax", amount: whole ? "192" : "1.92")]
            step = .items
        }
    }

    private var reading: some View {
        Panel(title: "Receipt", back: { step = .start }) {
            VStack(spacing: 20) {
                ReceiptPicture()
                ProgressView()
                Text("Reading the receipt…").font(.strong)
            }
            .frame(maxWidth: .infinity).padding(.top, 24)
        }
    }

    private var itemList: some View {
        Panel(title: "Check the items", back: { step = .start }) {
            Text("Fix anything that was read wrong.").foregroundStyle(Color.muted)
            Card {
                ForEach($items) { $item in
                    HStack(spacing: 8) {
                        TextField("", text: $item.name, prompt: Text("Item name").foregroundStyle(Color.muted)).textFieldStyle(.plain)
                        TextField("", text: $item.price, prompt: Text(Currency.named(draft.currency).zero).foregroundStyle(Color.muted)).textFieldStyle(.plain).multilineTextAlignment(.trailing)
                            .monospacedDigit().amountKeyboard().padding(.horizontal, 10).frame(width: 92, height: 44).background(Color.pressed, in: .rect(cornerRadius: 10))
                            .accessibilityLabel("Price of \(item.name)")
                        IconButton("trash", "Delete \(item.name)") { items.removeAll { $0.id == item.id } }.foregroundStyle(Color.muted)
                    }
                    .padding(.leading, 16).padding(.vertical, 6)
                }
                NavRow(icon: "plus", title: "Add item", chevron: false) { items.append(Item(name: "", price: "")) }
            }
            Card(padded: true) {
                AmountLine(label: "Items", value: plain(subtotal))
                AmountLine(label: "Tax, tip and discount", value: (extra < 0 ? "−" : "") + plain(extra)).padding(.vertical, 8)
                AmountLine(label: "Total", value: plain(total), strong: true)
            }
        } bottom: {
            Dock { Button("Choose who had what") { step = .assign(0) }.buttonStyle(.main).disabled(usable.isEmpty) }
        }
    }

    private func assign(_ index: Int) -> some View {
        let person = people[min(index, people.count - 1)]
        let mine = items.filter { $0.who.contains(person) }.count
        return Panel(title: "\(index + 1) of \(people.count)", back: { step = index == 0 ? .items : .assign(index - 1) }) {
            HStack(spacing: 12) {
                Avatar(id: person, size: 48)
                Text(person == Store.me ? "What did you have?" : "What did \(store.name(person)) have?").font(.heading)
            }
            HStack {
                Text("Include shared items.").font(.small).foregroundStyle(Color.muted)
                Spacer()
                Button(mine == items.count ? "Clear all" : "Select all") {
                    for i in items.indices { if mine == items.count { items[i].who.remove(person) } else { items[i].who.insert(person) } }
                }
                .buttonStyle(.textLink)
            }
            Card {
                ForEach($items) { $item in
                    CheckRow(title: item.name.isEmpty ? "Item" : item.name, detail: plain(cents(item.price)) + (item.who.isEmpty ? "" : ", " + people.filter(item.who.contains).map(store.name).joined(separator: ", ")),
                             checked: item.who.contains(person)) {
                        if item.who.remove(person) == nil { item.who.insert(person) }
                    }
                }
            }
        } bottom: {
            Dock {
                Button(index + 1 < people.count ? "Next person" : "Continue") { step = index + 1 < people.count ? .assign(index + 1) : .extras }.buttonStyle(.main)
            }
        }
    }

    private var extraList: some View {
        Panel(title: "Tax, tip and discount", back: { step = .assign(people.count - 1) }) {
            Text("Shared in proportion to what each person had.").foregroundStyle(Color.muted)
            Card {
                AmountLine(label: "Items", value: plain(subtotal)).padding(16)
                ForEach($extras) { $line in
                    HStack(spacing: 8) {
                        Button {
                            router.menu = ActionMenu(title: "Type", items: ["Tip", "Tax", "Service charge", "Discount", "Other"].map { name in
                                .init(title: name, checked: name == line.name) { line.name = name }
                            })
                        } label: {
                            HStack { Text(line.name).font(.brico(16, .medium)); Image(systemName: "chevron.down").font(.system(size: 12, weight: .bold)) }.frame(minHeight: 44).contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        Spacer()
                        Text(line.name == "Discount" ? "−" : "+").foregroundStyle(Color.muted)
                        TextField("", text: $line.amount, prompt: Text(Currency.named(draft.currency).zero).foregroundStyle(Color.muted)).textFieldStyle(.plain).multilineTextAlignment(.trailing)
                            .monospacedDigit().amountKeyboard().padding(.horizontal, 10).frame(width: 92, height: 44).background(Color.pressed, in: .rect(cornerRadius: 10))
                            .accessibilityLabel("\(line.name) amount")
                        IconButton("trash", "Delete \(line.name)") { extras.removeAll { $0.id == line.id } }.foregroundStyle(Color.muted)
                    }
                    .padding(.leading, 16).padding(.vertical, 4)
                }
                NavRow(icon: "plus", title: "Add a line", chevron: false) { extras.append(Extra(name: "Tip", amount: "")) }
                Rule()
                AmountLine(label: "Total", value: plain(total), strong: true).padding(16)
            }
            if total <= 0 { ErrorLine("The discount is larger than the items.") }
        } bottom: {
            Dock { Button("Review") { step = .review }.buttonStyle(.main).disabled(total <= 0) }
        }
    }

    private var review: some View {
        let open = usable.filter(\.who.isEmpty)
        let shares = shares
        return Panel(title: "Review", back: { step = .extras }) {
            if !open.isEmpty {
                ErrorLine("Nobody has: \(open.map(\.name).joined(separator: ", ")).")
                Button("Choose who had it") { step = .assign(0) }.buttonStyle(.quiet)
            }
            Card {
                ForEach(people, id: \.self) { person in
                    HStack(spacing: 12) {
                        Avatar(id: person)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(store.name(person)).font(.strong)
                            Text(usable.filter { $0.who.contains(person) }.map(\.name).joined(separator: ", ")).font(.small).foregroundStyle(Color.muted)
                        }
                        Spacer()
                        Text(plain(shares[person] ?? 0)).font(.strong).monospacedDigit()
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                }
                Rule()
                AmountLine(label: "Total", value: plain(total), strong: true).padding(16)
            }
        } bottom: {
            Dock {
                Button("Use this split") {
                    if draft.title.isEmpty { draft.title = "Harbor Lane Cafe"; if !draft.pickedCategory { draft.category = "dining" } }
                    draft.amount = Money.editable(total, draft.currency)
                    draft.mode = .exact; draft.included = Set(shares.keys); draft.paid = [:]
                    draft.typed = shares.mapValues { Money.editable($0, draft.currency) }
                    draft.receipt = true
                    done()
                }
                .buttonStyle(.main).disabled(!open.isEmpty)
            }
        }
    }
}

/// A drawn stand-in for a receipt photo.
struct ReceiptPicture: View {
    var width: CGFloat = 170
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("HARBOR LANE CAFE").font(.system(size: 11, weight: .bold, design: .monospaced)).frame(maxWidth: .infinity)
            ForEach([("Shrimp tacos", "14.98"), ("Chicken salad", "12.50"), ("Iced tea", "1.99"), ("Tax", "1.92"), ("TOTAL", "31.39")], id: \.0) { name, price in
                HStack { Text(name); Spacer(); Text(price) }.font(.system(size: 10, weight: name == "TOTAL" ? .bold : .regular, design: .monospaced))
            }
        }
        .lineLimit(1).minimumScaleFactor(0.5)
        .padding(14).frame(width: width).background(Color(hex: 0xFFFDF6)).overlay { Rectangle().stroke(Color.line) }
        .accessibilityElement(children: .ignore).accessibilityLabel("Receipt photo, sample")
    }
}
