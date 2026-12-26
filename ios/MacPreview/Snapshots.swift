import AppKit
import SwiftUI
import TripLedger

/// Opens each screen off screen with sample data and saves a PNG, for checking layouts.
@MainActor enum Snapshots {
    typealias Setup = @MainActor (Store, Router) -> Void

    private static func show(_ sheet: Sheet) -> Setup { { _, router in router.show(sheet) } }
    private static func push(_ route: Route, _ tab: Tab = .groups) -> Setup { { _, router in router.open(route, in: tab) } }
    private static func entry(_ title: String) -> Setup {
        { store, router in if let entry = store.data.entries.first(where: { $0.title == title }) { router.open(.entry(entry.id), in: .groups) } }
    }
    private static func pro(_ next: @escaping Setup) -> Setup { { store, router in store.subscribe(yearly: true); next(store, router) } }

    private static let screens: [(String, Setup)] = [
        ("01-welcome", { store, _ in store.data.signedIn = false }),
        ("02-groups", { _, _ in }),
        ("03-group", push(.group("dalat"))),
        ("04-group-empty", push(.group("japan"))),
        ("05-group-info", push(.groupInfo("dalat"))),
        ("06-add-expense", show(.addExpense(group: "dalat", friend: nil))),
        ("07-edit-expense", { store, router in if let entry = store.data.entries.first(where: { $0.title == "Dinner" }) { router.show(.editExpense(entry.id)) } }),
        ("08-expense", entry("Dinner")),
        ("09-expense-deleted", entry("Brunch")),
        ("10-settle-group", show(.settle(group: "dalat", friend: nil))),
        ("11-pay-friend", show(.settle(group: nil, friend: "khoa"))),
        ("12-settle-all", show(.settle(group: nil, friend: nil))),
        ("13-friends", { _, router in router.tab = .friends }),
        ("14-friend", push(.friend("khoa"), .friends)),
        ("15-friend-settings", push(.friendSettings("khoa"), .friends)),
        ("16-add-friend", show(.addFriend)),
        ("17-scan", show(.scan)),
        ("18-activity", { _, router in router.tab = .activity }),
        ("19-account", { _, router in router.tab = .account }),
        ("20-notifications", push(.notifications, .account)),
        ("21-profile", push(.profile, .account)),
        ("22-pro", show(.pro("Charts"))),
        ("23-plan", pro(push(.plan, .account))),
        ("24-charts", pro(show(.charts("flat")))),
        ("25-summary", push(.summary("dalat"))),
        ("26-balances", show(.balances("dalat"))),
        ("27-search", show(.search)),
        ("28-create-group", show(.createGroup)),
        ("29-bank", show(.bank)),
        ("30-export", show(.export("dalat"))),
        ("31-remind", show(.remind("sam"))),
        ("32-block", { store, router in router.open(.friendSettings("khoa"), in: .friends); router.dialog = Dialog(title: "Block Khoa?", message: "They can’t add expenses with you.", confirm: "Block", destructive: true) }),
        ("33-toast", { _, router in router.open(.group("dalat"), in: .groups); router.say("Expense saved") {} }),
        ("34-offline", { store, _ in store.data.offline = true }),
        ("35-empty-account", { store, _ in store.start(Profile(name: "Alex Tran", email: "alex@example.com")) }),
        ("36-lock", { store, _ in store.locked = true }),
        ("37-payment-recorded", { store, router in
            router.show(.paid(store.pay(from: Store.me, to: "khoa", amount: 7500, currency: "USD", places: store.places(with: "khoa"), date: .now, notes: "")))
        }),
    ]

    static func save(to folder: URL) async {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for (name, setup) in screens {
            let store = Store(trying: .sample(signedIn: true)), router = Router()
            setup(store, router)
            let window = PhoneWindow(contentRect: CGRect(origin: .zero, size: Phone.window), styleMask: .borderless, backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            let host = NSHostingView(rootView: PhoneFrame { RootView(store: store, router: router) })
            host.sizingOptions = []
            window.contentView = host
            window.setContentSize(Phone.window)
            window.setFrameOrigin(CGPoint(x: -4000, y: 0))
            window.orderFrontRegardless()
            try? await Task.sleep(for: .seconds(0.7))
            if let picture = host.bitmapImageRepForCachingDisplay(in: host.bounds) {
                host.cacheDisplay(in: host.bounds, to: picture)
                try? picture.representation(using: .png, properties: [:])?.write(to: folder.appending(path: name + ".png"))
            }
            window.close()
        }
    }
}
