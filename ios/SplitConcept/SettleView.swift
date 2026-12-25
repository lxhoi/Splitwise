import SwiftUI
import TripLedger

struct SettleView: View {
    @Environment(TripStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var picked = 0
    @State private var showsOriginal = false

    var body: some View {
        let ledger = store.ledger
        let mine = ledger.fewestRoutes.filter { $0.from == store.me || $0.to == store.me }
        /* Empty for a moment while the page closes after a payment. */
        if mine.isEmpty {
            Color.clear
        } else {
            content(ledger, mine, mine[min(picked, mine.count - 1)])
        }
    }

    private func content(_ ledger: Ledger, _ mine: [Ledger.Route], _ route: Ledger.Route) -> some View {
        let iPay = route.from == store.me
        let other = iPay ? route.to : route.from
        let headline = iPay ? "You pay \(store.name(other))" : "\(store.name(other)) pays you"
        return VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    BigAmount(label: headline, text: Money.plain(route.amount), color: iPay ? .owe : .back)
                    if mine.count > 1 {
                        Picker("Payment", selection: $picked) {
                            ForEach(mine.indices, id: \.self) { index in
                                Text("\(store.name(iPay ? mine[index].to : mine[index].from)) \(Money.short(mine[index].amount))")
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    reasons(ledger, mine, other: other, iPay: iPay, headline: headline)
                    routes(ledger)
                }
                .padding(20)
            }
            Dock {
                Text(iPay ? "This records a payment. Send the money first." : "This records a payment. Check that the money arrived.")
                    .font(.footnote).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading)
                Button(iPay ? "I’ve paid \(store.name(other)) \(Money.plain(route.amount))" : "I’ve received \(Money.plain(route.amount))") {
                    record(route, iPay: iPay, other: other)
                }
                .buttonStyle(MainButtonStyle())
            }
        }
        .navigationTitle("Settle up")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func record(_ route: Ledger.Route, iPay: Bool, other: String) {
        let title = iPay ? "You paid \(store.name(other))" : "\(store.name(other)) paid you"
        dismiss()
        store.add(Entry(title: title, symbol: "arrow.right", amount: route.amount, kind: .payment(from: route.from, to: route.to)),
                  notice: "Payment recorded")
    }

    private func reasons(_ ledger: Ledger, _ mine: [Ledger.Route], other: String, iPay: Bool, headline: String) -> some View {
        let sign = iPay ? 1 : -1
        let total = mine.reduce(0) { $0 + $1.amount }
        let debts = store.others.map { ledger.debt(of: store.me, to: $0.id) }.filter { $0.amount != 0 }
            .sorted { $0.other == other && $1.other != other }
        return VStack(alignment: .leading, spacing: 10) {
            Text("How we got \(Money.plain(total))").font(.headline)
            ForEach(debts) { debt in
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(reason(debt, other: other, iPay: iPay, single: mine.count == 1))
                        Text(debt.parts.map { "\($0.title) \($0.amount * sign < 0 ? "−" : "")\(Money.short($0.amount))" }.joined(separator: ", "))
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text((debt.amount * sign < 0 ? "−" : "") + Money.plain(debt.amount)).fontWeight(.semibold)
                }
                .accessibilityElement(children: .combine)
                Divider()
            }
            AmountRow(label: mine.count == 1 ? headline : iPay ? "You owe in total" : "You get back in total", cents: total)
                .fontWeight(.semibold)
        }
        .monospacedDigit()
    }

    private func reason(_ debt: Ledger.Debt, other: String, iPay: Bool, single: Bool) -> String {
        if debt.amount > 0 { return "You owe \(store.name(debt.other))" }
        let rerouted = iPay && single && debt.other != other
        return "\(store.name(debt.other)) owes you" + (rerouted ? ", and pays \(store.name(other)) instead" : "")
    }

