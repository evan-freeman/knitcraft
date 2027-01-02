import SwiftUI

struct ContentView: View {
    @Environment(KnitCraftStore.self) private var store
    @State private var selectedTab: TabSelection = .projects

    enum TabSelection: Hashable {
        case projects
        case stash
        case guides
        case tools
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Projects", systemImage: "list.clipboard", value: .projects) {
                ProjectsView()
            }

            Tab("Stash", systemImage: "archivebox", value: .stash) {
                StashView()
            }
            .badge(store.unpurchasedShoppingCount)

            Tab("Guides", systemImage: "book.pages", value: .guides) {
                GuidesView()
            }

            Tab("Tools", systemImage: "ruler", value: .tools) {
                ToolsView()
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(KnitCraftStore(persistence: InMemoryPersistence()))
        .tint(KnitTheme.accent)
}
