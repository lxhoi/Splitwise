import SwiftUI

@main
struct SplitConceptApp: App {
    @State private var store = TripStore()

    var body: some Scene {
        WindowGroup {
            NavigationStack { TripView() }
                .environment(store)
                .tint(.brand)
        }
    }
}
