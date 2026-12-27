import CoreImage
import SwiftUI
import TripLedger

struct FriendsView: View {
    @State private var filter = BalanceFilter.all
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        Screen(title: "Friends", field: .mist, root: true) {
            OverallHeader()
            VStack(alignment: .leading, spacing: 16) {
                if store.friends.isEmpty {
                    EmptyState(art: "cheers", compact: true, title: "Add your first friend", text: "Then you can split a bill in a few taps.") {
                        Button("Add friend") { router.show(.addFriend) }.buttonStyle(.main)
                        Button("Scan a code") { router.show(.scan) }.buttonStyle(.quiet)
                    }
                    .padding(.horizontal, 20)
                } else {
                    FilterChips(filter: $filter)
                    let shown = store.friends.filter { filter.keeps(store.balance(with: $0.id)) }
                    VStack(spacing: 12) {
                        if shown.isEmpty {
                            EmptyState(art: "search", title: "Nobody here", text: "No friend matches “\(filter.rawValue)”.") { Button("Clear filter") { filter = .all }.buttonStyle(.quiet) }
                        } else {
                            Card { ForEach(shown) { row($0) } }
                        }
                        Button { router.show(.addFriend) } label: { Label("Add friend", systemImage: "plus") }.buttonStyle(.quiet)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .padding(.top, 20).sheetTop()
        } trailing: {
            IconButton("magnifyingglass", "Search") { router.show(.search) }
            IconButton("person.badge.plus", "Add friend") { router.show(.addFriend) }
        }
    }

    private func row(_ friend: Friend) -> some View {
        let places = store.places(with: friend.id)
        return Button { router.push(.friend(friend.id)) } label: {
            HStack(alignment: .top, spacing: 12) {
                Avatar(id: friend.id)
                VStack(alignment: .leading, spacing: 2) {
                    Text(friend.name).font(.strong)
                    if !friend.joined { Text("Invited").font(.small).foregroundStyle(Color.muted) }
                    if places.count > 1 {
                        ForEach(places) { place in
                            Text("\(Money.signed(place.amount, place.currency)) \(place.group == nil ? "outside groups" : "in \(store.place(place.group))")").font(.caption13).monospacedDigit().foregroundStyle(Color.muted).lineLimit(1)
                        }
                    } else if let place = places.first {
                        Text(place.group == nil ? "Outside groups" : store.place(place.group)).font(.small).foregroundStyle(Color.muted).lineLimit(1)
                    }
                }
                Spacer(minLength: 8)
                BalanceLabel(purse: store.balance(with: friend.id))
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
        }
        .buttonStyle(.row)
    }
}

struct FriendView: View {
    let id: String
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        if let friend = store.friend(id) {
            let places = store.places(with: id), purse = store.balance(with: id)
            let loose = store.entries(in: nil).filter { $0.people.contains(id) }
            let shared = store.groups.filter { $0.members.contains(id) }
            Screen(title: friend.name, field: .field) {
                BalanceHeader(label: purse.count == 1 ? (purse.values.first ?? 0 > 0 ? "\(friend.first) owes you" : "You owe \(friend.first)") : "You and \(friend.first)", purse: purse, signed: purse.count > 1) {
                    Avatar(id: id, size: 104).overlay { Circle().stroke(Color.ink, lineWidth: 4) }.padding(.top, 6).padding(.bottom, 8)
                } below: {
                    if places.count > 1 {
                        VStack(spacing: 6) {
                            ForEach(places) { place in
                                HStack { Text(place.group == nil ? "Outside groups" : store.place(place.group)); Spacer(); Text(Money.signed(place.amount, place.currency)).monospacedDigit() }
                            }
                        }
                        .font(.face(16, .medium))
                    }
                }
                VStack(alignment: .leading, spacing: 0) {
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        if purse.values.contains(where: { $0 > 0 }) { Chip(title: "Remind", icon: "bell") { router.show(.remind(id)) } }
                        Chip(title: "Charts", icon: "chart.pie") { router.show(.charts(id)) }
                        if purse.count > 1 || purse.keys.contains(where: { $0 != store.home }) { Chip(title: "Convert to \(store.home)", icon: "arrow.left.arrow.right") { convert(friend) } }
                    }
                    .padding(.horizontal, 20)
                }
                .scrollIndicators(.never)
                VStack(alignment: .leading, spacing: 0) {
                    if !friend.joined {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("\(friend.first) hasn’t joined yet").font(.strong)
                            Text("Expenses already count. They will see them after joining with \(friend.email).").font(.small).foregroundStyle(Color.muted)
                            Button("Send the invite again") { router.say("Invite sent again") }.buttonStyle(.quiet)
                        }
                        .padding(16).cardShape().padding(.top, 8)
                    }
                    if !shared.isEmpty {
                        SectionTitle("Groups together")
                        Card {
                            ForEach(shared) { group in
                                Button { router.push(.group(group.id)) } label: {
                                    HStack(spacing: 12) {
                                        GroupIcon(group: group)
                                        Text(group.name).font(.face(16, .medium))
                                        Spacer(minLength: 8)
                                        BalanceLabel(purse: Dictionary(places.filter { $0.group == group.id }.map { ($0.currency, $0.amount) }, uniquingKeysWith: +))
                                    }
                                    .padding(.horizontal, 16).padding(.vertical, 10)
                                }
                                .buttonStyle(.row)
                            }
                        }
                    }
                    if !loose.isEmpty { SectionTitle("Outside groups").padding(.bottom, -20); EntryDays(entries: loose) }
                    if shared.isEmpty && loose.isEmpty { EmptyState(art: "receipt", title: "Nothing shared yet", text: "Add an expense with \(friend.first).") { EmptyView() }.padding(.top, 16) }
                }
                .padding(.horizontal, 20)
                }
                .padding(.top, 16).sheetTop()
            } trailing: {
                IconButton("gearshape", "Friend settings") { router.push(.friendSettings(id)) }
            } bottom: {
                Dock {
                    HStack(spacing: 12) {
                        if !purse.isEmpty { Button("Settle up") { router.show(.settle(group: nil, friend: id)) }.buttonStyle(.settle) }
                        Button("Add expense") { router.show(.addExpense(group: nil, friend: id)) }.buttonStyle(.main)
                    }
                }
            }
        } else {
            Screen(title: "Friend") { EmptyView() }
        }
    }

    /// Rewrites entries outside groups in one currency, at the sample rate.
    private func convert(_ friend: Friend) {
        guard store.isPro else { router.show(.pro("Currency conversion")); return }
        let home = store.home
        let targets = store.entries(in: nil).filter { $0.people.contains(id) && $0.currency != home }
        guard !targets.isEmpty else {
            router.dialog = Dialog(title: "Nothing to convert here", message: "Only expenses outside groups can be converted from this screen.", confirm: "OK", cancel: nil)
            return
        }
        let codes = Set(targets.map(\.currency)).sorted()
        let rates = codes.map { "1 \(home) = \(Money.plain(Money.convert(Currency.named(home).unit, from: home, to: $0), $0))" }.joined(separator: ", ")
        router.dialog = Dialog(title: "Convert to \(home)?", message: "\(targets.count) \(targets.count == 1 ? "expense" : "expenses") outside groups will change. Sample rate: \(rates).", confirm: "Convert") {
            let before = store.data
            for old in targets {
                var new = old
                new.currency = home
                new.amount = Money.convert(old.amount, from: old.currency, to: home)
                switch old.kind {
                case .payment: break
                case let .expense(paid, shares):
                    new.kind = .expense(paid: Split.apportion(new.amount, weights: paid.sorted { $0.key < $1.key }.map { ($0.key, $0.value) }), shares: Split.apportion(new.amount, weights: shares.sorted { $0.key < $1.key }.map { ($0.key, $0.value) }))
                    if new.split?.mode == .exact || new.split?.mode == .adjust { new.split = nil }
                }
                store.update(new)
            }
            router.say("Converted to \(home)") { store.data = before }
        }
    }
}

