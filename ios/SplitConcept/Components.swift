import ImageIO
import SwiftUI
import TripLedger

// MARK: Screen scaffolds

/// A screen: a bar on top, content that scrolls, and a dock that never covers a row.
struct Screen<Content: View, Trailing: View, Bottom: View>: View {
    var title: String
    /// Colours the bar, so it continues into a header of the same colour.
    var field: Color?
    /// Root screens have no back button and leave room for the tab bar.
    var root = false
    @ViewBuilder var content: Content
    @ViewBuilder var trailing: Trailing
    @ViewBuilder var bottom: Bottom
    @Environment(\.phone) private var phone
    @Environment(Router.self) private var router

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                if !root { Text(title).font(.strong).lineLimit(1).padding(.horizontal, 96) }
                HStack(spacing: 4) {
                    if root { Text(title).font(.h1) } else { IconButton("chevron.left", "Back") { router.pop() } }
                    Spacer()
                    trailing
                }
            }
            .padding(.leading, root ? 20 : 8).padding(.trailing, 8)
            .frame(height: 52)
            .padding(.top, phone.top)
            .background(field ?? .ground)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, root ? 32 + TabBar.height + phone.bottom : 32)
            }
            .scrollIndicators(.never)
            bottom
        }
        .background(Color.ground)
        .foregroundStyle(Color.ink)
        .darkArea(.none)
    }
}

extension Screen where Trailing == EmptyView {
    init(title: String, field: Color? = nil, root: Bool = false, @ViewBuilder content: () -> Content, @ViewBuilder bottom: () -> Bottom) {
        self.init(title: title, field: field, root: root, content: content, trailing: { EmptyView() }, bottom: bottom)
    }
}
extension Screen where Bottom == EmptyView {
    init(title: String, field: Color? = nil, root: Bool = false, @ViewBuilder content: () -> Content, @ViewBuilder trailing: () -> Trailing) {
        self.init(title: title, field: field, root: root, content: content, trailing: trailing, bottom: { EmptyView() })
    }
}
extension Screen where Trailing == EmptyView, Bottom == EmptyView {
    init(title: String, field: Color? = nil, root: Bool = false, @ViewBuilder content: () -> Content) {
        self.init(title: title, field: field, root: root, content: content, trailing: { EmptyView() }, bottom: { EmptyView() })
    }
}

/// A sheet: close on the left, title, optional text action on the right.
struct Panel<Content: View, Bottom: View>: View {
    var title: String
    var field = Color.ground
    /// Replaces the close button with a back arrow for steps inside one sheet.
    var back: (() -> Void)?
    @ViewBuilder var content: Content
    @ViewBuilder var bottom: Bottom
    @Environment(\.phone) private var phone
    @Environment(Router.self) private var router

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Text(title).font(.strong).lineLimit(1).padding(.horizontal, 60)
                HStack {
                    if let back { IconButton("chevron.left", "Back", action: back) } else { IconButton("xmark", "Close") { router.close() } }
                    Spacer()
                }
            }
            .padding(.horizontal, 8).frame(height: 56)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20).padding(.top, 4).padding(.bottom, Bottom.self == EmptyView.self ? phone.bottom + 16 : 32)
            }
            .scrollIndicators(.never)
            bottom
        }
        .background(field)
        .foregroundStyle(Color.ink)
    }
}
extension Panel where Bottom == EmptyView {
    init(title: String, back: (() -> Void)? = nil, @ViewBuilder content: () -> Content) {
        self.init(title: title, back: back, content: content, bottom: { EmptyView() })
    }
}

/// Main actions, fixed under the content.
struct Dock<Content: View>: View {
    @ViewBuilder var content: Content
    @Environment(\.phone) private var phone
    var body: some View {
        VStack(spacing: 12) { content }
            .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, max(phone.bottom, 12))
            .background(Color.card)
            .overlay(alignment: .top) { Color.line.frame(height: 1) }
    }
}

