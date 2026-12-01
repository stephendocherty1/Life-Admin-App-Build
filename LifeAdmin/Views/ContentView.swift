import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context

    var body: some View {
        TabView {
            OverviewView()
                .tabItem { Label("Overview", systemImage: "square.grid.2x2.fill") }
            CategoriesView()
                .tabItem { Label("Categories", systemImage: "folder.fill") }
        }
        .task {
            SeedData.seedIfNeeded(context)
            _ = await ReminderScheduler.requestPermission()
        }
    }
}