struct FriendSettingsView: View {
    let id: String
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        if let friend = store.friend(id) {
            let shared = store.groups.filter { $0.members.contains(id) }
            Screen(title: "Friend settings") {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 14) {
                        Avatar(id: id, size: 56)
                        VStack(alignment: .leading, spacing: 2) { Text(friend.name).font(.heading); Text(friend.email).font(.small).foregroundStyle(Color.muted) }
                        Spacer()
                    }
                    .padding(16).cardShape()
                    if !shared.isEmpty {
                        SectionTitle("Groups together")
                        Card { ForEach(shared) { group in NavRow(title: group.name) { router.push(.group(group.id)) } } }
                    }
                    SectionTitle("Manage")
                    Card {
                        NavRow(icon: "person.badge.minus", title: "Remove from friends", detail: open == nil ? "Shared groups stay." : "Settle up first. You still have a balance.", chevron: false) { remove(friend, shared) }
                        Rule()
                        NavRow(icon: "hand.raised", title: "Block \(friend.first)", detail: "Hides \(shared.count) shared \(shared.count == 1 ? "group" : "groups") and stops new expenses from them.", tint: .danger, chevron: false) { block(friend, shared) }
                        Rule()
                        NavRow(icon: "flag", title: "Report \(friend.first)", detail: "For spam or abuse.", tint: .danger, chevron: false) { report(friend) }
                    }
                }
                .padding(.horizontal, 20).padding(.top, 8)
            }
        } else {
            Screen(title: "Friend settings") { EmptyView() }
        }
    }

    private var open: String? {
        let purse = store.balance(with: id)
        return purse.isEmpty ? nil : purse.sorted { $0.key < $1.key }.map { "\($0.value > 0 ? "they owe you" : "you owe") \(Money.plain($0.value, $0.key))" }.joined(separator: " and ")
    }

    private func remove(_ friend: Friend, _ shared: [Group]) {
        if let open {
            router.dialog = Dialog(title: "You aren’t settled up", message: "Right now \(open). Settle up before removing \(friend.first).", confirm: "Settle up", cancel: "Close") { router.show(.settle(group: nil, friend: id)) }
            return
        }
        router.dialog = Dialog(title: "Remove \(friend.first)?", message: shared.isEmpty ? "You can add them again later." : "You still share \(shared.count) \(shared.count == 1 ? "group" : "groups"). You can add them again later.", confirm: "Remove", destructive: true) {
            store.change(friend: id) { $0.isFriend = false }
            router.popToRoot()
            router.say("\(friend.first) removed") { store.change(friend: id) { $0.isFriend = true } }
        }
    }

    private func block(_ friend: Friend, _ shared: [Group]) {
        let hidden = shared.isEmpty ? "" : " These groups will be hidden: \(shared.map(\.name).joined(separator: ", "))."
        let debt = open.map { " The balance does not go away: \($0)." } ?? ""
        router.dialog = Dialog(title: "Block \(friend.first)?", message: "They can’t add expenses with you or send reminders.\(hidden)\(debt) Unblock any time in Account, Blocked people.", confirm: "Block", destructive: true) {
            store.change(friend: id) { $0.blocked = true }
            router.popToRoot()
            router.say("\(friend.first) blocked", icon: "hand.raised") { store.change(friend: id) { $0.blocked = false } }
        }
    }

    private func report(_ friend: Friend) {
        router.menu = ActionMenu(title: "Why are you reporting \(friend.first)?", items: ["Spam", "Someone I don’t know", "Abusive messages", "Something else"].map { reason in
            .init(title: reason) { router.dialog = Dialog(title: "Thanks for telling us", message: "In a real app this report would go to the support team. You can also block \(friend.first).", confirm: "Done", cancel: nil) }
        })
    }
}

