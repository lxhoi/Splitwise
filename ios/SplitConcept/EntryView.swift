import SwiftUI
import TripLedger

struct EntryView: View {
    let id: UUID
    @State private var comment = ""
    @Environment(\.phone) private var phone
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    var body: some View {
        if let entry = store.entry(id) {
            Screen(title: entry.isPayment ? "Payment" : "Expense") {
                VStack(alignment: .leading, spacing: 16) {
                    if entry.isDeleted { deleted(entry) }
                    head(entry)
                    if entry.isPayment { payment(entry) } else { people(entry) }
                    if !entry.notes.isEmpty { block("Notes") { Text(entry.notes).padding(16) } }
                    if entry.receipt { block("Receipt") { ReceiptPicture().frame(maxWidth: .infinity).padding(16) } }
                    if !entry.isPayment && !entry.isDeleted { trend(entry) }
                    history(entry)
                    comments(entry)
                }
                .padding(.horizontal, 20).padding(.top, 8)
            } trailing: {
                if !entry.isDeleted {
                    IconButton("trash", "Delete") { confirmDelete(entry) }
                    IconButton("pencil", "Edit") { router.show(entry.isPayment ? .editPayment(id) : .editExpense(id)) }
                }
            } bottom: {
                writer
            }
        } else {
            Screen(title: "Expense") { EmptyState(icon: "questionmark.folder", title: "This is gone", text: "The expense or its group was removed.") { EmptyView() }.padding(20) }
        }
    }

