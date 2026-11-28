import Foundation
import UserNotifications

/// Erinnerungen je Stück (nur als Mitteilung auf diesem iPhone, kein Server).
enum FindReminder: String, CaseIterable, Identifiable {
    case evidence, appraiser, sell

    var id: String { rawValue }
    /// Nach so vielen Tagen erinnern.
    var days: Int {
        switch self {
        case .evidence: return 3
        case .appraiser: return 7
        case .sell: return 14
        }
    }
    var title: String { T("reminder.\(rawValue)") }
    func body(for title: String) -> String { T("reminder.\(rawValue).body", title) }

    /// Plant die Mitteilung. Fragt beim ersten Mal nach der Erlaubnis. Gibt das Datum zurück, oder nil ohne Erlaubnis.
    @MainActor
    func schedule(for find: Find, now: Date = .now) async -> Date? {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return nil }
        let date = Calendar.current.date(byAdding: .day, value: days, to: now) ?? now
        let content = UNMutableNotificationContent()
        content.title = T("reminder.notification.title")
        content.body = body(for: find.title)
        content.sound = .default
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        var fire = parts
        fire.hour = 10
        let trigger = UNCalendarNotificationTrigger(dateMatching: fire, repeats: false)
        let request = UNNotificationRequest(identifier: "fundwert.reminder.\(find.id.uuidString)", content: content, trigger: trigger)
        try? await center.add(request)
        return date
    }

    static func cancel(for find: Find) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["fundwert.reminder.\(find.id.uuidString)"])
    }
}
