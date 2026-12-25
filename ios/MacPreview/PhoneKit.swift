import AppKit
import SwiftUI

// iOS-looking stand-ins used only by the Mac preview.

extension Color {
    static func adaptive(_ light: Int, _ dark: Int) -> Color {
        Color(nsColor: NSColor(name: nil) { look in
            let v = look.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: CGFloat(v >> 16 & 255) / 255, green: CGFloat(v >> 8 & 255) / 255, blue: CGFloat(v & 255) / 255, alpha: 1)
        })
    }
    static let page = adaptive(0xFFFFFF, 0x000000)
    static let grouped = adaptive(0xF2F2F7, 0x1C1C1E)
    static let card = adaptive(0xFFFFFF, 0x2C2C2E)
    static let segmentTrack = adaptive(0x767680, 0x767680).opacity(0.24)
    static let segmentPill = adaptive(0xFFFFFF, 0x636366)
}

extension TripStore {
    static var previewFile: URL {
        let dir = URL.applicationSupportDirectory.appending(path: "SplitConceptPreview")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appending(path: "trip.json")
    }
}

struct PhoneDismiss: Sendable {
    var action: @MainActor @Sendable () -> Void = {}
    @MainActor func callAsFunction() { action() }
}
private struct PhoneDismissKey: EnvironmentKey { static let defaultValue = PhoneDismiss() }
extension EnvironmentValues {
    var phoneDismiss: PhoneDismiss {
        get { self[PhoneDismissKey.self] }
        set { self[PhoneDismissKey.self] = newValue }
    }
}

struct PhoneTextButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.foregroundStyle(Color.brand).contentShape(.rect).opacity(configuration.isPressed ? 0.4 : 1)
    }
}

struct Segments<Value: Hashable>: View {
    @Binding var selection: Value
    let items: [(Value, String)]
    @Namespace private var pill

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.0) { value, title in
                let isOn = value == selection
                Button { withAnimation(.snappy(duration: 0.25)) { selection = value } } label: {
                    Text(title)
                        .font(.system(size: 13, weight: isOn ? .semibold : .medium))
                        .lineLimit(1).minimumScaleFactor(0.8)
                        .padding(.horizontal, 6)
                        .frame(maxWidth: .infinity, minHeight: 28)
                        .background {
                            if isOn {
                                RoundedRectangle(cornerRadius: 7).fill(Color.segmentPill)
                                    .shadow(color: .black.opacity(0.12), radius: 3, y: 2)
                                    .matchedGeometryEffect(id: "pill", in: pill)
                            }
                        }
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .padding(2)
        .background(Color.segmentTrack, in: .rect(cornerRadius: 9))
    }
}

/// Take the place of SwiftUI's Form and Section, which draw Mac controls here.
struct Form<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        ScrollView { VStack(alignment: .leading, spacing: 22) { content }.padding(.horizontal, 16).padding(.vertical, 12) }
            .scrollIndicators(.never)
    }
}

struct Section<Content: View>: View {
    let title: String?
    let content: Content
    init(_ title: String? = nil, @ViewBuilder content: () -> Content) { self.title = title; self.content = content() }
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            if let title { Text(title).font(.system(size: 13)).textCase(.uppercase).foregroundStyle(.secondary).padding(.leading, 16) }
            VStack(spacing: 0) {
                Group(subviews: content) { rows in
                    ForEach(rows) { row in
                        row.padding(.horizontal, 16).padding(.vertical, 6).frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        if row.id != rows.last?.id { Divider().padding(.leading, 16) }
                    }
                }
            }
            .background(Color.card, in: .rect(cornerRadius: 10))
        }
    }
}

/// Inline navigation bar.
struct PhoneBar<Leading: View, Trailing: View>: View {
    let title: String
    @ViewBuilder let leading: Leading
    @ViewBuilder let trailing: Trailing
    var body: some View {
        ZStack {
            Text(title).font(.system(size: 17, weight: .semibold))
            HStack { leading; Spacer(); trailing }
        }
        .frame(height: 44)
        .padding(.horizontal, 16)
    }
}

/// Navigation push, sheet and menu, all kept inside the phone screen.
struct PhoneShell: ViewModifier {
    @Environment(TripStore.self) private var store
    @Binding var isSettling: Bool
    @Binding var isAdding: Bool
    @State private var menuOpen = false

    func body(content: Content) -> some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                PhoneBar(title: "Đà Lạt trip") {} trailing: {
                    Button { menuOpen = true } label: {
                        Image(systemName: "ellipsis").font(.system(size: 19, weight: .medium)).frame(width: 44, height: 44, alignment: .trailing)
                    }
                    .accessibilityLabel("More")
                }
                content
            }
            .padding(.top, Phone.top)
            .background(Color.page)
            .offset(x: isSettling ? -110 : 0)
            .overlay { Color.black.opacity(isSettling ? 0.15 : 0).allowsHitTesting(false) }
            .allowsHitTesting(!isSettling && !isAdding)
            .accessibilityHidden(isSettling || isAdding)

            if isSettling {
                VStack(spacing: 0) {
                    PhoneBar(title: "Settle up") {
                        Button { isSettling = false } label: {
                            HStack(spacing: 5) { Image(systemName: "chevron.left").fontWeight(.semibold); Text("Đà Lạt trip") }.frame(height: 44)
                        }
                        .padding(.leading, -8)
                        .accessibilityLabel("Back")
                    } trailing: {}
                    SettleView()
                }
                .padding(.top, Phone.top)
                .background(Color.page)
                .environment(\.phoneDismiss, PhoneDismiss { isSettling = false })
                .transition(.move(edge: .trailing))
                .zIndex(1)
            }
            if isAdding {
                Color.black.opacity(0.35).contentShape(.rect).onTapGesture {}.transition(.opacity).zIndex(2).accessibilityHidden(true)
                VStack(spacing: 0) {
                    PhoneBar(title: "Add expense") {
                        Button("Cancel") { isAdding = false }.frame(height: 44).keyboardShortcut(.cancelAction)
                    } trailing: {}
                    .padding(.top, 6)
                    AddExpenseView()
                }
                .background(Color.grouped)
                .backgroundStyle(Color.grouped)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 12, topTrailingRadius: 12, style: .continuous))
                .padding(.top, Phone.top + 8)
                .environment(\.phoneDismiss, PhoneDismiss { isAdding = false })
                .transition(.move(edge: .bottom))
                .zIndex(3)
            }
            if menuOpen {
                ZStack(alignment: .topTrailing) {
                    Color.black.opacity(0.001).contentShape(.rect).onTapGesture { menuOpen = false }
                    Button { menuOpen = false; store.reset() } label: {
                        HStack { Text("Restore sample trip"); Spacer(); Image(systemName: "arrow.counterclockwise") }
                            .foregroundStyle(Color.primary).padding(.horizontal, 16).frame(width: 250, height: 46)
                    }
                    .background(Color.card, in: .rect(cornerRadius: 13))
                    .shadow(color: .black.opacity(0.25), radius: 24, y: 8)
                    .padding(.trailing, 12).padding(.top, Phone.top + 46)
                }
                .transition(.opacity.combined(with: .scale(scale: 0.6, anchor: UnitPoint(x: 0.92, y: 0.12))))
                .zIndex(4)
            }
        }
        .animation(.smooth(duration: 0.35), value: isSettling)
        .animation(.smooth(duration: 0.4), value: isAdding)
        .animation(.snappy(duration: 0.22), value: menuOpen)
    }
}
