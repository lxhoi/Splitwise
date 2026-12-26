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
                Color.ground.opacity(0.85).ignoresSafeArea()
                VStack(spacing: 14) { ProgressView(); Text("Logging in…").font(.strong) }
            }
        }
        .animation(.snappy(duration: 0.25), value: step)
        .onAppear { email = store.data.profile.email }
    }

    private func go(_ next: Step) { tried = false; step = next }

    private var start: some View {
        VStack(alignment: .leading, spacing: 20) {
            Spacer()
            Mark().frame(height: 150)
            Text("See what you owe, and why").font(.brico(40, .bold)).fixedSize(horizontal: false, vertical: true)
            Text("Split a trip, a home or a dinner. Every balance shows the expenses behind it.").foregroundStyle(.white.opacity(0.85))
            Spacer()
            VStack(spacing: 12) {
                Button("Create account") { go(.signup) }.buttonStyle(.settle)
                Button("Log in") { go(.login) }.buttonStyle(.quiet)
                Text("Split Concept is a design study, not a real service.").font(.caption13).foregroundStyle(.white.opacity(0.85)).frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(.white).padding(.horizontal, 24).padding(.top, phone.top + 16).padding(.bottom, phone.bottom + 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading).background(Color.deep).darkArea(.full)
    }

    private func page(_ title: String, back: Step, @ViewBuilder _ content: @escaping () -> some View, action: String, run: @escaping () -> Void) -> some View {
        TopInset {
            Panel(title: "", back: { go(back) }) {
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
        page("Reset your password", back: .login, {
            Text("We’ll email you a link to choose a new one.").foregroundStyle(Color.muted)
            Field(label: "Email", text: $email, hint: "name@example.com", error: tried && !Check.email(email) ? "Enter an email like name@example.com." : nil).emailKeyboard()
        }, action: "Send link") { tried = true; if Check.email(email) { go(.sent) } }
    }

    private var sent: some View {
        page("Check your email", back: .forgot, {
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
        let pages = [("Start with a group", "A trip, a home, a couple. Everyone in it sees the same expenses.", "square.stack.3d.up"),
                     ("Follow the line", "Each step shows how one expense changed your balance.", "chart.line.uptrend.xyaxis"),
                     ("Settle in fewer payments", "One payment can cover several groups. You always see why.", "arrow.left.arrow.right")]
        return VStack(alignment: .leading, spacing: 16) {
            HStack { Spacer(); Button("Skip") { store.start(profile) }.buttonStyle(.textLink(.white)) }
            Spacer()
            Image(systemName: pages[page].2).font(.system(size: 64, weight: .semibold)).foregroundStyle(Color.settle).frame(height: 90)
            Text(pages[page].0).font(.brico(36, .bold)).fixedSize(horizontal: false, vertical: true)
            Text(pages[page].1).foregroundStyle(.white.opacity(0.85))
            Spacer()
            HStack(spacing: 8) { ForEach(0..<3, id: \.self) { index in Capsule().fill(.white.opacity(index == page ? 1 : 0.35)).frame(width: index == page ? 24 : 8, height: 8) } }.accessibilityLabel("Page \(page + 1) of 3")
            Button(page < 2 ? "Next" : "Start") { if page < 2 { withAnimation(.snappy) { page += 1 } } else { store.start(profile) } }.buttonStyle(.settle)
        }
        .foregroundStyle(.white).padding(.horizontal, 24).padding(.top, phone.top).padding(.bottom, phone.bottom + 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading).background(Color.deep).darkArea(.full)
    }
}

/// The step line as the app's mark.
private struct Mark: View {
    var body: some View {
        GeometryReader { box in
            let levels: [CGFloat] = [0.5, 0.75, 0.6, 0.85, 0.3, 0.12]
            let width = box.size.width / CGFloat(levels.count)
            Path { path in
                path.move(to: CGPoint(x: 0, y: box.size.height * 0.5))
                for (index, level) in levels.enumerated() {
                    path.addLine(to: CGPoint(x: CGFloat(index) * width, y: level * box.size.height))
                    path.addLine(to: CGPoint(x: CGFloat(index + 1) * width, y: level * box.size.height))
                }
            }
            .stroke(Color.white, style: StrokeStyle(lineWidth: 4, lineJoin: .round))
            Circle().fill(Color.settle).frame(width: 18, height: 18).position(x: width * 5.5, y: box.size.height * 0.12)
        }
        .accessibilityHidden(true)
    }
}

struct LockView: View {
    @Environment(\.phone) private var phone
    @Environment(Store.self) private var store
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "faceid").font(.system(size: 64)).foregroundStyle(Color.mint)
            Text("Locked").font(.h1)
            Text("Your balances are hidden until you unlock.").foregroundStyle(.white.opacity(0.85))
            Spacer()
            Button("Unlock with Face ID") { store.locked = false }.buttonStyle(.settle)
        }
        .foregroundStyle(.white).padding(24).padding(.bottom, phone.bottom).frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.deep).darkArea(.full)
    }
}
