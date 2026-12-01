import Foundation
import SwiftData

/// Creates the built-in categories the first time the app runs.
enum SeedData {
    static let defaults: [(name: String, symbol: String, hex: String)] = [
        ("House", "house.fill", "#3B82F6"),
        ("Bills", "creditcard.fill", "#F59E0B"),
        ("Car", "car.fill", "#EF4444"),
        ("Mortgage", "building.columns.fill", "#8B5CF6"),
        ("Legal", "doc.text.fill", "#10B981"),
    ]

    @MainActor
    static func seedIfNeeded(_ context: ModelContext) {
        let existing = (try? context.fetchCount(FetchDescriptor<AdminCategory>())) ?? 0
        guard existing == 0 else { return }
        for (index, item) in defaults.enumerated() {
            context.insert(AdminCategory(name: item.name, symbol: item.symbol, colorHex: item.hex,
                                         sortOrder: index, isBuiltIn: true))
        }
    }
}
