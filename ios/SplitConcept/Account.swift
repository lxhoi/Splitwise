import SwiftUI
import TripLedger

struct AccountView: View {
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        Screen(title: "Account", field: .mist, root: true) {
            SheetLead()
            VStack(alignment: .leading, spacing: 0) {
                Button { router.push(.profile) } label: {
                    HStack(spacing: 14) {
                        Avatar(id: Store.me, size: 72).overlay { Circle().stroke(Color.ink, lineWidth: 3) }
                        VStack(alignment: .leading, spacing: 2) { Text(store.data.profile.name).font(.heading); Text(store.data.profile.email).font(.small) }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold))
                    }
                    .padding(16)
                }
                .buttonStyle(.plain).background(Color.field, in: .rect(cornerRadius: 28))
                VStack(alignment: .leading, spacing: 10) {
                    if let plan = store.data.plan {
                        Text("Pro").font(.heading)
                        Text("\(plan.price). \(plan.cancelled ? "Ends" : "Renews") \(plan.renews.day).").font(.small)
                        Button("Manage plan") { router.push(.plan) }.buttonStyle(.quiet).foregroundStyle(Color.ink)
                    } else {
                        Text("Free plan").font(.heading)
                        Text("Pro adds receipt scanning, charts, card purchases and default splits.").font(.small).padding(.trailing, 100)
                        Button("See Pro") { router.show(.pro("")) }.buttonStyle(.quiet)
                    }
                }
                .foregroundStyle(.white).padding(16).frame(maxWidth: .infinity, alignment: .leading).background(alignment: .topTrailing) { Art("crown", size: 116).padding(.trailing, 8) }.background(Color.pro, in: .rect(cornerRadius: 28)).padding(.top, 12)

                SectionTitle("Settings")
                Card {
                    NavRow(icon: "qrcode", title: "Scan or show code") { router.show(.scan) }
                    NavRow(icon: "bell", title: "Notifications") { router.push(.notifications) }
                    NavRow(icon: "lock", title: "Security") { router.push(.security) }
                    NavRow(icon: "building.columns", title: "Connected accounts", value: store.data.bank == nil ? "None" : "1") { router.push(.connected) }
                    NavRow(icon: "hand.raised", title: "Blocked people", value: "\(store.blocked.count)") { router.push(.blocklist) }
                }
                SectionTitle("Help")
                Card {
                    NavRow(icon: "star", title: "Rate the app") { router.dialog = Dialog(title: "Not in the App Store", message: "This is a design concept, so there is nothing to rate there. You can send feedback instead.", confirm: "Send feedback", cancel: "Close") { router.show(.feedback) } }
                    NavRow(icon: "envelope", title: "Contact us") { router.show(.feedback) }
                    NavRow(icon: "info.circle", title: "About this concept") { router.push(.about) }
                }
                SectionTitle("Prototype")
                Card {
                    ToggleRow(title: "Offline", detail: "See how the app looks without a connection.", on: Binding { store.data.offline } set: { on in withAnimation { store.data.offline = on } })
                    NavRow(icon: "arrow.counterclockwise", title: "Reset sample data", chevron: false) {
                        router.dialog = Dialog(title: "Reset sample data?", message: "Everything you added is replaced by the first sample.", confirm: "Reset", destructive: true) { router.reset(); store.reset(); router.say("Sample data is back") }
                    }
                }
                Button("Log out") {
                    router.dialog = Dialog(title: "Log out?", message: "Your data stays on this phone.", confirm: "Log out") { router.reset(); store.data.signedIn = false }
                }
                .buttonStyle(.dangerous).padding(.top, 20)
            }
            .padding(.horizontal, 20).padding(.top, 20).sheetTop()
        }
    }
}

