import SwiftUI

/// A picture from design/illustrations. Decorative, so VoiceOver skips it.
struct Art: View {
    let name: String
    let size: CGFloat
    nonisolated init(_ name: String, size: CGFloat) { self.name = name; self.size = size }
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
    /// Set on the overall balance: the picture is whole when this tab opens, then gets cut in front of you.
    var tab: Tab?
    /// How far the blade has run, and whether its line still shows.
    @State private var cut: CGFloat = 0
    @State private var line = true
    /// How hard the pieces are thrown apart. They rest at 1.
    @State private var force: CGFloat = 1
    /// The short pull back before the blow.
    @State private var braced = false
    /// What is on screen. It waits behind a sheet, so you see the pieces close when the sheet is gone.
    @State private var shown: Bool?
    @Environment(Router.self) private var router
    @Environment(\.accessibilityReduceMotion) private var still

    private static let gap: CGFloat = 0.07, side: CGFloat = 0.022

    var body: some View {
        let pieces = min(max(people, 1), 6), open = shown ?? (cutsLive ? false : open)
        ZStack {
            ForEach(0..<pieces, id: \.self) { index in
                ZStack {
                    // The cut side of the piece, so it reads as a solid thing.
                    if index > 0 { Art(name, size: size).brightness(-0.28).clipShape(Piece(index: index, count: pieces, extra: Self.side)).opacity(open ? 1 : 0) }
                    Art(name, size: size).clipShape(Piece(index: index, count: pieces, extra: 0))
                }
                .rotationEffect(.degrees(open ? Double(force - 1) * (index.isMultiple(of: 2) ? -2.2 : 2.2) : 0))
                .offset(open ? shift(index, pieces) : .zero)
            }
            // Covers the hairlines between closed pieces. It goes at once on opening, or a whole picture would linger over the pieces.
            Art(name, size: size).opacity(open ? 0 : 1).animation(still || open ? nil : .bouncy(duration: 0.6), value: open)
        }
        .scaleEffect(open ? 1 / (1 + CGFloat(pieces - 1) * Self.gap) : 1)
        .frame(width: size, height: size)
        .animation(still ? nil : cutsLive ? .easeOut(duration: 0.09) : .bouncy(duration: 0.6), value: open)
        .overlay {
            if cutsLive {
                ZStack {
                    // The blade is seen past the edges, the cut only on the picture.
                    CutLines(count: pieces, reach: 0.72).trim(from: max(cut - 0.45, 0), to: cut).stroke(Color.brand, style: .init(lineWidth: 3, lineCap: .round))
                    CutLines(count: pieces, reach: 0.48).trim(from: 0, to: cut).stroke(Color.ground, style: .init(lineWidth: 5))
                }
                .opacity(line ? 1 : 0)
            }
        }
        .scaleEffect(braced ? 0.93 : 1).rotationEffect(.degrees(braced ? 5 : 0))
        .accessibilityHidden(true)
        .onAppear { if !cutsLive { shown = self.open } }
        .task(id: Cue(here: tab == router.tab, still: still)) { await play() }
        .onChange(of: self.open) { if router.covers.isEmpty { shown = self.open } }
        .onChange(of: router.covers.isEmpty) { _, clear in
            guard clear, shown != self.open else { return }
            Task { try? await Task.sleep(for: .seconds(0.45)); shown = self.open }
        }
    }

    private struct Cue: Equatable { let here: Bool, still: Bool }
    private var cutsLive: Bool { tab != nil && !still }

    /// Whole, a short pull back, one fast blow, and the pieces are thrown apart before they settle.
    private func play() async {
        guard let tab else { return }
        guard !still else { shown = open; force = 1; braced = false; return }
        var reset = Transaction(); reset.disablesAnimations = true
        withTransaction(reset) { shown = false; cut = 0; line = true; force = 1; braced = false }
        guard tab == router.tab, open else { return }
        do {
            try await Task.sleep(for: .seconds(0.45))
            withAnimation(.easeOut(duration: 0.18)) { braced = true }
            try await Task.sleep(for: .seconds(0.22))
            withAnimation(.linear(duration: 0.07)) { cut = 1; braced = false }
            try await Task.sleep(for: .seconds(0.07))
        } catch { return }
        force = 3
        shown = open
        withAnimation(.easeOut(duration: 0.08)) { line = false }
        // Held wide for a moment, so the blow lands.
        try? await Task.sleep(for: .seconds(0.15))
        withAnimation(.spring(duration: 0.34, bounce: 0.18)) { force = 1 }
    }

