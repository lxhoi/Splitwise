import SwiftUI
import TripLedger

extension Color {
    static let brand = Color("Brand")
    static let onBrand = Color("OnBrand")
    static let owe = Color("Owe")
    static let back = Color("Back")
    static let panel = Color("Panel")

    static func balance(_ cents: Int) -> Color { cents < 0 ? .owe : cents > 0 ? .back : .primary }

    static func person(_ id: String) -> Color {
        switch id {
        case "khoa": Color(red: 0.42, green: 0.31, blue: 0.66)
        case "mai": Color(red: 0.65, green: 0.24, blue: 0.43)
        case "linh": Color(red: 0.18, green: 0.39, blue: 0.66)
        default: Color(red: 0.04, green: 0.35, blue: 0.29)
        }
    }
}

struct BigAmount: View {
    let label: String
    let text: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label).font(.headline)
            Text(text)
                .font(.system(.largeTitle, weight: .bold).width(.condensed))
                .scaleEffect(1.4, anchor: .topLeading)
                .padding(.bottom, 16)
                .foregroundStyle(color)
                .contentTransition(.numericText())
        }
        .monospacedDigit()
        .accessibilityElement(children: .combine)
    }
}

/// A label on the left and an amount on the right.
struct AmountRow: View {
    let label: String
    let cents: Int

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
            Spacer()
            Text(Money.plain(cents))
        }
        .accessibilityElement(children: .combine)
    }
}

struct MainButtonStyle: ButtonStyle {
    var quiet = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .monospacedDigit()
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 52)
            .padding(.horizontal, 8)
            .foregroundStyle(!isEnabled ? Color.secondary : quiet ? .primary : .onBrand)
            .background(!isEnabled || quiet ? Color.panel : .brand, in: .rect(cornerRadius: 14))
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// Actions fixed under the content. The scroll view ends above it, so it covers no row.
struct Dock<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        VStack(spacing: 10) { content }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.background)
            .overlay(alignment: .top) { Divider() }
    }
}