// MARK: Buttons

struct BigButton: ButtonStyle {
    enum Look { case main, settle, quiet, danger }
    var look = Look.main
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.face(19, .bold)).multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, 12)
            .foregroundStyle(!enabled ? Color.muted : look == .main || look == .settle ? .white : look == .danger ? .danger : .ink)
            .background(!enabled ? Color.line.opacity(0.6) : look == .main ? .action : look == .settle ? .settle : .card, in: .capsule)
            .overlay { if enabled && (look == .quiet || look == .danger) { Capsule().strokeBorder(Color.line, lineWidth: 1.5) } }
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

extension ButtonStyle where Self == BigButton {
    static var main: BigButton { BigButton() }
    static var settle: BigButton { BigButton(look: .settle) }
    static var quiet: BigButton { BigButton(look: .quiet) }
    static var dangerous: BigButton { BigButton(look: .danger) }
}

/// A full-width row that dims while pressed.
struct RowStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(configuration.isPressed ? Color.pressed : .clear)
            .contentShape(.rect)
    }
}
extension ButtonStyle where Self == RowStyle { static var row: RowStyle { RowStyle() } }

/// Text-only button with a full touch target.
struct LinkStyle: ButtonStyle {
    var color = Color.brand
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.face(15, .semibold)).foregroundStyle(color)
            .frame(minHeight: 44).contentShape(.rect).opacity(configuration.isPressed ? 0.6 : 1)
    }
}
extension ButtonStyle where Self == LinkStyle {
    static var textLink: LinkStyle { LinkStyle() }
    static func textLink(_ color: Color) -> LinkStyle { LinkStyle(color: color) }
}

struct IconButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    init(_ icon: String, _ label: String, action: @escaping () -> Void) { self.icon = icon; self.label = label; self.action = action }
    var body: some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 18, weight: .semibold)).frame(width: 44, height: 44).contentShape(.rect)
        }
        .buttonStyle(.plain).accessibilityLabel(label).help(label)
    }
}

struct Chip: View {
    let title: String
    var icon: String?
    var selected = false
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon { Image(systemName: icon).font(.system(size: 13, weight: .semibold)) }
                Text(title).font(.face(14, .medium)).lineLimit(1)
            }
            .padding(.horizontal, 14).frame(height: 36)
            .foregroundStyle(selected ? Color.white : .ink)
            .background(selected ? Color.action : .card, in: .capsule)
            .overlay { if !selected { Capsule().strokeBorder(Color.line) } }
            .frame(minHeight: 44).contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct Segments<Value: Hashable>: View {
    let options: [(Value, String)]
    @Binding var selection: Value
    var body: some View {
        HStack(spacing: 4) {
            ForEach(options, id: \.0) { value, title in
                Button { withAnimation(.snappy(duration: 0.2)) { selection = value } } label: {
                    Text(title).font(.face(14, .semibold)).lineLimit(1).minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .foregroundStyle(selection == value ? Color.white : .ink)
                        .background(selection == value ? Color.action : .clear, in: .capsule)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain).accessibilityAddTraits(selection == value ? .isSelected : [])
            }
        }
        .padding(4).background(Color.card, in: .capsule)
    }
}

struct Switch: View {
    @Binding var on: Bool
    let label: String
    var body: some View {
        Button { withAnimation(.snappy(duration: 0.2)) { on.toggle() } } label: {
            Capsule().fill(on ? Color.brand : Color(hex: 0x8A9095)).frame(width: 50, height: 30)
                .overlay(alignment: on ? .trailing : .leading) { Circle().fill(.white).padding(3) }
                .frame(height: 44).contentShape(.rect)
        }
        .buttonStyle(.plain).accessibilityLabel(label).accessibilityValue(on ? "On" : "Off")
    }
}

// MARK: Fields

