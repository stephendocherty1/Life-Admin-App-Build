import SwiftUI
import SwiftData

@main
struct LifeAdminApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [AdminCategory.self, AdminItem.self])
    }
}