struct AddFriendView: View {
    @State private var name = ""
    @State private var email = ""
    @State private var tried = false
    @State private var review = false
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    private var nameError: String? { name.trimmingCharacters(in: .whitespaces).isEmpty ? "Enter their name." : nil }
    private var emailError: String? {
        if email == store.data.profile.email { return "This is your own email." }
        if store.blocked.contains(where: { $0.email.lowercased() == email.lowercased() }) { return "You blocked this person. Unblock them in Account, Blocked people." }
        if store.friends.contains(where: { $0.email.lowercased() == email.lowercased() }) { return "You already have a friend with this email." }
        return Check.contact(email) ? nil : "Enter an email like name@example.com, or a phone number."
    }

    var body: some View {
        if review { confirm } else {
            Panel(title: "Add friend") {
                Field(label: "Name", text: $name, hint: "Their name", error: tried ? nameError : nil)
                Field(label: "Email or phone", text: $email, hint: "name@example.com", error: tried ? emailError : nil).emailKeyboard()
                Text("Nothing is sent yet. You check it on the next step.").font(.small).foregroundStyle(Color.muted)
                Card { NavRow(icon: "qrcode.viewfinder", title: "Scan their code") { router.show(.scan) } }
            } bottom: {
                Dock { Button("Next") { tried = true; if nameError == nil && emailError == nil { review = true } }.buttonStyle(.main) }
            }
        }
    }

