import Foundation
import PhotoCore
import UserNotifications

/// Mitteilungszentrale: im Betrieb die von iOS, in Tests ein Ersatz, der sich merkt, was geplant und angezeigt ist.
@MainActor
protocol ReminderCenter {
    func promise() async -> Reminders.Promise
    func requestPermission() async -> Bool
    func add(id: String, at date: Date, body: String) async
    /// Geplante UND schon angezeigte Mitteilungen entfernen.
    func remove(_ ids: [String])
}

struct SystemReminders: ReminderCenter {
    nonisolated init() {}

    func promise() async -> Reminders.Promise { await ReminderAccess.promise() }
    func requestPermission() async -> Bool { await Reminders.requestPermission() }

    func add(id: String, at date: Date, body: String) async {
        await Reminders.scheduleOnce(id: id, at: date, title: AppRecipe.displayName, body: body)
    }

    func remove(_ ids: [String]) {
        Reminders.cancel(ids)
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: ids)
    }
}

/// Mitteilungs-Erlaubnis (Blattkunde-P4), getestet in BlattkundeTests.
enum ReminderAccess {
    /// Nach dem Einschalten im Profil: erlaubt → an; verboten → aus und Hinweis mit Weg in die Einstellungen.
    static func afterToggle(granted: Bool) -> (remindersOn: Bool, showsHint: Bool) { (granted, !granted) }

    /// Hinweis zeigen, solange iOS Mitteilungen verbietet.
    static func showsHint(promise: Reminders.Promise) -> Bool { promise == .none }

    /// Antwort von iOS auf eine Frage der App festhalten. „Verboten“ ist keine eigene Wahl: Der Wunsch bleibt gemerkt.
    static func store(granted: Bool, defaults: UserDefaults = .standard) {
        defaults.set(granted, forKey: Household.remindersKey)
        defaults.set(!granted, forKey: Household.blockedKey)
        defaults.set(!granted, forKey: Household.wantedKey)
    }

    /// Im Profil selbst ausgeschaltet: Das gilt, auch wenn iOS später Mitteilungen erlaubt.
    static func switchOff(defaults: UserDefaults = .standard) {
        defaults.set(false, forKey: Household.remindersKey)
        defaults.set(false, forKey: Household.wantedKey)
        defaults.set(false, forKey: Household.blockedKey)
    }

    /// Bei jeder Rückkehr in die App mit dem abgleichen, was iOS jetzt erlaubt: inzwischen verboten → aus, aber weiter gewünscht;
    /// inzwischen erlaubt und gewünscht → an. Wer selbst ausgeschaltet hat, bleibt aus. `true` = der Schalter hat sich geändert.
    @discardableResult
    static func sync(promise: Reminders.Promise, defaults: UserDefaults = .standard) -> Bool {
        let isOn = defaults.bool(forKey: Household.remindersKey)
        // Ältere Fassungen merkten sich nur den Hinweis „verboten“.
        let isWanted = defaults.bool(forKey: Household.wantedKey) || defaults.bool(forKey: Household.blockedKey)
        switch promise {
        case .none:
            guard isOn else { return false }
            store(granted: false, defaults: defaults)
            return true
        case .sure:
            guard isWanted, !isOn else {
                if isWanted { store(granted: true, defaults: defaults) }
                return false
            }
            store(granted: true, defaults: defaults)
            return true
        case .ifAllowed:
            return false
        }
    }

    /// Nur für Bildschirmfotos (`-shotNotifDenied YES`): tut so, als hätte iOS Mitteilungen verboten (Blattkunde-P4).
    static var simulatesDenied: Bool { UserDefaults.standard.bool(forKey: "shotNotifDenied") }

    /// Was iOS für Mitteilungen erlaubt; beim Bildschirmfoto-Startargument „verboten“.
    static func promise() async -> Reminders.Promise {
        if simulatesDenied { return .none }
        return await Reminders.promise()
    }
}
