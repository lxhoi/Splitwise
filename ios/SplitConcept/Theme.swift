import CoreText
import SwiftUI
import TripLedger

/// Tokens from docs/tuan-3-font-va-mau.md. Blue is for the app, green and red are only for money.
extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
    /// Balance blocks, links, switches and anything selected in a list.
    static let brand = Color(hex: 0x2146D0)
    static let ground = Color(hex: 0xF2F4F9)
    static let card = Color.white
    /// Text, main buttons and selected tabs.
    static let ink = Color(hex: 0x121A33)
    static let muted = Color(hex: 0x565F78)
    static let line = Color(hex: 0xDCE1EC)
    static let pressed = Color(hex: 0xEEF2FC)
    /// Settle up, and the main button on a blue screen.
    static let settle = Color(hex: 0xFFD15C)
    static let danger = Color(hex: 0xB3261E)

    static let owed = Color(hex: 0x0A6B41)
    static let owe = Color(hex: 0xC2341D)
    static let mint = Color(hex: 0xA6F0C6)
    static let peach = Color(hex: 0xFFDDD2)

    static func balance(_ cents: Int) -> Color { cents < 0 ? .owe : cents > 0 ? .owed : .muted }
    static func balanceOnDark(_ cents: Int) -> Color { cents < 0 ? .peach : cents > 0 ? .mint : .white }

    /// A stable colour for a person or a group.
    static func avatar(_ id: String) -> Color {
        let tones: [UInt32] = [0x6B4FA8, 0xA63D6D, 0x2E63A8, 0x8A5A12, 0x0B6B78, 0x7A3E2A, 0x3F6B1F]
        switch id {
        case "you": return .ink
        case "khoa": return Color(hex: tones[0])
        case "mai": return Color(hex: tones[1])
        case "linh": return Color(hex: tones[2])
        default: return Color(hex: tones[id.unicodeScalars.reduce(0) { ($0 * 31 + Int($1.value)) % 9973 } % tones.count])
        }
    }
}

extension Font {
    enum Face: String { case regular = "Regular", medium = "Medium", semibold = "SemiBold", bold = "Bold" }
    static func face(_ size: CGFloat, _ face: Face = .regular) -> Font {
        .custom("PlusJakartaSans-" + face.rawValue, size: size, relativeTo: size >= 28 ? .largeTitle : size >= 20 ? .title3 : size >= 16 ? .body : .footnote)
    }
    static let display = face(60, .bold)
    static let h1 = face(28, .bold)
    static let heading = face(20, .semibold)
    static let strong = face(16, .semibold)
    static let text = face(16)
    static let small = face(14)
    static let caption13 = face(13)
}

enum Fonts {
    /// The font files ship inside the app, so nothing has to be installed.
    static func register() {
        for face in ["Regular", "Medium", "SemiBold", "Bold"] {
            if let url = Bundle.main.url(forResource: "PlusJakartaSans-" + face, withExtension: "ttf") {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
    }
}

/// Space taken by the status bar and the home indicator.
struct PhoneInsets: Equatable {
    var top: CGFloat = 59
    var bottom: CGFloat = 34
}

private struct PhoneInsetsKey: EnvironmentKey { static let defaultValue = PhoneInsets() }

extension EnvironmentValues {
    var phone: PhoneInsets {
        get { self[PhoneInsetsKey.self] }
        set { self[PhoneInsetsKey.self] = newValue }
    }
}

extension Currency {
    /// What an empty amount field shows. Yen and dong have no decimals.
    var zero: String { digits == 0 ? "0" : "0.00" }
}

/// How much of the screen is dark, so the system status bar stays readable on it.
enum DarkArea: Equatable { case none, top, full }

struct DarkAreaKey: PreferenceKey {
    static var defaultValue: DarkArea? { nil }
    /// The front view is the last one in its stack, so the last answer counts.
    static func reduce(value: inout DarkArea?, nextValue: () -> DarkArea?) { value = nextValue() ?? value }
}

extension View {
    func darkArea(_ area: DarkArea) -> some View { preference(key: DarkAreaKey.self, value: area) }

    @ViewBuilder func amountKeyboard() -> some View {
        #if os(iOS)
        keyboardType(.decimalPad)
        #else
        self
        #endif
    }

    @ViewBuilder func emailKeyboard() -> some View {
        #if os(iOS)
        keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
        #else
        autocorrectionDisabled()
        #endif
    }

    func cardShape(_ radius: CGFloat = 16) -> some View {
        background(Color.card, in: .rect(cornerRadius: radius)).clipShape(.rect(cornerRadius: radius))
    }
}

enum Keyboard {
    @MainActor static func hide() {
        #if os(iOS)
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        #endif
    }
}

enum Clipboard {
    @MainActor static func copy(_ text: String) {
        #if os(iOS)
        UIPasteboard.general.string = text
        #else
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        #endif
    }
}

extension Date {
    /// "Nov 14", with the year when it is not this one.
    var day: String {
        let thisYear = Calendar.current.isDate(self, equalTo: .now, toGranularity: .year)
        let style = Date.FormatStyle(locale: Locale(identifier: "en_US")).month(.abbreviated).day()
        return formatted(thisYear ? style : style.year())
    }
    var month: String { formatted(Date.FormatStyle(locale: Locale(identifier: "en_US")).month(.wide).year()) }
    var clock: String { formatted(Date.FormatStyle(locale: Locale(identifier: "en_US")).hour().minute()) }
    var ago: String {
        let minutes = Int(Date.now.timeIntervalSince(self) / 60)
        if minutes < 1 { return "Just now" }
        if minutes < 60 { return "\(minutes) min ago" }
        if Calendar.current.isDateInToday(self) { return "\(minutes / 60) h ago" }
        if Calendar.current.isDateInYesterday(self) { return "Yesterday, \(clock)" }
        return "\(day), \(clock)"
    }
    static func on(_ month: Int, _ day: Int, _ hour: Int = 12, year: Int = 2026) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: hour)) ?? .now
    }
}

