import AppKit
import SwiftUI

enum Phone {
    static let screen = CGSize(width: 393, height: 852)
    static let radius: CGFloat = 55
    static let top: CGFloat = 59
    static let bottom: CGFloat = 34
    static let bezel: CGFloat = 12
    /// Room for the side buttons.
    static let side: CGFloat = 3
    static let window = CGSize(width: 393 + 2 * (12 + 3), height: 852 + 24)
}

struct PhoneFrame<Content: View>: View {
    @ViewBuilder let content: Content
    @State private var dark = DarkArea.none

    var body: some View {
        ZStack {
            DragArea()
            hardware.allowsHitTesting(false).accessibilityHidden(true)
            content
                .frame(width: Phone.screen.width, height: Phone.screen.height)
                .environment(\.phone, PhoneInsets(top: Phone.top, bottom: Phone.bottom))
                .environment(\.colorScheme, .light)
                .background(Color.ground)
                .onPreferenceChange(DarkAreaKey.self) { area in MainActor.assumeIsolated { dark = area ?? .none } }
                .overlay { system.allowsHitTesting(false).accessibilityHidden(true) }
                .clipShape(.rect(cornerRadius: Phone.radius, style: .continuous))
        }
        .frame(width: Phone.window.width, height: Phone.window.height)
        .ignoresSafeArea()
    }

    private var hardware: some View {
        let metal = LinearGradient(colors: [Color(white: 0.46), Color(white: 0.26), Color(white: 0.34), Color(white: 0.22), Color(white: 0.42)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
        let body = RoundedRectangle(cornerRadius: Phone.radius + Phone.bezel, style: .continuous)
        return ZStack {
            SwiftUI.Group {
                key(32, y: 160, left: true)
                key(62, y: 222, left: true)
                key(62, y: 298, left: true)
                key(100, y: 250, left: false)
            }
            body.fill(metal).padding(.horizontal, Phone.side)
            body.strokeBorder(.white.opacity(0.28), lineWidth: 0.75).padding(.horizontal, Phone.side)
            RoundedRectangle(cornerRadius: Phone.radius + 8, style: .continuous).fill(.black)
                .frame(width: Phone.screen.width + 16, height: Phone.screen.height + 16)
        }
    }

    private func key(_ height: CGFloat, y: CGFloat, left: Bool) -> some View {
        RoundedRectangle(cornerRadius: 1.5)
            .fill(LinearGradient(colors: [Color(white: 0.5), Color(white: 0.24)], startPoint: .leading, endPoint: .trailing))
            .frame(width: 6, height: height)
            .position(x: left ? 3 : Phone.window.width - 3, y: y + height / 2)
    }

    private var system: some View {
        ZStack {
            HStack {
                TimelineView(.everyMinute) { Text($0.date, format: .dateTime.hour(.defaultDigits(amPM: .omitted)).minute()) }
                    .font(.system(size: 17, weight: .semibold)).frame(width: 110)
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: "cellularbars")
                    Image(systemName: "wifi")
                    Image(systemName: "battery.100percent").font(.system(size: 19))
                }
                .font(.system(size: 15, weight: .semibold)).frame(width: 110)
            }
            .padding(.horizontal, 12)
            .foregroundStyle(dark == .none ? Color.black : .white)
            .frame(height: 37).padding(.top, 13).frame(maxHeight: .infinity, alignment: .top)
            Capsule().fill(.black).strokeBorder(.white.opacity(0.1), lineWidth: 0.75).frame(width: 126, height: 37).padding(.top, 11).frame(maxHeight: .infinity, alignment: .top)
            Capsule().fill(dark == .full ? Color.white : .black).frame(width: 139, height: 5).padding(.bottom, 8).frame(maxHeight: .infinity, alignment: .bottom)
        }
    }
}

/// Moves the window when the bezel is dragged. Ignores the screen area.
private struct DragArea: NSViewRepresentable {
    final class Handle: NSView {
        override func hitTest(_ point: NSPoint) -> NSView? {
            let p = convert(point, from: superview)
            let inset = bounds.insetBy(dx: Phone.side + Phone.bezel, dy: Phone.bezel)
            return bounds.contains(p) && !inset.contains(p) ? self : nil
        }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
        private var start = NSPoint.zero
        override func mouseDown(with event: NSEvent) { start = event.locationInWindow }
        override func mouseDragged(with event: NSEvent) {
            guard let window else { return }
            let now = event.locationInWindow
            window.setFrameOrigin(NSPoint(x: window.frame.minX + now.x - start.x, y: window.frame.minY + now.y - start.y))
        }
    }
    func makeNSView(context: Context) -> Handle { Handle() }
    func updateNSView(_ view: Handle, context: Context) {}
}

final class PhoneWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

@MainActor final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: PhoneWindow?
    private let store = Store()

    func applicationDidFinishLaunching(_ note: Notification) {
        let window = PhoneWindow(contentRect: CGRect(origin: .zero, size: Phone.window), styleMask: [.borderless, .miniaturizable],
                                 backing: .buffered, defer: false)
        window.title = "Split Concept"
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true
        window.isReleasedWhenClosed = false
        let host = NSHostingView(rootView: PhoneFrame { RootView(store: store) })
        host.sizingOptions = []
        window.contentView = host
        window.setContentSize(Phone.window)
        if let area = NSScreen.main?.visibleFrame {
            window.setFrameOrigin(CGPoint(x: area.midX - Phone.window.width / 2, y: area.midY - Phone.window.height / 2))
        }
        self.window = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { window.invalidateShadow() }
    }

    func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows: Bool) -> Bool {
        window?.deminiaturize(nil)
        window?.makeKeyAndOrderFront(nil)
        return true
    }
}

@main @MainActor enum Main {
    static let delegate = AppDelegate()

    static func main() {
        Fonts.register()
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        app.delegate = delegate
        app.mainMenu = menu()
        // `--snapshots <folder>` saves a picture of each screen instead of opening the phone.
        let arguments = CommandLine.arguments
        if let flag = arguments.firstIndex(of: "--snapshots"), arguments.count > flag + 1 {
            app.delegate = nil
            Task { await Snapshots.save(to: URL(filePath: arguments[flag + 1])); app.terminate(nil) }
        }
        app.run()
    }

    private static func menu() -> NSMenu {
        let bar = NSMenu()
        func add(_ title: String, _ items: [(String, Selector, String)]) {
            let menu = NSMenu(title: title)
            for (name, action, key) in items { menu.addItem(withTitle: name, action: action, keyEquivalent: key) }
            let item = NSMenuItem(); item.submenu = menu; bar.addItem(item)
        }
        add("Split Concept", [("Hide Split Concept", #selector(NSApplication.hide(_:)), "h"), ("Quit Split Concept", #selector(NSApplication.terminate(_:)), "q")])
        add("Edit", [("Cut", #selector(NSText.cut(_:)), "x"), ("Copy", #selector(NSText.copy(_:)), "c"),
                     ("Paste", #selector(NSText.paste(_:)), "v"), ("Select All", #selector(NSText.selectAll(_:)), "a")])
        add("Window", [("Minimize", #selector(NSWindow.performMiniaturize(_:)), "m")])
        return bar
    }
}