    private func routes(_ ledger: Ledger) -> some View {
        let fewest = ledger.fewestRoutes, original = ledger.originalRoutes
        return VStack(alignment: .leading, spacing: 10) {
            Text("Who pays whom").font(.headline)
            Picker("Routes", selection: $showsOriginal.animation(.snappy)) {
                Text("Fewest: \(fewest.count) payments").tag(false)
                Text("Original: \(original.count)").tag(true)
            }
            .pickerStyle(.segmented)
            RouteMap(routes: showsOriginal ? original : fewest, people: store.people, me: store.me)
            Text("Everyone ends up paying or getting back the same amount either way.")
                .font(.footnote).foregroundStyle(.secondary)
        }
    }
}

/// Arrows between the four people of the trip.
struct RouteMap: View {
    let routes: [Ledger.Route]
    let people: [Person]
    let me: String

    /// Unit positions: left, right, top, bottom.
    private static let spots = [CGPoint(x: 0.12, y: 0.5), CGPoint(x: 0.88, y: 0.5), CGPoint(x: 0.5, y: 0.14), CGPoint(x: 0.5, y: 0.86)]

    var body: some View {
        Canvas { context, size in
            let at = Dictionary(uniqueKeysWithValues: zip(people.map(\.id), Self.spots).map {
                ($0, CGPoint(x: $1.x * size.width, y: $1.y * size.height))
            })
            var labels: [(String, CGPoint, Bool)] = []
            for route in routes {
                guard let a = at[route.from], let b = at[route.to] else { continue }
                let length = hypot(b.x - a.x, b.y - a.y)
                let u = CGVector(dx: (b.x - a.x) / length, dy: (b.y - a.y) / length)
                let start = CGPoint(x: a.x + u.dx * 26, y: a.y + u.dy * 26)
                let tip = CGPoint(x: b.x - u.dx * 28, y: b.y - u.dy * 28)
                let neck = CGPoint(x: tip.x - u.dx * 7, y: tip.y - u.dy * 7)
                let path = Path { p in
                    p.move(to: start); p.addLine(to: tip)
                    p.move(to: CGPoint(x: neck.x - u.dy * 5, y: neck.y + u.dx * 5))
                    p.addLine(to: tip)
                    p.addLine(to: CGPoint(x: neck.x + u.dy * 5, y: neck.y - u.dx * 5))
                }
                let isMine = route.from == me || route.to == me
                context.stroke(path, with: .color(isMine ? .brand : .secondary), lineWidth: isMine ? 2.5 : 1.5)
                /* The two straight arrows cross in the middle, so their labels sit off centre. */
                let k = abs(u.dx) > 0.99 || abs(u.dy) > 0.99 ? 0.3 : 0.5
                labels.append((Money.short(route.amount), CGPoint(x: a.x + (b.x - a.x) * k, y: a.y + (b.y - a.y) * k), isMine))
            }
            for (text, point, isMine) in labels {
                let label = context.resolve(Text(text).font(.system(size: 13, weight: .semibold)).monospacedDigit()
                    .foregroundStyle(isMine ? Color.brand : .primary))
                let box = label.measure(in: size)
                let rect = CGRect(x: point.x - box.width / 2 - 4, y: point.y - box.height / 2 - 1, width: box.width + 8, height: box.height + 2)
                context.fill(Path(rect), with: .style(.background))
                context.draw(label, at: point)
            }
            for person in people {
                guard let point = at[person.id] else { continue }
                context.fill(Path(ellipseIn: CGRect(x: point.x - 23, y: point.y - 23, width: 46, height: 46)), with: .color(.person(person.id)))
                context.draw(Text(person.name).font(.system(size: 13, weight: .semibold)).foregroundStyle(.white), at: point)
            }
        }
        .frame(height: 220)
        .accessibilityElement()
        .accessibilityLabel(routes.map { "\(name($0.from)) to \(name($0.to)), \(Money.plain($0.amount))" }.joined(separator: ". "))
    }

    private func name(_ id: String) -> String { people.first { $0.id == id }?.name ?? id }
}