struct Field: View {
    let label: String
    @Binding var text: String
    var hint = ""
    var error: String?
    var secret = false
    @State private var shown = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.face(14, .medium))
            HStack {
                if secret && !shown {
                    SecureField("", text: $text, prompt: Text(hint).foregroundStyle(Color.muted)).focused($focused).accessibilityLabel(label)
                } else {
                    TextField("", text: $text, prompt: Text(hint).foregroundStyle(Color.muted)).focused($focused).accessibilityLabel(label)
                }
                if secret { IconButton(shown ? "eye.slash" : "eye", shown ? "Hide password" : "Show password") { shown.toggle() } }
            }
            .textFieldStyle(.plain).font(.text)
            .padding(.leading, 14).padding(.trailing, secret ? 2 : 14).frame(height: 52)
            .background(Color.card, in: .rect(cornerRadius: 16))
            .overlay { RoundedRectangle(cornerRadius: 16).stroke(error != nil ? Color.danger : focused ? .brand : .line, lineWidth: focused || error != nil ? 2 : 1) }
            .contentShape(.rect).onTapGesture { focused = true }
            if let error { ErrorLine(error) }
        }
    }
}

struct SearchField: View {
    @Binding var text: String
    var hint = "Search"
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(Color.muted)
            TextField("", text: $text, prompt: Text(hint).foregroundStyle(Color.muted)).textFieldStyle(.plain).font(.text)
            if !text.isEmpty { IconButton("xmark.circle.fill", "Clear") { text = "" } }
        }
        .padding(.leading, 14).padding(.trailing, text.isEmpty ? 14 : 0).frame(height: 48)
        .background(Color.card, in: .capsule).overlay { Capsule().stroke(Color.line) }
    }
}

struct ErrorLine: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Label(text, systemImage: "exclamationmark.circle.fill").font(.face(14, .medium)).foregroundStyle(Color.danger)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: Cards and rows

struct Card<Content: View>: View {
    var padded = false
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .padding(padded ? 16 : 0)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardShape()
    }
}

struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text).font(.face(18, .bold)).accessibilityAddTraits(.isHeader)
            .padding(.top, 20).padding(.bottom, 8)
    }
}

struct Rule: View { var body: some View { Color.line.opacity(0.7).frame(height: 1).padding(.leading, 16) } }

/// Icon, title, optional detail and a chevron.
struct NavRow: View {
    var icon: String?
    let title: String
    var detail: String?
    var detailLines: Int?
    var value: String?
    var tint = Color.ink
    var chevron = true
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let icon { Image(systemName: icon).font(.system(size: 17, weight: .medium)).frame(width: 28) }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.face(16, .medium))
                    if let detail { Text(detail).font(.small).foregroundStyle(Color.muted).lineLimit(detailLines) }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                if let value { Text(value).font(.small).foregroundStyle(Color.muted) }
                if chevron { Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.muted) }
            }
            .foregroundStyle(tint)
            .padding(.horizontal, 16).padding(.vertical, 12).frame(minHeight: 56)
        }
        .buttonStyle(.row)
    }
}

struct ToggleRow: View {
    let title: String
    var detail: String?
    @Binding var on: Bool
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.face(16, .medium))
                if let detail { Text(detail).font(.small).foregroundStyle(Color.muted) }
            }
            Spacer(minLength: 8)
            Switch(on: $on, label: title)
        }
        .padding(.horizontal, 16).padding(.vertical, 8).frame(minHeight: 56)
    }
}

struct CheckRow<Lead: View>: View {
    let title: String
    var detail: String?
    let checked: Bool
    @ViewBuilder var lead: Lead
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                lead
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.face(16, .medium))
                    if let detail { Text(detail).font(.small).foregroundStyle(Color.muted) }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: checked ? "checkmark.circle.fill" : "circle").font(.system(size: 22)).foregroundStyle(checked ? Color.brand : .muted)
            }
            .padding(.horizontal, 16).padding(.vertical, 8).frame(minHeight: 56)
        }
        .buttonStyle(.row).accessibilityAddTraits(checked ? .isSelected : [])
    }
}
extension CheckRow where Lead == EmptyView {
    init(title: String, detail: String? = nil, checked: Bool, action: @escaping () -> Void) {
        self.init(title: title, detail: detail, checked: checked, lead: { EmptyView() }, action: action)
    }
}

