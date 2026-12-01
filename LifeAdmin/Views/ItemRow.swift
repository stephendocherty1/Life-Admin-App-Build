import SwiftUI

/// One line in a list: tick button, title, category, due date and amount.
struct ItemRow: View {
    let item: AdminItem

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation {
                    if item.isDone { item.reopen() } else { item.complete() }
                    ReminderScheduler.schedule(for: item)
                }
            } label: {
                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.category?.color ?? Color.accentColor)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .strikethrough(item.isDone)
                    .foregroundStyle(item.isDone ? Color.secondary : Color.primary)
                HStack(spacing: 6) {
                    if let category = item.category {
                        Label(category.name, systemImage: category.symbol)
                    }
                    if item.recurrence != .none {
                        Text("· \(item.recurrence.label)")
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 2) {
                if let due = item.dueDate {
                    Text(due, format: .dateTime.day().month(.abbreviated))
                        .foregroundStyle(item.isOverdue ? Color.red : Color.primary)
                }
                if let amount = item.amount {
                    Text(amount, format: .currency(code: "GBP"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .font(.subheadline.monospacedDigit())
        }
    }
}
