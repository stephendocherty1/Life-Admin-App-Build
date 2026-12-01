import SwiftUI
import SwiftData

/// Add or edit an item. Pass `item: nil` to create a new one.
struct ItemEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query(sort: \AdminCategory.sortOrder) private var categories: [AdminCategory]

    let item: AdminItem?
    let defaultCategory: AdminCategory?

    @State private var title = ""
    @State private var notes = ""
    @State private var hasDueDate = true
    @State private var dueDate = Date.now
    @State private var amountText = ""
    @State private var recurrence: Recurrence = .none
    @State private var category: AdminCategory?
    @State private var loaded = false

    private var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("What needs doing?", text: $title)
                    Picker("Category", selection: $category) {
                        Text("None").tag(AdminCategory?.none)
                        ForEach(categories) { option in
                            Label(option.name, systemImage: option.symbol).tag(Optional(option))
                        }
                    }
                }

                Section("When") {
                    Toggle("Due date", isOn: $hasDueDate.animation())
                    if hasDueDate {
                        DatePicker("Due", selection: $dueDate, displayedComponents: .date)
                        Picker("Repeats", selection: $recurrence) {
                            ForEach(Recurrence.allCases) { option in
                                Text(option.label).tag(option)
                            }
                        }
                    }
                }

                Section("Cost") {
                    TextField("Amount (£)", text: $amountText)
                        .keyboardType(.decimalPad)
                }

                Section("Notes") {
                    TextField("Provider, reference, anything useful", text: $notes, axis: .vertical)
                        .lineLimit(3...8)
                }
            }
            .navigationTitle(item == nil ? "New item" : "Edit item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).disabled(trimmedTitle.isEmpty)
                }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        category = item?.category ?? defaultCategory
        guard let item else { return }
        title = item.title
        notes = item.notes
        hasDueDate = item.dueDate != nil
        dueDate = item.dueDate ?? .now
        amountText = item.amount.map { String(format: "%.2f", $0) } ?? ""
        recurrence = item.recurrence
    }

    private func save() {
        let target = item ?? AdminItem(title: trimmedTitle)
        if item == nil { context.insert(target) }
        target.title = trimmedTitle
        target.notes = notes
        target.dueDate = hasDueDate ? dueDate : nil
        target.recurrence = hasDueDate ? recurrence : .none
        let cleanedAmount = amountText
            .replacingOccurrences(of: "£", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespaces)
        target.amount = Double(cleanedAmount)
        target.category = category
        ReminderScheduler.schedule(for: target)
        dismiss()
    }
}
