import Foundation
import SwiftData
import SwiftUI

/// A life admin area such as House, Car or Mortgage. Users can add their own.
@Model
final class AdminCategory {
    var name: String
    var symbol: String      // SF Symbol name
    var colorHex: String
    var sortOrder: Int
    var isBuiltIn: Bool

    @Relationship(deleteRule: .cascade, inverse: \AdminItem.category)
    var items: [AdminItem] = []

    init(name: String, symbol: String, colorHex: String, sortOrder: Int, isBuiltIn: Bool = false) {
        self.name = name
        self.symbol = symbol
        self.colorHex = colorHex
        self.sortOrder = sortOrder
        self.isBuiltIn = isBuiltIn
    }

    var color: Color { Color(hex: colorHex) }
    var openItems: [AdminItem] { items.filter { !$0.isDone } }
    var overdueCount: Int { openItems.filter(\.isOverdue).count }
}