/// Portraits of the sample people. Sources and licence are in Photos/CREDITS.md.
@MainActor enum Portrait {
    private static var loaded: [String: Image?] = [:]

    /// Only the sample addresses have a portrait. Anyone added later shows their initials.
    static func image(for email: String) -> Image? {
        guard email.hasSuffix("@example.com"), let key = email.split(separator: "@").first.map(String.init) else { return nil }
        if let known = loaded[key] { return known }
        let picture = Bundle.main.url(forResource: "portrait-" + key, withExtension: "jpg")
            .flatMap { CGImageSourceCreateWithURL($0 as CFURL, nil) }.flatMap { CGImageSourceCreateImageAtIndex($0, 0, nil) }
            .map { Image(decorative: $0, scale: 1) }
        loaded[key] = .some(picture)
        return picture
    }
}

/// A portrait, or initials when there is none.
struct Avatar: View {
    let id: String
    var size: CGFloat = 40
    @Environment(Store.self) private var store
    var body: some View {
        if let portrait = Portrait.image(for: id == Store.me ? store.data.profile.email : store.friend(id)?.email ?? "") {
            portrait.resizable().interpolation(.high).scaledToFill().frame(width: size, height: size).clipShape(.circle).accessibilityHidden(true)
        } else { initials }
    }

    private var initials: some View {
        let name = store.fullName(id)
        let letters = name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined()
        return Text(letters).font(.face(size * 0.38, .semibold)).foregroundStyle(Color.ink)
            .frame(width: size, height: size).background(Color.tile, in: .circle).accessibilityHidden(true)
    }
}

/// The one look for every small drawing in a row or a form.
struct ArtTile: View {
    let art: String
    var size: CGFloat = 48
    var body: some View {
        Art(art, size: size * 0.8).frame(width: size, height: size).background(Color.tile, in: .rect(cornerRadius: size * 0.34))
    }
}

struct GroupIcon: View {
    /// Nil stands for expenses outside groups.
    let group: Group?
    var size: CGFloat = 48
    var body: some View { ArtTile(art: group?.kind.art ?? "loose", size: size) }
}

struct CategoryIcon: View {
    let id: String
    var size: CGFloat = 48
    var body: some View { ArtTile(art: "cat-" + Category.named(id).id, size: size) }
}

/// A short action inside a card.
struct PillStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.face(14, .semibold)).lineLimit(1).foregroundStyle(Color.ink)
            .padding(.horizontal, 14).frame(height: 36).background(Color.card, in: .capsule)
            .frame(minHeight: 44).contentShape(.rect).opacity(configuration.isPressed ? 0.6 : 1)
    }
}
extension ButtonStyle where Self == PillStyle { static var pill: PillStyle { PillStyle() } }

struct Tag: View {
    let text: String
    var color = Color.muted
    var body: some View {
        Text(text).font(.face(12, .semibold)).foregroundStyle(color)
            .padding(.horizontal, 8).padding(.vertical, 3).background(color == .ink ? Color.white.opacity(0.6) : color.opacity(0.12), in: .capsule)
    }
}

