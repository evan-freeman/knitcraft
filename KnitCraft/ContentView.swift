import SwiftUI

struct ContentView: View {
    @State private var selectedTab: TabSelection = .projects

    enum TabSelection: Hashable {
        case projects
        case catalog
        case guides
        case stash
        case tools
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            ProjectsView()
                .tabItem {
                    Label("Projects", systemImage: "list.clipboard")
                }
                .tag(TabSelection.projects)

            CatalogView()
                .tabItem {
                    Label("Catalog", systemImage: "bag")
                }
                .tag(TabSelection.catalog)

            GuidesView()
                .tabItem {
                    Label("Guides", systemImage: "book.pages")
                }
                .tag(TabSelection.guides)

            StashView()
                .tabItem {
                    Label("Stash", systemImage: "archivebox")
                }
                .tag(TabSelection.stash)

            ToolsView()
                .tabItem {
                    Label("Tools", systemImage: "ruler")
                }
                .tag(TabSelection.tools)
        }
    }
}

#Preview {
    ContentView()
        .environment(KnitCraftStore(persistence: InMemoryPersistence()))
        .tint(KnitTheme.accent)
}
