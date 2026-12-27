import SwiftUI

@main
struct KnitCraftApp: App {
    @State private var store = KnitCraftStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .tint(KnitTheme.accent)
        }
    }
}