    private func deleted(_ entry: Entry) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("\(store.name(entry.deletedBy ?? "")) deleted this. It no longer counts.", systemImage: "trash").font(.strong)
            Button("Restore") {
                router.dialog = Dialog(title: "Restore this \(entry.isPayment ? "payment" : "expense")?", message: "It will count in everyone’s balance again.", confirm: "Restore") {
                    store.setDeleted(id, false)
                    router.say("Restored") { store.setDeleted(id, true) }
                }
            }
            .buttonStyle(.main)
        }
        .padding(16).cardShape()
    }

    private func head(_ entry: Entry) -> some View {
        let change = entry.change(for: Store.me)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                if entry.isPayment {
                    Image(systemName: "arrow.left.arrow.right").font(.system(size: 20, weight: .semibold)).frame(width: 48, height: 48).background(.white.opacity(0.14), in: .rect(cornerRadius: 14))
                } else {
                    CategoryIcon(id: entry.category, size: 48).background(.white, in: .rect(cornerRadius: 14))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.isPayment ? paymentTitle(entry) : entry.title).font(.heading)
                    Text("\(entry.date.day), \(store.place(entry.group))").font(.small).foregroundStyle(.white.opacity(0.85))
                }
            }
            BigAmount(Money.plain(entry.amount, entry.currency), size: 48).strikethrough(entry.isDeleted)
            if !entry.isDeleted && change != 0, let line = store.ledger(entry.group, entry.currency).lines(for: Store.me).first(where: { $0.id == id }) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Your balance \(entry.group == nil ? "outside groups" : "in \(store.place(entry.group))")").font(.small).foregroundStyle(.white.opacity(0.85))
                    HStack(spacing: 8) {
                        Text(Money.signed(line.balance - change, entry.currency)).foregroundStyle(Color.balanceOnDark(line.balance - change))
                        Image(systemName: "arrow.right").font(.system(size: 13, weight: .bold)).accessibilityLabel("to")
                        Text(Money.signed(line.balance, entry.currency)).foregroundStyle(Color.balanceOnDark(line.balance))
                    }
                    .font(.heading).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
                }
                .padding(12).frame(maxWidth: .infinity, alignment: .leading).background(.white.opacity(0.1), in: .rect(cornerRadius: 12))
                .accessibilityElement(children: .combine)
            }
            HStack(spacing: 8) {
                Text("Added by \(store.object(entry.addedBy)), \(entry.addedAt.day)").font(.caption13).foregroundStyle(.white.opacity(0.85))
                if entry.repeats != .never { Tag(text: "Repeats \(entry.repeats.rawValue)", color: .white) }
                if !entry.history.isEmpty { Tag(text: "Edited", color: .white) }
            }
        }
        .foregroundStyle(.white).padding(20).frame(maxWidth: .infinity, alignment: .leading).background(Color.brand, in: .rect(cornerRadius: 16))
    }

    private func paymentTitle(_ entry: Entry) -> String {
        guard case let .payment(from, to) = entry.kind else { return "" }
        return "\(store.name(from)) paid \(store.object(to))"
    }

    @ViewBuilder private func payment(_ entry: Entry) -> some View {
        Callout(icon: "info.circle", text: "This is a record. No money was moved by the app.")
        if case let .payment(from, to) = entry.kind, to == Store.me, !entry.isDeleted {
            Button("I didn’t get this") {
                router.dialog = Dialog(title: "Remove this payment?", message: "\(store.name(from)) will owe you \(Money.plain(entry.amount, entry.currency)) again and will be notified.", confirm: "Remove payment", destructive: true) {
                    store.setDeleted(id, true); router.say("Payment removed") { store.setDeleted(id, false) }
                }
            }
            .buttonStyle(.quiet)
        }
    }

    private func people(_ entry: Entry) -> some View {
        block("Who paid and who owes") {
            ForEach(entry.people.sorted { ($0 == Store.me ? 0 : 1, $0) < ($1 == Store.me ? 0 : 1, $1) }, id: \.self) { person in
                let change = entry.change(for: person), paid = entry.paid(by: person)
                HStack(spacing: 12) {
                    Avatar(id: person)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(store.name(person)).font(.strong)
                        Text((paid > 0 ? "Paid \(Money.plain(paid, entry.currency)). " : "") + "Share \(Money.plain(entry.share(of: person), entry.currency))").font(.small).foregroundStyle(Color.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Text(Money.signed(change, entry.currency)).font(.strong).monospacedDigit().foregroundStyle(Color.balance(change)).layoutPriority(1)
                }
                .padding(.horizontal, 16).padding(.vertical, 10).accessibilityElement(children: .combine)
            }
        }
    }

    /// Spending on this category in the same place, last three months up to this one.
    private func trend(_ entry: Entry) -> some View {
        let calendar = Calendar.current
        let months = (0..<3).reversed().compactMap { calendar.date(byAdding: .month, value: -$0, to: entry.date) }
        let sums = months.map { month in
            store.entries(in: entry.group).filter { !$0.isPayment && $0.category == entry.category && $0.currency == entry.currency && calendar.isDate($0.date, equalTo: month, toGranularity: .month) }.reduce(0) { $0 + $1.amount }
        }
        let most = max(sums.max() ?? 1, 1)
        return block("\(Category.named(entry.category).name) \(store.place(entry.group) == "outside groups" ? "outside groups" : "in \(store.place(entry.group))")") {
            VStack(spacing: 10) {
                ForEach(months.indices, id: \.self) { index in
                    HStack(spacing: 10) {
                        Text(months[index].month.prefix(3)).font(.small).foregroundStyle(Color.muted).frame(width: 34, alignment: .leading)
                        GeometryReader { box in
                            Color.brand.frame(width: max(CGFloat(sums[index]) / CGFloat(most) * box.size.width, 2)).clipShape(.rect(cornerRadius: 4))
                        }
                        .frame(height: 14)
                        Text(Money.short(sums[index], entry.currency)).font(.face(14, .medium)).monospacedDigit().frame(width: 84, alignment: .trailing)
                    }
                    .accessibilityElement(children: .combine)
                }
                if let group = entry.group { Button("View more charts") { router.show(.charts(group)) }.buttonStyle(.textLink) }
            }
            .padding(16)
        }
    }

    @ViewBuilder private func history(_ entry: Entry) -> some View {
        if !entry.history.isEmpty {
            block("What changed") {
                ForEach(entry.history.reversed()) { change in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(store.name(change.author)), \(change.date.ago)").font(.small).foregroundStyle(Color.muted)
                        ForEach(change.lines, id: \.self) { Text($0) }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                }
            }
        }
    }

    private func comments(_ entry: Entry) -> some View {
        block("Comments") {
            if entry.comments.isEmpty { Text("No comments yet.").foregroundStyle(Color.muted).padding(16) }
            ForEach(entry.comments) { comment in
                HStack(alignment: .top, spacing: 10) {
                    Avatar(id: comment.author, size: 32)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(store.name(comment.author)), \(comment.date.ago)").font(.caption13).foregroundStyle(Color.muted)
                        Text(comment.text)
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 10)
            }
        }
    }

    private var writer: some View {
        let text = comment.trimmingCharacters(in: .whitespacesAndNewlines)
        return HStack(spacing: 4) {
            TextField("", text: $comment, prompt: Text("Add a comment").foregroundStyle(Color.muted)).textFieldStyle(.plain).onSubmit(send)
                .padding(.horizontal, 16).frame(height: 44).background(Color.pressed, in: .capsule).accessibilityLabel("Comment")
            IconButton("paperplane.fill", "Send", action: send).foregroundStyle(text.isEmpty ? Color.muted : .brand).disabled(text.isEmpty)
        }
        .padding(.leading, 20).padding(.trailing, 10).padding(.top, 10).padding(.bottom, max(phone.bottom, 10))
        .background(Color.card).overlay(alignment: .top) { Color.line.frame(height: 1) }
    }

    private func send() {
        let text = comment.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        withAnimation { store.comment(id, text) }
        comment = ""
    }

    private func confirmDelete(_ entry: Entry) {
        let change = -entry.change(for: Store.me)
        let effect = change == 0 ? "Your balance stays the same." : "Your balance changes by \(Money.signed(change, entry.currency))."
        let notify = entry.addedBy == Store.me ? "" : " \(store.name(entry.addedBy)) will be notified."
        router.dialog = Dialog(title: "Delete this \(entry.isPayment ? "payment" : "expense")?", message: effect + notify + " You can restore it later from Activity.", confirm: "Delete", destructive: true) {
            store.setDeleted(id, true)
            router.pop()
            router.say("Deleted") { store.setDeleted(id, false) }
        }
    }

    private func block(_ title: String, @ViewBuilder _ content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.face(14, .semibold)).foregroundStyle(Color.muted).accessibilityAddTraits(.isHeader)
            Card { content() }
        }
    }
}
