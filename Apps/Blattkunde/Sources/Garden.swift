import Foundation
import PhotoCore

/// Gieß-Plan und Haushalt (Kinder, Hund, Katze): reine Rechenlogik, getestet in BlattkundeTests.
enum Watering {
    /// Nächster Gießtag (Tagesbeginn). Ohne Gießabstand oder ohne letztes Gießen: nil.
    static func nextDue(lastWatered: Date?, everyDays: Int, calendar: Calendar = .current) -> Date? {
        guard everyDays > 0, let lastWatered else { return nil }
        let start = calendar.startOfDay(for: lastWatered)
        return calendar.date(byAdding: .day, value: everyDays, to: start)
    }

    /// Tage bis zum nächsten Gießen (0 = heute, negativ = überfällig).
    static func daysUntilDue(lastWatered: Date?, everyDays: Int, now: Date = .now, calendar: Calendar = .current) -> Int? {
        guard let due = nextDue(lastWatered: lastWatered, everyDays: everyDays, calendar: calendar) else { return nil }
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: due).day
    }

    /// Gießtage in der Woche ab Montag dieser Woche (7 Einträge, true = gießen).
    static func week(lastWatered: Date?, everyDays: Int, now: Date = .now, calendar: Calendar = .current) -> [Bool] {
        let days = weekDays(now: now, calendar: calendar)
        guard everyDays > 0, let lastWatered else { return days.map { _ in false } }
        let start = calendar.startOfDay(for: lastWatered)
        return days.map { day in
            guard let offset = calendar.dateComponents([.day], from: start, to: day).day else { return false }
            if offset == 0 { return true }
            return offset > 0 && offset % everyDays == 0
        }
    }

    /// Montag bis Sonntag der laufenden Woche (Tagesbeginn).
    static func weekDays(now: Date = .now, calendar: Calendar = .current) -> [Date] {
        var cal = calendar
        cal.firstWeekday = 2
        let today = cal.startOfDay(for: now)
        let weekday = cal.component(.weekday, from: today)
        let back = (weekday + 5) % 7
        let monday = cal.date(byAdding: .day, value: -back, to: today) ?? today
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: monday) }
    }

    /// Kurzer Text für die Spalte „Gießen“: heute, morgen oder Wochentag.
    static func dueLabel(lastWatered: Date?, everyDays: Int, now: Date = .now) -> String {
        guard let days = daysUntilDue(lastWatered: lastWatered, everyDays: everyDays, now: now) else { return "–" }
        if days <= 0 { return T("water.today") }
        if days == 1 { return T("water.tomorrow") }
        guard let due = nextDue(lastWatered: lastWatered, everyDays: everyDays) else { return "–" }
        if days < 7 { return due.formatted(.dateTime.weekday(.abbreviated).locale(PlantLanguage.locale)) }
        return due.formatted(.dateTime.day().month(.abbreviated).locale(PlantLanguage.locale))
    }

    /// Erinnerung je Pflanze am nächsten Gießtag zur gewählten Stunde (lokale Mitteilung, nichts verlässt das Gerät).
    @MainActor
    static func schedule(for specimen: Specimen) async {
        let id = "pflanzen.water.\(specimen.number)"
        Reminders.cancel([id])
        guard specimen.inGarden, UserDefaults.standard.bool(forKey: Household.remindersKey),
              let due = nextDue(lastWatered: specimen.lastWatered, everyDays: specimen.waterEveryDays) else { return }
        let hour = UserDefaults.standard.object(forKey: Household.reminderHourKey) as? Int ?? 8
        let at = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: due) ?? due
        await Reminders.scheduleOnce(id: id, at: at, title: "Specimo", body: T("rem.water", specimen.displayName))
    }
}

/// Haushalt aus dem Fragebogen (Kinder, Hund, Katze): bestimmt, welche Gift-Felder hervorgehoben werden.
enum Household {
    static let remindersKey = "pflanzen.reminders"
    static let reminderHourKey = "pflanzen.reminderHour"

    static var members: [String] { OnboardingStore.load().list("household") }

    static var hasKids: Bool { members.contains("kids") }
    static var hasDog: Bool { members.contains("dog") }
    static var hasCat: Bool { members.contains("cat") }

    /// Giftig für jemanden im Haushalt? (Unbekannt zählt nicht als Treffer, wird aber im Ergebnis gezeigt.)
    static func isRisk(_ tox: Toxicity, members: [String] = members) -> Bool {
        (members.contains("kids") && tox.humans.isHarmful)
            || (members.contains("dog") && tox.dogs.isHarmful)
            || (members.contains("cat") && tox.cats.isHarmful)
    }

    /// Kopfzeile des Giftbands: wer betroffen ist, in Reihenfolge Katze, Hund, Kinder.
    static func warningTitle(_ tox: Toxicity) -> String? {
        var who: [String] = []
        if tox.cats.isHarmful { who.append(T("tox.cat")) }
        if tox.dogs.isHarmful { who.append(T("tox.dog")) }
        if tox.humans.isHarmful { who.append(T("tox.humans")) }
        guard !who.isEmpty else { return nil }
        return T("tox.band.title", ListFormatter.localizedString(byJoining: who))
    }
}

extension ToxicLevel {
    /// Leicht giftig oder giftig.
    var isHarmful: Bool { self == .mild || self == .toxic }

    var label: String {
        switch self {
        case .safe: return T("tox.level.safe")
        case .mild: return T("tox.level.mild")
        case .toxic: return T("tox.level.toxic")
        case .unknown: return T("tox.level.unknown")
        }
    }
}

/// Fortlaufende Belegnummern („0042“).
enum Ledger {
    static func format(_ number: Int) -> String { String(format: "%04d", max(number, 0)) }

    static func nextNumber(existing: [Int]) -> Int { (existing.max() ?? 0) + 1 }
}