struct Category: Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
    let section: String
    let tone: UInt32
    var color: Color { Color(hex: tone) }

    static let all: [Category] = [
        .init(id: "dining", name: "Dining out", icon: "fork.knife", section: "Food and drink", tone: 0xBF6B0C),
        .init(id: "groceries", name: "Groceries", icon: "cart", section: "Food and drink", tone: 0x5B7F1C),
        .init(id: "coffee", name: "Coffee", icon: "cup.and.saucer", section: "Food and drink", tone: 0x8A5A3C),
        .init(id: "lodging", name: "Hotel and rent", icon: "house", section: "Home", tone: 0x0B7A63),
        .init(id: "utilities", name: "Utilities", icon: "bolt", section: "Home", tone: 0x9A7B00),
        .init(id: "internet", name: "Internet and phone", icon: "wifi", section: "Home", tone: 0x2E63A8),
        .init(id: "transport", name: "Car and bike", icon: "bicycle", section: "Transport", tone: 0x0B6B78),
        .init(id: "taxi", name: "Taxi", icon: "car", section: "Transport", tone: 0x46618A),
        .init(id: "flight", name: "Flight", icon: "airplane", section: "Transport", tone: 0x5561B0),
        .init(id: "fun", name: "Activities", icon: "mountain.2", section: "Entertainment", tone: 0x6B4FA8),
        .init(id: "movies", name: "Films and music", icon: "ticket", section: "Entertainment", tone: 0xA63D6D),
        .init(id: "gifts", name: "Gifts", icon: "gift", section: "Life", tone: 0xB23A48),
        .init(id: "health", name: "Health", icon: "cross.case", section: "Life", tone: 0x3C7A5A),
        .init(id: "general", name: "General", icon: "doc.plaintext", section: "Other", tone: 0x5C6B66),
    ]
    static func named(_ id: String) -> Category { all.first { $0.id == id } ?? all[all.count - 1] }

    /// Picks a category from words in the title, the way a person would expect.
    static func guess(_ title: String) -> String? {
        let words: [(String, [String])] = [
            ("coffee", ["coffee", "cafe", "tea", "latte"]), ("groceries", ["grocer", "market", "supermarket"]),
            ("dining", ["dinner", "lunch", "brunch", "breakfast", "pizza", "restaurant", "food", "bbq", "noodle", "pho"]),
            ("lodging", ["villa", "hotel", "rent", "hostel", "airbnb", "room"]), ("utilities", ["electric", "water", "gas bill"]),
            ("internet", ["internet", "wifi", "phone"]), ("taxi", ["taxi", "grab", "uber", "ride"]),
            ("flight", ["flight", "airplane", "plane"]), ("transport", ["bike", "motorbike", "fuel", "petrol", "bus", "train", "parking"]),
            ("fun", ["tour", "ticket", "museum", "hike", "karaoke"]), ("movies", ["movie", "film", "netflix", "spotify", "concert"]),
            ("gifts", ["gift", "present", "flowers"]), ("health", ["pharmacy", "doctor", "medicine"]),
        ]
        let text = title.lowercased()
        return words.first { $0.1.contains { text.contains($0) } }?.0
    }
}
