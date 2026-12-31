import Foundation
import UserNotifications
import PhotoCore

/// Tägliche Erinnerung an die Runde (lokal auf dem iPhone, ohne Schuld-Sätze, SOLL Abschnitt 8).
/// Statt einer endlosen Wiederholung einzelne Termine für zwei Wochen: So bleibt sie an Tagen still, an denen schon
/// geübt wurde, und hört von selbst auf, wenn jemand die App nicht mehr benutzt. Jedes Öffnen plant neu.
enum Erinnerung {
    static let enabledKey = "reminder.enabled"
    static let hourKey = "reminder.hour"
    static let minuteKey = "reminder.minute"
    static let tage = 14

    /// Kennungen aller Termine; „wortfang.daily“ stammt aus der früheren Fassung.
    static var ids: [String] { (0..<tage).map { "wortfang.runde.\($0)" } + ["wortfang.daily"] }

    private static var auftrag: Task<Void, Never>?

    /// Die nächsten Termine zur gewählten Uhrzeit; heute nur, wenn die Uhrzeit noch kommt und noch nicht geübt wurde.
    static func termine(ab now: Date, stunde: Int, minute: Int, geuebtHeute: Bool, calendar: Calendar = TextLanguage.calendar) -> [Date] {
        let heute = calendar.startOfDay(for: now)
        return (0..<tage).compactMap { versatz -> Date? in
            guard let tag = calendar.date(byAdding: .day, value: versatz, to: heute),
                  let zeit = calendar.date(bySettingHour: stunde, minute: minute, second: 0, of: tag) else { return nil }
            if versatz == 0 && (geuebtHeute || zeit <= now) { return nil }
            return zeit
        }
    }

    static func planen(geuebtHeute: Bool, defaults: UserDefaults = .standard) {
        abbrechen()
        guard defaults.bool(forKey: enabledKey) else { return }
        let stunde = defaults.object(forKey: hourKey) as? Int ?? 19
        let minute = defaults.object(forKey: minuteKey) as? Int ?? 0
        let titel = T("reminder.title")
        let text = T("reminder.body")
        let zeiten = termine(ab: Date(), stunde: stunde, minute: minute, geuebtHeute: geuebtHeute)
        auftrag = Task {
            for (index, zeit) in zeiten.enumerated() {
                if Task.isCancelled { return }
                await Reminders.scheduleOnce(id: ids[index], at: zeit, title: titel, body: text)
            }
        }
    }

    /// Geplante und schon zugestellte Erinnerungen entfernen.
    static func abbrechen() {
        auftrag?.cancel()
        auftrag = nil
        Reminders.cancel(ids)
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: ids)
    }
}

/// „Alle Daten löschen“: Szenen, Wörter, Fotos, Serie, alle Einstellungen der App und ihre Mitteilungen.
/// Das Abo und die zugesagte Erinnerung vor Testende (Kern) bleiben.
enum AppDaten {
    static let anfaenge = ["learn.", "trip.", "reminder."]
    static let schluessel = [AppSprache.key, Erklaersprache.key, EinstiegView.storageKey, LookVariant.storageKey]

    static func allesLoeschen(store: WortSpeicher, defaults: UserDefaults = .standard) {
        Erinnerung.abbrechen()
        store.deleteAll()
        AppSprache.anwenden("")
        for key in defaults.dictionaryRepresentation().keys {
            if schluessel.contains(key) || anfaenge.contains(where: { key.hasPrefix($0) }) { defaults.removeObject(forKey: key) }
        }
    }
}
