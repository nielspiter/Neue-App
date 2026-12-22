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

    /// Kurzer Text für die Spalte „Gießen“: überfällig (seit wann), heute, morgen oder Wochentag.
    static func dueLabel(lastWatered: Date?, everyDays: Int, now: Date = .now) -> String {
        guard let days = daysUntilDue(lastWatered: lastWatered, everyDays: everyDays, now: now) else { return "–" }
        if days == -1 { return T("water.overdue.one") }
        if days < -1 { return T("water.overdue", -days) }
        if days == 0 { return T("water.today") }
        if days == 1 { return T("water.tomorrow") }
        guard let due = nextDue(lastWatered: lastWatered, everyDays: everyDays) else { return "–" }
        if days < 7 { return due.formatted(.dateTime.weekday(.abbreviated).locale(PlantLanguage.locale)) }
        return due.formatted(.dateTime.day().month(.abbreviated).locale(PlantLanguage.locale))
    }

    /// Zeitpunkte der Gieß-Erinnerung (Blattkunde-P4): am Fälligkeitstag zur gewählten Stunde; ist das schon vorbei
    /// (überfällig oder heute zu spät), zum nächsten möglichen Termin. Danach bis zu zwei tägliche Nachfragen, bis „gegossen“.
    static func reminderDates(lastWatered: Date?, everyDays: Int, hour: Int, now: Date = .now, followUps: Int = 2,
                              calendar: Calendar = .current) -> [Date] {
        guard let due = nextDue(lastWatered: lastWatered, everyDays: everyDays, calendar: calendar),
              var first = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: due) else { return [] }
        if first <= now {
            let todayAt = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: now) ?? now
            first = todayAt > now ? todayAt : (calendar.date(byAdding: .day, value: 1, to: todayAt) ?? todayAt)
        }
        return (0...max(followUps, 0)).compactMap { calendar.date(byAdding: .day, value: $0, to: first) }
    }

    static func reminderIDs(_ number: Int) -> [String] {
        ["pflanzen.water.\(number)"] + (1...2).map { "pflanzen.water.\(number).\($0)" } + ["pflanzen.fert.\(number)"]
    }

    /// Gegossen: Datum setzen und im Pflegeverlauf vermerken.
    @MainActor
    static func markWatered(_ specimen: Specimen, at date: Date = .now) {
        specimen.lastWatered = date
        specimen.careLog.append(CareEvent(kind: .water, date: date))
    }

    /// Gedüngt: Datum setzen und im Pflegeverlauf vermerken.
    @MainActor
    static func markFertilized(_ specimen: Specimen, at date: Date = .now) {
        specimen.lastFertilized = date
        specimen.careLog.append(CareEvent(kind: .fertilize, date: date))
    }

    /// Erinnerungen je Pflanze (lokale Mitteilungen, nichts verlässt das Gerät): Gießen mit zwei Nachfragen, Düngen einmal.
    @MainActor
    static func schedule(for specimen: Specimen) async {
        Reminders.cancel(reminderIDs(specimen.number))
        guard specimen.inGarden, UserDefaults.standard.bool(forKey: Household.remindersKey) else { return }
        let hour = UserDefaults.standard.object(forKey: Household.reminderHourKey) as? Int ?? 8
        let ids = reminderIDs(specimen.number)
        let dates = reminderDates(lastWatered: specimen.lastWatered, everyDays: specimen.waterEveryDays, hour: hour)
        for (index, date) in dates.enumerated() {
            let body = index == 0 ? T("rem.water", specimen.displayName) : T("rem.water.again", specimen.displayName)
            await Reminders.scheduleOnce(id: ids[index], at: date, title: AppRecipe.displayName, body: body)
        }
        if let fertDate = reminderDates(lastWatered: specimen.lastFertilized ?? specimen.createdAt, everyDays: specimen.fertilizeEveryDays,
                                        hour: hour, followUps: 0).first {
            await Reminders.scheduleOnce(id: ids[3], at: fertDate, title: AppRecipe.displayName, body: T("rem.fertilize", specimen.displayName))
        }
    }

    /// Beim ersten Garten-Speichern: Mitteilungen erfragen und die Erinnerungen einschalten (vorher waren sie ab Werk aus).
    @MainActor
    static func offerRemindersIfNeeded() async {
        let defaults = UserDefaults.standard
        guard defaults.object(forKey: Household.remindersKey) == nil else { return }
        let granted = await Reminders.requestPermission()
        defaults.set(granted, forKey: Household.remindersKey)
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

    /// Giftig für jemanden im Haushalt? (Nur bestätigt giftig; „unbekannt“ siehe `needsCaution`.)
    static func isRisk(_ tox: Toxicity, members: [String] = members) -> Bool {
        (members.contains("kids") && tox.humans.isHarmful)
            || (members.contains("dog") && tox.dogs.isHarmful)
            || (members.contains("cat") && tox.cats.isHarmful)
    }

    /// Vorsicht für den Haushalt: giftig ODER unbekannt für jemanden, der im Haushalt lebt (Prüfung 22.12., Blattkunde-P1).
    /// „Unbekannt“ heißt nie „harmlos“ – darum zählt es für Filter und Hervorhebung mit.
    static func needsCaution(_ tox: Toxicity, members: [String] = members) -> Bool {
        func flag(_ level: ToxicLevel) -> Bool { level.isHarmful || level == .unknown }
        return (members.contains("kids") && flag(tox.humans))
            || (members.contains("dog") && flag(tox.dogs))
            || (members.contains("cat") && flag(tox.cats))
    }

    /// Kopfzeile des Giftbands: wer betroffen ist; wer im Haushalt lebt, steht zuerst.
    static func warningTitle(_ tox: Toxicity, members: [String] = members) -> String? {
        var entries: [(id: String, name: String, harmful: Bool)] = [
            ("cat", T("tox.cat"), tox.cats.isHarmful),
            ("dog", T("tox.dog"), tox.dogs.isHarmful),
            ("kids", T("tox.humans"), tox.humans.isHarmful)
        ].filter { $0.harmful }
        guard !entries.isEmpty else { return nil }
        entries.sort { members.contains($0.id) && !members.contains($1.id) }
        return T("tox.band.title", ListFormatter.localizedString(byJoining: entries.map { $0.name }))
    }

    /// Zweite Zeile für den Haushalt: wen es betrifft, oder für wen die Einstufung unbekannt ist.
    static func householdLine(_ tox: Toxicity, members: [String] = members) -> String? {
        let pairs: [(id: String, name: String, level: ToxicLevel)] = [
            ("kids", T("tox.kids"), tox.humans), ("cat", T("tox.cat.short"), tox.cats), ("dog", T("tox.dog.short"), tox.dogs)
        ].filter { members.contains($0.id) }
        let harmful = pairs.filter { $0.level.isHarmful }.map { $0.name }
        let unknown = pairs.filter { $0.level == .unknown }.map { $0.name }
        if !harmful.isEmpty { return T("tox.household.harmful", ListFormatter.localizedString(byJoining: harmful)) }
        if !unknown.isEmpty { return T("tox.household.unknown", ListFormatter.localizedString(byJoining: unknown)) }
        return nil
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
