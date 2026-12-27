import SwiftUI

/// A picture from design/illustrations. Decorative, so VoiceOver skips it.
struct Art: View {
    let name: String
    let size: CGFloat
    init(_ name: String, size: CGFloat) { self.name = name; self.size = size }
    var body: some View {
        Image(decorative: "Art/" + name).resizable().scaledToFit().frame(width: size, height: size)
    }
}

/// A scene that fills a band of the screen, edge to edge.
struct Scenery: View {
    let name: String
    let height: CGFloat
    init(_ name: String, height: CGFloat) { self.name = name; self.height = height }
    var body: some View {
        // The clear view sets the size, so the picture can be cropped without pushing the layout.
        Color.clear.frame(maxWidth: .infinity).frame(height: height)
            .overlay { Image(decorative: "Art/" + name).resizable().scaledToFill() }
            .clipped()
    }
}

/// A picture cut into one piece per person. It stays cut while money is open, and closes when you are settled up.
struct CutArt: View {
    let name: String
    let size: CGFloat
    /// How many people share it. More than six pieces would be too thin to read.
    let people: Int
    let open: Bool
    /// What is on screen. It waits behind a sheet, so you see the pieces close when the sheet is gone.
    @State private var shown: Bool?
    @Environment(Router.self) private var router
    @Environment(\.accessibilityReduceMotion) private var still

    private static let gap: CGFloat = 0.07, side: CGFloat = 0.022

    var body: some View {
        let pieces = min(max(people, 1), 6), open = shown ?? open
        ZStack {
            ForEach(0..<pieces, id: \.self) { index in
                ZStack {
                    // The cut side of the piece, so it reads as a solid thing.
                    if index > 0 { Art(name, size: size).brightness(-0.28).clipShape(Piece(index: index, count: pieces, extra: Self.side)).opacity(open ? 1 : 0) }
                    Art(name, size: size).clipShape(Piece(index: index, count: pieces, extra: 0))
                }
                .offset(open ? shift(index, pieces) : .zero)
            }
            // Covers the hairlines between closed pieces.
            Art(name, size: size).opacity(open ? 0 : 1)
        }
        .scaleEffect(open ? 1 / (1 + CGFloat(pieces - 1) * Self.gap) : 1)
        .frame(width: size, height: size)
        .animation(still ? nil : .bouncy(duration: 0.6), value: open)
        .accessibilityHidden(true)
        .onAppear { shown = self.open }
        .onChange(of: self.open) { if router.covers.isEmpty { shown = self.open } }
        .onChange(of: router.covers.isEmpty) { _, clear in
            guard clear, shown != self.open else { return }
            Task { try? await Task.sleep(for: .seconds(0.45)); shown = self.open }
        }
    }

    private func shift(_ index: Int, _ count: Int) -> CGSize {
        let step = CGFloat(index) - CGFloat(count - 1) / 2
        // Sideways moves follow the cut, so every gap stays the same width.
        let slide = (index.isMultiple(of: 2) ? -1 : 1) * size * 0.03
        return CGSize(width: slide, height: step * size * Self.gap - slide * tan(.pi / 6))
    }

    /// One band of the picture. The cuts rise at 30°, like the facets in the Splitwise icon.
    private struct Piece: Shape {
        let index: Int
        let count: Int
        /// Reaches a little above the cut, as a part of the height.
        let extra: CGFloat
        func path(in rect: CGRect) -> Path {
            let rise = rect.width * 2 * tan(.pi / 6), far = rect.height * 2
            let edge = { (cut: Int) -> CGFloat in
                if cut == 0 { return -far }
                if cut == count { return rect.height + far }
                return rect.midY + (CGFloat(cut) - CGFloat(count) / 2) * rect.height * 0.8 / CGFloat(count)
            }
            let top = edge(index) - extra * rect.height, bottom = edge(index + 1), left = rect.midX - rect.width, right = rect.midX + rect.width
            return Path { path in
                path.move(to: CGPoint(x: left, y: top + rise / 2))
                path.addLine(to: CGPoint(x: right, y: top - rise / 2))
                path.addLine(to: CGPoint(x: right, y: bottom - rise / 2))
                path.addLine(to: CGPoint(x: left, y: bottom + rise / 2))
                path.closeSubpath()
            }
        }
    }
}