    private var confirm: some View {
        Panel(title: "Send invite", back: { review = false }) {
            VStack(alignment: .leading, spacing: 4) { Text(name).font(.heading); Text(email).foregroundStyle(Color.muted) }.padding(16).frame(maxWidth: .infinity, alignment: .leading).cardShape()
            Text("They get this message").font(.face(18, .bold))
            Text("\(store.data.profile.name) wants to split expenses with you. Join to see your shared balance.").padding(16).frame(maxWidth: .infinity, alignment: .leading).cardShape()
            Callout(icon: "info.circle", text: "The prototype adds them as invited. No message is sent.")
        } bottom: {
            Dock {
                Button("Add and invite") {
                    let friend = store.addFriend(name: name.trimmingCharacters(in: .whitespaces), email: email)
                    router.close(); router.say("\(friend.first) added")
                }
                .buttonStyle(.main)
            }
        }
    }
}

enum Check {
    static func email(_ text: String) -> Bool { text.wholeMatch(of: /[^@\s]+@[^@\s]+\.[^@\s]{2,}/) != nil }
    static func contact(_ text: String) -> Bool { email(text) || text.filter(\.isNumber).count >= 8 && text.allSatisfy { $0.isNumber || "+ ()-".contains($0) } }
    /// 0 to 3.
    static func strength(_ password: String) -> Int {
        if password.count < 8 { return password.isEmpty ? 0 : 1 }
        return password.count >= 12 || (password.contains(where: \.isNumber) && password.contains(where: \.isLetter)) ? 3 : 2
    }
}

struct RemindView: View {
    let id: String
    @State private var text: String
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router

    init(id: String, store: Store) {
        self.id = id
        let owed = store.balance(with: id).filter { $0.value > 0 }.sorted { $0.key < $1.key }.map { Money.plain($0.value, $0.key) }.joined(separator: " and ")
        _text = State(initialValue: "Hi \(store.name(id)), a small reminder: you owe me \(owed.isEmpty ? "a little" : owed) from our shared expenses. Thanks!\n\(store.data.profile.first)")
    }