/// Overlapping faces, for showing who is in a group in little space.
struct AvatarStack: View {
    let ids: [String]
    var size: CGFloat = 22
    var most = 4
    var body: some View {
        HStack(spacing: -size * 0.12) {
            ForEach(ids.prefix(most), id: \.self) { id in Avatar(id: id, size: size).overlay { Circle().stroke(Color.card, lineWidth: 1.5) } }
            if ids.count > most {
                Text("+\(ids.count - most)").font(.face(size * 0.42, .semibold)).foregroundStyle(Color.ink)
                    .frame(width: size, height: size).background(Color.line, in: .circle).overlay { Circle().stroke(Color.card, lineWidth: 1.5) }
            }
        }
        .accessibilityElement(children: .ignore).accessibilityLabel("\(ids.count) people")
    }
}

/// A large amount with smaller cents, so the whole number reads first.
struct BigAmount: View {
    let text: String
    let size: CGFloat
    init(_ text: String, size: CGFloat) { self.text = text; self.size = size }
    var body: some View {
        let dot = text.lastIndex(of: ".") ?? text.endIndex
        (Text(text[..<dot]).font(.face(size, .bold)) + Text(text[dot...]).font(.face(size * 0.58, .bold)))
            .monospacedDigit().tracking(-size * 0.03).lineLimit(1).minimumScaleFactor(0.5).accessibilityLabel(text)
    }
}

