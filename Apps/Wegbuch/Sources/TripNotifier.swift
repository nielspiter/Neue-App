import Foundation
import Observation
import UserNotifications

/// Mitteilung nach einer automatisch erkannten Fahrt: „Fahrt erkannt: Start → Ziel, km“ mit den Knöpfen
/// „Geschäftlich“ und „Privat“. Ein Knopf ordnet die Fahrt ein wie ein Wisch im Eingang (`LogbookStore.classify`,
/// Korrekturzeile „Eingeordnet“), ohne die App zu öffnen. Tippen auf die Mitteilung öffnet das Einordnen.
/// Abschaltbar unter Mehr → Aufzeichnung. Nur lokal, kein Server. Die Erlaubnis ist dieselbe wie für die Frist-Erinnerung.
/// Hier: feste Kennungen, reine Regeln (in den Tests geprüft) und das Planen der Mitteilung.
enum TripNotice {
    static let category = "wegbuch.trip"
    static let actionBusiness = "wegbuch.trip.business"
    static let actionPrivat = "wegbuch.trip.privat"
    /// Schalter in Mehr (Standard an; wirkt nur, solange die automatische Erkennung läuft).
    static let settingKey = "wb.notifyTrips"
    static let tripKey = "tripID"

    /// Zweck zu einem Knopf der Mitteilung; `nil` für alles andere (Tippen, Wegwischen).
    static func purpose(forAction action: String) -> Purpose? {
        switch action {
        case actionBusiness: return .business
        case actionPrivat: return .privat
        default: return nil
        }
    }

    /// Kennung der Mitteilung je Fahrt (gleiche Fahrt ersetzt eine ältere Mitteilung).
    static func identifier(for tripID: UUID) -> String {
        "\(category).\(tripID.uuidString)"
    }

    static func tripID(from userInfo: [AnyHashable: Any]) -> UUID? {
        guard let text = userInfo[tripKey] as? String else { return nil }
        return UUID(uuidString: text)
    }

    /// Knöpfe „Geschäftlich“ / „Privat“ anmelden. Schreiben ins Buch nur nach Entsperren (das Buch ist steuerlich relevant).
    static func registerCategory() {
        let business = UNNotificationAction(identifier: TripNotice.actionBusiness, title: T("purpose.business"),
                                            options: [.authenticationRequired])
        let privat = UNNotificationAction(identifier: TripNotice.actionPrivat, title: T("purpose.privat"),
                                          options: [.authenticationRequired])
        let tripCategory = UNNotificationCategory(identifier: TripNotice.category, actions: [business, privat],
                                                  intentIdentifiers: [], options: [])
        UNUserNotificationCenter.current().setNotificationCategories([tripCategory])
    }

    /// Nach dem Speichern einer erkannten Fahrt (`AutoTracker.save`). Ohne Erlaubnis zeigt iOS einfach nichts.
    static func post(_ trip: Trip, suggested: Purpose) async {
        guard TripNotice.isOn else { return }
        registerCategory()
        let content = UNMutableNotificationContent()
        content.title = T("notify.trip.title")
        let from: String = trip.from.trimmed.isEmpty ? "–" : trip.from.trimmed
        let to: String = trip.to.trimmed.isEmpty ? "–" : trip.to.trimmed
        let route: String = T("notify.trip.body", from, to, trip.distance.kmShort)
        let hint: String = T("inbox.suggestion", T(suggested.titleKey))
        content.body = route + "\n" + hint
        content.sound = .default
        content.categoryIdentifier = TripNotice.category
        content.threadIdentifier = TripNotice.category
        content.userInfo = [TripNotice.tripKey: trip.id.uuidString]
        let request = UNNotificationRequest(identifier: TripNotice.identifier(for: trip.id), content: content, trigger: nil)
        try? await UNUserNotificationCenter.current().add(request)
    }

    /// Mitteilung einer Fahrt entfernen (z. B. nachdem sie über einen Knopf eingeordnet wurde).
    static func removeDelivered(_ tripID: UUID) {
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [TripNotice.identifier(for: tripID)])
    }

    /// Alle Mitteilungen dieser App entfernen („Alle Daten löschen“).
    static func removeAll() async {
        let center = UNUserNotificationCenter.current()
        let waiting = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix("wegbuch.") }
        center.removePendingNotificationRequests(withIdentifiers: waiting)
        let shown = await center.deliveredNotifications().map(\.request.identifier).filter { $0.hasPrefix("wegbuch.") }
        center.removeDeliveredNotifications(withIdentifiers: shown)
    }

    static var isOn: Bool {
        UserDefaults.standard.object(forKey: settingKey) as? Bool ?? true
    }
}

/// Nimmt die Antworten auf die Mitteilung entgegen (Knopf oder Tippen) und ordnet ein bzw. merkt sich die zu öffnende Fahrt.
@MainActor
@Observable
final class TripNotifier {
    /// Fahrt, deren Einordnen geöffnet werden soll (Tippen auf die Mitteilung). `RootView` öffnet sie und setzt zurück.
    var openTripID: UUID?
    /// Tippen auf die Erinnerung „Monatsbericht bereit“: `RootView` öffnet den Bericht mit dem Vormonat und setzt zurück.
    var openReport = false

    private let store: LogbookStore
    private let relay = NotificationRelay()

    init(store: LogbookStore) {
        self.store = store
        relay.onResponse = { [weak self] action, tripID, requestID in
            guard let self else { return }
            if requestID.hasPrefix(ReportReminders.group) {
                if action == UNNotificationDefaultActionIdentifier { self.openReport = true }
                return
            }
            self.handle(action: action, tripID: tripID)
        }
        // Früh beim Start setzen: Ein Knopf in der Mitteilung startet die App im Hintergrund und landet hier.
        UNUserNotificationCenter.current().delegate = relay
        TripNotice.registerCategory()
    }

    private func handle(action: String, tripID: UUID?) {
        guard let tripID, let trip = store.trips.first(where: { $0.id == tripID }) else { return }
        if let purpose = TripNotice.purpose(forAction: action) {
            // Schon eingeordnet (z. B. inzwischen im Eingang): nichts doppelt schreiben.
            // Fehlen danach noch Angaben (Tacho, Anlass), steht die Fahrt im Eingang unter „Angaben fehlen“.
            guard trip.isOpen else { return }
            if store.classify(trip, as: purpose) { TripNotice.removeDelivered(tripID) }
        } else if action == UNNotificationDefaultActionIdentifier {
            if trip.isOpen { openTripID = tripID }
        }
    }
}

/// Empfänger der Mitteilungs-Antworten (NSObject für das Delegate-Protokoll). Reicht Knopf und Fahrt an den Hauptthread.
final class NotificationRelay: NSObject, UNUserNotificationCenterDelegate {
    var onResponse: (@MainActor (String, UUID?, String) -> Void)?

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let action: String = response.actionIdentifier
        let tripID: UUID? = TripNotice.tripID(from: response.notification.request.content.userInfo)
        let requestID: String = response.notification.request.identifier
        let handler = onResponse
        Task { @MainActor in
            handler?(action, tripID, requestID)
            completionHandler()
        }
    }

    /// Auch bei geöffneter App als Banner zeigen (die Fahrt ist dann schon im Eingang, die Knöpfe gelten trotzdem).
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}