    var body: some View {
        Panel(title: "Remind \(store.name(id))") {
            Banner(art: "bell")
            let owed = store.places(with: id).filter { $0.amount > 0 }
            if !owed.isEmpty {
                Card(padded: true) {
                    ForEach(owed) { place in
                        AmountLine(label: place.group == nil ? "Outside groups" : store.place(place.group), value: Money.signed(place.amount, place.currency), color: .owed)
                    }
                }
            }
            TextEditor(text: $text).font(.text).scrollContentBackground(.hidden).frame(height: 180).padding(12).cardShape().accessibilityLabel("Message")
            Callout(icon: "link", text: "The message includes a link to settle up. The prototype does not send it.")
        } bottom: {
            Dock { Button("Send reminder") { store.remindSent(to: id); router.close(); router.say("Reminder sent") }.buttonStyle(.settle).disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
        }
    }
}

struct ScanView: View {
    @State private var mine = false
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    private var link: String { "https://split.example/add/\(store.data.code)" }
    var body: some View {
        Panel(title: "Code") {
            Segments(options: [(false, "Scan"), (true, "My code")], selection: $mine)
            if mine {
                VStack(spacing: 14) {
                    Avatar(id: Store.me, size: 56)
                    Text(store.data.profile.name).font(.heading)
                    QRCode(text: link).frame(width: 200, height: 200).padding(16).background(.white, in: .rect(cornerRadius: 16))
                    Text(link).font(.caption13)
                }
                .padding(24).frame(maxWidth: .infinity).background(Color.field, in: .rect(cornerRadius: 28))
                ShareLink(item: link) { Text("Share code") }.buttonStyle(.main)
                Button("Copy link") { Clipboard.copy(link); router.say("Link copied") }.buttonStyle(.quiet)
                Button("Change code") {
                    router.dialog = Dialog(title: "Change your code?", message: "The old code stops working. Friends you already have stay.", confirm: "Change code", destructive: true) {
                        store.data.code = String(UUID().uuidString.prefix(8)).lowercased(); router.say("New code ready")
                    }
                }
                .buttonStyle(.dangerous)
                Text("Anyone with your code can add you. Share it only with people you trust.").font(.small).foregroundStyle(Color.muted)
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 16).fill(Color.ink)
                    RoundedRectangle(cornerRadius: 12).stroke(.white, style: StrokeStyle(lineWidth: 2, dash: [8, 6])).padding(48)
                    Art("scan", size: 170)
                }
                .frame(height: 320).accessibilityLabel("Camera, simulated")
                Text("Hold the box over your friend’s code.").frame(maxWidth: .infinity)
                Button("Try with a sample code") {
                    if store.friends.contains(where: { $0.email == "nora@example.com" }) {
                        router.dialog = Dialog(title: "Nora is already your friend", message: "You can add an expense with them now.", confirm: "OK", cancel: nil)
                    } else if store.blocked.contains(where: { $0.email == "nora@example.com" }) {
                        router.dialog = Dialog(title: "You blocked Nora", message: "Unblock them in Account, Blocked people, to add them again.", confirm: "OK", cancel: nil)
                    } else {
                        router.dialog = Dialog(title: "Add Nora Vu?", message: "You will be able to split expenses with each other.", confirm: "Add friend", cancel: "Not now") {
                            let friend = store.addFriend(name: "Nora Vu", email: "nora@example.com", joined: true)
                            router.open(.friend(friend.id), in: .friends); router.say("Nora added")
                        }
                    }
                }
                .buttonStyle(.main)
                Callout(icon: "info.circle", text: "This prototype does not use the camera.")
            }
        }
    }
}

struct QRCode: View {
    let text: String
    var body: some View {
        if let image = Self.make(text) {
            Image(decorative: image, scale: 1).interpolation(.none).resizable().scaledToFit().accessibilityLabel("Your QR code")
        }
    }
    private static func make(_ text: String) -> CGImage? {
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else { return nil }
        filter.setValue(Data(text.utf8), forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")
        return filter.outputImage.flatMap { CIContext().createCGImage($0, from: $0.extent) }
    }
}
