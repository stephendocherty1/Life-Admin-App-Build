import SwiftUI
import SwiftData

/// Home screen: what's overdue, what's coming up, and what it all costs per month.
struct OverviewView: View {
    @Query(filter: #Predicate<AdminItem> { !$0.isDone }) private var openItems: [AdminItem]
    @State private var editing: AdminItem?
    @State private var showingNew = false

    static func byDue(_ a: AdminItem, _ b: AdminItem) -> Bool {
        (a.dueDate ?? .distantFuture) < (b.dueDate ?? .distantFuture)
    }

    private var overdue: [AdminItem] {
        openItems.filter(\.isOverdue).sorted(by: Self.byDue)
    }

    private var upcoming: [AdminItem] {
        let limit = Calendar.current.date(byAdding: .day, value: 30, to: .now) ?? .now
        return openItems.filter { item in
            guard let due = item.dueDate else { return false }
            return !item.isOverdue && due <= limit
        }
        .sorted(by: Self.byDue)
    }

    private var monthlyCost: Double {
        openItems.reduce(0) { $0 + ($1.amount ?? 0) * $1.recurrence.monthlyFactor }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 10) {
                        StatTile(value: "\(overdue.count)", label: "Overdue",
                                 tint: overdue.isEmpty ? Color.green : Color.red)
                        StatTile(value: "\(upcoming.count)", label: "Next 30 days", tint: Color.blue)
                        StatTile(value: monthlyCost.formatted(.currency(code: "GBP").precision(.fractionLength(0))),
                                 label: "Per month", tint: Color.orange)
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }

                if !overdue.isEmpty {
                    Section("Overdue") {
                        ForEach(overdue) { item in row(item) }
                    }
                }

                Section("Next 30 days") {
                    if upcoming.isEmpty {
                        Text("Nothing due. Enjoy it.").foregroundStyle(.secondary)
                    }
                    ForEach(upcoming) { item in row(item) }
                }
            }
            .navigationTitle("Life Admin")
            .toolbar {
                Button { showingNew = true } label: { Image(systemName: "plus") }
            }
            .sheet(isPresented: $showingNew) {
                ItemEditorView(item: nil, defaultCategory: nil)
            }
            .sheet(item: $editing) { item in
                ItemEditorView(item: item, defaultCategory: item.category)
            }
        }
    }

    private func row(_ item: AdminItem) -> some View {
        ItemRow(item: item)
            .contentShape(Rectangle())
            .onTapGesture { editing = item }
    }
}

struct StatTile: View {
    let value: String
    let label: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}