    private func shift(_ index: Int, _ count: Int) -> CGSize {
        let step = CGFloat(index) - CGFloat(count - 1) / 2
        // Sideways moves follow the cut, so every gap stays the same width.
        let slide = (index.isMultiple(of: 2) ? -1 : 1) * size * 0.03
        return CGSize(width: slide * force, height: (step * size * Self.gap - slide * tan(.pi / 6)) * force)
    }

    /// Where the cuts run, from lower left to upper right.
    private struct CutLines: Shape {
        let count: Int
        /// Half its length, as a part of the width.
        let reach: CGFloat
        func path(in rect: CGRect) -> Path {
            let half = rect.width * reach, rise = half * tan(.pi / 6)
            return Path { path in
                for cut in 1..<max(count, 2) {
                    let y = rect.midY + (CGFloat(cut) - CGFloat(count) / 2) * rect.height * 0.8 / CGFloat(count)
                    path.move(to: CGPoint(x: rect.midX - half, y: y + rise))
                    path.addLine(to: CGPoint(x: rect.midX + half, y: y - rise))
                }
            }
        }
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

/// The things you share, floating in the air at different depths. They drift gently on their own, slide past each other as the page moves, and drift harder while it is being scrolled.
struct FloatingScene: View {
    let height: CGFloat
    @State private var drift = Drift()
    @Environment(Router.self) private var router
    @Environment(\.accessibilityReduceMotion) private var still

    private struct Thing: Identifiable {
        let id: String
        /// The middle of the thing in the picture, so it turns around itself.
        let middle: UnitPoint
        /// Where that middle stands: x as a part of the width, y in points.
        let place: CGPoint
        /// Side of its square picture, and the height of the thing itself, in points.
        let side: CGFloat, tall: CGFloat
        /// Things closer to you drift more.
        let depth: Double
        /// How far it moves against the page as you scroll. Near things run ahead, far things stay behind.
        let slip: Double
        let period: Double
        let start: Double
    }
    /// From back to front.
    private static let things = [
        Thing(id: "suitcase", middle: UnitPoint(x: 0.48, y: 0.46), place: CGPoint(x: 0.5, y: 132), side: 254, tall: 172, depth: 0.7, slip: -0.14, period: 5.6, start: 0),
        Thing(id: "coin", middle: UnitPoint(x: 0.77, y: 0.24), place: CGPoint(x: 0.8, y: 54), side: 300, tall: 39, depth: 1.15, slip: -0.42, period: 3.7, start: 2.1),
        Thing(id: "pin", middle: UnitPoint(x: 0.17, y: 0.33), place: CGPoint(x: 0.17, y: 86), side: 254, tall: 97, depth: 1, slip: 0.2, period: 4.6, start: 4),
        Thing(id: "cup", middle: UnitPoint(x: 0.20, y: 0.74), place: CGPoint(x: 0.19, y: 196), side: 254, tall: 86, depth: 0.95, slip: 0.34, period: 4.1, start: 1.2),
        Thing(id: "ticket", middle: UnitPoint(x: 0.72, y: 0.69), place: CGPoint(x: 0.78, y: 184), side: 254, tall: 82, depth: 1.1, slip: 0.5, period: 5, start: 5.2),
    ]

    var body: some View {
        let paused = still || router.tab != .groups || !router.covers.isEmpty || !router.stack(.groups).isEmpty
        Color.clear.frame(maxWidth: .infinity).frame(height: height)
            .overlay {
                TimelineView(.animation(paused: paused)) { context in
                    let _ = drift.step(to: context.date, still: still)
                    GeometryReader { frame in
                        // A little larger, so its edge never shows.
                        Image(decorative: "Art/start-back").resizable().scaledToFill().frame(width: frame.size.width, height: height)
                            .scaleEffect(1.3).offset(y: still ? 0 : -0.15 * drift.shift)
                        ForEach(Self.things) { thing in
                            let turn = drift.phase / thing.period * 2 * .pi + thing.start
                            let spot = spot(thing, turn, width: frame.size.width)
                            Image(decorative: "Art/start-" + thing.id).resizable().frame(width: thing.side, height: thing.side)
                                .rotationEffect(.degrees(still ? 0 : cos(turn * 0.8) * drift.tilt * thing.depth), anchor: thing.middle)
                                .offset(spot)
                        }
                    }
                }
            }
            .clipped()
            .accessibilityHidden(true)
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { old, new in drift.moved(from: old, to: new) }
    }

