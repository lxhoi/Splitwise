import SwiftUI
import TripLedger

enum Tab: String, CaseIterable, Identifiable {
    case groups = "Groups", friends = "Friends", activity = "Activity", account = "Account"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .groups: "square.3.layers.3d"
        case .friends: "person.2"
        case .activity: "list.bullet.rectangle.portrait"
        case .account: "person.crop.circle"
        }
    }
}

/// Screens that slide in from the right.
enum Route: Hashable {
    case group(String), groupInfo(String), summary(String)
    case friend(String), friendSettings(String)
    case entry(UUID)
    case profile, notifications, security, connected, blocklist, plan, deactivate, changePassword, about
}

/// Screens that come up from the bottom.
enum Sheet {
    case addExpense(group: String?, friend: String?)
    case editExpense(UUID)
    case settle(group: String?, friend: String?)
    case pay(from: String, to: String, group: String?)
    case paid([UUID])
    case editPayment(UUID)
    case createGroup, editGroup(String), addMembers(String), invite(String), whiteboard(String), defaultSplit(String), export(String)
    case balances(String), charts(String)
    case addFriend, scan
    case remind(String)
    case search
    case pro(String)
    case bank, purchase(UUID)
    case explain
    case feedback
}

struct Dialog {
    var title: String
    var message: String
    var confirm: String
    var destructive = false
    var cancel: String? = "Cancel"
    var action: @MainActor () -> Void = {}
}

struct ActionMenu {
    struct Item: Identifiable {
        let id = UUID()
        var title: String
        var icon: String?
        var checked = false
        var destructive = false
        var action: @MainActor () -> Void
    }
    var title: String
    var items: [Item]
}

struct Toast: Equatable {
    var id = UUID()
    var text: String
    var icon = "checkmark"
    var undo: (@MainActor () -> Void)?
    static func == (a: Toast, b: Toast) -> Bool { a.id == b.id }
}

@MainActor @Observable final class Router {
    struct Page: Identifiable { let id = UUID(); let route: Route }
    struct Cover: Identifiable { let id = UUID(); let sheet: Sheet }

    var tab = Tab.groups
    private(set) var pages: [Tab: [Page]] = [:]
    private(set) var covers: [Cover] = []
    var dialog: Dialog?
    var menu: ActionMenu?
    private(set) var toast: Toast?
    private var toastTimer: Task<Void, Never>?

    func stack(_ tab: Tab) -> [Page] { pages[tab] ?? [] }

    func push(_ route: Route) {
        withAnimation(.snappy(duration: 0.3)) { pages[tab, default: []].append(Page(route: route)) }
    }
    func pop() {
        withAnimation(.snappy(duration: 0.3)) { _ = pages[tab]?.popLast() }
    }
    func popToRoot() {
        withAnimation(.snappy(duration: 0.3)) { pages[tab] = [] }
    }
    func select(_ tab: Tab) {
        if self.tab == tab { popToRoot() } else { self.tab = tab }
    }
    /// Closes every sheet and shows a route in the given tab.
    func open(_ route: Route, in tab: Tab) {
        withAnimation(.snappy(duration: 0.3)) {
            covers = []
            self.tab = tab
            pages[tab] = [Page(route: route)]
        }
    }
    func show(_ sheet: Sheet) {
        withAnimation(.snappy(duration: 0.35)) { covers.append(Cover(sheet: sheet)) }
    }
    /// Leaves only this sheet open.
    func replace(with sheet: Sheet) {
        withAnimation(.snappy(duration: 0.35)) { covers = [Cover(sheet: sheet)] }
    }
    func close() {
        withAnimation(.snappy(duration: 0.3)) { _ = covers.popLast() }
    }
    func say(_ text: String, icon: String = "checkmark", undo: (@MainActor () -> Void)? = nil) {
        toastTimer?.cancel()
        withAnimation(.snappy) { toast = Toast(text: text, icon: icon, undo: undo) }
        toastTimer = Task {
            try? await Task.sleep(for: .seconds(undo == nil ? 2.5 : 6))
            if !Task.isCancelled { hideToast() }
        }
    }
    func hideToast() { withAnimation(.snappy) { toast = nil } }
    func reset() { pages = [:]; covers = []; dialog = nil; menu = nil; tab = .groups }
}