struct ProfileView: View {
    @State private var editing: String?
    @State private var text = ""
    @State private var countries = false
    @State private var currencies = false
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        ZStack {
            Screen(title: "Profile and currency") {
                VStack(alignment: .leading, spacing: 0) {
                    let me = store.data.profile
                    Avatar(id: Store.me, size: 84).frame(maxWidth: .infinity).padding(.vertical, 8)
                    Card {
                        row("Name", me.name); Rule()
                        row("Email", me.email); Rule()
                        row("Phone", me.phone); Rule()
                        NavRow(title: "Password", value: "Change") { router.push(.changePassword) }
                    }
                    SectionTitle("Region")
                    Card {
                        NavRow(title: "Country", value: me.country) { withAnimation(.snappy) { countries = true } }
                        Rule()
                        NavRow(title: "Default currency", detail: "For new expenses and groups", value: me.currency) { withAnimation(.snappy) { currencies = true } }
                    }
                    Button("Close your account") { router.push(.deactivate) }.buttonStyle(.dangerous).padding(.top, 24)
                }
                .padding(.horizontal, 20).padding(.top, 8)
            }
            if let editing { cover { editor(editing) } }
            if currencies { cover { CurrencyList(selected: store.data.profile.currency, back: { withAnimation(.snappy) { currencies = false } }) { store.data.profile.currency = $0; withAnimation(.snappy) { currencies = false } } } }
            if countries {
                cover {
                    CountryList(selected: store.data.profile.country, back: { withAnimation(.snappy) { countries = false } }) { country in
                        store.data.profile.country = country.name
                        withAnimation(.snappy) { countries = false }
                        if country.currency != store.data.profile.currency {
                            router.dialog = Dialog(title: "Use \(country.currency) too?", message: "People in \(country.name) mostly use \(Currency.named(country.currency).name). Expenses you already have don’t change.", confirm: "Use \(country.currency)", cancel: "Keep \(store.data.profile.currency)") { store.data.profile.currency = country.currency }
                        }
                    }
                }
            }
        }
    }

    private func cover(@ViewBuilder _ content: () -> some View) -> some View { TopInset { content() }.transition(.move(edge: .bottom)) }

    private func row(_ label: String, _ value: String) -> some View {
        NavRow(title: label, value: value.isEmpty ? "Add" : value) { text = value; withAnimation(.snappy) { editing = label } }
    }

    private func editor(_ label: String) -> some View {
        let clean = text.trimmingCharacters(in: .whitespaces)
        let error: String? = switch label {
        case "Email": Check.email(clean) ? nil : "Enter an email like name@example.com."
        case "Phone": clean.isEmpty || Check.contact(clean) && !clean.contains("@") ? nil : "Use digits, like +84 90 123 4567."
        default: clean.isEmpty ? "Enter your name." : nil
        }
        return Panel(title: label, back: { withAnimation(.snappy) { editing = nil } }) {
            Field(label: label, text: $text, error: error)
        } bottom: {
            Dock {
                Button("Save") {
                    switch label {
                    case "Email": store.data.profile.email = clean
                    case "Phone": store.data.profile.phone = clean
                    default: store.data.profile.name = clean
                    }
                    withAnimation(.snappy) { editing = nil }
                    router.say("\(label) saved")
                }
                .buttonStyle(.main).disabled(error != nil)
            }
        }
    }
}

/// Keeps a full-screen panel below the status bar.
struct TopInset<Content: View>: View {
    @ViewBuilder var content: Content
    @Environment(\.phone) private var phone
    var body: some View { content.padding(.top, phone.top).background(Color.ground).darkArea(.none) }
}

struct CountryList: View {
    let selected: String
    var back: (() -> Void)?
    let pick: (Country) -> Void
    @State private var search = ""
    var body: some View {
        Panel(title: "Country", back: back) {
            SearchField(text: $search, hint: "Search countries")
            let found = Country.all.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) || $0.dial.contains(search) }
            if found.isEmpty { Callout(icon: "magnifyingglass", text: "No country matches “\(search)”.") }
            Card { ForEach(found) { country in CheckRow(title: country.name, detail: "\(country.dial), \(country.currency)", checked: country.name == selected) { Text(country.flag).font(.system(size: 26)) } action: { pick(country) } } }
        }
    }
}

struct NotificationsView: View {
    @Environment(Store.self) private var store
    var body: some View {
        Screen(title: "Notifications") {
            VStack(alignment: .leading, spacing: 0) {
                Text("Changes save by themselves.").foregroundStyle(Color.muted)
                ForEach(["Groups and friends", "Expenses", "News"], id: \.self) { section in
                    HStack(alignment: .bottom) {
                        SectionTitle(section); Spacer()
                        HStack(spacing: 0) { Text("Push").frame(width: 64); Text("Email").frame(width: 64) }.font(.face(13, .semibold)).foregroundStyle(Color.muted).padding(.bottom, 8).padding(.trailing, 8)
                    }
                    Card {
                        ForEach(Notice.all.filter { $0.section == section }) { notice in
                            HStack(spacing: 0) {
                                Text(notice.title).font(.face(16, .medium)).fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 8)
                                Switch(on: binding(\.push, notice.id), label: "\(notice.title), push").frame(width: 64)
                                Switch(on: binding(\.email, notice.id), label: "\(notice.title), email").frame(width: 64)
                            }
                            .padding(.leading, 16).padding(.trailing, 8).padding(.vertical, 8)
                        }
                    }
                }
            }
            .padding(.horizontal, 20).padding(.top, 8)
        }
    }
    private func binding(_ key: WritableKeyPath<AppData, Set<String>>, _ id: String) -> Binding<Bool> {
        Binding { store.data[keyPath: key].contains(id) } set: { on in
            if on { store.data[keyPath: key].insert(id) } else { store.data[keyPath: key].remove(id) }
        }
    }
}

