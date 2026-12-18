import Foundation
import UserNotifications
import LocalAuthentication
import PhotoCore

/// Lokale Erinnerungen an Fristen (SOLL.md P6). Alles bleibt auf dem iPhone, kein Server.
enum ReminderPlanner {
    static let prefix = "akte."
    /// iOS hält höchstens 64 geplante Mitteilungen je App; die nächsten 60 reichen.
    static let limit = 60

    struct Plan: Equatable {
        let id: String
        let date: Date
        let title: String
        let body: String
    }

    /// Welche Erinnerungen gelten (ohne Seiteneffekte, testbar).
    static func plans(docs: [Doc], now: Date = .now, calendar: Calendar = .current) -> [Plan] {
        docs.compactMap { doc -> Plan? in
            guard let d = doc.deadline, d.remind, !d.isDone else { return nil }
            let at = d.reminderDate(calendar: calendar)
            guard at > now else { return nil }
            return Plan(id: prefix + doc.id.uuidString, date: at, title: doc.title,
                        body: T("remind.body", d.kind.label, d.date.numeric))
        }
        .sorted { $0.date < $1.date }
        .prefix(limit)
        .map { $0 }
    }

    /// Alle Erinnerungen neu planen (nach jeder Änderung). Ohne Erlaubnis passiert nichts.
    @MainActor
    static func refresh(docs: [Doc]) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        guard UserDefaults.standard.object(forKey: Prefs.remindersKey) as? Bool ?? true else { return }
        guard await Reminders.isAuthorized() else { return }
        for plan in plans(docs: docs) {
            await Reminders.scheduleOnce(id: plan.id, at: plan.date, title: plan.title, body: plan.body)
        }
    }
}

/// Sperre mit Face ID (SOLL.md P8). Fällt auf den iPhone-Code zurück, wenn Face ID nicht geht.
enum AppLock {
    static var isAvailable: Bool {
        LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil)
    }

    static func unlock() async -> Bool {
        let context = LAContext()
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) else { return true }
        return (try? await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: T("lock.reason"))) ?? false
    }
}
