import Foundation
import SwiftData
import SwiftUI
import UserNotifications
import PhotoCore

/// Was die App von den Mitteilungen braucht (in Tests durch eine Attrappe ersetzt).
protocol ReminderScheduling {
    func promise() async -> Reminders.Promise
    func requestPermission() async -> Bool
    func once(id: String, at date: Date, title: String, body: String) async
    func daily(id: String, hour: Int, title: String, body: String) async
    func cancel(_ ids: [String])
    /// Schon zugestellte Mitteilungen aus der Mitteilungszentrale nehmen.
    func clearDelivered()
}

struct SystemReminders: ReminderScheduling {
    func promise() async -> Reminders.Promise {
        #if DEBUG
        // Nur für Bildschirmfotos: `-shotNotifications on|off` täuscht „erlaubt“ oder „verboten“ vor.
        switch UserDefaults.standard.string(forKey: "shotNotifications") {
        case "on": return .sure
        case "off": return .none
        default: break
        }
        #endif
        return await Reminders.promise()
    }
    func requestPermission() async -> Bool { await Reminders.requestPermission() }
    func once(id: String, at date: Date, title: String, body: String) async { await Reminders.scheduleOnce(id: id, at: date, title: title, body: body) }
    func daily(id: String, hour: Int, title: String, body: String) async { await Reminders.scheduleDaily(id: id, hour: hour, minute: 0, title: title, body: body) }
    func cancel(_ ids: [String]) { Reminders.cancel(ids) }
    func clearDelivered() { UNUserNotificationCenter.current().removeAllDeliveredNotifications() }
}

/// Kontrollfoto-Erinnerungen: um 18 Uhr am fälligen Tag und, wenn kein Foto kam, noch einmal drei Tage später.
enum CheckReminder {
    static let hour = 18
    static let repeatAfterDays = 3
    static let prefix = "wandklar.recheck."

    struct Item: Equatable {
        var id: String
        var date: Date
    }

    static func ids(for spot: UUID) -> [String] { [prefix + spot.uuidString, prefix + spot.uuidString + ".2"] }

    /// Zeitpunkte, die noch in der Zukunft liegen.
    static func items(spot: UUID, due: Date?, isResolved: Bool, wanted: Bool, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Item] {
        guard let due, wanted, !isResolved else { return [] }
        let day = calendar.startOfDay(for: due)
        return zip(ids(for: spot), [0, repeatAfterDays]).compactMap { id, offset in
            guard let target = calendar.date(byAdding: .day, value: offset, to: day),
                  let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: target), date > now else { return nil }
            return Item(id: id, date: date)
        }
    }

    @MainActor static func items(for spot: Spot) -> [Item] {
        items(spot: spot.id, due: spot.nextCheckAt, isResolved: spot.isResolved, wanted: spot.remindsMe)
    }

    /// Welche Stelle gehört zu dieser Mitteilung?
    static func spotID(from identifier: String) -> UUID? {
        guard identifier.hasPrefix(prefix) else { return nil }
        return UUID(uuidString: String(identifier.dropFirst(prefix.count).prefix(36)))
    }
}

/// Einzige Stelle, die Mitteilungen plant. `isAllowed` ist die Wahrheit für jede Anzeige: Nur wenn iOS Mitteilungen erlaubt,
/// sagt die App „Wir erinnern Sie“.
@MainActor
@Observable
final class ReminderCenter {
    private(set) var promise: Reminders.Promise = .ifAllowed

    private let system: ReminderScheduling

    init(system: ReminderScheduling = SystemReminders()) { self.system = system }

    var isAllowed: Bool { promise == .sure }
    var isDenied: Bool { promise == .none }

    /// Stand von iOS lesen und alles neu planen. Läuft beim Start, beim Zurückkehren in die App und nach jeder Änderung,
    /// so stimmen auch Sprache und Minuten (Jahreszeit) in den Texten.
    func sync(spots: [Spot]) async {
        promise = await system.promise()
        await plan(spots: spots)
    }

    /// Fragt iOS um Erlaubnis (nur einmal möglich) und plant danach. Ergebnis: Kommen die Mitteilungen wirklich?
    @discardableResult
    func enable(spots: [Spot]) async -> Bool {
        if promise != .none { _ = await system.requestPermission() }
        await sync(spots: spots)
        return isAllowed
    }

    /// Zählt die Planungen; eine ältere, noch laufende bricht ab, damit sie nichts Gelöschtes wieder einträgt.
    @ObservationIgnored private var round = 0

    private func plan(spots: [Spot]) async {
        round += 1
        let mine = round
        // Alles vor dem ersten Warten ablesen: Danach könnte eine Stelle schon gelöscht sein.
        let ids = spots.flatMap { CheckReminder.ids(for: $0.id) }
        let checks = spots.flatMap { spot in
            CheckReminder.items(for: spot)
                .map { (item: $0, body: T("rem.recheck", spot.title)) }
        }
        let airing: AiringPlan? = AiringLog.isActive ? AiringLog.plan : nil
        system.cancel(ids + AiringLog.reminderIDs)
        guard isAllowed else { return }
        let name = AppRecipe.config.displayName
        for check in checks {
            guard mine == round else { return }
            await system.once(id: check.item.id, at: check.item.date, title: name, body: check.body)
        }
        guard let airing else { return }
        for (index, hour) in airing.hours.enumerated() where index < AiringLog.reminderIDs.count {
            guard mine == round else { return }
            await system.daily(id: AiringLog.reminderIDs[index], hour: hour, title: name, body: T("rem.air", "\(airing.minutes)"))
        }
    }

    func cancel(spot: UUID) { round += 1; system.cancel(CheckReminder.ids(for: spot)) }

    /// Für „Alle Daten löschen“: auch die zugestellten, denn sie nennen die Stelle.
    func cancelAll(spots: [UUID]) {
        round += 1
        system.cancel(spots.flatMap(CheckReminder.ids(for:)) + AiringLog.reminderIDs)
        system.clearDelivered()
    }
}

/// Nimmt das Antippen einer Mitteilung an und zeigt Mitteilungen auch bei offener App.
final class NotificationTap: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationTap()
    var onTap: ((String) -> Void)?
    /// Angetippt, bevor die Oberfläche bereit war (Start aus der Mitteilung).
    private(set) var waiting: String?

    func takeWaiting() -> String? {
        defer { waiting = nil }
        return waiting
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let id = response.notification.request.identifier
        DispatchQueue.main.async {
            if let onTap = self.onTap { onTap(id) } else { self.waiting = id }
            completionHandler()
        }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}

/// Hinweis, wenn iOS Mitteilungen verbietet: ehrlich, mit dem Weg zurück.
struct ReminderHint: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("rem.denied"))
                .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            } label: { TextLink(text: T("rem.openSettings")) }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