struct SecurityView: View {
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        Screen(title: "Security") {
            VStack(alignment: .leading, spacing: 12) {
                Card {
                    ToggleRow(title: "Open with Face ID", detail: "Ask every time the app opens.", on: Binding { store.data.faceID } set: { on in
                        if on {
                            router.dialog = Dialog(title: "Use Face ID?", message: "The app will ask for Face ID when it opens. This prototype only simulates it.", confirm: "Use Face ID", cancel: "Not now") { store.data.faceID = true; router.say("Face ID is on") }
                        } else { store.data.faceID = false }
                    })
                    Rule()
                    NavRow(title: "Change password") { router.push(.changePassword) }
                }
                if store.data.faceID { Button("Lock now") { store.locked = true }.buttonStyle(.quiet) }
            }
            .padding(.horizontal, 20).padding(.top, 8)
        }
    }
}

struct ChangePasswordView: View {
    @State private var old = ""
    @State private var new = ""
    @State private var tried = false
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        Screen(title: "Change password") {
            VStack(alignment: .leading, spacing: 16) {
                Field(label: "Current password", text: $old, error: tried && old != store.data.profile.password ? "This is not your current password." : nil, secret: true)
                Field(label: "New password", text: $new, hint: "At least 8 characters", error: tried && new.count < 8 ? "Use at least 8 characters." : tried && new == old ? "Choose a different password." : nil, secret: true)
                Strength(password: new)
                Callout(icon: "info.circle", text: "The sample account’s password is “\(store.data.profile.password)”. Don’t use a real one here.")
            }
            .padding(.horizontal, 20).padding(.top, 8)
        } bottom: {
            Dock {
                Button("Save password") {
                    tried = true
                    guard old == store.data.profile.password, new.count >= 8, new != old else { return }
                    store.data.profile.password = new; router.pop(); router.say("Password changed")
                }
                .buttonStyle(.main)
            }
        }
    }
}

struct Strength: View {
    let password: String
    var body: some View {
        let level = Check.strength(password)
        HStack(spacing: 6) {
            ForEach(1..<4, id: \.self) { step in Capsule().fill(level >= step ? (level == 1 ? Color.danger : level == 2 ? .owe : .owed) : .line).frame(height: 5) }
            Text(["", "Too short", "Fair", "Strong"][level]).font(.caption13).foregroundStyle(Color.muted).frame(width: 70, alignment: .trailing)
        }
        .accessibilityElement(children: .combine)
    }
}

struct ConnectedView: View {
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        Screen(title: "Connected accounts") {
            VStack(alignment: .leading, spacing: 12) {
                if let bank = store.data.bank {
                    Card(padded: true) { HStack(spacing: 12) { Image(systemName: "building.columns").font(.system(size: 20)); VStack(alignment: .leading) { Text(bank).font(.strong); Text("Read only").font(.small).foregroundStyle(Color.muted) } } }
                    Button("Disconnect") {
                        router.dialog = Dialog(title: "Disconnect \(bank)?", message: "New purchases stop coming in. Expenses you already added stay.", confirm: "Disconnect", destructive: true) { store.data.bank = nil; router.say("Disconnected") { store.data.bank = bank } }
                    }
                    .buttonStyle(.dangerous)
                } else {
                    EmptyState(art: "bank", title: "No connected accounts", text: "Connect a card to split purchases without typing them.") { Button("Connect an account") { router.show(.bank) }.buttonStyle(.main) }
                }
            }
            .padding(.horizontal, 20).padding(.top, 8)
        }
    }
}

