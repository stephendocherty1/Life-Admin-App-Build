import SwiftUI
import SwiftData

/// All categories, with open and overdue counts. Supports adding, deleting and reordering.
struct CategoriesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \AdminCategory.sortOrder) private var categories: [AdminCategory]
    @State private var showingNew = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(categories) { category in
                    NavigationLink(value: category) {
                        HStack(spacing: 12) {
                            Image(systemName: category.symbol)
                                .foregroundStyle(.white)
                                .frame(width: 34, height: 34)
                                .background(category.color, in: RoundedRectangle(cornerRadius: 8))
                            Text(category.name)
                            Spacer()
                            if category.overdueCount > 0 {
                                Text("\(category.overdueCount) overdue")
                                    .font(.caption)
                                    .foregroundStyle(.red)
                            }
                            Text("\(category.openItems.count)")
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: delete)
                .onMove(perform: move)
            }
            .navigationTitle("Categories")
            .navigationDestination(for: AdminCategory.self) { category in
                CategoryDetailView(category: category)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { EditButton() }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingNew = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingNew) {
                CategoryEditorView(nextSortOrder: (categories.last?.sortOrder ?? -1) + 1)
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            let category = categories[index]
            category.items.forEach(ReminderScheduler.cancel(for:))
            context.delete(category)
        }
    }

    private func move(from source: IndexSet, to destination: Int) {
        var reordered = categories
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, category) in reordered.enumerated() {
            category.sortOrder = index
        }
    }
}
