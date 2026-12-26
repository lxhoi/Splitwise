import SwiftUI

@main struct SplitConceptApp: App {
    @State private var store = Store()
    @State private var dark = false

    init() { Fonts.register() }

    var body: some Scene {
        WindowGroup {
            GeometryReader { box in
                // The keyboard also counts as bottom inset; only the home indicator matters here.
                RootView(store: store)
                    .environment(\.colorScheme, .light)
                    .environment(\.phone, PhoneInsets(top: box.safeAreaInsets.top, bottom: min(box.safeAreaInsets.bottom, 34)))
                    .ignoresSafeArea(.container)
            }
            // The app is always light. This only turns the status bar white on dark headers.
            .onPreferenceChange(DarkAreaKey.self) { area in MainActor.assumeIsolated { dark = (area ?? DarkArea.none) != .none } }
            .preferredColorScheme(dark ? .dark : .light)
            .onAppear(perform: keepContentLight)
        }
    }

    /// The keyboard follows the view it types into, the status bar follows the controller. Only the controller may turn dark.
    private func keepContentLight() {
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows { window.rootViewController?.view.overrideUserInterfaceStyle = .light }
        }
    }
}
