import Foundation
import UserNotifications
import PhotoCore

/// Freiwillige Erinnerungen an die Technik-Prüfung (Einstellungen). Nur lokale Mitteilungen.
enum TechniqueReminders {
    static let drillKey = "haltungscheck.reminders.drill"
    static let recheckKey = "haltungscheck.reminders.recheck"
    static let drillID = "haltungscheck.drill"
    static let recheckID = "haltungscheck.recheck"

    /// Alle Kennungen, die Setfolio je plant (ohne die Erinnerung vor Testende, die gehört zum Abo).
    static var allIDs: [String] {
        [drillID, recheckID, RestAlert.id] + Exercise.allCases.map { "haltungscheck.recheck.\($0.rawValue)" }
    }

    static func scheduleDrill() async {
        await Reminders.scheduleDaily(id: drillID, hour: 18, minute: 0, title: AppRecipe.config.displayName, body: T("rem.drill"))
    }

    /// Samstag 10 Uhr: Zeit für eine neue Aufnahme der wichtigsten Übung.
    static func scheduleRecheck() async {
        await Reminders.scheduleWeekly(id: recheckID, weekday: 7, hour: 10, title: AppRecipe.config.displayName, body: T("rem.recheck"))
    }

    /// Nach einem Sprachwechsel: eingeschaltete Erinnerungen mit neuem Text planen (gleiche Kennung ersetzt die alte).
    static func renew(defaults: UserDefaults = .standard) async {
        if defaults.bool(forKey: drillKey) { await scheduleDrill() }
        if defaults.bool(forKey: recheckKey) { await scheduleRecheck() }
    }

    /// Geplante und schon angezeigte Mitteilungen entfernen.
    static func removeAll() {
        Reminders.cancel(allIDs)
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: allIDs)
    }
}

/// Einstellungen, die „Alle Daten löschen“ auf den Auslieferungsstand setzt.
enum AppSettings {
    static let keys = [
        RPE.storageKey, WeightUnit.storageKey, WeeklyGoal.storageKey, "satzbuch.restDefault", WorkoutSession.damagedKey, "satzbuch.paywallAfterFirst",
        "setfolio.restHintHidden", TechniqueReminders.drillKey, TechniqueReminders.recheckKey,
        "setfolio.welcomed", "setfolio.question", AppLanguage.storageKey, "AppleLanguages",
        LookVariant.storageKey
    ]

    static func reset(defaults: UserDefaults = .standard) {
        for key in keys { defaults.removeObject(forKey: key) }
    }
}
