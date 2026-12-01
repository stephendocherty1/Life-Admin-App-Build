import SwiftUI
import SwiftData

/// Create a custom category with its own name, icon and colour.
struct CategoryEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    let nextSortOrder: Int

    @State private var name = ""
    @State private var symbol = Palette.symbols[0]
    @State private var colorHex = Palette.colors[0]

    private let columns = Array(repeating: GridItem(.flexible()), count: 6)
    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 12) {
                        Image(systemName: symbol)
                            .foregroundStyle(.white)
                            .frame(width: 34, height: 34)
                            .background(Color(hex: colorHex), in: RoundedRectangle(cornerRadius: 8))
                        TextField("Name, e.g. Pets or Garden", text: $name)
                    }
                }

                Section("Icon") {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(Palette.symbols, id: \.self) { option in
                            Image(systemName: option)
                                .font(.title3)
                                .frame(width: 40, height: 40)
                                .background(option == symbol ? Color(hex: colorHex).opacity(0.25) : Color.clear,
                                            in: RoundedRectangle(cornerRadius: 8))
                                .onTapGesture { symbol = option }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Colour") {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(Palette.colors, id: \.self) { option in
                            Circle()
                                .fill(Color(hex: option))
                                .frame(width: 32, height: 32)
                                .overlay {
                                    if option == colorHex {
                                        Image(systemName: "checkmark").font(.caption.bold()).foregroundStyle(.white)
                                    }
                                }
                                .onTapGesture { colorHex = option }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("New category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        context.insert(AdminCategory(name: trimmedName, symbol: symbol,
                                                     colorHex: colorHex, sortOrder: nextSortOrder))
                        dismiss()
                    }
                    .disabled(trimmedName.isEmpty)
                }
            }
        }
    }
}
