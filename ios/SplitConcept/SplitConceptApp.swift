import SwiftUI

@main struct SplitConceptApp: App {
    @State private var store = Store()

    init() { Fonts.register() }

    var body: some Scene {
        WindowGroup {
            GeometryReader { box in
                // The keyboard also counts as bottom inset; only the home indicator matters here.
                RootView(store: store)
                    .environment(\.phone, PhoneInsets(top: box.safeAreaInsets.top, bottom: min(box.safeAreaInsets.bottom, 34)))
                    .ignoresSafeArea(.container)
            }
            .preferredColorScheme(.light)
        }
    }
}