    /// From the corner of the scene to the corner of the thing's picture.
    private func spot(_ thing: Thing, _ turn: Double, width: CGFloat) -> CGSize {
        var x = thing.place.x * width - thing.middle.x * thing.side
        var y = thing.place.y - thing.middle.y * thing.side
        if !still {
            let sway: Double = cos(turn * 0.6) * drift.reach * 0.35 * thing.depth
            let rise: Double = (sin(turn) * drift.reach + drift.trail) * thing.depth + drift.shift * thing.slip
            x += CGFloat(sway)
            y += CGFloat(held(rise, thing))
        }
        return CGSize(width: x, height: y)
    }

    /// Slows a thing down as it nears the edge, so nothing is ever cut off by the frame.
    private func held(_ rise: Double, _ thing: Thing) -> Double {
        let room = rise < 0 ? thing.place.y - thing.tall / 2 : height - thing.place.y - thing.tall / 2
        let limit = max(Double(room) - 8, 1)
        return limit * tanh(rise / limit)
    }

    /// Keeps the motion continuous: scrolling speeds the drift up and widens it, then both ease back.
    private final class Drift {
        private(set) var phase = 0.0
        /// How far the things trail behind the page, in points.
        private(set) var trail = 0.0
        /// How far the page is from where the scene first stood, in points.
        private(set) var shift = 0.0
        private var rest: CGFloat?
        private var stir = 0.0, target = 0.0, speed = 0.0
        private var last: Date?, moved: Date?

        var reach: Double { 4 + 13 * stir }
        var tilt: Double { 1.2 + 5.8 * stir }

        func moved(from old: CGFloat, to new: CGFloat) {
            let now = Date.now, distance = new - old
            if rest == nil { rest = old }
            shift = min(max(Double(new - (rest ?? new)), -170), 170)
            defer { moved = now }
            // The first move after a rest has no time to measure against.
            guard let moved, now.timeIntervalSince(moved) < 0.1 else { return }
            speed += (Double(distance) / max(now.timeIntervalSince(moved), 1 / 120) - speed) * 0.4
            target = max(target, min(abs(speed) / 1200, 1))
        }

        func step(to now: Date, still: Bool) {
            defer { last = now }
            guard !still, let last else { return }
            let time = min(max(now.timeIntervalSince(last), 0), 1 / 20)
            target *= exp(-time / 0.9)
            speed *= exp(-time / 0.12)
            stir += (target - stir) * (1 - exp(-time / 0.12))
            trail += (min(max(-speed * 0.022, -26), 26) - trail) * (1 - exp(-time / 0.13))
            phase += time * (1 + 1.4 * stir)
        }
    }
}

/// The picture of a group type. Each tap plays a short move that suits the thing, once.
struct KindArt: View {
    let kind: Group.Kind
    let size: CGFloat
    /// Goes up by one with each tap.
    let plays: Int
    @Environment(\.accessibilityReduceMotion) private var still

    /// Moves are parts of the size, turns are degrees.
    private struct Pose { var lift = 0.0, slide = 0.0, turn = 0.0, stretch = 1.0 }