struct BlocklistView: View {
    @State private var email = ""
    @State private var error: String?
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        Screen(title: "Blocked people") {
            VStack(alignment: .leading, spacing: 16) {
                Field(label: "Block someone by email", text: $email, hint: "name@example.com", error: error).emailKeyboard()
                Button("Block") {
                    guard Check.email(email) else { error = "Enter an email like name@example.com."; return }
                    error = nil
                    let friend = store.addFriend(name: email.split(separator: "@").first.map(String.init) ?? email, email: email)
                    store.change(friend: friend.id) { $0.blocked = true }
                    email = ""; router.say("Blocked", icon: "hand.raised") { store.change(friend: friend.id) { $0.blocked = false } }
                }
                .buttonStyle(.quiet)
                if store.blocked.isEmpty { Callout(icon: "hand.raised", text: "You haven’t blocked anyone.") } else {
                    Card {
                        ForEach(store.blocked) { friend in
                            HStack(spacing: 12) {
                                Avatar(id: friend.id)
                                VStack(alignment: .leading, spacing: 2) { Text(friend.name).font(.strong); Text(friend.email).font(.small).foregroundStyle(Color.muted) }
                                Spacer()
                                Button("Unblock") {
                                    router.dialog = Dialog(title: "Unblock \(friend.first)?", message: "Shared groups come back, and they can add expenses with you again.", confirm: "Unblock") { store.change(friend: friend.id) { $0.blocked = false }; router.say("\(friend.first) unblocked") }
                                }
                                .buttonStyle(.textLink)
                            }
                            .padding(.horizontal, 16).padding(.vertical, 8)
                        }
                    }
                }
            }
            .padding(.horizontal, 20).padding(.top, 8)
        }
    }
}

struct DeactivateView: View {
    @State private var password = ""
    @State private var tried = false
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        let open = !store.overall.isEmpty
        Screen(title: "Close account") {
            VStack(alignment: .leading, spacing: 16) {
                Text("Before you go").font(.heading)
                if open { Callout(icon: "exclamationmark.triangle", text: "You still have open balances. Closing the account doesn’t settle them, and your friends will still see them.", color: .danger) }
                Text("You will lose access to \(store.groups.count) groups. Past expenses stay for the other people in them.").foregroundStyle(Color.muted)
                if open { Button("Settle up first") { router.show(.settle(group: nil, friend: nil)) }.buttonStyle(.settle) }
                Field(label: "Password", text: $password, error: tried && password != store.data.profile.password ? "This is not your password. The sample one is “\(store.data.profile.password)”." : nil, secret: true)
                Button("Email me a link instead") { router.say("Link sent to \(store.data.profile.email)", icon: "envelope") }.buttonStyle(.textLink)
            }
            .padding(.horizontal, 20).padding(.top, 8)
        } bottom: {
            Dock {
                Button("Close account") {
                    tried = true
                    guard password == store.data.profile.password else { return }
                    router.dialog = Dialog(title: "Close your account?", message: "This can’t be undone in a real app. The prototype goes back to the sample data.", confirm: "Close account", destructive: true) { router.reset(); store.data = .sample() }
                }
                .buttonStyle(.dangerous)
            }
        }
    }
}

struct AboutView: View {
    var body: some View {
        Screen(title: "About this concept") {
            VStack(alignment: .leading, spacing: 16) {
                Text("A redesign study").font(.heading)
                Text("This is an independent redesign concept of the Splitwise app. It is not made by, or connected to, Splitwise, Inc.")
                Text("People, banks, prices and exchange rates are invented. There is no server: sign-in, invites, reminders, payments and Pro are simulated, and data stays on this device.").foregroundStyle(Color.muted)
                Text("Typeface: Plus Jakarta Sans, SIL Open Font License.").font(.small).foregroundStyle(Color.muted)
            }
            .padding(.horizontal, 20).padding(.top, 8)
        }
    }
}

struct FeedbackView: View {
    @State private var text = ""
    @Environment(Router.self) private var router
    var body: some View {
        Panel(title: "Contact us") {
            Text("What would you like to tell us?").font(.heading)
            TextEditor(text: $text).font(.text).scrollContentBackground(.hidden).frame(height: 200).padding(12).cardShape().accessibilityLabel("Message")
            Callout(icon: "info.circle", text: "The prototype doesn’t send this anywhere.")
        } bottom: {
            Dock { Button("Send") { router.close(); router.say("Thanks for the message") }.buttonStyle(.main).disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
        }
    }
}

// MARK: Pro

struct ProView: View {
    /// The feature that led here, or empty.
    let reason: String
    @State private var yearly = true
    @State private var busy = false
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        Panel(title: "Pro") {
            Banner(art: "crown", field: .pro)
            Text(reason.isEmpty ? "Less typing, clearer spending" : "\(reason) \(reason.hasSuffix("s") ? "are" : "is") part of Pro").font(.h1).fixedSize(horizontal: false, vertical: true)
            Benefits()
            HStack(spacing: 12) { option(true, "Yearly", "$39.99", "$3.33 a month"); option(false, "Monthly", "$4.99", "Cancel any time") }
            Text("Adding expenses, settling up and search stay free, with no limit.").font(.small).foregroundStyle(Color.muted)
            Callout(icon: "info.circle", text: "Prices are examples. Nothing is charged.")
        } bottom: {
            Dock {
                Button { buy() } label: { if busy { ProgressView().tint(.white) } else { Text("Start Pro, \(yearly ? "$39.99 a year" : "$4.99 a month")") } }.buttonStyle(.settle).disabled(busy)
                Button("Restore purchases") { router.dialog = Dialog(title: "No purchases found", message: "This prototype has no App Store account to check.", confirm: "OK", cancel: nil) }.buttonStyle(.textLink(.pro))
            }
        }
    }

