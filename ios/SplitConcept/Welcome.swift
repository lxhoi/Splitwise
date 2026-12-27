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
        VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: 0)
            Text("Split it.\nSee why.\nStay friends.").font(.face(50, .bold)).tracking(-1.5).lineSpacing(-10).fixedSize(horizontal: false, vertical: true)
            Text("Split a trip, a home or a dinner. Every balance shows the expenses behind it.").padding(.top, 10).padding(.bottom, 20)
            VStack(spacing: 12) {
                Button("Create account") { go(.signup) }.buttonStyle(.main)
                Button("Log in") { go(.login) }.buttonStyle(.quiet)
                Text("A redesign concept of Splitwise, not a real service.").font(.caption13).frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 24).padding(.bottom, phone.bottom + 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(alignment: .top) {
            // Wider than the screen, so the arms come in from its edges.
            Image(decorative: "Art/hero").resizable().scaledToFit().frame(width: 470).padding(.top, -6)
        }
        .background(Color.field).clipped()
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
                     ("Every step is an expense", "See what each one did to your balance. White blocks are money you get back, dark ones are money you owe."),
                     ("Settle up, whole again", "One payment can cover several groups. When you are even, the pieces close.")]
        return VStack(alignment: .leading, spacing: 14) {
            HStack { Spacer(); Button("Skip") { store.start(profile) }.buttonStyle(.textLink(.ink)) }
            Spacer(minLength: 0)
            ZStack {
                if page == 1 { Art("stairs", size: 300).transition(.opacity) } else { CutArt(name: "trip", size: 300, people: 4, open: page == 0).transition(.opacity) }
            }
            .frame(maxWidth: .infinity)
            Spacer(minLength: 0)
            Text(pages[page].0).font(.face(44, .bold)).tracking(-1).lineSpacing(-6).fixedSize(horizontal: false, vertical: true)
            Text(pages[page].1).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) { ForEach(0..<3, id: \.self) { index in Capsule().fill(Color.ink.opacity(index == page ? 1 : 0.3)).frame(width: index == page ? 24 : 8, height: 8) } }.padding(.vertical, 8).accessibilityElement().accessibilityLabel("Page \(page + 1) of 3")
            Button(page < 2 ? "Next" : "Start") { if page < 2 { withAnimation(.snappy) { page += 1 } } else { store.start(profile) } }.buttonStyle(.main)
        }
        .padding(.horizontal, 24).padding(.top, phone.top).padding(.bottom, phone.bottom + 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading).background(page == 1 ? Color.mist : .field)
    }
}

struct LockView: View {
    @Environment(\.phone) private var phone
    @Environment(Store.self) private var store
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Art("lock", size: 260)
            Text("Locked").font(.face(50, .bold)).tracking(-1.5)
            Text("Your balances are hidden until you unlock.")
            Spacer()
            Button("Unlock with Face ID") { store.locked = false }.buttonStyle(.main)
        }
        .padding(24).padding(.bottom, phone.bottom).frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.field)
    }
}
