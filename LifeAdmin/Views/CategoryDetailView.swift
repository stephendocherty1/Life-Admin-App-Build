import SwiftUI
import SwiftData

/// Everything in one category: open items first, completed items tucked away below.
struct CategoryDetailView: View {
    @Environment(\.modelContext) private var context
    let category: AdminCategory

    @State private var showingNew = false
    @State private var editing: AdminItem?
    @State private var showDone = false

    private var open: [AdminItem] {
        category.items.filter { !$0.isDone }.sorted(by: OverviewView.byDue)
    }

    private var done: [AdminItem] {
        category.items.filter(\.isDone)
            .sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
    }

    var body: some View {
        List {
            Section {
                if open.isEmpty {
                    ContentUnavailableView("All clear", systemImage: "checkmark.seal",
                                           description: Text("Nothing outstanding in \(category.name)."))
                }
                ForEach(open) { item in
                    ItemRow(item: item)
                        .contentShape(Rectangle())
                        .onTapGesture { editing = item }
                }
                .onDelete { offsets in delete(offsets.map { open[$0] }) }
            }

            if !done.isEmpty {
                Section {
                    if showDone {
                        ForEach(done) { item in ItemRow(item: item) }
                            .onDelete { offsets in delete(offsets.map { done[$0] }) }
                    }
                } header: {
                    Button {
                        withAnimation { showDone.toggle() }
                    } label: {
                        Label("Completed (\(done.count))", systemImage: showDone ? "chevron.down" : "chevron.right")
                    }
                }
            }
        }
        .navigationTitle(category.name)
        .toolbar {
            Button { showingNew = true } label: { Image(systemName: "plus") }
        }
        .sheet(isPresented: $showingNew) {
            ItemEditorView(item: nil, defaultCategory: category)
        }
        .sheet(item: $editing) { item in
            ItemEditorView(item: item, defaultCategory: category)
        }
    }

    private func delete(_ items: [AdminItem]) {
        for item in items {
            ReminderScheduler.cancel(for: item)
            context.delete(item)
        }
    }
}
