import SwiftUI

/// A drawing from design/illustrations/draw.js. Decorative, so VoiceOver skips it.
struct Art: View {
    let name: String
    let size: CGFloat
    init(_ name: String, size: CGFloat) { self.name = name; self.size = size }
    var body: some View {
        Image(decorative: "Art/" + name).resizable().scaledToFit().frame(width: size, height: size)
    }
}

/// A drawing cut into one piece per person. It stays cut while money is open, and closes when you are settled up.
struct CutArt: View {
    let name: String
    let size: CGFloat
    /// How many people share it. More than six pieces would be too thin to read.
    let people: Int
    let open: Bool

    var body: some View {
        let pieces = min(max(people, 1), 6)
        ZStack {
            ForEach(0..<pieces, id: \.self) { index in
                let piece = Piece(index: index, count: pieces)
                Art(name, size: size)
                    .overlay {
                        // The outline along the cut, only where there is drawing.
                        piece.stroke(Color.ink, lineWidth: size * 0.04).mask { Art(name, size: size) }.opacity(open ? 1 : 0)
                    }
                    .clipShape(piece)
                    .offset(open ? shift(index, pieces) : .zero)
            }
            // Covers the hairlines between closed pieces.
            Art(name, size: size).opacity(open ? 0 : 1)
        }
        .frame(width: size, height: size)
        .animation(.bouncy(duration: 0.6), value: open)
        .accessibilityHidden(true)
    }

    private func shift(_ index: Int, _ count: Int) -> CGSize {
        let step = CGFloat(index) - CGFloat(count - 1) / 2
        // Sideways moves follow the cut, so every gap stays the same width.
        let slide = (index.isMultiple(of: 2) ? -1 : 1) * size * 0.03
        return CGSize(width: slide, height: step * size * 0.055 - slide * tan(.pi / 6))
    }

    /// One band of the drawing. The cuts rise at 30°, like the facets in the Splitwise icon.
    private struct Piece: Shape {
        let index: Int
        let count: Int
        func path(in rect: CGRect) -> Path {
            let rise = rect.width * 2 * tan(.pi / 6), far = rect.height * 2
            let edge = { (cut: Int) -> CGFloat in
                if cut == 0 { return -far }
                if cut == count { return rect.height + far }
                return rect.midY + (CGFloat(cut) - CGFloat(count) / 2) * rect.height * 0.8 / CGFloat(count)
            }
            let top = edge(index), bottom = edge(index + 1), left = rect.midX - rect.width, right = rect.midX + rect.width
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