/// Up to four shortcuts of equal width, so none is cut off at the edge.
struct QuickActions: View {
    struct Item: Identifiable { let title: String; let icon: String; let action: () -> Void; var id: String { title } }
    let items: [Item]
    var body: some View {
        HStack(alignment: .top, spacing: 4) {
            ForEach(items) { item in
                Button(action: item.action) {
                    VStack(spacing: 6) {
                        Image(systemName: item.icon).font(.system(size: 19, weight: .semibold))
                            .frame(width: 52, height: 52).background(Color.card, in: .circle)
                        Text(item.title).font(.face(13, .medium)).lineLimit(1).minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity).contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Direction in words and a signed, coloured amount.
struct BalanceLabel: View {
    let purse: Purse
    /// True when the numbers describe someone else.
    var other = false
    /// Puts the amount on the first line, level with a title beside it.
    var amountFirst = false
    var body: some View {
        VStack(alignment: .trailing, spacing: amountFirst ? 2 : 0) {
            if purse.isEmpty {
                Text("Settled up").font(.small).foregroundStyle(Color.muted)
            } else {
                ForEach(purse.sorted { $0.key < $1.key }, id: \.key) { code, amount in
                    let direction = Text(amount > 0 ? (other ? "gets back" : "you get back") : (other ? "owes" : "you owe")).font(.caption13).foregroundStyle(Color.muted)
                    if !amountFirst { direction }
                    Text(Money.signed(amount, code)).font(amountFirst ? .face(17, .bold) : .strong).monospacedDigit().foregroundStyle(Color.balance(amount))
                    if amountFirst { direction }
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct AmountLine: View {
    let label: String
    let value: String
    var color = Color.ink
    var strong = false
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label).font(strong ? .strong : .text)
            Spacer(minLength: 12)
            Text(value).font(strong ? .strong : .face(16, .medium)).monospacedDigit().foregroundStyle(color)
        }
        .accessibilityElement(children: .combine)
    }
}

struct Callout: View {
    let icon: String
    let text: String
    var color = Color.ink
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon).font(.system(size: 15, weight: .semibold)).padding(.top, 1)
            Text(text).font(.small).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .foregroundStyle(color).padding(14)
        .background(color == .ink ? Color.card : color.opacity(0.1), in: .rect(cornerRadius: 18))
    }
}

struct EmptyState<Actions: View>: View {
    let art: String
    /// Drawing beside the text, so the buttons stay above the tab bar under a tall header.
    var compact = false
    let title: String
    let text: String
    @ViewBuilder var actions: Actions
    var body: some View {
        VStack(spacing: 0) {
            if compact {
                HStack(spacing: 16) {
                    Art(art, size: 104).padding(8).background(field, in: .rect(cornerRadius: 22))
                    VStack(alignment: .leading, spacing: 4) { words(22) }.multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }
                .padding([.top, .leading], 6).padding(.trailing, 16)
                VStack(spacing: 10) { actions }.padding(.horizontal, 16).padding(.vertical, 16)
            } else {
                Art(art, size: 140).frame(maxWidth: .infinity).padding(.vertical, 8).background(field, in: .rect(cornerRadius: 22)).padding(6)
                VStack(spacing: 8) {
                    words(26)
                    VStack(spacing: 10) { actions }.padding(.top, 8)
                }
                .padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 20)
            }
        }
        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity).cardShape(28)
    }

    private var field: Color { art == "trip" ? .field : .mist }

    @ViewBuilder private func words(_ size: CGFloat) -> some View {
        Text(title).font(.face(size, .bold))
        Text(text).font(.text).foregroundStyle(Color.muted)
    }
}

// MARK: Trip line

/// Balance after each expense, built as blocks. White blocks above the ground are money you get back, dark blocks below it are money you owe.
struct TripLine: View {
    struct Step: Identifiable { let id: UUID; let label: String; let art: String; let change: Int; let balance: Int }
    let steps: [Step]
    var currency = "USD"
    @Binding var selected: UUID?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { box in
                let values = steps.map(\.balance) + [0]
                let high = CGFloat(values.max() ?? 0), low = CGFloat(values.min() ?? 0)
                let width = box.size.width / CGFloat(max(steps.count, 1))
                let icon = min(width - 2, 38)
                let scale = (box.size.height - icon - 4) / max(high - low, 1)
                let ground = icon + 4 + high * scale
                ZStack(alignment: .topLeading) {
                    ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                        let height = abs(CGFloat(step.balance)) * scale
                        let top = step.balance > 0 ? ground - height : ground
                        Button { withAnimation(.snappy(duration: 0.2)) { selected = selected == step.id ? nil : step.id } } label: {
                            ZStack(alignment: .topLeading) {
                                // A little wider, so two blocks share one outline.
                                Rectangle().fill(selected == step.id ? Color.settle : step.balance > 0 ? .white : .ink)
                                    // The outline keeps white blocks clear on both greens.
                                    .overlay { Rectangle().strokeBorder(Color.ink, lineWidth: 2.5) }
                                    .frame(width: width + 1.25, height: height).offset(y: top)
                                Art(step.art, size: icon).frame(width: width).offset(y: min(top, ground) - icon - 3)
                            }
                            .frame(width: width, height: box.size.height, alignment: .topLeading).contentShape(.rect)
                        }
                        .buttonStyle(.plain).offset(x: CGFloat(index) * width)
                        .accessibilityLabel("\(step.label), \(Money.signed(step.change, currency)), balance \(Money.signed(step.balance, currency))")
                    }
                    Color.ink.frame(height: 3).padding(.horizontal, -20).offset(y: ground - 1.5).allowsHitTesting(false)
                }
            }
            .frame(height: 148)
            HStack {
                if let step = steps.first(where: { $0.id == selected }) {
                    Text("\(step.label) \(Money.signed(step.change, currency))").lineLimit(1)
                    Spacer()
                    Text("Balance \(Money.signed(step.balance, currency))").layoutPriority(1)
                } else {
                    Text(steps.first?.label ?? "").lineLimit(1)
                    Spacer()
                    Text(steps.count > 1 ? steps.last?.label ?? "" : "").lineLimit(1)
                }
            }
            .font(.face(14, .medium)).monospacedDigit()
        }
    }
}

