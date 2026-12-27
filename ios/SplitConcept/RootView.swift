import SwiftUI
import TripLedger

struct RootView: View {
    let store: Store
    @State private var router: Router

    init(store: Store, router: Router = Router()) {
        self.store = store
        _router = State(initialValue: router)
    }

    var body: some View {
        ZStack {
            Color.ground.ignoresSafeArea()
            if !store.data.signedIn {
                WelcomeView().transition(.opacity)
            } else if store.locked {
                LockView().transition(.opacity)
            } else {
                tabs
            }
            covers
            overlays
        }
        .font(.text)
        .foregroundStyle(Color.ink)
        .tint(.brand)
        .environment(store)
        .environment(router)
        .animation(.easeOut(duration: 0.25), value: store.data.signedIn)
        .animation(.easeOut(duration: 0.25), value: store.locked)
    }

    /// Covered screens stay drawn but are hidden from VoiceOver. An outer `accessibilityHidden(false)` would undo an inner `true`, so each part decides for itself.
    private var covered: Bool { !router.covers.isEmpty }
    private var rootCovered: Bool { covered || !router.stack(router.tab).isEmpty }

    private var tabs: some View {
        ZStack {
            VStack(spacing: 0) {
                if store.data.offline { OfflineBar().accessibilityHidden(rootCovered) }
                ZStack {
                    ForEach(Tab.allCases) { tab in
                        root(tab).transformPreference(DarkAreaKey.self) { if router.tab != tab { $0 = nil } }
                            .opacity(router.tab == tab ? 1 : 0).allowsHitTesting(router.tab == tab).accessibilityHidden(rootCovered || router.tab != tab)
                    }
                }
            }
            .overlay(alignment: .bottom) { RootBar().accessibilityHidden(rootCovered) }
            .transformPreference(DarkAreaKey.self) { if store.data.offline { $0 = .top } }
            ForEach(router.stack(router.tab)) { page in
                destination(page.route)
                    .background(Color.ground)
                    .accessibilityHidden(covered || page.id != router.stack(router.tab).last?.id)
                    .transition(.move(edge: .trailing))
            }
        }
    }

    @ViewBuilder private func root(_ tab: Tab) -> some View {
        switch tab {
        case .groups: GroupsView()
        case .friends: FriendsView()
        case .activity: ActivityView()
        case .account: AccountView()
        }
    }

    @ViewBuilder private func destination(_ route: Route) -> some View {
        switch route {
        case let .group(id): GroupView(id: id)
        case let .groupInfo(id): GroupInfoView(id: id)
        case let .summary(id): SummaryView(id: id)
        case let .friend(id): FriendView(id: id)
        case let .friendSettings(id): FriendSettingsView(id: id)
        case let .entry(id): EntryView(id: id)
        case .profile: ProfileView()
        case .notifications: NotificationsView()
        case .security: SecurityView()
        case .connected: ConnectedView()
        case .blocklist: BlocklistView()
        case .plan: PlanView()
        case .deactivate: DeactivateView()
        case .changePassword: ChangePasswordView()
        case .about: AboutView()
        }
    }

    private var covers: some View {
        ZStack(alignment: .bottom) {
            if !router.covers.isEmpty { Color.black.opacity(0.4).ignoresSafeArea().transition(.opacity) }
            ForEach(router.covers) { cover in
                SheetHost { sheet(cover.sheet) }.accessibilityHidden(cover.id != router.covers.last?.id).transition(.move(edge: .bottom))
            }
        }
    }

