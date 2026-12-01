import SwiftUI

extension Color {
    /// Create a colour from a hex string such as "#3B82F6".
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "# "))
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        self.init(red: Double((value >> 16) & 0xFF) / 255,
                  green: Double((value >> 8) & 0xFF) / 255,
                  blue: Double(value & 0xFF) / 255)
    }
}

/// Choices offered when creating a custom category.
enum Palette {
    static let colors = ["#3B82F6", "#F59E0B", "#EF4444", "#8B5CF6", "#10B981", "#EC4899", "#14B8A6", "#64748B"]
    static let symbols = [
        "folder.fill", "pawprint.fill", "leaf.fill", "heart.fill", "cross.case.fill", "graduationcap.fill",
        "airplane", "bolt.fill", "wifi", "phone.fill", "bicycle", "wrench.and.screwdriver.fill",
        "sterlingsign.circle.fill", "chart.line.uptrend.xyaxis", "gift.fill", "person.2.fill", "tv.fill", "shield.fill",
    ]
}
