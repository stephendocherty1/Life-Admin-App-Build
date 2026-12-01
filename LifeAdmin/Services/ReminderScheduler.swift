import Foundation
import UserNotifications

/// Local notifications: a reminder at 9am a few days before each due date. No server needed.
enum ReminderScheduler {
    static let daysBefore = 3
    static let hour = 9

    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    static func schedule(for item: AdminItem) {
        let center = UNUserNotificationCenter.current()
        let id = item.uid.uuidString
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard !item.isDone, let due = item.dueDate else { return }

        let calendar = Calendar.current
        // Prefer a few days' warning; if that's already passed, remind on the day itself.
        let candidates = [calendar.date(byAdding: .day, value: -daysBefore, to: due), due]
        var fireComponents: DateComponents?
        for case let day? in candidates {
            var comps = calendar.dateComponents([.year, .month, .day], from: day)
            comps.hour = hour
            if let fire = calendar.date(from: comps), fire > .now {
                fireComponents = comps
                break
            }
        }
        guard let comps = fireComponents else { return }

        let content = UNMutableNotificationContent()
        content.title = item.title
        var body = "Due \(due.formatted(date: .abbreviated, time: .omitted))"
        if let name = item.category?.name { body += " · \(name)" }
        content.body = body
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    static func cancel(for item: AdminItem) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [item.uid.uuidString])
    }
}