    @ViewBuilder private func sheet(_ sheet: Sheet) -> some View {
        switch sheet {
        case let .addExpense(group, friend): ExpenseEditor(draft: Draft(store: store, group: group, friend: friend))
        case let .editExpense(id): if let entry = store.entry(id) { ExpenseEditor(draft: Draft(entry: entry, store: store)) }
        case let .settle(group, friend): SettleView(group: group, friend: friend)
        case let .pay(from, to, group): PayView(from: from, to: to, group: group, store: store)
        case let .paid(ids): PaidView(ids: ids)
        case let .editPayment(id): if let entry = store.entry(id) { EditPaymentView(entry: entry) }
        case .createGroup: GroupEditor(group: nil)
        case let .editGroup(id): GroupEditor(group: store.group(id))
        case let .addMembers(id): AddMembersView(id: id)
        case let .invite(id): InviteView(id: id)
        case let .whiteboard(id): WhiteboardView(id: id, text: store.group(id)?.whiteboard ?? "")
        case let .defaultSplit(id): if let group = store.group(id) { DefaultSplitView(group: group) }
        case let .export(id): ExportView(id: id)
        case let .balances(id): BalancesView(id: id)
        case let .charts(id): ChartsView(scope: id)
        case .addFriend: AddFriendView()
        case .scan: ScanView()
        case let .remind(id): RemindView(id: id, store: store)
        case .search: SearchView()
        case let .pro(reason): ProView(reason: reason)
        case .bank: BankView()
        case let .purchase(id): PurchaseView(id: id)
        case .explain: ExplainView()
        case .feedback: FeedbackView()
        }
    }

    private var overlays: some View {
        ZStack {
            if let toast = router.toast { ToastView(toast: toast).transition(.move(edge: .bottom).combined(with: .opacity)) }
            if let menu = router.menu { MenuView(menu: menu).transition(.opacity) }
            if let dialog = router.dialog { DialogView(dialog: dialog).transition(.opacity) }
        }
        .animation(.easeOut(duration: 0.18), value: router.menu != nil)
        .animation(.easeOut(duration: 0.18), value: router.dialog != nil)
    }
}

private struct SheetHost<Content: View>: View {
    @ViewBuilder var content: Content
    @Environment(\.phone) private var phone
    var body: some View {
        content
            .background(Color.ground)
            .clipShape(.rect(topLeadingRadius: 32, topTrailingRadius: 32))
            .padding(.top, phone.top + 8)
            // The keyboard is see-through, so the sheet has to continue under it.
            .background { Color.ground.padding(.top, phone.top + 60).ignoresSafeArea(edges: .bottom) }
    }
}

struct OfflineBar: View {
    @Environment(\.phone) private var phone
    var body: some View {
        Label("Offline. Changes wait on this phone.", systemImage: "wifi.slash").font(.face(13, .semibold)).foregroundStyle(.white)
            .frame(maxWidth: .infinity).padding(.top, phone.top + 4).padding(.bottom, 8).background(Color.ink)
            .padding(.bottom, -phone.top).zIndex(1)
    }
}

/// The two things you do most, above the tab bar on the screens that list balances.
struct MainActions: View {
    static let height: CGFloat = 74
    @Environment(Store.self) private var store
    @Environment(Router.self) private var router
    var body: some View {
        HStack(spacing: 10) {
            if store.friends.contains(where: { !store.balance(with: $0.id).isEmpty }) { Button("Settle up") { router.show(.settle(group: nil, friend: nil)) }.buttonStyle(.settle) }
            Button("Add expense") { router.show(.addExpense(group: nil, friend: nil)) }.buttonStyle(.tinted)
        }
        .padding(.horizontal, 20).padding(.vertical, 10).frame(height: Self.height)
    }
}

/// Fixed over the end of the root screens, which leave room for it.
private struct RootBar: View {
    @Environment(\.phone) private var phone
    @Environment(Router.self) private var router
    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [.white.opacity(0), .white], startPoint: .top, endPoint: .bottom).frame(height: 24).allowsHitTesting(false)
            VStack(spacing: 0) {
                if router.tab != .account { MainActions() }
                TabBar()
            }
            .padding(.bottom, phone.bottom).background(Color.ground)
        }
    }
}

struct TabBar: View {
    static let height: CGFloat = 54
    @Environment(Router.self) private var router
    @Environment(Store.self) private var store
    var body: some View {
        HStack(spacing: 0) { ForEach(Tab.allCases) { item($0) } }.padding(.horizontal, 12).frame(height: Self.height)
    }