    private func buy() {
        busy = true
        Task {
            try? await Task.sleep(for: .seconds(0.9))
            store.subscribe(yearly: yearly)
            router.close(); router.say("Pro is on")
        }
    }

    private func option(_ value: Bool, _ title: String, _ price: String, _ note: String) -> some View {
        let on = yearly == value
        return Button { withAnimation(.snappy(duration: 0.2)) { yearly = value } } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack { Text(title).font(.strong); Spacer(); Image(systemName: on ? "checkmark.circle.fill" : "circle").foregroundStyle(on ? Color.pro : .muted) }
                Text(price).font(.heading).monospacedDigit()
                Text(note).font(.caption13).foregroundStyle(Color.muted)
            }
            .padding(14).background(Color.card, in: .rect(cornerRadius: 24)).overlay { RoundedRectangle(cornerRadius: 24).stroke(on ? Color.pro : .line, lineWidth: on ? 2 : 1) }.contentShape(.rect)
        }
        .buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
    }
}

struct Benefits: View {
    var body: some View {
        Card(padded: true) {
            VStack(alignment: .leading, spacing: 14) {
                ForEach([("doc.text.viewfinder", "Scan receipts and split by item"), ("creditcard", "Bring in card purchases"), ("chart.pie", "Charts by category and month"), ("arrow.left.arrow.right", "Convert currencies"), ("percent", "Default split for each group"), ("bell", "Settle up reminders and balance alerts")], id: \.1) { icon, text in
                    HStack(spacing: 14) { Image(systemName: icon).font(.system(size: 17, weight: .semibold)).foregroundStyle(Color.pro).frame(width: 26); Text(text).font(.face(16, .medium)) }
                }
            }
        }
    }
}

struct PlanView: View {
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        Screen(title: "Your plan") {
            VStack(alignment: .leading, spacing: 16) {
                if let plan = store.data.plan {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Pro").font(.h1); Text(plan.price).font(.strong)
                        Text(plan.cancelled ? "Cancelled. You keep Pro until \(plan.renews.day)." : "Renews \(plan.renews.day)").font(.small)
                    }
                    .foregroundStyle(.white).padding(20).frame(maxWidth: .infinity, alignment: .leading).background(Color.pro, in: .rect(cornerRadius: 28))
                    Text("Included").font(.face(18, .bold))
                    Benefits()
                    Button(plan.yearly ? "Switch to monthly, $4.99" : "Switch to yearly, $39.99") { store.subscribe(yearly: !plan.yearly); router.say("Plan changed") }.buttonStyle(.quiet)
                    if plan.cancelled {
                        Button("Keep Pro") { store.data.plan?.cancelled = false; router.say("Pro will renew") }.buttonStyle(.main)
                        Button("End it now (prototype)") { store.data.plan = nil; router.pop() }.buttonStyle(.textLink)
                    } else {
                        Button("Cancel plan") {
                            router.dialog = Dialog(title: "Cancel Pro?", message: "You keep it until \(plan.renews.day). Your expenses stay, and scanned receipts stay readable.", confirm: "Cancel plan", destructive: true, cancel: "Keep Pro") { store.data.plan?.cancelled = true; router.say("Pro ends \(plan.renews.day)") }
                        }
                        .buttonStyle(.dangerous)
                    }
                } else {
                    EmptyState(art: "crown", title: "You are on the free plan", text: "Splitting and settling up are free.") { Button("See Pro") { router.show(.pro("")) }.buttonStyle(.main) }
                }
            }
            .padding(.horizontal, 20).padding(.top, 8)
        }
    }
}
