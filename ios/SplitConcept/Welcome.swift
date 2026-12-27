import SwiftUI
import TripLedger

/// Sign up, log in and reset a password. All simulated.
struct WelcomeView: View {
    enum Step { case start, login, forgot, sent, signup, details, tour }
    @State private var step = Step.start
    @State private var profile = Profile(name: "", email: "", password: "")
    @State private var email = ""
    @State private var password = ""
    @State private var tried = false
    @State private var busy = false
    @State private var picking = 0
    @State private var page = 0
    @Environment(\.phone) private var phone
    @Environment(Store.self) private var store

    var body: some View {
        ZStack {
            switch step {
            case .start: start
            case .login: login
            case .forgot: forgot
            case .sent: sent
            case .signup: signup
            case .details: details
            case .tour: tour
            }
            if busy {
                Color.ground.ignoresSafeArea()
                VStack(spacing: 14) { ProgressView(); Text("Logging in…").font(.strong) }
            }
        }
        .animation(.snappy(duration: 0.25), value: step)
        .onAppear { email = store.data.profile.email }
    }

    private func go(_ next: Step) { tried = false; step = next }

    private var start: some View {
        intro(Text("Split it. See why. Stay friends."), "Split a trip, a home or a dinner. Every balance shows the expenses behind it.") {
            Scenery("welcome", height: Self.band)
        } above: {
            Image(decorative: "Art/logo").resizable().frame(width: 44, height: 44).clipShape(.rect(cornerRadius: 11)).padding(.bottom, 10)
        } actions: {
            Button("Create account") { go(.signup) }.buttonStyle(.main)
            Button("Log in") { go(.login) }.buttonStyle(.tinted)
            Text("A redesign concept of Splitwise, not a real service.").font(.caption13).foregroundStyle(Color.muted).frame(maxWidth: .infinity)
        }
    }

    private static let band: CGFloat = 430