    private func item(_ tab: Tab) -> some View {
        let on = router.tab == tab
        return Button { router.select(tab) } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.icon).font(.system(size: 20, weight: on ? .bold : .medium)).frame(height: 26)
                    .overlay(alignment: .topTrailing) {
                        if tab == .activity && store.unread > 0 { Circle().fill(Color.settle).frame(width: 11, height: 11).overlay { Circle().stroke(.white, lineWidth: 2) }.offset(x: 5, y: 0) }
                    }
                Text(tab.rawValue).font(.face(12, .semibold)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .foregroundStyle(on ? Color.brand : .muted).frame(maxWidth: .infinity, minHeight: 50).contentShape(.rect)
        }
        .buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityValue(tab == .activity && store.unread > 0 ? "\(store.unread) new" : "")
    }
}

private struct ToastView: View {
    let toast: Toast
    @Environment(\.phone) private var phone
    @Environment(Router.self) private var router

    /// Keeps clear of what is fixed at the bottom: the tab bar on root screens, buttons on the others.
    private var clearance: CGFloat {
        guard router.covers.isEmpty, router.stack(router.tab).isEmpty else { return 76 }
        return TabBar.height + (router.tab == .account ? 8 : MainActions.height + 4)
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: toast.icon).font(.system(size: 14, weight: .bold))
            Text(toast.text).font(.face(15, .medium)).lineLimit(2)
            if let undo = toast.undo {
                Spacer(minLength: 4)
                Button("Undo") { undo(); router.hideToast() }.buttonStyle(.textLink(.white))
            }
        }
        .foregroundStyle(.white).padding(.horizontal, 16).frame(minHeight: 48)
        .background(Color.ink, in: .rect(cornerRadius: 24))
        .padding(.horizontal, 20).padding(.bottom, phone.bottom + clearance)
        .frame(maxHeight: .infinity, alignment: .bottom)
        .id(toast.id)
    }
}

private struct DialogView: View {
    let dialog: Dialog
    @Environment(Router.self) private var router
    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 16) {
                VStack(spacing: 8) {
                    Text(dialog.title).font(.heading)
                    Text(dialog.message).font(.text).foregroundStyle(Color.muted)
                }
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 10) {
                    Button(dialog.confirm) { router.dialog = nil; dialog.action() }.buttonStyle(BigButton(look: dialog.destructive ? .danger : .main))
                    if let cancel = dialog.cancel { Button(cancel) { router.dialog = nil }.buttonStyle(.quiet) }
                }
            }
            .padding(20).background(Color.card, in: .rect(cornerRadius: 28)).padding(.horizontal, 32)
        }
        .accessibilityAddTraits(.isModal)
    }
}

private struct MenuView: View {
    let menu: ActionMenu
    @Environment(\.phone) private var phone
    @Environment(Router.self) private var router
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.45).ignoresSafeArea().onTapGesture { router.menu = nil }
            VStack(spacing: 12) {
                Text(menu.title).font(.strong).frame(maxWidth: .infinity, alignment: .leading)
                ScrollView {
                    Card {
                        ForEach(menu.items) { item in
                            Button { router.menu = nil; item.action() } label: {
                                HStack(spacing: 12) {
                                    if let icon = item.icon { Image(systemName: icon).frame(width: 26) }
                                    Text(item.title).font(.face(16, .medium))
                                    Spacer()
                                    if item.checked { Image(systemName: "checkmark").font(.system(size: 15, weight: .bold)).foregroundStyle(Color.brand) }
                                }
                                .foregroundStyle(item.destructive ? Color.danger : .ink).padding(.horizontal, 16).frame(minHeight: 52)
                            }
                            .buttonStyle(.row).accessibilityAddTraits(item.checked ? .isSelected : [])
                        }
                    }
                }
                .scrollIndicators(.never)
                .frame(height: min(CGFloat(menu.items.count) * 52, 416))
                Button("Cancel") { router.menu = nil }.buttonStyle(.quiet)
            }
            .padding(20).padding(.bottom, phone.bottom)
            .background(Color.ground, in: .rect(topLeadingRadius: 32, topTrailingRadius: 32))
        }
        .accessibilityAddTraits(.isModal)
    }
}