    var body: some View {
        ZStack {
            switch kind {
            case .trip: trip
            case .home: home
            case .couple: couple
            case .other: other
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private var trigger: Int { still ? 0 : plays }
    /// Used inside keyframe closures, which don't run on the main actor.
    nonisolated private func part(_ name: String) -> Art { Art(kind.art + "-" + name, size: size) }

    /// The handle comes out, the case is tipped onto its wheels and pulled, then it stands up again.
    private var trip: some View {
        Color.clear.keyframeAnimator(initialValue: Pose(), trigger: trigger) { _, pose in
            ZStack {
                part("handle").offset(y: -pose.lift * size)
                part("body")
            }
            .rotationEffect(.degrees(pose.turn), anchor: UnitPoint(x: 0.68, y: 0.94)).offset(x: pose.slide * size)
        } keyframes: { _ in
            KeyframeTrack(\.lift) { CubicKeyframe(0.1, duration: 0.22); LinearKeyframe(0.1, duration: 0.62); CubicKeyframe(0, duration: 0.24) }
            KeyframeTrack(\.turn) { LinearKeyframe(0, duration: 0.16); CubicKeyframe(11, duration: 0.24); LinearKeyframe(11, duration: 0.26); SpringKeyframe(0, duration: 0.5, spring: .init(duration: 0.4, bounce: 0.2)) }
            KeyframeTrack(\.slide) { LinearKeyframe(0, duration: 0.24); CubicKeyframe(0.09, duration: 0.34); CubicKeyframe(0, duration: 0.44) }
        }
    }

    /// The roof lifts, then settles back on the walls.
    private var home: some View {
        Color.clear.keyframeAnimator(initialValue: Pose(), trigger: trigger) { _, pose in
            ZStack {
                part("base").scaleEffect(y: pose.stretch, anchor: .bottom)
                part("roof").rotationEffect(.degrees(pose.turn)).offset(y: -pose.lift * size)
            }
        } keyframes: { _ in
            KeyframeTrack(\.lift) { CubicKeyframe(0.13, duration: 0.28); LinearKeyframe(0.13, duration: 0.1); CubicKeyframe(-0.025, duration: 0.2); SpringKeyframe(0, duration: 0.35, spring: .init(duration: 0.3, bounce: 0.15)) }
            KeyframeTrack(\.turn) { CubicKeyframe(-5, duration: 0.28); LinearKeyframe(-5, duration: 0.1); CubicKeyframe(0, duration: 0.2) }
            KeyframeTrack(\.stretch) { LinearKeyframe(1, duration: 0.54); CubicKeyframe(0.955, duration: 0.07); SpringKeyframe(1, duration: 0.35, spring: .init(duration: 0.3, bounce: 0.15)) }
        }
    }

    /// The two hearts come together and beat twice.
    private var couple: some View {
        Color.clear.keyframeAnimator(initialValue: Pose(), trigger: trigger) { _, pose in
            ZStack {
                part("green").scaleEffect(pose.stretch, anchor: UnitPoint(x: 0.34, y: 0.42)).offset(x: pose.slide * size, y: pose.lift * size)
                part("orange").scaleEffect(pose.stretch, anchor: UnitPoint(x: 0.71, y: 0.65)).offset(x: -pose.slide * size, y: -pose.lift * size)
            }
        } keyframes: { _ in
            KeyframeTrack(\.slide) { CubicKeyframe(0.055, duration: 0.24); LinearKeyframe(0.055, duration: 0.56); CubicKeyframe(0, duration: 0.3) }
            KeyframeTrack(\.lift) { CubicKeyframe(0.03, duration: 0.24); LinearKeyframe(0.03, duration: 0.56); CubicKeyframe(0, duration: 0.3) }
            KeyframeTrack(\.stretch) { LinearKeyframe(1, duration: 0.2); CubicKeyframe(1.09, duration: 0.13); CubicKeyframe(1, duration: 0.17); CubicKeyframe(1.07, duration: 0.13); CubicKeyframe(1, duration: 0.2) }
        }
    }

    /// A gust: the flag swings around its pole and the tent gives a little.
    private var other: some View {
        Color.clear.keyframeAnimator(initialValue: Pose(), trigger: trigger) { _, pose in
            ZStack {
                part("body")
                part("flag").rotation3DEffect(.degrees(pose.turn), axis: (x: 0, y: 1, z: 0), anchor: UnitPoint(x: 0.467, y: 0.16), perspective: 0.3)
            }
            .scaleEffect(x: 1, y: pose.stretch, anchor: UnitPoint(x: 0.5, y: 0.88))
            .transformEffect(CGAffineTransform(a: 1, b: 0, c: -pose.slide, d: 1, tx: pose.slide * size * 0.88, ty: 0))
        } keyframes: { _ in
            KeyframeTrack(\.turn) { CubicKeyframe(62, duration: 0.18); CubicKeyframe(-28, duration: 0.2); CubicKeyframe(48, duration: 0.2); CubicKeyframe(-16, duration: 0.22); CubicKeyframe(0, duration: 0.25) }
            KeyframeTrack(\.slide) { CubicKeyframe(0.07, duration: 0.24); CubicKeyframe(-0.03, duration: 0.26); CubicKeyframe(0.02, duration: 0.24); CubicKeyframe(0, duration: 0.26) }
            KeyframeTrack(\.stretch) { CubicKeyframe(0.965, duration: 0.24); CubicKeyframe(1.015, duration: 0.26); CubicKeyframe(1, duration: 0.3) }
        }
    }
}
