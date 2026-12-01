import Foundation
import SwiftData

/// One thing to stay on top of: a renewal, a bill, a deadline, a document.
@Model
final class AdminItem {
    var uid: UUID
    var title: String
    var notes: String
    var dueDate: Date?
    var amount: Double?
    var recurrenceRaw: String
    var isDone: Bool
    var completedAt: Date?
    var createdAt: Date
    var category: AdminCategory?

    init(title: String,
         notes: String = "",
         dueDate: Date? = nil,
         amount: Double? = nil,
         recurrence: Recurrence = .none,
         category: AdminCategory? = nil) {
        self.uid = UUID()
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
        self.amount = amount
        self.recurrenceRaw = recurrence.rawValue
        self.isDone = false
        self.completedAt = nil
        self.createdAt = .now
        self.category = category
    }

    var recurrence: Recurrence {
        get { Recurrence(rawValue: recurrenceRaw) ?? .none }
        set { recurrenceRaw = newValue.rawValue }
    }

    var isOverdue: Bool {
        guard let dueDate, !isDone else { return false }
        return dueDate < Calendar.current.startOfDay(for: .now)
    }

    /// Ticking off a repeating item rolls it to its next due date; a one-off item is marked done.
    func complete() {
        if let due = dueDate, let next = recurrence.next(after: due) {
            dueDate = next
        } else {
            isDone = true
            completedAt = .now
        }
    }

    func reopen() {
        isDone = false
        completedAt = nil
    }
}