    /// A scene on top, then a title, a sentence and the actions at the bottom.
    private func intro(_ title: Text, _ text: String, @ViewBuilder picture: () -> some View, @ViewBuilder above: () -> some View, @ViewBuilder actions: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Gives way first, on a small phone or with large text.
            picture().frame(minHeight: 160, maxHeight: Self.band, alignment: .top).clipped()
            VStack(alignment: .leading, spacing: 0) {
                above()
                title.font(.face(38, .bold)).tracking(-0.8).lineSpacing(-4).accessibilityAddTraits(.isHeader)
                Text(text).foregroundStyle(Color.muted).padding(.top, 8)
            }
            .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 24).padding(.top, 24)
            Spacer(minLength: 16)
            VStack(spacing: 10) { actions() }.padding(.horizontal, 16)
        }
        .padding(.bottom, phone.bottom + 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading).background(Color.ground)
    }

    private func page(_ title: String, art: String? = nil, back: Step, @ViewBuilder _ content: @escaping () -> some View, action: String, run: @escaping () -> Void) -> some View {
        TopInset {
            Panel(title: "", back: { go(back) }) {
                if let art { Banner(art: art) }
                Text(title).font(.h1)
                content()
            } bottom: {
                Dock { Button(action, action: run).buttonStyle(.main) }
            }
        }
    }

    private var login: some View {
        page("Log in", back: .start, {
            Field(label: "Email", text: $email, hint: "name@example.com", error: tried && email.lowercased() != store.data.profile.email.lowercased() ? "No account uses this email. The sample is \(store.data.profile.email)." : nil).emailKeyboard()
            Field(label: "Password", text: $password, error: tried && password != store.data.profile.password ? "Wrong password. The sample one is “\(store.data.profile.password)”." : nil, secret: true)
            Button("Forgot your password?") { go(.forgot) }.buttonStyle(.textLink)
            Button("Use the sample account") { email = store.data.profile.email; password = store.data.profile.password; enter() }.buttonStyle(.quiet)
        }, action: "Log in") {
            tried = true
            if email.lowercased() == store.data.profile.email.lowercased() && password == store.data.profile.password { enter() }
        }
    }

    private func enter() {
        busy = true
        Task { try? await Task.sleep(for: .seconds(0.8)); busy = false; store.data.signedIn = true }
    }

    private var forgot: some View {
        page("Reset your password", art: "lock", back: .login, {
            Text("We’ll email you a link to choose a new one.").foregroundStyle(Color.muted)
            Field(label: "Email", text: $email, hint: "name@example.com", error: tried && !Check.email(email) ? "Enter an email like name@example.com." : nil).emailKeyboard()
        }, action: "Send link") { tried = true; if Check.email(email) { go(.sent) } }
    }

    private var sent: some View {
        page("Check your email", art: "mail", back: .forgot, {
            Text("If \(email) has an account, a link is on its way. It works for one hour.").foregroundStyle(Color.muted)
            Callout(icon: "info.circle", text: "The prototype doesn’t send email. The sample password is still “\(store.data.profile.password)”.")
        }, action: "Back to log in") { go(.login) }
    }

    private var signup: some View {
        page("Create account", back: .start, {
            Field(label: "Email", text: $profile.email, hint: "name@example.com", error: tried && !Check.email(profile.email) ? "Enter an email like name@example.com." : nil).emailKeyboard()
            Field(label: "Password", text: $profile.password, hint: "At least 8 characters", error: tried && profile.password.count < 8 ? "Use at least 8 characters." : nil, secret: true)
            Strength(password: profile.password)
            Callout(icon: "info.circle", text: "Don’t use a real password. Everything stays on this device.")
        }, action: "Next") { tried = true; if Check.email(profile.email) && profile.password.count >= 8 { go(.details) } }
    }

    @ViewBuilder private var details: some View {
        let country = Country.named(profile.country)
        switch picking {
        case 1: TopInset { CountryList(selected: profile.country, back: { picking = 0 }) { profile.country = $0.name; profile.currency = $0.currency; picking = 0 } }
        case 2: TopInset { CurrencyList(selected: profile.currency, back: { picking = 0 }) { profile.currency = $0; picking = 0 } }
        default:
            page("About you", back: .signup, {
                Field(label: "Full name", text: $profile.name, error: tried && profile.name.trimmingCharacters(in: .whitespaces).isEmpty ? "Enter your name. Friends see it on expenses." : nil)
                Field(label: "Phone (optional)", text: $profile.phone, hint: "\(country.dial) …")
                Card {
                    NavRow(title: "Country", value: "\(country.flag) \(country.name)") { picking = 1 }
                    Rule()
                    NavRow(title: "Currency", detail: "Picked from your country", value: profile.currency) { picking = 2 }
                }
            }, action: "Create account") { tried = true; if !profile.name.trimmingCharacters(in: .whitespaces).isEmpty { page = 0; go(.tour) } }
        }
    }

    private var tour: some View {
        let pages = [("One piece for each person", "Start a group for a trip, a home or a dinner. Everyone in it sees the same expenses."),
                     ("Every step is an expense", "Below the line is money you owe, above it is money you get back. Tap a step to see the expense."),
                     ("Settle up, whole again", "One payment can cover several groups. When you are even, the pieces close.")]
        return intro(Text(pages[page].0), pages[page].1) {
            ZStack {
                switch page {
                case 0:
                    LinearGradient(colors: [Color(hex: 0xF1FBF7), Color(hex: 0xA5E3D3)], startPoint: .topTrailing, endPoint: .bottomLeading)
                    CutArt(name: "trip", size: 300, people: 4, open: true).padding(.top, phone.top - 20)
                case 1: Scenery("why", height: Self.band)
                default: Scenery("done", height: Self.band)
                }
            }
            .frame(height: Self.band).transition(.opacity)
        } above: { EmptyView() } actions: {
            HStack(spacing: 8) { ForEach(0..<3, id: \.self) { index in Capsule().fill(index == page ? Color.brand : .line).frame(width: index == page ? 24 : 8, height: 8) } }.padding(.bottom, 8).accessibilityElement().accessibilityLabel("Page \(page + 1) of 3")
            Button(page < 2 ? "Next" : "Start") { if page < 2 { withAnimation(.snappy) { page += 1 } } else { store.start(profile) } }.buttonStyle(.main)
            Button("Skip") { store.start(profile) }.buttonStyle(.quiet).opacity(page < 2 ? 1 : 0).disabled(page == 2).accessibilityHidden(page == 2)
        }
    }
}

struct LockView: View {
    @Environment(\.phone) private var phone
    @Environment(Store.self) private var store
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Art("lock", size: 200)
            Text("Locked").font(.face(40, .bold)).tracking(-1)
            Text("Your balances are hidden until you unlock.").foregroundStyle(Color.muted)
            Spacer()
            Button("Unlock with Face ID") { store.locked = false }.buttonStyle(.main)
        }
        .padding(24).padding(.bottom, phone.bottom).frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.ground)
    }
}