/// The coloured top of a screen: a drawing, what the balance means, and the balance itself.
struct BalanceHeader<Picture: View, Below: View>: View {
    let label: String
    let purse: Purse
    var field = Color.field
    var empty = "Settled up"
    /// False when the label already says which way the money goes.
    var signed = true
    @ViewBuilder var picture: Picture
    @ViewBuilder var below: Below
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .bottom, spacing: 0) {
                    Text(label).font(.face(32, .bold)).tracking(-0.5).lineSpacing(-4).fixedSize(horizontal: false, vertical: true).padding(.bottom, 4)
                    Spacer(minLength: 8)
                    picture
                }
                if purse.isEmpty {
                    Text(empty).font(.face(52, .bold)).tracking(-1.5).lineLimit(1).minimumScaleFactor(0.6)
                } else {
                    let sorted = purse.bySize
                    ForEach(Array(sorted.enumerated()), id: \.element.key) { index, item in
                        BigAmount(signed ? Money.signed(item.value, item.key) : Money.plain(item.value, item.key), size: index == 0 ? 76 : 32).contentTransition(.numericText())
                    }
                }
            }
            .accessibilityElement(children: .combine)
            below
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20).padding(.bottom, 24 + SheetTop.lap)
        // Reaches above the content, so pulling down shows no gap under the bar.
        .background { field.padding(.top, -900) }
    }
}

/// Content that starts as a rounded sheet over a coloured header.
struct SheetTop: ViewModifier {
    static let lap: CGFloat = 28
    func body(content: Content) -> some View {
        content.frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.ground, in: .rect(topLeadingRadius: Self.lap, topTrailingRadius: Self.lap))
            .padding(.top, -Self.lap)
    }
}
/// The coloured strip a sheet starts over, on screens without a balance header.
struct SheetLead: View { var body: some View { Color.mist.padding(.top, -900).frame(height: SheetTop.lap + 4) } }
extension View { func sheetTop() -> some View { modifier(SheetTop()) } }

/// A drawing on a coloured strip, for the top of a form.
struct Banner: View {
    let art: String
    var field = Color.mist
    var body: some View { Art(art, size: 150).frame(maxWidth: .infinity).padding(.vertical, 10).background(field, in: .rect(cornerRadius: 28)) }
}

/// One expense or payment, with what it did to your balance.
struct EntryRow: View {
    let entry: Entry
    var showDate = false
    /// Your balance in this group right after the entry.
    var after: Int?
    @Environment(Store.self) private var store
    var body: some View {
        let change = entry.change(for: Store.me)
        HStack(spacing: 12) {
            if entry.isPayment {
                ArtTile(art: "cat-payment")
            } else {
                CategoryIcon(id: entry.category)
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(title).font(.strong).lineLimit(1).strikethrough(entry.isDeleted)
                    if !entry.history.isEmpty { Tag(text: "Edited") }
                    if entry.repeats != .never { Image(systemName: "repeat").font(.system(size: 11, weight: .bold)).foregroundStyle(Color.muted).accessibilityLabel("Repeats") }
                }
                Text((showDate ? entry.date.day + ", " : "") + detail).font(.small).foregroundStyle(Color.muted).lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 2) {
                Text(change == 0 && !entry.people.contains(Store.me) ? "Not you" : Money.signed(change, entry.currency))
                    .font(change == 0 ? .small : .strong).monospacedDigit().foregroundStyle(Color.balance(change)).strikethrough(entry.isDeleted)
                if let after, change != 0 { Text("Balance \(Money.signed(after, entry.currency))").font(.caption13).monospacedDigit().foregroundStyle(Color.muted).lineLimit(1) }
            }
            .layoutPriority(1)
        }
        .padding(.horizontal, 16).padding(.vertical, 10).frame(minHeight: 64)
        .accessibilityElement(children: .combine)
    }
    private var title: String {
        if case let .payment(from, to) = entry.kind { return "\(store.name(from)) paid \(store.object(to))" }
        return entry.title
    }
    private var detail: String {
        if entry.isPayment { return "Payment, \(Money.short(entry.amount, entry.currency))" }
        guard case let .expense(paid, _) = entry.kind else { return "" }
        let who = paid.count == 1 ? store.name(paid.keys.first ?? "") : "\(paid.count) people"
        return "\(who) paid \(Money.short(entry.amount, entry.currency))"
    }
}
